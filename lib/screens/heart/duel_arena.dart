import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/duel_cast.dart';
import '../../services/duel.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'duel_stage.dart';
import 'game_stages.dart';
import 'heart_widgets.dart';

enum _Step { play, again, pick, choose }

/// 직접 움직이는 대결. 가로 전체 화면에서 두 판까지 하고, 나온 선물 가운데 하나만 갖는다.
/// 고른 칸을 돌려준다. 첫 판 도중에 나가면 null(먼저 뽑아 둔 선물을 그대로 받는다).
class DuelArenaPage extends StatefulWidget {
  const DuelArenaPage({
    super.key,
    required this.slots,
    required this.characters,
    required this.stickers,
    required this.mine,
    required this.held,
    required this.level,
    required this.keep,
  });
  final List<SpinSlot> slots;
  final List<DuelCharacter> characters;
  final int stickers;
  final String mine;

  /// 친구마다 든 선물. 두 판 모두 같다.
  final Map<String, int> held;
  final DuelLevel level;

  /// 첫 판의 선물을 바로 저장한다. 둘째 판을 하다 앱이 꺼져도 잃지 않는다.
  final Future<void> Function(int slot) keep;

  @override
  State<DuelArenaPage> createState() => _DuelArenaPageState();
}

class _DuelArenaPageState extends State<DuelArenaPage> {
  var _stage = GlobalKey<GameStageState>();
  var _step = _Step.play;
  bool _asking = false;
  int? _first, _second;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(const []);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _play() async {
    if (!mounted) return;
    setState(() => _step = _Step.play);
    final stage = _stage.currentState!;
    if (!await stage.play(0) || !mounted) return;
    HapticFeedback.heavyImpact();
    final won = stage.won!;
    if (_first != null) {
      return setState(() {
        _second = won;
        _step = _Step.choose;
      });
    }
    setState(() {
      _first = won;
      _step = _Step.again;
    });
    await widget.keep(won);
  }

  void _again() => setState(() {
    _stage = GlobalKey<GameStageState>(); // 새 판
    _step = _Step.pick;
  });

  Future<void> _leave() async {
    if (_step == _Step.again) return Navigator.of(context).pop(_first);
    if (_step == _Step.choose || _asking) return;
    setState(() => _asking = true);
    final out = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('그만하고 나갈까?'),
        content: Text(_first == null ? '선물은 뽑기로 하나 정해져.' : '첫 판에서 나온 선물을 받아.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('나가기')),
          FilledButton(onPressed: () => Navigator.pop(c, false), child: const Text('계속하기')),
        ],
      ),
    );
    if (!mounted) return;
    // 묻는 동안에는 판이 멈춰 있어 단계가 바뀌지 않는다.
    out == true ? Navigator.of(context).pop(_first) : setState(() => _asking = false);
  }

  Widget _gift(int slot, {VoidCallback? onTap}) => SizedBox(
    width: 148,
    child: LifeCard(
      color: LifeColors.warm,
      padding: const EdgeInsets.all(AppGap.md),
      onTap: onTap,
      child: Column(
        children: [
          PixelIcon(widget.slots[slot].icon, size: 48),
          const SizedBox(height: AppGap.sm),
          Text(
            keepWords(widget.slots[slot].title),
            semanticsLabel: widget.slots[slot].title,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: lifeText(AppText.title, weight: FontWeight.w900),
          ),
        ],
      ),
    ),
  );

  Widget _board(String title, String hint, List<Widget> children) => ColoredBox(
    color: Colors.black54,
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppGap.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: LifeCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: lifeText(AppText.numSm, weight: FontWeight.w900),
                  ),
                  const SizedBox(height: AppGap.xs),
                  Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: lifeText(AppText.body, color: LifeColors.sub),
                  ),
                  const SizedBox(height: AppGap.md),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget? _over() {
    final first = _first, second = _second;
    void take(int slot) => Navigator.of(context).pop(slot);
    if (_step == _Step.again && first != null) {
      return _board('첫 판 선물이야!', '한 판 더 하면 둘 중에 하나를 고를 수 있어.', [
        _gift(first),
        const SizedBox(height: AppGap.md),
        Row(
          children: [
            Expanded(child: PillButton('이걸로 할래', dark: false, onPressed: () => take(first))),
            const SizedBox(width: AppGap.sm),
            Expanded(child: PillButton('한 판 더!', onPressed: _again)),
          ],
        ),
      ]);
    }
    if (_step != _Step.choose || first == null || second == null) return null;
    if (first == second) {
      return _board('두 판 다 같은 선물이네!', '이 선물을 받아.', [
        _gift(first),
        const SizedBox(height: AppGap.md),
        PillButton('좋아!', onPressed: () => take(first)),
      ]);
    }
    return _board('하나만 골라!', '갖고 싶은 선물을 눌러.', [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: _gift(first, onTap: () => take(first))),
          const SizedBox(width: AppGap.md),
          Flexible(child: _gift(second, onTap: () => take(second))),
        ],
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (did, _) {
      if (!did) _leave();
    },
    child: Theme(
      data: heartTheme,
      child: Scaffold(
        backgroundColor: const Color(0xFF7DB765),
        body: Stack(
          fit: StackFit.expand,
          children: [
            DuelStage(
              key: _stage,
              slots: widget.slots,
              onReady: (_) {},
              characters: widget.characters,
              stickers: widget.stickers,
              direct: true,
              wide: true,
              paused: _asking,
              mine: widget.mine,
              held: widget.held,
              level: widget.level,
              onStart: _step == _Step.pick ? _play : null,
            ),
            if (_step == _Step.play || _step == _Step.pick)
              SafeArea(
                minimum: const EdgeInsets.all(AppGap.sm),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: IconButton.filled(
                    tooltip: '나가기',
                    style: IconButton.styleFrom(backgroundColor: const Color(0xCC302343)),
                    onPressed: _leave,
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
              ),
            ?_over(),
          ],
        ),
      ),
    ),
  );
}
