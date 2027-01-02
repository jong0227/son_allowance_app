import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/heart_provider.dart';
import '../../services/duel.dart';
import '../../services/heart_calc.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'game_stages.dart';
import 'games_screen.dart' show HeartGame;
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

/// 특별 뽑기권 주기. 게임을 켠 가족에게만 나온다.
class GiveTicketCard extends ConsumerWidget {
  const GiveTicketCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gifts = ref.watch(spinGiftsProvider).valueOrNull ?? const <Wish>[];
    if (gifts.length < HeartRules.spinMinGifts) return const SizedBox.shrink();
    final left = ref.watch(ticketsProvider(childId)).left;
    return Padding(
      padding: const EdgeInsets.only(top: AppGap.md),
      child: LifeCard(
        onTap: () => showHeartSheet(context, _GiveTicket(childId)),
        child: Row(
          children: [
            const PixelIcon('ticket', size: PixelSize.md),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('특별 뽑기권 주기', style: lifeText(AppText.title, weight: FontWeight.w800)),
                  Text(
                    left == 0 ? '하트 게임을 한 번 더 할 수 있어요' : '아이가 아직 안 쓴 뽑기권 $left장',
                    style: lifeText(AppText.label, color: LifeColors.sub),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
          ],
        ),
      ),
    );
  }
}

class _GiveTicket extends ConsumerStatefulWidget {
  const _GiveTicket(this.childId);
  final String childId;

  @override
  ConsumerState<_GiveTicket> createState() => _GiveTicketState();
}

class _GiveTicketState extends ConsumerState<_GiveTicket> {
  final _words = TextEditingController();
  int _count = 1;
  bool _busy = false;

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  Future<void> _give() async {
    setState(() => _busy = true);
    final ok = await heartTry(
      context,
      () => ref
          .read(heartServiceProvider)
          .giveTickets(widget.childId, _count, words: _words.text, by: editorName(ref)),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    heartToast(context, '특별 뽑기권 $_count장을 줬어요.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final unused = ref.watch(giftTicketsProvider(widget.childId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('특별 뽑기권 주기', style: lifeText(AppText.heading, weight: FontWeight.w900)),
        const SizedBox(height: AppGap.xs),
        Text(
          '아이가 스스로 받는 뽑기권(일주일 ${HeartRules.ticketsPerWeek}장)과 따로 세요.',
          style: lifeText(AppText.body, color: LifeColors.sub),
        ),
        const SizedBox(height: AppGap.md),
        Wrap(
          spacing: AppGap.sm,
          children: [
            for (var n = 1; n <= 3; n++)
              ChoiceChip(
                label: Text('$n장'),
                selected: n == _count,
                onSelected: (_) => setState(() => _count = n),
              ),
          ],
        ),
        const SizedBox(height: AppGap.sm),
        TextField(
          key: const Key('ticketWords'),
          controller: _words,
          maxLength: 40,
          style: lifeText(AppText.title),
          decoration: const InputDecoration(hintText: '같이 보낼 말 (안 써도 돼요)', counterText: ''),
        ),
        const SizedBox(height: AppGap.md),
        PillButton('주기', onPressed: _busy ? null : _give),
        if (unused.isNotEmpty) ...[
          const SizedBox(height: AppGap.lg),
          SectionTitle('아직 안 쓴 특별 뽑기권 ${unused.length}장'),
          for (final t in unused)
            Row(
              children: [
                Expanded(
                  child: Text(
                    [
                      '${t.date.month}월 ${t.date.day}일 ${t.author}',
                      if (HeartService.giftWords(t).isNotEmpty) HeartService.giftWords(t),
                    ].join(' · '),
                    style: lifeText(AppText.bodyLg),
                  ),
                ),
                IconButton(
                  tooltip: '거두기',
                  onPressed: () => ref.read(heartServiceProvider).deleteNote(t.id),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
        ],
      ],
    );
  }
}

/// 직접 움직이는 대결에서 상대가 얼마나 잘할지
class _DuelLevelCard extends ConsumerWidget {
  const _DuelLevelCard(this.childId);
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(duelLevelProvider(childId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('친구들 대결 난이도'),
        const SizedBox(height: AppGap.xs),
        Wrap(
          spacing: AppGap.sm,
          children: [
            for (final level in DuelLevel.values)
              ChoiceChip(
                label: Text(level.label),
                selected: level == now,
                onSelected: (_) => heartTry(
                  context,
                  () => ref
                      .read(heartServiceProvider)
                      .saveDuelLevel(childId, level, by: editorName(ref)),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppGap.xs),
        Text(
          '상대가 ${now.hint}. 직접 움직이는 판에만 쓰고, 주고받는 피해는 늘 같아요.',
          style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
        ),
      ],
    );
  }
}

/// 게임 선물 정하기(모든 게임이 같은 선물을 쓴다)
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
                  '· 하트 없이 일주일에 ${HeartRules.spinsPerWeek}번 무료예요. 월요일에 새로 채워지고, 남은 무료 횟수는 넘어가지 않아요.\n'
                  '· 더 하려면 뽑기권을 써요. 무료 횟수를 먼저 쓰고, 뽑기권은 안 쓰면 계속 남아요.\n'
                  '· 뽑기권은 놀이터·지도 심화 문제·경제왕 퀴즈·Brilliant를 끝내면 받아요. '
                  '하루 1장(퀴즈는 따로), 일주일 ${HeartRules.ticketsPerWeek}장까지이고 같은 놀이로는 한 번만 받아요.\n'
                  '· 특별 뽑기권은 엄마 아빠가 주고 싶을 때 줘요. 위의 한도에 넣지 않아요.\n'
                  '· 게임 ${HeartGame.values.length}가지를 한 번씩 다 해야 같은 게임이 다시 열려요. 선물로 나오는 \'이번 주 뽑기 초기화\' 쿠폰을 아이가 쓰면 바로 모두 열려요.\n'
                  '· 어느 게임이든 선물과 확률이 같고 꽝은 없어요. 나온 선물은 아이 쿠폰함에 모여요.',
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
                if (ref.watch(currentChildIdProvider) case final child?) _DuelLevelCard(child),
                PillButton('게임 끄기', small: true, dark: false, onPressed: () => _remove(gifts)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
