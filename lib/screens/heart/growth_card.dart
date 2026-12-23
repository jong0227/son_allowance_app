import 'dart:math' show max;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

/// 지난 기간 막대(견주어 보는 회색)
const _before = Color(0xFFB9BBCB);

/// '내 기록' 맨 위 그래프: 할 일을 얼마나 해냈는지(날마다), 여섯 가지 힘을 얼마나 썼는지.
/// 다른 아이가 아니라 **지난번의 나**하고만 견준다.
class GrowthCard extends ConsumerStatefulWidget {
  const GrowthCard({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<GrowthCard> createState() => _GrowthCardState();
}

typedef _Column = ({String label, int done, int total, bool rest, bool now, DateTime? date});

class _GrowthCardState extends ConsumerState<GrowthCard> {
  int _tab = 0;

  String get _id => widget.childId;

  Map<DateTime, DayView> _days(DateTime from, DateTime to) =>
      ref.watch(heartRangeProvider((childId: _id, from: from, to: to))).valueOrNull ?? const {};

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final month = _tab == 2;
    final period = month ? PraisePeriod.month : PraisePeriod.week;
    final span = praiseSpan(period, today, _tab == 1 ? 1 : 0);
    final before = praiseSpan(period, today, _tab == 1 ? 2 : 1);
    final days = _days(span.from!, span.to!);
    final notes = ref.watch(heartNotesProvider(_id)).valueOrNull ?? const [];
    final now = tallyPowers(days, notes.where((n) => span.has(n.date)));
    final past = tallyPowers(
      _days(before.from!, before.to!),
      notes.where((n) => before.has(n.date)),
    );
    final columns = month ? _weeks(days, today) : _week(days, span.from!, today);
    final done = columns.fold(0, (a, c) => a + c.done);
    final total = columns.fold(0, (a, c) => a + c.total);
    final pastName = _tab == 0
        ? '지난주'
        : month
        ? '지난달'
        : '그 전 주';

    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeartTabs(
            labels: const ['이번 주', '지난주', '이번 달'],
            value: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: AppGap.cozy),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  '할 일을 이만큼 해냈어',
                  style: lifeText(AppText.titleLg, weight: FontWeight.w800),
                ),
              ),
              Text(
                total == 0 ? '–' : '${(done * 100 / total).round()}%',
                style: lifeText(AppText.numXl, weight: FontWeight.w900, height: 1.1),
              ),
            ],
          ),
          Text(
            total == 0 ? '아직 할 일이 없어.' : '$total개 중에 $done개',
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
          const SizedBox(height: AppGap.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [for (final c in columns) Expanded(child: _column(c))],
          ),
          const Divider(height: 28, color: LifeColors.line),
          Row(
            children: [
              Expanded(
                child: Text(
                  '여섯 가지 힘을 쓴 횟수',
                  style: lifeText(AppText.titleLg, weight: FontWeight.w800),
                ),
              ),
              _key(LifeColors.lav, span.label),
              const SizedBox(width: AppGap.sm),
              _key(_before, pastName),
            ],
          ),
          const SizedBox(height: AppGap.sm),
          ..._powers(now, past, span.label, pastName),
          const SizedBox(height: AppGap.xs),
          Text(
            '한 일, 이야기, 받은 칭찬을 모두 더한 수야. 누르면 자세히 보여.',
            style: lifeText(AppText.label, color: LifeColors.sub),
          ),
        ],
      ),
    );
  }

  Widget _key(Color color, String label) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.xs / 2),
        ),
      ),
      const SizedBox(width: AppGap.xs),
      Text(label, style: lifeText(AppText.label, color: LifeColors.sub)),
    ],
  );

  // ---------------- 날마다 막대 ----------------

  static (int, int) _score(DayView? d) {
    if (d == null || d.rest) return (0, 0);
    // 마음 셋에 넣은 할 일은 한 것만 센다. 안 했다고 비율이 내려가지 않는다.
    final list = d.tasks
        .where((t) => d.done.contains(t.id) || !(HeartPower.of(t.power)?.byStory ?? false))
        .toList();
    return (d.doneIn(list), list.length);
  }

  List<_Column> _week(Map<DateTime, DayView> days, DateTime monday, DateTime today) => [
    for (var i = 0; i < 7; i++)
      if (DateTime(monday.year, monday.month, monday.day + i) case final d)
        (
          label: weekdayNames[i],
          done: _score(days[d]).$1,
          total: _score(days[d]).$2,
          rest: days[d]?.rest ?? false,
          now: d == today,
          date: days[d] == null ? null : d,
        ),
  ];

  List<_Column> _weeks(Map<DateTime, DayView> days, DateTime today) {
    final first = DateTime(today.year, today.month);
    final count = DateTime(today.year, today.month + 1, 0).day;
    final rows = ((first.weekday - 1 + count) / 7).ceil();
    int row(DateTime d) => (first.weekday - 1 + d.day - 1) ~/ 7;
    final done = List.filled(rows, 0), total = List.filled(rows, 0);
    days.forEach((d, v) {
      final (a, b) = _score(v);
      done[row(d)] += a;
      total[row(d)] += b;
    });
    return [
      for (var r = 0; r < rows; r++)
        (
          label: '${r + 1}주',
          done: done[r],
          total: total[r],
          rest: false,
          now: r == row(today),
          date: null,
        ),
    ];
  }

  Widget _column(_Column c) {
    const height = 84.0;
    final ratio = c.total == 0 ? 0.0 : c.done / c.total;
    final percent = '${(ratio * 100).round()}%';
    final text = c.rest
        ? '쉼'
        : c.total == 0
        ? ''
        : percent;
    return Semantics(
      label: c.total == 0 ? '${c.label} ${c.rest ? '쉬는 날' : '기록 없음'}' : '${c.label} $percent',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: c.date == null
            ? null
            : () => showHeartSheet(context, DaySheet(childId: _id, date: c.date!)),
        child: Column(
          children: [
            SizedBox(height: height * (1 - ratio)),
            Text(
              text,
              maxLines: 1,
              softWrap: false,
              style: lifeText(AppText.caption, weight: FontWeight.w700, color: LifeColors.sub),
            ),
            const SizedBox(height: AppGap.xxs),
            Container(
              width: 20,
              height: height * ratio,
              decoration: const BoxDecoration(
                color: LifeColors.lav,
                borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
            Container(height: 1, color: LifeColors.line),
            const SizedBox(height: AppGap.xs),
            Text(
              c.label,
              style: lifeText(
                AppText.label,
                weight: c.now ? FontWeight.w900 : FontWeight.w600,
                color: c.now ? LifeColors.ink : LifeColors.sub,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- 여섯 가지 힘 ----------------

  static int _sum(Map<String, int>? m) => (m ?? const {}).values.fold(0, (a, b) => a + b);

  List<Widget> _powers(PowerTally now, PowerTally past, String name, String pastName) {
    var top = 5; // 한 번만 해도 막대가 꽉 차 보이지 않게
    for (final p in HeartPower.values) {
      top = max(top, max(_sum(now[p]), _sum(past[p])));
    }
    return [
      for (final p in HeartPower.values)
        InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () => showHeartSheet(context, _PowerDetail(p, now[p] ?? const {}, name)),
          child: Semantics(
            label: '${p.label} $name ${_sum(now[p])}번, $pastName ${_sum(past[p])}번',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  PixelIcon(p.icon, size: PixelSize.sm),
                  const SizedBox(width: AppGap.sm),
                  SizedBox(
                    width: MediaQuery.textScalerOf(context).scale(40),
                    child: Text(
                      p.short,
                      maxLines: 1,
                      style: lifeText(AppText.body, weight: FontWeight.w800),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _bar(_sum(now[p]) / top, 10, LifeColors.lav),
                        const SizedBox(height: AppGap.xxs),
                        _bar(_sum(past[p]) / top, 5, _before),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppGap.sm),
                  Text(
                    '${_sum(now[p])}번',
                    style: lifeText(AppText.bodyLg, weight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
  }

  Widget _bar(double ratio, double height, Color color) => SizedBox(
    height: height,
    child: FractionallySizedBox(
      widthFactor: ratio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
        ),
      ),
    ),
  );
}

/// 힘 하나를 무엇으로 썼는지. 많이 한 것부터.
class _PowerDetail extends StatelessWidget {
  const _PowerDetail(this.power, this.items, this.period);
  final HeartPower power;
  final Map<String, int> items;
  final String period;

  @override
  Widget build(BuildContext context) {
    final list = items.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            PixelIcon(power.icon, size: PixelSize.lg),
            const SizedBox(width: AppGap.sm),
            Expanded(
              child: Text(power.title, style: lifeText(AppText.heading, weight: FontWeight.w800)),
            ),
            Text(period, style: lifeText(AppText.body, color: LifeColors.sub)),
          ],
        ),
        const SizedBox(height: AppGap.sm),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              '아직 기록이 없어. 작은 일도 적어 봐!',
              style: lifeText(AppText.bodyLg, color: LifeColors.sub),
            ),
          ),
        for (final e in list)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(e.key, style: lifeText(AppText.bodyLg, weight: FontWeight.w700)),
                ),
                const SizedBox(width: AppGap.sm),
                Text('${e.value}번', style: lifeText(AppText.bodyLg, weight: FontWeight.w900)),
              ],
            ),
          ),
      ],
    );
  }
}
