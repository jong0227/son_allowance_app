/// 가족 시간표 앱(family_timetable)의 기록을 **읽기만** 하는 부분. 고치는 일은 그 앱에서만 한다.
///
/// 저장 모양과 '오늘 쓰는 시간표' 규칙은 그 앱의 `models.dart`·`timetable_logic.dart`를 따른다.
/// 모르는 값이 와도 멈추지 않고 그 칸만 건너뛴다(그 앱이 먼저 새로워질 수 있다).
library;

typedef Docs = Iterable<Map<String, dynamic>>;

/// 일정 한 칸. 시간은 자정부터 몇 분.
class Plan {
  const Plan(this.start, this.end, this.title, this.kind, {this.period, this.place = '', this.memo = ''});
  final int start, end;
  final String title, kind, place, memo;
  final int? period;

  String get emoji => switch (kind) {
    'school' => '🏫',
    'afterSchool' => '🎨',
    'academy' => '📚',
    'activity' => '⚽',
    'care' => '🧸',
    _ => '📌',
  };
}

/// 화면의 한 줄. 이어진 학교 교시는 '학교' 하나로 묶는다.
class PlanBlock {
  const PlanBlock(this.plans);
  final List<Plan> plans;

  bool get isSchool => plans.first.kind == 'school' && plans.first.period != null;
  int get start => plans.first.start;
  int get end => plans.map((p) => p.end).reduce((a, b) => a > b ? a : b);
  String get emoji => plans.first.emoji;
  String get title => isSchool ? '학교 ${plans.length}교시' : plans.first.title;

  /// 학교면 과목을 차례로, 아니면 곳과 메모
  String get note => isSchool
      ? plans.map((p) => p.title).join(' · ')
      : [plans.first.place, plans.first.memo].where((t) => t.isNotEmpty).join(' · ');
}

class ScheduleChild {
  const ScheduleChild(this.id, this.name, this.versions, {this.currentId});
  final String id, name;
  final String? currentId;
  final List<ScheduleVersion> versions;

  /// 그날 쓰는 시간표: 기간이 그날을 덮는 것(여럿이면 나중에 만든 것), 없으면 '지금 쓰기'로 고른 것
  ScheduleVersion? versionOn(DateTime day) {
    final d = _ymd(day);
    final dated = [
      for (final v in versions)
        if (v.from != null && v.to != null && v.from!.compareTo(d) <= 0 && v.to!.compareTo(d) >= 0) v,
    ]..sort((a, b) => b.created.compareTo(a.created));
    return dated.firstOrNull ?? versions.where((v) => v.id == currentId).firstOrNull;
  }

  List<PlanBlock> on(DateTime day) {
    final plans = [...?versionOn(day)?.byDay[day.weekday]]..sort((a, b) => a.start.compareTo(b.start));
    final out = <PlanBlock>[];
    for (final p in plans) {
      final last = out.lastOrNull;
      if (p.kind == 'school' && p.period != null && last != null && last.isSchool) {
        last.plans.add(p);
      } else {
        out.add(PlanBlock([p]));
      }
    }
    return out;
  }
}

class ScheduleVersion {
  const ScheduleVersion(this.id, this.name, this.byDay, {this.from, this.to, this.created = ''});
  final String id, name, created;

  /// 'yyyy-MM-dd'. 둘 다 있을 때만 뜻이 있다.
  final String? from, to;

  /// 1(월)~7(일) → 일정
  final Map<int, List<Plan>> byDay;
}

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// 580 → '9:40'
String clock(int m) => '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';

String? _date(Object? v) => v is String && v.length >= 10 ? v.substring(0, 10) : null;
String _text(Object? v) => v is String ? v.trim() : '';

/// 문서들 → 아이마다의 시간표. 지운 아이와 지운 시간표는 뺀다.
List<ScheduleChild> readSchedule(Docs children, Docs versions) {
  final byChild = <String, List<ScheduleVersion>>{};
  for (final v in versions) {
    if (v['deleted'] == true) continue;
    final (id, child, raw) = (_text(v['id']), _text(v['childId']), v['entries']);
    final byDay = <int, List<Plan>>{};
    for (final e in raw is List ? raw : const <Object?>[]) {
      if (e is! Map) continue;
      final (day, start, end) = (e['weekday'], e['start'], e['end']);
      if (day is! num || start is! num || end is! num) continue;
      final period = e['period'];
      (byDay[day.toInt()] ??= []).add(
        Plan(
          start.toInt(),
          end.toInt(),
          _text(e['title']),
          _text(e['kind']),
          period: period is num ? period.toInt() : null,
          place: _text(e['place']),
          memo: _text(e['memo']),
        ),
      );
    }
    (byChild[child] ??= []).add(
      ScheduleVersion(
        id,
        _text(v['name']),
        byDay,
        from: _date(v['startDate']),
        to: _date(v['endDate']),
        created: _text(v['createdAt']),
      ),
    );
  }
  final kids = [
    for (final c in children)
      if (c['deleted'] != true) c,
  ]..sort((a, b) => _order(a).compareTo(_order(b)));
  return [
    for (final c in kids)
      ScheduleChild(
        _text(c['id']),
        _text(c['name']),
        byChild[_text(c['id'])] ?? const [],
        currentId: c['currentVersionId'] as String?,
      ),
  ];
}

int _order(Map<String, dynamic> c) => c['order'] is num ? (c['order'] as num).toInt() : 0;

/// 부모 체험과 시험용 앱에 보여 줄 예시
final sampleSchedule = [
  ScheduleChild('s1', '첫째', [_sample], currentId: 's'),
  ScheduleChild('s2', '둘째', [_sampleCare], currentId: 's'),
];

final _sample = ScheduleVersion('s', '예시 시간표', {
  for (var d = 1; d <= 5; d++)
    d: [
      for (final (i, t) in ['국어', '수학', '과학', '체육', if (d.isOdd) '음악'].indexed)
        Plan(540 + i * 50 + (i > 3 ? 40 : 0), 580 + i * 50 + (i > 3 ? 40 : 0), t, 'school', period: i + 1),
      if (d.isOdd) const Plan(900, 960, '피아노', 'academy', place: '음악 학원'),
      if (d.isEven) const Plan(930, 990, '축구', 'activity', memo: '물통 챙기기'),
    ],
  6: [const Plan(600, 690, '도서관', 'etc')],
});

final _sampleCare = ScheduleVersion('s', '예시 시간표', {
  for (var d = 1; d <= 5; d++) d: [const Plan(540, 960, '어린이집', 'care')],
});
