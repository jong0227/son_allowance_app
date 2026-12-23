import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/app_database.dart';
import '../data/etf_themes.dart';
import '../providers/database_provider.dart';
import '../providers/etf_provider.dart';
import '../providers/market_provider.dart';
import '../services/etf_market.dart';
import '../services/invest_calc.dart';
import '../services/stock_search_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/money/etf_tiles.dart';
import '../widgets/ui_kit.dart';
import 'etf_detail_screen.dart';
import 'etf_flow_screen.dart';
import 'invest_detail_screen.dart';

export '../widgets/money/etf_tiles.dart' show investUp, investDown;

final indexFormat = NumberFormat('#,##0.##');

/// 모의 투자. 저축 포인트로 나라와 산업을 대표하는 진짜 ETF를 진짜 가격에 사 본다.
/// 주식 탭 본문에 그대로 끼워 넣어 쓴다.
class InvestSection extends ConsumerStatefulWidget {
  final Child child;
  const InvestSection({super.key, required this.child});

  @override
  ConsumerState<InvestSection> createState() => _InvestSectionState();
}

class _InvestSectionState extends ConsumerState<InvestSection> {
  EtfKind _kind = EtfKind.country;
  Child get child => widget.child;

  @override
  Widget build(BuildContext context) {
    final prices = ref.watch(etfPricesProvider);
    final lines = prices.valueOrNull?.lines ?? const <String, PriceLine>{};
    final open = ref.watch(openHoldingsProvider(child.id));
    final trades = ref.watch(investTradesProvider(child.id)).valueOrNull ?? const [];
    final sold = trades.where((t) => t.kind == kTradeSell).take(10).toList();
    final owned = {for (final h in open) h.holding.indexKey: h.holding};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          '모의 투자',
          trailing: IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: '가격 새로고침',
            onPressed: () {
              ref.invalidate(etfPricesProvider);
              ref.invalidate(investIndicesProvider);
            },
            icon: const Icon(Icons.refresh, size: 20),
          ),
        ),
        _Total(
          open: open,
          room: investRoom(child, ref.watch(summaryProvider(child.id)).valueOrNull),
          limitPercent: child.investLimitPercent,
        ),
        if (open.isNotEmpty) ...[
          const SectionHeader('내가 가진 것'),
          _card([for (final h in open) _HoldingRow(h, onTap: () => _open(h.holding))]),
        ],
        const SizedBox(height: AppGap.md),
        if (lines.isEmpty)
          prices.isLoading
              ? const Padding(
                  padding: EdgeInsets.all(AppGap.xxl),
                  child: Center(child: CircularProgressIndicator()),
                )
              : MoneyNote('가격을 불러오지 못했어요. 인터넷을 확인하고 새로고침해 주세요.', pair: appPalette(context).expense)
        else ...[
          if (!prices.requireValue.fresh) ...[
            const MoneyNote('인터넷이 안 돼서 전에 받아 둔 값이에요. 지금은 사고팔 수 없어요.'),
            const SizedBox(height: AppGap.md),
          ],
          _FlowCard(
            lines,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => EtfFlowScreen(child: child))),
          ),
          const SizedBox(height: AppGap.md),
          SegmentedButton<EtfKind>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: EtfKind.country, label: Text('나라')),
              ButtonSegment(value: EtfKind.sector, label: Text('산업')),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: AppGap.sm),
          _card([
            for (final t in etfThemes)
              if (t.kind == _kind)
                EtfRow(
                  theme: t,
                  line: lines[t.symbol],
                  owned: owned[t.key]?.amountLabel,
                  onTap: () => openEtf(context, child, t),
                ),
          ]),
        ],
        if (sold.isNotEmpty) ...[
          const SectionHeader('판 기록'),
          for (final t in sold) _SellTradeTile(trade: t, palette: appPalette(context)),
        ],
      ],
    );
  }

  Widget _card(List<Widget> rows) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: Column(children: rows),
  );

  void _open(Holding h) {
    if (etfOfKey(h.indexKey) case final t?) return openEtf(context, child, t);
    final t = StockSearchService.investTargets.where((e) => e.$1 == h.indexKey).firstOrNull;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InvestDetailScreen(
          child: child,
          indexKey: h.indexKey,
          label: h.label,
          symbol: h.symbol,
          note: t?.$4 ?? '',
        ),
      ),
    );
  }
}

/// 내 투자 모두 합쳐서
class _Total extends StatelessWidget {
  const _Total({required this.open, required this.room, required this.limitPercent});
  final List<HoldingNow> open;
  final int room;
  final double limitPercent;

