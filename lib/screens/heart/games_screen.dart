import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/duel_cast.dart';
import '../../practice.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'duel_stage.dart';
import 'game_stages.dart';
import 'heart_widgets.dart';
import 'marble_stage.dart';
import 'roulette_screen.dart';

/// 하트 게임. 보여 주는 방법만 다르고 **선물·확률·횟수는 모두 같다**(HeartService.spin).
/// 결과를 먼저 저장하고, 화면은 그 결과에서 끝나도록 움직인다. 하트가 생기는 게임은 없다.
enum HeartGame {
  marble('구슬 오래 버티기', '마지막까지 남는 구슬의 선물을 받아', 'game_marble', '구슬 떨어뜨리기'),
  ladder('사다리 타기', '출발할 줄을 골라서 내려가 봐', 'game_ladder', '출발하기'),
  fishing('선물 낚시', '낚싯바늘을 놓을 곳을 정해 봐', 'game_fish', '낚싯줄 내리기'),
  boxes('선물 상자', '마음에 드는 상자를 하나 골라', 'wish_gift', '상자 열기'),
  roulette('하트 룰렛', '빙글빙글, 어디에서 멈출까?', null, '돌리기'),
  duel('친구들 대결', '끝까지 남는 친구의 선물을 받아', 'game_duel', '대결 시작!');

  const HeartGame(this.title, this.hint, this.icon, this.go);
  final String title;
  final String hint;

  /// 픽셀 아이콘. 룰렛은 원판 그림을 쓴다.
  final String? icon;
  final String go;

  Widget art(double size) => icon == null
      ? SizedBox.square(
          dimension: size,
          child: const CustomPaint(painter: WheelPainter(6)),
        )
      : PixelIcon(icon!, size: size);

  GameStage stage(
    GlobalKey<GameStageState> key,
    List<SpinSlot> slots,
    ValueChanged<bool> onReady, {
    required List<DuelCharacter> characters,
    required int stickers,
    required bool direct,
  }) => switch (this) {
    HeartGame.marble => MarbleStage(key: key, slots: slots, onReady: onReady),
    HeartGame.ladder => LadderStage(key: key, slots: slots, onReady: onReady),
    HeartGame.fishing => FishingStage(key: key, slots: slots, onReady: onReady),
    HeartGame.boxes => BoxStage(key: key, slots: slots, onReady: onReady),
    HeartGame.roulette => WheelStage(key: key, slots: slots, onReady: onReady),
    HeartGame.duel => DuelStage(
      key: key,
      slots: slots,
      onReady: onReady,
      characters: characters,
      stickers: stickers,
      direct: direct,
    ),
  };

  /// 먼저 하나를 골라야 시작할 수 있는 게임
  String? get pickFirst => switch (this) {
    HeartGame.ladder => '위에서 줄을 하나 골라 줘',
    HeartGame.boxes => '상자를 하나 골라 줘',
    _ => null,
  };
}

final _allGames = {for (final g in HeartGame.values) g.name};

/// 이번 바퀴에 한 게임. 모두 한 번씩 하면 다시 열린다. 체험에서는 막지 않는다.
Set<String> _playedOf(WidgetRef ref, String childId, _Left left) => left.free
    ? const {}
    : HeartService.playedGames(
        ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[],
        _allGames,
      );

/// 남은 횟수: 이번 주 무료 + 뽑기권. 부모 체험(free)에서는 세어 보여 주지 않는다.
typedef _Left = ({int week, int tickets, bool free});

_Left _leftOf(WidgetRef ref, String childId) {
  final week = ref.watch(spinsLeftProvider(childId));
  return (
    week: week,
    tickets: ref.watch(ticketsProvider(childId)).left,
    free: week > HeartRules.spinsPerWeek,
  );
}

extension on _Left {
  bool get none => week == 0 && tickets == 0;
  String get text => [if (week > 0) '이번 주 $week번', if (tickets > 0) '뽑기권 $tickets장'].join(' + ');
}

