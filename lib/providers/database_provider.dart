import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../services/interest_calc.dart';
import '../services/invest_calc.dart';
import 'rates_provider.dart';
import 'settings_provider.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final childrenListProvider = StreamProvider<List<Child>>((ref) {
  return ref.watch(databaseProvider).watchChildren();
});

const kSelectedChildKey = 'selectedChildId';

/// 지금 화면에서 선택된 자녀 id. 자녀가 1명이면 자동으로 그 아이가 선택됨.
/// 고른 아이는 이 폰에 기억해 앱을 다시 켜도 그대로다(저장은 `_RootGate`).
final selectedChildIdProvider = StateProvider<String?>(
  (ref) => ref.read(sharedPreferencesProvider).getString(kSelectedChildKey),
);

final schedulesProvider = StreamProvider.family<List<AllowanceSchedule>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchSchedules(childId);
});

final transactionsProvider = StreamProvider.family<List<TransactionEntry>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchTransactions(childId);
});

final stockTransfersProvider = StreamProvider.family<List<StockTransfer>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchStockTransfers(childId);
});

final summaryProvider = FutureProvider.family<Map<String, int>, String>((ref, childId) async {
  // 거래/이체가 바뀔 때마다 재계산되도록 스트림들을 watch 한다.
  ref.watch(transactionsProvider(childId));
  ref.watch(stockTransfersProvider(childId));
  return ref.watch(databaseProvider).computeSummary(childId);
});

/// 저축 점수가 거래별로 어떻게 움직였는지(등급 카드 → 물음표 → "내 점수").
final tierBreakdownProvider =
    FutureProvider.family<TierScoreBreakdown, String>((ref, childId) async {
  ref.watch(transactionsProvider(childId));
  return ref.watch(databaseProvider).tierScoreBreakdown(childId);
});

final expenseByCategoryProvider = FutureProvider.family<Map<String, int>, String>((ref, childId) async {
  ref.watch(transactionsProvider(childId));
  return ref.watch(databaseProvider).expenseByCategory(childId);
});

final monthlyStatsProvider =
    FutureProvider.family<Map<String, Map<String, int>>, String>((ref, childId) async {
  ref.watch(transactionsProvider(childId));
  return ref.watch(databaseProvider).monthlyIncomeExpense(childId);
});

final incomeByGiverProvider =
    FutureProvider.family<Map<String, int>, String>((ref, childId) async {
  ref.watch(transactionsProvider(childId));
  return ref.watch(databaseProvider).incomeByGiver(childId);
});

final bonusGivenThisWeekProvider =
    FutureProvider.family<bool, String>((ref, childId) async {
  ref.watch(transactionsProvider(childId));
  return ref.watch(databaseProvider).bonusGivenThisWeek(childId);
});

final goalsProvider = StreamProvider.family<List<Goal>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchGoals(childId);
});

final allowanceRatesProvider =
    StreamProvider.family<List<AllowanceRate>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchAllowanceRates(childId);
});

/// 자녀가 보낸 모든 요청(대기/승인/거절 포함).
final requestsProvider =
    StreamProvider.family<List<Request>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchRequests(childId);
});

/// 대기 중 요청만 (부모 홈 "요청함").
final pendingRequestsProvider =
    StreamProvider.family<List<Request>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchPendingRequests(childId);
});

/// 부모-자녀 약속 목록(삭제 안 된 것, 정렬됨).
final promisesProvider =
    StreamProvider.family<List<Promise>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchPromises(childId);
});

/// 켜진(ON) 약속들의 이자 보너스 합계 %. 약속 목록이 바뀌면 자동 재계산.
final promiseBonusProvider =
    FutureProvider.family<double, String>((ref, childId) async {
  final promises = await ref.watch(promisesProvider(childId).future);
  return promises
      .where((p) => p.enabled)
      .fold<double>(0, (sum, p) => sum + p.bonusPercent);
});

/// 한 약속의 댓글/상태기록 (오래된 것부터).
final promiseCommentsProvider =
    StreamProvider.family<List<PromiseComment>, String>((ref, promiseId) {
  return ref.watch(databaseProvider).watchPromiseComments(promiseId);
});

