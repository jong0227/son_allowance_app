import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../data/app_database.dart';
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
class HeartService {
  final AppDatabase db;
  const HeartService(this.db);

  static String dayId(String childId, DateTime date) => 'hd_${childId}_${ymd(date)}';
  static String checkId(String childId, DateTime date, String taskId) =>
      'hc_${childId}_${ymd(date)}_$taskId';

  // ---------------- 할 일 ----------------

  /// 그 날짜에 하는 할 일(지워지지 않고, 시작했고, 졸업 전이고, 요일이 맞는 것)
  Future<List<HeartTask>> tasksFor(String childId, DateTime date) async {
    final day = dayOf(date);
    final rows = await (db.select(db.heartTasks)
          ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
    return rows
        .where((t) =>
            !dayOf(t.startedAt).isAfter(day) &&
            (t.graduatedAt == null || dayOf(t.graduatedAt!).isAfter(day)) &&
            runsOn(t.weekdays, day))
        .toList();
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
    final snapshot =
        tasks.map((t) => DayTask(id: t.id, title: t.title, group: t.taskGroup)).toList();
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

  /// 체크(기록). 하트는 생기지 않는다.
  Future<void> check(String childId, DateTime date, String taskId,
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
  }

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
  }

  /// '쉼'(아픈 날·여행). 부모가 정한다.
  Future<void> setRest(String childId, DateTime date, bool rest, {required String by}) async {
    await ensureDay(childId, date, by: by);
    await (db.update(db.heartDays)..where((t) => t.id.equals(dayId(childId, date)))).write(
        HeartDaysCompanion(rest: Value(rest), editedBy: Value(by), updatedAt: Value(DateTime.now())));
  }

  /// 기록 격자 한 칸
  Future<DayMark> mark(String childId, DateTime date) async {
    final day = await (db.select(db.heartDays)..where((t) => t.id.equals(dayId(childId, date))))
        .getSingleOrNull();
    if (day == null || day.deletedAt != null) {
      // 아직 아무도 그날을 열지 않았으면 오늘 할 일 목록 기준으로 '안 함'/'없음'
      final tasks = await tasksFor(childId, date);
      return markDay(
        tasks: tasks.map((t) => DayTask(id: t.id, title: t.title, group: t.taskGroup)).toList(),
        doneTaskIds: const {},
      );
    }
    return markDay(
      tasks: DayTask.decodeList(day.tasksSnapshot),
      doneTaskIds: await _doneIds(childId, date),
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

  // ---------------- 칭찬과 하트 ----------------

  /// 칭찬 카드. 하트는 **이 길로만** 생긴다.
  /// [message](무엇을 잘했는지)는 꼭 있어야 한다 — 하트가 대가가 아니라 인정의 표시가 되게.
  /// [hearts]가 0이면 칭찬 카드만 남긴다. 반환: 칭찬 카드 id
  Future<String> praise(String childId,
      {required String message,
      int hearts = 0,
      int? power,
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
    });
    return noteId;
  }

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

  /// 소원 신청. 신청하는 순간 하트가 빠지고, 취소·거절하면 돌아온다.
  Future<String> requestWish(String childId, String wishId, {required String by}) {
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
      final have = await balance(childId);
      if (have < wish.price) {
        throw HeartRefused('하트가 ${wish.price - have}개 더 필요해요.');
      }
      final orderId = const Uuid().v4();
      final now = DateTime.now();
      await db.into(db.wishOrders).insert(WishOrdersCompanion.insert(
            id: orderId,
            childId: childId,
            wishId: wish.id,
            titleAtOrder: wish.title,
            priceAtOrder: wish.price,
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
            amount: -wish.price,
            refId: Value(orderId),
            editedBy: Value(by),
            updatedAt: Value(now),
          ));
      return orderId;
    });
  }

  /// 부모가 소원을 들어줌
  Future<void> fulfillWish(String orderId, {required String by, DateTime? now}) =>
      _setOrder(orderId, 'done', by, refund: false, now: now);

  /// 아이가 취소
  Future<void> cancelWish(String orderId, {required String by, DateTime? now}) =>
      _setOrder(orderId, 'cancelled', by, refund: true, now: now);

  /// 부모가 거절
  Future<void> rejectWish(String orderId, {required String by, DateTime? now}) =>
      _setOrder(orderId, 'rejected', by, refund: true, now: now);

  Future<void> _setOrder(String orderId, String status, String by,
      {required bool refund, DateTime? now}) {
    final at = now ?? DateTime.now();
    return db.transaction(() async {
      final order = await (db.select(db.wishOrders)..where((t) => t.id.equals(orderId)))
          .getSingleOrNull();
      if (order == null || order.deletedAt != null) throw HeartRefused('없는 신청이에요.');
      if (order.status != 'requested') throw HeartRefused('이미 처리된 신청이에요.');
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
