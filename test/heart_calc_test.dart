import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/services/heart_calc.dart';

void main() {
  const basics = [
    DayTask(id: 'b1', title: '밥', group: 'basic'),
    DayTask(id: 'b2', title: '가방', group: 'basic'),
    DayTask(id: 'b3', title: '방 정리', group: 'basic'),
    DayTask(id: 'b4', title: '양치', group: 'basic'),
  ];
  const effort = DayTask(id: 'e1', title: '숙제 먼저', group: 'effort');

  test('기록 격자: 다 함 / 일부 / 안 함(회색) / 쉼 / 없음', () {
    expect(markDay(tasks: basics, doneTaskIds: {'b1', 'b2', 'b3', 'b4'}), DayMark.full);
    expect(markDay(tasks: basics, doneTaskIds: {'b1'}), DayMark.partial);
    expect(markDay(tasks: basics, doneTaskIds: {}), DayMark.none);
    expect(markDay(tasks: basics, doneTaskIds: {'b1'}, rest: true), DayMark.rest);
    expect(markDay(tasks: const [effort], doneTaskIds: {'e1'}), DayMark.empty);
  });

  test('기본만 센다(노력을 안 해도 기본을 다 했으면 다 함)', () {
    expect(markDay(tasks: [...basics, effort], doneTaskIds: {'b1', 'b2', 'b3', 'b4'}),
        DayMark.full);
  });

  test('아이는 다음 날 6시 전까지 고칠 수 있다', () {
    final day = DateTime(2026, 12, 14);
    expect(childCanEdit(day, DateTime(2026, 12, 14, 21)), true);
    expect(childCanEdit(day, DateTime(2026, 12, 15, 5, 59)), true);
    expect(childCanEdit(day, DateTime(2026, 12, 15, 6)), false);
  });

  test('요일 비트', () {
    const weekdaysOnly = 31; // 월~금
    expect(runsOn(weekdaysOnly, DateTime(2026, 12, 14)), true); // 월
    expect(runsOn(weekdaysOnly, DateTime(2026, 12, 19)), false); // 토
    expect(runsOn(127, DateTime(2026, 12, 20)), true); // 일
  });

  test('손상된 목록 항목은 건너뛴다', () {
    final list = DayTask.decodeList('[{"id":"a"},{"title":"x"},"x",{"id":""}]');
    expect(list.map((t) => t.id), ['a']);
    expect(DayTask.decodeList('not json'), isEmpty);
  });

  test('칭찬 카드 기간: 주는 월요일부터, 달과 해가 바뀌어도 맞다', () {
    final today = DateTime(2027, 1, 6); // 수요일
    final week = praiseSpan(PraisePeriod.week, today, 0);
    expect((week.label, week.from, week.to), ('이번 주', DateTime(2027, 1, 4), DateTime(2027, 1, 11)));
    expect(week.has(DateTime(2027, 1, 10, 23, 59)), isTrue);
    expect(week.has(DateTime(2027, 1, 11)), isFalse);
    expect(week.has(DateTime(2027, 1, 3, 23)), isFalse);
    expect(praiseSpan(PraisePeriod.week, today, 1).label, '지난주');
    expect(praiseSpan(PraisePeriod.week, today, 2).label, '2026년 12월 21일~27일');
    expect(praiseSpan(PraisePeriod.month, today, 0).label, '이번 달');
    expect(praiseSpan(PraisePeriod.month, today, 1).label, '2026년 12월');
    expect(praiseSpan(PraisePeriod.month, today, 1).has(DateTime(2026, 12, 31, 22)), isTrue);
    expect(praiseSpan(PraisePeriod.all, today, 0).has(DateTime(2020)), isTrue);
  });
}
