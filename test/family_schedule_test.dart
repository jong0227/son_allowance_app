import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/family_schedule.dart';

/// 가족 시간표 앱이 저장하는 모양 그대로 읽는지
Map<String, dynamic> entry(int day, int start, int end, String title, String kind, {int? period}) => {
  'id': '$day$start',
  'weekday': day,
  'start': start,
  'end': end,
  'title': title,
  'kind': kind,
  'period': period,
  'place': '',
  'memo': '',
  'pickupMemberId': null,
};

Map<String, dynamic> version(
  String id,
  List<Object?> entries, {
  String? from,
  String? to,
  bool deleted = false,
  String created = '2026-03-01T00:00:00.000',
}) => {
  'id': id,
  'childId': 'a',
  'name': id,
  'startDate': from,
  'endDate': to,
  'entries': entries,
  'deleted': deleted,
  'createdAt': created,
};

const kid = {'id': 'a', 'name': '첫째', 'order': 0, 'currentVersionId': 'term', 'deleted': false};

void main() {
  final wednesday = DateTime(2026, 9, 9);

  test('학교 교시는 하나로 묶고 시간 순서로 늘어놓는다', () {
    final k = readSchedule([kid], [
      version('term', [
        entry(3, 900, 960, '피아노', 'academy'),
        entry(3, 590, 630, '수학', 'school', period: 2),
        entry(3, 540, 580, '국어', 'school', period: 1),
        entry(4, 540, 580, '체육', 'school', period: 1),
      ]),
    ]).single;
    final blocks = k.on(wednesday);
    expect([for (final b in blocks) b.title], ['학교 2교시', '피아노']);
    expect(blocks.first.note, '국어 · 수학');
    expect((clock(blocks.first.start), clock(blocks.first.end)), ('9:00', '10:30'));
    expect(k.on(DateTime(2026, 9, 12)), isEmpty);
  });

  test('방학 기간에는 방학 시간표, 끝나면 학기 시간표로 돌아온다(양 끝 날 포함)', () {
    final k = readSchedule([kid], [
      version('term', []),
      version('vac', [], from: '2026-12-31', to: '2027-02-28'),
      version('gone', [], from: '2026-12-31', to: '2027-02-28', deleted: true, created: '2026-12-01'),
    ]).single;
    expect(k.versionOn(DateTime(2026, 12, 30))!.id, 'term');
    expect(k.versionOn(DateTime(2026, 12, 31, 23, 59))!.id, 'vac');
    expect(k.versionOn(DateTime(2027, 2, 28, 12))!.id, 'vac');
    expect(k.versionOn(DateTime(2027, 3, 1))!.id, 'term');
  });

  test('겹치는 기간이면 나중에 만든 것', () {
    final k = readSchedule([kid], [
      version('old', [], from: '2026-09-01', to: '2026-09-30'),
      version('new', [], from: '2026-09-01', to: '2026-09-30', created: '2026-08-31T00:00:00.000'),
    ]).single;
    expect(k.versionOn(wednesday)!.id, 'new');
  });

  test('지운 아이는 빼고 순서대로, 모르는 값은 그 칸만 건너뛴다', () {
    final kids = readSchedule(
      [
        {'id': 'b', 'name': '둘째', 'order': 1},
        kid,
        {'id': 'c', 'name': '지움', 'order': 2, 'deleted': true},
      ],
      [
        version('term', [
          'x',
          {'weekday': 3},
          entry(3, 600, 660, '새 종류', 'somethingNew'),
        ]),
      ],
    );
    expect([for (final k in kids) k.name], ['첫째', '둘째']);
    expect(kids.first.on(wednesday).single.emoji, '📌');
    expect(kids.last.on(wednesday), isEmpty);
  });
}
