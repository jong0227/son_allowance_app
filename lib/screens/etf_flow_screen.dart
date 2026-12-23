import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../data/etf_themes.dart';
import '../providers/etf_provider.dart';
import '../services/etf_market.dart';
import '../theme/app_theme.dart';
import '../widgets/money/etf_tiles.dart';
import 'etf_detail_screen.dart';

/// 많이 오른 것부터 줄 세운 목록
List<(EtfTheme, double)> rankThemes(Map<String, PriceLine> lines, Duration span, {EtfKind? kind}) =>
    [
      for (final t in etfThemes)
        if ((kind == null || t.kind == kind) && lines[t.symbol] != null)
          (t, lines[t.symbol]!.percent(span)),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

/// 요즘 흐름: 어떤 나라와 산업이 오르고 내렸는지
class EtfFlowScreen extends ConsumerStatefulWidget {
  const EtfFlowScreen({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<EtfFlowScreen> createState() => _EtfFlowScreenState();
}

class _EtfFlowScreenState extends ConsumerState<EtfFlowScreen> {
  int _range = 1;
  EtfKind? _kind;

  @override
  Widget build(BuildContext context) {
    final lines = ref.watch(etfPricesProvider).valueOrNull?.lines ?? const {};
    final ranked = rankThemes(lines, etfRanges[_range].$2, kind: _kind);
    final top = ranked.fold<double>(1, (m, e) => e.$2.abs() > m ? e.$2.abs() : m);
    return MoneySurface(
      child: Scaffold(
        appBar: AppBar(title: const Text('요즘 흐름')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final (i, r) in etfRanges.indexed) ButtonSegment(value: i, label: Text(r.$1)),
              ],
              selected: {_range},
              onSelectionChanged: (s) => setState(() => _range = s.first),
            ),
            const SizedBox(height: AppGap.sm),
            Row(
              children: [
                for (final (k, label) in const [
                  (null, '모두'),
                  (EtfKind.country, '나라'),
                  (EtfKind.sector, '산업'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: AppGap.sm),
                    child: ChoiceChip(
                      label: Text(label),
                      showCheckmark: false,
                      selected: _kind == k,
                      onSelected: (_) => setState(() => _kind = k),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppGap.sm),
            if (ranked.length < 2)
              const MoneyNote('값을 불러오지 못했어요. 인터넷을 확인하고 다시 열어 주세요.')
            else ...[
              _Story(ranked.first, best: true),
              const SizedBox(height: AppGap.sm),
              _Story(ranked.last, best: false),
              const SizedBox(height: AppGap.md),
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final (t, v) in ranked)
                      InkWell(
                        onTap: () => openEtf(context, widget.child, t),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                child: Text(
                                  t.emoji,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  style: const TextStyle(fontSize: AppText.numSm),
                                ),
                              ),
                              const SizedBox(width: AppGap.sm),
                              SizedBox(
                                width: MediaQuery.textScalerOf(context).scale(100),
                                child: Text(
                                  t.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: AppText.bodyLg,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Expanded(child: _Bar(v / top)),
                              SizedBox(
                                width: MediaQuery.textScalerOf(context).scale(62),
                                child: Text(
                                  percentText(v),
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontSize: AppText.bodyLg,
                                    fontWeight: FontWeight.w800,
                                    color: moveColor(context, v),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppGap.md),
              const MoneyNote(
                '지금까지 올랐다고 앞으로도 오르는 건 아니에요. '
                '왜 올랐는지 뉴스를 보고 생각해 보는 게 진짜 공부예요.',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 가장 많이 오른 것과 내린 것을 까닭과 함께
class _Story extends StatelessWidget {
  const _Story(this.entry, {required this.best});
  final (EtfTheme, double) entry;
  final bool best;

  @override
  Widget build(BuildContext context) {
    final (t, v) = entry;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppGap.md),
        child: Row(
          children: [
            EtfBadge(t.emoji, size: 44),
            const SizedBox(width: AppGap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: best ? '맨 위 ' : '맨 아래 '),
                        TextSpan(text: '${t.name} '),
                        TextSpan(
                          text: percentText(v),
                          style: TextStyle(color: moveColor(context, v)),
                        ),
                      ],
                    ),
                    style: const TextStyle(fontSize: AppText.titleLg, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: AppGap.xxs),
                  Text(
                    v >= 0 ? '${t.up} 오르기 쉬워요.' : '${t.down} 내리기 쉬워요.',
                    style: const TextStyle(
                      fontSize: AppText.body,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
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
}

/// 가운데 선에서 오른쪽은 오름, 왼쪽은 내림
class _Bar extends StatelessWidget {
  const _Bar(this.part);
  final double part;

  @override
  Widget build(BuildContext context) {
    Widget half(bool up) => Expanded(
      child: Align(
        alignment: up ? Alignment.centerLeft : Alignment.centerRight,
        child: FractionallySizedBox(
          widthFactor: (up == part > 0) ? part.abs().clamp(0.0, 1.0) : 0,
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              color: up ? investUp : investDown,
              borderRadius: BorderRadius.horizontal(
                left: Radius.circular(up ? 0 : AppRadius.xs),
                right: Radius.circular(up ? AppRadius.xs : 0),
              ),
            ),
          ),
        ),
      ),
    );
    return Row(
      children: [
        half(false),
        Container(width: 1, height: 20, color: Theme.of(context).colorScheme.outlineVariant),
        half(true),
      ],
    );
  }
}
