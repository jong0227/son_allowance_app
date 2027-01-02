import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/coupon_levels.dart';
import '../../providers/heart_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/character_pop.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

// 쿠폰 합치기. 규칙과 이름은 data/coupon_levels.dart.

/// 단계마다 다른 쿠폰 테두리(2~4단계). 5단계는 무지개가 흐른다.
const _edges = [LifeColors.line, Color(0xFF5CC46B), Color(0xFF4DA8F0), Color(0xFF9B6BF2)];
const _rainbow = [
  Color(0xFFFF7AA2),
  Color(0xFFFFB84D),
  Color(0xFFFFE66D),
  Color(0xFF6FD98B),
  Color(0xFF5CB8FF),
  Color(0xFFB07CFF),
  Color(0xFFFF7AA2),
];

/// 쿠폰 한 장의 바탕. 1단계는 보통 카드와 같다.
class CouponFrame extends StatefulWidget {
  const CouponFrame({
    super.key,
    required this.level,
    required this.child,
    this.color = Colors.white,
  });
  final int level;
  final Color color;
  final Widget child;

  @override
  State<CouponFrame> createState() => _CouponFrameState();
}

class _CouponFrameState extends State<CouponFrame> with SingleTickerProviderStateMixin {
  // 5단계에서만 만든다.
  AnimationController? _shine;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(CouponFrame old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    if (widget.level < couponMaxLevel || MediaQuery.disableAnimationsOf(context)) {
      _shine?.stop();
      return;
    }
    final shine = _shine ??= AnimationController(vsync: this, duration: const Duration(seconds: 4));
    if (!shine.isAnimating) shine.repeat();
  }

  @override
  void dispose() {
    _shine?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final level = widget.level;
    const inside = EdgeInsets.symmetric(horizontal: 12, vertical: 10);
    if (level == 1) return LifeCard(color: widget.color, padding: inside, child: widget.child);
    final hidden = level >= couponMaxLevel;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(alignment: Alignment.centerLeft, child: LevelTag(level)),
        const SizedBox(height: AppGap.xs),
        widget.child,
      ],
    );
    if (!hidden) {
      return Container(
        padding: inside,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: _edges[level - 1], width: 1.0 + level / 2),
        ),
        child: body,
      );
    }
    return AnimatedBuilder(
      animation: _shine ?? kAlwaysCompleteAnimation,
      builder: (_, child) {
        final t = _shine?.value ?? 0;
        return Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg + 4),
            gradient: SweepGradient(colors: _rainbow, transform: GradientRotation(t * 2 * pi)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFC94D).withValues(alpha: .45 + .25 * sin(t * 2 * pi)),
                blurRadius: 14,
              ),
            ],
          ),
          child: CustomPaint(foregroundPainter: _Sparkles(t), child: child),
        );
      },
      child: Container(
        padding: inside,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF6D6), Colors.white, Color(0xFFF1E8FF)],
          ),
        ),
        child: body,
      ),
    );
  }
}

/// 반짝이는 별들. 글을 가리지 않게 가장자리에만.
class _Sparkles extends CustomPainter {
  const _Sparkles(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const spots = [(.97, .12), (.62, .03), (.8, .97), (.03, .9), (.4, .97), (.99, .6)];
    for (final (i, (x, y)) in spots.indexed) {
      final r = 5.0 * (.5 + .5 * sin((t + i / spots.length) * 2 * pi * 2));
      if (r < 1) continue;
      final c = Offset(size.width * x, size.height * y);
      final star = Path()..moveTo(c.dx, c.dy - r);
      for (var k = 1; k < 8; k++) {
        final far = k.isEven ? r : r * .35;
        star.lineTo(c.dx + far * sin(k * pi / 4), c.dy - far * cos(k * pi / 4));
      }
      canvas.drawPath(star..close(), Paint()..color = const Color(0xFFFFB300));
    }
  }

  @override
  bool shouldRepaint(_Sparkles old) => old.t != t;
}

class LevelTag extends StatelessWidget {
  const LevelTag(this.level, {super.key});
  final int level;

  @override
  Widget build(BuildContext context) {
    final hidden = level >= couponMaxLevel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: hidden ? const Color(0xFF4A2C82) : _edges[level - 1].withValues(alpha: .18),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        hidden ? '★ 히든 $level단계 ★' : '$level단계',
        style: lifeText(
          AppText.label,
          weight: FontWeight.w900,
          color: hidden ? const Color(0xFFFFE66D) : LifeColors.ink,
        ),
      ),
    );
  }
}

