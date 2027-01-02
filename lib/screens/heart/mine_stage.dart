import 'dart:async';
import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../../services/mine.dart';
import '../../theme/app_theme.dart';
import 'heart_widgets.dart';
import 'game_stages.dart';

/// 보물 광산: 블록을 두드리고 문질러 깨면 폭탄과 번개가 이어 터지고,
/// 힘이 다 차면 대폭발 뒤에 보물 상자가 나온다. 선물은 시작할 때 이미 정해져 있다.
class MineStage extends GameStage {
  const MineStage({super.key, required super.slots, required super.onReady});

  @override
  GameStageState createState() => _MineStageState();
}

class _MineStageState extends GameStageState<MineStage> {
  final _game = MineGame(Random());
  final _fx = _Effects();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Completer<bool>? _end;
  DateTime _buzzed = DateTime(0);
  final _fingers = <int, (int, int)>{};

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  Future<bool> play(int index) {
    if (calm) {
      // 움직임을 줄인 폰에서는 바로 상자를 보여 준다.
      _game
        ..phase = MinePhase.open
        ..time = 1.2;
    } else {
      _game.start();
    }
    _end = Completer<bool>();
    _last = Duration.zero;
    _ticker.start();
    setState(() {});
    return _end!.future;
  }

  void _tick(Duration now) {
    // 앱이 잠깐 멈췄다 와도 한꺼번에 건너뛰지 않는다.
    final dt = min(.05, (now - _last).inMicroseconds / 1e6);
    _last = now;
    _game.step(dt);
    for (final e in _game.events) {
      _fx.add(e, _game);
      _buzz(e);
    }
    _game.events.clear();
    _fx.step(dt);
    if (_game.phase != MinePhase.done) return;
    _ticker.stop();
    if (!_end!.isCompleted) _end!.complete(mounted);
  }

