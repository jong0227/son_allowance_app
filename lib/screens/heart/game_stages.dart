import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

/// 게임 한 판의 그림. 결과는 이미 정해져 있고([GameStageState.play]의 index),
/// 무엇을 골랐든 같은 확률이 되도록 선물 자리를 섞는다.
abstract class GameStage extends StatefulWidget {
  const GameStage({super.key, required this.slots, required this.onReady});
  final List<SpinSlot> slots;

  /// 줄이나 상자를 골라 시작할 수 있게 되면 true
  final ValueChanged<bool> onReady;

  @override
  GameStageState createState();
}

abstract class GameStageState<T extends GameStage> extends State<T> with TickerProviderStateMixin {
  /// 칸 [index]가 나오도록 보여 준다. 다 보여 주면 true, 도중에 나가면 false.
  Future<bool> play(int index);

  /// 판에서 정해진 칸. 처음에 뽑은 칸을 그대로 쓰면 null
  int? get won => null;

  bool get calm => MediaQuery.disableAnimationsOf(context);

  Future<bool> run(AnimationController c, Duration time) async {
    c.duration = calm ? const Duration(milliseconds: 300) : time;
    try {
      await c.forward(from: 0).orCancel;
      return mounted;
    } on TickerCanceled {
      return false;
    }
  }

  /// [at]번 자리에 선물 [index]가 오고 나머지는 아무렇게나 섞인 순서
  List<int> dealt(int at, int index) {
    final rest = [
      for (var i = 0; i < widget.slots.length; i++)
        if (i != index) i,
    ]..shuffle();
    return rest..insert(at, index);
  }
}

/// 게임 칸 색(구슬·줄·물고기). 하트의 분홍빨강은 쓰지 않는다.
const gameColors = [
  Color(0xFFF2B705),
  Color(0xFF3E7BD6),
  Color(0xFFF07B2E),
  Color(0xFF2E9E6B),
  Color(0xFF8064C8),
  Color(0xFF1FA7B8),
  Color(0xFF8A5A3C),
  Color(0xFF6FBF3A),
  Color(0xFF4B4E63),
  Color(0xFFB79AF0),
];

/// 색 위에 얹는 글자색
Color gameInk(int i) =>
    const {0, 2, 7, 9}.contains(i % gameColors.length) ? LifeColors.ink : Colors.white;

// ---------------- 사다리 타기 ----------------

class LadderStage extends GameStage {
  const LadderStage({super.key, required super.slots, required super.onReady});
  @override
  GameStageState createState() => _LadderState();
}

class _LadderState extends GameStageState<LadderStage> {
  late final _go = AnimationController(vsync: this);
  static const _rows = 14;
  int? _pick;
  Set<(int, int)> _rungs = const {}; // (줄, 왼쪽 세로줄)

  int get _n => widget.slots.length;

  @override
  void dispose() {
    _go.dispose();
    super.dispose();
  }

  /// 가로줄을 놓은 사다리를 만들어, 고른 줄이 [index]에 닿는 것이 나올 때까지 다시 만든다.
  Set<(int, int)> _build(int from, int index) {
    final r = Random();
    for (;;) {
      final out = <(int, int)>{};
      for (var row = 0; row < _rows; row++) {
        for (var c = 0; c < _n - 1; c++) {
          if (!out.contains((row, c - 1)) && r.nextDouble() < 0.36) out.add((row, c));
        }
      }
      final path = _columns(out, from);
      if (path.last != index) continue;
      var moves = 0;
      for (var i = 1; i < path.length; i++) {
        if (path[i] != path[i - 1]) moves++;
      }
      if (moves >= 3) return out;
    }
  }

  static List<int> _columns(Set<(int, int)> rungs, int from) {
    final out = [from];
    for (var row = 0; row < _rows; row++) {
      final c = out.last;
      out.add(
        rungs.contains((row, c))
            ? c + 1
            : rungs.contains((row, c - 1))
            ? c - 1
            : c,
      );
    }
    return out;
  }

  @override
  Future<bool> play(int index) {
    setState(() => _rungs = _build(_pick!, index));
    return run(_go, const Duration(milliseconds: 6500));
  }

