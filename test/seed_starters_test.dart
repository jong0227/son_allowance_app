import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/services/export_import_service.dart';
import 'package:son_allowance_app/services/heart_service.dart';

void main() {
  AppDatabase open() {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  Future<List<HeartTask>> live(AppDatabase db) async =>
      (await db.select(db.heartTasks).get()).where((t) => t.deletedAt == null).toList();

  test('할 일이 없던 아이에게 한 번만 들어가고, 모두 지우면 다시 생기지 않는다', () async {
    final db = open();
    final s = HeartService(db);
    await s.seedStarters('k');
    await s.seedStarters('k');
    expect(await live(db), hasLength(HeartService.starters.length));
    // 급식 할 일은 월~금에만 나온다
    final n = HeartService.starters.length;
    expect(await s.tasksFor('k', DateTime(2099, 1, 2)), hasLength(n)); // 금요일
    expect(await s.tasksFor('k', DateTime(2099, 1, 3)), hasLength(n - 1));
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
