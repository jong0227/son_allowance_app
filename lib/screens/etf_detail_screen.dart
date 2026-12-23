import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/app_database.dart';
import '../data/etf_themes.dart';
import '../providers/database_provider.dart';
import '../providers/etf_provider.dart';
import '../providers/settings_provider.dart';
import '../services/etf_market.dart';
import '../services/invest_calc.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/money/etf_tiles.dart';
import '../widgets/ui_kit.dart';

void openEtf(BuildContext context, Child child, EtfTheme theme) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => EtfDetailScreen(child: child, theme: theme),
  ),
);

/// 지금 더 넣을 수 있는 돈. 한도는 부모가 정한 총 저축의 몇 %다.
int investRoom(Child child, Map<String, int>? summary) {
  final balance = summary?['balance'] ?? 0;
  final invested = summary?['invested'] ?? 0;
  final cap = ((balance + invested) * child.investLimitPercent / 100).floor();
  return (cap - invested).clamp(0, balance < 0 ? 0 : balance);
}

/// 증권사 앱의 종목 화면처럼: 가격 → 그래프 → 내 것 → 왜 움직일까 → 뉴스 → 회사
class EtfDetailScreen extends ConsumerStatefulWidget {
  const EtfDetailScreen({super.key, required this.child, required this.theme});
  final Child child;
  final EtfTheme theme;

  @override
  ConsumerState<EtfDetailScreen> createState() => _EtfDetailScreenState();
}

class _EtfDetailScreenState extends ConsumerState<EtfDetailScreen> {
  int _range = 1;

  /// 창도 용돈 화면의 색을 쓰도록, MoneySurface 안쪽의 context를 잡아 둔다.
  final _inside = GlobalKey();
  EtfTheme get _t => widget.theme;