  void _buzz(MineEvent e) {
    final now = DateTime.now();
    if (now.difference(_buzzed).inMilliseconds < 70) return;
    _buzzed = now;
    switch (e) {
      case MineBoom(:final size) when size > 3:
        HapticFeedback.heavyImpact();
      case MineBoom():
        HapticFeedback.mediumImpact();
      case MineBreak():
        HapticFeedback.lightImpact();
      case MineHit():
        HapticFeedback.selectionClick();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    if (_end case final e? when !e.isCompleted) e.complete(false);
    _fx.dispose();
    super.dispose();
  }

  void _touch(PointerEvent e, double cell, {required bool down}) {
    final x = e.localPosition.dx / cell, y = e.localPosition.dy / cell - _hud;
    final at = (x.floor(), y.floor());
    // 문지를 때는 새 칸에 들어갈 때만 한 번 친다. 상자는 두드려야 한다.
    if (!down && (_fingers[e.pointer] == at || _game.phase == MinePhase.chest)) return;
    _fingers[e.pointer] = at;
    _game.hit(x, y);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final cell = box.maxWidth / MineGame.cols;
      final playing = _end != null;
      return Semantics(
        label: '보물 광산. 블록을 두드리거나 문질러서 깨요.',
        child: RawGestureDetector(
          // 문지르는 동안 화면이 같이 움직이지 않게 손가락을 바로 잡는다.
          gestures: {
            if (playing)
              EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                EagerGestureRecognizer.new,
                (_) {},
              ),
          },
          child: Listener(
            onPointerDown: playing ? (e) => _touch(e, cell, down: true) : null,
            onPointerMove: playing ? (e) => _touch(e, cell, down: false) : null,
            onPointerUp: (e) => _fingers.remove(e.pointer),
            onPointerCancel: (e) => _fingers.remove(e.pointer),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: RepaintBoundary(
                child: CustomPaint(
                  key: const Key('mine'),
                  size: Size(box.maxWidth, cell * (MineGame.rows + _hud)),
                  painter: _MinePainter(
                    _game,
                    _fx,
                    calm: calm,
                    font: DefaultTextStyle.of(context).style,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// 위쪽 힘 막대의 높이(칸)
const _hud = .95;

const _gems = [
  Color(0xFF45C8F0),
  Color(0xFFFF6FA5),
  Color(0xFF58D07A),
  Color(0xFFFFC83D),
  Color(0xFFA678F2),
];

class _Bit {
  _Bit(this.x, this.y, this.dx, this.dy, this.size, this.color, this.life) : full = life;
  double x, y, life;
  final double dx, size, full;
  double dy;
  final Color color;
}

class _Word {
  _Word(this.text, this.x, this.y, this.size, this.color);
  final String text;
  final double x, y, size;
  final Color color;
  double age = 0;
}

/// 튀는 조각, 폭발 고리, 글자, 화면 흔들림
class _Effects extends ChangeNotifier {
  final random = Random();
  final bits = <_Bit>[];
  final booms = <(MineBoom, double)>[];
  final words = <_Word>[];
  double shake = 0, punch = 0, flash = 0, clock = 0;

  static const _cheers = {10: '좋아!', 25: '신난다!', 60: '멋지다!', 120: '엄청나!', 200: '전설이야!'};

  void _spray(double x, double y, int n, double speed, Color Function(int) color) {
    for (var i = 0; i < n && bits.length < 320; i++) {
      final a = random.nextDouble() * 2 * pi, v = speed * (.3 + random.nextDouble());
      bits.add(
        _Bit(
          x,
          y,
          cos(a) * v,
          sin(a) * v - speed * .5,
          .07 + random.nextDouble() * .13,
          color(i),
          .45 + random.nextDouble() * .5,
        ),
      );
    }
  }

  void add(MineEvent e, MineGame g) {
    switch (e) {
      case MineHit(:final x, :final y):
        punch = 1;
        final chest = g.phase == MinePhase.chest || g.phase == MinePhase.open;
        shake = max(shake, chest ? .12 : .03);
        _spray(x, y, chest ? 16 : 4, chest ? 6 : 3, (i) => chest ? _gems[i % 5] : Colors.white);
      case MineBreak(:final x, :final y, :final block):
        punch = 1;
        final gem = block.kind == MineKind.gem;
        final c = gem ? _gems[block.look % 5] : _MinePainter.base(block.kind);
        _spray(
          x,
          y,
          gem ? 9 : 6,
          gem ? 5 : 3.5,
          (i) => i.isEven ? c : Color.lerp(c, Colors.white, .5)!,
        );
        if (_cheers[g.combo] case final cheer?) {
          words.add(_Word(cheer, MineGame.cols / 2, 2.4, 1, _gems[g.combo % 5]));
        }
      case MineBoom(:final x, :final y, :final size):
        booms.add((e, 0));
        final big = size > 3;
        shake = max(shake, big ? .32 : .13);
        if (big) flash = 1;
        _spray(x, y, big ? 110 : 20, big ? 11 : 7, (i) => i.isEven ? _gems[i % 5] : Colors.white);
        words.add(
          big
              ? _Word(
                  g.phase == MinePhase.open ? '짠!!' : '대폭발!!',
                  MineGame.cols / 2,
                  g.phase == MinePhase.open ? 1.3 : 3,
                  1.5,
                  _gems[3],
                )
              : _Word(e.cross ? '찌릿!' : '펑!', x, y, .62, e.cross ? _gems[3] : Colors.white),
        );
    }
  }

  void step(double dt) {
    clock += dt;
    shake = max(0, shake - dt * .55);
    punch = max(0, punch - dt * 6);
    flash = max(0, flash - dt * 2.2);
    for (final b in bits) {
      b
        ..x += b.dx * dt
        ..y += b.dy * dt
        ..dy += 15 * dt
        ..life -= dt;
    }
    bits.removeWhere((b) => b.life <= 0);
    for (var i = booms.length - 1; i >= 0; i--) {
      final (e, t) = booms[i];
      t + dt > .5 ? booms.removeAt(i) : booms[i] = (e, t + dt);
    }
    for (final w in words) {
      w.age += dt;
    }
    words.removeWhere((w) => w.age > .9);
    notifyListeners();
  }
}

class _MinePainter extends CustomPainter {
  _MinePainter(this.g, this.fx, {required this.calm, required this.font}) : super(repaint: fx);
  final MineGame g;
  final _Effects fx;
  final bool calm;

  /// 화면의 다른 글과 같은 글꼴
  final TextStyle font;

  static Color base(MineKind k) => switch (k) {
    MineKind.dirt => const Color(0xFFA9744A),
    MineKind.stone => const Color(0xFF8D93A8),
    MineKind.gem => const Color(0xFF59607C),
    MineKind.bomb => const Color(0xFFE4573D),
    MineKind.bolt => const Color(0xFF6B4BC4),
  };

  /// [fit]보다 넓은 글은 줄이고, 화면 밖으로 나가지 않게 옮긴다.
  void _text(
    Canvas c,
    String s,
    Offset at,
    double size,
    Color color, {
    double alpha = 1,
    double? fit,
  }) {
    for (final edge in [true, false]) {
      final style = font.merge(lifeText(size, weight: FontWeight.w800, height: 1.1));
      final p = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: style.fontFamily,
            fontFamilyFallback: style.fontFamilyFallback,
            fontSize: size,
            fontWeight: FontWeight.w800,
            foreground: Paint()
              ..color = (edge ? const Color(0xFF2B2140) : color).withValues(alpha: alpha)
              ..style = edge ? PaintingStyle.stroke : PaintingStyle.fill
              ..strokeWidth = size * .2
              ..strokeJoin = StrokeJoin.round,
          ),
        ),
      )..layout();
      final width = p.width;
      if (fit != null && width > fit * .94) {
        p.dispose();
        return _text(c, s, at, size * fit * .92 / width, color, alpha: alpha, fit: fit);
      }
      final x = fit == null ? at.dx : at.dx.clamp(width / 2, fit - width / 2);
      p.paint(c, Offset(x - width / 2, at.dy - p.height / 2));
      p.dispose();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / MineGame.cols;
    final fever = g.fever;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: fever
              ? const [Color(0xFF7A3E9D), Color(0xFFE0762E)]
              : const [Color(0xFF3A3157), Color(0xFF1E1B33)],
        ).createShader(Offset.zero & size),
    );
    canvas.save();
    if (!calm && fx.shake > 0) {
      canvas.translate(sin(fx.clock * 71) * fx.shake * cell, cos(fx.clock * 53) * fx.shake * cell);
    }
    canvas
      ..translate(0, _hud * cell)
      ..scale(cell);

    if (g.phase == MinePhase.ready || g.phase == MinePhase.dig) {
      canvas
        ..save()
        ..clipRect(const Rect.fromLTRB(-1, 0, MineGame.cols + 1, MineGame.rows + 1));
      for (var c = 0; c < MineGame.cols; c++) {
        for (final b in g.columns[c]) {
          if (b.y > -1) _block(canvas, c.toDouble(), b.y, b);
        }
      }
      canvas.restore();
    } else if (g.phase != MinePhase.blast) {
      _rays(canvas);
      _chest(canvas);
    }
    for (final (e, t) in fx.booms) {
      _boom(canvas, e, t / .5);
    }
    for (final b in fx.bits) {
      canvas.drawRect(
        Rect.fromCenter(center: Offset(b.x, b.y), width: b.size, height: b.size),
        Paint()..color = b.color.withValues(alpha: min(1, b.life / b.full * 1.6)),
      );
    }
    canvas.restore();

    for (final w in fx.words) {
      final pop = Curves.elasticOut.transform(min(1, w.age / .45));
      _text(
        canvas,
        w.text,
        Offset(w.x.clamp(.6, MineGame.cols - .6) * cell, (w.y + _hud - w.age * .6) * cell),
        max(1, w.size * cell * .8 * (.4 + .6 * pop)),
        w.color,
        alpha: w.age > .6 ? max(0, (.9 - w.age) / .3) : 1,
        fit: size.width,
      );
    }
    _top(canvas, size, cell);
    if (!calm && fx.flash > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Colors.white.withValues(alpha: fx.flash * .55),
      );
    }
  }

  /// 힘 막대, 보석 수, 콤보
  void _top(Canvas canvas, Size size, double cell) {
    final bar = RRect.fromLTRBR(
      cell * .2,
      cell * .2,
      size.width - cell * 1.45,
      cell * .72,
      Radius.circular(cell * .26),
    );
    canvas.drawRRect(bar, Paint()..color = const Color(0x66000000));
    final full = g.phase == MinePhase.ready || g.phase == MinePhase.dig ? g.power : 1.0;
    if (full > 0) {
      canvas
        ..save()
        ..clipRRect(bar)
        ..drawRect(
          Rect.fromLTRB(bar.left, bar.top, bar.left + bar.width * full, bar.bottom),
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFFFE27A), Color(0xFFFF9A3D), Color(0xFFFF5C7A)],
            ).createShader(bar.outerRect),
        )
        ..restore();
    }
    final label = switch (g.phase) {
      MinePhase.ready => '가득 차면 대폭발!',
      MinePhase.dig => g.fever ? '신나는 시간! 두 배로 펑펑' : '블록을 두드리고 문질러!',
      MinePhase.blast => '대폭발!',
      MinePhase.chest => '상자를 마구 두드려!',
      _ => '열렸다!',
    };
    _text(canvas, label, bar.center, cell * .27, Colors.white);
    final gem = Offset(size.width - cell * 1.1, bar.center.dy);
    _gem(canvas, gem, cell * .2, _gems[0]);
    _text(
      canvas,
      '${g.gems}',
      gem + Offset(cell * .6, 0),
      cell * .32,
      Colors.white,
      fit: size.width,
    );
    if (g.phase == MinePhase.dig && g.combo >= 3) {
      _text(
        canvas,
        '${g.combo} 콤보',
        Offset(size.width / 2, cell * 1.35),
        cell * (min(.75, .42 + g.combo * .008) + .12 * fx.punch),
        g.fever ? _gems[3] : Colors.white,
      );
    }
  }

