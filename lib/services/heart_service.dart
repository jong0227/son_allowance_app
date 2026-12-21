import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../data/app_database.dart';
import 'heart_calc.dart';

/// 지급이 끝나 잠긴 날을 고치려 할 때. 정정은 [HeartService.fix]로 한다.
class HeartDayLocked implements Exception {
  final DateTime date;
  HeartDayLocked(this.date);
  @override
  String toString() => '이미 하트를 준 날이라 바꿀 수 없어요. 정정이 필요하면 부모가 고쳐 주세요.';
}

/// 하트가 모자라거나 한도를 넘을 때.
class HeartRefused implements Exception {
  final String message;
  HeartRefused(this.message);
  @override
  String toString() => message;
}

/// 하트 기록·지급·소원을 DB에 쓰는 곳. 계산은 heart_calc.dart.
///
/// 원장 id (같은 일 = 같은 id → 두 폰이 각자 써도 한 줄)
/// - 할 일 하나       hg_{child}_{yyyyMMdd}_{taskId}
/// - 기본 넷 다       hb_{child}_{yyyyMMdd}
/// - 전부 해냄        ha_{child}_{yyyyMMdd}
/// - 이번 주 5일 이상 hw_{child}_{월요일 yyyyMMdd}
/// - 소원 쓰기        hp_{orderId}
/// - 깜짝 하트·정정   무작위 id(사람이 한 번 누른 것)
class HeartService {
  final AppDatabase db;
  const HeartService(this.db);

  static String dayId(String childId, DateTime date) => 'hd_${childId}_${ymd(date)}';
  static String checkId(String childId, DateTime date, String taskId) =>
      'hc_${childId}_${ymd(date)}_$taskId';

  // ---------------- 할 일 ----------------

