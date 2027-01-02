import 'dart:math';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/coupon_levels.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/services/heart_service.dart';

/// 늘 같은 칸
class _Always implements Random {
  @override
  int nextInt(int max) => 1;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

void main() {
  late AppDatabase db;
  late HeartService s;
  final monday = DateTime(2026, 12, 21, 15);
  DateTime day(int i) => monday.add(Duration(days: i));
  Future<TicketGain?> earn(String what, int i) => s.earnTicket('k', what, by: '아들', now: day(i));
  Future<void> spin(int i) => s.spin('k', by: '아들', random: _Always(), now: day(i));
  Future<List<HeartNote>> left() async => HeartService.unusedTickets(
    (await db.select(db.heartNotes).get()).where((n) => n.kind == 'ticket' && n.deletedAt == null),
    await db.select(db.wishOrders).get(),
  );
  final refused = throwsA(isA<HeartRefused>());

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    s = HeartService(db);
  });
  tearDown(() => db.close());

  test('한 게임은 다른 게임을 모두 할 때까지 다시 할 수 없다', () async {
    await s.addSpinStarters(by: '엄마');
    const games = {'a', 'b', 'c'};
    Future<void> play(String g, int week) =>
        s.spin('k', by: '아들', random: _Always(), now: day(week * 7), game: g, games: games);
    Future<Set<String>> played() async =>
        HeartService.playedGames(await db.select(db.heartNotes).get(), games);

    await play('a', 0);
    await expectLater(play('a', 0), refused);
    expect(await db.select(db.wishOrders).get(), hasLength(1), reason: '막히면 횟수를 쓰지 않는다');
    await play('b', 0);
    expect(await played(), {'a', 'b'});
    await expectLater(play('a', 1), refused, reason: '주가 바뀌어도 이어진다');
    await play('c', 1);
    expect(await played(), isEmpty, reason: '모두 했으니 전부 다시 열린다');
    await play('c', 1);
    expect(await played(), {'c'});

    // 부모 체험에서는 막지 않는다.
    final free = HeartService(db, spinsPerWeek: 9999);
    await free.spin('k', by: '아들', now: day(7), game: 'c', games: games);
  });

  group('뽑기 초기화 쿠폰', () {
    const games = {'a', 'b', 'c'};
    Future<void> play(String g, int i) =>
        s.spin('k', by: '아들', random: _Always(), now: day(i), game: g, games: games);
    Future<Set<String>> played() async =>
        HeartService.playedGames(await db.select(db.heartNotes).get(), games);
    Future<String> coupon(String id, [String title = resetCoupon]) async {
      await db
          .into(db.wishOrders)
          .insert(
            WishOrdersCompanion.insert(
              id: id,
              childId: 'k',
              wishId: HeartService.spinGift,
              titleAtOrder: title,
              priceAtOrder: 0,
              requestedAt: Value(day(0)),
              editedBy: const Value('아들'),
            ),
          );
      return id;
    }

    setUp(() => s.addSpinStarters(by: '엄마'));

    test('선물 목록에 늘 하나 들어 있다', () {
      expect(HeartService.spinSlots(const []).where((x) => x.title == resetCoupon), hasLength(1));
    });

    test('쓰면 잠긴 게임이 모두 열리고, 횟수는 그대로고, 한 번만 쓴다', () async {
      final id = await coupon('c1');
      await expectLater(
        s.useReset(id, games, by: '아들', now: day(0)),
        refused,
        reason: '잠긴 게임이 없으면 아낀다',
      );
      await play('a', 0);
      await expectLater(play('a', 0), refused);
      await s.useReset(id, games, by: '아들', now: day(0).add(const Duration(minutes: 1)));
      expect(await played(), isEmpty);
      expect(await left(), isEmpty);
      await expectLater(s.useReset(id, games, by: '아들', now: day(0)), refused);
    });

    test('합치면 단계마다 뽑기가 한 번씩 더 붙고 한도에 들지 않는다', () async {
      final a = await coupon('c1'), b = await coupon('c2');
      final up = await s.mergeCouponPair('k', a, b, by: '아들', now: day(0));
      final o = (await db.select(db.wishOrders).get()).firstWhere((o) => o.id == up);
      expect((o.isReset, o.level), (true, 2));
      await s.useReset(up, games, by: '아들', now: day(0));
      expect(await left(), hasLength(1));
      expect(await earn('x', 0), TicketGain.got);
    });

    test('히든은 그 주 일요일까지 잠그지 않고, 다음 주에는 새 바퀴로 시작한다', () async {
      await play('a', 0);
      final id = await coupon('c5', '히든 이번 주 자유 뽑기');
      await s.useReset(id, games, by: '아들', now: day(1));
      expect(await left(), hasLength(4));
      for (final i in [1, 2, 6, 6]) {
        await play('a', i);
      }
      expect(await played(), isEmpty);
      await play('a', 7);
      expect(await played(), {'a'});
      await expectLater(play('a', 7), refused);
    });
  });

  test('서로 다른 같은 단계 두 장을 섞으면 같은 단계의 다른 쿠폰 한 장이 나온다', () async {
    await s.addSpinStarters(by: '엄마');
    var n = 0;
    Future<String> put(String title, {int discount = 0, String id = ''}) async {
      id = id.isEmpty ? 'p${n++}' : id;
      await db
          .into(db.wishOrders)
          .insert(
            WishOrdersCompanion.insert(
              id: id,
              childId: 'k',
              wishId: discount > 0 ? HeartService.spinCoupon : HeartService.spinGift,
              titleAtOrder: title,
              priceAtOrder: discount,
              status: Value(discount > 0 ? 'coupon' : 'requested'),
            ),
          );
      return id;
    }

    Future<WishOrder> mix(String a, String b, [Random? r]) =>
        s.mixCoupons('k', a, b, by: '아들', random: r);
    const pairs = {
      1: ('간식 하나 고르기', '댄스타임 10분'),
      2: ('간식 세 개 고르기', '댄스타임 20분'),
      3: ('간식 파티', '댄스타임 40분'),
      4: ('배달 주문 메뉴 정하기', '온 가족 댄스타임 40분'),
      5: ('히든 온 가족 외식', '히든 우리 집 댄스 파티'),
    };
    for (final MapEntry(key: level, value: (x, y)) in pairs.entries) {
      final seen = <String>{};
      for (var i = 0; i < 60; i++) {
        final got = await mix(await put(x), await put(y), Random(i));
        expect(got.level, level, reason: got.titleAtOrder);
        expect({x, y}, isNot(contains(got.titleAtOrder)));
        seen.add(got.titleAtOrder);
      }
      expect(seen.length, 8, reason: '선물 7개와 초기화, 할인권 2개에서 넣은 두 장을 뺀다');
    }
    // 할인권도 섞인다.
    expect((await mix(await put('하트 3개 할인권', discount: 3), await put('간식 하나 고르기'))).level, 1);

    final a = await put('간식 하나 고르기'), a2 = await put('간식 하나 고르기');
    await expectLater(mix(a, a2), refused, reason: '똑같은 두 장은 합치기로');
    await expectLater(mix(a, await put('댄스타임 20분')), refused, reason: '단계가 다르다');
    await expectLater(mix(a, await put('치킨', id: 'tc_k_x')), refused, reason: '저축 등급 보상');
    final asked = await put('댄스타임 10분');
    await s.askGift(asked, by: '아들');
    await expectLater(mix(a, asked), refused, reason: '부탁해 둔 쿠폰');
    final ok = await put('차에서 들을 노래 정하기');
    await mix(a, ok);
    await expectLater(mix(a, ok), refused, reason: '이미 섞은 쿠폰');
  });

  test('하트로 뽑기권을 산다: 정한 값만큼 빠지고, 한도에 안 들고, 모자라면 못 산다', () async {
    Future<void> buy(int n, [int i = 0]) => s.buyTickets('k', n, by: '아들', now: day(i));
    await s.praise('k', message: '잘했어', hearts: 155, by: '엄마');
    await expectLater(buy(1), refused, reason: '게임이 꺼져 있다');
    await s.addSpinStarters(by: '엄마');
    var have = 155, tickets = 0;
    for (final (n, price) in [(1, 20), (2, 30), (3, 40), (5, 50)]) {
      await buy(n);
      expect(await s.balance('k'), have -= price);
      expect(await left(), hasLength(tickets += n));
    }
    await expectLater(buy(1), refused);
    expect((await s.balance('k'), (await left()).length), (15, 11), reason: '못 사면 그대로다');
    expect(await earn('a', 0), TicketGain.got, reason: '스스로 받는 한도는 그대로');
    for (var i = 0; i < 2 + 12; i++) {
      await spin(0);
    }
    await expectLater(spin(0), refused);
  });

  test('새 게임이 생기기 전에 돈 바퀴는 그대로 인정한다', () async {
    HeartNote n(String g, DateTime at) => HeartNote(
      id: '$g$at',
      childId: 'k',
      kind: 'game',
      message: g,
      date: at,
      author: '',
      updatedAt: at,
    );
    final old = [n('a', DateTime(2026, 12, 1)), n('b', DateTime(2026, 12, 2))];
    expect(HeartService.playedGames(old, {'a', 'b', 'mine'}), isEmpty);
    expect(
      HeartService.playedGames(
        [...old, n('a', DateTime(2027, 2)), n('b', DateTime(2027, 2, 2))],
        {'a', 'b', 'mine'},
      ),
      {'a', 'b'},
    );
  });

  test('저축 등급 보상은 등급마다 한 번만 쿠폰함에 들어간다', () async {
    await db
        .into(db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            id: 't1',
            childId: 'k',
            flow: 'income',
            category: '정기용돈',
            amount: 36000,
            date: day(0),
          ),
        );
    await db
        .into(db.tiers)
        .insert(
          TiersCompanion.insert(
            id: 'x0',
            kind: 'savings',
            sortOrder: 1,
            threshold: 0,
            title: '흙',
            icon: 'x',
          ),
        );
    for (final (id, at) in [('x1', 30000), ('x2', 90000)]) {
      await db
          .into(db.tiers)
          .insert(
            TiersCompanion.insert(
              id: id,
              kind: 'savings',
              sortOrder: 2,
              threshold: at,
              title: id,
              icon: 'x',
              reward: Value('보상 $id'),
            ),
          );
    }
    Future<List<WishOrder>> box() => db.select(db.wishOrders).get();
    await s.giveTierCoupons('k');
    await s.giveTierCoupons('k');
    final o = (await box()).single;
    expect((o.id, o.titleAtOrder, o.status, o.isTier), ('tc_k_x1', '보상 x1', 'requested', true));
    // 아이가 부탁하고 부모가 들어준 뒤에도 다시 생기지 않는다.
    await s.askGift(o.id, by: '아들');
    expect((await box()).single.status, 'asked');
    await s.fulfillWish(o.id, by: '아빠');
    await s.giveTierCoupons('k');
    expect((await box()).single.status, 'done');
    // 뽑기 횟수를 쓴 것으로 세지 않는다.
    await s.addSpinStarters(by: '엄마');
    await spin(0);
    await spin(0);
    await expectLater(spin(0), refused);
  });

  test('게임을 켜지 않은 가족에게는 뽑기권이 생기지 않는다', () async {
    expect(await earn('math.play.nines', 0), isNull);
    expect(await left(), isEmpty);
  });

  test('하루 1장·일주일 3장, 같은 놀이로는 한 번만', () async {
    await s.addSpinStarters(by: '엄마');
    expect(await earn('a', 0), TicketGain.got);
    expect(await earn('a', 0), isNull);
    expect(await earn('b', 0), TicketGain.dayFull);
    expect(await earn('a', 1), isNull); // 다음 날에도 같은 놀이는 안 된다
    expect(await earn('b', 1), TicketGain.got); // 못 받은 놀이는 다른 날 받을 수 있다
    expect(await earn('c', 2), TicketGain.got);
    expect(await earn('d', 3), TicketGain.weekFull);
    expect(await earn('d', 7), TicketGain.got);
    expect(await left(), hasLength(4)); // 안 쓴 것은 다음 주에도 남는다
  });

  test('직접 한 판은 이긴 친구의 선물로 바뀌고, 쓴 횟수는 그대로다', () async {
    await s.addSpinStarters(by: '엄마');
    String? id;
    await s.spin('k', by: '아들', random: _Always(), now: day(0), saved: (v) => id = v);
    Future<WishOrder> row() async => (await db.select(db.wishOrders).get()).single;
    await s.changeSpin(id!, const SpinSlot('간식', 'wish_gift'), by: '아들');
    expect(((await row()).titleAtOrder, (await row()).status), ('간식', 'requested'));
    await s.changeSpin(id!, const SpinSlot('할인권', 'ticket', 5), by: '아들');
    final o = await row();
    expect((o.wishId, o.priceAtOrder, o.status), (HeartService.spinCoupon, 5, 'coupon'));
    await spin(0);
    await expectLater(spin(0), refused);
  });

  test('안내가 쓰는 규칙은 실제로 주는 규칙과 같다', () async {
    await s.addSpinStarters(by: '엄마');
    Future<TicketGain> chance(int i, {bool daily = true}) async => HeartService.ticketChance(
      (await db.select(db.heartNotes).get()).where((n) => n.kind == 'ticket'),
      day(i),
      daily: daily,
    );
    await s.giveTickets('k', 3, by: '아빠', now: day(0));
    expect(await chance(0), TicketGain.got);
    await earn('a', 0);
    expect(await chance(0), TicketGain.dayFull);
    expect(await chance(0, daily: false), TicketGain.got);
    expect(await chance(1), TicketGain.got);
    await earn('b', 1);
    await earn('c', 2);
    expect(await chance(3), TicketGain.weekFull);
    expect(await chance(3, daily: false), TicketGain.weekFull);
    expect(await chance(7), TicketGain.got);
  });

  test('특별 뽑기권: 한도와 따로 세고, 다른 뽑기권처럼 한 번씩 쓴다', () async {
    await expectLater(
      s.giveTickets('k', 1, by: '아빠', now: day(0)),
      refused,
      reason: '게임이 꺼져 있다',
    );
    await s.addSpinStarters(by: '엄마');
    await s.giveTickets('k', 3, words: '동생을 도와줘서 고마워', by: '아빠', now: day(0));
    await s.giveTickets('k', 1, by: '엄마', now: day(0));
    expect(await left(), hasLength(4));
    expect({for (final t in await left()) HeartService.giftBundle(t)}, hasLength(2));
    expect(
      HeartService.giftWords((await left()).firstWhere((t) => t.author == '아빠')),
      '동생을 도와줘서 고마워',
    );
    for (final (i, what) in ['a', 'b', 'c'].indexed) {
      expect(await earn(what, i), TicketGain.got, reason: '스스로 받는 3장은 그대로');
    }
    expect(await earn('d', 3), TicketGain.weekFull);
    for (var i = 0; i < 2 + 7; i++) {
      await spin(4);
    }
    expect(await left(), isEmpty);
    await expectLater(spin(4), refused);
  });

  test('무료 횟수를 먼저 쓰고 뽑기권을 쓴다. 미룬 선물은 뽑기권을 돌려준다', () async {
    await s.addSpinStarters(by: '엄마');
    await earn('a', 0);
    await spin(0);
    await spin(0);
    expect(await left(), hasLength(1));
    await spin(0);
    expect(await left(), isEmpty);
    await expectLater(spin(0), refused);
    final used = (await db.select(db.wishOrders).get()).singleWhere(
      (o) => o.id.startsWith('spint_'),
    );
    await s.rejectWish(used.id, by: '엄마');
    expect(await left(), hasLength(1));
    await spin(0);
    await expectLater(spin(0), refused);
    expect(await s.balance('k'), 0); // 하트는 생기지도 줄지도 않는다
  });

  test('Brilliant는 오늘 아이가 체크할 때만 받고, 해제하면 거둔다', () async {
    await s.addSpinStarters(by: '엄마');
    Future<void> task(String id, String title) => db
        .into(db.heartTasks)
        .insert(
          HeartTasksCompanion.insert(
            id: id,
            childId: 'k',
            taskGroup: 'power',
            power: const Value(4),
            title: title,
            startedAt: Value(DateTime(2026)),
          ),
        );
    await task('t', 'Brilliant 즐기기');
    await task('u', '골고루 먹기');
    expect(await s.check('k', monday, 'u', now: monday), isNull);
    expect(await s.check('k', monday, 't', isParent: true, now: monday), isNull);
    expect(await s.check('k', monday, 't', now: monday), TicketGain.got);
    await s.uncheck('k', monday, 't', now: monday);
    expect(await left(), isEmpty);
    expect(await s.check('k', monday, 't', now: monday), TicketGain.got);
    await spin(0);
    await spin(0);
    await spin(0);
    await s.uncheck('k', monday, 't', now: monday);
    expect(await s.check('k', monday, 't', now: monday), isNull); // 이미 쓴 것은 다시 안 생긴다
    await expectLater(spin(0), refused);
  });

  test('퀴즈 3문제를 다 풀면 틀렸어도 받고, 하루 한도와 따로 센다', () async {
    await s.addSpinStarters(by: '엄마');
    final now = DateTime.now();
    Future<TicketGain?> quiz() => s.earnQuizTicket('k', perWeek: 3, by: '아들', now: now);
    await s.earnTicket('k', 'a', by: '아들', now: now);
    for (final (i, q) in ['q1', 'q2', 'q3'].indexed) {
      expect(await quiz(), isNull);
      await db.recordQuizAnswer(
        childId: 'k',
        questionId: q,
        correct: i == 0,
        firstTry: true,
        reward: 0,
        editedBy: '아들',
      );
    }
    expect(await quiz(), TicketGain.got);
    expect(await quiz(), isNull);
    expect(await left(), hasLength(2));
    expect(HeartRules.ticketsPerWeek, 3);
  });
}
