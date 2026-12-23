import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../providers/database_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ui_kit.dart';

enum _Range { all, thisYear, thisMonth, last3Months, custom }

final _rangeProvider = StateProvider.autoDispose<_Range>((ref) => _Range.all);
// 직접 선택한 기간(시작~끝). _Range.custom일 때만 사용.
final _customRangeProvider = StateProvider.autoDispose<DateTimeRange?>(
  (ref) => null,
);

/// 정기 용돈 지급 이력 화면.
/// - "받은 정기용돈"은 실제 정기용돈 수입 내역(거래) 기준이라, 일정 기록이 없던
///   과거 지급분까지 전부 보인다.
/// - 아직 안 준 일정(밀린/예정)은 이 화면에서 바로 "지급"할 수 있다.
class AllowanceHistoryScreen extends ConsumerWidget {
  final Child child;
  const AllowanceHistoryScreen({super.key, required this.child});

  bool _inRange(DateTime d, _Range r, DateTimeRange? custom) {
    final now = DateTime.now();
    switch (r) {
      case _Range.all:
        return true;
      case _Range.thisYear:
        return d.year == now.year;
      case _Range.thisMonth:
        return d.year == now.year && d.month == now.month;
      case _Range.last3Months:
        final from = DateTime(now.year, now.month - 2, 1);
        return !d.isBefore(from);
      case _Range.custom:
        if (custom == null) return true;
        final day = DateTime(d.year, d.month, d.day);
        final start = DateTime(
          custom.start.year,
          custom.start.month,
          custom.start.day,
        );
        final end = DateTime(custom.end.year, custom.end.month, custom.end.day);
        return !day.isBefore(start) && !day.isAfter(end);
    }
  }

