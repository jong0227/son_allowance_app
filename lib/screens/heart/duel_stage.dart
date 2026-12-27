import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/duel_cast.dart';
import '../../services/duel.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'duel_arena.dart';
import 'game_stages.dart';
import 'heart_widgets.dart';

/// 친구들 대결. 모두 알아서 싸우고, 뽑힌 선물은 마지막까지 남은 선수가 들고 나온다.
/// 누가 이기든, 누구를 응원하든 선물은 이미 정해져 있다. 직접 움직이는 판만 이긴 친구가 든 선물을 받는다.
class DuelStage extends GameStage {
  const DuelStage({
    super.key,
    required super.slots,
    required super.onReady,
    required this.characters,
    required this.stickers,
    this.direct = false,
    this.onKeep,
    this.level = DuelLevel.normal,
    this.wide = false,
    this.paused = false,
    this.mine,
    this.held,
    this.onStart,
  });
  final List<DuelCharacter> characters;
  final int stickers;

  /// 고른 선수를 아이가 직접 움직인다. 여기서는 고르기만 하고 판은 [DuelArenaPage]에서 한다.
  final bool direct;

  /// 직접 하는 판에서 상대가 얼마나 잘하는지
  final DuelLevel level;

  /// 직접 한 첫 판의 선물을 저장한다.
  final Future<void> Function(int slot)? onKeep;

  /// 여기부터는 [DuelArenaPage]만 쓴다. 가로 전체 화면의 큰 맵
  final bool wide;
  final bool paused;
  final String? mine;
  final Map<String, int>? held;

  /// 있으면 선수를 다시 고르는 중이다.
  final VoidCallback? onStart;

  @override
  GameStageState createState() => _DuelState();
}

const _ink = Color(0xFF302343);

/// 맵 둘레의 풀밭. 가장자리에 선 선수와 이름이 잘리지 않게 한다.
const _view = Rect.fromLTRB(-44, -70, 844, 972);

const _mineColor = Color(0xFF8064C8);

/// 이긴 선수를 보여 주는 시간(초)
const _cheerTime = 2.4;

/// 핸들을 끝까지 민 거리
const _reach = 52.0;

class _DuelState extends GameStageState<DuelStage> {
  late final Ticker _ticker;
  final _frame = ValueNotifier(0);
  final _art = <String, ui.Image>{};
  final _labels = <(String, double, Color), _Label>{};
  late final _tiles = _Tiles();

  String? _mine;
  late List<DuelCharacter> _cast;
  late Duel _duel;
  Completer<bool>? _done;
  Duration _last = Duration.zero;
  double _won = 0, _shake = 0;
  int _seenOut = 0;
  String _gift = '';
  String _say = '';
  Offset? _from, _to;

  /// 핸들을 잡은 손가락
  int? _finger;

  /// 큰 맵에서 지금 보여 주는 곳의 가운데와 크기(판의 거리)
  Offset? _cam;
  Size _seen = Size.zero;
  int? _result;

  /// 직접 하는 판에서 친구마다 든 선물(칸 번호). 선물을 먼저, 할인권을 나중에 나눠 준다.
  late final _held = widget.held ?? <String, int>{};
  late final _order = [
    for (final gift in [true, false])
      ...[
        for (final (i, s) in widget.slots.indexed)
          if ((s.discount == 0) == gift) i,
      ]..shuffle(),
  ];
  int _slotOf(DuelCharacter c) {
    if (_held.isEmpty) {
      for (final o in widget.characters.where((o) => o.stickers <= widget.stickers)) {
        _held[o.id] = _order[_held.length % _order.length];
      }
    }
    return _held.putIfAbsent(c.id, () => _order[_held.length % _order.length]);
  }

  @override
  int? get won {
    if (!widget.wide) return _result;
    final w = _duel.winner;
    return w == null ? null : _slotOf(_cast[w.id]);
  }

  static const _pickGift = '받고 싶은 선물을 든 친구를 골라!';

