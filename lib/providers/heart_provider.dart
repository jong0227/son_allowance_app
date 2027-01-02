import 'dart:async';
import 'dart:convert';
import 'dart:math' show max;
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../data/coupon_levels.dart';
import '../data/dday.dart';
import '../data/friends.dart';
import '../data/playgrounds.dart';
import '../data/stickers.dart';
import '../data/heart_prompts.dart';
import '../services/duel.dart';
import '../services/heart_calc.dart';
import '../services/heart_service.dart';
import '../practice.dart';
import 'database_provider.dart';
import 'settings_provider.dart';
import 'tier_provider.dart';

final heartServiceProvider = Provider(
  (ref) => ref.watch(practiceProvider) == null
      ? HeartService(ref.watch(databaseProvider))
      : HeartService(ref.watch(databaseProvider), spinsPerWeek: practiceSpins),
);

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

/// 이번 주 가족회의를 준비할 때인지(금요일 저녁 6시부터 일요일까지). 앱을 켜 둔 채로도 바뀐다.
class MeetingTimeNotifier extends Notifier<bool> {
  @override
  bool build() {
    final timer = Timer.periodic(const Duration(minutes: 1), (_) => state = isMeetingTime(DateTime.now()));
    ref.onDispose(timer.cancel);
    return isMeetingTime(DateTime.now());
  }
}

final meetingTimeProvider = NotifierProvider<MeetingTimeNotifier, bool>(MeetingTimeNotifier.new);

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

/// 하트가 오간 내역. 새것부터.
final heartLedgerProvider = StreamProvider.family<List<HeartLedgerEntry>, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.heartLedger)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();
});

/// 원장 id → 하트 수(칭찬 카드에 붙은 하트를 보여 줄 때)
final heartAmountsProvider = Provider.family<AsyncValue<Map<String, int>>, String>((ref, childId) =>
    ref
        .watch(heartLedgerProvider(childId))
        .whenData((rows) => {for (final r in rows) r.id: r.amount}));

/// 지워지지 않은 할 일 전부(졸업한 것 포함)
final heartTasksProvider = StreamProvider.family<List<HeartTask>, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.heartTasks)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.id)]))
      .watch();
});

/// 나중에 생긴 기본 할 일 가운데 아직 넣지도, 싫다고 하지도 않은 것의 번호
final newStartersProvider = StreamProvider.family<List<int>, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.heartTasks)..where((t) => t.childId.equals(childId))).watch().map((rows) {
    if (rows.every((t) => t.deletedAt != null)) return const []; // 처음이면 '한 번에 넣기'가 있다
    final ids = {for (final t in rows) t.id};
    return [
      for (var i = HeartService.laterStarters; i < HeartService.starters.length; i++)
        if (!ids.contains(HeartService.starterId(childId, i))) i,
    ];
  });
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

/// 같은 주의 다른 날에 해낸 할 일('하루만' 하는 일을 빼는 데 쓴다)
final heartElsewhereProvider = StreamProvider.family<Set<String>, ChildDay>((ref, k) {
  final db = ref.watch(databaseProvider);
  final monday = mondayOf(k.date);
  return (db.select(db.heartChecks)
        ..where((t) =>
            t.childId.equals(k.childId) &
            t.deletedAt.isNull() &
            t.date.isBiggerOrEqualValue(monday) &
            t.date.isSmallerThanValue(DateTime(monday.year, monday.month, monday.day + 7)) &
            t.date.equals(dayOf(k.date)).not()))
      .watch()
      .map((rows) => {for (final r in rows) r.taskId});
});

/// 화면에 그릴 하루: 할 일 목록 + 체크한 것 + 쉼
class DayView {
  DayView(List<DayTask> all, this.done, this.rest)
      : tasks = [for (final t in all) if (!isNone(t, done)) t],
        none = [for (final t in all) if (isNone(t, done)) t];
  final List<DayTask> tasks;

