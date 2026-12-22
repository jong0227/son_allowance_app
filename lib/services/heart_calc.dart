import 'dart:convert';

// 하트 계산(순수 함수). DB에 쓰는 일은 heart_service.dart가 한다.
//
// 기본 원칙: 할 일은 기록만 하고, 하트는 부모가 칭찬 카드와 함께만 준다.
// 그래서 여기에는 "몇 개를 줄지" 계산이 없다. 기록을 세는 일만 한다.

/// 써 보면서 맞출 숫자를 한곳에 모아 둔다.
class HeartRules {
  HeartRules._();

  /// 부모 화면에 보여 주는 '보통 일주일에 주는 하트' 기준. 막지 않고 안내만 한다
  /// (두 부모가 비슷한 속도로 주게). 소원 가격표의 50 = 일주일에 맞춘 값.
  static const weeklyGuide = 50;

  /// 아이는 그날 체크를 다음 날 이 시각까지 고칠 수 있다(자기 전에 깜빡한 것).
  /// 그 뒤로는 부모만 고친다.
  static const childEditUntilHour = 6;

  /// 이 날짜 이후로 8~10주 지나면 부모에게 "졸업할까요?"를 묻는다.
  static const graduationAskAfter = Duration(days: 56);
}

/// 하루 기록에 복사해 두는 할 일 한 줄.
class DayTask {
  final String id;
  final String title;
  final String group;

  const DayTask({required this.id, required this.title, required this.group});

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'group': group};

  static DayTask? fromJson(dynamic j) {
    if (j is! Map) return null;
    final id = j['id'];
    if (id is! String || id.isEmpty) return null;
    return DayTask(
      id: id,
      title: j['title'] is String ? j['title'] as String : '',
      group: j['group'] is String ? j['group'] as String : 'basic',
    );
  }

  static String encodeList(List<DayTask> tasks) =>
      jsonEncode(tasks.map((t) => t.toJson()).toList());

  /// 손상된 항목은 건너뛴다(다른 버전 폰이 쓴 값이 섞여도 기록 화면이 멈추지 않게).
  static List<DayTask> decodeList(String raw) {
    try {
      final v = jsonDecode(raw);
      if (v is! List) return const [];
      return v.map(DayTask.fromJson).whereType<DayTask>().toList();
    } catch (_) {
      return const [];
    }
  }
}

/// 요일 비트(0=월 … 6=일)에 그 날짜가 들어 있는지.
bool runsOn(int weekdays, DateTime date) => (weekdays >> (date.weekday - 1)) & 1 == 1;

String ymd(DateTime d) =>
    '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// 그 주의 월요일
DateTime mondayOf(DateTime d) => dayOf(d).subtract(Duration(days: d.weekday - 1));

/// 아이가 그날 체크를 아직 고칠 수 있는지(다음 날 [HeartRules.childEditUntilHour]시 전까지).
bool childCanEdit(DateTime date, DateTime now) => now.isBefore(
    dayOf(date).add(const Duration(days: 1, hours: HeartRules.childEditUntilHour)));

/// 기록 격자 한 칸의 상태
enum DayMark {
  /// 기본을 다 함
  full,

  /// 몇 개 함(한 만큼 인정 — 빨간색이 아니라 그냥 일부 채움)
  partial,

  /// 하나도 안 함: 회색 '–'
  none,

  /// 쉼(아픈 날·여행)
  rest,

  /// 그날 기본 할 일이 없었음
  empty,
}

/// 하루를 기록 격자 한 칸으로 요약한다. 기본(basic) 할 일만 센다.
DayMark markDay({required List<DayTask> tasks, required Set<String> doneTaskIds, bool rest = false}) {
  if (rest) return DayMark.rest;
  final basics = tasks.where((t) => t.group == 'basic').toList();
  if (basics.isEmpty) return DayMark.empty;
  final done = basics.where((t) => doneTaskIds.contains(t.id)).length;
  if (done == basics.length) return DayMark.full;
  return done == 0 ? DayMark.none : DayMark.partial;
}

/// 원장 합계 = 잔액. 지워진 줄은 빼고 넘겨야 한다.
int heartBalance(Iterable<int> amounts) => amounts.fold(0, (a, b) => a + b);
