import 'package:flutter/material.dart';
import '../../data/etf_themes.dart';
import '../../services/etf_market.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../ui_kit.dart';

/// 오르면 빨강 / 내리면 파랑 (한국식).
const investUp = Color(0xFFE0574A);
const investDown = Color(0xFF3B7BD8);

const month = Duration(days: 30);

/// 요즘 흐름과 차트에서 고르는 기간
const etfRanges = <(String, Duration)>[
  ('1주', Duration(days: 7)),
  ('1달', month),
  ('3달', Duration(days: 91)),
  ('1년', Duration(days: 365)),
];

Color moveColor(BuildContext context, num v) =>
    v > 0 ? investUp : (v < 0 ? investDown : Theme.of(context).colorScheme.onSurfaceVariant);

String percentText(double v) => '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)}%';
String signedWon(int v) => '${v > 0 ? '+' : ''}${formatWon(v)}';

/// 동그란 바탕의 그림. 나라는 국기, 산업은 물건.
class EtfBadge extends StatelessWidget {
  const EtfBadge(this.emoji, {super.key, this.size = 40});
  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: BoxShape.circle,
    ),
    child: Text(emoji, style: TextStyle(fontSize: size * 0.5, height: 1.1)),
  );
}

/// 숫자 없이 모양만 보여 주는 작은 선
class Sparkline extends StatelessWidget {
  const Sparkline(this.values, {super.key, required this.color});
  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: const Size(52, 24), painter: _Spark(values, color)),
  );
}

class _Spark extends CustomPainter {
  _Spark(this.values, this.color);
  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce((a, b) => a < b ? a : b);
    final hi = values.reduce((a, b) => a > b ? a : b);
    final span = hi - lo;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = span == 0 ? size.height / 2 : size.height * (1 - (values[i] - lo) / span);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Spark old) => old.values != values || old.color != color;
}

/// 종목 한 줄: 이름, 한 달 모양, 지금 가격과 어제보다 얼마나
class EtfRow extends StatelessWidget {
  const EtfRow({
    super.key,
    required this.theme,
    required this.line,
    this.owned,
    required this.onTap,
  });
  final EtfTheme theme;
  final PriceLine? line;

  /// 가지고 있으면 '0.045주'
  final String? owned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sub = TextStyle(
      fontSize: AppText.label,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final l = line;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            EtfBadge(theme.emoji),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    theme.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: AppText.title, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    owned == null ? theme.etf : '$owned 있어요',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: owned == null
                        ? sub
                        : sub.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                  ),
                ],
              ),
            ),
            if (l != null) ...[
              // 좁은 폰에서 글씨를 키우면 이름이 먼저다. 선은 들어가서 보면 된다.
              if (MediaQuery.sizeOf(context).width >=
                  MediaQuery.textScalerOf(context).scale(310)) ...[
                const SizedBox(width: AppGap.sm),
                Sparkline(l.last(month), color: moveColor(context, l.percent(month))),
              ],
              const SizedBox(width: AppGap.cozy),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatWon(l.price.round()),
                    style: const TextStyle(fontSize: AppText.bodyLg, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    percentText(l.changePercent),
                    style: sub.copyWith(
                      color: moveColor(context, l.change),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ] else
              Text('…', style: sub),
          ],
        ),
      ),
    );
  }
}

/// 안내 한 칸
class MoneyNote extends StatelessWidget {
  const MoneyNote(this.text, {super.key, this.pair});
  final String text;
  final PastelPair? pair;

  @override
  Widget build(BuildContext context) {
    final p = pair ?? appPalette(context).allowance;
    return Container(
      padding: const EdgeInsets.all(AppGap.md),
      decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Text(
        text,
        style: TextStyle(
          color: p.fg,
          fontSize: AppText.body,
          height: 1.45,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