  /// 그날은 없었다고 한 일(숙제가 없었어요). 세지 않는다.
  final List<DayTask> none;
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
  final elsewhere = ref.watch(heartElsewhereProvider(k)).valueOrNull;
  if (tasks == null || done == null || elsewhere == null || !row.hasValue) return null;
  return DayView(
    HeartService.viewTasks(
        date: k.date,
        today: today,
        tasks: tasks,
        day: row.value,
        done: done,
        doneElsewhere: elsewhere),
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

/// 기본 친구 외에 가끔 나올 동물 친구들. 부모가 아이마다 고른다.
final friendsOfProvider = Provider.family<List<HeartFriend>, String>((ref, childId) {
  final id = HeartService.friendsId(childId);
  return decodeFriends((ref.watch(heartNotesProvider(childId)).valueOrNull ?? const [])
      .where((n) => n.id == id)
      .firstOrNull
      ?.message);
});

/// 기다리는 날(생일·크리스마스). 가까운 날부터.
final ddaysProvider = Provider.family<List<DDay>, String>((ref, childId) {
  final prefix = HeartService.ddayPrefix(childId);
  return DDay.upcoming([
    for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[])
      if (n.kind == 'dday' && n.id.startsWith(prefix))
        ?DDay.decode(n.id.substring(prefix.length), n.message),
  ], ref.watch(todayProvider));
});

/// '오늘' 화면 위에 보여 줄 기다리는 날의 key. null이면 가장 가까운 날.
/// 사람마다 보고 싶은 날이 달라 이 폰에만 둔다(동기화하지 않는다).
class DDayPin extends FamilyNotifier<String?, String> {
  String get _pref => 'ddayPin_$arg';

  @override
  String? build(String childId) => ref.watch(sharedPreferencesProvider).getString(_pref);

