import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/stickers.dart';
import '../../practice.dart';
import '../../providers/heart_provider.dart';
import '../../services/gallery.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/life_art.dart';
import '../../widgets/tier_widgets.dart';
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
        if (stickerFacts[sticker.id] case final fact?) ...[
          Text(
            fact,
            textAlign: TextAlign.center,
            style: lifeText(AppText.body, height: 1.5),
          ),
          const SizedBox(height: AppGap.sm),
        ],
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

/// 용돈 모드의 저축 등급 그림. [locked]면 그림자만 보인다.
class TierArt extends StatelessWidget {
  const TierArt(this.tier, {super.key, required this.size, this.locked = false});
  final Tier tier;
  final double size;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final icon = SizedBox.square(
      dimension: size,
      // TierIcon은 받은 크기의 1.15배로 그린다.
      child: FittedBox(
        child: TierIcon(tier: tier, size: size / 1.15),
      ),
    );
    if (!locked) return icon;
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(Color(0xFFCFD1DE), BlendMode.srcIn),
      child: icon,
    );
  }
}

/// 새로 열린 등급 스티커 축하. 여러 장이면 가장 높은 것을 크게 보여 준다.
Future<void> showNewTier(BuildContext context, TierStickers s, int fresh) {
  final tier = s.tiers[s.have - 1];
  HapticFeedback.mediumImpact();
  return showCheer(
    context,
    picture: Container(
      padding: const EdgeInsets.all(AppGap.md),
      decoration: BoxDecoration(
        color: LifeColors.warm,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: TierArt(tier, size: 112),
    ),
    small: fresh == 1 ? '등급 스티커가 왔어!' : '등급 스티커 $fresh장이 왔어!',
    big: tier.title,
    extra: Text(
      '저축 등급 ${s.have} / ${s.tiers.length}',
      style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
    ),
  );
}

/// 30000 → '3만 점', 35000 → '3.5만 점'
String tierPoints(int n) {
  if (n < 10000) return '$n점';
  final man = n / 10000;
  return '${man == man.roundToDouble() ? man.toInt() : man.toStringAsFixed(1)}만 점';
}

/// '이야기' 탭의 도감 입구: 최근 스티커와 다음에 올 스티커의 그림자
class StickerCard extends ConsumerWidget {
  const StickerCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(stickerCountProvider(childId));
    final from = count > 4 ? count - 4 : 0;
    final tiers = ref.watch(tierStickersProvider(childId));
    final int fresh = tiers == null ? 0 : tiers.have - ref.watch(cheeredTiersProvider(childId));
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
          if (tiers != null && tiers.have > 0) ...[
            const Divider(height: 20, color: LifeColors.line),
            Row(
              children: [
                TierArt(tiers.tiers[tiers.have - 1], size: PixelSize.lg),
                const SizedBox(width: AppGap.sm),
                Expanded(
                  child: Text(
                    fresh > 0 ? '새 등급 스티커가 왔어! 눌러 봐' : '저축 등급 스티커',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: lifeText(
                      AppText.body,
                      weight: FontWeight.w800,
                      color: fresh > 0 ? warmInk : LifeColors.ink,
                    ),
                  ),
                ),
                Text(
                  '${tiers.have} / ${tiers.tiers.length}',
                  style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 스티커 도감. 판마다 열두 장. 못 모은 것은 그림자로 보인다.
/// 맨 아래는 용돈을 모아 여는 저축 등급 판이다.
class StickerPage extends ConsumerStatefulWidget {
  const StickerPage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<StickerPage> createState() => _StickerPageState();
}

class _StickerPageState extends ConsumerState<StickerPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cheerTiers());
  }

  /// 지난번에 본 뒤로 새로 열린 등급이 있으면 축하한다.
  void _cheerTiers() {
    if (!mounted) return;
    final s = ref.read(tierStickersProvider(widget.childId));
    if (s == null) return;
    final int fresh = s.have - ref.read(cheeredTiersProvider(widget.childId));
    if (fresh <= 0) return;
    ref.read(cheeredTiersProvider(widget.childId).notifier).set(s.have);
    showNewTier(context, s, fresh);
  }

  @override
  Widget build(BuildContext context) {
    final childId = widget.childId;
    final tiers = ref.watch(tierStickersProvider(childId));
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
                Text(
                  '모은 스티커를 누르면 크게 보고 사진으로 저장할 수 있어.',
                  style: lifeText(AppText.body, color: LifeColors.sub),
                ),
                for (final (p, page) in stickerPages.indexed) _page(page, count, p * 12),
                Text(
                  count < stickerCountOnce ? '도감을 다 채우면 금빛 스티커가 시작돼.' : '이제 금빛 스티커를 모으는 중이야.',
                  textAlign: TextAlign.center,
                  style: lifeText(AppText.body, color: LifeColors.sub),
                ),
                if (tiers != null) _tierPage(tiers),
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
                      StickerArt(page.stickers[i].id, size: 48, locked: i >= have),
                      page.stickers[i].name,
                      open: i < have,
                      gold: first + i < count - stickerCountOnce,
                      big: StickerArt(page.stickers[i].id, size: 200),
                      fact: stickerFacts[page.stickers[i].id],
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

  /// 저축 등급 판. 이야기가 아니라 저축 점수로 열린다.
  Widget _tierPage(TierStickers s) {
    final n = s.tiers.length;
    final next = s.have < n ? s.tiers[s.have] : null;
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            '저축 등급',
            trailing: Text(
              s.have == n ? '완성!' : '${s.have} / $n',
              style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
            ),
          ),
          const SizedBox(height: AppGap.xs),
          Text(
            next == null
                ? '등급을 모두 모았어. 정말 대단해!'
                : '용돈을 모으면 열려. 다음은 ${next.title}, ${formatNumber(next.threshold - s.score)}점 더!\n'
                      '돈을 써도 모은 스티커는 그대로야.',
            style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
          ),
          const SizedBox(height: AppGap.cozy),
          for (var r = 0; r < n; r += 4) ...[
            if (r > 0) const SizedBox(height: AppGap.sm),
            Row(
              children: [
                for (var i = r; i < r + 4; i++) ...[
                  if (i > r) const SizedBox(width: AppGap.sm),
                  Expanded(
                    child: i >= n
                        ? const SizedBox.shrink()
                        : _cell(
                            TierArt(s.tiers[i], size: 48, locked: i >= s.have),
                            s.tiers[i].title,
                            open: i < s.have,
                            gold: false,
                            hint: tierPoints(s.tiers[i].threshold),
                            big: TierArt(s.tiers[i], size: 200),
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

  /// 못 모은 칸에는 이름 대신 [hint]가 나온다.
  Widget _cell(
    Widget art,
    String name, {
    required bool open,
    required bool gold,
    required Widget big,
    String hint = '?',
    String? fact,
  }) => Semantics(
    label: open ? name : '아직 못 만난 스티커',
    button: open,
    onTap: open ? () => showStickerBig(context, big, name, gold: gold, fact: fact) : null,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: open ? () => showStickerBig(context, big, name, gold: gold, fact: fact) : null,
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
            art,
            const SizedBox(height: AppGap.xs),
            Text(
              open ? name : hint,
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
    ),
  );
}

/// 모은 스티커 한 장을 크게 보고 갤러리에 저장한다.
Future<void> showStickerBig(
  BuildContext context,
  Widget art,
  String name, {
  bool gold = false,
  String? fact,
}) =>
    showDialog<void>(
      context: context,
      builder: (_) => Theme(data: heartTheme, child: _StickerBig(art, name, gold, fact)),
    );

/// 가로 1024픽셀 PNG로 찍는다. 테스트에서는 진짜로 그릴 수 없어 바꿔 끼운다.
@visibleForTesting
Future<Uint8List> Function(RenderRepaintBoundary box) stickerPng = (box) async {
  final image = await box.toImage(pixelRatio: 1024 / box.size.width);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
};

class _StickerBig extends ConsumerStatefulWidget {
  const _StickerBig(this.art, this.name, this.gold, this.fact);
  final Widget art;
  final String name;
  final bool gold;
  final String? fact;

  @override
  ConsumerState<_StickerBig> createState() => _StickerBigState();
}

class _StickerBigState extends ConsumerState<_StickerBig> {
  final _picture = GlobalKey();
  bool _busy = false;
  String? _say;

  Future<void> _save() async {
    if (ref.read(practiceProvider) != null) {
      return setState(() => _say = '체험에서는 저장하지 않아요.');
    }
    setState(() {
      _busy = true;
      _say = null;
    });
    String say;
    try {
      final box = _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await stickerPng(box);
      final gold = widget.gold ? '금빛 ' : '';
      await saveToGallery(png, 'Lifecraft $gold${widget.name}');
      say = '갤러리에 저장했어!';
    } catch (_) {
      say = '저장하지 못했어. 다시 한 번 눌러 줘.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _say = say;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Dialog(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppGap.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: RepaintBoundary(
              key: _picture,
              child: Container(
                padding: const EdgeInsets.all(AppGap.lg),
                decoration: BoxDecoration(
                  color: widget.gold ? _gold : LifeColors.heartBgTop,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                child: widget.art,
              ),
            ),
          ),
          const SizedBox(height: AppGap.md),
          Text(
            widget.gold ? '금빛 ${widget.name}' : widget.name,
            textAlign: TextAlign.center,
            style: lifeText(AppText.heading, weight: FontWeight.w900),
          ),
          if (widget.fact case final fact?) ...[
            const SizedBox(height: AppGap.xs),
            Text(
              fact,
              textAlign: TextAlign.center,
              style: lifeText(AppText.bodyLg, height: 1.5),
            ),
          ],
          if (_say != null) ...[
            const SizedBox(height: AppGap.xs),
            Text(
              _say!,
              textAlign: TextAlign.center,
              style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
            ),
          ],
          const SizedBox(height: AppGap.md),
          PillButton('사진으로 저장하기', onPressed: _busy ? null : _save),
          const SizedBox(height: AppGap.sm),
          PillButton('닫기', dark: false, onPressed: () => Navigator.pop(context)),
        ],
      ),
    ),
  );
}
