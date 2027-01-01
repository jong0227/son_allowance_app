import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/stickers.dart';
import '../../providers/heart_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/character_pop.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

// 스티커 받기: 세트를 고르면 그 세트의 그림자들이 휙휙 지나가다 하나에서 멈추고 색이 켜진다.
// 무엇이 나올지는 먼저 정해 저장한다. 도중에 앱을 꺼도 스티커는 도감에 있다.

/// 금빛 스티커의 바탕(두 번째 바퀴)
const stickerGold = Color(0xFFFFE9A8);

/// 받을 스티커가 있으면 세트를 고르는 창을 연다.
Future<void> showStickerPick(BuildContext context, String childId) => showDialog<void>(
  context: context,
  builder: (_) => Theme(
    data: heartTheme,
    child: Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: _Pick(childId),
    ),
  ),
);

class _Pick extends ConsumerStatefulWidget {
  const _Pick(this.childId);
  final String childId;

  @override
  ConsumerState<_Pick> createState() => _PickState();
}

class _PickState extends ConsumerState<_Pick> with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  StickerSet? _set;
  StickerPick? _got;

  /// 지나가는 그림자들. 마지막이 뽑힌 스티커다.
  List<Sticker> _reel = const [];
  bool _open = false, _busy = false;
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    _spin.addListener(() {
      final at = _place.round();
      if (at != _tick) {
        _tick = at;
        HapticFeedback.selectionClick();
      }
    });
    _spin.addStatusListener((s) {
      if (s != AnimationStatus.completed || !mounted) return;
      HapticFeedback.mediumImpact();
      setState(() => _open = true);
    });
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  double get _place => Curves.easeOutQuart.transform(_spin.value) * max(0, _reel.length - 1);

  Future<void> _choose(StickerSet set, StickerBook book) async {
    if (_busy) return;
    _busy = true;
    HapticFeedback.lightImpact();
    StickerPick? got;
    final ok = await heartTry(context, () async {
      got = await ref
          .read(heartServiceProvider)
          .openSticker(widget.childId, set, book, by: editorName(ref));
    });
    _busy = false;
    if (!mounted || !ok || got == null) return;
    final still = MediaQuery.disableAnimationsOf(context);
    final others = [...set.stickers]..shuffle();
    setState(() {
      _set = set;
      _got = got;
      _reel = [...others, ...others, got!.sticker];
      _open = still;
    });
    if (!still) _spin.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final book = ref.watch(stickerBookProvider(widget.childId));
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppGap.lg),
        child: _got == null ? _sets(book) : _result(book),
      ),
    );
  }

  Widget _sets(StickerBook book) {
    final now = book.current;
    // 모으던 세트가 맨 앞
    final sets = [?now, ...stickerPages.where((s) => s != now)];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          book.gold ? '금빛 스티커를 받아!' : '스티커를 받아!',
          textAlign: TextAlign.center,
          style: lifeText(AppText.body, weight: FontWeight.w800, color: warmInk),
        ),
        Text(
          '어느 세트에서 받을까?',
          textAlign: TextAlign.center,
          style: lifeText(AppText.numSm, weight: FontWeight.w900),
        ),
        Text(
          '아직 없는 것 중에 하나가 나와.',
          textAlign: TextAlign.center,
          style: lifeText(AppText.body, color: LifeColors.sub),
        ),
        const SizedBox(height: AppGap.md),
        for (var r = 0; r < sets.length; r += 2) ...[
          if (r > 0) const SizedBox(height: AppGap.sm),
          Row(
            children: [
              for (var i = r; i < r + 2; i++) ...[
                if (i > r) const SizedBox(width: AppGap.sm),
                Expanded(
                  child: i < sets.length
                      ? _SetCard(
                          sets[i],
                          book,
                          now: sets[i] == now,
                          onTap: () => _choose(sets[i], book),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: AppGap.sm),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('나중에 고를래')),
      ],
    );
  }

  Widget _result(StickerBook book) {
    final (:sticker, :gold) = _got!;
    final set = _set!;
    final have = set.stickers.where((s) => book.has(s.id, gold: gold)).length;
    final done = have == set.stickers.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          !_open
              ? set.title
              : done
              ? '${set.title} 다 모았어!'
              : gold
              ? '금빛 스티커가 왔어!'
              : '새 스티커가 왔어!',
          textAlign: TextAlign.center,
          style: lifeText(AppText.titleLg, weight: FontWeight.w800, color: warmInk),
        ),
        const SizedBox(height: AppGap.md),
        SizedBox(
          height: 168,
          child: _open
              ? Center(
                  child: BlockBurst(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : .5, end: 1),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.elasticOut,
                      builder: (_, t, child) => Transform.scale(scale: t, child: child),
                      child: Container(
                        padding: const EdgeInsets.all(AppGap.md),
                        decoration: BoxDecoration(
                          color: gold ? stickerGold : LifeColors.heartBgTop,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          border: Border.all(color: LifeColors.lav, width: 3),
                        ),
                        child: StickerArt(sticker.id, size: 120),
                      ),
                    ),
                  ),
                )
              : AnimatedBuilder(animation: _spin, builder: (_, _) => _reelView()),
        ),
        const SizedBox(height: AppGap.md),
        Text(
          _open ? sticker.name : '두구두구…',
          textAlign: TextAlign.center,
          style: lifeText(AppText.numSm, weight: FontWeight.w900),
        ),
        if (_open) ...[
          if (stickerFacts[sticker.id] case final fact?) ...[
            const SizedBox(height: AppGap.xs),
            Text(fact, textAlign: TextAlign.center, style: lifeText(AppText.body, height: 1.5)),
          ],
          const SizedBox(height: AppGap.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppGap.xs,
            runSpacing: AppGap.xs,
            children: [
              for (final s in set.stickers)
                StickerArt(
                  s.id,
                  size: PixelSize.lg,
                  locked: !book.has(s.id, gold: gold),
                ),
            ],
          ),
          const SizedBox(height: AppGap.sm),
          Text(
            '${set.title} $have / ${set.stickers.length}',
            textAlign: TextAlign.center,
            style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
          ),
          const SizedBox(height: AppGap.lg),
          if (book.waiting > 0)
            PillButton(
              '하나 더 받기 (${book.waiting}장 남았어)',
              onPressed: () => setState(() {
                _got = null;
                _open = false;
              }),
            )
          else
            PillButton('좋아!', onPressed: () => Navigator.pop(context)),
        ],
      ],
    );
  }

  /// 옆으로 지나가는 그림자들. 가운데가 가장 크다.
  Widget _reelView() {
    final at = _place;
    return ClipRect(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 132,
            height: 148,
            decoration: BoxDecoration(
              color: LifeColors.warm,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: LifeColors.lav, width: 3),
            ),
          ),
          for (var i = max(0, at.floor() - 2); i <= min(_reel.length - 1, at.ceil() + 2); i++)
            Transform.translate(
              offset: Offset((i - at) * 112, 0),
              child: Transform.scale(
                scale: 1 - .35 * min(1, (i - at).abs()),
                child: StickerArt(_reel[i].id, size: 104, locked: true),
              ),
            ),
        ],
      ),
    );
  }
}

class _SetCard extends StatelessWidget {
  const _SetCard(this.set, this.book, {required this.now, required this.onTap});
  final StickerSet set;
  final StickerBook book;
  final bool now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final have = book.haveOf(set), n = set.stickers.length;
    final done = have == n;
    // 없는 것 위주로 보여 준다.
    final show = [...book.left(set), ...set.stickers].take(3).toList();
    return Opacity(
      opacity: done ? .5 : 1,
      child: LifeCard(
        color: now ? LifeColors.warm : LifeColors.heartBgTop,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        onTap: done ? null : onTap,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final s in show)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: StickerArt(s.id, size: PixelSize.lg),
                  ),
              ],
            ),
            const SizedBox(height: AppGap.xs),
            Text(
              set.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
            ),
            Text(
              done
                  ? '완성!'
                  : now
                  ? '모으는 중 $have / $n'
                  : '$have / $n',
              style: lifeText(AppText.label, weight: FontWeight.w800, color: LifeColors.sub),
            ),
          ],
        ),
      ),
    );
  }
}