  Future<void> pick(String? key) async {
    state = key;
    final prefs = ref.read(sharedPreferencesProvider);
    key == null ? await prefs.remove(_pref) : await prefs.setString(_pref, key);
  }
}

final ddayPinProvider = NotifierProvider.family<DDayPin, String?, String>(DDayPin.new);

/// '오늘' 화면에 보여 줄 날. 고른 날이 지났거나 지워졌으면 가장 가까운 날로 돌아간다.
final shownDDayProvider = Provider.family<DDay?, String>((ref, childId) {
  final days = ref.watch(ddaysProvider(childId));
  final pin = ref.watch(ddayPinProvider(childId));
  return days.where((d) => d.key == pin).firstOrNull ?? days.firstOrNull;
});

/// 지금 보고 있는 아이의 id
final currentChildIdProvider = Provider<String?>((ref) {
  final settings = ref.watch(settingsProvider);
  return (settings.isChild ? settings.deviceChildId : null) ??
      ref.watch(selectedChildIdProvider) ??
      ref.watch(childrenListProvider).valueOrNull?.firstOrNull?.id;
});

/// 부모가 정한 대결 난이도. 정한 적이 없으면 보통
final duelLevelProvider = Provider.family<DuelLevel, String>((ref, childId) {
  final id = HeartService.duelId(childId);
  final notes = ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[];
  return DuelLevel.of(notes.where((n) => n.id == id).firstOrNull?.message);
});

/// 지금 보고 있는 아이의 친구들
final friendsProvider = Provider<List<HeartFriend>>((ref) {
  final id = ref.watch(currentChildIdProvider);
  return id == null ? HeartFriend.values : ref.watch(friendsOfProvider(id));
});

/// 그 주에 아이가 고른 가족회의 발표
final pitchProvider =
    Provider.family<WeekPitch?, ({String childId, DateTime monday})>((ref, k) {
  final id = HeartService.pitchId(k.childId, k.monday);
  final notes = ref.watch(heartNotesProvider(k.childId)).valueOrNull ?? const <HeartNote>[];
  final row = notes.where((n) => n.id == id).firstOrNull;
  if (row == null) return null;
  final own = {
    for (final n in notes)
      if (n.kind == 'did' || n.kind == 'brag') n.message,
  };
  return WeekPitch.decode(row.message).splitCards({
    for (final n in notes)
      if (n.kind == 'praise' && !own.contains(n.message)) n.message: n.id,
  });
});

/// 가족회의에서 부모가 남긴 한마디(그 주). 빈 글은 뺀다.
/// AI가 정리한 한 주. 아직 없으면 null.
final weekReportProvider =
    Provider.family<WeekReport?, ({String childId, DateTime monday})>((ref, k) {
  final id = HeartService.reportId(k.childId, k.monday);
  final row = (ref.watch(heartNotesProvider(k.childId)).valueOrNull ?? const <HeartNote>[])
      .where((n) => n.id == id)
      .firstOrNull;
  return row == null ? null : WeekReport.decode(row.message);
});

final feedbackProvider =
    Provider.family<List<HeartNote>, ({String childId, DateTime monday})>((ref, k) => [
          for (final n in ref.watch(heartNotesProvider(k.childId)).valueOrNull ?? const <HeartNote>[])
            if (n.kind == 'weekback' && dayOf(n.date) == k.monday && n.message.isNotEmpty) n,
        ]);

/// 부모가 정한 주말 선물. 정하지 않았으면 null.
typedef WeekendGift = ({String id, String author, List<String> items});

final weekendGiftProvider =
    Provider.family<WeekendGift?, ({String childId, DateTime monday})>((ref, k) {
  final id = HeartService.weekendGiftId(k.childId, k.monday);
  final row = (ref.watch(heartNotesProvider(k.childId)).valueOrNull ?? const <HeartNote>[])
      .where((n) => n.id == id)
      .firstOrNull;
  if (row == null) return null;
  final items = (jsonDecode(row.message) as List).whereType<String>().toList();
  return items.isEmpty ? null : (id: row.id, author: row.author, items: items);
});

/// 최근 4주 동안 그 할 일이 있던 날과 해낸 날(습관 졸업을 정할 때 본다). 쉰 날은 뺀다.
typedef HabitScore = ({int done, int total});

final habitScoresProvider = Provider.autoDispose.family<Map<String, HabitScore>, String>((ref, childId) {
  final today = ref.watch(todayProvider);
  final days = ref
          .watch(heartRangeProvider((
            childId: childId,
            from: DateTime(today.year, today.month, today.day - 28),
            to: today, // 오늘은 아직 안 끝났다
          )))
          .valueOrNull ??
      const {};
  final out = <String, HabitScore>{};
  for (final d in days.values) {
    if (d.rest) continue;
    for (final t in d.tasks) {
      final s = out[t.id] ?? (done: 0, total: 0);
      out[t.id] = (done: s.done + (d.done.contains(t.id) ? 1 : 0), total: s.total + 1);
    }
  }
  return out;
});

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

// ---------------- 댓글 ----------------

/// 이야기 id → 댓글(오래된 것부터)
final commentsProvider = Provider.family<Map<String, List<StoryComment>>, String>((ref, childId) {
  final out = <String, List<StoryComment>>{};
  for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[]) {
    if (n.kind != 'comment') continue;
    final c = StoryComment.decode(n.id, n.author, n.date, n.message);
    if (c != null) out.putIfAbsent(c.storyId, () => []).insert(0, c);
  }
  return out;
});

/// 물어본 것들. 새것부터.
final asksProvider = Provider.family<List<Ask>, ({String childId, AskKind kind})>(
  (ref, k) => [
    for (final n in ref.watch(heartNotesProvider(k.childId)).valueOrNull ?? const <HeartNote>[])
      if (n.kind == k.kind.kind) ?Ask.decode(n.id, n.author, n.date, n.message),
  ],
);

/// 부모의 답을 기다리는 소원
final waitingAsksProvider = Provider.family<List<Ask>, String>(
  (ref, childId) => ref
      .watch(asksProvider((childId: childId, kind: AskKind.wish)))
      .where((a) => a.status == AskStatus.wait)
      .toList(),
);