  @override
  Widget build(BuildContext context) {
    final cost = open.fold<int>(0, (s, h) => s + h.holding.costBasis);
    final known = open.every((h) => h.value != null);
    final value = open.fold<int>(0, (s, h) => s + (h.value ?? 0));
    final gain = value - cost;
    final sub = TextStyle(
      fontSize: AppText.body,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppGap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(open.isEmpty ? '아직 산 게 없어요' : '내 투자', style: sub),
            if (open.isEmpty)
              const Text(
                '나라나 산업을 하나 골라 보세요',
                style: TextStyle(fontSize: AppText.heading, fontWeight: FontWeight.w900),
              )
            else ...[
              Text(
                known ? formatWon(value) : '값을 불러오는 중',
                style: const TextStyle(
                  fontSize: AppText.numXl,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
              Text(
                known
                    ? '${signedWon(gain)} (${percentText(cost == 0 ? 0 : gain / cost * 100)}) · 산 값 ${formatWon(cost)}'
                    : '산 값 ${formatWon(cost)}',
                style: sub.copyWith(
                  color: known ? moveColor(context, gain) : null,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
            const Divider(height: AppGap.xl),
            Text('더 넣을 수 있는 돈 ${formatWon(room)}', style: sub),
            Text(
              '저축의 ${formatPercent(limitPercent)}%까지 연습해요. 가격은 진짜, 돈은 저축 포인트예요.',
              style: sub.copyWith(fontSize: AppText.label, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow(this.now, {required this.onTap});
  final HoldingNow now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final h = now.holding;
    final theme = etfOfKey(h.indexKey);
    final gain = now.value == null ? null : now.value! - h.costBasis;
    final sub = TextStyle(
      fontSize: AppText.label,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            EtfBadge(theme?.emoji ?? '🧺'),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    theme?.name ?? etfName(h.label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: AppText.title, fontWeight: FontWeight.w800),
                  ),
                  Text(theme == null ? '${h.amountLabel} · 예전에 산 것' : h.amountLabel, style: sub),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  now.value == null ? '…' : formatWon(now.value!),
                  style: const TextStyle(fontSize: AppText.title, fontWeight: FontWeight.w800),
                ),
                if (gain != null)
                  Text(
                    '${signedWon(gain)} (${percentText(h.costBasis == 0 ? 0 : gain / h.costBasis * 100)})',
                    style: sub.copyWith(
                      color: moveColor(context, gain),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 한 달 동안 많이 오른 셋과 많이 내린 셋
class _FlowCard extends StatelessWidget {
  const _FlowCard(this.lines, {required this.onTap});
  final Map<String, PriceLine> lines;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ranked = rankThemes(lines, month);
    final up = ranked.where((e) => e.$2 > 0).take(3);
    final down = ranked.reversed.where((e) => e.$2 < 0).take(3);
    Widget side(String title, Iterable<(EtfTheme, double)> list) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: AppText.label, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppGap.xs),
          if (list.isEmpty) const Text('없어요', style: TextStyle(fontSize: AppText.body)),
          for (final (t, v) in list)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${t.emoji} ${t.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: AppText.body, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${v.abs().toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: AppText.body,
                      fontWeight: FontWeight.w900,
                      color: moveColor(context, v),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppGap.md),
          child: Column(
            children: [
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      '요즘 흐름 · 한 달 동안',
                      style: TextStyle(fontSize: AppText.titleLg, fontWeight: FontWeight.w900),
                    ),
                  ),
                  Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: AppGap.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  side('▲ 많이 오른 것', up),
                  const SizedBox(width: AppGap.lg),
                  side('▼ 많이 내린 것', down),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 매도 기록 한 줄.
class _SellTradeTile extends StatelessWidget {
  final InvestTrade trade;
  final AppPalette palette;
  const _SellTradeTile({required this.trade, required this.palette});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final etf = isEtfKey(trade.indexKey);
    final gross = tradeAmount(trade.indexKey, trade.shares, trade.pricePerShare, trade.indexValue);
    final name = etf
        ? '${etfOfKey(trade.indexKey)?.name ?? trade.label} ${piecesLabel(trade.shares)}'
        : '${etfName(trade.label)} ${trade.shares}주';
    return Card(
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: Icon(Icons.sell_outlined, color: palette.savings.fg),
        title: Text(
          '$name 팔았어요',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: AppText.body),
        ),
        subtitle: Text(
          '${formatDateShort(trade.tradedAt)} · '
          '1주 ${formatWon(etf ? trade.indexValue.round() : trade.pricePerShare)} · 수수료 ${formatWon(trade.fee)}',
          style: TextStyle(fontSize: AppText.caption, color: theme.colorScheme.onSurfaceVariant),
        ),
        trailing: Text(
          formatWon(gross - trade.fee),
          style: const TextStyle(fontSize: AppText.label, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
