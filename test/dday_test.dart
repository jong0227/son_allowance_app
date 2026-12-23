import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/dday.dart';
import 'package:son_allowance_app/services/heart_service.dart';

void main() {
  DDay on(int m, int d, {int? year, String key = 'a'}) =>
      DDay(key: key, title: '그날', month: m, day: d, year: year);

  test('해마다 오는 날: 오늘은 0, 지나면 내년, 2월 29일은 평년에 28일', () {
    expect(on(12, 25).left(DateTime(2026, 12, 23, 23, 59)), 2);
    expect(on(12, 25).left(DateTime(2026, 12, 25, 9)), 0);
    expect(on(12, 25).left(DateTime(2026, 12, 26)), 364);
    expect(on(2, 29).next(DateTime(2027, 1, 1)), DateTime(2027, 2, 28));
    expect(on(2, 29).next(DateTime(2027, 3, 1)), DateTime(2028, 2, 29));
  });

  test('한 번뿐인 날은 지나면 목록에서 빠지고, 지운 기본 날도 빠진다', () {
    final once = on(1, 3, year: 2027);
    expect(once.left(DateTime(2026, 12, 31)), 3);
    List<String> keys(List<DDay> saved, DateTime today) => [
      for (final d in DDay.upcoming(saved, today)) d.key,
    ];
    expect(keys([once], DateTime(2027, 1, 1)), ['newyear', 'a', 'kids', 'parents', 'halloween', 'xmas']);
    expect(keys([once], DateTime(2027, 1, 4)), ['kids', 'parents', 'halloween', 'xmas', 'newyear']);
    expect(keys([DDay.builtIn.first.hide()], DateTime(2027, 1, 1)), [
      'newyear',
      'kids',
      'parents',
      'halloween',
    ]);
  });

  test('저장했다가 그대로 읽고, 망가진 글은 건너뛴다', () {
    final d = DDay.decode('a', on(1, 3, year: 2027).encode())!;
    expect((d.title, d.month, d.day, d.year, d.hidden), ('그날', 1, 3, 2027, false));
    for (final bad in ['', '{}', '{"title":"x","m":13,"d":1}', '{"title":"x","m":2,"d":30}']) {
      expect(DDay.decode('a', bad), null, reason: bad);
    }
  });

  test('고치면 한 줄로 남고, 이야기나 하트로 세지 않는다', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.upsertChild(ChildrenCompanion.insert(id: 'k', name: '첫째'));
    final s = HeartService(db);
    await s.saveDDay('k', on(3, 1), by: '아들');
    await s.saveDDay('k', on(3, 2), by: '엄마');
    final row = (await db.select(db.heartNotes).get()).single;
    expect((row.id, row.kind), ('hy_k_a', 'dday'));
    expect(DDay.decode('a', row.message)!.day, 2);
    expect(await s.balance('k'), 0);
  });
}
