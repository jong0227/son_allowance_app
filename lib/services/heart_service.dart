import 'dart:convert';
import 'dart:math' show Random, min;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../data/app_database.dart';
import '../data/coupon_levels.dart';
import '../data/stickers.dart';
import '../data/dday.dart';
import '../data/friends.dart';
import '../data/wish_ideas.dart';
import 'duel.dart';
import 'heart_calc.dart';

/// 아이가 고칠 수 있는 때가 지난 기록을 고치려 할 때.
class HeartDayLocked implements Exception {
  final DateTime date;
  HeartDayLocked(this.date);
  @override
  String toString() => '지난 날 기록은 엄마 아빠가 고칠 수 있어요.';
}

/// 하트가 모자라거나 입력이 잘못됐을 때.
class HeartRefused implements Exception {
  final String message;
  HeartRefused(this.message);
  @override
  String toString() => message;
}

/// 하트 기록과 칭찬·소원을 DB에 쓰는 곳.
///
/// 기본 원칙: 할 일 체크는 **기록만** 남는다. 하트는 [praise]로 부모가 칭찬 카드와
/// 함께 줄 때만 생긴다. 하트 원장 id
/// - 칭찬 하트  무작위 id(사람이 한 번 누른 것)
/// - 소원 쓰기  hp_{orderId}
/// - 정정       무작위 id
/// - 룰렛       spin_{아이}_{그 주 월요일}_{몇 번째}
class HeartService {
  final AppDatabase db;

  /// 일주일에 할 수 있는 게임 횟수. 부모 체험(`practice.dart`)에서만 늘린다.
  final int spinsPerWeek;
  const HeartService(this.db, {this.spinsPerWeek = HeartRules.spinsPerWeek});

  static String dayId(String childId, DateTime date) => 'hd_${childId}_${ymd(date)}';
  static String checkId(String childId, DateTime date, String taskId) =>
      'hc_${childId}_${ymd(date)}_$taskId';

  // ---------------- 할 일 ----------------

