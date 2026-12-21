import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/services/export_import_service.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/services/heart_service.dart';

/// 하트 원장: 체크 → 아침 지급 → 잔액, 두 폰 병합, 소원.
void main() {
  const io = ExportImportService();
  final mon = DateTime(2026, 12, 14);
  DateTime morningAfter(DateTime d) => DateTime(d.year, d.month, d.day + 1, 7);

  late AppDatabase db;
  late HeartService hs;

  Future<AppDatabase> newDb() async {
    final d = AppDatabase.forTesting(NativeDatabase.memory());
    await d.upsertChild(ChildrenCompanion.insert(id: 'k', name: '첫째'));
    return d;
  }

  Future<void> addTask(AppDatabase d, String id, String group, int hearts,
      {String verify = 'self', int fadeStep = 0}) =>
      d.into(d.heartTasks).insert(HeartTasksCompanion.insert(
            id: id,
            childId: 'k',
            taskGroup: group,
            title: id,
            hearts: Value(hearts),
            verify: Value(verify),
            fadeStep: Value(fadeStep),
            startedAt: Value(DateTime(2026, 12, 1)),
          ));

  Future<void> addBasics(AppDatabase d) async {
    await addTask(d, 'b1', 'basic', 1, verify: 'parent');
    for (final id in ['b2', 'b3', 'b4']) {
      await addTask(d, id, 'basic', 1);
    }
  }

  setUp(() async {
    db = await newDb();
    hs = HeartService(db);
    await addBasics(db);
  });
  tearDown(() => db.close());

  test('넷 다 체크 → 다음 날 아침 5개, 다시 불러도 그대로', () async {
    for (final t in ['b1', 'b2', 'b3', 'b4']) {
      await hs.check('k', mon, t);
    }
    expect(await hs.settleDue('k', now: DateTime(2026, 12, 14, 22)), 0, reason: '당일엔 지급 안 함');
    expect(await hs.settleDue('k', now: morningAfter(mon)), 1);
    expect(await hs.balance('k'), 5);

    expect(await hs.settleDue('k', now: morningAfter(mon)), 0);
    expect(await hs.balance('k'), 5);
  });

  test('체크 → 해제 → 다시 체크 → 지급: 한 번만. 지급 뒤엔 해제 불가', () async {
    await hs.check('k', mon, 'b2');
    await hs.uncheck('k', mon, 'b2');
    await hs.check('k', mon, 'b2');
    await hs.settleDue('k', now: morningAfter(mon));
    expect(await hs.balance('k'), 1);

    expect(() => hs.uncheck('k', mon, 'b2'), throwsA(isA<HeartDayLocked>()));
    expect(() => hs.check('k', mon, 'b3'), throwsA(isA<HeartDayLocked>()));
  });

  test('해제한 체크는 하트가 없다', () async {
    await hs.check('k', mon, 'b2');
    await hs.check('k', mon, 'b3');
    await hs.uncheck('k', mon, 'b3');
    await hs.settleDue('k', now: morningAfter(mon));
    expect(await hs.balance('k'), 1);
  });

  test('부모 승인 대기는 아침에 자동 승인, 거절은 하트 없음', () async {
    await hs.check('k', mon, 'b1'); // 부모 확인 → waiting
    await hs.settleDue('k', now: morningAfter(mon));
    expect(await hs.balance('k'), 1);
    final c = await (db.select(db.heartChecks)).getSingle();
    expect(c.status, 'approved');
    expect(c.autoApproved, true);

    final tue = mon.add(const Duration(days: 1));
    await hs.check('k', tue, 'b1');
    await hs.decide('k', tue, 'b1', approve: false, by: '엄마');
    await hs.settleDue('k', now: morningAfter(tue));
    expect(await hs.balance('k'), 1);
  });

  test('쉼인 날은 하트 없음', () async {
    await hs.check('k', mon, 'b2');
    await hs.setRest('k', mon, true, by: '엄마');
    await hs.settleDue('k', now: morningAfter(mon));
    expect(await hs.balance('k'), 0);
  });

  test('할 일을 바꿔도 이미 시작한 날의 목록과 하트는 그대로', () async {
    await hs.check('k', mon, 'b2');
    // 그날 체크한 뒤 부모가 할 일 하트를 3으로 바꾸고 새 할 일을 추가
    await (db.update(db.heartTasks)..where((t) => t.id.equals('b2')))
        .write(const HeartTasksCompanion(hearts: Value(3)));
    await addTask(db, 'new', 'basic', 1);
    await hs.settleDue('k', now: morningAfter(mon));
    expect(await hs.balance('k'), 1);

    final day = await hs.ensureDay('k', mon);
    expect(DayTask.decodeList(day.tasksSnapshot).map((t) => t.id), ['b1', 'b2', 'b3', 'b4']);
  });

  test('졸업 단계 2(기록만)인 할 일은 하트 0', () async {
    await addTask(db, 'g', 'effort', 2, fadeStep: 2);
    await hs.check('k', mon, 'g');
    await hs.settleDue('k', now: morningAfter(mon));
    expect(await hs.balance('k'), 0);
  });

  test('두 폰이 같은 날을 각자 지급하고 합쳐도 하트는 한 번만', () async {
    final other = await newDb();
    addTearDown(other.close);
    await addBasics(other);
    final hs2 = HeartService(other);

    for (final t in ['b1', 'b2', 'b3', 'b4']) {
      await hs.check('k', mon, t);
    }
    // 아빠 폰으로 체크 기록이 넘어간 뒤 두 폰이 각자 아침 지급
    final blob = await io.serializeAll(db, '엄마');
    await io.applyImport(await io.previewImportData(blob, other), other);
    await hs.settleDue('k', now: morningAfter(mon));
    await hs2.settleDue('k', now: morningAfter(mon));

    // 서로 주고받기
    final a = await io.serializeAll(db, '엄마');
    final b = await io.serializeAll(other, '아빠');
    await io.applyImport(await io.previewImportData(b, db), db);
    await io.applyImport(await io.previewImportData(a, other), other);

    expect(await hs.balance('k'), 5);
    expect(await hs2.balance('k'), 5);
  });

  group('소원', () {
    setUp(() async {
      await db.into(db.wishes).insert(
          WishesCompanion.insert(id: 'movie', title: '무비데이', price: 4));
      for (final t in ['b1', 'b2', 'b3', 'b4']) {
        await hs.check('k', mon, t);
      }
      await hs.settleDue('k', now: morningAfter(mon)); // 5개
    });

    test('신청하면 바로 빠지고, 취소하면 돌아온다', () async {
      final order = await hs.requestWish('k', 'movie', by: '아들');
      expect(await hs.balance('k'), 1);
      await hs.cancelWish(order, by: '아들');
      expect(await hs.balance('k'), 5);
      expect(() => hs.cancelWish(order, by: '아들'), throwsA(isA<HeartRefused>()),
          reason: '두 번 돌려받으면 안 됨');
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
      await hs.requestWish('k', 'movie', by: '아들'); // 남은 1
      expect(() => hs.requestWish('k', 'movie', by: '아들'), throwsA(isA<HeartRefused>()));
      expect(await hs.balance('k'), 1);
    });

    test('신청 당시 이름·가격이 남는다', () async {
      final o = await hs.requestWish('k', 'movie', by: '아들');
      await (db.update(db.wishes)..where((t) => t.id.equals('movie')))
          .write(const WishesCompanion(price: Value(50), title: Value('영화관')));
      final order =
          await (db.select(db.wishOrders)..where((t) => t.id.equals(o))).getSingle();
      expect(order.titleAtOrder, '무비데이');
      expect(order.priceAtOrder, 4);
    });
  });

  test('깜짝 하트는 일주일 5개까지', () async {
    final wed = DateTime(2026, 12, 16, 20);
    await hs.grantSurprise('k', 3, by: '아빠', now: wed);
    await hs.grantSurprise('k', 2, by: '엄마', now: wed);
    expect(() => hs.grantSurprise('k', 1, by: '엄마', now: wed), throwsA(isA<HeartRefused>()));
    // 다음 주는 다시 된다
    await hs.grantSurprise('k', 1, by: '엄마', now: DateTime(2026, 12, 21, 9));
    expect(await hs.balance('k'), 6);
  });

  test('주간 하트: 기본을 다 한 날 5일부터, 한 번만', () async {
    for (var i = 0; i < 4; i++) {
      final d = mon.add(Duration(days: i));
      for (final t in ['b1', 'b2', 'b3', 'b4']) {
        await hs.check('k', d, t);
      }
    }
    await hs.settleDue('k', now: DateTime(2026, 12, 19, 7));
    expect(() => hs.grantWeekBonus('k', mon, by: '엄마'), throwsA(isA<HeartRefused>()));

    final fri = mon.add(const Duration(days: 4));
    for (final t in ['b1', 'b2', 'b3', 'b4']) {
      await hs.check('k', fri, t);
    }
    await hs.settleDue('k', now: DateTime(2026, 12, 20, 7));
    final before = await hs.balance('k');
    await hs.grantWeekBonus('k', mon, by: '엄마');
    await hs.grantWeekBonus('k', mon, by: '아빠');
    expect(await hs.balance('k'), before + HeartRules.weekBonus);
  });

  test('정정은 이유가 있어야 하고 원래 줄은 남는다', () async {
    await hs.check('k', mon, 'b2');
    await hs.settleDue('k', now: morningAfter(mon));
    expect(() => hs.fix('k', -1, reason: ' ', by: '엄마'), throwsA(isA<HeartRefused>()));
    await hs.fix('k', -1, reason: '체크를 잘못 누름', by: '엄마');
    expect(await hs.balance('k'), 0);
    expect((await hs.ledger('k')).length, 2);
  });

  test('백업에는 하트가 들어가고, 가족 동기화 문서에는 안 들어간다', () async {
    await hs.check('k', mon, 'b2');
    final backup = await io.serializeAll(db, '엄마');
    final sync = await io.serializeAll(db, '엄마', includeHeart: false);
    for (final key in ExportImportService.heartKeys) {
      expect(backup.containsKey(key), true, reason: key);
      expect(sync.containsKey(key), false, reason: key);
    }
    expect((backup['heartChecks'] as List).length, 1);
    expect(backup['version'], 4);

    // 하트 배열이 없는 옛 백업(v3)을 가져와도 문제없다
    final fresh = await newDb();
    addTearDown(fresh.close);
    await io.applyImport(await io.previewImportData(sync, fresh), fresh);
    expect(await HeartService(fresh).balance('k'), 0);

    // 백업을 새 폰에 복원하면 하트 기록이 그대로
    await io.applyImport(await io.previewImportData(backup, fresh), fresh);
    final restored = await (fresh.select(fresh.heartChecks)).getSingle();
    expect(restored.taskId, 'b2');
    expect(restored.date, mon);
  });
}
