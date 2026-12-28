import 'dart:math';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/services/family_news.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/services/heart_sync.dart';
import 'package:son_allowance_app/services/news_watch.dart';

const _kid = AppSettings.childRole;

void main() {
  late AppDatabase db;
  late HeartService s;
  final now = DateTime.now();

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.upsertChild(ChildrenCompanion.insert(id: 'k', name: '첫째'));
    s = HeartService(db);
  });
  tearDown(() => db.close());

  /// 가족 폰이 올린 문서 모양 그대로 읽는다.
  Future<List<NewsItem>> news(String me) async => newsIn(
        [for (final d in (await HeartSync.buildBuckets(db)).values) d['data'] as Map<String, dynamic>],
        isChild: me == _kid,
        me: me,
        now: now,
      );
  Future<List<String>?> lines(String me) async =>
      newsLines(await news(me), isChild: me == _kid)['k'];

  test('부모 폰: 아이가 한 일을 묶어서 알린다', () async {
    await s.check('k', now, 't1', by: _kid);
    await s.check('k', now, 't2', by: _kid);
    await s.check('k', now, noneOf('t3'), by: _kid); // 숙제가 없었어요
    await s.check('k', now, 't4', by: '엄마', isParent: true); // 부모가 고친 것
    await s.addDid('k', now, message: '동생 돕기', by: _kid);
    final idea = await s.saveAsk('k', AskKind.idea, '비밀 글', by: _kid);
    await s.saveAsk('k', AskKind.wish, '비밀 소원', by: _kid);
    await s.addComment('k', idea, '비밀 댓글', by: _kid, isParent: false);
    final text = await lines('아빠');
    expect(text, [
      '할 일을 3개 했어요.',
      '댓글이 1개 달렸어요.',
      '소원을 1개 부탁했어요.',
      '앱에 바라는 점에 새 소식이 있어요.',
    ]);
    expect(text!.join(), isNot(contains('비밀'))); // 잠금 화면에 내용이 뜨지 않는다
    expect(await news(_kid), isEmpty); // 내가 한 일은 내게 알리지 않는다
  });

  test('아이 폰: 부모가 보낸 것을 알린다. 카드와 같이 온 하트는 한 줄이다', () async {
    final card = await s.praise('k', message: '잘했어', hearts: 3, by: '엄마');
    await s.addSpinStarters(by: '엄마');
    await s.giveTickets('k', 2, words: '고마워서', by: '아빠');
    expect(await lines(_kid), ['칭찬 카드가 1장 왔어. 열어 봐!', '특별 뽑기권을 2장 받았어!']);
    expect(await news('아빠'), isEmpty);

    // 하트 없이 보낸 카드에 나중에 하트를 주면 하트만 알린다.
    final plain = await s.praise('k', message: '고마워', hearts: 0, by: '엄마');
    final seen = {for (final n in await news(_kid)) n.key};
    await s.setPraiseHearts(plain, 2, by: '엄마');
    await s.setPraiseHearts(card, 5, by: '엄마'); // 이미 알린 하트의 수를 고친 것
    final fresh = (await news(_kid)).where((n) => !seen.contains(n.key));
    expect(newsLines(fresh, isChild: true)['k'], ['칭찬 카드에 하트가 왔어!']);
  });

  test('바라는 점은 상태가 바뀔 때마다 한 번씩 알린다', () async {
    final id = await s.saveAsk('k', AskKind.idea, '스티커', by: _kid);
    expect(await news(_kid), isEmpty);
    await s.answerAsk(id, AskStatus.later, by: '아빠');
    final a = await news(_kid);
    await s.answerAsk(id, AskStatus.yes, by: '아빠');
    final b = await news(_kid);
    expect((a.single.key == b.single.key, b.single.kind), (false, NewsKind.idea));
    expect(await news('아빠'), isEmpty);
    expect(await news('엄마'), hasLength(1));
  });

  test('소원: 신청은 부모에게, 들어준 것은 아이에게. 지운 것과 오래된 것은 알리지 않는다', () async {
    Map<String, dynamic> order(String id, String status, {String wish = 'w', int days = 0, bool del = false}) {
      final at = now.subtract(Duration(days: days)).toIso8601String();
      return {
        'id': id, 'childId': 'k', 'wishId': wish, 'status': status, 'requestedAt': at, //
        'decidedBy': '엄마', 'updatedAt': at, 'deletedAt': del ? at : null,
      };
    }

    final data = [
      {
        'wishOrders': [
          order('1', 'requested'),
          order('2', 'requested', wish: 'spin_gift'), // 게임에서 나와 쿠폰함에 있는 것
          order('3', 'asked', wish: 'spin_gift'),
          order('4', 'done'),
          order('5', 'requested', days: 5),
          order('6', 'requested', del: true),
          '깨진 줄',
        ],
      },
    ];
    Set<String> keys(bool child) => {
          for (final n in newsIn(data, isChild: child, me: child ? _kid : '아빠', now: now)) n.key,
        };
    expect(keys(false), {'1_requested', '3_asked'});
    expect(keys(true), {'4_done'});
  });

  test('조용한 시간: 기본은 밤 9시 30분부터 아침 7시 30분까지', () {
    const d = NewsSettings();
    bool q(NewsSettings s, int h, int m) => s.isQuiet(DateTime(2026, 12, 28, h, m));
    expect([q(d, 21, 29), q(d, 21, 30), q(d, 0, 0), q(d, 7, 29), q(d, 7, 30)],
        [false, true, true, true, false]);
    final day = d.copyWith(quietFrom: 9 * 60, quietTo: 14 * 60);
    expect([q(day, 8, 59), q(day, 9, 0), q(day, 14, 0), q(day, 23, 0)], [false, true, false, false]);
    expect(q(d.copyWith(quiet: false), 23, 0), isFalse);
    expect(q(d.copyWith(quietTo: d.quietFrom), 23, 0), isFalse);
  });

  test('다음 확인은 15~17분 사이에서 매번 다르고, 조용한 시간이면 아침으로 미룬다', () {
    const d = NewsSettings();
    final r = Random(1);
    final day = [for (var i = 0; i < 200; i++) d.nextCheck(DateTime(2026, 12, 28, 12), r).inSeconds];
    expect(day.every((x) => x >= 900 && x <= 1020), isTrue);
    expect(day.toSet().length, greaterThan(50));
    for (final from in [DateTime(2026, 12, 31, 21, 20), DateTime(2027, 1, 1, 3), DateTime(2027, 1, 1, 7, 10)]) {
      final at = from.add(d.nextCheck(from, r));
      expect(at.isBefore(DateTime(2027, 1, 1, 7, 30)), isFalse, reason: '$from');
      expect(at.isAfter(DateTime(2027, 1, 1, 7, 32)), isFalse, reason: '$from');
    }
  });

  test('설정은 저장했다가 그대로 읽는다', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    expect(NewsSettings.load(p).quietFrom, 21 * 60 + 30);
    await const NewsSettings(on: false, off: {NewsKind.talk}, quiet: false, quietFrom: 1, quietTo: 2)
        .save(p);
    final s = NewsSettings.load(p);
    expect((s.on, s.off.single, s.quiet, s.quietFrom, s.quietTo), (false, NewsKind.talk, false, 1, 2));
  });

  test('앱을 내려놓으면 폰에 있는 소식을 본 것으로 적는다', () async {
    SharedPreferences.setMockInitialValues({'deviceOwner': '아빠'});
    final p = await SharedPreferences.getInstance();
    await NewsWatch.opened(p);
    expect(p.getInt('newsOpenAt'), isNotNull);
    await s.check('k', now, 't1', by: _kid);
    await NewsWatch.closing(p, db);
    expect(p.getInt('newsOpenAt'), isNull);
    expect(p.getStringList('newsSeen'), [for (final n in await news('아빠')) n.key]);
  });
}