/// 아이가 이 폰에서 아직 안 본 답
final newAnswersProvider = Provider.family<List<Ask>, String>((ref, childId) {
  final opened = ref.watch(openedCardsProvider);
  return ref
      .watch(asksProvider((childId: childId, kind: AskKind.wish)))
      .where((a) => a.status != AskStatus.wait && !opened.contains(a.mark))
      .toList();
});

/// 앱에 바라는 점. 아이가 둘이어도 한곳에 모은다.
typedef Idea = ({String childId, Ask ask});

final ideasProvider = Provider<List<Idea>>((ref) => [
      for (final c in ref.watch(childrenListProvider).valueOrNull ?? const <Child>[])
        for (final a in ref.watch(asksProvider((childId: c.id, kind: AskKind.idea))))
          (childId: c.id, ask: a),
    ]..sort((a, b) => b.ask.date.compareTo(a.ask.date)));

/// 바라는 점에서 이 폰이 아직 안 본 소식. [marks]는 남이 올렸거나 '해결 중'·'해결했어요'로 바꾼 것,
/// [talks]는 바라는 점 id → 남이 단 새 댓글 id들. 맨 위 Lifecraft 글씨의 빨간 점이 된다.
final ideaNewsProvider =
    Provider<({List<String> marks, Map<String, List<String>> talks})>((ref) {
  final from = ref.watch(todayProvider).subtract(const Duration(days: 14));
  final me = ref.watch(settingsProvider.select((s) => s.deviceOwner));
  final opened = ref.watch(openedCardsProvider);
  final marks = <String>[];
  final talks = <String, List<String>>{};
  for (final (:childId, ask: a) in ref.watch(ideasProvider)) {
    final byOther = a.status == AskStatus.wait
        ? a.author != me && !a.date.isBefore(from)
        : a.answeredBy != me;
    if (byOther && !opened.contains(a.mark)) marks.add(a.mark);
    final fresh = [
      for (final c in ref.watch(commentsProvider(childId))[a.id] ?? const <StoryComment>[])
        if (c.author != me && !opened.contains(c.id) && !c.date.isBefore(from)) c.id,
    ];
    if (fresh.isNotEmpty) talks[a.id] = fresh;
  }
  return (marks: marks, talks: talks);
});

/// 이야기나 댓글 id → 하트를 누른 사람들
final likesProvider = Provider.family<Map<String, Set<String>>, String>((ref, childId) {
  final out = <String, Set<String>>{};
  for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[]) {
    if (n.kind == 'like') out.putIfAbsent(n.message, () => {}).add(n.author);
  }
  return out;
});

/// '아빠'·'엄마' → 등록한 얼굴 그림
final facesProvider = Provider.family<Map<String, Uint8List>, String>((ref, childId) => {
      for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[])
        if (n.kind == 'face' && n.message.isNotEmpty) n.author: base64Decode(n.message),
    });

/// 이 폰에서 아직 안 본 남의 댓글(최근 2주). 이야기 id → 개수
final newCommentsProvider = Provider.family<Map<String, int>, String>((ref, childId) {
  final from = ref.watch(todayProvider).subtract(const Duration(days: 14));
  final me = ref.watch(settingsProvider.select((s) => s.deviceOwner));
  final opened = ref.watch(openedCardsProvider);
  final stories = {for (final s in ref.watch(storiesProvider(childId))) s.id};
  final out = <String, int>{};
  ref.watch(commentsProvider(childId)).forEach((story, list) {
    if (!stories.contains(story)) return;
    final n = list
        .where((c) => c.author != me && !opened.contains(c.id) && !c.date.isBefore(from))
        .length;
    if (n > 0) out[story] = n;
  });
  return out;
});

// ---------------- 놀이터 현황 ----------------

/// 놀이 하나의 모습. [on]은 다 한 날(yyyyMMdd, 옛 기록은 없음), [mark]는 이 폰에서 본 것을 기억하는 이름
typedef PlayGame = ({String title, int scenes, int total, String? on, String mark});

