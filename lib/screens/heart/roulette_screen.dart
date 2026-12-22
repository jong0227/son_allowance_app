import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

/// 하트 가게 맨 위: 룰렛 입구와 가진 할인권. 부모가 룰렛을 켜지 않았으면 입구가 없다.
class RouletteCard extends ConsumerWidget {
  const RouletteCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open =
        (ref.watch(spinGiftsProvider).valueOrNull ?? const []).length >= HeartRules.spinMinGifts;
    final left = ref.watch(spinsLeftProvider(childId));
    final coupons = ref.watch(couponsProvider(childId));
    if (!open && coupons.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (open)
          LifeCard(
            color: LifeColors.lav,
            onTap: () => openHeartPage(context, RoulettePage(childId: childId)),
            child: Row(
              children: [
                const SizedBox.square(dimension: 56, child: CustomPaint(painter: _WheelPainter(8))),
                const SizedBox(width: AppGap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '하트 룰렛',
                        style: lifeText(
                          AppText.heading,
                          weight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        left == 0 ? '월요일에 다시 열려' : '이번 주 $left번 남았어 · 꽝 없음',
                        style: lifeText(AppText.body, weight: FontWeight.w700, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white),
              ],
            ),
          ),
        if (coupons.isNotEmpty) ...[
          if (open) const SizedBox(height: AppGap.sm),
          LifeCard(
            child: Row(
              children: [
                const PixelIcon('ticket', size: PixelSize.md),
                const SizedBox(width: AppGap.cozy),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coupons.map((c) => c.titleAtOrder).join(', '),
                        style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                      ),
                      Text('소원을 누르면 쓸 수 있어', style: lifeText(AppText.label, color: LifeColors.sub)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// 룰렛 화면
class RoulettePage extends ConsumerStatefulWidget {
  const RoulettePage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<RoulettePage> createState() => _RoulettePageState();
}

class _RoulettePageState extends ConsumerState<RoulettePage> with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this);
  double _from = 0;
  double _to = 0;
  bool _busy = false;

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  Future<void> _spin(List<SpinSlot> slots) async {
    setState(() => _busy = true);
    int? index;
    final ok = await heartTry(context, () async {
      index = await ref.read(heartServiceProvider).spin(widget.childId, by: editorName(ref));
    });
    if (!mounted) return;
    if (!ok || index == null || index! >= slots.length) return setState(() => _busy = false);
    // 나온 칸의 가운데가 위쪽 화살표에 오게, 다섯 바퀴쯤 돌고 멈춘다.
    final calm = MediaQuery.disableAnimationsOf(context);
    _from = _to % (2 * pi);
    _to = (calm ? 0 : 5) * 2 * pi + 2 * pi - index! * 2 * pi / slots.length;
    _turn.duration = Duration(milliseconds: calm ? 300 : 3800);
    HapticFeedback.mediumImpact();
    try {
      await _turn.forward(from: 0).orCancel;
    } on TickerCanceled {
      return; // 도는 중에 나갔다. 결과는 이미 저장돼 있다.
    }
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    final slot = slots[index!];
    await showCheer(
      context,
      small: '룰렛에서 나왔어!',
      big: slot.title,
      extra: Text(
        slot.discount > 0 ? '하트 가게에서 소원을 신청할 때 쓸 수 있어.' : '엄마 아빠에게 전해졌어. ‘기다리는 중’에서 볼 수 있어.',
        textAlign: TextAlign.center,
        style: lifeText(AppText.body, color: LifeColors.sub),
      ),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final gifts = ref.watch(spinGiftsProvider).valueOrNull ?? const <Wish>[];
    final slots = HeartService.spinSlots(gifts);
    final balance = ref.watch(heartBalanceProvider(widget.childId)).valueOrNull ?? 0;
    final left = ref.watch(spinsLeftProvider(widget.childId));
    final short = HeartRules.spinCost - balance;
    final can = !_busy && left > 0 && short <= 0 && gifts.length >= HeartRules.spinMinGifts;
    return Theme(
      data: heartTheme,
      child: Container(
        decoration: const BoxDecoration(gradient: LifeColors.heartBackground),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('하트 룰렛'),
            backgroundColor: Colors.transparent,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            actions: [
              HeartCount(balance, size: AppText.heading),
              const SizedBox(width: AppGap.lg),
            ],
          ),
          body: SafeArea(
            child: HeartBody(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: AspectRatio(aspectRatio: 1, child: _wheel(slots)),
                  ),
                ),
                PillButton(
                  _busy
                      ? '두근두근…'
                      : left == 0
                      ? '월요일에 다시 열려'
                      : short > 0
                      ? '하트가 $short개 더 필요해'
                      : '하트 ${HeartRules.spinCost}개로 돌리기',
                  onPressed: can ? () => _spin(slots) : null,
                ),
                Text(
                  '이번 주에 $left번 더 돌릴 수 있어',
                  textAlign: TextAlign.center,
                  style: lifeText(AppText.body, color: LifeColors.sub),
                ),
                LifeCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle('나올 수 있는 것'),
                      const SizedBox(height: AppGap.xs),
                      Text(
                        '${slots.length}칸이 모두 똑같은 확률이고, 꽝은 없어.',
                        style: lifeText(AppText.body, color: LifeColors.sub),
                      ),
                      const SizedBox(height: AppGap.sm),
                      for (final s in slots)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              PixelIcon(s.icon, size: PixelSize.sm),
                              const SizedBox(width: AppGap.cozy),
                              Expanded(
                                child: Text(
                                  s.title,
                                  style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _wheel(List<SpinSlot> slots) => LayoutBuilder(
    builder: (context, box) {
      final r = box.maxWidth / 2;
      final step = 2 * pi / slots.length;
      return Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _turn,
            builder: (_, child) => Transform.rotate(
              angle: _from + (_to - _from) * Curves.easeOutQuart.transform(_turn.value),
              child: child,
            ),
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _WheelPainter(slots.length))),
                for (final (i, s) in slots.indexed)
                  Positioned.fill(
                    child: Transform.rotate(
                      angle: i * step,
                      child: Align(
                        alignment: const Alignment(0, -0.74),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PixelIcon(s.icon, size: PixelSize.lg),
                            if (s.discount > 0)
                              Text(
                                '-${s.discount}',
                                style: lifeText(AppText.title, weight: FontWeight.w900),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: r * 0.36,
            height: r * 0.36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const PixelIcon('heart_full', size: PixelSize.lg),
          ),
          const Align(
            alignment: Alignment(0, -1.06),
            child: Icon(Icons.arrow_drop_down, size: 56, color: LifeColors.ink),
          ),
        ],
      );
    },
  );
}

/// 색 조각으로 나눈 원판. 첫 칸의 가운데가 맨 위에 온다.
class _WheelPainter extends CustomPainter {
  const _WheelPainter(this.count);
  final int count;

  static const _colors = [
    Color(0xFFFFE08A),
    Color(0xFFBFD6FF),
    Color(0xFFFFCBAE),
    Color(0xFFBCE8CB),
    Color(0xFFD9CEFF),
    Color(0xFFB4E6EA),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: size.shortestSide / 2 - 3);
    final step = 2 * pi / count;
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide > 100 ? 3 : 1;
    for (var i = 0; i < count; i++) {
      final start = -pi / 2 - step / 2 + i * step;
      // 마지막 칸이 첫 칸과 같은 색이 되면 두 칸이 하나로 보인다.
      final color = i == count - 1 && i % _colors.length == 0 ? 3 : i % _colors.length;
      canvas
        ..drawArc(rect, start, step, true, Paint()..color = _colors[color])
        ..drawArc(rect, start, step, true, line);
    }
    canvas.drawCircle(c, rect.width / 2, line..strokeWidth *= 2);
  }

  @override
  bool shouldRepaint(_WheelPainter old) => old.count != count;
}

// ---------------- 부모 ----------------

/// '소원' 칸의 룰렛 줄: 켜기, 또는 선물 고치러 가기
class RouletteManageCard extends ConsumerWidget {
  const RouletteManageCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gifts = ref.watch(spinGiftsProvider).valueOrNull;
    if (gifts == null) return const SizedBox.shrink();
    final on = gifts.length >= HeartRules.spinMinGifts;
    return LifeCard(
      onTap: () => openHeartPage(context, const RouletteManagePage()),
      child: Row(
        children: [
          const SizedBox.square(dimension: 32, child: CustomPaint(painter: _WheelPainter(6))),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('하트 룰렛', style: lifeText(AppText.title, weight: FontWeight.w800)),
                Text(
                  on ? '선물 ${gifts.length}개 · 켜져 있어요' : '꺼져 있어요',
                  style: lifeText(AppText.label, color: LifeColors.sub),
                ),
              ],
            ),
          ),
          Text(on ? '고치기' : '켜기', style: lifeText(AppText.body, color: LifeColors.sub)),
          const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
        ],
      ),
    );
  }
}

/// 룰렛 선물 정하기
class RouletteManagePage extends ConsumerStatefulWidget {
  const RouletteManagePage({super.key});

  @override
  ConsumerState<RouletteManagePage> createState() => _RouletteManagePageState();
}

class _RouletteManagePageState extends ConsumerState<RouletteManagePage> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final ok = await heartTry(
      context,
      () => ref.read(heartServiceProvider).addSpinGift(_title.text, by: editorName(ref)),
    );
    if (ok && mounted) _title.clear();
  }

  Future<void> _remove(List<Wish> gifts) async {
    final service = ref.read(heartServiceProvider);
    final by = editorName(ref);
    for (final g in gifts) {
      await service.deleteWish(g.id, by: by);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gifts = ref.watch(spinGiftsProvider).valueOrNull ?? const <Wish>[];
    final sub = lifeText(AppText.body, color: LifeColors.sub, height: 1.5);
    return Theme(
      data: heartTheme,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('하트 룰렛'),
          backgroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        body: SafeArea(
          child: HeartBody(
            children: [
              LifeCard(
                color: LifeColors.warm,
                child: Text(
                  '아이가 하트 ${HeartRules.spinCost}개를 내고 일주일에 ${HeartRules.spinsPerWeek}번까지 돌려요. '
                  '꽝은 없고 모든 칸의 확률이 같아요. 선물이 나오면 소원처럼 ‘칭찬하기’ 화면에 와요.',
                  style: lifeText(AppText.bodyLg, height: 1.5),
                ),
              ),
              if (gifts.isEmpty)
                PillButton(
                  '기본 선물 ${HeartService.spinStarters.length}개로 켜기',
                  onPressed: () =>
                      ref.read(heartServiceProvider).addSpinStarters(by: editorName(ref)),
                )
              else ...[
                SectionTitle('선물 ${gifts.length}개'),
                LifeCard(
                  color: LifeColors.fog,
                  padding: const EdgeInsets.fromLTRB(12, 2, 4, 2),
                  child: Column(
                    children: [
                      for (final g in gifts)
                        Row(
                          children: [
                            PixelIcon(g.icon, size: PixelSize.sm),
                            const SizedBox(width: AppGap.cozy),
                            Expanded(
                              child: Text(
                                g.title,
                                style: lifeText(AppText.title, weight: FontWeight.w700),
                              ),
                            ),
                            IconButton(
                              tooltip: '${g.title} 빼기',
                              onPressed: () => _remove([g]),
                              icon: const Icon(Icons.close, size: 18),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                if (gifts.length < HeartRules.spinMinGifts)
                  Text('선물이 ${HeartRules.spinMinGifts}개는 있어야 룰렛이 열려요.', style: sub),
                if (gifts.length < HeartRules.spinMaxGifts)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _title,
                          maxLength: 20,
                          onSubmitted: (_) => _add(),
                          decoration: const InputDecoration(
                            hintText: '예) 아빠가 업어 주기',
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppGap.sm),
                      PillButton('넣기', onPressed: _add),
                    ],
                  ),
                Text(
                  '여기에 하트 할인권 ${HeartRules.spinCoupons.join('·')}개짜리가 한 칸씩 함께 들어가요. '
                  '돈이 드는 선물보다 같이 하는 일이 좋아요.',
                  style: sub,
                ),
                PillButton('룰렛 끄기', small: true, dark: false, onPressed: () => _remove(gifts)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
