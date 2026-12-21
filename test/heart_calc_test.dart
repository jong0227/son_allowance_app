import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/services/heart_calc.dart';

void main() {
  const basics = [
    DayTask(id: 'b1', title: '밥', group: 'basic', hearts: 1, verify: 'parent'),
    DayTask(id: 'b2', title: '가방', group: 'basic', hearts: 1, verify: 'self'),
    DayTask(id: 'b3', title: '방 정리', group: 'basic', hearts: 1, verify: 'self'),
    DayTask(id: 'b4', title: '양치', group: 'basic', hearts: 1, verify: 'self'),
  ];
  const effort = DayTask(id: 'e1', title: '숙제 먼저', group: 'effort', hearts: 2, verify: 'self');
  const challenge =
      DayTask(id: 'c1', title: '줄넘기 100개', group: 'challenge', hearts: 3, verify: 'parent');
  const power = DayTask(id: 'p1', title: '동생 도와주기', group: 'power', hearts: 0, verify: 'self');
  final day = DateTime(2026, 12, 14);

  int total(List<HeartGrant> g) => g.fold(0, (a, e) => a + e.amount);

  test('기본은 한 만큼 인정한다(하나 놓쳐도 0이 아니다)', () {
    final g = computeDayGrants(
        childId: 'k', date: day, tasks: basics, doneTaskIds: {'b1', 'b2', 'b3'});
    expect(total(g), 3);
    expect(g.any((e) => e.source == 'basicAll'), false);
  });

  test('기본 넷 다 하면 1 더 → 최대 5', () {
    final g = computeDayGrants(
        childId: 'k', date: day, tasks: basics, doneTaskIds: {'b1', 'b2', 'b3', 'b4'});
    expect(total(g), 5);
    expect(g.map((e) => e.id), contains('hb_k_20261214'));
  });

  test('전부 해내면 2 더. 여섯 가지 힘(기록만)은 하트도 없고 전부 해냄 조건에도 안 든다', () {
    final g = computeDayGrants(
      childId: 'k',
      date: day,
      tasks: [...basics, effort, challenge, power],
      doneTaskIds: {'b1', 'b2', 'b3', 'b4', 'e1', 'c1'},
    );
    // 기본 4 + 보너스 1 + 노력 2 + 도전 3 + 전부 해냄 2
    expect(total(g), 12);
    expect(g.map((e) => e.id), contains('ha_k_20261214'));
  });

  test('쉼인 날은 아무것도 주지 않는다', () {
    final g = computeDayGrants(
        childId: 'k', date: day, tasks: basics, doneTaskIds: {'b1', 'b2'}, rest: true);
    expect(g, isEmpty);
  });

  test('id는 아이·날짜·할 일로 정해진다(두 폰이 계산해도 같다)', () {
    List<String> ids() => computeDayGrants(
            childId: 'k', date: day, tasks: basics, doneTaskIds: {'b1', 'b2', 'b3', 'b4'})
        .map((e) => e.id)
        .toList();
    expect(ids(), ids());
    expect(ids().first, 'hg_k_20261214_b1');
  });

  test('졸업 단계: 그대로 → 반(올림) → 기록만', () {
    expect(fadedHearts(3, 0), 3);
    expect(fadedHearts(3, 1), 2);
    expect(fadedHearts(1, 1), 1);
    expect(fadedHearts(3, 2), 0);
  });

  test('요일 비트', () {
    const weekdaysOnly = 31; // 월~금
    expect(runsOn(weekdaysOnly, DateTime(2026, 12, 14)), true); // 월
    expect(runsOn(weekdaysOnly, DateTime(2026, 12, 19)), false); // 토
    expect(runsOn(127, DateTime(2026, 12, 20)), true); // 일
  });

  test('다음 날 6시부터 지급한다', () {
    expect(isDueForSettle(day, DateTime(2026, 12, 14, 23, 59)), false);
    expect(isDueForSettle(day, DateTime(2026, 12, 15, 5, 59)), false);
    expect(isDueForSettle(day, DateTime(2026, 12, 15, 6)), true);
  });

  test('손상된 목록 항목은 건너뛴다', () {
    final list = DayTask.decodeList('[{"id":"a","hearts":1},{"hearts":2},"x",{"id":""}]');
    expect(list.map((t) => t.id), ['a']);
    expect(DayTask.decodeList('not json'), isEmpty);
  });
}