extension PlayGameDone on PlayGame {
  bool get done => scenes >= total;
}

/// 과목마다 놀이를 얼마나 했는지(아이 폰의 지도가 남긴 기록에서 센다)
final playStatusProvider =
    Provider.family<Map<PlaySubject, List<PlayGame>>, String>((ref, childId) {
  final rows = {
    for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[])
      if (n.kind == 'map') n.id: n.message,
  };
  Map<String, dynamic> read(PlaySubject s, String key) {
    try {
      final state = jsonDecode(rows[HeartService.mapId(childId, s.name)] ?? '{}') as Map;
      return (state[key] as Map?)?.cast<String, dynamic>() ?? const {};
    } catch (_) {
      return const {};
    }
  }

  return {
    for (final s in PlaySubject.values)
      s: [
        for (final (id, title, total) in s.games)
          (
            title: title,
            scenes: switch (read(s, 'play')[id]) {
              final List l => l.toSet().length,
              _ => 0,
            },
            total: total,
            on: read(s, 'fin')[id]?.toString(),
            mark: 'play_${childId}_${s.name}_$id',
          ),
      ],
  };
});

/// 최근 이틀 안에 다 했고, 이 폰에서 아직 알리지 않은 놀이
final newlyPlayedProvider =
    Provider.family<List<(PlaySubject, PlayGame)>, String>((ref, childId) {
  final opened = ref.watch(openedCardsProvider);
  final from = ymd(ref.watch(todayProvider).subtract(const Duration(days: 1)));
  return [
    for (final MapEntry(key: s, value: games) in ref.watch(playStatusProvider(childId)).entries)
      for (final g in games)
        if (g.done && (g.on ?? '').compareTo(from) >= 0 && !opened.contains(g.mark)) (s, g),
  ];
});

/// 정해 둔 할 일 말고 특별히 한 일. 새것부터.
final didsProvider = Provider.family<List<HeartNote>, String>((ref, childId) =>
    (ref.watch(heartNotesProvider(childId)).valueOrNull ?? const [])
        .where((n) => n.kind == 'did')
        .toList());

/// 최근 두 달에 한 일을 같은 글끼리 한 번씩만. 새것부터(한 번 눌러 다시 적는 목록).
/// '오늘의 도전'에 체크한 것은 그날 카드에만 보이고 여기에는 나오지 않는다.
final recentDidsProvider = Provider.family<List<HeartNote>, String>((ref, childId) {
  final from = ref.watch(todayProvider).subtract(const Duration(days: 60));
  final names = {for (final (_, text) in dailyChallenges) text};
  return ref
      .watch(didsProvider(childId))
      .where((n) => !n.date.isBefore(from) && names.add(n.message))
      .toList();
});

/// 힘마다 무엇을 몇 번 했는지: 체크한 할 일 + 특별히 한 일 + 자랑 + 받은 칭찬
typedef PowerTally = Map<HeartPower, Map<String, int>>;

PowerTally tallyPowers(Map<DateTime, DayView> days, Iterable<HeartNote> notes) {
  final out = <HeartPower, Map<String, int>>{};
  void add(int? power, String what) {
    final p = HeartPower.of(power);
    if (p == null) return;
    final m = out.putIfAbsent(p, () => {});
    m[what] = (m[what] ?? 0) + 1;
  }

  for (final d in days.values) {
    for (final t in d.tasks) {
      if (d.done.contains(t.id)) add(t.power, t.title);
    }
  }
  for (final n in notes) {
    switch (n.kind) {
      case 'did':
        add(n.power, n.message);
      case 'brag':
        add(n.power, '이야기 남기기');
      case 'praise':
        add(n.power, '칭찬받기');
    }
  }
  return out;
}

