import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/settings_provider.dart' show AppSettings;
import 'heart_calc.dart';

// 가족 소식 알림의 규칙(인터넷·알림 없이 테스트할 수 있는 부분).
// - 부모 폰: 아이가 한 일. 아이 폰: 부모가 보낸 것.
// - 하트 문서의 줄에서 '소식 이름'을 뽑아, 이 폰이 본 적 없는 것만 알린다.
// - 잠금 화면에 뜨므로 이야기·댓글의 내용은 넣지 않는다.
// 확인하고 띄우는 일은 news_watch.dart.

/// 알림 종류. 이름이 저장값이라 바꾸지 말 것. 한쪽 이름이 null이면 그쪽 폰에는 없는 알림이다.
enum NewsKind {
  task('할 일 체크', null),
  story('새 이야기', null),
  praise(null, '칭찬 카드와 하트'),
  ticket(null, '뽑기권'),
  talk('댓글', '댓글'),
  wish('소원 부탁', '소원 답'),
  idea('앱에 바라는 점', '앱에 바라는 점');

  const NewsKind(this.forParent, this.forChild);
  final String? forParent, forChild;

  String? title(bool isChild) => isChild ? forChild : forParent;
}

typedef NewsItem = ({String key, NewsKind kind, String childId});

/// 이보다 오래된 일은 알리지 않는다.
const newsWindow = Duration(days: 3);

/// 하트 문서들의 [data]에서 이 폰에 알릴 만한 일을 모두 뽑는다. [me]는 이 폰을 쓰는 사람.
List<NewsItem> newsIn(Iterable<Map<String, dynamic>> data,
    {required bool isChild, required String me, required DateTime now}) {
  final from = now.subtract(newsWindow);
  final out = <String, NewsItem>{};
  for (final doc in data) {
    Iterable<Map> rows(String table) =>
        (doc[table] is List ? doc[table] as List : const [])
            .whereType<Map>()
            .where((r) => r['deletedAt'] == null && r['id'] is String && r['childId'] is String);
    bool fresh(Map r, String field) {
      final d = r[field] is String ? DateTime.tryParse(r[field] as String) : null;
      return d != null && !d.isBefore(from);
    }

    void add(Map r, NewsKind kind, String key) =>
        out[key] = (key: key, kind: kind, childId: r['childId'] as String);

    for (final n in rows('heartNotes')) {
      final id = n['id'] as String;
      final other = n['author'] != me;
      final made = fresh(n, 'date'); // 옛 글을 고친 것은 새 글이 아니다
      switch (n['kind']) {
        case 'did' when !isChild && other && made:
          add(n, NewsKind.task, id);
        case 'praise' when isChild && other && made:
          add(n, NewsKind.praise, id);
        case 'ticket' when isChild && other && made:
          add(n, NewsKind.ticket, id);
        case 'comment' when other && made:
          add(n, NewsKind.talk, id);
        case 'ask' || 'idea':
          final ask = Ask.decode(id, '${n['author']}', now, '${n['message']}');
          if (ask == null) continue;
          final kind = n['kind'] == 'ask' ? NewsKind.wish : NewsKind.idea;
          if (ask.status == AskStatus.wait) {
            // 아이가 물어본 소원은 부모에게만, 바라는 점은 모두에게
            if (other && made && (kind == NewsKind.idea || !isChild)) add(n, kind, id);
          } else if (ask.answeredBy != me &&
              fresh(n, 'updatedAt') &&
              (kind == NewsKind.idea || isChild)) {
            add(n, kind, ask.mark);
          }
      }
    }
    if (isChild) {
      for (final l in rows('heartLedger')) {
        if (l['source'] == 'praise' && l['editedBy'] != me && fresh(l, 'updatedAt')) {
          add(l, NewsKind.praise, _heartKey(l['id'] as String, '${l['refId']}'));
        }
      }
    } else {
      for (final c in rows('heartChecks')) {
        final none = '${c['taskId']}'.endsWith(noneOf('')); // '숙제가 없었어요'
        if (c['editedBy'] == AppSettings.childRole && !none && fresh(c, 'date')) {
          add(c, NewsKind.task, c['id'] as String);
        }
      }
      for (final a in rows('heartActivities')) {
        if (fresh(a, 'date')) add(a, NewsKind.story, a['id'] as String);
      }
    }
    for (final o in rows('wishOrders')) {
      final status = o['status'];
      final game = '${o['wishId']}'.startsWith('spin_');
      final tell = isChild
          // 이미 준 등급 보상을 쿠폰함에서 치운 것은 소식이 아니다.
          ? const {'done', 'rejected'}.contains(status) &&
                o['decidedBy'] != me &&
                !(status == 'rejected' && '${o['id']}'.startsWith('tc_'))
          : status == 'asked' || (status == 'requested' && !game);
      if (tell && fresh(o, 'updatedAt')) add(o, NewsKind.wish, '${o['id']}_$status');
    }
  }
  return out.values.toList();
}

