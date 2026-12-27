import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/services/export_import_service.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/services/heart_service.dart';

/// 하트: 할 일은 기록만, 하트는 칭찬 카드로만. 소원·정정·백업.
void main() {
  test('가족회의 준비는 금요일 저녁 6시부터 일요일까지', () {
    expect(isMeetingTime(DateTime(2026, 12, 25, 17, 59)), false); // 금
    expect(isMeetingTime(DateTime(2026, 12, 25, 18)), true);
    expect(isMeetingTime(DateTime(2026, 12, 27, 23)), true); // 일
    expect(isMeetingTime(DateTime(2026, 12, 28, 9)), false); // 월
  });

  test('고른 자랑의 숫자는 지금 것으로 바뀌고, 쓴 말은 남는다', () {
    const old = WeekPitch(
        picks: ['방 정리하기 5번 중 3번', '밥 잘 먹기 2번', '줄넘기 2번'],
        powers: {'방 정리하기 5번 중 3번': 1},
        why: {'방 정리하기 5번 중 3번': '혼자 했어요'});
    const now = {'방 정리하기': '방 정리하기 6번 중 4번', '밥 잘 먹기': '밥 잘 먹기 6번 중 6번'};
    final p = old.renew(now);
    expect(p.picks, ['방 정리하기 6번 중 4번', '밥 잘 먹기 6번 중 6번', '줄넘기 2번']);
    expect((p.powers.values.single, p.why['방 정리하기 6번 중 4번']), (1, '혼자 했어요'));
    expect(timesOf(p.picks.first), (total: 6, done: 4));
    expect(timesOf('줄넘기 2번'), null);
  });

  test('한 주 정리는 질문만 건네고, 숫자가 바뀐 자랑에도 그 질문을 찾는다', () {
    const report = WeekReport(headline: '이번 주', questions: {'줄넘기 6번 중 3번': '어떻게 했어?'});
    expect(report.questionFor('줄넘기 6번 중 4번'), '어떻게 했어?');
    expect(report.questionFor('방 정리'), null);
    const pitch = WeekPitch(picks: ['가']);
    expect(pitch.ready, isFalse, reason: '고르기만 해서는 준비가 끝나지 않는다');
    expect(pitch.explain('가', '내가 했어').ready, isTrue);
    expect(WeekPitch.decode(pitch.toggleShow('꾸준히 한 일').encode()).show, ['꾸준히 한 일']);
    expect(WeekReport.decode(report.encode())!.encode(), report.encode());
    expect(WeekReport.decode('x'), null);
  });

  test('보낸 칭찬 카드의 하트를 나중에 고친다', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.upsertChild(ChildrenCompanion.insert(id: 'z', name: '첫째'));
    final s = HeartService(db);
    final day = DateTime(2026, 3, 4, 20);
    final id = await s.praise('z', message: '끝까지 했구나', by: '아빠', now: day);
    // 두 부모가 각자 주어도 한 번만 들어간다.
    await s.setPraiseHearts(id, 3, by: '아빠');
    await s.setPraiseHearts(id, 3, by: '엄마');
    expect(await s.balance('z'), 3);
    final row = (await s.ledger('z')).single;
    expect((row.id, row.date, row.refId), ('hl_$id', day, id)); // 카드를 준 주에 센다
    await s.setPraiseHearts(id, 1, by: '엄마');
    expect(await s.balance('z'), 1);
    await s.setPraiseHearts(id, 0, by: '엄마');
    expect(await s.ledger('z'), isEmpty);
    await s.setPraiseHearts(id, 5, by: '엄마');
    await s.fix('z', -4, reason: '씀', by: '아빠');
    await expectLater(s.setPraiseHearts(id, 2, by: '아빠'), throwsA(isA<HeartRefused>()));
    expect(await s.balance('z'), 1);
  });

  test('가족회의 고르기: 예전 기록도 읽고, 힘 순서로 말한다', () {
    final old = WeekPitch.decode('{"say":"안녕","picks":["가"]}');
    expect(old.picks, ['가']);
    expect(old.powerOf('가'), isNull);
    final p = old.toggle('나', 4)!.toggle('다', 1)!;
    expect(p.ordered, ['다', '나', '가']);
    expect(WeekPitch.decode(p.encode()), p);
    expect(p.toggle('나', 4)!.powers, {'다': 1});
    var full = const WeekPitch();
    for (var i = 0; i < WeekPitch.most; i++) {
      full = full.toggle('$i', null)!;
    }
    expect(full.toggle('더', null), isNull);
  });

  test('가족회의: 부모의 칭찬 글은 자랑에서 빠져 카드로 옮겨진다', () {
    const old = WeekPitch(picks: ['방 정리 3번', '끝까지 했구나'], powers: {'끝까지 했구나': 4});
    final p = old.splitCards({'끝까지 했구나': 'c1'});
    expect([p.picks, p.cards], [['방 정리 3번'], ['c1']]);
    expect(p.powers, isEmpty);
  });

  test('댓글: 답글은 그 댓글 아래에 시간 순서로 모인다', () {
    StoryComment c(String id, int h, [String? to]) => StoryComment(
        id: id, storyId: 's', author: '아빠', text: id, date: DateTime(2026, 1, 1, h), replyTo: to);
    final t = threads([c('b', 2), c('a2', 4, 'a1'), c('a1', 3, 'a'), c('a', 1)]);
    expect([for (final x in t) x.top.id], ['a', 'b']);
    expect([for (final r in t.first.replies) r.id], ['a1', 'a2']);
  });

  const io = ExportImportService();
  final mon = DateTime(2026, 12, 14);
  final monNight = DateTime(2026, 12, 14, 21);

  late AppDatabase db;
  late HeartService hs;

  Future<AppDatabase> newDb() async {
    final d = AppDatabase.forTesting(NativeDatabase.memory());
    await d.upsertChild(ChildrenCompanion.insert(id: 'k', name: '첫째'));
    return d;
  }

  Future<void> addTask(AppDatabase d, String id,
          {String group = 'basic', DateTime? startedAt, int weekdays = 127}) =>
      d.into(d.heartTasks).insert(HeartTasksCompanion.insert(
            id: id,
            childId: 'k',
            taskGroup: group,
            title: id,
            weekdays: Value(weekdays),
            startedAt: Value(startedAt ?? DateTime(2026, 12, 1)),
          ));

  Future<void> checkAll(DateTime d) async {
    for (final t in ['b1', 'b2', 'b3', 'b4']) {
      await hs.check('k', d, t, now: d.add(const Duration(hours: 21)));
    }
  }

  setUp(() async {
    db = await newDb();
    hs = HeartService(db);
    for (final id in ['b1', 'b2', 'b3', 'b4']) {
      await addTask(db, id);
    }
  });
  tearDown(() => db.close());

  test('할 일을 다 체크해도 하트는 생기지 않는다(기록만)', () async {
    await checkAll(mon);
    expect(await hs.balance('k'), 0);
    expect(await hs.ledger('k'), isEmpty);
    expect(await hs.mark('k', mon), DayMark.full);
  });

  test('이번 주 해낸 날 수: 다 한 날만, 쉼은 빼고', () async {
    await checkAll(mon);
    await checkAll(mon.add(const Duration(days: 1)));
    await hs.check('k', mon.add(const Duration(days: 2)), 'b1',
        now: DateTime(2026, 12, 16, 21)); // 일부
    await checkAll(mon.add(const Duration(days: 3)));
    await hs.setRest('k', mon.add(const Duration(days: 3)), true, by: '엄마');
    expect(await hs.fullDaysInWeek('k', mon), 2);
    expect(await hs.mark('k', mon.add(const Duration(days: 2))), DayMark.partial);
    expect(await hs.mark('k', mon.add(const Duration(days: 4))), DayMark.none);
  });

  test('체크 → 해제 → 다시 체크하면 다시 살아난다', () async {
    await hs.check('k', mon, 'b2', now: monNight);
    await hs.uncheck('k', mon, 'b2', now: monNight);
    expect(await hs.mark('k', mon), DayMark.none);
    await hs.check('k', mon, 'b2', now: monNight);
    expect(await hs.mark('k', mon), DayMark.partial);
  });

  test('아이는 다음 날 아침이 지나면 못 고치고, 부모는 고칠 수 있다', () async {
    final tueNoon = DateTime(2026, 12, 15, 12);
    expect(() => hs.check('k', mon, 'b1', now: tueNoon), throwsA(isA<HeartDayLocked>()));
    await hs.check('k', mon, 'b1', isParent: true, by: '엄마', now: tueNoon);
    expect(await hs.mark('k', mon), DayMark.partial);
  });

  test('할 일을 바꿔도 이미 시작한 날의 목록은 그대로', () async {
    await hs.check('k', mon, 'b2', now: monNight);
    await addTask(db, 'new');
    final day = await hs.ensureDay('k', mon);
    expect(DayTask.decodeList(day.tasksSnapshot).map((t) => t.id), ['b1', 'b2', 'b3', 'b4']);
  });

  test('졸업한 할 일은 그날부터 목록에서 빠지고, 8주 지나면 졸업 후보', () async {
    await (db.update(db.heartTasks)..where((t) => t.id.equals('b4')))
        .write(HeartTasksCompanion(graduatedAt: Value(DateTime(2026, 12, 15))));
    expect((await hs.tasksFor('k', mon)).map((t) => t.id), contains('b4'));
    expect((await hs.tasksFor('k', DateTime(2026, 12, 15))).map((t) => t.id),
        isNot(contains('b4')));

    final cands = await hs.graduationCandidates('k', now: DateTime(2027, 1, 26));
    expect(cands.map((t) => t.id).toSet(), {'b1', 'b2', 'b3'});
    expect(await hs.graduationCandidates('k', now: DateTime(2027, 1, 25)), isEmpty);
  });

  group('칭찬 카드와 하트', () {
    test('하트는 칭찬 카드와 함께만 생기고, 이유가 같이 남는다', () async {
      final noteId =
          await hs.praise('k', message: '동생한테 장난감을 먼저 양보했어', hearts: 3, power: 6, by: '엄마');
      expect(await hs.balance('k'), 3);
      final note = await (db.select(db.heartNotes)..where((t) => t.id.equals(noteId))).getSingle();
      final entry = (await hs.ledger('k')).single;
      expect(note.ledgerId, entry.id);
      expect(entry.refId, noteId);
      expect(entry.reason, '동생한테 장난감을 먼저 양보했어');
      expect(entry.source, 'praise');
    });

    test('무엇을 잘했는지 없이는 하트를 줄 수 없다', () async {
      expect(() => hs.praise('k', message: '  ', hearts: 2, by: '아빠'),
          throwsA(isA<HeartRefused>()));
      expect(await hs.balance('k'), 0);
    });

    test('하트 없이 칭찬 카드만 남길 수 있다', () async {
      await hs.praise('k', message: '혼자 가방 챙겼네', by: '아빠');
      expect(await hs.balance('k'), 0);
      expect((await db.select(db.heartNotes).get()).length, 1);
    });

    test('한도는 없고, 이번 주 준 양만 센다(안내용)', () async {
      final wed = DateTime(2026, 12, 16, 20);
      await hs.praise('k', message: 'a', hearts: 40, by: '아빠', now: wed);
      await hs.praise('k', message: 'b', hearts: 30, by: '엄마', now: wed);
      await hs.praise('k', message: 'c', hearts: 5, by: '엄마', now: DateTime(2026, 12, 21, 9));
      expect(await hs.praiseHeartsThisWeek('k', now: wed), 70);
      expect(await hs.balance('k'), 75);
    });
  });

  group('소원', () {
    setUp(() async {
      await db.into(db.wishes).insert(WishesCompanion.insert(id: 'movie', title: '무비데이', price: 4));
      await hs.praise('k', message: '숙제 먼저 끝냄', hearts: 5, by: '엄마');
    });

    test('신청하면 바로 빠지고, 취소하면 돌아온다(두 번은 안 됨)', () async {
      final order = await hs.requestWish('k', 'movie', by: '아들');
      expect(await hs.balance('k'), 1);
      await hs.cancelWish(order, by: '아들');
      expect(await hs.balance('k'), 5);
      expect(() => hs.cancelWish(order, by: '아들'), throwsA(isA<HeartRefused>()));
    });

    test('거절하면 돌아오고, 들어주면 그대로 빠져 있다', () async {
      final o1 = await hs.requestWish('k', 'movie', by: '아들');
      await hs.rejectWish(o1, by: '엄마');
      expect(await hs.balance('k'), 5);
      final o2 = await hs.requestWish('k', 'movie', by: '아들');
      await hs.fulfillWish(o2, by: '엄마');
      expect(await hs.balance('k'), 1);
    });

    test('하트가 모자라면 신청할 수 없다', () async {
      await hs.requestWish('k', 'movie', by: '아들');
      expect(() => hs.requestWish('k', 'movie', by: '아들'), throwsA(isA<HeartRefused>()));
      expect(await hs.balance('k'), 1);
    });

    test('신청 당시 이름·가격이 남는다', () async {
      final o = await hs.requestWish('k', 'movie', by: '아들');
      await (db.update(db.wishes)..where((t) => t.id.equals('movie')))
          .write(const WishesCompanion(price: Value(50), title: Value('영화관')));
      final order = await (db.select(db.wishOrders)..where((t) => t.id.equals(o))).getSingle();
      expect(order.titleAtOrder, '무비데이');
      expect(order.priceAtOrder, 4);
    });
  });

  test('정정은 이유가 있어야 하고 원래 줄은 남는다. 빼앗기는 칭찬으로 못 한다', () async {
    await hs.praise('k', message: '양치 스스로', hearts: 2, by: '엄마');
    expect(() => hs.praise('k', message: 'x', hearts: -1, by: '엄마'), throwsA(isA<HeartRefused>()));
    expect(() => hs.fix('k', -1, reason: ' ', by: '엄마'), throwsA(isA<HeartRefused>()));
    await hs.fix('k', -1, reason: '두 번 눌렀음', by: '엄마');
    expect(await hs.balance('k'), 1);
    expect((await hs.ledger('k')).length, 2);
  });

  test('두 폰에서 기록하고 합치면 둘 다 남고 하트도 한 번씩만', () async {
    final other = await newDb();
    addTearDown(other.close);
    final hs2 = HeartService(other);
    await hs.check('k', mon, 'b1', now: monNight);
    await hs.praise('k', message: '엄마 폰 칭찬', hearts: 2, by: '엄마');
    for (final id in ['b1', 'b2', 'b3', 'b4']) {
      await addTask(other, id);
    }
    await hs2.check('k', mon, 'b2', now: monNight);
    await hs2.praise('k', message: '아빠 폰 칭찬', hearts: 3, by: '아빠');

    for (var i = 0; i < 2; i++) {
      final a = await io.serializeAll(db, '엄마');
      final b = await io.serializeAll(other, '아빠');
      await io.applyImport(await io.previewImportData(b, db), db);
      await io.applyImport(await io.previewImportData(a, other), other);
    }
    expect(await hs.balance('k'), 5);
    expect(await hs2.balance('k'), 5);
    expect((await (db.select(db.heartChecks)).get()).map((c) => c.taskId).toSet(), {'b1', 'b2'});
  });

  test('백업에는 하트가 들어가고, 가족 동기화 문서에는 안 들어간다', () async {
    await hs.check('k', mon, 'b2', now: monNight);
    final backup = await io.serializeAll(db, '엄마');
    final sync = await io.serializeAll(db, '엄마', includeHeart: false);
    for (final key in ExportImportService.heartKeys) {
      expect(backup.containsKey(key), true, reason: key);
      expect(sync.containsKey(key), false, reason: key);
    }
    expect(backup['version'], 4);

    // 하트 배열이 없는 옛 백업을 가져와도 문제없다
    final fresh = await newDb();
    addTearDown(fresh.close);
    await io.applyImport(await io.previewImportData(sync, fresh), fresh);
    expect(await HeartService(fresh).balance('k'), 0);

    // 백업을 새 폰에 복원하면 기록이 그대로
    await io.applyImport(await io.previewImportData(backup, fresh), fresh);
    final restored = await (fresh.select(fresh.heartChecks)).getSingle();
    expect(restored.taskId, 'b2');
    expect(restored.date, mon);
  });
}