  @override
  void initState() {
    super.initState();
    // 오래된 가격으로 사고팔지 않게, 3분이 지났으면 다시 받는다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final p = ref.read(etfPricesProvider).valueOrNull;
      if (p == null || !p.fresh || DateTime.now().difference(p.at).inMinutes >= 3) {
        ref.invalidate(etfPricesProvider);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prices = ref.watch(etfPricesProvider);
    final line = prices.valueOrNull?.lines[_t.symbol];
    final fresh = prices.valueOrNull?.fresh ?? false;
    final mine = ref
        .watch(openHoldingsProvider(widget.child.id))
        .where((h) => h.holding.indexKey == _t.key)
        .firstOrNull;
    final room = investRoom(widget.child, ref.watch(summaryProvider(widget.child.id)).valueOrNull);
    final canBuy = line != null && fresh && piecesFor(room, line.price) > 0;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return MoneySurface(
      child: Scaffold(
        key: _inside,
        appBar: AppBar(title: Text('${_t.emoji} ${_t.name}')),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                if (mine != null) ...[
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: investDown,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: line == null || !fresh ? null : () => _sell(mine.holding, line),
                      child: const Text('팔기'),
                    ),
                  ),
                  const SizedBox(width: AppGap.sm),
                ],
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: investUp,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: canBuy ? () => _buy(line, room) : null,
                    child: Text(line != null && fresh && !canBuy ? '더 넣을 수 있는 돈이 없어요' : '사기'),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text(
              '${_t.etf} · ${_t.code}',
              style: TextStyle(fontSize: AppText.body, fontWeight: FontWeight.w700, color: muted),
            ),
            if (line == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppGap.xl),
                child: prices.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : const MoneyNote('가격을 불러오지 못했어요. 인터넷을 확인하고 다시 열어 주세요.'),
              )
            else ...[
              Text(
                formatWon(line.price.round()),
                style: const TextStyle(
                  fontSize: AppText.numHero,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                  height: 1.25,
                ),
              ),
              Text(
                '어제보다 ${signedWon(line.change.round())} (${percentText(line.changePercent)})',
                style: TextStyle(
                  fontSize: AppText.title,
                  fontWeight: FontWeight.w800,
                  color: moveColor(context, line.change),
                ),
              ),
              const SizedBox(height: AppGap.xs),
              Text(
                _marketLine(line, fresh),
                style: TextStyle(
                  fontSize: AppText.label,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
              const SizedBox(height: AppGap.md),
              _Chart(line.points(etfRanges[_range].$2), mine?.holding.avgPrice),
              const SizedBox(height: AppGap.sm),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (final (i, r) in etfRanges.indexed)
                    ButtonSegment(value: i, label: Text(r.$1)),
                ],
                selected: {_range},
                onSelectionChanged: (s) => setState(() => _range = s.first),
              ),
              const SizedBox(height: AppGap.sm),
              _whatIf(line),
            ],
            if (mine != null) ...[const SectionHeader('내가 가진 것'), _mine(mine)],
            const SectionHeader('왜 움직일까?'),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(AppGap.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _t.what,
                      style: const TextStyle(
                        fontSize: AppText.bodyLg,
                        height: 1.45,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppGap.cozy),
                    _why('▲ 오르기 쉬워요', _t.up, investUp),
                    const SizedBox(height: AppGap.sm),
                    _why('▼ 내리기 쉬워요', _t.down, investDown),
                  ],
                ),
              ),
            ),
            const SectionHeader('이번 주 뉴스'),
            _news(),
            if (_t.companies.isNotEmpty) ...[const SectionHeader('눈여겨볼 회사'), _companies()],
            const SizedBox(height: AppGap.lg),
            const MoneyNote(
              'ETF는 여러 회사를 한 바구니에 담은 거예요. 한 회사가 내려도 다른 회사가 버텨 줘서 '
              '한 회사만 사는 것보다 덜 흔들려요.\n'
              '진짜 가격으로 하는 연습이고, 무엇을 사라는 뜻이 아니에요.',
            ),
          ],
        ),
      ),
    );
  }

  String _marketLine(PriceLine line, bool fresh) {
    if (!fresh) return '인터넷이 안 돼서 전에 받아 둔 값이에요. 지금은 사고팔 수 없어요.';
    if (krxOpen(DateTime.now(), lastTrade: line.time)) return '시장이 열려 있어요. 오후 3시 30분에 닫혀요.';
    return '시장이 닫혔어요. 마지막 가격(${line.time.month}월 ${line.time.day}일)으로 연습해요.';
  }

  Widget _whatIf(PriceLine line) {
    final (label, span) = etfRanges[_range];
    final p = line.percent(span);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$label 전에 10,000원을 넣었다면 지금 '),
          TextSpan(
            text: formatWon((10000 * (1 + p / 100)).round()),
            style: TextStyle(color: moveColor(context, p), fontWeight: FontWeight.w900),
          ),
          TextSpan(text: ' (${percentText(p)})'),
        ],
      ),
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: AppText.body, fontWeight: FontWeight.w700),
    );
  }

  String? _reason() {
    final reasons = ref.watch(buyReasonsProvider(widget.child.id));
    final trades = ref.watch(investTradesProvider(widget.child.id)).valueOrNull ?? const [];
    final buys = trades.where((t) => t.indexKey == _t.key && t.kind == kTradeBuy).toList()
      ..sort((a, b) => b.tradedAt.compareTo(a.tradedAt));
    return buys.isEmpty ? null : reasons[buys.first.id];
  }

  Widget _mine(HoldingNow now) {
    final h = now.holding;
    final gain = now.value == null ? null : now.value! - h.costBasis;
    final reason = _reason();
    Widget row(String a, String b, [Color? color]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              a,
              style: TextStyle(
                fontSize: AppText.body,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            b,
            style: TextStyle(fontSize: AppText.bodyLg, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppGap.md),
        child: Column(
          children: [
            row('지금 값', now.value == null ? '…' : formatWon(now.value!)),
            row(
              '번 돈·잃은 돈',
              gain == null
                  ? '…'
                  : '${signedWon(gain)} (${percentText(h.costBasis == 0 ? 0 : gain / h.costBasis * 100)})',
              gain == null ? null : moveColor(context, gain),
            ),
            row('산 값', formatWon(h.costBasis)),
            row('가진 양', h.amountLabel),
            row('1주를 평균 얼마에', formatWon(h.avgPrice)),
            if (reason != null) row('살 때 생각', reason),
          ],
        ),
      ),
    );
  }

  Widget _why(String title, String text, Color color) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 92,
        child: Text(
          title,
          style: TextStyle(fontSize: AppText.body, fontWeight: FontWeight.w800, color: color),
        ),
      ),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: AppText.body, height: 1.4, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );

  Widget _news() => ref
      .watch(etfNewsProvider(_t.id))
      .when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppGap.lg),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (_, __) => const MoneyNote('뉴스를 불러오지 못했어요.'),
        data: (list) => list.isEmpty
            ? const MoneyNote('이번 주에는 보여 줄 뉴스가 없어요.')
            : Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // 같은 낱말은 처음 나올 때만 풀어 준다.
                    for (final (i, n) in list.indexed)
                      _newsRow(
                        n,
                        explain: !list
                            .take(i)
                            .any((o) => wordIn(o.title)?.word == wordIn(n.title)?.word),
                      ),
                  ],
                ),
              ),
      );

  Widget _newsRow(EtfNews n, {required bool explain}) {
    final word = explain ? wordIn(n.title) : null;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => launchUrl(Uri.parse(n.link), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              n.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: AppText.bodyLg,
                height: 1.4,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${n.source} · ${n.at.month}월 ${n.at.day}일',
              style: TextStyle(
                fontSize: AppText.label,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (word != null) ...[
              const SizedBox(height: AppGap.snug),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${word.word}  ',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      TextSpan(text: word.easy),
                    ],
                  ),
                  style: const TextStyle(
                    fontSize: AppText.body,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _companies() {
    final now = ref.watch(etfCompaniesProvider(_t.id)).valueOrNull ?? const {};
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          children: [
            for (final c in _t.companies)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.name,
                            style: const TextStyle(
                              fontSize: AppText.bodyLg,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            c.what,
                            style: TextStyle(
                              fontSize: AppText.body,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (now[c.symbol] case final l?) ...[
                      const SizedBox(width: AppGap.sm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            percentText(l.changePercent),
                            style: TextStyle(
                              fontSize: AppText.bodyLg,
                              fontWeight: FontWeight.w800,
                              color: moveColor(context, l.change),
                            ),
                          ),
                          Text(
                            '1달 ${percentText(l.percent(month))}',
                            style: TextStyle(
                              fontSize: AppText.label,
                              fontWeight: FontWeight.w700,
                              color: moveColor(context, l.percent(month)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _buy(PriceLine line, int room) => _sheet(
    _TradeSheet(
      title: '${_t.name} 사기',
      limit: room,
      limitLabel: '넣을 수 있는 돈',
      quick: [
        for (final v in const [500, 1000, 3000])
          if (v < room) (formatWon(v), v),
      ],
      reasons: buyReasons,
      preview: (won) {
        final pieces = piecesFor(won, line.price);
        final amount = tradeAmount(_t.key, pieces, 0, line.price);
        return pieces == 0
            ? null
            : [
                ('사는 양', piecesLabel(pieces)),
                ('ETF 값', formatWon(amount)),
                ('수수료 (0.015%, 1원부터)', formatWon(etfFeeOf(amount))),
                ('낼 돈', formatWon(amount + etfFeeOf(amount))),
              ];
      },
      note: '값이 내리면 넣은 돈보다 줄어들 수 있어요.',
      action: '사기',
      color: investUp,
      onDone: (won, reason) async {
        final pieces = piecesFor(won, line.price);
        final err = await ref
            .read(databaseProvider)
            .buySharesInvest(
              child: widget.child,
              indexKey: _t.key,
              label: _t.etf,
              symbol: _t.symbol,
              shares: pieces,
              indexValue: line.price,
              reason: reason,
              by: ref.read(settingsProvider).deviceOwner ?? '',
            );
        return err ?? '${_t.name} ${piecesLabel(pieces)}를 샀어요!';
      },
    ),
  );

  Future<void> _sell(Holding h, PriceLine line) {
    final all = h.valueAt(line.price);
    final reason = _reason();
    int pieces(int won) =>
        won >= all ? h.shares : (won * kPieces / line.price).round().clamp(1, h.shares);
    SellQuote quote(int won) =>
        quoteSell(holding: h, sellShares: pieces(won), pricePerShare: 0, indexValue: line.price);
    return _sheet(
      _TradeSheet(
        title: '${_t.name} 팔기',
        limit: all,
        limitLabel: '가진 것',
        quick: [('절반', all ~/ 2)],
        preview: (won) {
          final q = quote(won);
          return [
            ('파는 양', piecesLabel(q.shares)),
            ('수수료 (0.015%, 1원부터)', formatWon(q.fee)),
            ('받을 돈', formatWon(q.netProceeds)),
            (q.realizedProfit < 0 ? '잃은 돈' : '번 돈', signedWon(q.realizedProfit)),
          ];
        },
        note: reason == null ? '팔면 돈이 저축으로 돌아와요.' : '살 때 생각은 ‘$reason’였어요. 생각대로 됐나요?',
        action: '팔기',
        color: investDown,
        onDone: (won, _) async {
          final got = await ref
              .read(databaseProvider)
              .sellSharesInvest(
                child: widget.child,
                holding: h,
                shares: pieces(won),
                indexValue: line.price,
                editedBy: ref.read(settingsProvider).deviceOwner ?? '',
              );
          return got == null ? '팔지 못했어요. 다시 해 볼까요?' : '${formatWon(got)}이 저축으로 돌아왔어요.';
        },
      ),
    );
  }

  Future<void> _sheet(Widget sheet) async {
    final message = await showModalBottomSheet<String>(
      context: _inside.currentContext ?? context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => sheet,
    );
    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

/// 손가락을 대면 그날 값이 나온다. 점선은 내가 산 평균 값.
class _Chart extends StatelessWidget {
  const _Chart(this.points, this.avg);
  final List<(DateTime, double)> points;
  final int? avg;

  @override
  Widget build(BuildContext context) {
    final values = [for (final p in points) p.$2];
    final lo = values.reduce((a, b) => a < b ? a : b);
    final hi = values.reduce((a, b) => a > b ? a : b);
    final color = values.last >= values.first ? investUp : investDown;
    final scheme = Theme.of(context).colorScheme;
    final pad = hi == lo ? hi * 0.05 : (hi - lo) * 0.12;
    // 산 값이 그래프에서 너무 멀면 선이 납작해지므로 그리지 않는다.
    final mine = avg != null && avg! > lo - pad * 4 && avg! < hi + pad * 4 ? avg!.toDouble() : null;
    final small = TextStyle(
      fontSize: AppText.label,
      fontWeight: FontWeight.w700,
      color: scheme.onSurfaceVariant,
    );
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              minY: [lo, if (mine != null) mine].reduce((a, b) => a < b ? a : b) - pad,
              maxY: [hi, if (mine != null) mine].reduce((a, b) => a > b ? a : b) + pad,
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  if (mine != null)
                    HorizontalLine(
                      y: mine,
                      color: scheme.onSurfaceVariant,
                      strokeWidth: 1.5,
                      dashArray: const [5, 5],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topLeft,
                        style: small,
                        labelResolver: (_) => '내가 산 값',
                      ),
                    ),
                ],
              ),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipColor: (_) => scheme.onSurface,
                  getTooltipItems: (spots) => [
                    for (final s in spots)
                      LineTooltipItem(
                        '${points[s.spotIndex].$1.month}월 ${points[s.spotIndex].$1.day}일\n'
                        '${formatWon(s.y.round())}',
                        TextStyle(
                          color: scheme.surface,
                          fontSize: AppText.body,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [for (final (i, v) in values.indexed) FlSpot(i.toDouble(), v)],
                  color: color,
                  barWidth: 2.5,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.12)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppGap.xs),
        Row(
          children: [
            Expanded(child: Text('가장 쌀 때 ${formatWon(lo.round())}', style: small)),
            Text('가장 비쌀 때 ${formatWon(hi.round())}', style: small),
          ],
        ),
      ],
    );
  }
}

/// 얼마치 사고팔지 정하는 창
class _TradeSheet extends StatefulWidget {
  const _TradeSheet({
    required this.title,
    required this.limit,
    required this.limitLabel,
    required this.quick,
    required this.preview,
    required this.note,
    required this.action,
    required this.color,
    required this.onDone,
    this.reasons = const [],
  });
  final String title;
  final int limit;
  final String limitLabel;
  final List<(String, int)> quick;
  final List<String> reasons;
  final List<(String, String)>? Function(int won) preview;
  final String note;
  final String action;
  final Color color;
  final Future<String> Function(int won, String? reason) onDone;

  @override
  State<_TradeSheet> createState() => _TradeSheetState();
}

class _TradeSheetState extends State<_TradeSheet> {
  final _won = TextEditingController();
  String? _reason;
  bool _busy = false;

  @override
  void dispose() {
    _won.dispose();
    super.dispose();
  }

  void _set(int v) => setState(() => _won.text = '$v');

  @override
  Widget build(BuildContext context) {
    final won = int.tryParse(_won.text) ?? 0;
    final over = won > widget.limit;
    final rows = won <= 0 || over ? null : widget.preview(won);
    final needReason = widget.reasons.isNotEmpty && _reason == null;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    const strong = TextStyle(fontSize: AppText.title, fontWeight: FontWeight.w800);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: AppText.numSm, fontWeight: FontWeight.w900),
          ),
          Text(
            '${widget.limitLabel} ${formatWon(widget.limit)}',
            style: TextStyle(fontSize: AppText.body, fontWeight: FontWeight.w700, color: muted),
          ),
          const SizedBox(height: AppGap.md),
          TextField(
            controller: _won,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(8),
            ],
            style: const TextStyle(fontSize: AppText.numLg, fontWeight: FontWeight.w900),
            decoration: InputDecoration(
              hintText: '얼마치?',
              suffixText: '원',
              errorText: over ? '${formatWon(widget.limit)}까지 할 수 있어요.' : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppGap.sm),
          Wrap(
            spacing: AppGap.sm,
            children: [
              for (final (label, v) in widget.quick)
                if (v > 0) ActionChip(label: Text(label), onPressed: () => _set(v)),
              ActionChip(label: const Text('전부'), onPressed: () => _set(widget.limit)),
            ],
          ),
          if (widget.reasons.isNotEmpty) ...[
            const SizedBox(height: AppGap.md),
            const Text('왜 사고 싶어요?', style: strong),
            const SizedBox(height: AppGap.xs),
            Wrap(
              spacing: AppGap.sm,
              children: [
                for (final r in widget.reasons)
                  ChoiceChip(
                    label: Text(r),
                    showCheckmark: false,
                    selected: _reason == r,
                    onSelected: (_) => setState(() => _reason = r),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppGap.md),
          if (rows != null)
            for (final (i, (a, b)) in rows.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        a,
                        style: TextStyle(
                          fontSize: AppText.body,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                    ),
                    Text(
                      b,
                      style: i == rows.length - 1
                          ? strong
                          : strong.copyWith(fontSize: AppText.bodyLg),
                    ),
                  ],
                ),
              )
          else if (won > 0 && !over)
            Text('너무 조금이에요. 조금 더 넣어 볼까요?', style: TextStyle(color: muted)),
          const SizedBox(height: AppGap.sm),
          Text(
            widget.note,
            style: TextStyle(fontSize: AppText.body, fontWeight: FontWeight.w600, color: muted),
          ),
          const SizedBox(height: AppGap.md),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: widget.color,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 48),
            ),
            onPressed: rows == null || needReason || _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    final message = await widget.onDone(won, _reason);
                    if (context.mounted) Navigator.of(context).pop(message);
                  },
            child: Text(rows != null && needReason ? '왜 사고 싶은지 골라 주세요' : widget.action),
          ),
        ],
      ),
    );
  }
}
