import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

// 캐릭터가 크게 나와서 움직이고 말하는 부품. 하트 친구와 용돈 캐릭터가 같이 쓴다.
// 스킨 그림도 한 장짜리라, 그림을 바꾸지 않고 뛰고 돌고 흔드는 것으로 움직인다.

/// [turn]은 몇 번째 동작인지. 표정이나 자세를 바꾸는 데 쓴다.
typedef FigureBuilder = Widget Function(int turn, double size);

enum _Act { hop, spin, wiggle, zoom }

/// 아래에서 튀어 올라오고, 누르면 그때마다 다른 동작을 하는 캐릭터.
class ActingFigure extends StatefulWidget {
  const ActingFigure(this.figure, {super.key, required this.size, this.onTap});
  final FigureBuilder figure;
  final double size;

  /// 눌러서 다음 동작을 시작할 때마다 부른다.
  final ValueChanged<int>? onTap;

  @override
  State<ActingFigure> createState() => _ActingFigureState();
}

class _ActingFigureState extends State<ActingFigure> with TickerProviderStateMixin {
  late final _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final _act = AnimationController(vsync: this, duration: const Duration(milliseconds: 760));
  int _turn = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else {
      _enter.forward().whenComplete(() {
        if (mounted) _act.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _act.dispose();
    super.dispose();
  }

  void _tap() {
    HapticFeedback.mediumImpact();
    setState(() => _turn++);
    if (!MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
      _act.forward(from: 0);
    }
    widget.onTap?.call(_turn);
  }

  Matrix4 _pose() {
    final t = _act.value, wave = sin(pi * t), s = widget.size;
    final m = Matrix4.identity();
    if (!_act.isAnimating) return m;
    switch (_Act.values[_turn % _Act.values.length]) {
      case _Act.hop: // 두 번 뛴다. 땅에 닿을 때 살짝 납작해진다.
        final up = sin(pi * 2 * t).abs();
        return m
          ..translateByDouble(0, -s * 0.22 * up * (1 - t * 0.4), 0, 1)
          ..scaleByDouble(1.08 - 0.12 * up, 0.92 + 0.12 * up, 1, 1);
      case _Act.spin: // 뛰면서 한 바퀴
        return m
          ..setEntry(3, 2, 0.0012)
          ..translateByDouble(0, -s * 0.18 * wave, 0, 1)
          ..rotateY(2 * pi * Curves.easeInOut.transform(t));
      case _Act.wiggle:
        return m..rotateZ(sin(pi * 6 * t) * 0.2 * (1 - t));
      case _Act.zoom:
        final z = 1 + 0.32 * wave;
        return m..scaleByDouble(z, z, 1, 1);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '친구',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_enter, _act]),
        child: widget.figure(_turn, widget.size),
        builder: (_, child) {
          final v = Curves.easeOutBack.transform(_enter.value);
          return Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..translateByDouble(0, widget.size * 0.8 * (1 - v), 0, 1)
              ..scaleByDouble(0.3 + 0.7 * v, 0.3 + 0.7 * v, 1, 1),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: _pose(),
              child: child,
            ),
          );
        },
      ),
    ),
  );
}

/// 블록 조각이 한 번 터진다. 터진 뒤에는 아무것도 남지 않는다.
class BlockBurst extends StatelessWidget {
  const BlockBurst({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1300),
          builder: (_, t, child) =>
              CustomPaint(foregroundPainter: _BurstPainter(t), child: child),
          child: child,
        );
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter(this.t);
  final double t;

