import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/services/export_import_service.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/services/heart_service.dart';

void main() {
  AppDatabase open() {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  Future<List<HeartTask>> live(AppDatabase db) async =>
      (await db.select(db.heartTasks).get()).where((t) => t.deletedAt == null).toList();

  test('분리수거는 일요일에, 도서관은 주말 중 하루만 나온다', () async {
    final db = open();
    final s = HeartService(db);
    final sat = DateTime(2026, 12, 19, 10), sun = DateTime(2026, 12, 20, 10);
    await s.seedStarters('k', now: DateTime(2026, 12, 14));
    Future<List<String>> titles(DateTime d) async =>
        [for (final t in await s.tasksFor('k', d)) t.title];
    expect(await titles(DateTime(2026, 12, 18)), isNot(contains('도서관 가기')));
    expect(await titles(sat), allOf(contains('도서관 가기'), isNot(contains('분리수거 하기'))));
    expect(await titles(sun), allOf(contains('도서관 가기'), contains('분리수거 하기')));

    final library = (await live(db)).singleWhere((t) => t.title == '도서관 가기');
    expect((library.power, weekdaysOf: library.weekdays), (5, weekdaysOf: 96 | onceAWeek));

    Future<bool> shown(DateTime date, DateTime today) async {
      final row = await (db.select(db.heartDays)
            ..where((t) => t.id.equals(HeartService.dayId('k', date))))
          .getSingleOrNull();
      final done = {
        for (final c in await db.select(db.heartChecks).get())
          if (c.deletedAt == null) (dayOf(c.date), c.taskId)
      };
      return HeartService.viewTasks(
        date: date,
        today: today,
        tasks: await live(db),
        day: row,
        done: {for (final c in done) if (c.$1 == dayOf(date)) c.$2},
        doneElsewhere: {
          for (final c in done)
            if (c.$1 != dayOf(date) && mondayOf(c.$1) == mondayOf(date)) c.$2
        },
      ).any((t) => t.id == library.id);
    }

    await s.ensureDay('k', sat, now: sat);
    // 둘 다 안 했으면, 지나간 토요일은 빠뜨린 날로 치지 않고 일요일에만 남는다.
    final nextWeek = DateTime(2026, 12, 23);
    expect(await shown(sat, sun), isTrue, reason: '어제 것은 아직 체크할 수 있다');
    expect(await shown(sat, nextWeek), isFalse);
    expect(await shown(sun, nextWeek), isTrue);

    await s.check('k', sat, library.id, now: sat);
    expect(await shown(sat, nextWeek), isTrue);
    expect(await shown(sun, sun), isFalse, reason: '토요일에 했으면 일요일에는 뺀다');
    // 다음 주말에는 다시 나온다.
    expect(await shown(DateTime(2026, 12, 27), DateTime(2026, 12, 27)), isTrue);
  });

  test('같은 이름을 직접 적어 둔 가족에게는 두 벌을 넣지 않는다', () async {
    final db = open();
    final s = HeartService(db);
    await s.seedStarters('k');
    await (db.delete(db.heartTasks)..where((t) => t.title.equals('분리수거 하기'))).go();
    await s.saveTask('k', title: '분리수거 하기', by: '아빠');
    await s.seedStarters('k');
    expect((await live(db)).where((t) => t.title == '분리수거 하기'), hasLength(1));
  });

  test('할 일이 없던 아이에게 한 번만 들어가고, 모두 지우면 다시 생기지 않는다', () async {
    final db = open();
    final s = HeartService(db);
    await s.seedStarters('k');
    await s.seedStarters('k');
    expect(await live(db), hasLength(HeartService.starters.length));
    // 급식은 월~금, 도서관은 주말, 분리수거는 일요일에만 나온다
    final n = HeartService.starters.length;
    expect(await s.tasksFor('k', DateTime(2099, 1, 2)), hasLength(n - 3)); // 금요일
    expect(await s.tasksFor('k', DateTime(2099, 1, 3)), hasLength(n - 4)); // 토요일
    expect(await s.tasksFor('k', DateTime(2099, 1, 4)), hasLength(n - 2)); // 일요일
    expect(await s.balance('k'), 0);
    for (final t in await live(db)) {
      await s.deleteTask(t.id, by: '아빠');
    }
    await s.seedStarters('k');
    expect(await live(db), isEmpty);
  });

  test('이미 할 일을 넣은 아이는 건드리지 않는다', () async {
    final db = open();
    final s = HeartService(db);
    await s.saveTask('k', title: '화분에 물 주기', by: '엄마');
    await s.seedStarters('k');
    expect((await live(db)).single.title, '화분에 물 주기');
  });

  test('쓰던 가족: 브릴리언트는 도전으로 옮기고 잡곡밥을 넣되, 고치거나 지운 것은 그대로', () async {
    final db = open();
    final s = HeartService(db);
    await s.addStarters('k', by: '엄마', now: DateTime(2026, 12, 1));
    final (old, meal) = (HeartService.starterId('k', 8), HeartService.starterId('k', 12));
    Future<Map<String, HeartTask>> all() async =>
        {for (final t in await db.select(db.heartTasks).get()) t.id: t};
    Future<void> before() async {
      await s.saveTask('k', id: old, title: '브릴리언트 1레슨', power: 2, by: '엄마',
          now: DateTime(2026, 12, 2));
      await (db.delete(db.heartTasks)..where((t) => t.id.equals(meal))).go();
    }

    await before();
    await s.seedStarters('k');
    var rows = await all();
    expect((rows[old]!.title, rows[old]!.power), ('Brilliant 즐기기', 4));
    expect(rows[old]!.updatedAt.isBefore(DateTime(2026, 12, 3)), true); // 나중에 고친 것이 이긴다
    expect((rows[meal]!.title, rows[meal]!.power), ('학교에서 잡곡밥 잘 먹기', 4));

    // 부모가 이름을 바꾸고 잡곡밥을 지운 뒤에는 되살아나지 않는다
    await s.saveTask('k', id: old, title: '브릴리언트 하기', power: 2, by: '엄마');
    await s.deleteTask(meal, by: '엄마');
    await s.seedStarters('k');
    rows = await all();
    expect((rows[old]!.title, rows[old]!.power), ('브릴리언트 하기', 2));
    expect(rows[meal]!.deletedAt, isNotNull);
  });

  test('쓰던 가족: 양치와 샤워, 평일과 일요일 가방을 나눈다. 부모가 바꾼 것은 그대로', () async {
    final db = open();
    final s = HeartService(db);
    await s.addStarters('k', by: '엄마', now: DateTime(2026, 12, 1));
    final ids = [for (var i = 0; i < 17; i++) HeartService.starterId('k', i)];
    Future<void> before({int bagDays = 127}) async {
      await (db.delete(db.heartTasks)..where((t) => t.id.isIn([ids[15], ids[16]]))).go();
      await s.saveTask('k', id: ids[3], title: '양치하고 샤워하고 자기', by: '엄마',
          now: DateTime(2026, 12, 2));
      await s.saveTask('k', id: ids[1], title: '가방 정리하기', weekdays: bagDays, by: '엄마',
          now: DateTime(2026, 12, 2));
    }

    Future<List<String>> titles(int day) async => [
          for (final t in await s.tasksFor('k', DateTime(2099, 1, day)))
            if (RegExp('가방|자기').hasMatch(t.title)) t.title
        ];
    await before();
    await s.seedStarters('k', now: DateTime(2026, 12, 27));
    await s.seedStarters('k', now: DateTime(2026, 12, 28));
    expect(await titles(2), ['가방 정리하기', '샤워하고 자기', '양치하고 자기']); // 금
    expect(await titles(3), ['샤워하고 자기', '양치하고 자기']); // 토
    expect(await titles(4), ['월요일 가방 정리하기', '샤워하고 자기', '양치하고 자기']); // 일

    // 지운 것은 다시 생기지 않는다
    await s.deleteTask(ids[15], by: '엄마');
    await s.seedStarters('k');
    expect(await titles(3), ['양치하고 자기']);

    // 요일을 직접 골라 둔 가방은 그대로 둔다
    await before(bagDays: 1);
    await s.seedStarters('k');
    expect((await live(db)).singleWhere((t) => t.id == ids[1]).weekdays, 1);
  });

  test('숙제가 없던 날은 했다고도 안 했다고도 세지 않는다', () async {
    final db = open();
    final s = HeartService(db);
    final day = DateTime(2026, 12, 21, 18);
    await s.seedStarters('k', now: day);
    final id = HeartService.starterId('k', 7);
    Future<(bool, bool)> state() async {
      final done = {
        for (final c in await db.select(db.heartChecks).get())
          if (c.deletedAt == null) c.taskId
      };
      final row = await (db.select(db.heartDays)).getSingleOrNull();
      final shown = HeartService.viewTasks(
          date: day, today: day, tasks: await live(db), day: row, done: done);
      return (done.contains(id), done.contains(noneOf(id)) && shown.any((t) => t.id == id));
    }

    await s.check('k', day, id, now: day);
    await s.setNone('k', day, id, true, now: day);
    expect(await state(), (false, true));
    await s.setNone('k', day, id, false, now: day);
    expect(await state(), (false, false));
    await s.check('k', day, id, now: day);
    expect(await state(), (true, false));
    expect(canBeNone('숙제 먼저 하기') && !canBeNone('밥 잘 먹기'), true);
  });

  test('새 폰에 저절로 들어간 것보다 다른 폰에서 고치거나 지운 것이 이긴다', () async {
    const sync = ExportImportService();
    final (dad, kid) = (open(), open());
    final s = HeartService(dad);
    await s.seedStarters('k');
    final (edited, gone) = (HeartService.starterId('k', 0), HeartService.starterId('k', 1));
    await s.saveTask('k', id: edited, title: '아침밥 먹기', by: '아빠');
    await s.deleteTask(gone, by: '아빠');

    await HeartService(kid).seedStarters('k'); // 나중에 켠 폰
    await sync.applyHeartData(await sync.heartToJson(kid), dad);
    await sync.applyHeartData(await sync.heartToJson(dad), kid);
    for (final db in [dad, kid]) {
      final rows = {for (final t in await live(db)) t.id: t.title};
      expect(rows, hasLength(HeartService.starters.length - 1));
      expect(rows[edited], '아침밥 먹기');
      expect(rows.containsKey(gone), false);
    }
  });
}
