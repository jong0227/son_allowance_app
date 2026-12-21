import 'dart:convert';

// 하트 계산(순수 함수). DB에 쓰는 일은 heart_service.dart가 한다.
// 규칙: docs/heart/PLAN.md 2장 (heart-plan 브랜치)

/// 하트 규칙 숫자. 써 보면서 맞출 값이라 한곳에 모아 둔다.
class HeartRules {
  HeartRules._();

  /// 기본 할 일을 모두 하면 더 주는 하트
  static const basicAllBonus = 1;

  /// 그날 할 일(기본·노력·도전)을 전부 해내면 더 주는 하트
  static const allDoneBonus = 2;

  /// 이번 주 기본을 다 한 날이 이만큼 이상이면 가족회의에서 주는 하트
  static const weekBonus = 5;
  static const weekBonusMinDays = 5;

  /// 부모 깜짝 하트의 일주일 한도
  static const surpriseWeeklyLimit = 5;

  /// 그날 지급은 다음 날 이 시각 이후에 한다(부모가 승인·거절할 틈을 준다).
  static const settleHour = 6;

  /// 하트가 붙는 묶음. 'power'(여섯 가지 힘)는 기록만 한다.
  static const heartGroups = {'basic', 'effort', 'challenge'};
}

/// 하루 기록에 복사해 두는 할 일 한 줄.
class DayTask {
  final String id;
  final String title;
  final String group;
  final int hearts;
  final String verify;

  const DayTask({
    required this.id,
    required this.title,
    required this.group,
    required this.hearts,
    required this.verify,
  });

  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'group': group, 'hearts': hearts, 'verify': verify};

  static DayTask? fromJson(dynamic j) {
    if (j is! Map) return null;
    final id = j['id'];
    if (id is! String || id.isEmpty) return null;
    final hearts = j['hearts'];
    return DayTask(
      id: id,
      title: j['title'] is String ? j['title'] as String : '',
      group: j['group'] is String ? j['group'] as String : 'basic',
      hearts: hearts is num ? hearts.toInt() : 0,
      verify: j['verify'] == 'parent' ? 'parent' : 'self',
    );
  }

  static String encodeList(List<DayTask> tasks) =>
      jsonEncode(tasks.map((t) => t.toJson()).toList());

  /// 손상된 항목은 건너뛴다(옛 기기·다른 버전이 쓴 값이 섞여도 지급이 멈추지 않게).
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

/// 졸업 단계에 따라 하트를 줄인다. 0=그대로, 1=반(올림), 2=기록만.
int fadedHearts(int hearts, int fadeStep) => switch (fadeStep) {
      <= 0 => hearts,
      1 => (hearts + 1) ~/ 2,
      _ => 0,
    };

/// 요일 비트(0=월 … 6=일)에 그 날짜가 들어 있는지.
bool runsOn(int weekdays, DateTime date) => (weekdays >> (date.weekday - 1)) & 1 == 1;

/// 원장에 쓸 지급 한 줄.
class HeartGrant {
  final String id;
  final String source;
  final int amount;
  final String? refId;
  const HeartGrant(this.id, this.source, this.amount, [this.refId]);

  @override
  String toString() => '$id:$source:$amount';
}

String ymd(DateTime d) =>
    '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// 그 주의 월요일
DateTime mondayOf(DateTime d) => dayOf(d).subtract(Duration(days: d.weekday - 1));

/// 체크가 하트로 인정되는 상태인지. 'waiting'은 지급 때 자동 승인되므로 인정한다.
bool countsAsDone(String status) => status == 'done' || status == 'approved' || status == 'waiting';

/// 하루치 지급을 계산한다.
///
/// [doneTaskIds]: 그날 인정된 체크(거절·해제 제외)의 할 일 id.
/// 같은 날 같은 결과면 같은 id가 나오므로 두 폰이 각자 계산해도 한 번만 들어간다.
List<HeartGrant> computeDayGrants({
  required String childId,
  required DateTime date,
  required List<DayTask> tasks,
  required Set<String> doneTaskIds,
  bool rest = false,
}) {
  if (rest) return const [];
  final d = ymd(date);
  final grants = <HeartGrant>[];

  for (final t in tasks) {
    if (!RuleGroups.earns(t.group)) continue;
    if (!doneTaskIds.contains(t.id)) continue;
    if (t.hearts <= 0) continue;
    grants.add(HeartGrant('hg_${childId}_${d}_${t.id}', t.group, t.hearts, t.id));
  }

  final basics = tasks.where((t) => t.group == 'basic').toList();
  if (basics.isNotEmpty && basics.every((t) => doneTaskIds.contains(t.id))) {
    grants.add(HeartGrant('hb_${childId}_$d', 'basicAll', HeartRules.basicAllBonus));
  }

  // '전부 해냄'은 기본 위에 노력·도전까지 해낸 날의 보너스다. 기본만 있는 날은
  // '기본 넷 다'(+1)로 끝난다 — 안 그러면 기본만으로 7개가 돼 '기본 최대 5'가 깨진다.
  final earning = tasks.where((t) => RuleGroups.earns(t.group)).toList();
  final hasBeyondBasic = earning.any((t) => t.group != 'basic');
  if (hasBeyondBasic && earning.every((t) => doneTaskIds.contains(t.id))) {
    grants.add(HeartGrant('ha_${childId}_$d', 'allDone', HeartRules.allDoneBonus));
  }
  return grants;
}

class RuleGroups {
  RuleGroups._();
  static bool earns(String group) => HeartRules.heartGroups.contains(group);
}

/// 그날 지급할 때가 됐는지(다음 날 [HeartRules.settleHour]시 이후).
bool isDueForSettle(DateTime date, DateTime now) =>
    !now.isBefore(dayOf(date).add(const Duration(days: 1, hours: HeartRules.settleHour)));

/// 원장 합계 = 잔액. 지워진 줄은 빼고 넘겨야 한다.
int heartBalance(Iterable<int> amounts) => amounts.fold(0, (a, b) => a + b);
