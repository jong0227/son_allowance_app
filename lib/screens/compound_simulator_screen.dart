import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../providers/database_provider.dart';
import '../providers/rates_provider.dart';
import '../services/interest_calc.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ui_kit.dart';

/// "지금처럼 모으면 나중에 얼마가 될까?" 복리 시뮬레이터.
/// 매주 넣는 돈과 기간을 바꿔가며, 이자가 붙어 불어나는 모습을 그래프로 본다.
class CompoundSimulatorScreen extends ConsumerStatefulWidget {
  final Child child;
  const CompoundSimulatorScreen({super.key, required this.child});

  @override
  ConsumerState<CompoundSimulatorScreen> createState() =>
      _CompoundSimulatorScreenState();
}

class _CompoundSimulatorScreenState
    extends ConsumerState<CompoundSimulatorScreen> {
  double _weeklySave = 1000;
  double _weeks = 52;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final balance =
        ref.watch(summaryProvider(child.id)).valueOrNull?['balance'] ?? 0;
    final bonus = ref.watch(promiseBonusProvider(child.id)).valueOrNull ?? 0.0;
    final bankRate = ref.watch(depositRateProvider).valueOrNull;

    if (!_initialized && child.weeklyAllowanceDefault > 0) {
      // 기본값: 주간 용돈의 절반쯤 모으는 시나리오
      _weeklySave = (child.weeklyAllowanceDefault / 2).roundToDouble();
      _initialized = true;
    }

    // 한 주당 이자율. 월간 설정이면 주간으로 환산해 그래프를 그린다.
    // 약속을 다 지켰을 때(총 이자율)와 안 지켰을 때(기본 이자율) 둘 다 계산해 비교한다.
    final b = computeInterest(
      balance: balance,
      period: child.interestPeriod,
      useBankRate: child.interestUseBankRate,
      multiplier: child.interestMultiplier,
      fixedPercent: child.interestPercent,
      promiseBonusAnnualPercent: bonus,
      bankAnnualPercent: bankRate,
    );
    double toWeekly(double periodPercent) => child.interestPeriod == 0
        ? periodPercent / 100
        : periodPercent / 100 / 4.345; // 월 → 주 근사
    final weeklyRate = toWeekly(b.totalPercent); // 약속 지킴(현재)
    final weeklyRateBase = toWeekly(b.basePercent); // 약속 안 지킴(기본만)
    final hasPromise = b.promiseBonusAnnualPercent > 0;

    final weeks = _weeks.round();
    final series = _simulate(
      start: balance.toDouble(),
      weeklySave: _weeklySave,
      weeklyRate: weeklyRate,
      weeks: weeks,
    );
    final baseSeries = _simulate(
      start: balance.toDouble(),
      weeklySave: _weeklySave,
      weeklyRate: weeklyRateBase,
      weeks: weeks,
    );
    final finalAmount = series.last.round();
    final finalBase = baseSeries.last.round();
    final deposited = balance + (_weeklySave * weeks).round();
    final interestEarned = finalAmount - deposited;
    final promiseGain = finalAmount - finalBase; // 약속 지켜서 더 번 돈
    final palette = appPalette(context);
    final theme = Theme.of(context);

    return MoneySurface(
      child: Scaffold(
        appBar: AppBar(title: const Text('얼마나 모일까?')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // 지금 적용받는 이자율 안내
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: palette.income.bg,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  Icon(Icons.percent, size: 18, color: palette.income.fg),
                  const SizedBox(width: AppGap.sm),
                  Expanded(
                    child: Text(
                      hasPromise
                          ? '지금 이자: 연 ${formatPercent(b.annualPercent)}% '
                                '(기본 ${formatPercent(b.baseAnnualPercent)}% + 약속 ${formatPercent(b.promiseBonusAnnualPercent)}%p)'
                          : '지금 이자: 연 ${formatPercent(b.annualPercent)}%',
                      style: TextStyle(
                        fontSize: AppText.label,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                        color: palette.income.fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppGap.xl),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                children: [
                  Text(
                    '${_weeksLabel(weeks)} 뒤에는',
                    style: TextStyle(
                      fontSize: AppText.bodyLg,
                      color: palette.savings.fg,
                    ),
                  ),
                  const SizedBox(height: AppGap.snug),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatWon(finalAmount),
                      style: TextStyle(
                        fontSize: AppText.numHero,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        color: palette.savings.fg,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppGap.cozy),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _Pill(
                        label: '내가 넣은 돈',
                        value: formatWon(deposited),
                        pair: palette.savings,
                      ),
                      _Pill(
                        label: '이자로 번 돈',
                        value: '+${formatWon(interestEarned)}',
                        pair: palette.income,
                      ),
                      if (hasPromise)
                        _Pill(
                          label: '약속 지켜서 더',
                          value: '+${formatWon(promiseGain)}',
                          pair: palette.special,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppGap.lg),
            SizedBox(
              height: 190,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true, drawVerticalLine: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineTouchData: const LineTouchData(enabled: false),
                  lineBarsData: [
                    // 점선 = 약속 안 지켰을 때(기본 이자만). 약속이 없으면 이자 없이 모으기만.
                    LineChartBarData(
                      spots: [
                        for (var i = 0; i < baseSeries.length; i++)
                          FlSpot(
                            i.toDouble(),
                            hasPromise
                                ? baseSeries[i]
                                : balance + _weeklySave * i,
                          ),
                      ],
                      isCurved: hasPromise,
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.5,
                      ),
                      barWidth: 2,
                      dashArray: [5, 4],
                      dotData: const FlDotData(show: false),
                    ),
                    // 실선 = 지금 이자로(약속 지킴 포함) 불어났을 때
                    LineChartBarData(
                      spots: [
                        for (var i = 0; i < series.length; i++)
                          FlSpot(i.toDouble(), series[i]),
                      ],
                      isCurved: true,
                      color: palette.income.fg,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: palette.income.fg.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppGap.snug),
            Center(
              child: Text(
                hasPromise
                    ? '실선 = 약속 지켰을 때 · 점선 = 약속 안 지켰을 때'
                    : '점선 = 이자 없이 모으기만 했을 때',
                style: TextStyle(
                  fontSize: AppText.caption,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: AppGap.xl),
            _SliderRow(
              label: '매주 모으는 돈',
              value: formatWon(_weeklySave.round()),
              slider: Slider(
                value: _weeklySave,
                min: 0,
                max: 10000,
                divisions: 100,
                onChanged: (v) => setState(() => _weeklySave = v),
              ),
            ),
            _SliderRow(
              label: '기간',
              value: _weeksLabel(weeks),
              slider: Slider(
                value: _weeks,
                min: 4,
                max: 260, // 최대 5년
                divisions: 64,
                onChanged: (v) => setState(() => _weeks = v),
              ),
            ),
            const SizedBox(height: AppGap.md),
            Container(
              padding: const EdgeInsets.all(AppGap.lg),
              decoration: BoxDecoration(
                color: palette.allowance.bg,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('💡', style: TextStyle(fontSize: AppText.numSm)),
                  const SizedBox(width: AppGap.cozy),
                  Expanded(
                    child: Text(
                      '이자를 받으면 그 이자에 또 이자가 붙어요. 이걸 복리라고 해요. '
                      '오래 둘수록 초록 선이 점선에서 점점 더 멀어지는 걸 볼 수 있어요!',
                      style: TextStyle(
                        fontSize: AppText.body,
                        height: 1.5,
                        color: palette.allowance.fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 매주 저축액을 넣고 이자를 붙여가며 잔액 변화를 만든다.
  List<double> _simulate({
    required double start,
    required double weeklySave,
    required double weeklyRate,
    required int weeks,
  }) {
    final out = <double>[start];
    var current = start;
    for (var i = 0; i < weeks; i++) {
      current += weeklySave;
      current += current * weeklyRate; // 이자에 또 이자(복리)
      out.add(current);
    }
    return out;
  }

  String _weeksLabel(int weeks) {
    if (weeks % 52 == 0) return '${weeks ~/ 52}년';
    if (weeks >= 52) {
      final y = weeks ~/ 52;
      final w = weeks % 52;
      return '$y년 $w주';
    }
    return '$weeks주';
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final String value;
  final PastelPair pair;
  const _Pill({required this.label, required this.value, required this.pair});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: pair.fg.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Text(
        '$label $value',
        style: TextStyle(
          color: pair.fg,
          fontSize: AppText.label,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget slider;
  const _SliderRow({
    required this.label,
    required this.value,
    required this.slider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppGap.sm,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: AppText.body,
                fontWeight: FontWeight.w600,
              ),
            ),

            Text(
              value,
              style: const TextStyle(
                fontSize: AppText.bodyLg,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        slider,
      ],
    );
  }
}