/// 도감에 모은 스티커들과 아직 안 고른 스티커 수
final stickerBookProvider = Provider.family<StickerBook, String>((ref, childId) {
  int? base;
  final picks = <HeartNote>[];
  for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[]) {
    if (n.kind == 'stickerbase') base = int.tryParse(n.message);
    if (n.kind == 'sticker') picks.add(n);
  }
  picks.sort((a, b) => a.date.compareTo(b.date));
  return StickerBook(
    earned: stickerCount(ref.watch(storiesProvider(childId)).map((s) => s.date)),
    base: base,
    picks: [for (final n in picks) n.message],
  );
});

final stickerCountProvider = Provider.family<int, String>(
    (ref, childId) => ref.watch(stickerBookProvider(childId)).count);

/// 이야기·댓글·바라는 점의 id → 붙인 사진 이름들
final photosProvider = Provider.family<Map<String, List<String>>, String>((ref, childId) => {
      for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[])
        if (n.kind == 'photo' && n.message.isNotEmpty)
          n.id.substring(HeartService.photosId('').length): n.message.split(','),
    });

final stickersLeftTodayProvider = Provider.family<int, String>((ref, childId) {
  final today = ref.watch(todayProvider);
  final n = ref.watch(storiesProvider(childId)).where((s) => dayOf(s.date) == today).length;
  return n >= stickersPerDay ? 0 : stickersPerDay - n;
});

/// 저축 등급 스티커: 기준 점수가 낮은 순서의 등급, 연 것의 수, 지금 저축 점수.
/// 저장하지 않고 용돈 기록에서 센다 → 두 폰에서 늘 같다.
typedef TierStickers = ({List<Tier> tiers, int have, int score});

final tierStickersProvider = Provider.family<TierStickers?, String>((ref, childId) {
  final tiers = ref.watch(savingsTiersProvider).valueOrNull;
  final score = ref.watch(tierBreakdownProvider(childId)).valueOrNull;
  if (tiers == null || tiers.isEmpty || score == null) return null;
  final sorted = [...tiers]..sort((a, b) {
      final c = a.threshold.compareTo(b.threshold);
      return c != 0 ? c : a.sortOrder.compareTo(b.sortOrder);
    });
  return (
    tiers: sorted,
    have: sorted.where((t) => t.threshold <= score.peakScore).length,
    score: score.tierScore,
  );
});

/// 이 폰에서 이미 축하한 등급 스티커 수(기기에만 저장)
class CheeredTiersNotifier extends FamilyNotifier<int, String> {
  String get _key => 'heartCheeredTiers_$arg';

  @override
  int build(String arg) => ref.watch(sharedPreferencesProvider).getInt(_key) ?? 0;

  void set(int n) {
    state = n;
    ref.read(sharedPreferencesProvider).setInt(_key, n);
  }
}

final cheeredTiersProvider =
    NotifierProvider.family<CheeredTiersNotifier, int, String>(CheeredTiersNotifier.new);