  void _gem(Canvas canvas, Offset at, double r, Color color) {
    final p = Path()
      ..moveTo(at.dx - r * .6, at.dy - r)
      ..lineTo(at.dx + r * .6, at.dy - r)
      ..lineTo(at.dx + r, at.dy - r * .35)
      ..lineTo(at.dx, at.dy + r)
      ..lineTo(at.dx - r, at.dy - r * .35)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - r * .6, at.dy - r)
        ..lineTo(at.dx + r * .05, at.dy - r)
        ..lineTo(at.dx - r * .35, at.dy - r * .35)
        ..lineTo(at.dx - r, at.dy - r * .35)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: .7),
    );
    canvas.drawPath(
      Path()
        ..moveTo(at.dx + r, at.dy - r * .35)
        ..lineTo(at.dx, at.dy + r)
        ..lineTo(at.dx + r * .35, at.dy - r * .35)
        ..close(),
      Paint()..color = const Color(0x33000000),
    );
  }

  void _block(Canvas canvas, double x, double y, MineBlock b) {
    const gap = .03;
    final color = base(b.kind);
    final r = Rect.fromLTRB(x + gap, y + gap, x + 1 - gap, y + 1 - gap);
    final paint = Paint()..color = color;
    canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(.1)), paint);
    // 도트 무늬
    for (var i = 0; i < 5; i++) {
      final h = (b.look >> i) * 7 + i * 13;
      paint.color = (i.isEven ? Colors.white : Colors.black).withValues(alpha: .13);
      canvas.drawRect(
        Rect.fromLTWH(x + .1 + (h % 5) * .16, y + .1 + (h ~/ 5 % 5) * .16, .16, .16),
        paint,
      );
    }
    canvas
      ..drawRect(Rect.fromLTWH(x + .08, y + gap, .84, .07), paint..color = const Color(0x55FFFFFF))
      ..drawRect(Rect.fromLTWH(x + .08, y + .9, .84, .07), paint..color = const Color(0x44000000));
    final mid = Offset(x + .5, y + .5);
    switch (b.kind) {
      case MineKind.gem:
        _gem(canvas, mid, .3 + .015 * sin(fx.clock * 5 + b.look), _gems[b.look % 5]);
      case MineKind.bomb:
        final beat = 1 + .06 * sin(fx.clock * 9 + b.look);
        canvas
          ..drawCircle(
            mid + const Offset(0, .05),
            .27 * beat,
            paint..color = const Color(0xFF2B2140),
          )
          ..drawCircle(mid + const Offset(-.09, -.05), .06, paint..color = Colors.white70)
          ..drawLine(
            mid + const Offset(.12, -.18),
            mid + const Offset(.24, -.32),
            Paint()
              ..color = const Color(0xFFFFE9C9)
              ..strokeWidth = .07,
          )
          ..drawCircle(mid + const Offset(.26, -.34), .07 * beat, paint..color = _gems[3]);
      case MineKind.bolt:
        final bolt = Path()
          ..moveTo(x + .58, y + .14)
          ..lineTo(x + .26, y + .56)
          ..lineTo(x + .47, y + .56)
          ..lineTo(x + .4, y + .87)
          ..lineTo(x + .74, y + .42)
          ..lineTo(x + .53, y + .42)
          ..close();
        canvas.drawPath(bolt, paint..color = const Color(0xFFFFE04D));
      case MineKind.stone when b.hp == 1:
        final crack = Path()
          ..moveTo(x + .5, y + .1)
          ..lineTo(x + .42, y + .4)
          ..lineTo(x + .6, y + .55)
          ..lineTo(x + .48, y + .9)
          ..moveTo(x + .42, y + .4)
          ..lineTo(x + .14, y + .5)
          ..moveTo(x + .6, y + .55)
          ..lineTo(x + .88, y + .5);
        canvas.drawPath(
          crack,
          Paint()
            ..color = const Color(0xFF2B2140)
            ..style = PaintingStyle.stroke
            ..strokeWidth = .06,
        );
      case MineKind.stone || MineKind.dirt:
    }
  }

  void _boom(Canvas canvas, MineBoom e, double t) {
    final fade = 1 - t;
    if (e.cross) {
      final w = .5 * fade;
      final p = Paint()..color = const Color(0xFFFFF0A0).withValues(alpha: fade);
      canvas
        ..drawRect(Rect.fromLTRB(0, e.y - w, MineGame.cols.toDouble(), e.y + w), p)
        ..drawRect(Rect.fromLTRB(e.x - w, 0, e.x + w, MineGame.rows.toDouble()), p);
      return;
    }
    final r = e.size * Curves.easeOutCubic.transform(t);
    canvas
      ..drawCircle(
        Offset(e.x, e.y),
        r,
        Paint()..color = const Color(0xFFFFB13D).withValues(alpha: fade * .55),
      )
      ..drawCircle(
        Offset(e.x, e.y),
        r,
        Paint()
          ..color = Colors.white.withValues(alpha: fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .18 * fade + .02,
      );
  }

  double get _opened => g.phase == MinePhase.open || g.phase == MinePhase.done
      ? 1
      : g.chest / MineGame.chestHits * .7;

  void _rays(Canvas canvas) {
    const at = Offset(MineGame.cols / 2, MineGame.rows / 2);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFE27A).withValues(alpha: .25 + .6 * _opened),
          const Color(0x00FFE27A),
        ],
      ).createShader(Rect.fromCircle(center: at, radius: 5));
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6 + fx.clock * .7;
      final w = .05 + .13 * _opened;
      canvas.drawPath(
        Path()
          ..moveTo(at.dx, at.dy)
          ..lineTo(at.dx + cos(a - w) * 5, at.dy + sin(a - w) * 5)
          ..lineTo(at.dx + cos(a + w) * 5, at.dy + sin(a + w) * 5)
          ..close(),
        paint,
      );
    }
  }

  void _chest(Canvas canvas) {
    final open = g.phase == MinePhase.open || g.phase == MinePhase.done;
    final drop = open || calm ? 1.0 : Curves.bounceOut.transform(min(1, g.time / .7));
    canvas
      ..save()
      ..translate(MineGame.cols / 2, MineGame.rows / 2 - 5 * (1 - drop))
      ..rotate(calm || open ? 0 : sin(fx.clock * 47) * .1 * fx.punch)
      ..scale(1.15 + .05 * g.chest + (calm ? 0 : .12 * fx.punch));
    const ink = Color(0xFF302343);
    final p = Paint();
    void box(double l, double t, double w, double h, Color c) =>
        canvas.drawRect(Rect.fromLTWH(l, t, w, h), p..color = c);
    // 몸통
    box(-1.1, 0, 2.2, 1.05, ink);
    box(-1, .08, 2, .87, const Color(0xFFB9743A));
    box(-1, .7, 2, .25, const Color(0xFF94562A));
    for (final x in [-1.0, .78]) {
      box(x, .08, .22, .87, _gems[3]);
    }
    if (open) {
      // 열린 뚜껑과 가득한 보석
      box(-1.1, -1.25, 2.2, .55, ink);
      box(-1, -1.17, 2, .4, const Color(0xFFD08A48));
      box(-1, -.35, 2, .4, const Color(0xFFFFF3B8));
      for (var i = 0; i < 7; i++) {
        _gem(canvas, Offset(-.84 + i * .28, -.12 - (i.isOdd ? .2 : 0)), .24, _gems[i % 5]);
      }
    } else {
      final gap = .05 * g.chest;
      if (gap > 0) box(-.95, -.02 - gap, 1.9, gap + .06, const Color(0xFFFFF3B8));
      canvas.translate(0, -gap);
      box(-1.1, -.72, 2.2, .74, ink);
      box(-1, -.64, 2, .58, const Color(0xFFD08A48));
      box(-1, -.64, 2, .14, const Color(0xFFE8AE6C));
      for (final x in [-1.0, .78]) {
        box(x, -.64, .22, .58, _gems[3]);
      }
      box(-.24, -.2, .48, .5, ink);
      box(-.16, -.12, .32, .34, _gems[3]);
      box(-.05, -.02, .1, .16, ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MinePainter old) => old.g != g;
}
