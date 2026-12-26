import 'dart:math';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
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
        .insert(HeartTasksCompanion.insert(
          id: id,
          childId: 'k',
          taskGroup: 'power',
          power: const Value(4),
          title: title,
          startedAt: Value(DateTime(2026)),
        ));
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
        childId: 'k', questionId: q, correct: i == 0, firstTry: true, reward: 0, editedBy: '아들');
    }
    expect(await quiz(), TicketGain.got);
    expect(await quiz(), isNull);
    expect(await left(), hasLength(2));
    expect(HeartRules.ticketsPerWeek, 3);
  });
}
