import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/services/heart_sync.dart';

/// 하트 기록을 아이별·월별 문서로 나누고 다시 합치기(Firestore 없이).
void main() {
  late AppDatabase db;
  late HeartService hs;

  Future<AppDatabase> newDb() async {
    final d = AppDatabase.forTesting(NativeDatabase.memory());
    await d.upsertChild(ChildrenCompanion.insert(id: 'k1', name: '첫째'));
    await d.upsertChild(ChildrenCompanion.insert(id: 'k2', name: '둘째'));
    return d;
  }

  Future<void> seed(AppDatabase d) async {
    final h = HeartService(d);
    for (final k in ['k1', 'k2']) {
      await d.into(d.heartTasks).insert(HeartTasksCompanion.insert(
            id: 'brush_$k',
            childId: k,
            taskGroup: 'basic',
            title: '양치',
            startedAt: Value(DateTime(2026, 11, 1)),
          ));
    }
    // 첫째: 11월과 12월 기록, 둘째: 12월 기록
    await h.check('k1', DateTime(2026, 11, 30), 'brush_k1', isParent: true);
    await h.check('k1', DateTime(2026, 12, 1), 'brush_k1', isParent: true);
    await h.praise('k1', message: '혼자 양치했어', hearts: 2, by: '엄마', now: DateTime(2026, 12, 1, 20));
    await h.check('k2', DateTime(2026, 12, 1), 'brush_k2', isParent: true);
    // 가족 공통 소원과 첫째만의 소원
    await d.into(d.wishes).insert(WishesCompanion.insert(id: 'movie', title: '무비데이', price: 50));
    await d.into(d.wishes)
        .insert(WishesCompanion.insert(id: 'lego', childId: const Value('k1'), title: '레고', price: 200));
  }

  setUp(() async {
    db = await newDb();
    hs = HeartService(db);
    await seed(db);
  });
  tearDown(() => db.close());

  test('아이별·월별·meta·가족 공통으로 나뉜다', () async {
    final b = await HeartSync.buildBuckets(db);
    expect(b.keys.toSet(), {
      'k1_202611',
      'k1_202612',
      'k1_meta',
      'k2_202612',
      'k2_meta',
      'family_meta',
    });
    final dec = b['k1_202612']!['data'] as Map<String, dynamic>;
    expect((dec['heartChecks'] as List).length, 1);
    expect((dec['heartLedger'] as List).length, 1);
    expect((dec['heartNotes'] as List).length, 1);
    expect(b['k1_meta']!['data']['heartTasks'], hasLength(1));
    expect(b['k1_meta']!['data']['wishes'], hasLength(1)); // 레고
    expect(b['family_meta']!['data']['wishes'], hasLength(1)); // 무비데이
    expect(b['family_meta']!['childId'], HeartSync.familyScope);
    expect(b['k1_202611']!['month'], '202611');
  });

  test('아이 폰은 자기 문서만 만든다(형제·가족 공통 없음)', () async {
    final b = await HeartSync.buildBuckets(db, onlyChildId: 'k1');
    expect(b.keys.toSet(), {'k1_202611', 'k1_202612', 'k1_meta'});
  });

  test('문서를 받아 다른 폰에 합치면 같은 기록·잔액이 된다', () async {
    final other = await newDb();
    addTearDown(other.close);
    for (final e in (await HeartSync.buildBuckets(db)).entries) {
      await HeartSync.applyBucket(other, e.value['data'] as Map<String, dynamic>);
    }
    expect(await HeartService(other).balance('k1'), 2);
    expect((await other.select(other.heartChecks).get()).length, 3);
    expect((await other.select(other.wishes).get()).length, 2);

    // 합친 뒤에는 서로 올릴 것이 없다 → 두 폰이 끝없이 다시 올리지 않는다
    final a = await HeartSync.buildBuckets(db);
    final c = await HeartSync.buildBuckets(other);
    expect(c.keys.toSet(), a.keys.toSet());
    for (final id in a.keys) {
      final x = a[id]!['data'] as Map<String, dynamic>;
      final y = c[id]!['data'] as Map<String, dynamic>;
      expect(HeartSync.needsUpload(x, HeartSync.versions(y)), isFalse, reason: id);
      expect(HeartSync.needsUpload(y, HeartSync.versions(x)), isFalse, reason: id);
    }
  });

  test('하트 문서를 합쳐도 돈 기록은 건드리지 않는다', () async {
    final other = await newDb();
    addTearDown(other.close);
    await other.upsertTransaction(TransactionEntriesCompanion.insert(
      id: 'tx',
      childId: 'k1',
      date: DateTime(2026, 12, 1),
      flow: 'income',
      category: '이월잔액',
      amount: 1000,
    ));
    final b = await HeartSync.buildBuckets(db);
    await HeartSync.applyBucket(other, b['k1_202612']!['data'] as Map<String, dynamic>);
    expect((await other.allTransactionsRaw()).length, 1);
    expect((await other.allChildrenRaw()).length, 2);
  });

  test('두 폰이 같은 달 문서를 따로 고쳐도 합치면 둘 다 남는다', () async {
    final other = await newDb();
    addTearDown(other.close);
    for (final e in (await HeartSync.buildBuckets(db)).entries) {
      await HeartSync.applyBucket(other, e.value['data'] as Map<String, dynamic>);
    }
    await hs.praise('k1', message: '엄마 폰', hearts: 1, by: '엄마', now: DateTime(2026, 12, 2));
    await HeartService(other)
        .praise('k1', message: '아빠 폰', hearts: 3, by: '아빠', now: DateTime(2026, 12, 2));

    final fromMom = (await HeartSync.buildBuckets(db))['k1_202612']!['data'] as Map<String, dynamic>;
    final fromDad =
        (await HeartSync.buildBuckets(other))['k1_202612']!['data'] as Map<String, dynamic>;
    await HeartSync.applyBucket(db, fromDad);
    await HeartSync.applyBucket(other, fromMom);
    expect(await hs.balance('k1'), 6);
    expect(await HeartService(other).balance('k1'), 6);
  });

  test('원격에 없거나 더 새로운 줄이 있을 때만 올린다', () {
    Map<String, dynamic> doc(Map<String, String> rows) => {
          'heartLedger': [
            for (final e in rows.entries) <String, dynamic>{'id': e.key, 'updatedAt': e.value},
          ],
        };
    final both = doc({'a': '2026-12-01T10:00:00.000', 'b': '2026-12-01T10:00:00.000'});
    final onlyA = doc({'a': '2026-12-01T10:00:00.000'});
    final newerA = doc({'a': '2026-12-01T11:00:00.000'});
    expect(HeartSync.needsUpload(both, null), isTrue); // 원격 문서가 아직 없음
    expect(HeartSync.needsUpload(both, HeartSync.versions(onlyA)), isTrue); // 다른 폰이 덮어써 b가 빠짐
    expect(HeartSync.needsUpload(onlyA, HeartSync.versions(both)), isFalse);
    expect(HeartSync.needsUpload(newerA, HeartSync.versions(onlyA)), isTrue);
    expect(HeartSync.needsUpload(onlyA, HeartSync.versions(newerA)), isFalse);
    // 다른 버전 앱이 칸을 더 붙였어도 시각이 같으면 다시 올리지 않는다
    final extra = doc({'a': '2026-12-01T10:00:00.000'});
    ((extra['heartLedger'] as List).first as Map)['newField'] = 1;
    expect(HeartSync.needsUpload(onlyA, HeartSync.versions(extra)), isFalse);
  });

  test('날짜가 깨진 줄은 잃지 않고 meta 문서로 간다', () {
    expect(HeartSync.bucketOf('heartChecks', {'childId': 'k1', 'date': 'oops'}), ('k1', 'meta'));
    expect(HeartSync.bucketOf('wishes', {'childId': null}), ('family', 'meta'));
    expect(HeartSync.bucketOf('wishOrders', {'childId': 'k2', 'requestedAt': '2027-01-03T10:00:00.000'}),
        ('k2', '202701'));
  });
}
