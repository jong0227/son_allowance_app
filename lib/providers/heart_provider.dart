import 'dart:async';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../services/heart_calc.dart';
import '../services/heart_service.dart';
import 'database_provider.dart';
import 'settings_provider.dart';

final heartServiceProvider = Provider((ref) => HeartService(ref.watch(databaseProvider)));

/// 오늘 날짜. 앱을 켜 둔 채 자정이 지나도 화면이 어제에 머물지 않게 1분마다 확인한다
/// (날짜가 바뀔 때만 화면을 다시 그린다).
class TodayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final timer = Timer.periodic(const Duration(minutes: 1), (_) => refresh());
    ref.onDispose(timer.cancel);
    return dayOf(DateTime.now());
  }

  void refresh() {
    final now = dayOf(DateTime.now());
    if (now != state) state = now;
  }
}

final todayProvider = NotifierProvider<TodayNotifier, DateTime>(TodayNotifier.new);

/// 이 아이의 하트 잔액(원장 합계). 하트 표가 바뀌면 다시 센다.
final heartBalanceProvider = StreamProvider.family<int, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  final sum = db.heartLedger.amount.sum();
  return (db.selectOnly(db.heartLedger)
        ..addColumns([sum])
        ..where(db.heartLedger.childId.equals(childId) & db.heartLedger.deletedAt.isNull()))
      .map((r) => r.read(sum) ?? 0)
      .watchSingle();
});

/// 원장 id → 하트 수(칭찬 카드에 붙은 하트를 보여 줄 때)
final heartAmountsProvider = StreamProvider.family<Map<String, int>, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.heartLedger)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull()))
      .watch()
      .map((rows) => {for (final r in rows) r.id: r.amount});
});

/// 지워지지 않은 할 일 전부(졸업한 것 포함)
final heartTasksProvider = StreamProvider.family<List<HeartTask>, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.heartTasks)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.startedAt)]))
      .watch();
});

/// 졸업을 물어볼 할 일
final graduationCandidatesProvider = FutureProvider.family<List<HeartTask>, String>((
  ref,
  childId,
) {
  ref.watch(heartTasksProvider(childId));
  ref.watch(todayProvider);
  return ref.watch(heartServiceProvider).graduationCandidates(childId);
});

typedef ChildDay = ({String childId, DateTime date});

final heartDayRowProvider = StreamProvider.family<HeartDay?, ChildDay>((ref, k) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.heartDays)
        ..where((t) => t.id.equals(HeartService.dayId(k.childId, k.date)) & t.deletedAt.isNull()))
      .watchSingleOrNull();
});

final heartDoneProvider = StreamProvider.family<Set<String>, ChildDay>((ref, k) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.heartChecks)
        ..where((t) =>
            t.childId.equals(k.childId) & t.date.equals(dayOf(k.date)) & t.deletedAt.isNull()))
      .watch()
      .map((rows) => {for (final r in rows) r.taskId});
});

/// 화면에 그릴 하루: 할 일 목록 + 체크한 것 + 쉼
class DayView {
  const DayView(this.tasks, this.done, this.rest);
  final List<DayTask> tasks;
  final Set<String> done;
  final bool rest;

  List<DayTask> get basics => tasks.where((t) => t.group != 'power').toList();
  List<DayTask> ofPower(HeartPower p) =>
      tasks.where((t) => t.group == 'power' && t.power == p.no).toList();
  int doneIn(List<DayTask> list) => list.where((t) => done.contains(t.id)).length;
}

/// 아직 읽는 중이면 null.
final heartDayViewProvider = Provider.family<DayView?, ChildDay>((ref, k) {
  final today = ref.watch(todayProvider);
  final tasks = ref.watch(heartTasksProvider(k.childId)).valueOrNull;
  final row = ref.watch(heartDayRowProvider(k));
  final done = ref.watch(heartDoneProvider(k)).valueOrNull;
  if (tasks == null || done == null || !row.hasValue) return null;
  return DayView(
    HeartService.viewTasks(
        date: k.date, today: today, tasks: tasks, day: row.value, done: done),
    done,
    row.value?.rest ?? false,
  );
});

/// 칭찬·자랑·제안·봤어요. 새것부터.
final heartNotesProvider = StreamProvider.family<List<HeartNote>, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.heartNotes)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();
});

final heartActivitiesProvider = StreamProvider.family<List<HeartActivity>, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.heartActivities)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();
});

final praiseCardsProvider = Provider.family<List<HeartNote>, String>((ref, childId) =>
    (ref.watch(heartNotesProvider(childId)).valueOrNull ?? const [])
        .where((n) => n.kind == 'praise')
        .toList());

/// 대상 id → '봤어요' 줄
final seenProvider = Provider.family<Map<String, HeartNote>, String>((ref, childId) => {
      for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[])
        if (n.kind == 'seen' && n.id.startsWith('hs_')) n.id.substring(3): n,
    });