/// 자녀의 모든 약속 댓글 (홈 카드에서 약속별 개수 표시용).
final allPromiseCommentsProvider =
    StreamProvider.family<List<PromiseComment>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchAllPromiseComments(childId);
});

/// 이번 주기 이자 지급 여부 (childId, period=0주간/1월간)
final interestGivenProvider =
    FutureProvider.family<bool, ({String childId, int period})>((ref, args) async {
  ref.watch(transactionsProvider(args.childId));
  return ref.watch(databaseProvider).interestGivenThisPeriod(args.childId, args.period);
});

/// 이번 주기에 실제로 지급된 이자 금액(원). 아직 안 받았으면 null.
/// 화면에 "○○원 받음"을 보여줄 때는 계산값이 아니라 이 값을 써야 한다.
final grantedInterestProvider =
    FutureProvider.family<int?, ({String childId, int period})>((ref, args) async {
  ref.watch(transactionsProvider(args.childId));
  return ref.watch(databaseProvider).grantedInterestAmount(args.childId, args.period);
});

/// 과거 정기용돈 "일괄" 한 건을 주 단위 지급 목록으로 복원.
/// key: (자녀 id, 일괄 시작일, 일괄 총액)
/// 앱을 열 때, 못 받고 넘어간 "직전 주기" 이자를 자동으로 지급한다.
/// 아무도 받기를 안 눌러서 이자가 날아가는 걸 막는 안전장치.
/// 지급했으면 축하 연출에 쓸 내역을 반환한다.
final autoInterestProvider =
    FutureProvider.family<InterestBreakdown?, String>((ref, childId) async {
  final children = await ref.watch(childrenListProvider.future);
  Child? child;
  for (final c in children) {
    if (c.id == childId) {
      child = c;
      break;
    }
  }
  if (child == null) return null;
  final bankRate = await ref.watch(depositRateProvider.future);
  final owner = ref.read(settingsProvider).deviceOwner ?? '';
  return ref
      .read(databaseProvider)
      .autoGrantMissedInterest(child, owner, bankAnnualPercent: bankRate);
});

final pastAllowancePaymentsProvider = FutureProvider.family<List<PastAllowancePayment>,
    ({String childId, DateTime startDate, int amount})>((ref, args) async {
  final children = await ref.watch(childrenListProvider.future);
  Child? child;
  for (final c in children) {
    if (c.id == args.childId) {
      child = c;
      break;
    }
  }
  if (child == null) return const [];
  return ref
      .watch(databaseProvider)
      .expandPastAllowancePayments(child, args.startDate, args.amount);
});

final yearlyStatsProvider =
    FutureProvider.family<Map<int, Map<String, int>>, String>((ref, childId) async {
  ref.watch(transactionsProvider(childId));
  ref.watch(stockTransfersProvider(childId));
  return ref.watch(databaseProvider).yearlyBreakdown(childId);
});

/// 월별 항목별 집계 (key: 'YYYY-MM').
final monthlyBreakdownProvider =
    FutureProvider.family<Map<String, Map<String, int>>, String>((ref, childId) async {
  ref.watch(transactionsProvider(childId));
  ref.watch(stockTransfersProvider(childId));
  return ref.watch(databaseProvider).monthlyBreakdown(childId);
});

/// 모의 투자 기록(보유 + 청산). v17부터는 [investTradesProvider]가 실제 데이터이고
/// 이건 예전 덩어리 포지션이라 새 화면에서는 쓰지 않는다.
final investmentsProvider =
    StreamProvider.family<List<Investment>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchInvestments(childId);
});

/// 모의 투자 매매 기록(원장). 최근 순.
final investTradesProvider =
    StreamProvider.family<List<InvestTrade>, String>((ref, childId) {
  return ref.watch(databaseProvider).watchInvestTrades(childId);
});

/// 거래 원장을 접어 만든 지수별 보유 상태(평단가 포함).
/// 거래가 하나라도 바뀌면 자동으로 다시 계산된다.
final holdingsProvider =
    Provider.family<List<Holding>, String>((ref, childId) {
  final trades = ref.watch(investTradesProvider(childId)).valueOrNull ?? const [];
  return computeHoldings(AppDatabase.tradesToInputs(trades));
});