/// 쿠폰함 맨 위: 지금 합칠 수 있는 쿠폰들
class CouponMergeCard extends ConsumerWidget {
  const CouponMergeCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pairs = couponPairs(ref.watch(couponBoxProvider(childId)));
    if (pairs.isEmpty) return const SizedBox.shrink();
    return LifeCard(
      color: LifeColors.heartBgTop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('합칠 수 있어!'),
          Text('똑같은 쿠폰 두 장이 더 센 한 장이 돼.', style: lifeText(AppText.body, color: LifeColors.sub)),
          for (final p in pairs) ...[
            const SizedBox(height: AppGap.sm),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${p.a.titleAtOrder} 두 장',
                        style: lifeText(AppText.body, color: LifeColors.sub),
                      ),
                      Text(
                        keepWords('→ ${p.title}'),
                        semanticsLabel: p.title,
                        style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppGap.sm),
                PillButton(
                  '합치기',
                  small: true,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => Theme(data: heartTheme, child: _Merge(childId, p)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 서로 다른 쿠폰 섞기: 같은 단계의 두 장을 고르면 같은 단계의 새 쿠폰 한 장이 나온다.
class CouponMixCard extends ConsumerWidget {
  const CouponMixCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = mixableCoupons(ref.watch(couponBoxProvider(childId)));
    if (box.isEmpty) return const SizedBox.shrink();
    return LifeCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('서로 다른 쿠폰 섞기'),
                Text(
                  keepWords('같은 단계 두 장을 섞으면 새 쿠폰 한 장이 나와.'),
                  semanticsLabel: '같은 단계 두 장을 섞으면 새 쿠폰 한 장이 나와.',
                  style: lifeText(AppText.body, color: LifeColors.sub),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppGap.sm),
          PillButton(
            '섞으러 가기',
            small: true,
            onPressed: () async {
              final two = await showDialog<List<WishOrder>>(
                context: context,
                builder: (_) => Theme(data: heartTheme, child: _MixPicker(box)),
              );
              if (two == null || !context.mounted) return;
              final CouponPair pair = (
                a: two[0],
                b: two[1],
                title: '${two[0].level}단계 새 쿠폰 한 장',
                discount: 0,
                level: two[0].level,
              );
              await showDialog<void>(
                context: context,
                builder: (_) => Theme(data: heartTheme, child: _Merge(childId, pair, mix: true)),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MixPicker extends StatefulWidget {
  const _MixPicker(this.box);
  final List<WishOrder> box;

  @override
  State<_MixPicker> createState() => _MixPickerState();
}

class _MixPickerState extends State<_MixPicker> {
  final _picked = <WishOrder>[];

  bool _can(WishOrder o) =>
      _picked.contains(o) || _picked.isEmpty || _picked.length == 1 && canMix(_picked.first, o);

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.white,
    insetPadding: const EdgeInsets.all(AppGap.xl),
    child: Padding(
      padding: const EdgeInsets.all(AppGap.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '섞을 두 장을 골라 봐',
            textAlign: TextAlign.center,
            style: lifeText(AppText.heading, weight: FontWeight.w900),
          ),
          Text(
            '단계가 같고 이름이 다른 쿠폰끼리 섞여.',
            textAlign: TextAlign.center,
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
          const SizedBox(height: AppGap.md),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final o in widget.box)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppGap.sm),
                    child: Semantics(
                      selected: _picked.contains(o),
                      child: Opacity(
                        opacity: _can(o) ? 1 : .35,
                        child: LifeCard(
                          color: _picked.contains(o) ? LifeColors.warm : LifeColors.heartBgTop,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          onTap: !_can(o)
                              ? null
                              : () => setState(
                                  () => _picked.contains(o) ? _picked.remove(o) : _picked.add(o),
                                ),
                          child: Row(
                            children: [
                              Icon(
                                _picked.contains(o) ? Icons.check_circle : Icons.circle_outlined,
                                color: LifeColors.ink,
                              ),
                              const SizedBox(width: AppGap.sm),
                              Expanded(
                                child: Text(
                                  o.titleAtOrder,
                                  style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: AppGap.sm),
                              LevelTag(o.level),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppGap.sm),
          Row(
            children: [
              Expanded(
                child: PillButton('그대로 둘래', dark: false, onPressed: () => Navigator.pop(context)),
              ),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: PillButton(
                  '다 골랐어',
                  onPressed: _picked.length == 2 ? () => Navigator.pop(context, _picked) : null,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Merge extends ConsumerStatefulWidget {
  const _Merge(this.childId, this.pair, {this.mix = false});
  final String childId;
  final CouponPair pair;

  /// 서로 다른 두 장을 섞는다. 무엇이 나올지는 섞은 뒤에 안다.
  final bool mix;

  @override
  ConsumerState<_Merge> createState() => _MergeState();
}

class _MergeState extends ConsumerState<_Merge> with SingleTickerProviderStateMixin {
  late final _move = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  bool _busy = false, _done = false;
  late String _title = widget.pair.title;

  /// 두 장이 돌며 다가오다 하나로 겹친다.
  late final Animation<double> _near = CurvedAnimation(parent: _move, curve: Curves.easeInBack);

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    setState(() => _busy = true);
    final p = widget.pair;
    final ok = await heartTry(context, () async {
      final service = ref.read(heartServiceProvider), by = editorName(ref);
      final String id;
      if (widget.mix) {
        final got = await service.mixCoupons(widget.childId, p.a.id, p.b.id, by: by);
        id = got.id;
        _title = got.titleAtOrder;
      } else {
        id = await service.mergeCouponPair(widget.childId, p.a.id, p.b.id, by: by);
      }
      // 직접 만든 쿠폰은 '새 쿠폰'으로 알리지 않는다.
      if (mounted) ref.read(openedCardsProvider.notifier).openAll(['box_$id']);
    });
    if (!mounted) return;
    if (!ok) return Navigator.pop(context);
    if (!MediaQuery.disableAnimationsOf(context)) await _move.forward().orCancel;
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    setState(() => _done = true);
  }

  Widget _paper(WishOrder o) => Container(
    width: 104,
    height: 92,
    padding: const EdgeInsets.all(AppGap.sm),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: LifeColors.warm,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: _edges[o.level - 1], width: 2),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        PixelIcon(o.isDiscount ? 'ticket' : 'wish_gift', size: PixelSize.md),
        Text(
          o.titleAtOrder,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: lifeText(AppText.caption, weight: FontWeight.w800),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.pair;
    final hidden = p.level >= couponMaxLevel;
    return PopScope(
      canPop: !_busy || _done,
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.all(AppGap.xl),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppGap.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                !_done
                    ? (widget.mix ? '두 장을 섞을까?' : '두 장을 합칠까?')
                    : widget.mix
                    ? '새 쿠폰이 나왔어!'
                    : hidden
                    ? '히든 쿠폰이 나타났어!'
                    : '${p.level}단계 쿠폰 완성!',
                textAlign: TextAlign.center,
                style: lifeText(AppText.numSm, weight: FontWeight.w900),
              ),
              const SizedBox(height: AppGap.lg),
              if (!_done)
                SizedBox(
                  height: 104,
                  child: AnimatedBuilder(
                    animation: _near,
                    builder: (_, _) => Stack(
                      alignment: Alignment.center,
                      children: [
                        for (final (side, o) in [(-1, p.a), (1, p.b)])
                          Transform.translate(
                            offset: Offset(side * 60.0 * (1 - _near.value), 0),
                            child: Transform.rotate(
                              angle: side * _near.value * 2 * pi,
                              child: _paper(o),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              else
                BlockBurst(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : .4, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.elasticOut,
                    builder: (_, t, child) => Transform.scale(scale: t, child: child),
                    child: CouponFrame(
                      level: p.level,
                      child: Text(
                        keepWords(_title),
                        semanticsLabel: _title,
                        textAlign: TextAlign.center,
                        style: lifeText(AppText.heading, weight: FontWeight.w900, height: 1.4),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppGap.lg),
              if (_done)
                PillButton('좋아!', onPressed: () => Navigator.pop(context))
              else ...[
                Text(
                  keepWords('→ ${p.title}'),
                  semanticsLabel: p.title,
                  textAlign: TextAlign.center,
                  style: lifeText(AppText.titleLg, weight: FontWeight.w800, height: 1.4),
                ),
                Text(
                  widget.mix ? '무엇이 나올지는 비밀이야. 넣은 두 장은 사라져.' : '한번 합치면 다시 두 장으로 나눌 수 없어.',
                  textAlign: TextAlign.center,
                  style: lifeText(AppText.body, color: LifeColors.sub),
                ),
                const SizedBox(height: AppGap.lg),
                Row(
                  children: [
                    Expanded(
                      child: PillButton(
                        '그대로 둘래',
                        dark: false,
                        onPressed: _busy ? null : () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: AppGap.sm),
                    Expanded(
                      child: PillButton(widget.mix ? '섞기!' : '합치기!', onPressed: _busy ? null : _go),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
