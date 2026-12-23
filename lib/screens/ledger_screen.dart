import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/app_database.dart';
import '../providers/database_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ui_kit.dart';
import '../widgets/money_mascot.dart';

/// 빠른 금액 칩 라벨용: 1000→"1천", 10000→"1만", 50000→"5만", 100000→"10만"
String _shortWon(int won) {
  if (won >= 10000) return '${won ~/ 10000}만';
  if (won >= 1000) return '${won ~/ 1000}천';
  return '$won';
}

enum _Filter { all, income, expense }

/// 화면에 칩으로 보이는 순서대로 둔다(이번 달 → 지난 달 → 올해 → 전체 기간).
enum _Period { thisMonth, lastMonth, thisYear, all }

final _filterProvider = StateProvider<_Filter>((ref) => _Filter.all);

/// 기본은 이번 달. 내역은 보통 "요즘 얼마 썼지"를 보러 오는 화면이라,
/// 전체 기간으로 열면 옛 내역까지 다 나와서 스크롤부터 해야 했다.
final _periodProvider = StateProvider<_Period>((ref) => _Period.thisMonth);
final _queryProvider = StateProvider<String>((ref) => '');

bool _inPeriod(DateTime d, _Period p) {
  final now = DateTime.now();
  switch (p) {
    case _Period.all:
      return true;
    case _Period.thisMonth:
      return d.year == now.year && d.month == now.month;
    case _Period.lastMonth:
      final lm = DateTime(now.year, now.month - 1, 1);
      return d.year == lm.year && d.month == lm.month;
    case _Period.thisYear:
      return d.year == now.year;
  }
}

/// 용돈일정 + 사용내역을 합친 통합 장부 화면.
class LedgerScreen extends ConsumerStatefulWidget {
  final Child child;
  const LedgerScreen({super.key, required this.child});

  @override
  ConsumerState<LedgerScreen> createState() => LedgerScreenState();
}