/// 하트 가게 맨 위: 게임 입구와 가진 할인권. 부모가 게임을 켜지 않았으면 입구가 없다.
class GamesCard extends ConsumerWidget {
  const GamesCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open =
        (ref.watch(spinGiftsProvider).valueOrNull ?? const []).length >= HeartRules.spinMinGifts;
    final left = _leftOf(ref, childId);
    if (!open) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LifeCard(
          color: LifeColors.lav,
          onTap: () => openHeartPage(context, GamesPage(childId: childId)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '하트 게임',
                          style: lifeText(
                            AppText.heading,
                            weight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          left.none
                              ? '월요일에 다시 열려'
                              : left.free
                              ? '체험이라 몇 번이든 · 꽝 없음'
                              : '${left.text} · 하트 없이 해',
                          style: lifeText(
                            AppText.body,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
              const SizedBox(height: AppGap.cozy),
              Row(
                children: [
                  for (final (i, g) in HeartGame.values.indexed) ...[
                    if (i > 0) const SizedBox(width: AppGap.sm),
                    Expanded(
                      child: Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: g.art(PixelSize.lg),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 게임 고르기
class GamesPage extends ConsumerWidget {
  const GamesPage({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = HeartService.spinSlots(
      ref.watch(spinGiftsProvider).valueOrNull ?? const <Wish>[],
    );
    final left = _leftOf(ref, childId);
    final played = _playedOf(ref, childId, left);
    return HeartSubPage(
      title: '하트 게임',
      child: HeartBody(
        gap: AppGap.cozy,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  left.none
                      ? '이번 주는 다 했어. 월요일에 다시 열려!'
                      : left.free
                      ? '체험이라 몇 번이든 할 수 있어. 어떤 걸로 할까?'
                      : '${left.text}! 어떤 걸로 할까?',
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                ),
              ),
              HeartCount(
                ref.watch(heartBalanceProvider(childId)).valueOrNull ?? 0,
                size: AppText.heading,
              ),
            ],
          ),
          if (played.isNotEmpty)
            Text(
              '이번 바퀴 ${played.length} / ${HeartGame.values.length} · 한 번씩 다 하면 모두 다시 열려',
              style: lifeText(AppText.body, color: LifeColors.sub),
            ),
          for (final g in HeartGame.values)
            LifeCard(
              onTap: played.contains(g.name)
                  ? null
                  : asChild(
                      context,
                      ref,
                      () => openHeartPage(context, GamePage(childId: childId, game: g)),
                    ),
              child: Row(
                children: [
                  Opacity(opacity: played.contains(g.name) ? 0.35 : 1, child: g.art(48)),
                  const SizedBox(width: AppGap.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.title, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
                        Text(
                          played.contains(g.name) ? '했어! 다른 게임을 다 하면 다시 열려' : g.hint,
                          style: lifeText(AppText.body, color: LifeColors.sub),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    played.contains(g.name) ? Icons.check_circle : Icons.chevron_right,
                    color: LifeColors.sub,
                  ),
                ],
              ),
            ),
          _Tickets(childId),
          _Prizes(slots),
        ],
      ),
    );
  }
}

/// 뽑기권이 무엇이고 어디서 받는지
class _Tickets extends ConsumerWidget {
  const _Tickets(this.childId);
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(ticketsProvider(childId));
    return LifeCard(
      color: LifeColors.warm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const PixelIcon('ticket', size: PixelSize.md),
              const SizedBox(width: AppGap.cozy),
              Expanded(
                child: Text(
                  '뽑기권 ${t.left}장',
                  style: lifeText(AppText.titleLg, weight: FontWeight.w800),
                ),
              ),
              Text(
                '이번 주 ${t.week} / ${HeartRules.ticketsPerWeek}',
                style: lifeText(AppText.body, color: LifeColors.sub),
              ),
            ],
          ),
          const SizedBox(height: AppGap.sm),
          Text(
            '새로운 걸 끝까지 알아보면 하루에 한 장 받아.\n'
            '· 놀이터 하나를 장면마다 만져 보기\n'
            '· 수학·과학 지도에서 심화 문제 풀기\n'
            '· 경제왕 이번 주 퀴즈 다 풀기\n'
            '· Brilliant 하기\n'
            '엄마 아빠가 준 특별 뽑기권은 따로 세.\n'
            '안 쓴 뽑기권은 다음 주에도 남아 있어.',
            style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _Prizes extends StatelessWidget {
  const _Prizes(this.slots);
  final List<SpinSlot> slots;

  @override
  Widget build(BuildContext context) => LifeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('나올 수 있는 것'),
        const SizedBox(height: AppGap.xs),
        Text(
          '어떤 게임이든 선물 ${slots.length}가지가 모두 똑같은 확률이고, 꽝은 없어.',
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
                  child: Text(s.title, style: lifeText(AppText.bodyLg, weight: FontWeight.w700)),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// 게임 하나
class GamePage extends ConsumerStatefulWidget {
  const GamePage({super.key, required this.childId, required this.game});
  final String childId;
  final HeartGame game;

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  var _stage = GlobalKey<GameStageState>();
  late bool _ready = widget.game.pickFirst == null;

  /// 하는 동안에는 선물이 바뀌어도(다른 폰에서 고침) 처음 본 목록을 그대로 쓴다.
  List<SpinSlot>? _playing;

  /// 대결에서 응원하는 선수를 직접 움직인다. 한 판만.
  bool _direct = false;

  /// 직접 조종이 열린 주. 체험에서는 늘 열려 있어 부모가 먼저 보여 줄 수 있다.
  ({bool open, DateTime? week}) get _secret {
    if (widget.game != HeartGame.duel) return (open: false, week: null);
    if (ref.watch(practiceProvider) != null) return (open: true, week: null);
    final week = fullDiaryWeek(
      ref
          .watch(storiesProvider(widget.childId))
          .where((s) => s.kind == StoryKind.english)
          .map((s) => s.date),
      DateTime.now(),
    );
    if (week == null) return (open: false, week: null);
    final used = HeartService.directId(widget.childId, week);
    final notes = ref.watch(heartNotesProvider(widget.childId)).valueOrNull;
    return (open: notes != null && notes.every((n) => n.id != used), week: week);
  }

  void _found() {
    setState(() => _direct = true);
    showCheer(
      context,
      small: '비밀 조종기를 찾았다!',
      big: '이번엔 네가 직접 움직여',
      extra: Text(
        '친구마다 선물을 하나씩 들고 있어.\n끝까지 남은 친구의 선물을 받아!\n\n맵을 끌면 움직이고, 쏘는 건 알아서 해.',
        textAlign: TextAlign.center,
        style: lifeText(AppText.body, color: LifeColors.sub),
      ),
    );
  }

  Future<void> _play(List<SpinSlot> slots, DateTime? secretWeek) async {
    setState(() => _playing = slots);
    int? index;
    String? saved;
    final direct = _direct;
    final ok = await heartTry(context, () async {
      index = await ref
          .read(heartServiceProvider)
          .spin(
            widget.childId,
            by: editorName(ref),
            game: widget.game.name,
            games: _allGames,
            saved: (id) => saved = id,
          );
      if (direct && secretWeek != null) {
        await ref
            .read(heartServiceProvider)
            .useDirect(widget.childId, secretWeek, by: editorName(ref));
      }
    });
    if (!mounted) return;
    if (!ok || index == null || index! >= slots.length) return setState(() => _playing = null);
    HapticFeedback.mediumImpact();
    // 작은 화면에서 아래로 내려 누른 때에도 게임판이 다 보이게 올린다.
    if (_stage.currentContext case final c? when c.mounted) {
      Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 250));
    }
    // 도중에 나가면 false. 결과는 이미 저장돼 있다.
    final shown = await _stage.currentState?.play(index!) ?? false;
    if (!shown || !mounted) return;
    // 직접 한 판은 이긴 친구가 든 선물을 받는다.
    final won = direct ? _stage.currentState?.won : null;
    if (won != null && saved != null) {
      await ref.read(heartServiceProvider).changeSpin(saved!, slots[won], by: editorName(ref));
      if (!mounted) return;
    }
    HapticFeedback.heavyImpact();
    final slot = slots[won ?? index!];
    await showCheer(
      context,
      small: '${widget.game.title}에서 나왔어!',
      big: slot.title,
      extra: Text(
        slot.discount > 0 ? '쿠폰함에 넣어 뒀어. 소원을 신청할 때 쓸 수 있어.' : '쿠폰함에 넣어 뒀어. 쓰고 싶을 때 부탁해 봐!',
        textAlign: TextAlign.center,
        style: lifeText(AppText.body, color: LifeColors.sub),
      ),
    );
    if (!mounted) return;
    setState(() {
      _playing = null;
      _direct = false;
      _ready = widget.game.pickFirst == null;
      _stage = GlobalKey<GameStageState>(); // 새 판
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final gifts = ref.watch(spinGiftsProvider).valueOrNull;
    if (gifts == null) return HeartSubPage(title: game.title, child: const SizedBox.shrink());
    final slots = _playing ?? HeartService.spinSlots(gifts);
    final left = _leftOf(ref, widget.childId);
    final busy = _playing != null;
    final secret = _secret;
    final played = _playedOf(ref, widget.childId, left).contains(game.name);
    final can = !busy && !played && _ready && !left.none && gifts.length >= HeartRules.spinMinGifts;
    return HeartSubPage(
      title: game.title,
      titleView: secret.open || _direct
          ? DuelTitle(
              game.title,
              open: true,
              onFound: () {
                if (!busy && !_direct) _found();
              },
            )
          : null,
      child: HeartBody(
        gap: AppGap.md,
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: IgnorePointer(
                ignoring: busy && !_direct,
                // 선물 수가 바뀌면 판도 새로 만든다.
                child: KeyedSubtree(
                  key: ValueKey(slots.length),
                  child: game.stage(
                    _stage,
                    slots,
                    (v) => setState(() => _ready = v),
                    characters: ref.watch(duelCharactersProvider),
                    stickers: ref.watch(stickerCountProvider(widget.childId)),
                    direct: _direct,
                  ),
                ),
              ),
            ),
          ),
          PillButton(
            busy
                ? '두근두근…'
                : left.none
                ? '월요일에 다시 열려'
                : played
                ? '이제 다른 게임을 해 봐'
                : !_ready
                ? game.pickFirst!
                : _direct
                ? '직접 대결하기!'
                : game.go,
            onPressed: can ? () => _play(slots, secret.week) : null,
          ),
          Text(
            left.none
                ? '이번 주 게임을 다 했어'
                : left.free
                ? '체험이라 몇 번이든 할 수 있어'
                : '${left.text} 남았어',
            textAlign: TextAlign.center,
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
          if (!_direct) _Prizes(slots),
        ],
      ),
    );
  }
}