  @override
  Widget build(BuildContext context) => LifeCard(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Column(
      children: [
        Row(children: [for (var i = 0; i < _n; i++) Expanded(child: _start(i))]),
        SizedBox(
          height: 270,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _LadderPainter(
                      _go,
                      _n,
                      _rungs,
                      _pick == null ? null : _columns(_rungs, _pick!),
                      _pick,
                    ),
                  ),
                ),
              ),
              // 시작하기 전에는 가로줄이 어디 있는지 가려 둔다.
              Positioned.fill(
                top: 26,
                bottom: 26,
                child: FadeTransition(
                  opacity: Tween(
                    begin: 1.0,
                    end: 0.0,
                  ).animate(CurvedAnimation(parent: _go, curve: const Interval(0, 0.1))),
                  child: ColoredBox(
                    color: LifeColors.heartBgTop,
                    child: Center(
                      child: Text(
                        '가로줄은 출발하면 보여',
                        style: lifeText(
                          AppText.bodyLg,
                          weight: FontWeight.w800,
                          color: LifeColors.lav,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (final s in widget.slots)
              Expanded(
                child: Column(
                  children: [
                    PixelIcon(s.icon, size: PixelSize.sm, semanticLabel: s.title),
                    Text(
                      s.discount > 0 ? '-${s.discount}' : '',
                      style: lifeText(AppText.label, weight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _start(int i) => Semantics(
    button: true,
    selected: _pick == i,
    label: '${i + 1}번 줄',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _pick = i);
        widget.onReady(true);
      },
      child: SizedBox(
        height: 48,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: _pick == i ? 30 : 24,
            height: _pick == i ? 40 : 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: gameColors[i % gameColors.length],
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: _pick == i ? Border.all(color: LifeColors.ink, width: 3) : null,
            ),
            child: Text(
              '${i + 1}',
              style: lifeText(AppText.body, weight: FontWeight.w900, color: gameInk(i)),
            ),
          ),
        ),
      ),
    ),
  );
}

class _LadderPainter extends CustomPainter {
  _LadderPainter(this.go, this.n, this.rungs, this.columns, this.pick) : super(repaint: go);
  final Animation<double> go;
  final int n;
  final Set<(int, int)> rungs;
  final List<int>? columns;
  final int? pick;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / n, h = size.height;
    const rows = _LadderState._rows;
    double x(int c) => (c + 0.5) * w;
    // 이웃한 가로줄이 한 줄로 이어져 보이지 않게 홀짝을 조금 어긋나게 놓는다.
    double y(int row, int c) => 36 + (h - 72) * (row + (c.isOdd ? 0.45 : 0)) / rows;
    final rail = Paint()
      ..color = const Color(0xFFB9BBCB)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var c = 0; c < n; c++) {
      canvas.drawLine(Offset(x(c), 0), Offset(x(c), h), rail);
    }
    final cols = columns;
    if (go.value == 0 || cols == null) return;
    for (final (row, c) in rungs) {
      canvas.drawLine(Offset(x(c), y(row, c)), Offset(x(c + 1), y(row, c)), rail);
    }
    final path = Path()..moveTo(x(cols.first), 0);
    for (var row = 0; row < rows; row++) {
      final a = cols[row], b = cols[row + 1];
      if (a == b) continue;
      final at = y(row, min(a, b));
      path
        ..lineTo(x(a), at)
        ..lineTo(x(b), at);
    }
    path.lineTo(x(cols.last), h);
    final metric = path.computeMetrics().first;
    final t = ((go.value - 0.12) / 0.85).clamp(0.0, 1.0);
    final color = gameColors[pick! % gameColors.length];
    canvas.drawPath(
      metric.extractPath(0, metric.length * t),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final at = metric.getTangentForOffset(metric.length * t)!.position;
    canvas
      ..drawCircle(at, 11, Paint()..color = LifeColors.ink)
      ..drawCircle(at, 8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LadderPainter old) => old.rungs != rungs || old.pick != pick;
}

// ---------------- 선물 상자 ----------------

class BoxStage extends GameStage {
  const BoxStage({super.key, required super.slots, required super.onReady});
  @override
  GameStageState createState() => _BoxState();
}

class _BoxState extends GameStageState<BoxStage> {
  late final _go = AnimationController(vsync: this);
  int? _pick;
  List<int>? _inside;

  @override
  void dispose() {
    _go.dispose();
    super.dispose();
  }

  @override
  Future<bool> play(int index) {
    setState(() => _inside = dealt(_pick!, index));
    return run(_go, const Duration(milliseconds: 4200));
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.slots.length;
    return LayoutBuilder(
      builder: (context, box) {
        final cols = n <= 8 ? 4 : 5;
        final size = ((box.maxWidth - (cols - 1) * AppGap.sm) / cols).floorToDouble();
        return AnimatedBuilder(
          animation: _go,
          builder: (_, _) => Wrap(
            alignment: WrapAlignment.center,
            spacing: AppGap.sm,
            runSpacing: AppGap.sm,
            children: [for (var i = 0; i < n; i++) SizedBox(width: size, child: _box(i))],
          ),
        );
      },
    );
  }

  Widget _box(int i) {
    final mine = _pick == i;
    final t = _go.value;
    // 고른 상자가 흔들리다 열리고, 조금 뒤에 나머지도 열려 무엇이 있었는지 보여 준다.
    final open = _inside != null && t > (mine ? 0.45 : 0.72);
    final shake = mine && t > 0 && !open ? sin(t * 110) * 0.14 : 0.0;
    final slot = open ? widget.slots[_inside![i]] : null;
    return Semantics(
      button: true,
      selected: mine,
      label: slot?.title ?? '${i + 1}번 상자',
      excludeSemantics: true,
      child: Opacity(
        opacity: open && !mine ? 0.55 : 1,
        child: LifeCard(
          color: mine ? LifeColors.warm : Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _pick = i);
            widget.onReady(true);
          },
          child: Column(
            children: [
              Transform.rotate(
                angle: shake,
                child: Transform.scale(
                  scale: mine ? 1.2 : 1,
                  child: PixelIcon(slot?.icon ?? 'wish_gift', size: 40),
                ),
              ),
              const SizedBox(height: AppGap.sm),
              Text(
                slot == null
                    ? '${i + 1}'
                    : slot.discount > 0
                    ? '-${slot.discount}'
                    : mine
                    ? '나왔다!'
                    : '',
                maxLines: 1,
                style: lifeText(
                  AppText.body,
                  weight: FontWeight.w800,
                  color: mine ? warmInk : LifeColors.sub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- 선물 낚시 ----------------

class FishingStage extends GameStage {
  const FishingStage({super.key, required super.slots, required super.onReady});
  @override
  GameStageState createState() => _FishingState();
}

class _FishingState extends GameStageState<FishingStage> {
  late final _swim = AnimationController(vsync: this, duration: const Duration(seconds: 60));
  late final _go = AnimationController(vsync: this);
  late final _school = _School(widget.slots.length, Random());

  /// 낚싯바늘을 내릴 자리(0~1)
  double _x = 0.5;
  int? _caught;
  SpinSlot? _prize;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 움직임을 줄인 폰에서는 물고기가 가만히 있는다.
    if (!calm && !_swim.isAnimating) _swim.repeat();
  }

  @override
  void dispose() {
    _swim.dispose();
    _go.dispose();
    super.dispose();
  }

  @override
  Future<bool> play(int index) {
    // 물고기는 모두 똑같이 선물을 하나씩 갖고 있다. 바늘 가까이 있는 물고기가 와서 문다.
    double far(int f) => (_school.spot(f, _swim.value).dx - _x).abs();
    var best = 0;
    for (var i = 1; i < widget.slots.length; i++) {
      if (far(i) < far(best)) best = i;
    }
    setState(() {
      _caught = best;
      _prize = widget.slots[index];
    });
    return run(_go, const Duration(milliseconds: 5200));
  }

  void _aim(Offset at, double width) =>
      setState(() => _x = (at.dx / width).clamp(0.1, 0.9).toDouble());

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: AspectRatio(
      aspectRatio: 0.92,
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          onTapDown: (d) => _aim(d.localPosition, box.maxWidth),
          onHorizontalDragUpdate: (d) => _aim(d.localPosition, box.maxWidth),
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _FishPainter(_swim, _go, _school, _x, _caught)),
                ),
              ),
              if (_caught == null)
                Align(
                  alignment: const Alignment(0, 0.97),
                  child: Text(
                    '물을 눌러서 낚시할 자리를 정해',
                    style: lifeText(AppText.body, weight: FontWeight.w800, color: Colors.white),
                  ),
                )
              else
                AnimatedBuilder(
                  animation: _go,
                  builder: (_, _) => Align(
                    child: Transform.scale(
                      scale: Curves.easeOutBack.transform(
                        ((_go.value - 0.86) / 0.1).clamp(0.0, 1.0).toDouble(),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(AppGap.xl),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: PixelIcon(_prize!.icon, size: 72),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// 물고기 떼. 저마다 왕복하며 헤엄치고, 1분 뒤 처음 자리로 돌아와 끊기지 않는다.
class _School {
  _School(this.count, Random r)
    : laps = [for (var i = 0; i < count; i++) 3 + r.nextInt(4)],
      start = [for (var i = 0; i < count; i++) r.nextDouble()];
  final int count;
  final List<int> laps;
  final List<double> start;

  double _turn(int i, double t) => 2 * pi * (laps[i] * t + start[i]);
  double depth(int i) => 0.32 + 0.56 * (i + 0.5) / count;
  Offset spot(int i, double t) => Offset(0.5 + 0.38 * sin(_turn(i, t)), depth(i));
  bool facesRight(int i, double t) => cos(_turn(i, t)) > 0;
}

class _FishPainter extends CustomPainter {
  _FishPainter(this.swim, this.go, this.school, this.x, this.caught)
    : super(repaint: Listenable.merge([swim, go]));
  final Animation<double> swim, go;
  final _School school;
  final double x;
  final int? caught;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, top = h * 0.2;
    const sky = Color(0xFFDDF3FF);
    final water = Rect.fromLTRB(0, top, w, h);
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = sky)
      ..drawRect(
        water,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6CC4EE), Color(0xFF2F6DB0)],
          ).createShader(water),
      );
    final wave = Path()..moveTo(0, top - 6);
    for (var i = 0; i <= 40; i++) {
      wave.lineTo(w * i / 40, top + 3 * sin(i * 0.8 + swim.value * 2 * pi * 20));
    }
    wave
      ..lineTo(w, top - 6)
      ..close();
    canvas.drawPath(wave, Paint()..color = sky);

    final t = go.value;
    double part(double a, double b) =>
        Curves.easeInOut.transform(((t - a) / (b - a)).clamp(0.0, 1.0).toDouble());
    // 바늘이 내려가고(~0.3) 물고기가 와서 물고(~0.5) 함께 올라온다(~0.85).
    final rest = Offset(x * w, h * 0.27);
    final c = caught;
    var hook = rest;
    if (c != null) {
      final deep = Offset(x * w, h * school.depth(c));
      hook = t < 0.5
          ? Offset.lerp(rest, deep, part(0, 0.3))!
          : Offset.lerp(deep, Offset(x * w, h * 0.1), part(0.5, 0.85))!;
    }
    for (var i = 0; i < school.count; i++) {
      final spot = school.spot(i, swim.value).scale(w, h);
      final color = gameColors[i % gameColors.length];
      if (i != c) {
        _fish(canvas, spot, color, school.facesRight(i, swim.value), 0);
        continue;
      }
      final toRight = spot.dx < hook.dx;
      if (t < 0.5) {
        final target = hook.translate(toRight ? -18 : 18, 2);
        _fish(canvas, Offset.lerp(spot, target, part(0.3, 0.5))!, color, toRight, 0);
      } else {
        // 입이 위로 가게 매달려 파닥인다.
        final swing = 0.12 * sin(t * 90);
        _fish(canvas, hook.translate(0, 18), color, true, -pi / 2 + swing);
      }
    }
    final line = Paint()
      ..color = LifeColors.ink
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(Offset(hook.dx, 0), hook, line)
      ..drawArc(
        Rect.fromCircle(center: hook.translate(-5, 0), radius: 5),
        0,
        pi,
        false,
        line..strokeWidth = 3,
      );
  }

  void _fish(Canvas canvas, Offset at, Color color, bool right, double tilt) {
    final fill = Paint()..color = color;
    final edge = Paint()
      ..color = LifeColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    final tail = Path()
      ..moveTo(-13, 0)
      ..lineTo(-24, -8)
      ..lineTo(-24, 8)
      ..close();
    final body = Rect.fromCenter(center: Offset.zero, width: 36, height: 22);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(tilt)
      ..scale(right ? 1 : -1, 1)
      ..drawPath(tail, fill)
      ..drawPath(tail, edge)
      ..drawOval(body, fill)
      ..drawOval(body, edge)
      ..drawCircle(const Offset(10, -3), 3.4, Paint()..color = Colors.white)
      ..drawCircle(const Offset(11, -3), 1.8, Paint()..color = LifeColors.ink)
      ..restore();
  }

  @override
  bool shouldRepaint(_FishPainter old) =>
      old.x != x || old.caught != caught || old.school != school;
}