class LedgerScreenState extends ConsumerState<LedgerScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncSchedule();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LedgerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 지급요일/기본금액이 바뀌면 예정 일정을 다시 맞춘다.
    if (oldWidget.child.payDayOfWeek != widget.child.payDayOfWeek ||
        oldWidget.child.weeklyAllowanceDefault !=
            widget.child.weeklyAllowanceDefault) {
      _syncSchedule();
    }
  }

  void _syncSchedule() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final owner = ref.read(settingsProvider).deviceOwner ?? '';
      ref.read(databaseProvider).ensureUpcomingSchedule(widget.child, owner);
    });
  }

  @override
  Widget build(BuildContext context) {
    final schedulesAsync = ref.watch(schedulesProvider(widget.child.id));
    final txsAsync = ref.watch(transactionsProvider(widget.child.id));
    final filter = ref.watch(_filterProvider);
    final period = ref.watch(_periodProvider);
    final query = ref.watch(_queryProvider).trim();
    final palette = appPalette(context);
    final isChild = ref.watch(settingsProvider).isChild;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          const MoneyTitle('내역'),
          // 밀린 용돈(지난 미지급) + 지급할 용돈(예정) — 지급은 부모만 하므로 자녀 모드에선 숨김
          if (isChild)
            const SizedBox.shrink()
          else
            schedulesAsync.maybeWhen(
              orElse: () => const SizedBox.shrink(),
              data: (schedules) {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                DateTime dateOnly(DateTime d) =>
                    DateTime(d.year, d.month, d.day);
                bool isOverdue(AllowanceSchedule s) =>
                    dateOnly(s.scheduledDate).isBefore(today);
                // 지급일이 아직 안 된 다음 주 예정(지급일 지나면 미리 만들어짐)은
                // 여기 목록에 안 보이게 한다 — 안 그러면 매주 화~일요일 내내 다음 주
                // 용돈을 "지금 지급 가능"으로 오해하게 만드는 버튼이 떠 있게 된다.
                final pending = schedules.where((s) => !s.isPaid).toList()
                  ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
                final overdue = pending.where(isOverdue).toList();
                final upcoming = pending
                    .where(
                      (s) =>
                          !isOverdue(s) && dateOnly(s.scheduledDate) == today,
                    )
                    .toList();
                if (pending.isEmpty) return const SizedBox.shrink();
                final overdueSum = overdue.fold<int>(0, (a, b) => a + b.amount);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (overdue.isNotEmpty) ...[
                      SectionHeader(
                        '밀린 용돈 ${overdue.length}건 · ${formatWon(overdueSum)}',
                        trailing: overdue.length >= 2
                            ? TextButton(
                                onPressed: () => _payAllOverdue(overdue),
                                child: const Text('모두 지급'),
                              )
                            : null,
                      ),
                      for (final s in overdue)
                        _PendingScheduleCard(
                          s: s,
                          overdue: true,
                          onPay: () => _payNow(s),
                          onEditAmount: () => _editAmount(s),
                          onSkip: () => _confirmSkip(s),
                        ),
                    ],
                    if (upcoming.isNotEmpty) ...[
                      const SectionHeader('지급할 용돈'),
                      for (final s in upcoming)
                        _PendingScheduleCard(
                          s: s,
                          overdue: false,
                          onPay: () => _payNow(s),
                          onEditAmount: () => _editAmount(s),
                        ),
                    ],
                  ],
                );
              },
            ),
          // 고른 기간을 제목에 반영한다(기본이 이번 달이라 "전체 내역"으로 고정하면
          // 화면에 보이는 것과 제목이 어긋난다).
          SectionHeader(switch (period) {
            _Period.thisMonth => '이번 달 내역',
            _Period.lastMonth => '지난 달 내역',
            _Period.thisYear => '올해 내역',
            _Period.all => '전체 내역',
          }),
          // 검색창
          TextField(
            controller: _searchController,
            onChanged: (v) => ref.read(_queryProvider.notifier).state = v,
            decoration: InputDecoration(
              hintText: '카테고리·메모·받은사람 검색',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(_queryProvider.notifier).state = '';
                      },
                    ),
              isDense: true,
            ),
          ),
          const SizedBox(height: AppGap.cozy),
          // 기간 칩
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final e in const [
                  (_Period.thisMonth, '이번 달'),
                  (_Period.lastMonth, '지난 달'),
                  (_Period.thisYear, '올해'),
                  (_Period.all, '전체 기간'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(e.$2),
                      selected: period == e.$1,
                      onSelected: (_) =>
                          ref.read(_periodProvider.notifier).state = e.$1,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppGap.sm),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: SegmentedButton<_Filter>(
              segments: const [
                ButtonSegment(value: _Filter.all, label: Text('전체')),
                ButtonSegment(value: _Filter.income, label: Text('수입')),
                ButtonSegment(value: _Filter.expense, label: Text('지출')),
              ],
              selected: {filter},
              showSelectedIcon: false,
              onSelectionChanged: (s) =>
                  ref.read(_filterProvider.notifier).state = s.first,
            ),
          ),
          const SizedBox(height: AppGap.snug),
          txsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppGap.xxl),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('오류: $e'),
            data: (txs) {
              var filtered = switch (filter) {
                _Filter.all => txs,
                _Filter.income => txs.where((t) => t.flow == 'income').toList(),
                _Filter.expense =>
                  txs.where((t) => t.flow == 'expense').toList(),
              };
              filtered = filtered
                  .where((t) => _inPeriod(t.date, period))
                  .toList();
              if (query.isNotEmpty) {
                filtered = filtered
                    .where(
                      (t) =>
                          t.category.contains(query) ||
                          (t.memo?.contains(query) ?? false) ||
                          (t.giver?.contains(query) ?? false),
                    )
                    .toList();
              }
              if (filtered.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppGap.xl),
                    child: Column(
                      children: [
                        const MoneyMascot(MascotPose.oops, height: 120),
                        const SizedBox(height: AppGap.sm),
                        Text(
                          (query.isNotEmpty || period != _Period.all)
                              ? '조건에 맞는 내역이 없어요.'
                              : '내역이 없어요. 오른쪽 아래 + 버튼으로 추가해보세요.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: palette.savings.fg.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final incomeSum = filtered
                  .where((t) => t.flow == 'income')
                  .fold<int>(0, (a, b) => a + b.amount);
              final expenseSum = filtered
                  .where((t) => t.flow == 'expense')
                  .fold<int>(0, (a, b) => a + b.amount);
              // 전체 내역(필터 전) 기준으로 카테고리 색을 배정해, 필터를 바꿔도
              // 같은 카테고리는 항상 같은 색을 유지하면서 서로 겹치지 않게 한다.
              final categoryTagMap = palette.tagsFor(
                txs.map((t) => t.category),
              );
              return Column(
                children: [
                  _FilterSummary(
                    count: filtered.length,
                    income: incomeSum,
                    expense: expenseSum,
                  ),
                  for (final t in filtered)
                    _LedgerTxRow(
                      t: t,
                      tagMap: categoryTagMap,
                      onTap: () => _openEdit(t),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null, // 탭 두 개가 함께 떠 있어 같은 이름이면 화면을 옮길 때 부딪힌다
        // 자녀 모드: 본인 지출만 기록. 특별 수입(받은 용돈)은 부모가 입력.
        onPressed: isChild ? _showExpenseSheet : _showAddSheet,
        icon: const Icon(Icons.add),
        label: Text(isChild ? '지출 기록' : '추가'),
      ),
    );
  }

  // ---------- 지급 ----------
  Future<void> _payNow(AllowanceSchedule s) async {
    final owner = ref.read(settingsProvider).deviceOwner ?? '';
    await ref.read(databaseProvider).markSchedulePaid(s, owner, widget.child);
  }

  // 밀린 용돈 한꺼번에 지급
  Future<void> _payAllOverdue(List<AllowanceSchedule> overdue) async {
    final sum = overdue.fold<int>(0, (a, b) => a + b.amount);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('밀린 용돈 모두 지급'),
        content: Text(
          '${overdue.length}건, 총 ${formatWon(sum)}을 지급 처리할까요?\n'
          '각 주의 내역이 오늘 날짜로 기록됩니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('모두 지급'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final db = ref.read(databaseProvider);
    final owner = ref.read(settingsProvider).deviceOwner ?? '';
    for (final s in overdue) {
      await db.markSchedulePaid(s, owner, widget.child);
    }
  }

  // 밀린 용돈 건너뛰기 (그 주는 안 준 것으로 확정)
  Future<void> _confirmSkip(AllowanceSchedule s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이 주 용돈 건너뛰기'),
        content: Text(
          '${formatDate(s.scheduledDate)} 용돈 ${formatWon(s.amount)}을 '
          '주지 않은 것으로 확정하고 목록에서 지웁니다.\n나중에 다시 생기지 않아요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('건너뛰기'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final owner = ref.read(settingsProvider).deviceOwner ?? '';
    await ref.read(databaseProvider).skipSchedule(s, owner);
  }

  // 특정 주의 용돈 금액만 수정 (기본 금액과 별개)
  void _editAmount(AllowanceSchedule s) {
    final controller = TextEditingController(text: '${s.amount}');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${formatDate(s.scheduledDate)} 용돈 금액'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(labelText: '금액(원)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () async {
              final amount = int.tryParse(controller.text);
              if (amount == null || amount <= 0) return;
              final owner = ref.read(settingsProvider).deviceOwner ?? '';
              await ref
                  .read(databaseProvider)
                  .updateScheduleAmount(s.id, amount, owner);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('저장'),
          ),
        ],
      ),
    );
  }

  // ---------- 추가/수정 시트 ----------
  void openEntry() {
    if (ref.read(settingsProvider).isChild) {
      _showExpenseSheet();
    } else {
      _showAddSheet();
    }
  }

  void _showAddSheet() {
    final palette = appPalette(context);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundColor: palette.expense.bg,
                child: Icon(Icons.remove_rounded, color: palette.expense.fg),
              ),
              title: const Text('사용 내역 추가'),
              subtitle: const Text('간식, 문구 등 지출'),
              onTap: () {
                Navigator.pop(context);
                _showExpenseSheet();
              },
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: palette.special.bg,
                child: Icon(Icons.card_giftcard, color: palette.special.fg),
              ),
              title: const Text('특별 용돈 추가'),
              subtitle: const Text('설날, 생일 등 받은 용돈'),
              onTap: () {
                Navigator.pop(context);
                _showSpecialIncomeSheet();
              },
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: palette.allowance.bg,
                child: Icon(Icons.history, color: palette.allowance.fg),
              ),
              title: const Text('지난 정기용돈 추가'),
              subtitle: const Text('예전에 안 준 정기용돈을 과거 날짜로 소급 지급'),
              onTap: () {
                Navigator.pop(context);
                _showPastAllowanceDialog();
              },
            ),
            const SizedBox(height: AppGap.sm),
          ],
        ),
      ),
    );
  }

  // 예전에 안 준 정기용돈을 과거 날짜로 소급 지급하는 다이얼로그.
  void _showPastAllowanceDialog() {
    // 기본 날짜: 오늘 기준 가장 최근의 지급 요일(과거)
    final now = DateTime.now();
    DateTime lastPayday = DateTime(now.year, now.month, now.day);
    while (lastPayday.weekday != widget.child.payDayOfWeek) {
      lastPayday = lastPayday.subtract(const Duration(days: 1));
    }
    DateTime date = lastPayday;
    final amountController = TextEditingController(
      text: '${widget.child.weeklyAllowanceDefault}',
    );

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('지난 정기용돈 추가'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '예전에 주지 못한 정기용돈을 지급일(과거 날짜)로 기록해요. '
                  '그 날짜로 지급 완료 처리되고 잔액에 합산됩니다.',
                ),
                const SizedBox(height: AppGap.lg),
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => date = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16),
                        const SizedBox(width: AppGap.cozy),
                        Text(
                          '${formatDate(date)} (${weekdayName(date.weekday)}요일)',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppGap.md),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: '금액(원)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () async {
                final amount = int.tryParse(amountController.text);
                if (amount == null || amount <= 0) return;
                final owner = ref.read(settingsProvider).deviceOwner ?? '';
                await ref
                    .read(databaseProvider)
                    .addPastAllowance(widget.child, date, amount, owner);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('지급 처리'),
            ),
          ],
        ),
      ),
    );
  }

  void _showExpenseSheet() {
    _showEntrySheet(
      flow: 'expense',
      categories: ref.read(settingsProvider).expenseCategories,
    );
  }

  void _showSpecialIncomeSheet() {
    final settings = ref.read(settingsProvider);
    _showEntrySheet(
      flow: 'income',
      categories: settings.incomeCategories,
      givers: [...settings.givers, '기타'],
    );
  }

  // 기존 내역을 탭하면 열리는 수정 시트
  void _openEdit(TransactionEntry t) {
    final settings = ref.read(settingsProvider);
    final isIncome = t.flow == 'income';
    // 자녀 모드: 받은 용돈(정기/특별)과 과거 일괄 내역은 보기만 가능.
    // 자기 지출만 고칠 수 있게 한다.
    if (settings.isChild && (isIncome || AppDatabase.isPastSeedTx(t))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('받은 용돈 내역은 부모님만 수정할 수 있어요.')),
      );
      return;
    }
    // 자녀 모드: 지출도 1주일이 지나면 더 이상 수정할 수 없다(부모는 계속 가능).
    if (settings.isChild && !isIncome) {
      final now = DateTime.now();
      final aWeekAgo = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(const Duration(days: 7));
      if (t.date.isBefore(aWeekAgo)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('1주일이 지난 내역은 수정할 수 없어요.')));
        return;
      }
    }
    final base = isIncome
        ? settings.incomeCategories
        : settings.expenseCategories;
    // 현재 카테고리(정기용돈/절약보너스 등 목록에 없는 것 포함)를 선택지에 넣어준다.
    final cats = base.contains(t.category) ? base : [t.category, ...base];
    // 정기용돈/보너스/이자/이월잔액 같은 시스템 수입은 "받은 사람"이 없다.
    // 여기에 giver를 붙이면 특별수입 통계에 잘못 잡히므로 giver 선택을 아예 숨긴다.
    final showGiver = isIncome && !AppDatabase.isSystemCategory(t.category);
    _showEntrySheet(
      flow: t.flow,
      categories: cats,
      givers: showGiver ? [...settings.givers, '기타'] : null,
      existing: t,
    );
  }

  void _showEntrySheet({
    required String flow,
    required List<String> categories,
    List<String>? givers,
    TransactionEntry? existing,
  }) {
    final isEdit = existing != null;
    final title = isEdit
        ? '내역 수정'
        : (flow == 'income' ? '특별 용돈 추가' : '사용 내역 추가');
    final withGiver = givers != null;
    final giverOptions = givers ?? const <String>[];
    final amountController = TextEditingController(
      text: isEdit ? '${existing.amount}' : '',
    );
    final memoController = TextEditingController(text: existing?.memo ?? '');
    final customGiverController = TextEditingController();
    // 새 내역 id는 시트를 열 때 한 번만 정한다. 저장 버튼을 연타해도 한 건만 생긴다.
    final newId = const Uuid().v4();
    String category = (isEdit && categories.contains(existing.category))
        ? existing.category
        : categories.first;
    String giver;
    if (withGiver) {
      final eg = existing?.giver;
      if (eg != null && eg.isNotEmpty) {
        if (giverOptions.contains(eg)) {
          giver = eg;
        } else {
          giver = '기타';
          customGiverController.text = eg;
        }
      } else {
        giver = giverOptions.isNotEmpty ? giverOptions.first : '';
      }
    } else {
      giver = '';
    }
    DateTime date = existing?.date ?? DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            final palette = appPalette(context);
            Future<void> submit() async {
              final amount = int.tryParse(amountController.text);
              if (amount == null || amount <= 0) return;
              final resolvedGiverRaw = !withGiver
                  ? null
                  : (giver == '기타' ? customGiverController.text.trim() : giver);
              final resolvedGiver =
                  (resolvedGiverRaw == null || resolvedGiverRaw.isEmpty)
                  ? null
                  : resolvedGiverRaw;
              final db = ref.read(databaseProvider);
              final owner = ref.read(settingsProvider).deviceOwner ?? '';
              if (isEdit) {
                await db.updateTransactionFields(
                  existing.id,
                  date: date,
                  amount: amount,
                  category: category,
                  memo: memoController.text.trim(),
                  giver: resolvedGiver,
                  editedBy: owner,
                );
              } else {
                await db.upsertTransaction(
                  TransactionEntriesCompanion.insert(
                    id: newId,
                    childId: widget.child.id,
                    date: date,
                    flow: flow,
                    category: category,
                    amount: amount,
                    memo: Value(memoController.text.trim()),
                    giver: Value(resolvedGiver),
                    editedBy: Value(owner),
                    updatedAt: Value(DateTime.now()),
                  ),
                );
              }
              if (context.mounted) Navigator.pop(context);
            }

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 저장 버튼을 상단 우측으로 — 키보드에 가리지 않게.
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: AppText.heading,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        FilledButton(
                          onPressed: submit,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            isEdit ? '수정 저장' : '저장',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppGap.md),
                    _FieldLabel(flow == 'income' ? '종류' : '카테고리'),
                    Builder(
                      builder: (context) {
                        // 같이 보이는 카테고리 칩끼리는 색이 절대 겹치지 않게 배정.
                        final tagMap = palette.tagsFor(categories);
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in categories)
                              _SelectChip(
                                label: c,
                                selected: category == c,
                                pair: tagMap[c]!,
                                onTap: () => setState(() => category = c),
                              ),
                          ],
                        );
                      },
                    ),
                    if (withGiver) ...[
                      const SizedBox(height: AppGap.md),
                      _FieldLabel('누가 줬어요?'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final g in giverOptions)
                            _SelectChip(
                              label: g,
                              selected: giver == g,
                              pair: palette.special,
                              onTap: () => setState(() => giver = g),
                            ),
                        ],
                      ),
                      if (giver == '기타') ...[
                        const SizedBox(height: AppGap.cozy),
                        TextField(
                          controller: customGiverController,
                          decoration: const InputDecoration(labelText: '직접 입력'),
                        ),
                      ],
                    ],
                    const SizedBox(height: AppGap.md),
                    _FieldLabel('금액'),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      style: const TextStyle(
                        fontSize: AppText.numLg,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: '0',
                        suffixText: '원',
                        suffixStyle: TextStyle(
                          fontSize: AppText.titleLg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppGap.sm),
                    // 빠른 금액 추가 칩. 누를 때마다 현재 금액에 더해진다(만원 두 번 = 2만원).
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final add in const [
                          100,
                          1000,
                          10000,
                          50000,
                          100000,
                        ])
                          ActionChip(
                            label: Text('+${_shortWon(add)}'),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            onPressed: () {
                              final cur =
                                  int.tryParse(amountController.text) ?? 0;
                              amountController.text = '${cur + add}';
                            },
                          ),
                        // 지우기는 작게(아이콘만)
                        IconButton(
                          onPressed: () => amountController.text = '',
                          visualDensity: VisualDensity.compact,
                          iconSize: 18,
                          tooltip: '지우기',
                          icon: const Icon(Icons.backspace_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppGap.md),
                    _FieldLabel('날짜'),
                    InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: date,
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 365),
                          ),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (picked != null) setState(() => date = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 18,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppGap.cozy),
                            Text(
                              formatDate(date),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppGap.md),
                    _FieldLabel('메모 (선택)'),
                    TextField(
                      controller: memoController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => submit(),
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: '예: 학교 앞 문방구',
                      ),
                    ),
                    if (isEdit) ...[
                      const SizedBox(height: AppGap.sm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () =>
                              _confirmDeleteFromSheet(context, existing),
                          icon: Icon(
                            Icons.delete_outline,
                            color: appPalette(context).expense.fg,
                          ),
                          label: Text(
                            existing.linkedScheduleId != null
                                ? '삭제 (지급 취소)'
                                : '삭제',
                            style: TextStyle(
                              color: appPalette(context).expense.fg,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _confirmDeleteFromSheet(BuildContext sheetContext, TransactionEntry t) {
    final linked = t.linkedScheduleId != null;
    showDialog(
      context: sheetContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(linked ? '지급을 취소할까요?' : '삭제할까요?'),
        content: Text(
          linked
              ? '이 정기용돈 지급 내역을 삭제하면 해당 주 용돈이 다시 "미지급" 상태로 돌아갑니다.'
              : '${formatDate(t.date)} · ${t.category} · ${formatWon(t.amount)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () async {
              final owner = ref.read(settingsProvider).deviceOwner ?? '';
              await ref
                  .read(databaseProvider)
                  .deleteTransaction(t, owner, widget.child);
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (sheetContext.mounted) Navigator.pop(sheetContext);
            },
            child: Text(linked ? '지급 취소' : '삭제'),
          ),
        ],
      ),
    );
  }
}

