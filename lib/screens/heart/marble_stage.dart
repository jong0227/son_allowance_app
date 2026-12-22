import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../services/marble_race.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'game_stages.dart';
import 'heart_widgets.dart';

/// 구슬 오래 버티기. 길은 판마다 새로 만들고, 어느 구슬이 이기는지는 물리 계산으로 정해진다.
/// 시작할 때 선물을 구슬에 섞어 나눠 주는데, 뽑힌 선물이 마지막까지 남는 구슬에 들어간다.
class MarbleStage extends GameStage {
  const MarbleStage({super.key, required super.slots, required super.onReady});
  @override
  GameStageState createState() => _MarbleState();
}

/// 어두운 판 위에서 잘 보이는 구슬 색. 글자는 모두 진한 색으로 얹는다.
const _colors = [
  Color(0xFFFFD33D),
  Color(0xFF5AA9FF),
  Color(0xFFFF9A4D),
  Color(0xFF4FE08A),
  Color(0xFFB58CFF),
  Color(0xFF3FE3E3),
  Color(0xFFFFFFFF),
  Color(0xFFC6F24E),
  Color(0xFFDDA878),
  Color(0xFFA9B4D0),
];
Color _colorOf(int i) => _colors[i % _colors.length];

/// 왼쪽에 작은 지도와 순위를 놓을 자리를 비우고 길을 보여 준다(길 단위).
const _viewLeft = -1.35, _viewWidth = MarbleRace.width - _viewLeft;

typedef _Shot = ({double x, double y, double zoom});

class _MarbleState extends GameStageState<MarbleStage> {
  late final _go = AnimationController(vsync: this)..addListener(_tick);
  MarbleRace? _race;
  Timer? _making;

  /// 구슬마다 든 선물(칸 번호). 시작하기 전에는 모른다.
  List<int>? _inside;
  int _left = 0;

  late final List<TextPainter> _numbers = [
    for (var i = 0; i < widget.slots.length; i++)
      TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: DefaultTextStyle.of(
            context,
          ).style.merge(lifeText(AppText.body, weight: FontWeight.w900)),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
  ];

  /// 선물 그림(칸 번호 순서). 막판에 구슬 옆에 띄운다. 아직 못 읽었으면 그냥 안 그린다.
  final _icons = <int, PictureInfo>{};

  @override
  void initState() {
    super.initState();
    _left = widget.slots.length;
    // 길 계산에 시간이 조금 걸려서 화면이 다 넘어온 다음에 한다.
    _making = Timer(const Duration(milliseconds: 350), () => setState(_make));
    _loadIcons();
  }

  void _make() {
    _making?.cancel();
    _race ??= MarbleRace.run(widget.slots.length, Random().nextInt(1 << 30));
  }

  Future<void> _loadIcons() async {
    for (final (i, slot) in widget.slots.indexed) {
      final PictureInfo info;
      try {
        info = await vg.loadPicture(SvgAssetLoader(PixelIcon.path(slot.icon)), null);
      } catch (_) {
        continue; // 그림이 없어도 게임은 된다.
      }
      if (!mounted) return info.picture.dispose();
      _icons[i] = info;
    }
  }

  @override
  void dispose() {
    _making?.cancel();
    _go.dispose();
    for (final n in _numbers) {
      n.dispose();
    }
    for (final i in _icons.values) {
      i.picture.dispose();
    }
    super.dispose();
  }

  /// 구슬이 빠질 때만 아래 목록을 다시 그리고 톡 울린다.
  void _tick() {
    final race = _race;
    if (race == null) return;
    final left = race.outAt.where((o) => o > _frame).length;
    if (left == _left) return;
    if (!calm) HapticFeedback.selectionClick();
    setState(() => _left = left);
  }

  double get _frame => _race?.frameAt(_go.value * _race!.seconds) ?? 0;