/// 하트 장부 줄의 소식 이름. 뒤에 칭찬 카드 id를 붙여, 카드와 같이 온 하트인지 알아본다.
String _heartKey(String id, String card) => 'h:$id:$card';

/// 새 소식을 아이마다 알림 한 줄씩으로 묶는다. 반환: 아이 id → 글
Map<String, List<String>> newsLines(Iterable<NewsItem> fresh, {required bool isChild}) {
  final out = <String, List<String>>{};
  final byChild = <String, List<NewsItem>>{};
  for (final n in fresh) {
    byChild.putIfAbsent(n.childId, () => []).add(n);
  }
  byChild.forEach((child, items) {
    int count(NewsKind k) => items.where((n) => n.kind == k && !n.key.startsWith('h:')).length;
    final cards = {for (final n in items) if (n.kind == NewsKind.praise) n.key};
    // 새 카드와 같이 온 하트는 카드 한 줄로 충분하다. 나중에 따로 준 하트만 알린다.
    final hearts = items.any((n) => n.key.startsWith('h:') && !cards.contains(n.key.split(':').last));
    final lines = [
      for (final k in NewsKind.values)
        if (count(k) case final n when n > 0)
          if (isChild)
            switch (k) {
              NewsKind.praise => '칭찬 카드가 $n장 왔어. 열어 봐!',
              NewsKind.ticket => '특별 뽑기권을 $n장 받았어!',
              NewsKind.talk => '댓글이 $n개 달렸어.',
              NewsKind.wish => '소원에 답이 왔어.',
              _ => '앱에 바라는 점에 새 소식이 있어.',
            }
          else
            switch (k) {
              NewsKind.task => '할 일을 $n개 했어요.',
              NewsKind.story => '이야기를 $n개 썼어요.',
              NewsKind.talk => '댓글이 $n개 달렸어요.',
              NewsKind.wish => '소원을 $n개 부탁했어요.',
              _ => '앱에 바라는 점에 새 소식이 있어요.',
            },
      if (hearts) '칭찬 카드에 하트가 왔어!',
    ];
    if (lines.isNotEmpty) out[child] = lines;
  });
  return out;
}

/// 이 폰의 소식 알림 설정. 동기화하지 않는다.
class NewsSettings {
  const NewsSettings({
    this.on = true,
    this.off = const {},
    this.quiet = true,
    this.quietFrom = 21 * 60 + 30,
    this.quietTo = 7 * 60 + 30,
  });
  final bool on;

  /// 끈 종류
  final Set<NewsKind> off;

  /// 조용한 시간. 하루의 분(0~1439)이고, 시작이 끝보다 늦으면 다음 날까지다.
  final bool quiet;
  final int quietFrom, quietTo;

  static const _on = 'newsOn', _off = 'newsOff', _quiet = 'newsQuiet';
  static const _from = 'newsQuietFrom', _to = 'newsQuietTo';

  factory NewsSettings.load(SharedPreferences p) {
    const d = NewsSettings();
    final off = p.getStringList(_off) ?? const [];
    return NewsSettings(
      on: p.getBool(_on) ?? d.on,
      off: {for (final k in NewsKind.values) if (off.contains(k.name)) k},
      quiet: p.getBool(_quiet) ?? d.quiet,
      quietFrom: p.getInt(_from) ?? d.quietFrom,
      quietTo: p.getInt(_to) ?? d.quietTo,
    );
  }

  Future<void> save(SharedPreferences p) async {
    await p.setBool(_on, on);
    await p.setStringList(_off, [for (final k in off) k.name]);
    await p.setBool(_quiet, quiet);
    await p.setInt(_from, quietFrom);
    await p.setInt(_to, quietTo);
  }

  NewsSettings copyWith({bool? on, Set<NewsKind>? off, bool? quiet, int? quietFrom, int? quietTo}) =>
      NewsSettings(
        on: on ?? this.on,
        off: off ?? this.off,
        quiet: quiet ?? this.quiet,
        quietFrom: quietFrom ?? this.quietFrom,
        quietTo: quietTo ?? this.quietTo,
      );

  bool isQuiet(DateTime t) {
    if (!quiet || quietFrom == quietTo) return false;
    final m = t.hour * 60 + t.minute;
    return quietFrom < quietTo ? m >= quietFrom && m < quietTo : m >= quietFrom || m < quietTo;
  }

  /// 다음 확인까지 쉴 시간. 15~17분 사이에서 매번 무작위로 뽑고,
  /// 조용한 시간에 걸리면 끝난 뒤 2분 안(무작위)으로 미룬다.
  Duration nextCheck(DateTime now, Random random) {
    final jitter = Duration(seconds: random.nextInt(121));
    final next = now.add(const Duration(minutes: 15) + jitter);
    if (!isQuiet(next)) return next.difference(now);
    var end = DateTime(next.year, next.month, next.day, quietTo ~/ 60, quietTo % 60);
    if (!end.isAfter(next)) {
      end = DateTime(next.year, next.month, next.day + 1, quietTo ~/ 60, quietTo % 60);
    }
    return end.add(jitter).difference(now);
  }
}