  String _periodLabel(_Range r, DateTimeRange? custom) {
    switch (r) {
      case _Range.all:
        return '전체 기간 받은 정기용돈';
      case _Range.thisYear:
        return '올해 받은 정기용돈';
      case _Range.thisMonth:
        return '이번 달 받은 정기용돈';
      case _Range.last3Months:
        return '최근 3개월 받은 정기용돈';
      case _Range.custom:
        if (custom == null) return '선택 기간 받은 정기용돈';
        return '${formatDate(custom.start)} ~ ${formatDate(custom.end)} 받은 정기용돈';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedulesAsync = ref.watch(schedulesProvider(child.id));
    final txsAsync = ref.watch(transactionsProvider(child.id));
    final range = ref.watch(_rangeProvider);
    final customRange = ref.watch(_customRangeProvider);
    final isChild = ref.watch(settingsProvider).isChild;
    final palette = appPalette(context);

    return MoneySurface(
      child: Scaffold(
        appBar: AppBar(title: const Text('정기 용돈 지급 이력')),
        body: schedulesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('오류: $e')),
          data: (schedules) {
            final txs = txsAsync.valueOrNull ?? const [];
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);

            // 예정일 조회용: scheduleId -> scheduledDate
            final schedById = {for (final s in schedules) s.id: s};

            // 실제 받은 정기용돈 = 정기용돈 카테고리 수입 내역 (일정 유무와 무관하게 전부)
            final received =
                txs
                    .where(
                      (t) =>
                          t.flow == 'income' &&
                          t.category == AppDatabase.kRegularAllowance,
                    )
                    .where((t) => _inRange(t.date, range, customRange))
                    .toList()
                  ..sort((a, b) => b.date.compareTo(a.date));
            final totalReceived = received.fold<int>(0, (a, b) => a + b.amount);

            // 아직 안 준 일정(밀린 + 예정). "현재" 처리 대상이므로, 선택 기간이
            // 오늘을 포함할 때만 표시(과거만 고른 경우엔 이번 주 예정이 끼어 혼란스러움).
            final rangeIncludesToday =
                range != _Range.custom ||
                (customRange != null && !customRange.end.isBefore(today));
            final unpaid = rangeIncludesToday
                ? (schedules.where((s) => !s.isPaid).toList()..sort(
                    (a, b) => a.scheduledDate.compareTo(b.scheduledDate),
                  ))
                : <AllowanceSchedule>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                // 기간 선택 칩
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final e in const [
                        (_Range.all, '전체'),
                        (_Range.thisMonth, '이번 달'),
                        (_Range.last3Months, '최근 3개월'),
                        (_Range.thisYear, '올해'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(e.$2),
                            selected: range == e.$1,
                            onSelected: (_) =>
                                ref.read(_rangeProvider.notifier).state = e.$1,
                          ),
                        ),
                      // 직접 기간 선택
                      ChoiceChip(
                        avatar: const Icon(Icons.date_range, size: 18),
                        label: Text(
                          range == _Range.custom && customRange != null
                              ? '${formatDateShort(customRange.start)} ~ ${formatDateShort(customRange.end)}'
                              : '직접 선택',
                        ),
                        selected: range == _Range.custom,
                        onSelected: (_) async {
                          final now = DateTime.now();
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2015),
                            lastDate: DateTime(now.year + 1, 12, 31),
                            initialDateRange:
                                customRange ??
                                DateTimeRange(
                                  start: DateTime(now.year, 1, 1),
                                  end: now,
                                ),
                            helpText: '기간 선택',
                            saveText: '적용',
                          );
                          if (picked != null) {
                            ref.read(_customRangeProvider.notifier).state =
                                picked;
                            ref.read(_rangeProvider.notifier).state =
                                _Range.custom;
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppGap.md),
                // 요약 카드
                Card(
                  color: palette.allowance.bg,
                  child: Padding(
                    padding: const EdgeInsets.all(AppGap.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _periodLabel(range, customRange),
                          style: TextStyle(
                            fontSize: AppText.body,
                            color: palette.allowance.fg.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: AppGap.xs),
                        Text(
                          formatWon(totalReceived),
                          style: TextStyle(
                            fontSize: AppText.numLg,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            color: palette.allowance.fg,
                          ),
                        ),
                        const SizedBox(height: AppGap.sm),
                        Text(
                          '받은 횟수 ${received.length}회',
                          style: TextStyle(
                            fontSize: AppText.body,
                            color: palette.allowance.fg.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppGap.sm),

                // 아직 안 준 용돈 — 여기서 바로 지급 (부모만)
                if (unpaid.isNotEmpty && !isChild) ...[
                  const SectionHeader('아직 안 준 용돈'),
                  for (final s in unpaid)
                    _UnpaidRow(
                      schedule: s,
                      palette: palette,
                      overdue: DateTime(
                        s.scheduledDate.year,
                        s.scheduledDate.month,
                        s.scheduledDate.day,
                      ).isBefore(today),
                      onPay: () async {
                        final owner =
                            ref.read(settingsProvider).deviceOwner ?? '';
                        await ref
                            .read(databaseProvider)
                            .markSchedulePaid(s, owner, child);
                      },
                    ),
                  const SizedBox(height: AppGap.sm),
                ],

                // 받은 정기용돈 이력 (과거 전부)
                SectionHeader('받은 정기용돈 이력 ${received.length}건'),
                if (received.isEmpty)
                  const _Muted('이 기간에 받은 정기용돈이 없어요.')
                else
                  for (final t in received)
                    if ((t.memo ?? '').startsWith('과거 정기용돈 일괄'))
                      // 일괄 내역은 실제로는 한 건이지만, 여기서는 주 단위로 펼쳐 보여준다.
                      _LumpReceivedRow(tx: t, child: child, palette: palette)
                    else
                      _ReceivedRow(
                        tx: t,
                        palette: palette,
                        scheduledDate: t.linkedScheduleId != null
                            ? schedById[t.linkedScheduleId!]?.scheduledDate
                            : null,
                      ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 아직 안 준 일정 한 줄 + 지급 버튼.
class _UnpaidRow extends StatelessWidget {
  final AllowanceSchedule schedule;
  final AppPalette palette;
  final bool overdue;
  final Future<void> Function() onPay;
  const _UnpaidRow({
    required this.schedule,
    required this.palette,
    required this.overdue,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    final s = schedule;
    final pair = overdue ? palette.expense : palette.allowance;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 4, 10, 4),
        leading: CircleAvatar(
          backgroundColor: pair.bg,
          child: Icon(overdue ? Icons.history : Icons.schedule, color: pair.fg),
        ),
        title: Text(
          '${formatDate(s.scheduledDate)} (${weekdayName(s.scheduledDate.weekday)})',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          overdue
              ? '밀린 용돈 · ${formatWon(s.amount)}'
              : '지급 예정 · ${formatWon(s.amount)}',
        ),
        trailing: FilledButton(onPressed: onPay, child: const Text('지급')),
      ),
    );
  }
}

/// 실제 받은 정기용돈 한 줄. 예정일(있으면)과 실제 받은 날을 함께 표시.
class _ReceivedRow extends StatelessWidget {
  final TransactionEntry tx;
  final AppPalette palette;
  final DateTime? scheduledDate;
  const _ReceivedRow({
    required this.tx,
    required this.palette,
    this.scheduledDate,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pair = palette.income;
    final sameDay =
        scheduledDate != null &&
        scheduledDate!.year == tx.date.year &&
        scheduledDate!.month == tx.date.month &&
        scheduledDate!.day == tx.date.day;
    final sub = scheduledDate == null
        ? '받은 날: ${formatDate(tx.date)}'
        : (sameDay
              ? '예정일에 지급 · ${formatDate(tx.date)}'
              : '예정일 ${formatDateShort(scheduledDate!)} → 실제 ${formatDateShort(tx.date)}');
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: CircleAvatar(
          backgroundColor: pair.bg,
          child: Icon(Icons.check_circle, color: pair.fg),
        ),
        title: Text(
          formatWon(tx.amount),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: pair.fg,
            letterSpacing: -0.3,
          ),
        ),
        subtitle: Text(
          sub,
          style: TextStyle(
            fontSize: AppText.label,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// 과거 정기용돈 "일괄" 한 건을, 주 단위 지급 목록으로 펼쳐 보여주는 카드.
/// 실제 거래는 하나로 유지되고, 여기서만 "언제 얼마씩 줬는지" 확인용으로 분해한다.
class _LumpReceivedRow extends ConsumerWidget {
  final TransactionEntry tx;
  final Child child;
  final AppPalette palette;
  const _LumpReceivedRow({
    required this.tx,
    required this.child,
    required this.palette,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final pair = palette.income;
    final paymentsAsync = ref.watch(
      pastAllowancePaymentsProvider((
        childId: child.id,
        startDate: tx.date,
        amount: tx.amount,
      )),
    );
    return Card(
      child: Theme(
        // ExpansionTile 기본 divider 제거
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.only(bottom: 6),
          leading: CircleAvatar(
            backgroundColor: pair.bg,
            child: Icon(Icons.event_repeat, color: pair.fg),
          ),
          title: Text(
            formatWon(tx.amount),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: pair.fg,
              letterSpacing: -0.3,
            ),
          ),
          subtitle: Text(
            paymentsAsync.maybeWhen(
              data: (list) =>
                  '과거 정기용돈 · ${list.length}회 · ${formatDate(tx.date)}부터 (눌러서 펼치기)',
              orElse: () => '과거 정기용돈 · ${formatDate(tx.date)}부터',
            ),
            style: TextStyle(
              fontSize: AppText.label,
              color: scheme.onSurfaceVariant,
            ),
          ),
          children: [
            paymentsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppGap.md),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(AppGap.md),
                child: Text('불러오기 오류: $e'),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppGap.md),
                    child: Text('주 단위 내역을 계산할 수 없어요.'),
                  );
                }
                return Column(
                  children: [
                    for (final p in list.reversed) // 최신 주가 위로
                      ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.only(
                          left: 20,
                          right: 16,
                        ),
                        leading: Icon(
                          Icons.check_circle_outline,
                          size: 20,
                          color: pair.fg.withValues(alpha: 0.7),
                        ),
                        title: Text(
                          '${formatDate(p.date)} (${weekdayName(p.date.weekday)})',
                          style: const TextStyle(
                            fontSize: AppText.body,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Text(
                          formatWon(p.amount),
                          style: TextStyle(
                            fontSize: AppText.body,
                            fontWeight: FontWeight.w700,
                            color: pair.fg,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Muted extends StatelessWidget {
  final String text;
  const _Muted(this.text);
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppGap.xl),
        child: Text(
          text,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