  static const _colors = [
    LifeColors.heart,
    LifeColors.fire,
    LifeColors.lav,
    Color(0xFFFFD84D),
    Color(0xFF5CC46B),
    Color(0xFF4DA8F0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final random = Random(7);
    final from = Offset(size.width / 2, size.height * 0.6);
    for (var i = 0; i < 30; i++) {
      final angle = -pi * (0.05 + 0.9 * random.nextDouble());
      final far = size.width * (0.45 + 0.5 * random.nextDouble());
      final side = 6 + random.nextDouble() * 9;
      final go = Curves.easeOutCubic.transform(t);
      final at = from + Offset(cos(angle) * far * go, sin(angle) * far * go + size.height * 0.5 * t * t);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(t * 6 * (random.nextDouble() - 0.5));
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: side, height: side),
        Paint()..color = _colors[i % _colors.length].withValues(alpha: min(1, (1 - t) * 2.5)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// 말풍선
class SpeechBubble extends StatelessWidget {
  const SpeechBubble(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Material(
        color: Colors.white,
        elevation: 6,
        shadowColor: Colors.black38,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Semantics(
            liveRegion: true,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: AppText.numSm,
                fontWeight: FontWeight.w900,
                color: LifeColors.ink,
                height: 1.35,
              ),
            ),
          ),
        ),
      ),
      CustomPaint(size: const Size(24, 12), painter: _TailPainter()),
    ],
  );
}

class _TailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = Colors.white,
  );

  @override
  bool shouldRepaint(_TailPainter old) => false;
}

OverlayEntry? _now;

/// 캐릭터가 화면 아래에서 크게 튀어나와 말하고 저절로 들어간다.
/// 뒤 화면은 그대로 누를 수 있고, 캐릭터를 누르면 다른 동작과 [lines]의 다음 말을 한다.
/// 이미 나와 있으면 새로 바꾼다.
void popCharacter(
  BuildContext context, {
  required FigureBuilder figure,
  required List<String> lines,
  bool burst = true,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  hideCharacter();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _PopStage(
      figure: figure,
      lines: lines,
      burst: burst,
      onGone: () {
        if (_now == entry) hideCharacter();
      },
      onDispose: () {
        if (_now == entry) _now = null;
      },
    ),
  );
  overlay.insert(_now = entry);
}

/// 나와 있는 캐릭터를 바로 치운다.
void hideCharacter() {
  final entry = _now;
  _now = null;
  entry
    ?..remove()
    ..dispose();
}

class _PopStage extends StatefulWidget {
  const _PopStage({
    required this.figure,
    required this.lines,
    required this.burst,
    required this.onGone,
    required this.onDispose,
  });
  final FigureBuilder figure;
  final List<String> lines;
  final bool burst;
  final VoidCallback onGone, onDispose;

  @override
  State<_PopStage> createState() => _PopStageState();
}

class _PopStageState extends State<_PopStage> with SingleTickerProviderStateMixin {
  // 움직임을 꺼 둔 폰에서도 읽을 시간은 같아야 한다.
  late final _life = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
    animationBehavior: AnimationBehavior.preserve,
  );
  int _turn = 0;

  @override
  void initState() {
    super.initState();
    _life.forward().whenComplete(widget.onGone);
  }

  @override
  void dispose() {
    _life.dispose();
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    // 작은 폰(360×740)의 오늘 화면에서도 할 일 두 줄은 가리지 않는 크기
    final size = min(screen.width * 0.6, screen.height * 0.26).clamp(120.0, 300.0);
    final calm = MediaQuery.disableAnimationsOf(context);
    return Positioned(
      left: 16,
      right: 16,
      // 아래 메뉴는 가리지 않는다.
      bottom: MediaQuery.paddingOf(context).bottom + 72,
      child: AnimatedBuilder(
        animation: _life,
        builder: (_, child) {
          final out = ((_life.value - 0.9) / 0.1).clamp(0.0, 1.0);
          return Opacity(
            opacity: 1 - out,
            child: Transform.translate(
              offset: Offset(0, calm ? 0 : size * 0.6 * out * out),
              child: child,
            ),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IgnorePointer(child: SpeechBubble(widget.lines[_turn % widget.lines.length])),
            _burst(
              ActingFigure(
                widget.figure,
                size: size,
                onTap: (turn) {
                  setState(() => _turn = turn);
                  _life.forward(from: 0).whenComplete(widget.onGone);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _burst(Widget child) => widget.burst ? BlockBurst(child: child) : child;
}
