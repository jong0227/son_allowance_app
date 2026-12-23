import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/market_provider.dart';
import '../services/stock_search_service.dart';
import '../theme/app_theme.dart';

/// 오르면 빨강/내리면 파랑 (한국식). 라이트·다크 모두 읽히는 중간 톤.
const _upColor = Color(0xFFE0574A);
const _downColor = Color(0xFF3B7BD8);

final _indexFormat = NumberFormat('#,##0.##');

/// 홈 상단 + 주식이체 탭에 쓰는 "오늘의 지수" 스트립(코스피/코스닥/나스닥).
class MarketIndexStrip extends ConsumerWidget {
  /// 바로 위 카드와 붙여 보이도록 위쪽 마진을 없앤다(홈의 등급 카드 아래).
  final bool tightTop;
  const MarketIndexStrip({super.key, this.tightTop = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(marketIndicesProvider);
    final theme = Theme.of(context);
    final border = theme.dividerColor;
    final textSecondary = theme.colorScheme.onSurfaceVariant;

    return Card(
      margin: tightTop ? const EdgeInsets.only(bottom: 5) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.trending_up, size: 17, color: textSecondary),
                const SizedBox(width: AppGap.snug),
                Text(
                  '오늘의 지수',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: AppGap.snug),
                // 등락률이 "하루치"임을 분명히 (1개월 등과 헷갈리지 않게)
                Text(
                  '어제 대비',
                  style: TextStyle(
                    fontSize: AppText.caption,
                    color: textSecondary,
                  ),
                ),

                Text(
                  DateFormat('M월 d일').format(DateTime.now()),
                  style: TextStyle(
                    fontSize: AppText.caption,
                    color: textSecondary,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 18,
                  color: textSecondary,
                  tooltip: '새로고침',
                  onPressed: () => ref.invalidate(marketIndicesProvider),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: AppGap.xs),
            async.when(
              loading: () => const SizedBox(
                height: 44,
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              error: (_, __) =>
                  _message('지수를 불러오지 못했어요. 새로고침을 눌러보세요.', textSecondary),
              data: (indices) {
                if (indices.isEmpty) {
                  return _message(
                    '지수를 불러오지 못했어요. 잠시 후 새로고침해 주세요.',
                    textSecondary,
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    children: [
                      for (var i = 0; i < indices.length; i++) ...[
                        if (i > 0)
                          VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: border,
                          ),
                        Expanded(child: _IndexCell(index: indices[i])),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(String text, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
    child: Text(
      text,
      style: TextStyle(fontSize: AppText.label, color: color),
    ),
  );
}

class _IndexCell extends StatelessWidget {
  final MarketIndex index;
  const _IndexCell({required this.index});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = index.isUp
        ? _upColor
        : index.isDown
        ? _downColor
        : theme.colorScheme.onSurfaceVariant;
    final arrow = index.isUp
        ? '▲'
        : index.isDown
        ? '▼'
        : '–';
    final sign = index.change > 0 ? '+' : '';
    // 칸마다 숫자 길이가 달라(2,845 vs 18,502) FittedBox 축소율이 달라지면
    // 줄 높이가 어긋나 글자가 아래로 밀린 것처럼 보인다. 줄 높이를 고정해 맞춘다.
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // height: 1.0 이 없으면 폰트 기본 줄높이가 고정 높이를 넘어 겹쳐 보인다.
        SizedBox(
          height: 16,
          child: Center(
            child: Text(
              index.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppText.caption,
                height: 1.0,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppGap.xs),
        SizedBox(
          height: 18,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _indexFormat.format(index.value),
                maxLines: 1,
                style: const TextStyle(
                  fontSize: AppText.title,
                  height: 1.0,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppGap.xs),
        SizedBox(
          height: 14,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$arrow $sign${index.changePercent.toStringAsFixed(2)}%',
                maxLines: 1,
                style: TextStyle(
                  fontSize: AppText.caption,
                  height: 1.0,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