  @override
  Future<bool> play(int index) {
    setState(() {
      _make();
      _inside = dealt(_race!.winner, index);
    });
    return run(_go, Duration(milliseconds: (_race!.seconds * 1000).round()));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LayoutBuilder(
        builder: (context, box) {
          final height = (MediaQuery.sizeOf(context).height * 0.62).clamp(
            box.maxWidth,
            box.maxWidth * 1.6,
          );
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: SizedBox(
              height: height,
              child: ColoredBox(
                color: const Color(0xFF0B1026),
                child: _race == null
                    ? Center(
                        child: Text(
                          '새 길을 만드는 중…',
                          style: lifeText(AppText.bodyLg, color: Colors.white),
                        ),
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          RepaintBoundary(
                            child: CustomPaint(
                              painter: _MarblePainter(
                                go: _go,
                                race: _race!,
                                camera: _cameraFor(_viewWidth * height / box.maxWidth),
                                frame: () => _frame,
                                numbers: _numbers,
                                icons: _icons,
                                inside: _inside,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.all(AppGap.cozy),
                              child: _status(),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
      const SizedBox(height: AppGap.sm),
      _legend(),
    ],
  );

  Widget _status() => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xE6FFFFFF),
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Text(
        _inside == null
            ? '구슬 ${widget.slots.length}개가 기다리고 있어'
            : _left > 2
            ? '구슬 $_left개 남았어!'
            : _left == 2
            ? '마지막 두 개!'
            : '${_race!.winner + 1}번이 끝까지 버텼어!',
        style: lifeText(AppText.bodyLg, weight: FontWeight.w900),
      ),
    ),
  );

  // ---------------- 카메라 ----------------

  List<_Shot>? _camera;
  double _cameraView = 0;

  /// 첫 구슬이 빠지기 전에는 앞장선 구슬을, 그 뒤로는 맨 위에서 버티는 둘을 같이 잡는다.
  /// 느린 장면에서는 바짝 당긴다. [view]는 화면에 보이는 높이(길 단위).
  List<_Shot> _cameraFor(double view) {
    if (_camera != null && _cameraView == view) return _camera!;
    final race = _race!;
    final firstOut = race.outAt.reduce(min);
    final out = <_Shot>[];
    const middle = _viewLeft + _viewWidth / 2;
    var x = middle, y = view / 2 - 1.5, zoom = 1.0;
    for (var f = 0; f < race.frames; f++) {
      final stand = race.standing(f);
      final dt = f == 0 ? 0.0 : race.clock[f] - race.clock[f - 1];
      final slow = f == 0 ? 0.0 : 1 - (1 / MarbleRace.fps / dt).clamp(0.0, 1.0);
      // 느린 장면의 주인공은 문에 가까운 쪽이다.
      final low = f < firstOut || slow > 0.02;
      final a = low ? stand.last : stand.first;
      final b = stand.length < 2 ? a : stand[low ? stand.length - 2 : 1];
      final (ax, ay) = (race.xs[f][a], race.ys[f][a]);
      final (bx, by) = (race.xs[f][b], race.ys[f][b]);
      final fit = view * 0.62 / ((ay - by).abs() + 1);
      // 너무 멀어 둘 다 못 담으면 a만 따라간다.
      final both = ((fit - 0.4) / 0.3).clamp(0.0, 1.0);
      final decided = f >= race.decidedAt;
      final wantZoom = decided
          ? 2.1
          : max(fit.clamp(0.68, 1.0), both == 1 ? min(1 + slow * 1.3, fit) : 1 + slow * 1.3);
      final wantX = ax + (bx - ax) / 2 * both, wantY = ay + (by - ay) / 2 * both;
      final k = 1 - exp(-dt * 4.5);
      x += (wantX - x) * k;
      y += (wantY - y) * k;
      zoom += (wantZoom - zoom) * (1 - exp(-dt * 2.6));
      final halfX = _viewWidth / 2 / zoom, halfY = view / 2 / zoom;
      out.add((
        x: zoom <= 1 ? middle : x.clamp(_viewLeft + halfX, MarbleRace.width - halfX),
        y: y.clamp(halfY - 1.5, max(halfY - 1.5, race.goal + 2 - halfY)),
        zoom: zoom,
      ));
    }
    _cameraView = view;
    return _camera = out;
  }

  // ---------------- 구슬마다 든 선물 ----------------

  Widget _legend() {
    final inside = _inside;
    return LifeCard(
      padding: const EdgeInsets.all(AppGap.cozy),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            inside == null ? '시작하면 구슬마다 선물이 하나씩 들어가' : '맨 마지막까지 남는 구슬의 선물을 받아',
            textAlign: TextAlign.center,
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
          const SizedBox(height: AppGap.sm),
          Row(
            children: [
              for (var i = 0; i < widget.slots.length; i++)
                Expanded(
                  child: Opacity(
                    opacity: _race == null || _race!.outAt[i] > _frame ? 1 : 0.2,
                    child: Column(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _colorOf(i),
                            shape: BoxShape.circle,
                            border: Border.all(color: LifeColors.ink, width: 1.5),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: lifeText(AppText.caption, weight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(height: AppGap.xs),
                        SizedBox(
                          height: PixelSize.sm,
                          child: inside == null
                              ? Text('?', style: lifeText(AppText.title, color: LifeColors.sub))
                              : PixelIcon(
                                  widget.slots[inside[i]].icon,
                                  size: PixelSize.sm,
                                  semanticLabel: widget.slots[inside[i]].title,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MarblePainter extends CustomPainter {
  _MarblePainter({
    required this.go,
    required this.race,
    required this.camera,
    required this.frame,
    required this.numbers,
    required this.icons,
    required this.inside,
  }) : super(repaint: go);
  final Animation<double> go;
  final MarbleRace race;
  final List<_Shot> camera;
  final double Function() frame;
  final List<TextPainter> numbers;
  final Map<int, PictureInfo> icons;
  final List<int>? inside;

  static const _wall = Color(0xFF59E3FF);
  static const _radius = MarbleRace.radius;

  late final _paths = [
    for (final line in race.lines)
      Path()..addPolygon([for (final (x, y) in line) Offset(x, y)], false),
  ];

  /// 번지는 빛. 흐리기 효과 대신 굵고 옅은 선을 겹쳐 가볍게 그린다.
  static void _glow(Canvas canvas, Color color, void Function(Paint) draw, {bool fill = false}) {
    for (final (width, alpha) in const [(0.62, 0.10), (0.38, 0.16), (0.22, 0.28)]) {
      draw(
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width,
      );
    }
    draw(
      Paint()
        ..color = fill ? color : Color.lerp(color, Colors.white, 0.75)!
        ..style = fill ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 0.09,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame(), i0 = f.floor(), i1 = min(i0 + 1, race.frames - 1), u = f - i0;
    double mix(double a, double b) => a + (b - a) * u;
    final zoom = mix(camera[i0].zoom, camera[i1].zoom);
    final cx = mix(camera[i0].x, camera[i1].x), cy = mix(camera[i0].y, camera[i1].y);
    final unit = size.width / _viewWidth, scale = unit * zoom;
    final halfY = size.height / 2 / scale;
    bool seen(double y, [double r = 1]) => (y - cy).abs() < halfY + r;
    final all = Offset.zero & size;

    canvas
      ..drawRect(
        all,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B1026), Color(0xFF1D1246)],
          ).createShader(all),
      )
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-cx, -cy);

    _finishLine(canvas);
    for (final path in _paths) {
      _glow(canvas, _wall, (p) => canvas.drawPath(path, p));
    }
    for (final b in race.blocks) {
      if (seen(b.y, 4)) _block(canvas, b, f);
    }
    for (final (at, who) in race.bursts) {
      final age = (f - at) / 30;
      if (age < 0 || age > 1) continue;
      final (x, y) = race.at(at.toDouble(), who);
      canvas.drawCircle(
        Offset(x, y),
        _radius + age * 3.2,
        Paint()
          ..color = _colorOf(who).withValues(alpha: 0.8 * (1 - age))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.18 * (1 - age) + 0.03,
      );
    }
    final alive = race.standing(i0);
    for (var i = 0; i < race.count; i++) {
      final (x, y) = race.at(f, i);
      if (seen(y, 3)) _marble(canvas, i, Offset(x, y), f);
    }
    if (inside != null && alive.length <= 3) {
      for (final i in alive) {
        final (x, y) = race.at(f, i);
        _prize(canvas, i, Offset(x, y), alive.length == 1);
      }
    }
    canvas.restore();

    final mapEnd = _miniMap(canvas, size, f, cx, cy, zoom, halfY);
    if (go.value > 0) _ranking(canvas, mapEnd, alive);
    if (f >= race.decidedAt) {
      final (x, y) = race.at(f, race.winner);
      final from = Offset((x - cx) * scale + size.width / 2, (y - cy) * scale + size.height / 2);
      _confetti(canvas, from, (f - race.decidedAt) / MarbleRace.fps);
    }
  }

  /// 문 아래 체크무늬. 여기까지 내려오면 탈락.
  void _finishLine(Canvas canvas) {
    const cell = 0.31;
    for (var row = 0; row < 2; row++) {
      for (var i = 0; i < 4; i++) {
        canvas.drawRect(
          Rect.fromLTWH(5.38 + i * cell, race.goal - 0.62 + row * cell, cell, cell),
          Paint()..color = (i + row).isEven ? Colors.white : const Color(0xFF3A3F66),
        );
      }
    }
  }

  void _block(Canvas canvas, MarbleBlock b, double f) {
    final popped = b.poppedAt;
    if (popped != null && f >= popped) {
      final age = (f - popped) / 18;
      if (age < 1) {
        canvas.drawCircle(
          Offset(b.x, b.y),
          b.r * (1 + age * 0.8),
          Paint()
            ..color = const Color(0xFFBFEFFF).withValues(alpha: 1 - age)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.1,
        );
      }
      return;
    }
    if (b.kind == MarbleBlockKind.bubble) {
      final at = Offset(b.x, b.y);
      canvas
        ..drawCircle(at, b.r, Paint()..color = const Color(0x4DBFEFFF))
        ..drawCircle(
          at,
          b.r,
          Paint()
            ..color = const Color(0xFFBFEFFF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.07,
        )
        ..drawCircle(
          at + Offset(-b.r * 0.35, -b.r * 0.35),
          b.r * 0.18,
          Paint()..color = Colors.white,
        );
      return;
    }
    if (b.kind == MarbleBlockKind.bumper) {
      final at = Offset(b.x, b.y);
      _glow(canvas, const Color(0xFFFFD33D), (p) => canvas.drawCircle(at, b.r, p), fill: true);
      canvas
        ..drawCircle(at, b.r * 0.66, Paint()..color = const Color(0xFFFF9A4D))
        ..drawCircle(at, b.r * 0.34, Paint()..color = const Color(0xFFFFF4C2));
      return;
    }
    final color = switch (b.kind) {
      MarbleBlockKind.spinner => const Color(0xFFC79BFF),
      MarbleBlockKind.pin => const Color(0xFF7CF5C4),
      _ => _wall,
    };
    canvas
      ..save()
      ..translate(b.x, b.y)
      ..rotate(b.angleAt(f));
    final rect = Rect.fromLTRB(-b.hw, -b.hh, b.hw, b.hh);
    _glow(canvas, color, (p) => canvas.drawRect(rect, p), fill: true);
    if (b.spin != 0) canvas.drawCircle(Offset.zero, 0.14, Paint()..color = Colors.white);
    canvas.restore();
  }

  void _marble(Canvas canvas, int i, Offset at, double f) {
    final color = _colorOf(i);
    final gone = f - race.outAt[i];
    if (gone >= 0) {
      if (gone < 24) {
        canvas.drawCircle(
          at,
          _radius * (1 + gone / 10),
          Paint()
            ..color = color.withValues(alpha: 1 - gone / 24)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.12,
        );
      }
      return;
    }
    for (var k = 8; k > 0; k--) {
      final back = f - k * 1.6;
      if (back < 0) continue;
      final (x, y) = race.at(back, i);
      canvas.drawCircle(
        Offset(x, y),
        _radius * (1 - k * 0.08),
        Paint()..color = color.withValues(alpha: 0.16 * (1 - k / 9)),
      );
    }
    canvas
      ..drawCircle(at, _radius + 0.12, Paint()..color = color.withValues(alpha: 0.28))
      ..drawCircle(at, _radius, Paint()..color = color);
    // 굴러가는 것이 보이도록 테두리의 짙은 띠가 돈다.
    canvas.drawArc(
      Rect.fromCircle(center: at, radius: _radius - 0.045),
      race.angles[f.floor()][i],
      1.7,
      false,
      Paint()
        ..color = const Color(0x66000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.09,
    );
    _number(canvas, i, at, _radius * 1.35);
    canvas.drawCircle(
      at + const Offset(-0.13, -0.17),
      0.055,
      Paint()..color = const Color(0xCCFFFFFF),
    );
  }

  /// 숫자를 높이 [height]로 그린다.
  void _number(Canvas canvas, int i, Offset at, double height) {
    final n = numbers[i], s = height / n.height;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(s);
    n.paint(canvas, Offset(-n.width / 2, -n.height / 2));
    canvas.restore();
  }

  /// 막판: 구슬 옆에 안에 든 선물을 띄운다.
  void _prize(Canvas canvas, int i, Offset at, bool won) {
    final info = icons[inside![i]];
    if (info == null) return;
    final r = won ? 0.62 : 0.4;
    final dx = _radius + r + 0.12;
    final c = at + Offset(at.dx > MarbleRace.width / 2 ? -dx : dx, -r * 0.6);
    canvas.drawCircle(c, r, Paint()..color = const Color(0xF2FFFFFF));
    final s = r * 1.35 / info.size.width;
    canvas
      ..save()
      ..translate(c.dx - r * 0.675, c.dy - r * 0.675)
      ..scale(s)
      ..drawPicture(info.picture)
      ..restore();
  }

  /// 왼쪽 위 작은 지도: 길 전체와 지금 보는 곳
  double _miniMap(
    Canvas canvas,
    Size size,
    double f,
    double cx,
    double cy,
    double zoom,
    double halfY,
  ) {
    final s = min(size.width * 0.085 / MarbleRace.width, size.height * 0.42 / race.goal);
    final box = Rect.fromLTWH(0, 0, MarbleRace.width, race.goal);
    canvas
      ..save()
      ..translate(6, 6)
      ..scale(s)
      ..drawRect(box, Paint()..color = const Color(0xB3000000))
      ..clipRect(box);
    final thin = Paint()
      ..color = const Color(0x99FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / s;
    for (final path in _paths) {
      canvas.drawPath(path, thin);
    }
    for (var i = 0; i < race.count; i++) {
      if (f >= race.outAt[i]) continue;
      final (x, y) = race.at(f, i);
      canvas.drawCircle(Offset(x, y), 2.2 / s, Paint()..color = _colorOf(i));
    }
    final halfX = _viewWidth / 2 / zoom;
    canvas
      ..drawRect(
        Rect.fromLTRB(cx - halfX, cy - halfY, cx + halfX, cy + halfY),
        thin..color = const Color(0xFFFFD33D),
      )
      ..restore();
    return 6 + race.goal * s;
  }

  /// 지도 아래 순위: 가장 위에서 버티는 구슬이 1등
  void _ranking(Canvas canvas, double top, List<int> alive) {
    for (final (rank, i) in alive.indexed) {
      final r = rank == 0 ? 10.0 : 7.5;
      final at = Offset(20, top + 20 + rank * 18 + (rank == 0 ? 0 : 5));
      canvas.drawCircle(at, r, Paint()..color = _colorOf(i));
      if (rank == 0) {
        canvas.drawCircle(
          at,
          r + 2,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      _number(canvas, i, at, r * 1.6);
    }
  }

  void _confetti(Canvas canvas, Offset from, double t) {
    final fade = (2 - t).clamp(0.0, 1.0);
    for (var k = 0; k < 70; k++) {
      final a = k * 2.399, speed = 90 + k * 37 % 210;
      final at = from + Offset(cos(a) * speed * t, sin(a) * speed * t - 120 * t + 190 * t * t);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(a + t * (3 + k % 5))
        ..drawRect(
          const Rect.fromLTWH(-4, -3, 8, 6),
          Paint()..color = _colors[k % 8].withValues(alpha: fade),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_MarblePainter old) =>
      old.race != race || old.inside != inside || old.camera != camera;
}