class _PendingScheduleCard extends StatelessWidget {
  final AllowanceSchedule s;
  final bool overdue;
  final VoidCallback onPay;
  final VoidCallback onEditAmount;
  final VoidCallback? onSkip;
  const _PendingScheduleCard({
    required this.s,
    required this.overdue,
    required this.onPay,
    required this.onEditAmount,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final palette = appPalette(context);
    final pair = overdue ? palette.expense : palette.allowance;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        leading: CircleAvatar(
          backgroundColor: pair.bg,
          child: Icon(overdue ? Icons.history : Icons.schedule, color: pair.fg),
        ),
        title: Text(
          formatWon(s.amount),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${formatDate(s.scheduledDate)} · ${overdue ? '밀린 용돈' : '지급 예정'}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(onPressed: onPay, child: const Text('지급')),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 20),
              onSelected: (v) {
                if (v == 'edit') onEditAmount();
                if (v == 'skip') onSkip?.call();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('금액 수정')),
                if (onSkip != null)
                  const PopupMenuItem(
                    value: 'skip',
                    child: Text('건너뛰기 (안 준 것으로)'),
                  ),
              ],
            ),
          ],
        ),
        onLongPress: onEditAmount,
      ),
    );
  }
}

class _LedgerTxRow extends StatelessWidget {
  final TransactionEntry t;
  final Map<String, PastelPair> tagMap;
  final VoidCallback onTap;
  const _LedgerTxRow({
    required this.t,
    required this.tagMap,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = appPalette(context);
    final isIncome = t.flow == 'income';
    final pair = isIncome
        ? (t.category == '정기용돈' ? palette.allowance : palette.special)
        : palette.expense;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: pair.bg,
          child: Icon(
            isIncome ? Icons.add_rounded : Icons.remove_rounded,
            color: pair.fg,
          ),
        ),
        title: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppGap.xs,
          children: [
            TagChip(
              label: t.category,
              pair: tagMap[t.category] ?? palette.tagFor(t.category),
            ),
            Text(
              '${isIncome ? '+' : '-'}${formatWon(t.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: isIncome ? palette.income.fg : palette.expense.fg,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(txSubtitle(t)),
        ),
        trailing: Icon(
          Icons.chevron_right,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _FilterSummary extends StatelessWidget {
  final int count;
  final int income;
  final int expense;
  const _FilterSummary({
    required this.count,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final palette = appPalette(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppGap.xs,
        children: [
          Text(
            '$count건',
            style: TextStyle(
              fontSize: AppText.label,
              color: scheme.onSurfaceVariant,
            ),
          ),

          if (income > 0) ...[
            Text(
              '수입 +${formatWon(income)}',
              style: TextStyle(
                fontSize: AppText.label,
                fontWeight: FontWeight.w700,
                color: palette.income.fg,
              ),
            ),
            const SizedBox(width: AppGap.cozy),
          ],
          if (expense > 0)
            Text(
              '지출 -${formatWon(expense)}',
              style: TextStyle(
                fontSize: AppText.label,
                fontWeight: FontWeight.w700,
                color: palette.expense.fg,
              ),
            ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9, left: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppText.body,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  final String label;
  final bool selected;
  final PastelPair pair;
  final VoidCallback onTap;
  const _SelectChip({
    required this.label,
    required this.selected,
    required this.pair,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final border = Theme.of(context).colorScheme.outline;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? pair.bg : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: selected ? pair.fg.withValues(alpha: 0.5) : border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppText.bodyLg,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            letterSpacing: -0.2,
            color: selected
                ? pair.fg
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