  /// 그 날짜에 하는 할 일(지워지지 않고, 시작했고, 졸업 전이고, 요일이 맞는 것)
  Future<List<HeartTask>> tasksFor(String childId, DateTime date) async {
    final day = dayOf(date);
    final rows = await (db.select(db.heartTasks)
          ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm(expression: t.sortOrder),
            (t) => OrderingTerm(expression: t.id),
          ]))
        .get();
    return rows.where((t) => activeOn(t, day)).toList();
  }

  /// 그 날짜에 하는 할 일인지(시작했고, 졸업 전이고, 요일이 맞는지)
  static bool activeOn(HeartTask t, DateTime date) {
    final day = dayOf(date);
    return !dayOf(t.startedAt).isAfter(day) &&
        (t.graduatedAt == null || dayOf(t.graduatedAt!).isAfter(day)) &&
        runsOn(t.weekdays, day);
  }

  static DayTask toDayTask(HeartTask t) => DayTask(
      id: t.id,
      title: t.title,
      group: t.taskGroup,
      power: t.power,
      once: t.weekdays & onceAWeek != 0,
      lastDay: (t.weekdays & 127).bitLength - 1);

  /// 화면에 보여 줄 그날의 할 일. 지난 날은 남겨 둔 목록 그대로,
  /// 오늘은 지금 할 일 + 이미 체크했는데 지워진 할 일. ([ensureDay]와 같은 규칙)
  static List<DayTask> viewTasks({
    required DateTime date,
    required DateTime today,
    required List<HeartTask> tasks,
    required HeartDay? day,
    required Set<String> done,
    Set<String> doneElsewhere = const {},
  }) {
    List<DayTask> settle(List<DayTask> list) =>
        settleOnce(list, date: date, today: today, done: done, elsewhere: doneElsewhere);
    final saved = day == null ? null : DayTask.decodeList(day.tasksSnapshot);
    if (saved != null && dayOf(date) != dayOf(today)) return settle(saved);
    final live = tasks.where((t) => activeOn(t, date)).map(toDayTask).toList();
    final ids = {for (final t in live) t.id};
    return settle([
      ...live,
      ...?saved?.where((t) => !ids.contains(t.id) && done.contains(t.id)),
    ]);
  }

  /// 처음 쓰는 가족에게 넣어 주는 할 일(PLAN 1장). 부모가 고치고 지울 수 있다.
  static const starters = <(String, int?, String?)>[
    ('밥 잘 먹기', null, null),
    (_bag, null, null),
    ('방 정리하기', null, '20:30'),
    (_brush, null, null),
    ('밥 스스로 먹기', 1, null),
    ('양치 스스로 하기', 1, null),
    ('샤워 스스로 하기', 1, null),
    ('숙제 먼저 하기', 2, null),
    ('Brilliant 즐기기', 4, null),
    ('골고루 먹기', 5, null),
    // 번호가 id라 새 할 일은 뒤에만 붙인다.
    ('내가 먹은 그릇 정리하기', 1, null),
    ('집에 오면 편한 옷 갈아입기', null, null),
    (_schoolMeal, 4, null),
    (_recycle, 2, null),
    (_library, 5, null),
    (_shower, null, null),
    (_mondayBag, null, null),
  ];
  static const _schoolMeal = '학교에서 잡곡밥 잘 먹기';
  static const _recycle = '분리수거 하기';
  static const _library = '도서관 가기';
  static const _bag = '가방 정리하기';
  static const _mondayBag = '월요일 가방 정리하기';
  static const _brush = '양치하고 자기';
  static const _shower = '샤워하고 자기';
  static const _brushAndShower = '양치하고 샤워하고 자기'; // v2.5.4까지는 하나였다

  /// 매일이 아닌 기본 할 일의 요일
  static const _starterDays = {
    _schoolMeal: 31, // 급식은 월~금
    _recycle: 64, // 일요일
    _library: 96 | onceAWeek, // 토·일 중 하루
    _bag: 31, // 다음 날 학교에 안 가는 토요일은 빼고, 일요일은 월요일 가방으로
    _mondayBag: 64,
  };

  /// 쓰던 가족에게도 묻지 않고 넣는 기본 할 일
  static const _autoStarters = [_schoolMeal, _recycle, _library];

  /// 이 번호부터는 앱을 쓰던 중에 더해졌다. 이미 쓰던 가족에게는 부모 화면에서 넣을지 묻는다.
  static const laterStarters = 10;

  static String starterId(String childId, int i) => 'ht_${childId}_s$i';

  /// 나중에 생긴 기본 할 일 하나를 넣는다. [add]가 false면 다시 묻지 않게 지운 줄만 남긴다.
  Future<void> answerStarter(String childId, int i,
      {required bool add, required String by, DateTime? now}) {
    final at = now ?? DateTime.now();
    return db
        .into(db.heartTasks)
        .insertOnConflictUpdate(_starter(childId, i, by, at, deletedAt: add ? null : at));
  }

  static HeartTasksCompanion _starter(String childId, int i, String by, DateTime at,
      {DateTime? deletedAt, DateTime? updatedAt}) {
    final (title, power, time) = starters[i];
    return HeartTasksCompanion.insert(
      id: starterId(childId, i),
      childId: childId,
      taskGroup: power == null ? 'basic' : 'power',
      power: Value(power),
      title: title,
      timeLabel: Value(time),
      weekdays: Value(_starterDays[title] ?? 127),
      // 나눈 할 일은 원래 자리 옆에 둔다.
      sortOrder: Value(switch (title) { _shower => 3, _mondayBag => 1, _ => i }),
      startedAt: Value(dayOf(at)),
      graduatedAt: const Value(null),
      editedBy: Value(by),
      updatedAt: Value(updatedAt ?? at),
      deletedAt: Value(deletedAt),
    );
  }

  /// 할 일이 한 번도 없던 아이에게 기본 할 일을 저절로 넣는다. 지운 줄이라도 있으면 넣지 않는다.
  /// 고친 시각을 옛날로 적어, 다른 폰에서 고치거나 지운 것이 동기화되면 언제나 그쪽이 이긴다.
  Future<void> seedStarters(String childId, {DateTime? now}) => db.transaction(() async {
        await _renewSpinStarters();
        final rows = await (db.select(db.heartTasks)..where((t) => t.childId.equals(childId)))
            .get();
        if (rows.isNotEmpty) return _renewStarters(childId, rows, now ?? DateTime.now());
        for (var i = 0; i < starters.length; i++) {
          await db.into(db.heartTasks).insert(
              _starter(childId, i, '', now ?? DateTime.now(), updatedAt: DateTime(2020)));
        }
      });

  /// 이미 쓰던 가족의 할 일에 v2.1.0에서 바뀐 두 가지를 맞춘다. 부모가 고치거나 지운 것은 건드리지 않는다.
  Future<void> _renewStarters(String childId, List<HeartTask> rows, DateTime at) async {
    for (final t in rows) {
      // 레슨 수를 적어 두니 숙제처럼 느껴졌다. '먼저 하기'에서 '도전하기'로 옮긴다.
      if (t.title != '브릴리언트 1레슨' || t.power != 2 || t.deletedAt != null) continue;
      final (title, power, _) = starters[8];
      await (db.update(db.heartTasks)..where((x) => x.id.equals(t.id))).write(HeartTasksCompanion(
          title: Value(title),
          power: Value(power),
          // 1초만 뒤로 적어, 다른 폰에서 그 뒤에 고친 것이 이긴다.
          updatedAt: Value(t.updatedAt.add(const Duration(seconds: 1)))));
    }
    // 하나였던 것을 나눈다. 부모가 이름이나 요일을 바꿔 둔 것은 그대로 둔다.
    for (final (old, days, title, more) in const [
      (_brushAndShower, null, _brush, _shower),
      (_bag, 127, _bag, _mondayBag),
    ]) {
      final t = rows
          .where((t) =>
              t.deletedAt == null && t.title == old && (days == null || t.weekdays == days))
          .firstOrNull;
      if (t == null) continue;
      await (db.update(db.heartTasks)..where((x) => x.id.equals(t.id))).write(HeartTasksCompanion(
          title: Value(title),
          weekdays: Value(days == null ? t.weekdays : _starterDays[title]!),
          updatedAt: Value(t.updatedAt.add(const Duration(seconds: 1)))));
      final i = starters.indexWhere((s) => s.$1 == more);
      if (rows.any((x) => x.id == starterId(childId, i) || x.title == more)) continue;
      await db.into(db.heartTasks).insert(_starter(childId, i, '', at, updatedAt: DateTime(2020))
          .copyWith(taskGroup: Value(t.taskGroup), power: Value(t.power)));
    }
    final usesStarters = rows.any(
        (t) => t.deletedAt == null && t.id.startsWith('ht_${childId}_s'));
    if (!usesStarters) return;
    for (final title in _autoStarters) {
      final i = starters.indexWhere((s) => s.$1 == title);
      // 같은 이름을 직접 적어 둔 가족에게는 두 벌을 만들지 않는다.
      if (rows.any((t) => t.id == starterId(childId, i) || t.title == title)) continue;
      await db.into(db.heartTasks).insert(_starter(childId, i, '', at, updatedAt: DateTime(2020)));
    }
  }

  /// id가 고정이라 두 부모가 각자 눌러도 같은 할 일이 두 벌 생기지 않는다.
  Future<void> addStarters(String childId, {required String by, DateTime? now}) {
    final at = now ?? DateTime.now();
    return db.transaction(() async {
      for (var i = 0; i < starters.length; i++) {
        await db.into(db.heartTasks).insertOnConflictUpdate(_starter(childId, i, by, at));
      }
    });
  }

  /// 할 일 추가([id] 없음) 또는 수정.
  Future<String> saveTask(String childId,
      {String? id,
      required String title,
      int? power,
      String? timeLabel,
      int weekdays = 127,
      required String by,
      DateTime? now}) async {
    if (title.trim().isEmpty) throw HeartRefused('할 일을 적어 주세요.');
    if (weekdays & 127 == 0) throw HeartRefused('요일을 하나 이상 골라 주세요.');
    final at = now ?? DateTime.now();
    final fields = HeartTasksCompanion(
      taskGroup: Value(power == null ? 'basic' : 'power'),
      power: Value(power),
      title: Value(title.trim()),
      timeLabel: Value(timeLabel),
      weekdays: Value(weekdays),
      editedBy: Value(by),
      updatedAt: Value(at),
    );
    if (id != null) {
      await (db.update(db.heartTasks)..where((t) => t.id.equals(id))).write(fields);
      return id;
    }
    final newId = const Uuid().v4();
    final last = db.heartTasks.sortOrder.max();
    final top = await (db.selectOnly(db.heartTasks)
          ..addColumns([last])
          ..where(db.heartTasks.childId.equals(childId)))
        .map((r) => r.read(last))
        .getSingle();
    await db.into(db.heartTasks).insert(fields.copyWith(
          id: Value(newId),
          childId: Value(childId),
          sortOrder: Value((top ?? -1) + 1),
          startedAt: Value(dayOf(at)),
        ));
    return newId;
  }

  Future<void> deleteTask(String id, {required String by, DateTime? now}) {
    final at = now ?? DateTime.now();
    return (db.update(db.heartTasks)..where((t) => t.id.equals(id))).write(HeartTasksCompanion(
        deletedAt: Value(at), editedBy: Value(by), updatedAt: Value(at)));
  }

  /// 졸업. 매일 목록에서 빠지고, 아이에게 축하 카드(하트 없음)가 간다.
  Future<void> graduateTask(HeartTask task, {required String by, DateTime? now}) {
    final at = now ?? DateTime.now();
    return db.transaction(() async {
      final n = await (db.update(db.heartTasks)
            ..where((t) => t.id.equals(task.id) & t.graduatedAt.isNull() & t.deletedAt.isNull()))
          .write(HeartTasksCompanion(
              graduatedAt: Value(at), editedBy: Value(by), updatedAt: Value(at)));
      if (n == 0) return; // 두 번 눌러도 축하 카드는 한 장
      await praise(task.childId,
          message: '‘${task.title}’ 졸업을 축하해! 이제 스스로 하는 습관이 됐어.',
          power: task.power,
          by: by,
          now: at);
    });
  }

  /// 시작한 지 8주가 넘었고 아직 졸업 안 한 할 일 → 부모에게 "졸업할까요?"
  Future<List<HeartTask>> graduationCandidates(String childId, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final rows = await (db.select(db.heartTasks)
          ..where((t) =>
              t.childId.equals(childId) & t.deletedAt.isNull() & t.graduatedAt.isNull()))
        .get();
    return rows
        .where((t) => !at.isBefore(t.startedAt.add(HeartRules.graduationAskAfter)))
        .toList();
  }

  // ---------------- 하루 기록 ----------------

  /// 그날 기록을 가져온다. 없으면 그날 할 일 목록을 복사해 만든다.
  /// **지난 날**의 목록은 할 일을 나중에 바꿔도 그대로 둔다.
  /// **오늘**은 부모가 할 일을 바꾸면 따라간다(이미 체크한 할 일은 지워져도 남긴다).
  Future<HeartDay> ensureDay(String childId, DateTime date,
      {String by = '', DateTime? now}) async {
    final id = dayId(childId, date);
    final at = now ?? DateTime.now();
    final existing =
        await (db.select(db.heartDays)..where((t) => t.id.equals(id))).getSingleOrNull();
    final alive = existing != null && existing.deletedAt == null;
    if (alive && dayOf(at) != dayOf(date)) return existing;

    final tasks = await tasksFor(childId, date);
    final snapshot = tasks.map(toDayTask).toList();
    if (alive) {
      final done = await _doneIds(childId, date);
      final ids = {for (final t in snapshot) t.id};
      snapshot.addAll(DayTask.decodeList(existing.tasksSnapshot)
          .where((t) => !ids.contains(t.id) && done.contains(t.id)));
      final encoded = DayTask.encodeList(snapshot);
      if (encoded == existing.tasksSnapshot) return existing;
      await (db.update(db.heartDays)..where((t) => t.id.equals(id))).write(HeartDaysCompanion(
          tasksSnapshot: Value(encoded), editedBy: Value(by), updatedAt: Value(at)));
      return (db.select(db.heartDays)..where((t) => t.id.equals(id))).getSingle();
    }

    // 자동으로 만든 줄은 '지금'이 아니라 할 일 목록의 시각을 쓴다. 그래야 다른 폰에서
    // 부모가 정한 '쉼'(아직 못 받은 것)을 나중에 만든 빈 줄이 덮어쓰지 않는다.
    var stamp = dayOf(date);
    for (final t in tasks) {
      if (t.updatedAt.isAfter(stamp)) stamp = t.updatedAt;
    }
    if (existing != null || stamp.isAfter(at)) stamp = at;
    await db.into(db.heartDays).insertOnConflictUpdate(HeartDaysCompanion.insert(
          id: id,
          childId: childId,
          date: dayOf(date),
          tasksSnapshot: Value(DayTask.encodeList(snapshot)),
          editedBy: Value(by),
          updatedAt: Value(stamp),
          deletedAt: const Value(null),
        ));
    return (db.select(db.heartDays)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<Set<String>> _doneIds(String childId, DateTime date) async {
    final rows = await (db.select(db.heartChecks)
          ..where((t) =>
              t.childId.equals(childId) & t.date.equals(dayOf(date)) & t.deletedAt.isNull()))
        .get();
    return rows.map((c) => c.taskId).toSet();
  }

  void _assertCanEdit(DateTime date, {required bool isParent, DateTime? now}) {
    if (isParent) return;
    if (!childCanEdit(date, now ?? DateTime.now())) throw HeartDayLocked(dayOf(date));
  }

  /// 체크(기록). 하트는 생기지 않는다. 아이가 오늘 한 Brilliant면 뽑기권을 준다.
  Future<TicketGain?> check(String childId, DateTime date, String taskId,
      {String by = '', bool isParent = false, DateTime? now}) async {
    _assertCanEdit(date, isParent: isParent, now: now);
    final at = now ?? DateTime.now();
    await ensureDay(childId, date, by: by, now: at);
    await db.into(db.heartChecks).insertOnConflictUpdate(HeartChecksCompanion.insert(
          id: checkId(childId, date, taskId),
          childId: childId,
          date: dayOf(date),
          taskId: taskId,
          checkedAt: Value(at),
          editedBy: Value(by),
          updatedAt: Value(at),
          // 해제했다가 다시 체크하면 같은 행을 되살린다(이자 지급과 같은 함정).
          deletedAt: const Value(null),
        ));
    if (isParent || dayOf(date) != dayOf(at)) return null;
    final task =
        await (db.select(db.heartTasks)..where((t) => t.id.equals(taskId))).getSingleOrNull();
    if (task == null || !_brilliant.hasMatch(task.title)) return null;
    return earnTicket(childId, _brilliantTicket(date), by: by, now: at);
  }

  static bool isBrilliant(String title) => _brilliant.hasMatch(title);
  static final _brilliant = RegExp('brill?iant|브릴리언트', caseSensitive: false);
  static String _brilliantTicket(DateTime date) => 'brilliant.${ymd(date)}';

  /// 체크 해제
  Future<void> uncheck(String childId, DateTime date, String taskId,
      {String by = '', bool isParent = false, DateTime? now}) async {
    _assertCanEdit(date, isParent: isParent, now: now);
    final at = now ?? DateTime.now();
    await (db.update(db.heartChecks)
          ..where((t) => t.id.equals(checkId(childId, date, taskId))))
        .write(HeartChecksCompanion(
      deletedAt: Value(at),
      updatedAt: Value(at),
      editedBy: Value(by),
    ));
    // 잘못 누른 체크로 받은 뽑기권은 아직 안 썼으면 거둔다.
    final task =
        await (db.select(db.heartTasks)..where((t) => t.id.equals(taskId))).getSingleOrNull();
    if (task == null || !_brilliant.hasMatch(task.title)) return;
    final id = ticketId(childId, _brilliantTicket(date));
    if (!(await _tickets(childId)).any((t) => t.id == id)) return;
    await (db.update(db.heartNotes)..where((n) => n.id.equals(id)))
        .write(HeartNotesCompanion(deletedAt: Value(at), updatedAt: Value(at)));
  }

  /// '숙제가 없었어요'. 그날은 안 한 것도 한 것도 아니다.
  Future<void> setNone(String childId, DateTime date, String taskId, bool on,
      {String by = '', bool isParent = false, DateTime? now}) async {
    if (!on) return uncheck(childId, date, noneOf(taskId), by: by, isParent: isParent, now: now);
    await uncheck(childId, date, taskId, by: by, isParent: isParent, now: now);
    await check(childId, date, noneOf(taskId), by: by, isParent: isParent, now: now);
  }

  /// '쉼'(아픈 날·여행). 부모가 정한다.
  Future<void> setRest(String childId, DateTime date, bool rest, {required String by}) async {
    await ensureDay(childId, date, by: by);
    await (db.update(db.heartDays)..where((t) => t.id.equals(dayId(childId, date)))).write(
        HeartDaysCompanion(rest: Value(rest), editedBy: Value(by), updatedAt: Value(DateTime.now())));
  }

  /// 기록 격자 한 칸
  Future<DayMark> mark(String childId, DateTime date, {DateTime? now}) async {
    final day = await (db.select(db.heartDays)..where((t) => t.id.equals(dayId(childId, date))))
        .getSingleOrNull();
    if (day == null || day.deletedAt != null) {
      // 아직 아무도 그날을 열지 않았으면 오늘 할 일 목록 기준으로 '안 함'/'없음'
      final tasks = await tasksFor(childId, date);
      return markDay(
        tasks: tasks.map(toDayTask).toList(),
        doneTaskIds: const {},
      );
    }
    final done = await _doneIds(childId, date);
    final monday = mondayOf(date);
    final elsewhere = <String>{
      for (var i = 0; i < 7; i++)
        if (i != date.weekday - 1)
          ...await _doneIds(childId, DateTime(monday.year, monday.month, monday.day + i)),
    };
    return markDay(
      tasks: settleOnce(DayTask.decodeList(day.tasksSnapshot),
              date: date, today: now ?? DateTime.now(), done: done, elsewhere: elsewhere)
          .where((t) => !isNone(t, done))
          .toList(),
      doneTaskIds: done,
      rest: day.rest,
    );
  }

  /// 이번 주 기본을 다 한 날 수('연속 ○일' 대신 쓰는 숫자). 쉼은 세지 않는다.
  Future<int> fullDaysInWeek(String childId, DateTime anyDayInWeek) async {
    final monday = mondayOf(anyDayInWeek);
    var n = 0;
    for (var i = 0; i < 7; i++) {
      if (await mark(childId, monday.add(Duration(days: i))) == DayMark.full) n++;
    }
    return n;
  }

  // ---------------- 이야기와 '봤어요' ----------------

  /// 아이가 직접 쓰는 글([type]: english | reading | mind). [id]가 있으면 고친다.
  Future<String> saveActivity(String childId,
      {String? id, required String type, String? title, required String body, DateTime? now}) async {
    if (body.trim().isEmpty) throw HeartRefused('한 줄이라도 적어 주세요.');
    final at = now ?? DateTime.now();
    final t = title?.trim() ?? '';
    final fields = HeartActivitiesCompanion(
      title: Value(t.isEmpty ? null : t),
      body: Value(body.trim()),
      updatedAt: Value(at),
    );
    if (id != null) {
      await (db.update(db.heartActivities)..where((a) => a.id.equals(id))).write(fields);
      return id;
    }
    final newId = const Uuid().v4();
    await db.into(db.heartActivities).insert(fields.copyWith(
        id: Value(newId), childId: Value(childId), type: Value(type), date: Value(at)));
    return newId;
  }

  /// 자랑([kind] brag) 또는 할 일 제안(suggest). [id]가 있으면 고친다.
  Future<String> saveNote(String childId,
      {String? id,
      required String kind,
      required String message,
      int? power,
      required String by,
      DateTime? now}) async {
    if (message.trim().isEmpty) throw HeartRefused('한 줄이라도 적어 주세요.');
    final at = now ?? DateTime.now();
    final fields = HeartNotesCompanion(
        message: Value(message.trim()), power: Value(power), updatedAt: Value(at));
    if (id != null) {
      await (db.update(db.heartNotes)..where((n) => n.id.equals(id))).write(fields);
      return id;
    }
    final newId = const Uuid().v4();
    await db.into(db.heartNotes).insert(fields.copyWith(
        id: Value(newId),
        childId: Value(childId),
        author: Value(by),
        kind: Value(kind),
        date: Value(at)));
    return newId;
  }

  /// 정해 둔 할 일 말고 그날 한 일. 같은 날 같은 일은 한 줄만 남는다.
  Future<String> addDid(String childId, DateTime date,
      {required String message,
      int? power,
      required String by,
      bool isParent = false,
      DateTime? now}) {
    final text = message.trim();
    if (text.isEmpty) throw HeartRefused('무엇을 했는지 적어 주세요.');
    _assertCanEdit(date, isParent: isParent, now: now);
    final at = now ?? DateTime.now();
    final day = dayOf(date);
    return db.transaction(() async {
      final same = await (db.select(db.heartNotes)
            ..where((n) =>
                n.childId.equals(childId) &
                n.kind.equals('did') &
                n.message.equals(text) &
                n.deletedAt.isNull()))
          .get();
      for (final n in same) {
        if (dayOf(n.date) == day) return n.id;
      }
      return saveNote(childId,
          kind: 'did',
          message: text,
          power: power,
          by: by,
          // 어제 일을 오늘 적으면 어제 저녁으로 남긴다.
          now: dayOf(at) == day ? at : DateTime(day.year, day.month, day.day, 20));
    });
  }

  Future<void> removeDid(String id, {DateTime? now}) {
    final at = now ?? DateTime.now();
    return (db.update(db.heartNotes)..where((n) => n.id.equals(id) & n.kind.equals('did')))
        .write(HeartNotesCompanion(deletedAt: Value(at), updatedAt: Value(at)));
  }

  static String pitchId(String childId, DateTime monday) => 'hw_${childId}_${ymd(monday)}';

  /// 가족회의에서 발표할 것. 주마다 한 줄뿐이라 고칠 때마다 덮어쓴다.
  Future<void> savePitch(String childId, DateTime monday, WeekPitch pitch,
          {required String by, DateTime? now}) =>
      _putNote(pitchId(childId, monday), childId, 'week', pitch.encode(), monday, by, now);

  static String reportId(String childId, DateTime monday) => 'hr_${childId}_${ymd(monday)}';

  /// AI가 정리한 한 주. 다시 정리할 때마다 덮어쓴다.
  Future<void> saveReport(String childId, DateTime monday, WeekReport report,
          {required String by, DateTime? now}) =>
      _putNote(reportId(childId, monday), childId, 'report', report.encode(), monday, by, now);

  static String friendsId(String childId) => 'hf_$childId';

  /// 추가로 나올 동물 친구들(부모 설정). 아이마다 한 줄뿐이라 고칠 때마다 덮어쓴다.
  /// 월별 동기화 문서가 바뀌지 않게 날짜는 고정한다.
  Future<void> saveFriends(String childId, Iterable<HeartFriend> on,
          {required String by, DateTime? now}) =>
      _putNote(friendsId(childId), childId, 'friends', on.map((f) => f.name).join(','),
          DateTime(2026), by, now);

  static String duelId(String childId) => 'hu_$childId';

  /// 직접 하는 대결의 난이도(부모 설정). 아이마다 한 줄을 덮어쓴다.
  Future<void> saveDuelLevel(String childId, DuelLevel level,
          {required String by, DateTime? now}) =>
      _putNote(duelId(childId), childId, 'duel', level.name, DateTime(2026), by, now);

  static String mapId(String childId, String subject) => 'hm_${childId}_$subject';

  /// 수학·과학 지도에서 배운 만큼([state]는 지도가 만든 JSON). 과목마다 한 줄을 덮어쓴다.
  Future<void> saveMap(String childId, String subject, String state,
          {required String by, DateTime? now}) =>
      _putNote(mapId(childId, subject), childId, 'map', state, DateTime(2026), by, now);

  /// 지도를 열 때 한 번 읽는다. 아직 없으면 null.
  Future<String?> mapState(String childId, String subject) async {
    final id = mapId(childId, subject);
    final row = await (db.select(db.heartNotes)..where((n) => n.id.equals(id))).getSingleOrNull();
    return row?.message;
  }

  static String ddayPrefix(String childId) => 'hy_${childId}_';

  /// 기다리는 날. 지울 때도 '숨김'으로 덮어쓴다(처음부터 있는 날도 지울 수 있게).
  Future<void> saveDDay(String childId, DDay day, {required String by, DateTime? now}) => _putNote(
      '${ddayPrefix(childId)}${day.key}', childId, 'dday', day.encode(), DateTime(2026), by, now);

  /// AI 친구와 나눈 대화([message]는 ChatLine 목록). 주고받을 때마다 같은 줄을 덮어쓴다.
  Future<void> saveChat(String childId, DateTime started, String message,
          {required String by, DateTime? now}) =>
      _putNote('hb_${childId}_${started.millisecondsSinceEpoch}', childId, 'chat', message,
          started, by, now);

  Future<void> _putNote(String id, String childId, String kind, String message, DateTime date,
          String by, DateTime? now) =>
      db.into(db.heartNotes).insertOnConflictUpdate(HeartNotesCompanion.insert(
            id: id,
            childId: childId,
            author: by,
            kind: kind,
            message: message,
            date: date,
            updatedAt: Value(now ?? DateTime.now()),
            deletedAt: const Value(null),
          ));

  static String keyAskId(String childId) => 'ak_$childId';
  static String keyMailId(String childId) => 'ax_$childId';

  /// 아이 폰이 만든 자물쇠를 올린다(KeyBox). 인증키가 아니라 누가 보아도 되는 글이다.
  Future<void> askKey(String childId, String lock, {required String by, DateTime? now}) =>
      _putNote(keyAskId(childId), childId, 'keyask', lock, dayOf(now ?? DateTime.now()), by, now);

  /// 부모 폰이 그 자물쇠로 잠근 인증키를 올린다.
  Future<void> mailKey(String childId, String sealed, {required String by, DateTime? now}) =>
      _putNote(keyMailId(childId), childId, 'keymail', sealed, dayOf(now ?? DateTime.now()), by, now);

  /// 다 받았거나 안 보내기로 했으면 둘 다 내용까지 비운다.
  /// 시각이 초까지만 남아서, 오자마자 비우면 다른 폰이 같은 때로 보고 안 받는다. 그래서 조금 늦춰 적는다.
  Future<void> clearKeyMail(String childId, {DateTime? now}) {
    final at = Value((now ?? DateTime.now()).add(const Duration(seconds: 2)));
    return (db.update(db.heartNotes)
          ..where((n) => n.id.isIn([keyAskId(childId), keyMailId(childId)])))
        .write(HeartNotesCompanion(message: const Value(''), deletedAt: at, updatedAt: at));
  }

  static String seenId(String targetId) => 'hs_$targetId';

  /// 부모의 '봤어요'. 하트가 없다. [targetId]는 이야기 id 또는 하루([dayId]).
  /// [reply]가 있으면 아이에게 답장으로 보인다.
  Future<void> markSeen(String childId, String targetId,
      {String reply = '', required String by, DateTime? now}) async {
    final at = now ?? DateTime.now();
    final id = seenId(targetId);
    final old =
        await (db.select(db.heartNotes)..where((n) => n.id.equals(id))).getSingleOrNull();
    await db.into(db.heartNotes).insertOnConflictUpdate(HeartNotesCompanion.insert(
          id: id,
          childId: childId,
          author: by,
          kind: 'seen',
          message: reply.trim(),
          // 월별 문서가 바뀌지 않게 처음 도장 찍은 날짜를 지킨다.
          date: old?.date ?? at,
          updatedAt: Value(at),
          deletedAt: const Value(null),
        ));
  }

  // ---------------- 이야기 지우기 · 댓글 ----------------

  /// 잘못 쓴 이야기를 지운다(아이도 부모도). 줄은 지운 표시로 남아 다른 폰에서도 사라진다.
  Future<void> deleteStory(String id, {DateTime? now}) => db.transaction(() async {
        final at = Value(now ?? DateTime.now());
        await (db.update(db.heartActivities)..where((t) => t.id.equals(id)))
            .write(HeartActivitiesCompanion(deletedAt: at, updatedAt: at));
        await deleteNote(id, now: now);
      });

  /// 글 하나(자랑·댓글)를 지운다.
  Future<void> deleteNote(String id, {DateTime? now}) {
    final at = Value(now ?? DateTime.now());
    return (db.update(db.heartNotes)..where((t) => t.id.equals(id)))
        .write(HeartNotesCompanion(deletedAt: at, updatedAt: at));
  }

  /// 이야기에 다는 댓글. [replyTo]는 답글을 다는 댓글 id.
  /// 부모가 달면 그 이야기는 '봤어요'도 된다(기다리는 이야기 목록에서 빠진다).
  Future<String> addComment(String childId, String storyId, String text,
          {String? replyTo, required String by, required bool isParent, DateTime? now}) =>
      db.transaction(() async {
        final body = text.trim();
        if (body.isEmpty) throw HeartRefused('댓글을 적어 주세요.');
        final at = now ?? DateTime.now();
        final id = 'hc_${const Uuid().v4()}';
        await _putNote(id, childId, 'comment',
            StoryComment.encode(storyId: storyId, replyTo: replyTo, text: body), at, by, at);
        if (isParent) {
          final seen = await (db.select(db.heartNotes)
                ..where((n) => n.id.equals(seenId(storyId)) & n.deletedAt.isNull()))
              .getSingleOrNull();
          if (seen == null) await markSeen(childId, storyId, by: by, now: at);
        }
        return id;
      });

  /// 원하는 소원이나 앱에 바라는 점을 적는다. 하트와는 상관없다.
  Future<String> saveAsk(String childId, AskKind kind, String text,
      {String why = '', String area = '', required String by, DateTime? now}) async {
    if (text.trim().isEmpty) throw HeartRefused('한 줄이라도 적어 주세요.');
    final at = now ?? DateTime.now();
    final id = 'hq_${const Uuid().v4()}';
    final ask = Ask(
        id: id, author: by, date: at, text: text.trim(), why: why.trim(), area: area);
    await _putNote(id, childId, kind.kind, ask.encode(), at, by, at);
    return id;
  }

  /// 물어본 것에 답한다. 쓴 사람과 날짜는 그대로 둔다.
  Future<void> answerAsk(String id, AskStatus status,
          {String reply = '', required String by, DateTime? now}) =>
      db.transaction(() async {
        final n = await (db.select(db.heartNotes)
              ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
            .getSingleOrNull();
        final ask = n == null ? null : Ask.decode(n.id, n.author, n.date, n.message);
        if (n == null || ask == null) return; // 그사이 아이가 지웠다
        await _putNote(id, n.childId, n.kind,
            ask.answered(status, reply: reply.trim(), by: by).encode(), n.date, n.author, now);
      });

  static String likeId(String targetId, String who) => 'hk_${targetId}_$who';

  /// 이야기나 댓글에 누르는 하트. 모으는 하트와는 상관없다. 한 사람에 하나, 다시 누르면 꺼진다.
  Future<void> toggleLike(String childId, String targetId, {required String by, DateTime? now}) =>
      db.transaction(() async {
        final at = now ?? DateTime.now();
        final id = likeId(targetId, by);
        final old =
            await (db.select(db.heartNotes)..where((n) => n.id.equals(id))).getSingleOrNull();
        if (old != null && old.deletedAt == null) return deleteNote(id, now: at);
        // 월별 문서가 바뀌지 않게 처음 누른 날짜를 지킨다.
        await _putNote(id, childId, 'like', targetId, old?.date ?? at, by, at);
      });

  // ---------------- 스티커 ----------------

  static String stickerBaseId(String childId) => 'hzb_$childId';
  static String stickerId(String childId, String id, {bool gold = false}) =>
      'hz_${childId}_$id${gold ? '_gold' : ''}';

  /// 세트를 고를 수 있기 전에 차례대로 모은 [count]장. 처음 한 번만 적는다.
  /// 시각을 2020년의 [count]초로 적어, 새로 깐 폰이 적은 작은 수가 원래 수를 덮어쓰지 못한다.
  Future<void> startStickers(String childId, int count, {required String by}) async {
    final id = stickerBaseId(childId);
    final old =
        await (db.select(db.heartNotes)..where((n) => n.id.equals(id))).getSingleOrNull();
    if (old != null) return;
    await _putNote(id, childId, 'stickerbase', '$count', DateTime(2026), by,
        DateTime(2020).add(Duration(seconds: count)));
  }

  /// 고른 세트의 아직 없는 스티커 가운데 하나를 무작위로 연다. 먼저 저장하고 화면은 그 결과에서 멈춘다.
  Future<StickerPick> openSticker(String childId, StickerSet set, StickerBook book,
      {required String by, Random? random, DateTime? now}) async {
    final rest = book.left(set);
    if (book.waiting == 0 || rest.isEmpty) throw HeartRefused('지금은 받을 스티커가 없어요.');
    final s = rest[(random ?? Random()).nextInt(rest.length)];
    final at = now ?? DateTime.now();
    await _putNote(stickerId(childId, s.id, gold: book.gold), childId, 'sticker',
        '${s.id}${book.gold ? '*' : ''}', at, by, at);
    return (sticker: s, gold: book.gold);
  }

  // ---------------- 사진 ----------------

  static String photosId(String targetId) => 'hj_$targetId';

  /// 이야기·댓글·바라는 점([targetId])에 붙인 사진들의 이름. 그림은 PhotoStore에 있다.
  Future<void> savePhotos(String childId, String targetId, List<String> keys,
      {required String by, DateTime? now}) async {
    final at = now ?? DateTime.now();
    final id = photosId(targetId);
    final old =
        await (db.select(db.heartNotes)..where((n) => n.id.equals(id))).getSingleOrNull();
    if (keys.isEmpty) return old == null ? null : deleteNote(id, now: at);
    await _putNote(id, childId, 'photo', keys.join(','), old?.date ?? at, by, at);
  }

  static String faceId(String childId, String who) => 'hv_${childId}_$who';

  /// 댓글 옆에 나올 엄마·아빠 얼굴([png64]는 작게 줄인 그림). 빈 글이면 사진을 뺀다.
  Future<void> saveFace(String childId, String who, String png64, {DateTime? now}) =>
      _putNote(faceId(childId, who), childId, 'face', png64, DateTime(2026), who, now);

  // ---------------- 가족회의 ----------------

  static String feedbackId(String childId, DateTime monday, String who) =>
      'hwf_${childId}_${ymd(monday)}_$who';

  /// 발표를 들은 부모의 한마디. 한 사람에 하나라 고치면 덮어쓴다.
  Future<void> saveFeedback(String childId, DateTime monday, String text,
          {required String by, DateTime? now}) =>
      _putNote(feedbackId(childId, monday, by), childId, 'weekback', text.trim(), monday, by, now);

  static String weekendGiftId(String childId, DateTime monday) =>
      'hwg_${childId}_${ymd(monday)}';

  /// 부모가 가족회의에서 정하는 주말 선물. 고른 것이 없으면 지운 것과 같다.
  Future<void> saveWeekendGift(String childId, DateTime monday, List<String> items,
          {required String by, DateTime? now}) =>
      _putNote(weekendGiftId(childId, monday), childId, 'weekgift', jsonEncode(items), monday, by,
          now);

  // ---------------- 칭찬과 하트 ----------------

  /// 칭찬 카드. 하트는 **이 길로만** 생긴다.
  /// [message](무엇을 잘했는지)는 꼭 있어야 한다 — 하트가 대가가 아니라 인정의 표시가 되게.
  /// [hearts]가 0이면 칭찬 카드만 남긴다. [replyTo]는 이 칭찬으로 답하는 이야기 id.
  /// 반환: 칭찬 카드 id
  Future<String> praise(String childId,
      {required String message,
      int hearts = 0,
      int? power,
      String? replyTo,
      required String by,
      DateTime? now}) async {
    if (message.trim().isEmpty) throw HeartRefused('무엇을 잘했는지 한 줄 적어 주세요.');
    if (hearts < 0) throw HeartRefused('하트는 빼앗지 않아요. 잘못 준 건 정정으로 고쳐 주세요.');
    final at = now ?? DateTime.now();
    final noteId = const Uuid().v4();
    final ledgerId = hearts > 0 ? const Uuid().v4() : null;
    await db.transaction(() async {
      if (ledgerId != null) {
        await db.into(db.heartLedger).insert(HeartLedgerCompanion.insert(
              id: ledgerId,
              childId: childId,
              date: at,
              kind: 'earn',
              source: 'praise',
              amount: hearts,
              refId: Value(noteId),
              reason: Value(message.trim()),
              editedBy: Value(by),
              updatedAt: Value(at),
            ));
      }
      await db.into(db.heartNotes).insert(HeartNotesCompanion.insert(
            id: noteId,
            childId: childId,
            author: by,
            kind: 'praise',
            power: Value(power),
            message: message.trim(),
            date: at,
            ledgerId: Value(ledgerId),
            updatedAt: Value(at),
          ));
      if (replyTo != null) await markSeen(childId, replyTo, reply: message, by: by, now: at);
    });
    return noteId;
  }

  /// 이미 보낸 칭찬 카드의 하트 수를 고친다(깜빡하고 안 줬거나 잘못 준 경우).
  /// 날짜는 카드를 준 날 그대로라 그 주의 하트로 센다.
  Future<void> setPraiseHearts(String noteId, int hearts, {required String by, DateTime? now}) =>
      db.transaction(() async {
        if (hearts < 0) throw HeartRefused('하트는 0개부터 줄 수 있어요.');
        final note = await (db.select(db.heartNotes)
              ..where((t) => t.id.equals(noteId) & t.kind.equals('praise') & t.deletedAt.isNull()))
            .getSingleOrNull();
        if (note == null) throw HeartRefused('칭찬 카드를 찾지 못했어요.');
        // 두 부모가 각자 고쳐도 하트가 두 번 들어가지 않게, 새 줄의 id는 카드에서 정해진다.
        final id = note.ledgerId ?? 'hl_$noteId';
        final row =
            await (db.select(db.heartLedger)..where((t) => t.id.equals(id))).getSingleOrNull();
        final old = row == null || row.deletedAt != null ? 0 : row.amount;
        if (hearts == old) return;
        if (hearts < old && await balance(note.childId) + hearts - old < 0) {
          throw HeartRefused('이미 쓴 하트가 있어서 그만큼 줄일 수 없어요.');
        }
        // 다른 폰의 시계가 조금 빨라도 지금 고친 것이 이긴다.
        var at = now ?? DateTime.now();
        for (final u in [note.updatedAt, row?.updatedAt]) {
          if (u != null && !at.isAfter(u)) at = u.add(const Duration(seconds: 1));
        }
        await db.into(db.heartLedger).insertOnConflictUpdate(HeartLedgerCompanion.insert(
              id: id,
              childId: note.childId,
              date: note.date,
              kind: 'earn',
              source: 'praise',
              amount: hearts,
              refId: Value(noteId),
              reason: Value(note.message),
              editedBy: Value(by),
              updatedAt: Value(at),
              deletedAt: Value(hearts == 0 ? at : null),
            ));
        await (db.update(db.heartNotes)..where((t) => t.id.equals(noteId)))
            .write(HeartNotesCompanion(ledgerId: Value(id), updatedAt: Value(at)));
      });

  /// 이번 주 칭찬으로 준 하트(부모 화면의 '보통 ○○개' 안내용. 막지는 않는다)
  Future<int> praiseHeartsThisWeek(String childId, {DateTime? now}) async {
    final monday = mondayOf(now ?? DateTime.now());
    final rows = await (db.select(db.heartLedger)
          ..where((t) =>
              t.childId.equals(childId) &
              t.source.equals('praise') &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(monday) &
              t.date.isSmallerThanValue(monday.add(const Duration(days: 7)))))
        .get();
    return rows.fold<int>(0, (a, e) => a + e.amount);
  }

  // ---------------- 잔액·정정 ----------------

  Future<List<HeartLedgerEntry>> ledger(String childId) =>
      (db.select(db.heartLedger)
            ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.date)]))
          .get();

  Future<int> balance(String childId) async =>
      heartBalance((await ledger(childId)).map((e) => e.amount));

  /// 잘못 들어간 하트를 바로잡는다. 원래 줄은 지우지 않고 정정 줄을 더한다.
  Future<void> fix(String childId, int amount, {required String reason, required String by}) async {
    if (reason.trim().isEmpty) throw HeartRefused('정정 이유를 적어 주세요.');
    if (amount == 0) return;
    if (amount < 0 && await balance(childId) + amount < 0) {
      throw HeartRefused('가진 하트보다 많이 뺄 수 없어요.');
    }
    final now = DateTime.now();
    await db.into(db.heartLedger).insert(HeartLedgerCompanion.insert(
          id: const Uuid().v4(),
          childId: childId,
          date: now,
          kind: 'fix',
          source: 'fix',
          amount: amount,
          reason: Value(reason.trim()),
          editedBy: Value(by),
          updatedAt: Value(now),
        ));
  }

  // ---------------- 소원 ----------------

  /// 처음 넣어 주는 소원(PLAN 2장 가격표).
  static const wishStarters = <(String, int, String)>[
    ('잠들기 전 책 한 권 더', 10, 'act_reading'),
    ('거실에서 다 같이 자기', 25, 'day_rest'),
    ('무비데이', 50, 'ticket'),
    ('외식 메뉴 고르기', 100, 'task_meal'),
    ('점핑배틀', 200, 'power_5_health'),
    ('에버랜드', 500, 'wish_gift'),
  ];

  /// 소원은 가족 공통이다. id가 고정이라 두 부모가 각자 눌러도 한 벌만 생긴다.
  Future<void> addWishStarters({required String by, DateTime? now}) {
    final at = now ?? DateTime.now();
    return db.transaction(() async {
      for (final (i, (title, price, icon)) in wishStarters.indexed) {
        await db.into(db.wishes).insertOnConflictUpdate(WishesCompanion.insert(
              id: 'wi_s$i',
              title: title,
              price: price,
              icon: Value(icon),
              sortOrder: Value(i),
              enabled: const Value(true),
              editedBy: Value(by),
              updatedAt: Value(at),
              deletedAt: const Value(null),
            ));
      }
    });
  }

  static String ideaId(WishIdea idea) => 'wi_r_${idea.key}';

  /// 추천 소원 넣기. id가 고정이라 두 부모가 각자 눌러도 한 개만 생긴다.
  Future<void> addIdea(WishIdea idea, {required String by, DateTime? now}) =>
      db.into(db.wishes).insertOnConflictUpdate(WishesCompanion.insert(
            id: ideaId(idea),
            title: idea.title,
            price: idea.price,
            icon: Value(idea.icon),
            sortOrder: const Value(50),
            enabled: const Value(true),
            editedBy: Value(by),
            updatedAt: Value(now ?? DateTime.now()),
            deletedAt: const Value(null),
          ));

  /// 소원 추가([id] 없음) 또는 수정. 이미 신청한 소원의 이름·가격은 바뀌지 않는다.
  Future<String> saveWish(
      {String? id,
      required String title,
      required int price,
      required String icon,
      required String by,
      DateTime? now}) async {
    if (title.trim().isEmpty) throw HeartRefused('소원을 적어 주세요.');
    if (price <= 0) throw HeartRefused('하트 수를 골라 주세요.');
    final at = now ?? DateTime.now();
    final fields = WishesCompanion(
        title: Value(title.trim()),
        price: Value(price),
        icon: Value(icon),
        editedBy: Value(by),
        updatedAt: Value(at));
    if (id != null) {
      await (db.update(db.wishes)..where((t) => t.id.equals(id))).write(fields);
      return id;
    }
    final newId = const Uuid().v4();
    await db.into(db.wishes).insert(fields.copyWith(id: Value(newId)));
    return newId;
  }

  Future<void> deleteWish(String id, {required String by, DateTime? now}) {
    final at = now ?? DateTime.now();
    return (db.update(db.wishes)..where((t) => t.id.equals(id))).write(WishesCompanion(
        deletedAt: Value(at), editedBy: Value(by), updatedAt: Value(at)));
  }

  // ---------------- 하트 게임(룰렛·구슬·사다리·낚시·상자) ----------------
  //
  // 모든 게임이 [spin] 하나를 쓴다. 선물·확률·횟수가 같고 보여 주는 방법만 다르다.
  // 하트 없이 하는 게임이다. 게임으로 하트가 생기지는 않고(하트는 칭찬 카드로만), 할인권이 나온다.
  // 꽝이 없고, 모든 칸의 확률이 같고, 일주일 횟수가 정해져 있다.
  // 새 표를 만들지 않는다:
  // - 선물 목록 = 소원 표의 꺼 둔(enabled=false) 가격 0 줄. 가게에는 나오지 않는다.
  // - 나온 선물 = 소원 신청 줄(wishId = [spinGift]). 부모가 보통 소원처럼 들어준다.
  // - 할인권 = 소원 신청 줄(wishId = [spinCoupon], status 'coupon' → 'used', 가격 칸 = 할인 하트)

  static const spinGift = 'spin_gift';
  static const spinCoupon = 'spin_coupon';

  /// (id 번호, 이름, 그림). 번호는 다른 폰의 줄과 맞춰지므로 바꾸거나 다시 쓰지 말 것(0·1은 뺀 선물).
  static const spinStarters = <(int, String, String)>[
    (2, '잠자는 시간 10분 연장권', 'day_rest'),
    (3, '간식 하나 고르기', 'wish_gift'),
    (4, '부모님과 간식 사러 산책 가기', 'power_5_health'),
    (5, '아빠 코스터 1회권', 'power_4_challenge'),
    (6, '차에서 들을 노래 정하기', 'music'),
    (7, '모험 놀이 아빠 이용권', 'tier_grass'),
    (8, '댄스타임 10분', 'power_1_self'),
  ];

  /// v2.0까지의 기본 선물. 이미 켜 둔 가족의 것을 새 목록에 맞출 때만 쓴다.
  static const _oldSpinStarters = {
    0: '저녁 메뉴 고르기',
    1: '보드게임 한 판 같이 하기',
    2: '15분 늦게 자기',
    4: '엄마 아빠와 둘이 산책',
  };

  /// 이미 켜 둔 기본 선물을 새 목록에 맞춘다. 부모가 뺀 것은 되살리지 않고, 직접 넣은 것은 그대로 둔다.
  Future<void> _renewSpinStarters() async {
    final rows = {for (final w in await _spinGifts()) w.id: w};
    for (final MapEntry(key: i, value: old) in _oldSpinStarters.entries) {
      final w = rows['sg_s$i'];
      if (w == null || w.title != old) continue;
      final title = spinStarters.where((s) => s.$1 == i).firstOrNull?.$2;
      // 1초만 뒤로 적어, 다른 폰에서 그 뒤에 고친 것이 이긴다.
      final at = w.updatedAt.add(const Duration(seconds: 1));
      await (db.update(db.wishes)..where((x) => x.id.equals(w.id))).write(WishesCompanion(
          title: Value(title ?? old),
          deletedAt: Value(title == null ? at : null),
          updatedAt: Value(at)));
    }
    // 새로 생긴 기본 선물(5번부터)은 기본 선물로 게임을 켜 둔 가족에게만, 자리가 남는 만큼 넣는다.
    if (!rows.keys.any((id) => id.startsWith('sg_s'))) return;
    final all = {for (final w in await db.select(db.wishes).get()) w.id}; // 뺀 것도 든다
    var room = HeartRules.spinMaxGifts - (await _spinGifts()).length;
    for (final (i, title, icon) in spinStarters) {
      if (i < 5 || room <= 0 || all.contains('sg_s$i')) continue;
      await _putSpinGift('sg_s$i', title, icon, i, '', DateTime(2020));
      room--;
    }
  }

  static bool isSpinGift(Wish w) => !w.enabled && w.price == 0 && w.deletedAt == null;

  /// 룰렛 켜기: 기본 선물을 넣는다. 부모가 고치고 지울 수 있다.
  Future<void> addSpinStarters({required String by, DateTime? now}) => db.transaction(() async {
        for (final (i, title, icon) in spinStarters) {
          await _putSpinGift('sg_s$i', title, icon, i, by, now ?? DateTime.now());
        }
      });

  Future<void> addSpinGift(String title, {required String by, DateTime? now}) async {
    if (title.trim().isEmpty) throw HeartRefused('선물을 적어 주세요.');
    if ((await _spinGifts()).length >= HeartRules.spinMaxGifts) {
      throw HeartRefused('선물은 ${HeartRules.spinMaxGifts}개까지 넣을 수 있어요.');
    }
    final at = now ?? DateTime.now();
    await _putSpinGift(const Uuid().v4(), title.trim(), 'wish_gift', 100, by, at);
  }

  Future<void> _putSpinGift(
          String id, String title, String icon, int order, String by, DateTime at) =>
      db.into(db.wishes).insertOnConflictUpdate(WishesCompanion.insert(
            id: id,
            title: title,
            price: 0,
            icon: Value(icon),
            sortOrder: Value(order),
            enabled: const Value(false),
            editedBy: Value(by),
            updatedAt: Value(at),
            deletedAt: const Value(null),
          ));

  Future<List<Wish>> _spinGifts() async => (await (db.select(db.wishes)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.id)]))
          .get())
      .where(isSpinGift)
      .toList();

  /// 이번 주에 돌린 줄의 앞부분. 번호까지 붙이면 id가 고정이라 두 폰에서도 겹치지 않는다.
  static String spinPrefix(String childId, DateTime now) =>
      'spin_${childId}_${ymd(mondayOf(now))}_';

  /// 이번 주 횟수로 세는 줄인가. 부모가 미룬 무료 선물은 세지 않아 한 번 더 할 수 있다(꽝이 되지 않게).
  static bool usesSpin(WishOrder o) =>
      !(o.wishId == spinGift && o.status == 'rejected' && o.priceAtOrder == 0);

  // ---- 뽑기권: 탐색(놀이터·지도 심화 문제·경제왕 퀴즈·Brilliant)을 끝내면 받는다. ----
  // - 받은 권 = 메모 줄(kind 'ticket', id = [ticketId]). 같은 일로는 한 번만 받는다.
  // - 쓴 권 = id가 [ticketSpinPrefix]로 시작하는 뽑기 줄. 그래서 두 폰에서 써도 한 번이다.

  static String ticketId(String childId, String what) => 'tk_${childId}_$what';
  static String ticketSpinPrefix(String ticketId) => 'spint_$ticketId~';

  /// 뽑기권 한 장. 반환이 null이면 게임이 꺼져 있거나 이미 그 일로 받았다.
  /// [daily]가 false면(일주일에 한 번뿐인 퀴즈) 하루 한도에 넣지 않는다.
  Future<TicketGain?> earnTicket(String childId, String what,
          {required String by, bool daily = true, DateTime? now}) =>
      db.transaction(() async {
        final at = now ?? DateTime.now();
        if ((await _spinGifts()).length < HeartRules.spinMinGifts) return null;
        final all = await _ticketNotes(childId);
        final id = ticketId(childId, what);
        if (all.any((t) => t.id == id)) return null;
        final chance = ticketChance(all, at, daily: daily);
        if (chance != TicketGain.got) return chance;
        await _putNote(id, childId, 'ticket', what, dayOf(at), by, at);
        return TicketGain.got;
      });

  /// 지금까지 받은 [tickets]로 보아, 지금 하나를 끝내면 어떻게 되는지. 화면 안내도 같은 규칙을 쓴다.
  static TicketGain ticketChance(Iterable<HeartNote> tickets, DateTime now, {bool daily = true}) {
    final own = tickets.where((t) => !isExtraTicket(t));
    final monday = mondayOf(now);
    if (own.where((t) => !t.date.isBefore(monday)).length >= HeartRules.ticketsPerWeek) {
      return TicketGain.weekFull;
    }
    if (daily &&
        own.any((t) => dayOf(t.date) == dayOf(now) && !t.message.startsWith('quiz.'))) {
      return TicketGain.dayFull;
    }
    return TicketGain.got;
  }

  static String quizTicket(DateTime now) => 'quiz.${ymd(mondayOf(now))}';

  /// 이번 주 퀴즈 [perWeek]문제를 다 풀었으면 뽑기권을 준다. 맞고 틀린 것은 보지 않는다.
  Future<TicketGain?> earnQuizTicket(String childId,
      {required int perWeek, required String by, DateTime? now}) async {
    final monday = mondayOf(now ?? DateTime.now());
    final solved = await (db.select(db.quizAttempts)
          ..where((q) =>
              q.childId.equals(childId) & q.weekStart.equals(monday) & q.deletedAt.isNull()))
        .get();
    if (solved.length < perWeek) return null;
    return earnTicket(childId, quizTicket(monday), by: by, daily: false, now: now);
  }

  /// 부모가 준 특별 뽑기권인가. 하루·일주일 한도에 넣지 않는다.
  static bool isGiftTicket(HeartNote t) => t.message.startsWith('gift.');

  /// 한도에 넣지 않는 뽑기권: 부모가 준 것, 합친 초기화 쿠폰에서 나온 것, 하트로 산 것
  static bool isExtraTicket(HeartNote t) => isGiftTicket(t) || t.message.startsWith('bonus.');

  /// 특별 뽑기권에 부모가 적은 말
  static String giftWords(HeartNote t) => t.message.substring('gift.'.length);

  /// 한 번에 준 뽑기권들이 함께 갖는 이름
  static String giftBundle(HeartNote t) => t.id.substring(0, t.id.lastIndexOf('.'));

  /// 부모가 특별 뽑기권을 준다. 받은 뒤에는 다른 뽑기권과 똑같이 쓴다.
  Future<void> giveTickets(String childId, int count,
          {String words = '', required String by, DateTime? now}) =>
      db.transaction(() async {
        if ((await _spinGifts()).length < HeartRules.spinMinGifts) {
          throw HeartRefused('하트 게임을 먼저 켜 주세요.');
        }
        final at = now ?? DateTime.now();
        final bundle = ticketId(childId, 'gift.${const Uuid().v4()}');
        for (var i = 0; i < count; i++) {
          await _putNote(
              '$bundle.$i', childId, 'ticket', 'gift.${words.trim()}', dayOf(at), by, at);
        }
      });

  /// 아이가 하트로 뽑기권을 산다([HeartRules.ticketPrices]). 바로 쓸 수 있고 받는 한도에 넣지 않는다.
  Future<void> buyTickets(String childId, int count, {required String by, DateTime? now}) {
    final price = HeartRules.ticketPrices[count]!;
    // 잔액 확인과 차감을 한 트랜잭션에. 버튼을 연달아 눌러도 잔액보다 많이 쓰지 못한다.
    return db.transaction(() async {
      if ((await _spinGifts()).length < HeartRules.spinMinGifts) {
        throw HeartRefused('지금은 하트 게임이 닫혀 있어요.');
      }
      final have = await balance(childId);
      if (have < price) throw HeartRefused('하트가 ${price - have}개 더 필요해요.');
      final at = now ?? DateTime.now();
      final id = const Uuid().v4();
      await db.into(db.heartLedger).insert(HeartLedgerCompanion.insert(
            id: 'ht_$id',
            childId: childId,
            date: at,
            kind: 'spend',
            source: 'ticket',
            amount: -price,
            reason: Value('뽑기권 $count장'),
            editedBy: Value(by),
            updatedAt: Value(at),
          ));
      for (var i = 0; i < count; i++) {
        await _putNote(ticketId(childId, 'bonus.buy.$id.$i'), childId, 'ticket', 'bonus.buy',
            dayOf(at), by, at);
      }
    });
  }

  Future<List<HeartNote>> _ticketNotes(String childId) => (db.select(db.heartNotes)
        ..where((n) => n.childId.equals(childId) & n.kind.equals('ticket') & n.deletedAt.isNull())
        ..orderBy([(n) => OrderingTerm.asc(n.date), (n) => OrderingTerm.asc(n.id)]))
      .get();

  /// 아직 안 쓴 뽑기권(먼저 받은 것부터)
  Future<List<HeartNote>> _tickets(String childId) async => unusedTickets(
        await _ticketNotes(childId),
        await (db.select(db.wishOrders)..where((t) => t.childId.equals(childId))).get(),
      );

  static List<HeartNote> unusedTickets(Iterable<HeartNote> tickets, Iterable<WishOrder> orders) => [
        for (final t in tickets)
          if (!orders.any((o) => o.id.startsWith(ticketSpinPrefix(t.id)) && usesSpin(o))) t,
      ];

  /// 룰렛 한 번. 이번 주 무료 횟수를 먼저 쓰고, 다 썼으면 뽑기권을 쓴다. 결과를 먼저 저장하고 돌려주므로 도는 중에 앱을 꺼도 잃지 않는다.
  /// 반환: 나온 칸([spinSlots] 순서)
  ///
  /// [saved]는 저장한 줄의 id를 알려 준다([changeSpin]에 쓴다).
  /// [game]은 지금 하는 게임, [games]는 모든 게임. 한 게임만 되풀이하지 않게 [playedGames]로 막는다.
  Future<int> spin(String childId,
          {required String by,
          Random? random,
          DateTime? now,
          String? game,
          Set<String> games = const {},
          void Function(String id)? saved}) =>
      db.transaction(() async {
        final at = now ?? DateTime.now();
        // 부모 체험(횟수 제한 없음)에서는 막지 않는다.
        if (game != null && spinsPerWeek <= HeartRules.spinsPerWeek) {
          final notes = await (db.select(db.heartNotes)
                ..where((n) => n.childId.equals(childId) & n.kind.equals('game')))
              .get();
          if (playedGames(notes, games).contains(game)) {
            throw HeartRefused('이 게임은 했어요. 다른 게임을 다 하면 다시 열려요.');
          }
        }
        final gifts = await _spinGifts();
        if (gifts.length < HeartRules.spinMinGifts) {
          throw HeartRefused('지금은 게임을 할 수 없어요.');
        }
        final orders =
            await (db.select(db.wishOrders)..where((t) => t.childId.equals(childId))).get();
        var prefix = spinPrefix(childId, at);
        if (orders.where((o) => o.id.startsWith(prefix) && usesSpin(o)).length >= spinsPerWeek) {
          final ticket = (await _tickets(childId)).firstOrNull;
          if (ticket == null) throw HeartRefused('이번 주에는 다 했어요. 월요일에 다시 열려요.');
          prefix = ticketSpinPrefix(ticket.id);
        }
        final played = orders.where((o) => o.id.startsWith(prefix));
        final slots = spinSlots(gifts);
        final index = (random ?? Random()).nextInt(slots.length);
        final slot = slots[index];
        final id = '$prefix${played.length}';
        await db.into(db.wishOrders).insert(WishOrdersCompanion.insert(
              id: id,
              childId: childId,
              wishId: slot.discount > 0 ? spinCoupon : spinGift,
              titleAtOrder: slot.title,
              priceAtOrder: slot.discount,
              status: Value(slot.discount > 0 ? 'coupon' : 'requested'),
              requestedAt: Value(at),
              editedBy: Value(by),
              updatedAt: Value(at),
            ));
        saved?.call(id);
        if (game != null) await _putNote('hg_$id', childId, 'game', game, dayOf(at), by, at);
        return index;
      });

  /// 아이가 직접 한 판에서는 이긴 선수가 든 선물로 바꾼다. 도중에 나가면 [spin]이 뽑아 둔 것이 그대로 남는다.
  Future<void> changeSpin(String id, SpinSlot slot, {required String by, DateTime? now}) =>
      (db.update(db.wishOrders)
            ..where((o) => o.id.equals(id) & o.status.isIn(const ['coupon', 'requested'])))
          .write(WishOrdersCompanion(
        wishId: Value(slot.discount > 0 ? spinCoupon : spinGift),
        titleAtOrder: Value(slot.title),
        priceAtOrder: Value(slot.discount),
        status: Value(slot.discount > 0 ? 'coupon' : 'requested'),
        editedBy: Value(by),
        updatedAt: Value(now ?? DateTime.now()),
      ));

  static String directId(String childId, DateTime week) => 'hx_${childId}_${ymd(week)}';

  /// 한 주([week]는 토요일)에 받은 직접 조종을 썼다고 적는다. 두 폰에서도 한 번만 센다.
  Future<void> useDirect(String childId, DateTime week, {required String by, DateTime? now}) =>
      _putNote(directId(childId, week), childId, 'direct', '', dayOf(now ?? DateTime.now()), by, now);

  // 바퀴를 새로 시작하는 표시. [_freeMark]는 그 주 내내 잠그지 않는다.
  static const _resetMark = 'reset', _freeMark = 'free';
  static final _gameSince = {'mine': DateTime(2027, 1, 3)};

  /// '뽑기 초기화' 쿠폰을 쓴다. 잠긴 게임이 모두 다시 열리고, 합친 쿠폰이면 뽑기권도 생긴다.
  Future<void> useReset(String orderId, Set<String> games, {required String by, DateTime? now}) =>
      db.transaction(() async {
        final at = now ?? DateTime.now();
        final o = await (db.select(db.wishOrders)..where((t) => t.id.equals(orderId)))
            .getSingleOrNull();
        if (o == null || !o.isReset || o.deletedAt != null || o.status != 'requested') {
          throw HeartRefused('이미 쓴 쿠폰이에요.');
        }
        final notes = await (db.select(db.heartNotes)
              ..where((n) => n.childId.equals(o.childId) & n.kind.equals('game')))
            .get();
        if (o.level == 1 && playedGames(notes, games).isEmpty) {
          throw HeartRefused('지금은 잠긴 게임이 없어. 아껴 뒀다가 쓰자!');
        }
        await _setOrder(orderId, 'done', by, refund: false, now: at);
        await _putNote('hg_reset_$orderId', o.childId, 'game',
            o.level >= couponMaxLevel ? _freeMark : _resetMark, dayOf(at), by, at);
        for (var i = 0; i < resetBonus(o.level); i++) {
          await _putNote(ticketId(o.childId, 'bonus.$orderId.$i'), o.childId, 'ticket',
              'bonus.$orderId.$i', dayOf(at), by, at);
        }
      });

  static String tierCouponId(String childId, String tierId) => 'tc_${childId}_$tierId';

  /// 용돈 모드에서 닿은 저축 등급의 보상을 쿠폰함에 넣는다. 등급마다 한 번뿐이다.
  /// updatedAt이 2020년이라, 다른 폰에서 이미 쓰거나 뺀 기록이 늘 이긴다.
  Future<void> giveTierCoupons(String childId) => db.transaction(() async {
        final score = await db.tierScoreBreakdown(childId);
        if (score.steps.isEmpty) return;
        final tiers = await (db.select(db.tiers)
              ..where((t) => t.kind.equals('savings') & t.deletedAt.isNull()))
            .get();
        for (final t in tiers) {
          final reward = t.reward?.trim() ?? '';
          if (reward.isEmpty || t.threshold > score.peakScore) continue;
          final first = score.steps.lastWhere(
            (s) => s.scoreAfter >= t.threshold,
            orElse: () => score.steps.last,
          );
          await db.into(db.wishOrders).insert(
                WishOrdersCompanion.insert(
                  id: tierCouponId(childId, t.id),
                  childId: childId,
                  wishId: spinGift,
                  titleAtOrder: reward,
                  priceAtOrder: 0,
                  requestedAt: Value(first.date),
                  editedBy: const Value(''),
                  updatedAt: Value(DateTime(2020)),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      });

  /// 이번 바퀴에 이미 한 게임들. [games]를 모두 한 번씩 하면 바퀴가 끝나 다시 빈다.
  /// 한 게임은 메모 줄(kind 'game', id `hg_{뽑기 줄 id}`)에 적힌다.
  static Set<String> playedGames(Iterable<HeartNote> notes, Set<String> games) {
    final rows = notes.where((n) => n.kind == 'game' && n.deletedAt == null).toList()
      ..sort((a, b) {
        final t = a.updatedAt.compareTo(b.updatedAt);
        return t != 0 ? t : a.id.compareTo(b.id);
      });
    final done = <String>{};
    DateTime? freeWeek;
    for (final n in rows) {
      if (n.message == _freeMark) freeWeek = mondayOf(n.date);
      if (n.message == _resetMark || n.message == _freeMark) done.clear();
      if (freeWeek == mondayOf(n.date)) continue;
      if (games.contains(n.message)) done.add(n.message);
      // 나중에 생긴 게임은 생기기 전의 바퀴에 넣지 않는다.
      if (games.every((g) =>
          done.contains(g) || (_gameSince[g]?.isAfter(n.updatedAt) ?? false))) {
        done.clear();
      }
    }
    return done;
  }

  /// 룰렛 칸. 할인권이 선물 사이에 흩어지게 놓는다.
  static List<SpinSlot> spinSlots(List<Wish> gifts) {
    final out = [for (final g in gifts.take(HeartRules.spinMaxGifts)) SpinSlot(g.title, g.icon)];
    for (final (i, d) in HeartRules.spinCoupons.indexed) {
      out.insert(min(i * 3, out.length), SpinSlot('하트 $d개 할인권', 'ticket', d));
    }
    out.add(const SpinSlot(resetCoupon, 'game_reset'));
    return out;
  }

  /// 소원 신청. 신청하는 순간 하트가 빠지고, 취소·거절하면 돌아온다.
  /// [couponId]가 있으면 그 할인권만큼 덜 낸다. 신청이 취소되면 할인권도 돌아온다.
  Future<String> requestWish(String childId, String wishId,
      {required String by, String? couponId}) {
    // 잔액 확인과 차감을 한 트랜잭션에. 버튼을 연달아 눌러도 잔액보다 많이 쓰지 못한다.
    return db.transaction(() async {
      final wish = await (db.select(db.wishes)
            ..where((t) => t.id.equals(wishId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (wish == null ||
          !wish.enabled ||
          (wish.childId != null && wish.childId != childId)) {
        throw HeartRefused('지금은 신청할 수 없는 소원이에요.');
      }
      final waiting = await (db.select(db.wishOrders)
            ..where((t) =>
                t.childId.equals(childId) &
                t.wishId.equals(wishId) &
                t.status.equals('requested') &
                t.deletedAt.isNull()))
          .get();
      if (waiting.isNotEmpty) throw HeartRefused('이미 기다리고 있는 소원이에요.');
      var price = wish.price;
      if (couponId != null) {
        final coupon = await (db.select(db.wishOrders)
              ..where((t) =>
                  t.id.equals(couponId) &
                  t.childId.equals(childId) &
                  t.status.equals('coupon') &
                  t.deletedAt.isNull()))
            .getSingleOrNull();
        if (coupon == null) throw HeartRefused('이미 쓴 할인권이에요.');
        price -= coupon.priceAtOrder;
        if (price <= 0) throw HeartRefused('더 비싼 소원에 쓸 수 있는 할인권이에요.');
        await _setCoupon(couponId, 'used', by, DateTime.now());
      }
      final have = await balance(childId);
      if (have < price) {
        throw HeartRefused('하트가 ${price - have}개 더 필요해요.');
      }
      final orderId = const Uuid().v4();
      final now = DateTime.now();
      await db.into(db.wishOrders).insert(WishOrdersCompanion.insert(
            id: orderId,
            childId: childId,
            wishId: wish.id,
            titleAtOrder: wish.title,
            priceAtOrder: price,
            requestedAt: Value(now),
            editedBy: Value(by),
            updatedAt: Value(now),
          ));
      await db.into(db.heartLedger).insert(HeartLedgerCompanion.insert(
            id: 'hp_$orderId',
            childId: childId,
            date: now,
            kind: 'spend',
            source: 'wish',
            amount: -price,
            refId: Value(orderId),
            reason: Value(couponId),
            editedBy: Value(by),
            updatedAt: Value(now),
          ));
      return orderId;
    });
  }

  Future<void> _setCoupon(String id, String status, String by, DateTime at) =>
      (db.update(db.wishOrders)..where((t) => t.id.equals(id))).write(WishOrdersCompanion(
          status: Value(status), editedBy: Value(by), updatedAt: Value(at)));

  /// 부모가 소원을 들어줌
  Future<void> fulfillWish(String orderId, {required String by, DateTime? now}) =>
      _setOrder(orderId, 'done', by, refund: false, now: now);

  /// 아이가 취소
  Future<void> cancelWish(String orderId, {required String by, DateTime? now}) =>
      _setOrder(orderId, 'cancelled', by, refund: true, now: now);

  /// 부모가 거절
  Future<void> rejectWish(String orderId, {required String by, DateTime? now}) =>
      _setOrder(orderId, 'rejected', by, refund: true, now: now);

  /// 아이가 쿠폰함의 게임 선물을 쓰고 싶다고 부탁한다. 부탁한 것만 부모 화면 맨 위에 나온다.
  /// 게임에서 나온 선물은 처음에 'requested'이고(옛 버전과 같다), 부탁하면 'asked'가 된다.
  Future<void> askGift(String orderId, {required String by, DateTime? now}) =>
      _moveGift(orderId, 'requested', 'asked', by, now);

  /// 부탁을 물리거나 부모가 '다음에'를 누르면 쿠폰함으로 돌아간다. 선물은 없어지지 않는다.
  Future<void> keepGift(String orderId, {required String by, DateTime? now}) =>
      _moveGift(orderId, 'asked', 'requested', by, now);

  /// 똑같은 쿠폰 두 장을 한 단계 위의 한 장으로 합친다. 쓴 두 장은 'merged'로 남는다.
  /// 반환: 새 쿠폰 id
  Future<String> mergeCouponPair(String childId, String idA, String idB,
          {required String by, DateTime? now}) =>
      db.transaction(() async {
        final at = now ?? DateTime.now();
        final two = (await (db.select(db.wishOrders)
                  ..where((t) =>
                      t.id.isIn([idA, idB]) & t.childId.equals(childId) & t.deletedAt.isNull()))
                .get())
            .where((o) => o.wishId == spinCoupon ? o.status == 'coupon' : o.status == 'requested')
            .toList();
        final pair = couponPairs(two).firstOrNull;
        if (pair == null || !two.every((o) => const {spinGift, spinCoupon}.contains(o.wishId))) {
          throw HeartRefused('지금은 합칠 수 없는 쿠폰이에요.');
        }
        for (final o in two) {
          await _setCoupon(o.id, 'merged', by, at);
        }
        return (await _putMade(childId, pair.title, pair.discount, by, at)).id;
      });

  /// 이름이 다른 같은 단계 쿠폰 두 장을 섞으면, 같은 단계의 다른 쿠폰 한 장이 나온다.
  /// 모두 같은 확률이고 넣은 것과 같은 것은 안 나온다. 반환: 새 쿠폰
  Future<WishOrder> mixCoupons(String childId, String idA, String idB,
          {required String by, Random? random, DateTime? now}) =>
      db.transaction(() async {
        final at = now ?? DateTime.now();
        final two = (await (db.select(db.wishOrders)
                  ..where((t) =>
                      t.id.isIn([idA, idB]) & t.childId.equals(childId) & t.deletedAt.isNull()))
                .get())
            .where((o) => o.wishId == spinCoupon
                ? o.status == 'coupon'
                : o.wishId == spinGift && o.status == 'requested')
            .toList();
        if (two.length != 2 || mixableCoupons(two).length != 2) {
          throw HeartRefused('지금은 섞을 수 없는 쿠폰이에요.');
        }
        final level = two.first.level;
        final pool = mixPool([for (final g in await _spinGifts()) g.title], HeartRules.spinCoupons,
            level, {for (final o in two) o.titleAtOrder});
        final got = pool[(random ?? Random()).nextInt(pool.length)];
        for (final o in two) {
          await _setCoupon(o.id, 'merged', by, at);
        }
        return _putMade(childId, got.title, got.discount, by, at);
      });

  /// 합치거나 섞어서 만든 쿠폰
  Future<WishOrder> _putMade(
          String childId, String title, int discount, String by, DateTime at) =>
      db.into(db.wishOrders).insertReturning(WishOrdersCompanion.insert(
            id: 'cm_${const Uuid().v4()}',
            childId: childId,
            wishId: discount > 0 ? spinCoupon : spinGift,
            titleAtOrder: title,
            priceAtOrder: discount,
            status: Value(discount > 0 ? 'coupon' : 'requested'),
            requestedAt: Value(at),
            editedBy: Value(by),
            updatedAt: Value(at),
          ));

  Future<void> _moveGift(String orderId, String from, String to, String by, DateTime? now) async {
    final at = now ?? DateTime.now();
    final n = await (db.update(db.wishOrders)
          ..where((t) =>
              t.id.equals(orderId) &
              t.wishId.equals(spinGift) &
              t.status.equals(from) &
              t.deletedAt.isNull()))
        .write(WishOrdersCompanion(
            status: Value(to), editedBy: Value(by), updatedAt: Value(at)));
    if (n == 0) throw HeartRefused('이미 바뀐 쿠폰이에요.');
  }

  Future<void> _setOrder(String orderId, String status, String by,
      {required bool refund, DateTime? now}) {
    final at = now ?? DateTime.now();
    return db.transaction(() async {
      final order = await (db.select(db.wishOrders)..where((t) => t.id.equals(orderId)))
          .getSingleOrNull();
      if (order == null || order.deletedAt != null) throw HeartRefused('없는 신청이에요.');
      if (!const {'requested', 'asked'}.contains(order.status)) throw HeartRefused('이미 처리된 신청이에요.');
      // 룰렛 선물을 취소하고 다시 돌리면 마음에 드는 것이 나올 때까지 돌릴 수 있다.
      if (status == 'cancelled' && order.wishId == spinGift) {
        throw HeartRefused('게임에서 나온 선물은 취소할 수 없어요.');
      }
      if (refund) {
        final paid = await (db.select(db.heartLedger)..where((t) => t.id.equals('hp_$orderId')))
            .getSingleOrNull();
        if (paid?.source == 'wish' && paid?.reason != null) {
          await _setCoupon(paid!.reason!, 'coupon', by, at);
        }
      }
      await (db.update(db.wishOrders)..where((t) => t.id.equals(orderId))).write(
          WishOrdersCompanion(
              status: Value(status),
              decidedBy: Value(by),
              decidedAt: Value(at),
              editedBy: Value(by),
              updatedAt: Value(at)));
      // 들어줄 때도 원장 줄을 같은 시각으로 다시 적는다. 아이가 취소하고 동시에 부모가
      // 들어줬을 때, 신청과 원장이 항상 같은 쪽으로 합쳐지게(소원도 받고 하트도 돌려받는 일 방지).
      await (db.update(db.heartLedger)..where((t) => t.id.equals('hp_$orderId'))).write(
          HeartLedgerCompanion(
              deletedAt: Value(refund ? at : null), editedBy: Value(by), updatedAt: Value(at)));
    });
  }
}

/// 룰렛 한 칸. 할인권이면 [discount]가 0보다 크다.
class SpinSlot {
  const SpinSlot(this.title, this.icon, [this.discount = 0]);
  final String title;
  final String icon;
  final int discount;
}

/// 뽑기권을 받으려 했을 때의 결과
enum TicketGain {
  got,

  /// 오늘은 이미 한 장 받았다. 같은 놀이를 다른 날 다시 하면 받을 수 있다.
  dayFull,

  /// 이번 주에 받을 수 있는 만큼 다 받았다.
  weekFull,
}
