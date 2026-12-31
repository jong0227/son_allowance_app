import '../timetable/domain/models.dart';

/// 부모 체험과 시험용 앱의 Time에 보여 줄 예시. 모양은 가족 시간표 앱이 저장하는 문서와 같다.
final Map<String, List<Map<String, dynamic>>> sampleSchedule = () {
  final at = DateTime(2026, 9);
  Child kid(int i, String name, Institution school, {int grade = 0}) => Child(
    id: 's$i',
    name: name,
    colorIndex: i,
    institution: school,
    grade: grade,
    order: i,
    currentVersionId: 'v$i',
    updatedAt: at,
  );
  Entry e(
    int kid,
    int day,
    int start,
    int end,
    String title,
    EntryKind kind, {
    int? period,
    String place = '',
  }) => Entry(
    id: 'e$kid-$day-$start',
    weekday: day,
    start: start,
    end: end,
    title: title,
    kind: kind,
    period: period,
    place: place,
  );
  TimetableVersion table(int i, String name, List<Entry> entries) => TimetableVersion(
    id: 'v$i',
    childId: 's$i',
    name: name,
    entries: entries,
    createdAt: at,
    updatedAt: at,
  );
  const starts = [540, 590, 640, 690, 780];
  const lessons = ['국어', '수학', '과학', '체육', '음악'];
  return {
    'members': <Map<String, dynamic>>[],
    'children': [
      kid(0, '첫째', Institution.elementary, grade: 3).toJson(),
      kid(1, '둘째', Institution.daycare).toJson(),
    ],
    'versions': [
      table(0, '3학년 2학기', [
        for (var d = 1; d <= 5; d++) ...[
          for (var i = 0; i < (d.isOdd ? 5 : 4); i++)
            e(
              0,
              d,
              starts[i],
              starts[i] + 40,
              lessons[(i + d) % 5],
              EntryKind.school,
              period: i + 1,
            ),
          if (d.isOdd) e(0, d, 900, 960, '피아노', EntryKind.academy, place: '음악 학원'),
          if (d.isEven) e(0, d, 930, 990, '축구', EntryKind.activity, place: '운동장'),
        ],
        e(0, 6, 600, 690, '도서관', EntryKind.etc),
      ]).toJson(),
      table(1, '하늘반', [
        for (var d = 1; d <= 5; d++) e(1, d, 540, 960, '어린이집', EntryKind.care),
      ]).toJson(),
    ],
    'comments': [
      Comment(
        id: 'c',
        entryId: 'e0-3-900',
        versionId: 'v0',
        childId: 's0',
        authorId: 'm',
        authorName: '엄마',
        text: '오늘은 10분 늦게 끝나요',
        createdAt: at,
      ).toJson(),
    ],
  };
}();
