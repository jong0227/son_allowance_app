import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/services/export_import_service.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/services/sync_service.dart';

/// 2026-12-22 재검토에서 찾은 버그들의 회귀 테스트.
void main() {
  const io = ExportImportService();
  final day = DateTime(2026, 12, 14);

  late AppDatabase mom;
  late AppDatabase kid;

  Future<AppDatabase> newDb() async {
    final d = AppDatabase.forTesting(NativeDatabase.memory());
    await d.upsertChild(
        ChildrenCompanion.insert(id: 'k', name: '첫째', updatedAt: Value(DateTime(2026, 12, 1))));
    return d;
  }

  Future<void> addTask(AppDatabase d, String id, {DateTime? updatedAt}) =>
      d.into(d.heartTasks).insert(HeartTasksCompanion.insert(
            id: id,
            childId: 'k',
            taskGroup: 'basic',
            title: id,
            startedAt: Value(DateTime(2026, 12, 1)),
            updatedAt: Value(updatedAt ?? DateTime(2026, 12, 1)),
          ));

  Future<void> send(AppDatabase from, AppDatabase to) async =>
      io.applyHeartData(await io.heartToJson(from), to);

  setUp(() async {
    mom = await newDb();
    kid = await newDb();
  });
  tearDown(() async {
    await mom.close();
    await kid.close();
  });

  test('해제했다가 다시 체크한 것이 다른 폰에서도 살아난다', () async {
    await addTask(kid, 'b1');
    final hs = HeartService(kid);
    await hs.check('k', day, 'b1', now: day.add(const Duration(hours: 18)));
    await hs.uncheck('k', day, 'b1', now: day.add(const Duration(hours: 19)));
    await send(kid, mom);
    expect(await HeartService(mom).mark('k', day), DayMark.none);
    await hs.check('k', day, 'b1', now: day.add(const Duration(hours: 20)));
    await send(kid, mom);
    expect(await HeartService(mom).mark('k', day), DayMark.full);
  });

  test('heartEnabled를 모르는 예전 버전 폰의 설정을 받아도 하트 모드가 꺼지지 않는다', () async {
    await mom.updateChildPartial('k', const ChildrenCompanion(heartEnabled: Value(true)));
    await kid.updateChildPartial('k', ChildrenCompanion(updatedAt: Value(DateTime(2026, 12, 20))));
    final old = await io.serializeAll(kid, '아빠', includeHeart: false);
    for (final c in old['children'] as List) {
      (c as Map).remove('heartEnabled');
    }
    await io.applyImport(await io.previewImportData(old, mom), mom);
    expect((await mom.allChildrenRaw()).single.heartEnabled, isTrue);
  });

  test('하트 기록만 있는 프로필은 빈 프로필로 보고 지우지 않는다', () async {
    await HeartService(mom).praise('k', message: '잘했어', by: '엄마');
    expect(await mom.childDataCount('k'), greaterThan(0));
  });

  test('엄마가 들어준 뒤 아이의 옛 취소가 와도 하트가 공짜로 돌아오지 않는다', () async {
    await mom.into(mom.wishes).insert(WishesCompanion.insert(id: 'w', title: '무비데이', price: 5));
    await HeartService(mom).praise('k', message: '잘했어', hearts: 5, by: '엄마');
    final order = await HeartService(mom).requestWish('k', 'w', by: '아들');
    await send(mom, kid);
    final t = DateTime.now();
    await HeartService(kid)
        .cancelWish(order, by: '아들', now: t.add(const Duration(minutes: 1)));
    await HeartService(mom)
        .fulfillWish(order, by: '엄마', now: t.add(const Duration(minutes: 2)));
    await send(kid, mom);
    await send(mom, kid);
    for (final d in [mom, kid]) {
      expect((await d.select(d.wishOrders).getSingle()).status, 'done');
      expect(await HeartService(d).balance('k'), 0);
    }
  });

  test('소원을 연달아 두 번 눌러도 잔액보다 많이 쓰지 못한다', () async {
    await mom.into(mom.wishes).insert(WishesCompanion.insert(id: 'w', title: '무비데이', price: 5));
    final hs = HeartService(mom);
    await hs.praise('k', message: '잘했어', hearts: 5, by: '엄마');
    final r = await Future.wait([
      for (var i = 0; i < 2; i++)
        hs.requestWish('k', 'w', by: '아들').then((_) => true, onError: (_) => false)
    ]);
    expect(r.where((ok) => ok).length, 1);
    expect(await hs.balance('k'), 0);
  });

  test('다른 아이만의 소원은 신청할 수 없다', () async {
    await mom.into(mom.wishes).insert(
        WishesCompanion.insert(id: 'w', childId: const Value('other'), title: 'x', price: 0));
    expect(() => HeartService(mom).requestWish('k', 'w', by: '아들'), throwsA(isA<HeartRefused>()));
  });

  test('오늘 추가한 할 일은 이미 체크를 시작한 오늘 목록에도 나온다', () async {
    await addTask(kid, 'b1');
    final hs = HeartService(kid);
    final noon = day.add(const Duration(hours: 12));
    await hs.check('k', day, 'b1', now: noon);
    await addTask(kid, 'b2');
    final d = await hs.ensureDay('k', day, now: noon);
    expect(DayTask.decodeList(d.tasksSnapshot).map((t) => t.id), ['b1', 'b2']);
    // 체크한 할 일을 오늘 지워도 한 일은 남는다
    await (kid.update(kid.heartTasks)..where((t) => t.id.equals('b1')))
        .write(HeartTasksCompanion(deletedAt: Value(noon)));
    final e = await hs.ensureDay('k', day, now: noon);
    expect(DayTask.decodeList(e.tasksSnapshot).map((t) => t.id).toSet(), {'b1', 'b2'});
  });

  test('엄마가 정한 쉼을, 아직 못 받은 아이 폰의 자동 기록이 덮어쓰지 않는다', () async {
    await addTask(mom, 'b1');
    await addTask(kid, 'b1');
    await HeartService(mom).setRest('k', day, true, by: '엄마');
    await HeartService(kid).check('k', day, 'b1', isParent: true);
    await send(kid, mom);
    await send(mom, kid);
    expect(await HeartService(mom).mark('k', day), DayMark.rest);
    expect(await HeartService(kid).mark('k', day), DayMark.rest);
  });

  test('아이 폰이 가족에 들어오는 중(역할 저장 전)에도 형제 하트를 받는 범위가 되지 않는다', () {
    const parent = (isChild: false, childId: null);
    expect(FamilySyncService.heartScopeFor('아들', parent), (isChild: true, childId: null));
    expect(FamilySyncService.heartScopeFor('아들', null), (isChild: true, childId: null));
    expect(FamilySyncService.heartScopeFor('아들', (isChild: true, childId: 'k')),
        (isChild: true, childId: 'k'));
    expect(FamilySyncService.heartScopeFor('엄마', parent), parent);
  });
}