enum StoryKind {
  english('영어 일기', 'act_english', '오늘 있었던 일을 영어로 적어 봐'),
  reading('독서 기록', 'act_reading', '어떤 장면이 가장 기억에 남아?'),
  mind('마음 일기', 'act_mind', '오늘 고마웠던 일이나 내 기분을 적어 봐'),
  brag('자랑하기', 'praise_card', '스스로 뿌듯했던 일을 들려줘'),
  suggest('할 일 제안하기', 'day_record', '새로 해 보고 싶은 할 일이 있어?');

  const StoryKind(this.label, this.icon, this.hint);
  final String label;
  final String icon;
  final String hint;

  bool get isNote => this == brag || this == suggest;
}

/// 아이가 남긴 이야기 하나(글 활동과 자랑·제안을 한 모양으로).
class Story {
  const Story(
      {required this.id,
      required this.kind,
      required this.date,
      required this.text,
      this.title,
      this.power,
      this.seen});
  final String id;
  final StoryKind kind;
  final DateTime date;
  final String text;
  final String? title;
  final int? power;
  final HeartNote? seen;
}

final storiesProvider = Provider.family<List<Story>, String>((ref, childId) {
  final seen = ref.watch(seenProvider(childId));
  final out = <Story>[];
  for (final a in ref.watch(heartActivitiesProvider(childId)).valueOrNull ?? const []) {
    final kind = StoryKind.values.where((k) => !k.isNote && k.name == a.type).firstOrNull;
    if (kind == null) continue;
    out.add(Story(
        id: a.id,
        kind: kind,
        date: a.date,
        text: a.body ?? '',
        title: a.title,
        seen: seen[a.id]));
  }
  for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const []) {
    final kind = StoryKind.values.where((k) => k.isNote && k.name == n.kind).firstOrNull;
    if (kind == null) continue;
    out.add(Story(
        id: n.id, kind: kind, date: n.date, text: n.message, power: n.power, seen: seen[n.id]));
  }
  out.sort((a, b) => b.date.compareTo(a.date));
  return out;
});

/// 이번 주 그 힘에 남은 이야기·칭찬 개수(마음 셋에 막대 대신 보여 준다)
final powerStoriesProvider =
    Provider.family<List<HeartNote>, ({String childId, int power})>((ref, k) {
  final monday = mondayOf(ref.watch(todayProvider));
  return (ref.watch(heartNotesProvider(k.childId)).valueOrNull ?? const [])
      .where((n) =>
          n.power == k.power &&
          (n.kind == 'praise' || n.kind == 'brag') &&
          !n.date.isBefore(monday))
      .toList();
});

/// 이번 주 칭찬으로 준 하트(부모에게만 보이는 안내)
final weeklyPraiseHeartsProvider = Provider.family<int, String>((ref, childId) {
  final monday = mondayOf(ref.watch(todayProvider));
  final amounts = ref.watch(heartAmountsProvider(childId)).valueOrNull ?? const {};
  return ref
      .watch(praiseCardsProvider(childId))
      .where((n) => !n.date.isBefore(monday))
      .fold(0, (a, n) => a + (amounts[n.ledgerId] ?? 0));
});

/// 이 폰에서 펼쳐 본 칭찬 카드(기기에만 저장). 시각이 아니라 id로 기억한다 —
/// 늦게 도착한 카드도 '새 카드'로 보이게.
class OpenedCardsNotifier extends Notifier<Set<String>> {
  static const _key = 'heartOpenedCards';

  @override
  Set<String> build() =>
      (ref.watch(sharedPreferencesProvider).getStringList(_key) ?? const []).toSet();

  void open(String id) {
    if (state.contains(id)) return;
    final list = [...state, id];
    // 새 카드로 치는 기간(14일)에 이만큼 쌓일 일은 없다.
    final kept = list.length > 300 ? list.sublist(list.length - 300) : list;
    state = kept.toSet();
    ref.read(sharedPreferencesProvider).setStringList(_key, kept);
  }
}

final openedCardsProvider =
    NotifierProvider<OpenedCardsNotifier, Set<String>>(OpenedCardsNotifier.new);

/// 아직 안 펼쳐 본 최근 2주 칭찬 카드(오래된 것부터 — 온 순서대로 펼친다)
final newCardsProvider = Provider.family<List<HeartNote>, String>((ref, childId) {
  final from = ref.watch(todayProvider).subtract(const Duration(days: 14));
  final opened = ref.watch(openedCardsProvider);
  return ref
      .watch(praiseCardsProvider(childId))
      .where((n) => !opened.contains(n.id) && !n.date.isBefore(from))
      .toList()
      .reversed
      .toList();
});