/// 이번 주 그 힘에 남은 이야기·칭찬 개수(마음 셋에 막대 대신 보여 준다)
final powerStoriesProvider =
    Provider.family<List<HeartNote>, ({String childId, int power})>((ref, k) {
  final monday = mondayOf(ref.watch(todayProvider));
  return (ref.watch(heartNotesProvider(k.childId)).valueOrNull ?? const [])
      .where((n) =>
          n.power == k.power &&
          (n.kind == 'praise' || n.kind == 'brag' || n.kind == 'did') &&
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

  void open(String id) => openAll([id]);

  void openAll(Iterable<String> ids) {
    final list = {...state, ...ids}.toList();
    if (list.length == state.length) return;
    // 새것으로 치는 기간(14일)에 이만큼 쌓일 일은 없다.
    final kept = list.length > 900 ? list.sublist(list.length - 900) : list;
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

// ---------------- 내 기록 ----------------

/// [from]부터 [to] 전날까지 하루하루의 모습. 앞으로 올 날은 없다.
typedef DayRange = ({String childId, DateTime from, DateTime to});

DayRange weekRange(String childId, DateTime monday) => (
      childId: childId,
      from: monday,
      to: DateTime(monday.year, monday.month, monday.day + 7),
    );

final heartRangeProvider = StreamProvider.autoDispose.family<Map<DateTime, DayView>, DayRange>((ref, k) {
  final db = ref.watch(databaseProvider);
  final today = ref.watch(todayProvider);
  final tasks = ref.watch(heartTasksProvider(k.childId)).valueOrNull ?? const <HeartTask>[];
  final days = db.select(db.heartDays)
    ..where((t) =>
        t.childId.equals(k.childId) &
        t.deletedAt.isNull() &
        t.date.isBiggerOrEqualValue(k.from) &
        t.date.isSmallerThanValue(k.to));
  final checks = db.select(db.heartChecks)
    ..where((t) =>
        t.childId.equals(k.childId) &
        t.deletedAt.isNull() &
        // 범위 끝에 걸친 주도 통째로 봐야 '하루만' 하는 일을 뺄 수 있다.
        t.date.isBiggerOrEqualValue(mondayOf(k.from)) &
        t.date.isSmallerThanValue(mondayOf(k.to).add(const Duration(days: 7))));

  // 두 표 중 하나만 바뀌어도 함께 다시 읽는다.
  Future<Map<DateTime, DayView>> load() async {
    final rows = {for (final d in await days.get()) dayOf(d.date): d};
    final done = <DateTime, Set<String>>{};
    for (final c in await checks.get()) {
      done.putIfAbsent(dayOf(c.date), () => {}).add(c.taskId);
    }
    final out = <DateTime, DayView>{};
    for (var d = dayOf(k.from);
        d.isBefore(k.to) && !d.isAfter(today);
        d = DateTime(d.year, d.month, d.day + 1)) {
      final row = rows[d];
      final marks = done[d] ?? const <String>{};
      final monday = mondayOf(d);
      final elsewhere = <String>{
        for (var i = 0; i < 7; i++)
          if (i != d.weekday - 1)
            ...?done[DateTime(monday.year, monday.month, monday.day + i)],
      };
      out[d] = DayView(
        HeartService.viewTasks(
            date: d,
            today: today,
            tasks: tasks,
            day: row,
            done: marks,
            doneElsewhere: elsewhere),
        marks,
        row?.rest ?? false,
      );
    }
    return out;
  }

  return (() async* {
    yield await load();
    yield* db
        .tableUpdates(TableUpdateQuery.onAllTables([db.heartDays, db.heartChecks]))
        .asyncMap((_) => load());
  })();
});

// ---------------- 하트 가게 ----------------

/// 이 아이가 고를 수 있는 소원(가족 공통 + 이 아이 것). 싼 것부터.
final wishesProvider = StreamProvider.family<List<Wish>, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.wishes)
        ..where((t) =>
            t.deletedAt.isNull() &
            t.enabled.equals(true) &
            (t.childId.isNull() | t.childId.equals(childId)))
        ..orderBy([(t) => OrderingTerm.asc(t.price), (t) => OrderingTerm.asc(t.sortOrder)]))
      .watch();
});

/// 소원 신청. 새것부터.
final wishOrdersProvider = StreamProvider.family<List<WishOrder>, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.wishOrders)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.requestedAt)]))
      .watch();
});

final waitingWishesProvider = Provider.family<List<WishOrder>, String>((ref, childId) =>
    (ref.watch(wishOrdersProvider(childId)).valueOrNull ?? const [])
        .where((o) =>
            o.status == 'asked' ||
            (o.status == 'requested' && o.wishId != HeartService.spinGift))
        .toList());

/// 쿠폰함: 게임에서 나와 아직 안 쓴 선물과 할인권. 새것부터.
final couponBoxProvider = Provider.family<List<WishOrder>, String>((ref, childId) =>
    (ref.watch(wishOrdersProvider(childId)).valueOrNull ?? const [])
        .where((o) =>
            o.status == 'coupon' ||
            (o.wishId == HeartService.spinGift && const {'requested', 'asked'}.contains(o.status)))
        .toList());

