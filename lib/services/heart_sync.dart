import '../data/app_database.dart';
import 'export_import_service.dart';

/// 하트 기록을 Firestore 문서 여러 개로 나누고 합치는 부분(Firestore 없이 테스트 가능).
///
/// 왜 나누나: 가족 데이터는 지금 문서 하나(families/{code})에 통째로 들어간다.
/// 문서 하나는 최대 1MiB인데, 하트는 날마다 쌓이고 일기 글까지 들어가서 1~2년이면 넘는다.
/// 그래서 하트는 **아이별·월별 문서**로 나눈다(docs/heart/DATA-DESIGN.md 3장).
/// 덤으로 동생 폰은 동생 문서만 받으면 되니 형제 기록이 섞이지 않는다.
///
/// 문서: families/{code}/heart/{docId}
/// - {childId}_{yyyyMM}  그 달의 하루 기록·체크·원장·소원 신청·칭찬 카드·활동
/// - {childId}_meta      날짜가 없는 것: 할 일, 그 아이 소원, 시즌
/// - family_meta         가족 공통 소원(childId 없음)
class HeartSync {
  HeartSync._();

  static const familyScope = 'family';
  static const metaMonth = 'meta';

  /// 날짜로 달을 나누는 표와 그 날짜 칸
  static const _dateField = {
    'heartDays': 'date',
    'heartChecks': 'date',
    'heartLedger': 'date',
    'wishOrders': 'requestedAt',
    'heartNotes': 'date',
    'heartActivities': 'date',
  };

  static String docId(String scope, String month) => '${scope}_$month';

  static String _monthOf(dynamic iso) {
    final d = iso is String ? DateTime.tryParse(iso) : null;
    if (d == null) return metaMonth; // 날짜가 깨진 줄은 잃어버리지 않게 meta로
    return '${d.year}${d.month.toString().padLeft(2, '0')}';
  }

  /// 한 줄이 어느 문서에 들어가는지: (scope, month)
  static (String, String) bucketOf(String key, Map<String, dynamic> row) {
    final child = row['childId'];
    final scope = child is String && child.isNotEmpty ? child : familyScope;
    final field = _dateField[key];
    return (scope, field == null ? metaMonth : _monthOf(row[field]));
  }

  /// 하트 표 전체를 문서별로 나눈다. 반환: docId → {childId, month, data}
  ///
  /// [onlyChildId]가 있으면 그 아이 문서만 만든다. 아이 폰은 자기 것만 올리고
  /// 가족 공통 문서(소원 목록)도 고치지 않는다.
  static Future<Map<String, Map<String, dynamic>>> buildBuckets(
    AppDatabase db, {
    String? onlyChildId,
  }) async {
    final all = await const ExportImportService().heartToJson(db);
    final buckets = <String, Map<String, dynamic>>{};
    for (final key in ExportImportService.heartKeys) {
      final rows = all[key];
      if (rows is! List) continue;
      for (final r in rows) {
        final row = Map<String, dynamic>.from(r as Map);
        final (scope, month) = bucketOf(key, row);
        if (onlyChildId != null && scope != onlyChildId) continue;
        final b = buckets.putIfAbsent(
            docId(scope, month), () => {'childId': scope, 'month': month, 'data': <String, dynamic>{}});
        ((b['data'] as Map<String, dynamic>).putIfAbsent(key, () => <dynamic>[]) as List).add(row);
      }
    }
    return buckets;
  }

  /// 받은 문서 하나를 합친다(id + updatedAt 최신 우선, 다른 표는 안 건드림).
  static Future<void> applyBucket(AppDatabase db, Map<String, dynamic> data) =>
      const ExportImportService().applyHeartData(data, db);

  /// 문서에 든 줄들의 시각: '표/id' → updatedAt
  static Map<String, DateTime> versions(Map<String, dynamic> data) {
    final out = <String, DateTime>{};
    for (final key in ExportImportService.heartKeys) {
      final rows = data[key];
      if (rows is! List) continue;
      for (final r in rows.whereType<Map>()) {
        final id = r['id'];
        if (id is! String) continue;
        final at = r['updatedAt'];
        out['$key/$id'] = (at is String ? DateTime.tryParse(at) : null) ??
            DateTime.fromMillisecondsSinceEpoch(0);
      }
    }
    return out;
  }

  /// 이 폰에 **원격에 없거나 더 새로운 줄**이 있는지. 그럴 때만 올린다.
  ///
  /// 내용 전체를 비교하지 않는 이유: 앱 버전이 다르면 같은 줄도 칸 수가 달라서, 두 폰이
  /// 서로 자기 것을 끝없이 다시 올리게 된다. 시각만 보면 합쳐진 뒤 반드시 멈춘다.
  static bool needsUpload(Map<String, dynamic> local, Map<String, DateTime>? remote) {
    if (remote == null) return true;
    return versions(local).entries.any((e) {
      final r = remote[e.key];
      return r == null || e.value.isAfter(r);
    });
  }
}
