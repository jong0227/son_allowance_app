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
import 'game_stages.dart';
import 'heart_widgets.dart';
import '../../practice.dart';

/// 룰렛 원판
class WheelStage extends GameStage {
  const WheelStage({super.key, required super.slots, required super.onReady});
  @override
  GameStageState createState() => _WheelState();
}

class _WheelState extends GameStageState<WheelStage> {
  late final _turn = AnimationController(vsync: this);
  double _to = 0;

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Future<bool> play(int index) {
    // 나온 칸의 가운데가 위쪽 화살표에 오게, 다섯 바퀴쯤 돌고 멈춘다.
    _to = (calm ? 0 : 5) * 2 * pi + 2 * pi - index * 2 * pi / widget.slots.length;
    return run(_turn, const Duration(milliseconds: 3800));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: AspectRatio(aspectRatio: 1, child: _wheel(widget.slots)),
  );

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
              angle: _to * Curves.easeOutQuart.transform(_turn.value),
              child: child,
            ),
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: WheelPainter(slots.length))),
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
class WheelPainter extends CustomPainter {
  const WheelPainter(this.count);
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
  bool shouldRepaint(WheelPainter old) => old.count != count;
}

// ---------------- 부모 ----------------

/// '소원' 칸의 하트 게임 줄: 켜기, 또는 선물 고치러 가기
class GameManageCard extends ConsumerWidget {
  const GameManageCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gifts = ref.watch(spinGiftsProvider).valueOrNull;
    if (gifts == null) return const SizedBox.shrink();
    final on = gifts.length >= HeartRules.spinMinGifts;
    return LifeCard(
      onTap: () => openHeartPage(context, const GameManagePage()),
      child: Row(
        children: [
          const SizedBox.square(dimension: 32, child: CustomPaint(painter: WheelPainter(6))),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('하트 게임', style: lifeText(AppText.title, weight: FontWeight.w800)),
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

/// 게임 선물 정하기(다섯 게임이 같은 선물을 쓴다)
class GameManagePage extends ConsumerStatefulWidget {
  const GameManagePage({super.key});

  @override
  ConsumerState<GameManagePage> createState() => _GameManagePageState();
}

class _GameManagePageState extends ConsumerState<GameManagePage> {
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
          title: const Text('하트 게임'),
          backgroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        body: SafeArea(
          child: HeartBody(
            children: [
              LifeCard(
                color: LifeColors.warm,
                child: Text(
                  '하트 없이 일주일에 ${HeartRules.spinsPerWeek}번까지 해요. '
                  '구슬·사다리·낚시·상자·룰렛 가운데 골라요. 어느 게임이든 선물과 확률이 같고 꽝은 없어요. 선물이 나오면 소원처럼 ‘칭찬하기’ 화면에 와요.\n\n'
                  '놀이터·지도 심화 문제·경제왕 퀴즈·Brilliant를 끝내면 뽑기권을 받아 더 할 수 있어요. '
                  '하루 1장, 일주일 ${HeartRules.ticketsPerWeek}장까지이고 같은 놀이로는 한 번만 받아요.',
                  style: lifeText(AppText.bodyLg, height: 1.5),
                ),
              ),
              PracticeCard(childTab: 3, title: '게임을 직접 해 볼까요?'),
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
                  Text('선물이 ${HeartRules.spinMinGifts}개는 있어야 게임이 열려요.', style: sub),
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
                  '여기에 하트 할인권 ${HeartRules.spinCoupons.join('·')}개짜리가 하나씩 함께 들어가요. 하트 가게에서 소원을 신청할 때 써요. '
                  '돈이 드는 선물보다 같이 하는 일이 좋아요.',
                  style: sub,
                ),
                PillButton('게임 끄기', small: true, dark: false, onPressed: () => _remove(gifts)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