  bool get _playing => _done != null;
  DuelFighter get _me => _duel.fighters[_cast.indexWhere((c) => c.id == _mine)];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    _mine = widget.mine;
    _reset();
  }

  @override
  void didUpdateWidget(DuelStage old) {
    super.didUpdateWidget(old);
    if (widget.direct && !old.direct) return _reset();
    // 스킨이나 스티커를 늦게 읽었을 때. 하는 중에는 바꾸지 않는다.
    if (!_playing &&
        _won == 0 &&
        (old.characters != widget.characters || old.stickers != widget.stickers)) {
      _reset();
    }
  }

  void _reset([DuelCharacter? pick]) {
    final all = widget.characters;
    final mine =
        pick ??
        all.firstWhere(
          (c) => c.id == _mine && c.stickers <= widget.stickers,
          orElse: () => all.first,
        );
    _mine = mine.id;
    _cast = widget.direct
        ? drawDuelCast(all, mine, widget.stickers, most: Duel.handCast)
        : drawDuelCast(all, mine, widget.stickers);
    _duel = Duel([
      for (final c in _cast) c.weapon,
    ], direct: widget.wide ? _cast.indexOf(mine) : null, level: widget.level);
    _cam = null;
    _won = 0;
    _seenOut = 0;
    _say = widget.direct ? _pickGift : '응원할 선수를 골라 줘';
    for (final c in _cast) {
      _load(c.art);
      _load(c.happy);
    }
    _frame.value++;
  }

  static String _keyOf(DuelArt a) => a.asset ?? a.file!.path;

  /// 그림을 한 번만 읽어 작은 사진으로 만들어 둔다. 못 읽으면 동그라미로 그린다.
  Future<void> _load(DuelArt art) async {
    final key = _keyOf(art);
    if (_art.containsKey(key)) return;
    const side = 256;
    final ui.Image image;
    try {
      if (art.asset case final path?) {
        final info = await vg.loadPicture(SvgAssetLoader(path), null);
        final recorder = ui.PictureRecorder();
        Canvas(recorder)
          ..scale(side / info.size.width, side / info.size.height)
          ..drawPicture(info.picture);
        final picture = recorder.endRecording();
        image = picture.toImageSync(side, side);
        picture.dispose();
        info.picture.dispose();
      } else {
        final codec = await ui.instantiateImageCodec(
          await art.file!.readAsBytes(),
          targetWidth: side,
        );
        image = (await codec.getNextFrame()).image;
        codec.dispose();
      }
    } catch (_) {
      return;
    }
    if (!mounted || _art.containsKey(key)) return image.dispose();
    _art[key] = image;
    _frame.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    if (_done case final d? when !d.isCompleted) d.complete(false);
    _frame.dispose();
    for (final i in _art.values) {
      i.dispose();
    }
    for (final l in _labels.values) {
      l.dispose();
    }
    _tiles.dispose();
    super.dispose();
  }

  @override
  Future<bool> play(int index) async {
    if (!widget.direct || widget.wide) return _run(index);
    _slotOf(_cast.first); // 선물을 나눠 둔다
    final got = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => DuelArenaPage(
          slots: widget.slots,
          characters: widget.characters,
          stickers: widget.stickers,
          mine: _mine!,
          held: _held,
          level: widget.level,
          keep: widget.onKeep ?? (_) async {},
        ),
      ),
    );
    _result = got;
    return mounted;
  }

  Future<bool> _run(int index) {
    final done = Completer<bool>();
    setState(() {
      if (_won > 0) _reset();
      _done = done;
      _gift = widget.slots[index].title;
      _say = widget.direct ? '별을 주우면 세져!' : '시작! 누가 끝까지 남을까?';
      _last = Duration.zero;
      // 움직임을 줄인 폰에서는 끝난 모습만 보여 준다.
      while (calm && !widget.direct && _duel.winner == null) {
        _duel.step(1 / 40);
      }
    });
    _ticker.start();
    return done.future;
  }

  void _tick(Duration now) {
    // 잠깐 멈췄다 돌아와도 한꺼번에 많이 건너뛰지 않게 한다.
    var d = min(1.0, (now - _last).inMicroseconds / 1e6);
    _last = now;
    if (widget.paused) return;
    // 내가 진 뒤에는 남은 판을 빨리 보여 준다.
    if (widget.wide && _duel.winner == null && !_me.playing) d *= 3;
    if (_duel.winner != null) _won += d;
    if (_duel.winner == null && _duel.playing.length == 2 && !widget.direct) d *= .7;
    while (d > 0) {
      final booms = _duel.effects.where((f) => f.kind == DuelFxKind.boom).length;
      _duel.step(min(d, 1 / 60));
      if (_duel.effects.where((f) => f.kind == DuelFxKind.boom).length > booms) {
        final b = _duel.effects.lastWhere((f) => f.kind == DuelFxKind.boom);
        // 큰 맵에서는 멀리서 터진 것에 흔들리지 않는다.
        if (!widget.wide || (Offset(b.x, b.y) - (_cam ?? Offset.zero)).distance < 500) _shake = 12;
      }
      _shake = max(0, _shake - 1);
      d -= 1 / 60;
    }
    if (widget.wide) _look((now - _seenAt).inMicroseconds / 1e6);
    _seenAt = now;
    if (_duel.beaten.length > _seenOut) {
      if (!calm) HapticFeedback.selectionClick();
      setState(() {
        _seenOut = _duel.beaten.length;
        final p = _duel.beaten.last, by = p.beatenBy, left = _cast.length - _seenOut;
        _say = by == null
            ? '${_cast[p.id].name}, 독구름에 갇혔어! 남은 선수 $left'
            : '${_cast[by.id].name}의 ${by.weapon.label}! 남은 선수 $left';
        if (_duel.winner case final w?) {
          final name = _cast[w.id].name;
          _say = _cast[w.id].id != _mine
              ? '$name 승리!'
              : widget.direct
              ? '네가 이겼어! 끝까지 남았네'
              : '네가 응원한 $name 승리!';
          if (won case final i?) _gift = widget.slots[i].title;
          _from = _to = null;
        }
      });
    }
    _frame.value++;
    if (_won < _cheerTime) return;
    _ticker.stop();
    final done = _done;
    setState(() => _done = null);
    done?.complete(true);
  }

  void _roll() {
    if (_playing && _duel.roll(_me) && !calm) HapticFeedback.lightImpact();
  }

  /// 손가락을 처음 댄 곳에서 끈 쪽으로 간다.
  void _steer(Offset? from, Offset? to) {
    if (!_playing || _duel.winner != null) from = to = null;
    _from = from;
    _to = to;
    final me = _me;
    if (from == null || to == null) {
      me.moveX = me.moveY = 0;
      return;
    }
    final v = to - from, k = v.distance;
    me
      ..moveX = k > 8 ? v.dx / k : 0
      ..moveY = k > 8 ? v.dy / k : 0;
    if (k > _reach) _to = from + v / k * _reach;
  }

  Duration _seenAt = Duration.zero;

  /// 화면이 나를 따라간다. 내가 지면 나를 이긴 선수를, 끝나면 이긴 선수를 본다.
  void _look(double d) {
    final p =
        _duel.winner ??
        (_me.playing
            ? _me
            : _me.beatenBy?.playing == true
            ? _me.beatenBy!
            : _duel.playing.first);
    // 맵 끝에서는 멈춘다. 화면이 맵보다 크면 가운데에 둔다.
    double hold(double at, double view, double all) {
      final edge = view / 2 - 70;
      return edge * 2 >= all ? all / 2 : at.clamp(edge, all - edge);
    }

    final to = Offset(hold(p.x, _seen.width, _duel.width), hold(p.y, _seen.height, _duel.height));
    final from = _cam;
    _cam = from == null ? to : from + (to - from) * min(1, d * 7);
  }

  Widget _controls(EdgeInsets pad, Size size) {
    final home = Offset(pad.left + 96, size.height - pad.bottom - 92);
    return Stack(
      fit: StackFit.expand,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 왼쪽 어디든 대면 그 자리에 핸들이 온다.
            Expanded(
              child: Listener(
                key: const Key('duel_stick'),
                behavior: HitTestBehavior.opaque,
                onPointerDown: (e) {
                  if (_finger != null) return;
                  _finger = e.pointer;
                  _steer(e.localPosition, e.localPosition);
                },
                onPointerMove: (e) {
                  if (e.pointer == _finger) _steer(_from ?? e.localPosition, e.localPosition);
                },
                onPointerUp: _drop,
                onPointerCancel: _drop,
              ),
            ),
            // 오른쪽은 어디를 눌러도 구른다.
            Expanded(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => _roll(),
                child: Semantics(button: true, label: '구르기', onTap: _roll),
              ),
            ),
          ],
        ),
        IgnorePointer(child: CustomPaint(painter: _StickPainter(this, home))),
        Positioned(
          right: pad.right + 28,
          bottom: pad.bottom + 28,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _frame,
              builder: (_, _) {
                final wait = _me.playing ? _me.rollWait / Duel.rollEvery : 1.0;
                return SizedBox.square(
                  dimension: 112,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: wait > 0 ? const Color(0x99302343) : _mineColor,
                        ),
                      ),
                      CircularProgressIndicator(
                        value: 1 - wait,
                        strokeWidth: 7,
                        color: Colors.white,
                        backgroundColor: Colors.white24,
                      ),
                      Center(
                        child: Text(
                          '구르기',
                          style: lifeText(
                            AppText.heading,
                            weight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _drop(PointerEvent e) {
    if (e.pointer != _finger) return;
    _finger = null;
    _steer(null, null);
  }

  /// 가로 전체 화면
  Widget _wideView(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      // 화면 모양이 달라도 보이는 넓이는 같다(접는 폰의 펼친 화면은 가로로 돌지 않는다).
      final k = sqrt(size.width * size.height / (1080 * 600));
      _seen = size / k;
      if (_cam == null || !_playing) {
        _cam = null;
        _look(1);
      }
      final safe = MediaQuery.paddingOf(context);
      final pad = EdgeInsets.fromLTRB(
        max(safe.left, 12),
        max(safe.top, 12),
        max(safe.right, 12),
        max(safe.bottom, 12),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _DuelPainter(this), size: Size.infinite),
          ),
          if (_playing && _duel.winner == null) _controls(pad, size),
          IgnorePointer(
            child: Padding(
              padding: EdgeInsets.fromLTRB(pad.left + 60, pad.top, pad.right + 132, 0),
              child: Align(
                alignment: Alignment.topCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xCC302343),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Text(
                      _say,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: lifeText(AppText.body, weight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: pad.right,
            top: pad.top,
            width: 120,
            height: 84,
            child: IgnorePointer(child: CustomPaint(painter: _MiniMap(this))),
          ),
          if (widget.onStart case final start?)
            Align(
              alignment: Alignment.bottomCenter,
              child: ColoredBox(
                color: const Color(0xCC302343),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(pad.left, AppGap.sm, pad.right, pad.bottom),
                  child: Row(
                    children: [
                      Expanded(child: SizedBox(height: 104, child: _choices())),
                      const SizedBox(width: AppGap.md),
                      PillButton('둘째 판 시작!', onPressed: start),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  _Label label(String text, double size, Color color) =>
      _labels.putIfAbsent((text, size, color), () => _Label(context, text, size, color));

  Widget _arena() => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: AspectRatio(
      aspectRatio: _view.width / _view.height,
      child: RepaintBoundary(
        child: CustomPaint(painter: _DuelPainter(this), size: Size.infinite),
      ),
    ),
  );

  Widget _choice(DuelCharacter c) {
    final locked = c.stickers > widget.stickers, on = c.id == _mine;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: locked || _playing ? null : () => setState(() => _reset(c)),
        child: Container(
          width: widget.direct ? 108 : 80,
          padding: const EdgeInsets.symmetric(vertical: AppGap.xs, horizontal: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: on ? _mineColor : Colors.transparent, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _picture(c.art, locked),
              Text(
                c.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: lifeText(AppText.label, weight: FontWeight.w800),
              ),
              Text(
                locked
                    ? '스티커 ${c.stickers}개'
                    : widget.direct
                    ? widget.slots[_slotOf(c)].title
                    : c.weapon.label,
                maxLines: widget.direct ? 2 : 1,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: lifeText(
                  AppText.micro,
                  weight: widget.direct && !locked ? FontWeight.w800 : FontWeight.w600,
                  color: widget.direct && !locked ? _mineColor : LifeColors.sub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _picture(DuelArt art, bool locked) => art.file == null
      ? SvgPicture.asset(
          art.asset!,
          width: 42,
          height: 42,
          excludeFromSemantics: true,
          colorFilter: locked ? const ColorFilter.mode(Color(0xFFCFD1DE), BlendMode.srcIn) : null,
        )
      : SkinImage(art.file!, size: 42, fallback: const SizedBox.square(dimension: 42));

  @override
  Widget build(BuildContext context) => widget.wide
      ? _wideView(context)
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _arena(),
            const SizedBox(height: AppGap.sm),
            Text(
              _say,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
            ),
            const SizedBox(height: AppGap.sm),
            SizedBox(height: widget.direct ? 104 : 88, child: _choices()),
          ],
        );

  Widget _choices() => ListView.separated(
    scrollDirection: Axis.horizontal,
    itemCount: widget.characters.length,
    separatorBuilder: (_, _) => const SizedBox(width: AppGap.sm),
    itemBuilder: (_, i) => _choice(widget.characters[i]),
  );
}

/// 테두리 있는 글자. 매번 다시 재지 않게 남겨 둔다.
class _Label {
  _Label(BuildContext context, String text, double size, Color color) {
    final base = DefaultTextStyle.of(context).style.merge(lifeText(size, weight: FontWeight.w900));
    TextPainter make(TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    edge = make(
      TextStyle(
        fontFamily: base.fontFamily,
        fontFamilyFallback: base.fontFamilyFallback,
        fontWeight: base.fontWeight,
        fontSize: size,
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size * .24
          ..strokeJoin = StrokeJoin.round
          ..color = _ink,
      ),
    );
    fill = make(base.copyWith(fontSize: size, color: color));
  }
  late final TextPainter edge, fill;

  /// [x]가 가운데, [y]가 아래
  void paint(Canvas canvas, double x, double y, {bool edged = true}) {
    if (edged) edge.paint(canvas, Offset(x - edge.width / 2, y - edge.height));
    fill.paint(canvas, Offset(x - fill.width / 2, y - fill.height));
  }

  void dispose() {
    edge.dispose();
    fill.dispose();
  }
}

Paint _fill(Color c) => Paint()..color = c;
Paint _line(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeJoin = StrokeJoin.round;

/// 바닥·벽·상자·풀숲은 한 번만 그려 두고 찍는다.
class _Tiles {
  static const _scale = 2.0;

  /// 칸 하나 그림의 크기. 풀과 벽이 칸 밖으로 조금 나온다.
  static const box = Rect.fromLTWH(-8, -18, 66, 76);

  late final wall = _block(const Color(0xFFC4785A), const Color(0xFF7A4B3A));
  late final crate = _block(const Color(0xFFD99A52), const Color(0xFF8A5530), wood: true);
  late final bush = _make(box, (c) {
    c.drawRRect(
      RRect.fromLTRBR(-3, -7, 53, 52, const Radius.circular(13)),
      _fill(const Color(0xFF3F8A35)),
    );
    for (final (x, y) in const [
      (12.0, 6.0),
      (36.0, 2.0),
      (24.0, 20.0),
      (8.0, 30.0),
      (41.0, 27.0),
    ]) {
      c.drawCircle(Offset(x, y), 12, _fill(const Color(0xFF5CB549)));
    }
    for (final (x, y) in const [(14.0, 1.0), (37.0, -2.0), (25.0, 15.0)]) {
      c.drawCircle(Offset(x, y), 6, _fill(const Color(0xFF7FD665)));
    }
  });

  static ui.Image _block(Color top, Color side, {bool wood = false}) => _make(box, (c) {
    c
      ..drawRect(const Rect.fromLTWH(-2, -14, 54, 68), _fill(_ink))
      ..drawRect(const Rect.fromLTWH(0, 36, 50, 14), _fill(side))
      ..drawRect(const Rect.fromLTWH(0, -12, 50, 46), _fill(top));
    if (wood) {
      c
        ..drawRect(const Rect.fromLTWH(7, -5, 36, 32), _line(side, 4))
        ..drawLine(const Offset(7, -5), const Offset(43, 27), _line(side, 4));
    } else {
      c.drawRect(const Rect.fromLTWH(4, -9, 42, 5), _fill(const Color(0x30FFFFFF)));
    }
  });

  static ui.Image _make(Rect area, void Function(Canvas) draw) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(_scale)
      ..translate(-area.left, -area.top);
    draw(canvas);
    final picture = recorder.endRecording();
    final image = picture.toImageSync((area.width * _scale).ceil(), (area.height * _scale).ceil());
    picture.dispose();
    return image;
  }

  void dispose() {
    for (final i in [wall, crate, bush]) {
      i.dispose();
    }
  }
}

class _DuelPainter extends CustomPainter {
  _DuelPainter(this.s) : super(repaint: s._frame);
  final _DuelState s;

  Duel get duel => s._duel;

  /// 이긴 선수를 크게 보여 주는 중
  bool get _cheering => duel.winner != null && s._won > .3;

  void _image(Canvas c, ui.Image image, Rect to, [double alpha = 1]) => c.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    to,
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Colors.white.withValues(alpha: alpha),
  );

  late Rect _area = _view;

  void _inView(void Function(int x, int y) draw) {
    int at(double v, int most) => (v / Duel.tile).floor().clamp(0, most - 1);
    for (var y = at(_area.top - 60, duel.rows); y <= at(_area.bottom + 60, duel.rows); y++) {
      for (var x = at(_area.left - 60, duel.cols); x <= at(_area.right + 60, duel.cols); x++) {
        draw(x, y);
      }
    }
  }

  void _eachTile(DuelTile tile, void Function(double x, double y) draw) {
    _inView((x, y) {
      if (duel.map[y][x] == tile) draw(x * Duel.tile, y * Duel.tile);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = duel.time;
    if (s.widget.wide) {
      _area = Rect.fromCenter(center: s._cam!, width: s._seen.width, height: s._seen.height);
    }
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(size.width / _area.width)
      ..translate(-_area.left, -_area.top)
      ..drawRect(_area, _fill(const Color(0xFF7DB765)));
    if (s._shake > 0 && !s.calm) {
      canvas.translate(sin(t * 90) * s._shake * .5, cos(t * 77) * s._shake * .5);
    }
    canvas.drawRect(Rect.fromLTWH(0, 0, duel.width, duel.height), _fill(const Color(0xFFE7B878)));
    final light = _fill(const Color(0xFFEDC28A));
    _inView((x, y) {
      if ((x + y).isEven) canvas.drawRect(Rect.fromLTWH(x * 50, y * 50, 50, 50), light);
    });
    for (final f in duel.fires) {
      _fire(canvas, f, t);
    }
    _eachTile(DuelTile.water, (x, y) => _water(canvas, x, y, t));
    for (final (tile, image) in [
      (DuelTile.wall, s._tiles.wall),
      (DuelTile.crate, s._tiles.crate),
    ]) {
      _eachTile(tile, (x, y) => _image(canvas, image, _Tiles.box.translate(x, y)));
    }
    for (final (i, star) in duel.stars.indexed) {
      final up = s.calm ? 0.0 : sin(t * 5 + i) * 4;
      canvas
        ..drawCircle(Offset(star.x, star.y), 30, _fill(const Color(0x66FFF3B0)))
        ..save()
        ..translate(star.x, star.y - up)
        ..rotate(-pi / 2)
        ..drawPath(_star(0, 0, 5, 23, 11), _fill(const Color(0xFFFFD33D)))
        ..drawPath(_star(0, 0, 5, 23, 11), _line(_ink, 4))
        ..restore();
    }
    for (final p in [...duel.fighters]..sort((a, b) => a.y.compareTo(b.y))) {
      if (!(_cheering && p == duel.winner)) _fighter(canvas, p, t);
    }
    for (final shot in duel.shots) {
      _shot(canvas, shot, t);
    }
    final me = s._me;
    _eachTile(DuelTile.bush, (x, y) {
      final near = me.playing && (Offset(me.x, me.y) - Offset(x + 25, y + 25)).distance < 62;
      _image(canvas, s._tiles.bush, _Tiles.box.translate(x, y), near ? .55 : .97);
    });
    for (final f in duel.effects) {
      _effect(canvas, f);
    }
    if (duel.winner == null) _fog(canvas);
    for (final p in duel.fighters) {
      if (p.playing && !(_cheering && p == duel.winner)) _bar(canvas, p);
    }
    if (duel.byHand && s._playing && duel.winner == null) {
      final ready = Duel.readyTime - t;
      if (ready > 0) {
        s
            .label('${(ready / Duel.readyTime * 3).ceil()}', 130, Colors.white)
            .paint(canvas, _area.center.dx, _area.center.dy + 40);
      } else if (me.playing && me.lurk > Duel.lurkMax - 1.5) {
        // 너무 오래 숨으면 들킨다고 미리 알려 준다.
        s
            .label(me.lurk < Duel.lurkMax ? '바스락…' : '들켰다!', 30, const Color(0xFFFFD33D))
            .paint(canvas, me.x, me.y - 96);
      }
    }
    if (_cheering) _cheer(canvas, duel.winner!);
    canvas.restore();
    if (s.widget.wide) return;
    canvas
      ..save()
      ..scale(size.width / _view.width)
      ..drawRRect(
        RRect.fromLTRBR(694, 10, 872, 58, const Radius.circular(14)),
        _fill(const Color(0xCC302343)),
      );
    s.label('남은 선수 ${duel.playing.length}', 28, Colors.white).paint(canvas, 783, 53, edged: false);
    canvas.restore();
  }

  void _water(Canvas c, double x, double y, double t) {
    c.drawRect(Rect.fromLTWH(x, y, 50, 50), _fill(const Color(0xFF3FA3D8)));
    final u = sin(t * 2 + x + y) * 5, wave = _line(const Color(0xFFA9E0FF), 3);
    c
      ..drawPath(
        Path()
          ..moveTo(x + 10 + u, y + 18)
          ..quadraticBezierTo(x + 20 + u, y + 11, x + 30 + u, y + 18),
        wave,
      )
      ..drawPath(
        Path()
          ..moveTo(x + 18 - u, y + 36)
          ..quadraticBezierTo(x + 28 - u, y + 29, x + 38 - u, y + 36),
        wave,
      );
  }

  void _fire(Canvas c, DuelFire f, double t) {
    c.drawCircle(Offset(f.x, f.y), f.radius, _fill(const Color(0x77FF7A2E)));
    for (var i = 0; i < 9; i++) {
      final a = i * .7 + t * .4, r = f.radius * (.25 + (i % 3) * .27);
      final h = 16 + sin(t * 13 + i * 2) * 7, x = f.x + cos(a) * r, y = f.y + sin(a) * r;
      for (final (color, q) in const [(Color(0xFFFF5A2E), 1.0), (Color(0xFFFFD33D), .55)]) {
        c.drawPath(
          Path()
            ..moveTo(x - 10 * q, y)
            ..quadraticBezierTo(x - 9 * q, y - h * q, x, y - h * 1.7 * q)
            ..quadraticBezierTo(x + 9 * q, y - h * q, x + 10 * q, y),
          _fill(color),
        );
      }
    }
  }

  void _portrait(Canvas c, DuelFighter p, double side, {bool happy = false}) {
    final who = s._cast[p.id];
    final image =
        s._art[_DuelState._keyOf(happy ? who.happy : who.art)] ??
        s._art[_DuelState._keyOf(who.art)];
    if (image == null) {
      c
        ..drawCircle(Offset.zero, side * .36, _fill(Color(p.weapon.color)))
        ..drawCircle(Offset.zero, side * .36, _line(_ink, 4));
      return;
    }
    // 그림의 가로세로 비율을 지킨다.
    final long = max(image.width, image.height), w = side * image.width / long;
    final to = Rect.fromLTWH(
      -w / 2,
      side * .4 - side * image.height / long,
      w,
      side * image.height / long,
    );
    final paint = Paint()..filterQuality = FilterQuality.medium;
    if (p.hit > 0 && p.playing) {
      paint.colorFilter = const ColorFilter.mode(Color(0x99FFFFFF), BlendMode.srcATop);
    }
    c.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      to,
      paint,
    );
  }

  void _fighter(Canvas c, DuelFighter p, double t) {
    final mine = p == s._me, hidden = p.playing && s._playing && duel.hidden(p);
    if (p.out > 1 || (hidden && !mine)) return;
    if (p.playing) {
      final shadow = Rect.fromCenter(center: Offset(p.x, p.y + 28), width: 62, height: 26);
      c
        ..drawOval(shadow, _fill(mine ? const Color(0x558064C8) : const Color(0x22000000)))
        ..drawOval(shadow, _line(mine ? _mineColor : const Color(0x99E0524D), 5));
    }
    if (p.lock > 0) {
      c.drawLine(
        Offset(p.x, p.y),
        Offset(p.x + cos(p.aim) * 400, p.y + sin(p.aim) * 400),
        _line(const Color(0x887CF3FF), 3),
      );
    }
    final bob = s._playing && p.playing ? sin(t * 10 + p.x * .02).abs() * 5 : 0.0;
    c
      ..save()
      ..translate(p.x, p.y - bob);
    final alpha = p.playing ? (hidden ? .55 : 1.0) : 1 - p.out;
    if (alpha < 1) {
      c.saveLayer(
        const Rect.fromLTWH(-110, -110, 220, 220),
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
    if (!p.playing) {
      c
        ..translate(0, -p.out * 90)
        ..rotate(p.out * 9)
        ..scale(1 - p.out * .6);
    }
    c
      ..save()
      ..scale(cos(p.aim) < 0 ? -1 : 1, 1);
    _portrait(c, p, 80);
    c.restore();
    if (p.playing) _weapon(c, p, t);
    if (p.safe > 0 && p.playing) {
      c.drawCircle(Offset.zero, 46, _line(const Color(0xCCFFFFFF), 6));
    }
    if (p.slow > 0 && p.playing) c.drawCircle(Offset.zero, 40, _fill(const Color(0x55BDE8FF)));
    if (alpha < 1) c.restore();
    c.restore();
  }

  void _weapon(Canvas c, DuelFighter p, double t) {
    c
      ..save()
      ..rotate(p.aim);
    if (cos(p.aim) < 0) c.scale(1, -1);
    final line = _line(_ink, 4);
    void box(double x, double y, double w, double h, int color, [double r = 3]) {
      final shape = RRect.fromLTRBR(x, y, x + w, y + h, Radius.circular(r));
      c
        ..drawRRect(shape, _fill(Color(color)))
        ..drawRRect(shape, line);
    }

    void ball(double x, double y, double r, int color) => c
      ..drawCircle(Offset(x, y), r, _fill(Color(color)))
      ..drawCircle(Offset(x, y), r, line);

    var tip = 62.0;
    switch (p.weapon) {
      case DuelWeapon.shotgun:
        box(12, -3, 16, 12, 0xFF9A5B32);
        box(24, -9, 38, 8, 0xFF6E7585);
        box(24, -1, 38, 8, 0xFF8D95A6);
      case DuelWeapon.snowball:
        box(14, -13, 34, 26, 0xFF4C84C8, 10);
        box(44, -16, 12, 32, 0xFFCFEFFF, 5);
      case DuelWeapon.shell:
        ball(38, 0, 17, 0xFF3FA85D);
        ball(38, 0, 7, 0xFFB8E986);
      case DuelWeapon.sniper:
        box(8, -4, 26, 12, 0xFF8A5A3C);
        box(30, -4, 54, 7, 0xFF4B4E63);
        box(30, -16, 20, 9, 0xFF7CC4FF, 4);
        tip = 88;
      case DuelWeapon.pistols:
        for (final y in const [-13.0, 9.0]) {
          box(22, y, 28, 9, 0xFFFFD33D);
          box(20, y + 5, 9, 11, 0xFF7A4A2B);
        }
        tip = 52;
      case DuelWeapon.firebomb:
        box(28, -9, 16, 22, 0xFF4FB36B, 5);
        box(32, -18, 8, 10, 0xFFF6E7C1);
        c.drawCircle(const Offset(36, -23), 8 + sin(t * 20) * 2, _fill(const Color(0xFFFF7A2E)));
        tip = 46;
      case DuelWeapon.water:
        box(10, -10, 26, 22, 0xFFFFD33D, 8);
        box(34, -7, 26, 14, 0xFF3E7BD6);
        box(16, -20, 16, 11, 0xFFBFE6FF, 4);
      case DuelWeapon.rocket:
        box(-6, -13, 62, 24, 0xFF5E8C4A, 5);
        box(52, -17, 12, 32, 0xFF3F5F33);
        box(14, 8, 10, 14, 0xFF7A4A2B);
        tip = 68;
      case DuelWeapon.acorns:
        box(8, -7, 24, 17, 0xFF8A5A3C);
        for (final y in const [-9.0, -2.0, 5.0]) {
          box(30, y, 32, 6, 0xFFB9BEC9, 2);
        }
        box(14, 8, 17, 17, 0xFFE0A24A, 8);
      case DuelWeapon.spikes:
        for (var i = 0; i < 7; i++) {
          c
            ..save()
            ..rotate((i - 3) * .35);
          box(34, -3, 18, 6, 0xFFE8D2A6);
          c.restore();
        }
        tip = 54;
      case DuelWeapon.claw:
        _claw(c, 38, 17, line);
      case DuelWeapon.ink:
        box(12, -10, 28, 20, 0xFF6B4BB8, 8);
        for (final y in const [-12.0, -4.0, 4.0]) {
          box(38, y, 18, 8, 0xFFA77BFF);
        }
      case DuelWeapon.laser:
        box(10, -8, 34, 16, 0xFFC9D3E6, 8);
        ball(50, 0, 8, 0xFF7CF3FF);
      case DuelWeapon.stars:
        box(8, -12, 40, 24, 0xFFF4F5FA, 6);
        ball(44, -6, 5, 0xFFFFD33D);
        ball(44, 6, 5, 0xFFFFD33D);
    }
    if (p.flash > 0 && p.weapon != DuelWeapon.shell && p.weapon != DuelWeapon.claw) {
      c
        ..drawPath(_star(tip + 10, 0, 5, 23, 9), _fill(const Color(0xFFFFF3B0)))
        ..drawCircle(Offset(tip + 10, 0), 8, _fill(const Color(0xFFFFB33D)));
    }
    c.restore();
  }

  void _claw(Canvas c, double x, double r, Paint line) {
    final path = Path()
      ..moveTo(x, 0)
      ..arcTo(Rect.fromCircle(center: Offset(x, 0), radius: r), .5, 5.28, false)
      ..close();
    c
      ..drawPath(path, _fill(const Color(0xFFFF6B5A)))
      ..drawPath(path, line);
  }

  Path _star(double x, double y, int points, double far, double near) {
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final a = i * pi / points, r = i.isEven ? far : near;
      final o = Offset(x + cos(a) * r, y + sin(a) * r);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    return path..close();
  }

  void _shot(Canvas c, DuelShot b, double t) {
    final w = b.by.weapon, color = Color(w.color), a = atan2(b.vy, b.vx), r = b.spec.radius;
    final line = _line(_ink, 3), paint = _fill(color);
    c.save();
    var up = 0.0;
    if (b.spec.lob) {
      up = sin((1 - b.left / b.total) * pi) * 110;
      c.drawCircle(Offset(b.x, b.y), 10, _fill(const Color(0x33000000)));
    }
    c.translate(b.x, b.y - up);
    if (!b.spec.lob && w != DuelWeapon.shell && w != DuelWeapon.claw) {
      // 날아가는 꼬리
      c
        ..save()
        ..rotate(a)
        ..drawPath(
          Path()
            ..moveTo(-52, 0)
            ..lineTo(0, -r * .7)
            ..lineTo(0, r * .7)
            ..close(),
          _fill(color.withValues(alpha: .5)),
        )
        ..restore();
    }
    switch (w) {
      case DuelWeapon.rocket:
        c.rotate(a);
        final body = Path()
          ..moveTo(24, 0)
          ..lineTo(10, -10)
          ..lineTo(-16, -10)
          ..lineTo(-16, 10)
          ..lineTo(10, 10)
          ..close();
        final nose = Path()
          ..moveTo(24, 0)
          ..lineTo(9, -10)
          ..lineTo(9, 10)
          ..close();
        c
          ..drawCircle(Offset(-24, 0), 9 + sin(t * 40) * 3, _fill(const Color(0xFFFFB33D)))
          ..drawPath(body, _fill(const Color(0xFFF4F5FA)))
          ..drawPath(body, line)
          ..drawPath(nose, paint)
          ..drawPath(nose, line);
      case DuelWeapon.firebomb:
        c.rotate(b.spin);
        final bottle = RRect.fromLTRBR(-9, -13, 9, 13, const Radius.circular(6));
        c
          ..drawRRect(bottle, _fill(const Color(0xFF4FB36B)))
          ..drawRRect(bottle, line)
          ..drawCircle(const Offset(0, -19), 8, paint);
      case DuelWeapon.stars:
        c.rotate(b.spin * .6);
        final star = _star(0, 0, 5, 16, 7);
        c
          ..drawPath(star, paint)
          ..drawPath(star, line);
      case DuelWeapon.claw:
        c.rotate(b.spin);
        _claw(c, 0, 17, line);
      case DuelWeapon.shell:
        c
          ..rotate(b.spin)
          ..drawCircle(Offset.zero, 16, paint)
          ..drawCircle(Offset.zero, 16, line)
          ..drawLine(const Offset(-10, 0), const Offset(10, 0), line)
          ..drawLine(const Offset(0, -10), const Offset(0, 10), line);
      case DuelWeapon.spikes || DuelWeapon.acorns || DuelWeapon.sniper:
        final oval = Rect.fromCenter(center: Offset.zero, width: r * 3.8, height: r * 1.8);
        c
          ..rotate(a)
          ..drawOval(oval, paint)
          ..drawOval(oval, line);
      default:
        c
          ..drawCircle(Offset.zero, r, paint)
          ..drawCircle(Offset.zero, r, line)
          ..drawCircle(Offset(-r * .3, -r * .3), r * .3, _fill(const Color(0xBBFFFFFF)));
    }
    c.restore();
  }

  void _effect(Canvas c, DuelFx f) {
    final u = (1 - f.left / f.total).clamp(0.0, 1.0), alpha = 1 - u * u, at = Offset(f.x, f.y);
    Color faded(int color) => Color(color).withValues(alpha: alpha);
    switch (f.kind) {
      case DuelFxKind.boom:
        c
          ..drawCircle(at, f.radius * (.4 + u * .7), _fill(faded(0xFFFF7A2E)))
          ..drawCircle(at, f.radius * (.3 + u * .45), _fill(faded(0xFFFFD33D)))
          ..drawCircle(at, f.radius * .3 * (1 - u), _fill(faded(0xFFFFFFFF)));
      case DuelFxKind.beam:
        for (final (w, color) in [(24.0, 0xFF7CF3FF), (10.0, 0xFFFFFFFF)]) {
          c.drawLine(
            at,
            Offset(f.x2, f.y2),
            _line(faded(color), w * (1 - u))..strokeCap = StrokeCap.round,
          );
        }
      case DuelFxKind.number:
        s.label('${f.number}', 26, Colors.white).paint(c, f.x, f.y - u * 34);
      case DuelFxKind.out || DuelFxKind.crate || DuelFxKind.puff:
        final small = f.kind == DuelFxKind.puff, n = small ? 6 : 12, far = small ? 28.0 : 90.0;
        for (var i = 0; i < n; i++) {
          final a = i / n * 2 * pi;
          c.drawCircle(
            at + Offset(cos(a), sin(a)) * far * u,
            (small ? 6 : 11) * (1 - u),
            _fill(faded(f.color)),
          );
        }
    }
  }

  void _fog(Canvas c) {
    final all = _area.inflate(20);
    final hole = Rect.fromCircle(center: Offset(duel.centerX, duel.centerY), radius: duel.zone);
    c
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(all)
          ..addOval(hole),
        _fill(const Color(0xC06FA83C)),
      )
      ..drawOval(hole, _line(const Color(0xFFD7F58A), 6));
  }

  void _bar(Canvas c, DuelFighter p) {
    final mine = p == s._me;
    if (s._playing && duel.hidden(p) && !mine) return;
    final y = p.y - 62;
    s
        .label(s._cast[p.id].name, 24, mine ? const Color(0xFFD9C8FF) : Colors.white)
        .paint(c, p.x, y + 2);
    c
      ..drawRRect(
        RRect.fromLTRBR(p.x - 40, y + 3, p.x + 40, y + 18, const Radius.circular(5)),
        _fill(_ink),
      )
      ..drawRRect(
        RRect.fromLTRBR(
          p.x - 37,
          y + 6,
          p.x - 37 + 74 * p.hp / Duel.maxHp,
          y + 15,
          const Radius.circular(3),
        ),
        _fill(mine ? const Color(0xFF5BE07A) : const Color(0xFFFF5F5A)),
      );
  }

  void _cheer(Canvas c, DuelFighter w) {
    final x = w.x.clamp(110.0, duel.width - 110), y = w.y.clamp(230.0, duel.height - 100);
    final jump = s.calm ? 0.0 : sin(s._won * 9).abs() * 16;
    c
      ..drawCircle(Offset(x, y), 105, _fill(const Color(0x66FFFFFF)))
      ..save()
      ..translate(x, y - jump);
    _portrait(c, w, 180, happy: true);
    c.restore();
    final text = s.label(s._gift, 38, _ink);
    final half = min(text.fill.width / 2 + 28, duel.width / 2 - 12);
    final mid = x.clamp(half + 12, duel.width - half - 12);
    final tag = RRect.fromLTRBR(
      mid - half,
      y - 205,
      mid + half,
      y - 135,
      const Radius.circular(22),
    );
    c
      ..drawRRect(tag, _fill(Colors.white))
      ..drawRRect(tag, _line(_mineColor, 6));
    c.save();
    // 긴 이름은 칸에 맞춰 줄인다.
    final k = min(1.0, (half * 2 - 40) / text.fill.width);
    c
      ..translate(mid, y - 170)
      ..scale(k);
    text.paint(c, 0, text.fill.height / 2, edged: false);
    c.restore();
  }

  @override
  bool shouldRepaint(_DuelPainter old) => true;
}

/// 왼손 핸들. 손을 대지 않으면 왼쪽 아래에서 기다린다.
class _StickPainter extends CustomPainter {
  _StickPainter(this.s, this.home) : super(repaint: s._frame);
  final _DuelState s;
  final Offset home;

  @override
  void paint(Canvas canvas, Size size) {
    final at = s._from ?? home;
    canvas
      ..drawCircle(at, _reach + 14, _fill(const Color(0x55302343)))
      ..drawCircle(at, _reach + 14, _line(const Color(0x99FFFFFF), 4))
      ..drawCircle(s._to ?? at, 32, _fill(const Color(0xE6FFFFFF)));
  }

  @override
  bool shouldRepaint(_StickPainter old) => true;
}

/// 오른쪽 위 작은 지도. 나(보라), 보이는 상대(빨강), 별(노랑), 독구름이 닿지 않는 곳
class _MiniMap extends CustomPainter {
  _MiniMap(this.s) : super(repaint: s._frame);
  final _DuelState s;

  @override
  void paint(Canvas canvas, Size size) {
    final duel = s._duel, k = size.width / duel.width;
    canvas
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)))
      ..drawRect(Offset.zero & size, _fill(const Color(0xCC5C8A2E)))
      ..drawCircle(
        Offset(duel.centerX, duel.centerY) * k,
        duel.zone * k,
        _fill(const Color(0xFFE7B878)),
      );
    for (final star in duel.stars) {
      canvas.drawCircle(Offset(star.x, star.y) * k, 2.5, _fill(const Color(0xFFFFF1AC)));
    }
    for (final p in duel.playing) {
      if (p == s._me || duel.hidden(p)) continue;
      canvas.drawCircle(Offset(p.x, p.y) * k, 3.5, _fill(const Color(0xFFD8362F)));
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)),
      _line(_ink, 6),
    );
    final me = s._me;
    if (me.playing) {
      canvas
        ..drawCircle(Offset(me.x, me.y) * k, 5.5, _fill(Colors.white))
        ..drawCircle(Offset(me.x, me.y) * k, 4, _fill(_mineColor));
    }
  }

  @override
  bool shouldRepaint(_MiniMap old) => true;
}

/// 대결 화면의 제목. [open]이면 반짝이고, 누르면 흔들린다. 일곱 번 누르면 [onFound].
class DuelTitle extends StatefulWidget {
  const DuelTitle(this.text, {super.key, required this.open, required this.onFound});
  final String text;
  final bool open;
  final VoidCallback onFound;

  static const taps = 7;

  @override
  State<DuelTitle> createState() => _DuelTitleState();
}

class _DuelTitleState extends State<DuelTitle> with TickerProviderStateMixin {
  late final _shine = AnimationController(vsync: this, duration: const Duration(seconds: 3));
  late final _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  int _taps = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(DuelTitle old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final move = widget.open && !MediaQuery.disableAnimationsOf(context);
    if (move == _shine.isAnimating) return;
    move ? _shine.repeat() : _shine.stop();
  }

  void _tap() {
    HapticFeedback.selectionClick();
    _shake.forward(from: 0);
    if (++_taps < DuelTitle.taps) return;
    _taps = 0;
    HapticFeedback.heavyImpact();
    widget.onFound();
  }

  @override
  void dispose() {
    _shine.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.open) return Text(widget.text);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_shine, _shake]),
        builder: (_, _) {
          final u = _shake.value;
          return Transform.rotate(
            angle: _shake.isAnimating ? sin(u * pi * 6) * .09 * (1 - u) : 0,
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (r) => LinearGradient(
                colors: const [
                  Color(0xFF6A4BC0),
                  Color(0xFFD9822B),
                  Color(0xFF1F8FA6),
                  Color(0xFF6A4BC0),
                ],
                tileMode: TileMode.repeated,
                transform: _Slide(_shine.value),
              ).createShader(r),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.text),
                  const SizedBox(width: AppGap.xs),
                  const Icon(Icons.auto_awesome, size: AppText.heading, color: Colors.white),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Slide extends GradientTransform {
  const _Slide(this.t);
  final double t;
  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * t, 0, 0);
}
