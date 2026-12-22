import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/stickers.dart';
import '../../providers/heart_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

/// 금테 스티커의 바탕(두 번째 바퀴)
const _gold = Color(0xFFFFE9A8);

/// 이야기를 남긴 순간: 새 스티커 [count]번째를 크게 보여 준다.
Future<void> showNewSticker(BuildContext context, int count) {
  final (page, index, gold) = stickerAt(count - 1);
  final sticker = page.stickers[index];
  final done = index == page.stickers.length - 1;
  HapticFeedback.mediumImpact();
  return showCheer(
    context,
    picture: Container(
      padding: const EdgeInsets.all(AppGap.md),
      decoration: BoxDecoration(
        color: gold ? _gold : LifeColors.heartBgTop,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: StickerArt(sticker.id, size: 112),
    ),
    small: done
        ? '${page.title} 다 모았어!'
        : gold
        ? '금빛 스티커가 왔어!'
        : '새 스티커가 왔어!',
    big: sticker.name,
    extra: Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppGap.xs,
          runSpacing: AppGap.xs,
          children: [
            for (final (i, s) in page.stickers.indexed)
              StickerArt(s.id, size: PixelSize.lg, locked: i > index && !gold),
          ],
        ),
        const SizedBox(height: AppGap.sm),
        Text(
          '${page.title} ${index + 1} / ${page.stickers.length}',
          style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
        ),
      ],
    ),
  );
}

/// '이야기' 탭의 도감 입구: 최근 스티커와 다음에 올 스티커의 그림자
class StickerCard extends ConsumerWidget {
  const StickerCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(stickerCountProvider(childId));
    final from = count > 4 ? count - 4 : 0;
    return LifeCard(
      onTap: () => openHeartPage(context, StickerPage(childId: childId)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            '스티커 도감',
            trailing: Row(
              children: [
                Text(
                  '$count개 모았어',
                  style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
                ),
                const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
              ],
            ),
          ),
          const SizedBox(height: AppGap.sm),
          Row(
            children: [
              for (var i = from; i < from + 5; i++)
                Expanded(
                  child: i <= count && i < stickerMax
                      ? Center(child: StickerArt(stickerIdAt(i), size: 40, locked: i == count))
                      : const SizedBox.shrink(),
                ),
            ],
          ),
          const SizedBox(height: AppGap.sm),
          Text(
            count >= stickerMax ? '도감을 모두 채웠어. 정말 대단해!' : '이야기를 남기면 다음 스티커가 열려',
            textAlign: TextAlign.center,
            style: lifeText(AppText.label, color: LifeColors.sub),
          ),
        ],
      ),
    );
  }
}

/// 스티커 도감. 판마다 열두 장. 못 모은 것은 그림자로 보인다.
class StickerPage extends ConsumerWidget {
  const StickerPage({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(stickerCountProvider(childId));
    final left = ref.watch(stickersLeftTodayProvider(childId));
    return Theme(
      data: heartTheme,
      child: Container(
        decoration: const BoxDecoration(gradient: LifeColors.heartBackground),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('스티커 도감'),
            backgroundColor: Colors.transparent,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
          ),
          body: SafeArea(
            child: HeartBody(
              children: [
                Text(
                  left == 0 ? '오늘 스티커는 다 모았어. 내일 또 만나자!' : '이야기 하나에 스티커 하나! 오늘 $left개 더 모을 수 있어.',
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                ),
                for (final (p, page) in stickerPages.indexed) _page(page, count, p * 12),
                Text(
                  count < stickerCountOnce ? '도감을 다 채우면 금빛 스티커가 시작돼.' : '이제 금빛 스티커를 모으는 중이야.',
                  textAlign: TextAlign.center,
                  style: lifeText(AppText.body, color: LifeColors.sub),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(StickerSet page, int count, int first) {
    final n = page.stickers.length;
    final have = (count - first).clamp(0, n);
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            page.title,
            trailing: Text(
              have == n ? '완성!' : '$have / $n',
              style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
            ),
          ),
          const SizedBox(height: AppGap.cozy),
          for (var r = 0; r < n; r += 4) ...[
            if (r > 0) const SizedBox(height: AppGap.sm),
            Row(
              children: [
                for (var i = r; i < r + 4; i++) ...[
                  if (i > r) const SizedBox(width: AppGap.sm),
                  Expanded(
                    child: _cell(
                      page.stickers[i],
                      open: i < have,
                      gold: first + i < count - stickerCountOnce,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _cell(Sticker s, {required bool open, required bool gold}) => Semantics(
    label: open ? s.name : '아직 못 만난 스티커',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: gold
            ? _gold
            : open
            ? LifeColors.heartBgTop
            : LifeColors.fog,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          StickerArt(s.id, size: 48, locked: !open),
          const SizedBox(height: AppGap.xs),
          Text(
            open ? s.name : '?',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: lifeText(
              AppText.label,
              weight: FontWeight.w700,
              color: open ? LifeColors.ink : LifeColors.sub,
            ),
          ),
        ],
      ),
    ),
  );
}