  /// 그 날짜에 하는 할 일(지워지지 않고, 시작일이 지났고, 요일이 맞는 것)
  Future<List<HeartTask>> tasksFor(String childId, DateTime date) async {
    final day = dayOf(date);
    final rows = await (db.select(db.heartTasks)
          ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
    return rows
        .where((t) => !dayOf(t.startedAt).isAfter(day) && runsOn(t.weekdays, day))
        .toList();
  }

  // ---------------- 하루 기록 ----------------

  /// 그날 기록을 가져온다. 없으면 그날 할 일 목록을 복사해 만든다.
  /// 한 번 만든 목록은 할 일을 나중에 바꿔도 그대로 둔다.
  Future<HeartDay> ensureDay(String childId, DateTime date, {String by = ''}) async {
    final id = dayId(childId, date);
    final existing =
        await (db.select(db.heartDays)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing != null && existing.deletedAt == null) return existing;

    final tasks = await tasksFor(childId, date);
    final snapshot = tasks
        .map((t) => DayTask(
              id: t.id,
              title: t.title,
              group: t.taskGroup,
              hearts: fadedHearts(t.hearts, t.fadeStep),
              verify: t.verify,
            ))
        .toList();
    final now = DateTime.now();
    await db.into(db.heartDays).insertOnConflictUpdate(HeartDaysCompanion.insert(
          id: id,
          childId: childId,
          date: dayOf(date),
          tasksSnapshot: Value(DayTask.encodeList(snapshot)),
          editedBy: Value(by),
          updatedAt: Value(now),
          deletedAt: const Value(null),
        ));
    return (await (db.select(db.heartDays)..where((t) => t.id.equals(id))).getSingle());
  }

  Future<HeartDay?> _day(String childId, DateTime date) =>
      (db.select(db.heartDays)..where((t) => t.id.equals(dayId(childId, date))))
          .getSingleOrNull();

  Future<void> _assertOpen(String childId, DateTime date) async {
    final day = await _day(childId, date);
    if (day?.settledAt != null) throw HeartDayLocked(dayOf(date));
  }

  /// 체크. 부모 확인이 필요한 할 일은 'waiting'으로 남는다.
  Future<void> check(String childId, DateTime date, String taskId, {String by = ''}) async {
    await _assertOpen(childId, date);
    final day = await ensureDay(childId, date, by: by);
    final task = DayTask.decodeList(day.tasksSnapshot).where((t) => t.id == taskId);
    final verify = task.isEmpty ? 'self' : task.first.verify;
    final now = DateTime.now();
    await db.into(db.heartChecks).insertOnConflictUpdate(HeartChecksCompanion.insert(
          id: checkId(childId, date, taskId),
          childId: childId,
          date: dayOf(date),
          taskId: taskId,
          checkedAt: Value(now),
          status: Value(verify == 'parent' ? 'waiting' : 'done'),
          decidedBy: const Value(null),
          decidedAt: const Value(null),
          autoApproved: const Value(false),
          editedBy: Value(by),
          updatedAt: Value(now),
          // 해제했다가 다시 체크하면 같은 행을 되살린다(이자 지급과 같은 함정).
          deletedAt: const Value(null),
        ));
  }

  /// 체크 해제. 하트를 주기 전까지만 된다.
  Future<void> uncheck(String childId, DateTime date, String taskId, {String by = ''}) async {
    await _assertOpen(childId, date);
    final now = DateTime.now();
    await (db.update(db.heartChecks)
          ..where((t) => t.id.equals(checkId(childId, date, taskId))))
        .write(HeartChecksCompanion(
      deletedAt: Value(now),
      updatedAt: Value(now),
      editedBy: Value(by),
    ));
  }

  /// 부모 승인·거절
  Future<void> decide(String childId, DateTime date, String taskId,
      {required bool approve, required String by}) async {
    await _assertOpen(childId, date);
    final now = DateTime.now();
    await (db.update(db.heartChecks)
          ..where((t) => t.id.equals(checkId(childId, date, taskId))))
        .write(HeartChecksCompanion(
      status: Value(approve ? 'approved' : 'rejected'),
      decidedBy: Value(by),
      decidedAt: Value(now),
      autoApproved: const Value(false),
      editedBy: Value(by),
      updatedAt: Value(now),
    ));
  }

  /// '쉼'(아픈 날·여행). 하트도 없고 해낸 날에도 세지 않는다.
  Future<void> setRest(String childId, DateTime date, bool rest, {required String by}) async {
    await _assertOpen(childId, date);
    await ensureDay(childId, date, by: by);
    final now = DateTime.now();
    await (db.update(db.heartDays)..where((t) => t.id.equals(dayId(childId, date))))
        .write(HeartDaysCompanion(rest: Value(rest), editedBy: Value(by), updatedAt: Value(now)));
  }

  // ---------------- 아침 지급 ----------------

  /// 아직 지급 안 한 지난 날들을 지급한다. 앱을 켤 때 아무 폰에서나 불러도 된다.
  /// 반환: 지급한 날 수
  Future<int> settleDue(String childId, {DateTime? now, String by = ''}) async {
    final at = now ?? DateTime.now();
    final open = await (db.select(db.heartDays)
          ..where((t) =>
              t.childId.equals(childId) & t.deletedAt.isNull() & t.settledAt.isNull()))
        .get();
    var count = 0;
    for (final day in open) {
      if (!isDueForSettle(day.date, at)) continue;
      await _settle(day, at, by);
      count++;
    }
    return count;
  }

  Future<void> _settle(HeartDay day, DateTime now, String by) async {
    await db.transaction(() async {
      final checks = await (db.select(db.heartChecks)
            ..where((t) =>
                t.childId.equals(day.childId) &
                t.date.equals(day.date) &
                t.deletedAt.isNull()))
          .get();

      // 하루가 지나도록 아무도 안 정한 승인 대기는 자동 승인
      for (final c in checks.where((c) => c.status == 'waiting')) {
        await (db.update(db.heartChecks)..where((t) => t.id.equals(c.id)))
            .write(HeartChecksCompanion(
          status: const Value('approved'),
          autoApproved: const Value(true),
          decidedAt: Value(now),
          updatedAt: Value(now),
        ));
      }

      final done = checks.where((c) => countsAsDone(c.status)).map((c) => c.taskId).toSet();
      final grants = computeDayGrants(
        childId: day.childId,
        date: day.date,
        tasks: DayTask.decodeList(day.tasksSnapshot),
        doneTaskIds: done,
        rest: day.rest,
      );
      for (final g in grants) {
        // 다른 폰이 먼저 같은 줄을 썼으면 그대로 둔다(값이 같다).
        await db.into(db.heartLedger).insert(
              HeartLedgerCompanion.insert(
                id: g.id,
                childId: day.childId,
                date: day.date,
                kind: 'earn',
                source: g.source,
                amount: g.amount,
                refId: Value(g.refId),
                editedBy: Value(by),
                updatedAt: Value(now),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      await (db.update(db.heartDays)..where((t) => t.id.equals(day.id)))
          .write(HeartDaysCompanion(settledAt: Value(now), updatedAt: Value(now)));
    });
  }

  // ---------------- 잔액 ----------------

  Future<List<HeartLedgerEntry>> ledger(String childId) =>
      (db.select(db.heartLedger)
            ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.date)]))
          .get();

  Future<int> balance(String childId) async =>
      heartBalance((await ledger(childId)).map((e) => e.amount));

  // ---------------- 부모가 주는 하트 ----------------

  /// 깜짝 하트. 일주일 한도([HeartRules.surpriseWeeklyLimit]) 안에서만.
  Future<String> grantSurprise(String childId, int amount,
      {required String by, String? reason, String? refId, DateTime? now}) async {
    if (amount <= 0) throw HeartRefused('하트는 1개 이상 줄 수 있어요.');
    final at = now ?? DateTime.now();
    final monday = mondayOf(at);
    final rows = await (db.select(db.heartLedger)
          ..where((t) =>
              t.childId.equals(childId) &
              t.source.equals('surprise') &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(monday) &
              t.date.isSmallerThanValue(monday.add(const Duration(days: 7)))))
        .get();
    final used = rows.fold(0, (a, e) => a + e.amount);
    if (used + amount > HeartRules.surpriseWeeklyLimit) {
      throw HeartRefused(
          '이번 주 깜짝 하트는 ${HeartRules.surpriseWeeklyLimit}개까지예요. (남은 개수 ${HeartRules.surpriseWeeklyLimit - used}개)');
    }
    final id = const Uuid().v4();
    await db.into(db.heartLedger).insert(HeartLedgerCompanion.insert(
          id: id,
          childId: childId,
          date: at,
          kind: 'earn',
          source: 'surprise',
          amount: amount,
          refId: Value(refId),
          reason: Value(reason),
          editedBy: Value(by),
          updatedAt: Value(at),
        ));
    return id;
  }

  /// 이번 주 기본을 다 한 날 수(쉼은 빼고). '기본 넷 다' 보너스가 들어간 날을 센다.
  Future<int> fullBasicDays(String childId, DateTime anyDayInWeek) async {
    final monday = mondayOf(anyDayInWeek);
    final rows = await (db.select(db.heartLedger)
          ..where((t) =>
              t.childId.equals(childId) &
              t.source.equals('basicAll') &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(monday) &
              t.date.isSmallerThanValue(monday.add(const Duration(days: 7)))))
        .get();
    return rows.length;
  }

  /// 가족회의에서 주는 주간 하트. 조건이 안 되면 [HeartRefused].
  Future<void> grantWeekBonus(String childId, DateTime anyDayInWeek, {required String by}) async {
    final days = await fullBasicDays(childId, anyDayInWeek);
    if (days < HeartRules.weekBonusMinDays) {
      throw HeartRefused('이번 주 기본을 다 한 날이 $days일이에요. '
          '${HeartRules.weekBonusMinDays}일부터 받을 수 있어요.');
    }
    final monday = mondayOf(anyDayInWeek);
    await db.into(db.heartLedger).insert(
          HeartLedgerCompanion.insert(
            id: 'hw_${childId}_${ymd(monday)}',
            childId: childId,
            date: monday,
            kind: 'earn',
            source: 'week',
            amount: HeartRules.weekBonus,
            editedBy: Value(by),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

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
  Future<String> requestWish(String childId, String wishId, {required String by}) async {
    final wish = await (db.select(db.wishes)
          ..where((t) => t.id.equals(wishId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (wish == null || !wish.enabled) throw HeartRefused('지금은 신청할 수 없는 소원이에요.');
    final have = await balance(childId);
    if (have < wish.price) {
      throw HeartRefused('하트가 ${wish.price - have}개 더 필요해요.');
    }
    final orderId = const Uuid().v4();
    final now = DateTime.now();
    await db.transaction(() async {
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
    });
    return orderId;
  }

  /// 부모가 소원을 들어줌
  Future<void> fulfillWish(String orderId, {required String by}) =>
      _setOrder(orderId, 'done', by, refund: false);

  /// 아이가 취소
  Future<void> cancelWish(String orderId, {required String by}) =>
      _setOrder(orderId, 'cancelled', by, refund: true);

  /// 부모가 거절
  Future<void> rejectWish(String orderId, {required String by}) =>
      _setOrder(orderId, 'rejected', by, refund: true);

  Future<void> _setOrder(String orderId, String status, String by, {required bool refund}) async {
    final order = await (db.select(db.wishOrders)..where((t) => t.id.equals(orderId)))
        .getSingleOrNull();
    if (order == null || order.deletedAt != null) throw HeartRefused('없는 신청이에요.');
    if (order.status != 'requested') throw HeartRefused('이미 처리된 신청이에요.');
    final now = DateTime.now();
    await db.transaction(() async {
      await (db.update(db.wishOrders)..where((t) => t.id.equals(orderId))).write(
          WishOrdersCompanion(
              status: Value(status),
              decidedBy: Value(by),
              decidedAt: Value(now),
              editedBy: Value(by),
              updatedAt: Value(now)));
      if (refund) {
        await (db.update(db.heartLedger)..where((t) => t.id.equals('hp_$orderId'))).write(
            HeartLedgerCompanion(deletedAt: Value(now), editedBy: Value(by), updatedAt: Value(now)));
      }
    });
  }
}