/// 쿠폰함을 열어 본 뒤에 새로 생긴 것(최근 2주). 빨간 동그라미의 수.
/// 들어준 소원을 축하하는 기억과 섞이지 않게 앞에 글자를 붙인다.
String couponMark(WishOrder o) => 'box_${o.id}';

final newCouponsProvider = Provider.family<List<WishOrder>, String>((ref, childId) {
  final from = ref.watch(todayProvider).subtract(const Duration(days: 14));
  final opened = ref.watch(openedCardsProvider);
  return ref
      .watch(couponBoxProvider(childId))
      .where((o) => !opened.contains(couponMark(o)) && !o.requestedAt.isBefore(from))
      .toList();
});

/// 룰렛에 넣은 선물(가족 공통)
final spinGiftsProvider = StreamProvider<List<Wish>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.wishes)
        ..where((t) => t.deletedAt.isNull() & t.enabled.equals(false) & t.price.equals(0))
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.id)]))
      .watch();
});

/// 이번 주에 더 돌릴 수 있는 횟수
final spinsLeftProvider = Provider.family<int, String>((ref, childId) {
  final prefix = HeartService.spinPrefix(childId, ref.watch(todayProvider));
  final used = (ref.watch(wishOrdersProvider(childId)).valueOrNull ?? const [])
      .where((o) => o.id.startsWith(prefix) && HeartService.usesSpin(o))
      .length;
  return max(0, ref.watch(heartServiceProvider).spinsPerWeek - used);
});

/// 뽑기권: 지금 쓸 수 있는 장수와 이번 주에 받은 장수
final ticketsProvider = Provider.family<({int left, int week}), String>((ref, childId) {
  final monday = mondayOf(ref.watch(todayProvider));
  final all = (ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[])
      .where((n) => n.kind == 'ticket');
  return (
    left: HeartService.unusedTickets(all, ref.watch(wishOrdersProvider(childId)).valueOrNull ?? const [])
        .length,
    week: all.where((n) => !HeartService.isExtraTicket(n) && !n.date.isBefore(monday)).length,
  );
});

/// 부모가 준 특별 뽑기권 가운데 아직 안 쓴 것
final giftTicketsProvider = Provider.family<List<HeartNote>, String>(
  (ref, childId) => HeartService.unusedTickets(
    (ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[])
        .where((n) => n.kind == 'ticket' && HeartService.isGiftTicket(n)),
    ref.watch(wishOrdersProvider(childId)).valueOrNull ?? const [],
  ),
);

/// 아직 안 쓴 할인권. 할인 하트는 priceAtOrder.
final couponsProvider = Provider.family<List<WishOrder>, String>((ref, childId) =>
    (ref.watch(wishOrdersProvider(childId)).valueOrNull ?? const [])
        .where((o) => o.status == 'coupon')
        .toList());

/// 부모가 들어줬는데 아이가 아직 축하를 못 본 소원(최근 2주)
final grantedWishesProvider = Provider.family<List<WishOrder>, String>((ref, childId) {
  final from = ref.watch(todayProvider).subtract(const Duration(days: 14));
  final opened = ref.watch(openedCardsProvider);
  return (ref.watch(wishOrdersProvider(childId)).valueOrNull ?? const [])
      .where((o) =>
          o.status == 'done' &&
          !o.isReset &&
          !opened.contains(o.id) &&
          !(o.decidedAt ?? o.requestedAt).isBefore(from))
      .toList();
});

/// 모으는 소원 하나(이 폰에만 저장). 값은 소원 id.
class WishGoalNotifier extends FamilyNotifier<String?, String> {
  String get _key => 'heartGoal_$arg';

  @override
  String? build(String arg) => ref.watch(sharedPreferencesProvider).getString(_key);

  void pick(String? wishId) {
    state = wishId;
    final prefs = ref.read(sharedPreferencesProvider);
    wishId == null ? prefs.remove(_key) : prefs.setString(_key, wishId);
  }
}

final wishGoalProvider =
    NotifierProvider.family<WishGoalNotifier, String?, String>(WishGoalNotifier.new);
