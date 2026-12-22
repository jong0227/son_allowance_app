import 'dart:math';

import 'package:forge2d/forge2d.dart' hide Transform;

// 구슬 오래 버티기: 무작위로 만든 길을 구슬이 굴러 내려간다. 맨 아래 문으로 빠지면 탈락,
// 마지막까지 남은 구슬이 이긴다. 물리는 Forge2D(Box2D)로 처음부터 끝까지 미리 계산해 두고
// ([MarbleRace.run]) 화면은 그 기록을 재생하기만 한다. 같은 씨앗이면 늘 같은 경기다.
//
// 이어진 통로, 끝판 슬로모션, 다투는 두 구슬을 같이 잡는 카메라, 옆 구슬을 밀어내는 '팡'은
// lazygyu/roulette(MIT, https://github.com/lazygyu/roulette)를 보고 배웠다. 코드와 지도는
// 옮겨 오지 않고 새로 만들었다. 그 이름은 상표라서 우리 게임에 쓰지 않는다.

enum MarbleBlockKind { bar, pin, spinner, bumper, bubble }

/// 길 위의 장애물. [r]이 0이면 막대([hw]×[hh], 반쪽 길이), 아니면 원.
class MarbleBlock {
  MarbleBlock(this.kind, this.x, this.y,
      {this.hw = 0, this.hh = 0, this.r = 0, this.angle = 0, this.spin = 0});
  final MarbleBlockKind kind;
  final double x, y, hw, hh, r, angle;

  /// 1초에 도는 각도(라디안)
  final double spin;

  /// 터진 프레임. 방울만 터진다.
  int? poppedAt;

  double angleAt(double frame) => angle + spin * frame / MarbleRace.fps;
}

typedef MarblePoint = (double x, double y);

class MarbleRace {
  MarbleRace._(this._course, this.xs, this.ys, this.angles, this.outAt, this.winner, this.bursts,
      this.clock);

  static const width = 12.0;
  static const radius = 0.32;
  static const fps = 60;

  final _Course _course;

  /// [프레임][구슬] 자리와 구른 각도
  final List<List<double>> xs, ys, angles;

  /// 구슬마다 문을 빠져나간 프레임. 이긴 구슬은 [frames].
  final List<int> outAt;
  final int winner;

  /// 옆 구슬을 밀어낸 '팡': (프레임, 구슬)
  final List<(int, int)> bursts;

  /// 프레임마다 화면에서 몇 초째인지. 끝판은 느리게 간다.
  final List<double> clock;

  int get count => outAt.length;
  int get frames => ys.length;
  double get seconds => clock.last;
  List<List<MarblePoint>> get lines => _course.lines;
  List<MarbleBlock> get blocks => _course.blocks;

  /// 좁은 문이 시작하는 높이와, 지나면 탈락하는 높이
  double get gate => _course.gate;
  double get goal => _course.goal;

  /// 한 개만 남은 프레임
  late final int decidedAt = [
    for (final f in outAt)
      if (f < frames) f,
  ].reduce(max);

  /// 화면 시간 [t]초의 프레임(소수). 느린 장면에서는 두 프레임 사이를 잇는다.
  double frameAt(double t) {
    if (t <= 0) return 0;
    if (t >= clock.last) return frames - 1;
    var lo = 0, hi = frames - 1;
    while (hi - lo > 1) {
      final mid = (lo + hi) >> 1;
      clock[mid] <= t ? lo = mid : hi = mid;
    }
    return lo + (t - clock[lo]) / (clock[hi] - clock[lo]);
  }

  MarblePoint at(double frame, int i) {
    final f = frame.floor(), g = min(f + 1, frames - 1), u = frame - f;
    return (xs[f][i] + (xs[g][i] - xs[f][i]) * u, ys[f][i] + (ys[g][i] - ys[f][i]) * u);
  }

  /// 남은 구슬을 위에 있는 것부터. 맨 앞이 지금 1등(가장 오래 버티는 중)이다.
  List<int> standing(int frame) => [
        for (var i = 0; i < count; i++)
          if (outAt[i] > frame) i,
      ]..sort((a, b) => ys[frame][a].compareTo(ys[frame][b]));

  /// 너무 짧거나 긴 경기는 버리고 새로 만든다.
  static MarbleRace run(int count, int seed) {
    for (var s = seed;; s += 7919) {
      final race = _try(count, Random(s));
      if (race != null) return race;
    }
  }

  static const _minSeconds = 16.0, _maxSeconds = 46.0;

  static MarbleRace? _try(int n, Random r) {
    final course = _Course(r);
    final world = World(Vector2(0, 10));
    final popped = <Body>{};
    world.setContactListener(_Pops(popped));
    final ground = world.createBody(BodyDef());
    for (final line in course.lines) {
      for (var i = 1; i < line.length; i++) {
        ground.createFixture(FixtureDef(
            EdgeShape()
              ..set(Vector2(line[i - 1].$1, line[i - 1].$2), Vector2(line[i].$1, line[i].$2)),
            friction: 0.15,
            restitution: 0.15));
      }
    }
    for (final b in course.blocks) {
      final body = world.createBody(BodyDef(
          type: b.spin == 0 ? BodyType.static : BodyType.kinematic,
          position: Vector2(b.x, b.y),
          angle: b.angle,
          angularVelocity: b.spin,
          userData: b));
      final Shape shape =
          b.r > 0 ? CircleShape(radius: b.r) : (PolygonShape()..setAsBoxXY(b.hw, b.hh));
      body.createFixture(FixtureDef(shape,
          friction: 0.15,
          restitution: switch (b.kind) {
            MarbleBlockKind.bumper => 1.25,
            MarbleBlockKind.bubble => 0.9,
            _ => 0.3,
          }));
    }
    // 출발 자리를 섞는다. 어느 구슬이 앞줄인지도 무작위.
    final place = [for (var i = 0; i < n; i++) i]..shuffle(r);
    final marbles = [
      for (var i = 0; i < n; i++)
        world.createBody(BodyDef(
            type: BodyType.dynamic,
            position: Vector2(
                4.2 + place[i] % 5 * 0.85 + r.nextDouble() * 0.1, 2.2 - place[i] ~/ 5 * 0.8),
            linearVelocity: Vector2(r.nextDouble() * 3 - 1.5, 0),
            bullet: true,
            allowSleep: false))
          ..createFixture(FixtureDef(CircleShape(radius: radius),
              density: 1 + r.nextDouble() * 0.6, friction: 0.15, restitution: 0.25)),
    ];

    final xs = <List<double>>[], ys = <List<double>>[], angles = <List<double>>[];
    final out = List.filled(n, -1);
    final bursts = <(int, int)>[];
    final clock = <double>[];
    final restY = List.filled(n, 0.0), restX = List.filled(n, 0.0);
    var left = n, end = -1, time = 0.0, slowed = 0.0;
    var nextBurst = 150 + r.nextInt(120);

    for (var f = 0;; f++) {
      xs.add([for (final m in marbles) m.position.x]);
      ys.add([for (final m in marbles) m.position.y]);
      angles.add([for (final m in marbles) m.angle]);
      clock.add(time);
      if (f == end) break;

      // 둘만 남아 문 앞에서 다투면 느리게 보여 준다. 끼어서 오래 걸리면 풀어 준다.
      var speed = 1.0;
      if (left == 2 && slowed < 5) {
        var y = 0.0;
        for (var i = 0; i < n; i++) {
          if (out[i] < 0) y = max(y, ys[f][i]);
        }
        speed = ((course.gate + 0.6 - y).abs() / 3.5).clamp(0.22, 1.0);
      }
      time += 1 / fps / speed;
      slowed += (1 / speed - 1) / fps;
      if (time > _maxSeconds) return null;

      if (f == nextBurst && left > 1) {
        nextBurst = f + 100 + r.nextInt(170);
        final alive = [
          for (var i = 0; i < n; i++)
            if (out[i] < 0) i,
        ];
        final who = alive[r.nextInt(alive.length)];
        bursts.add((f, who));
        for (final i in alive) {
          if (i == who) continue;
          final away = marbles[i].position - marbles[who].position;
          final d = away.length;
          if (d > 0 && d < 4) {
            marbles[i].applyLinearImpulse(
                away..scale(pow(1 - d / 4, 2) * 7 * marbles[i].mass / d));
          }
        }
      }
      if (f % 90 == 89) {
        // 한참 제자리인 구슬은 튕겨 준다(틈에 끼는 일 방지).
        for (var i = 0; i < n; i++) {
          final p = marbles[i].position;
          if (out[i] < 0 && (p.x - restX[i]).abs() + (p.y - restY[i]).abs() < 0.5) {
            marbles[i].applyLinearImpulse(Vector2(
                (r.nextDouble() * 8 - 4) * marbles[i].mass, -r.nextDouble() * 5 * marbles[i].mass));
          }
          restX[i] = p.x;
          restY[i] = p.y;
        }
      }
      for (var k = 0; k < 2; k++) {
        world.stepDt(1 / fps / 2);
        for (final b in popped) {
          (b.userData! as MarbleBlock).poppedAt = f + 1;
          world.destroyBody(b);
        }
        popped.clear();
      }
      for (var i = 0; i < n; i++) {
        if (out[i] >= 0 || left == 1) continue;
        final p = marbles[i].position;
        if (p.x < -1 || p.x > width + 1) return null; // 벽을 뚫었으면 버린다.
        if (p.y < course.goal) continue;
        out[i] = f + 1;
        marbles[i].setActive(false);
        if (--left == 1) end = f + 1 + fps * 2; // 이긴 구슬을 2초 더 보여 준다.
      }
    }
    if (time < _minSeconds) return null;
    final winner = out.indexOf(-1);
    out[winner] = ys.length;
    return MarbleRace._(course, xs, ys, angles, out, winner, bursts, clock);
  }
}

/// 구슬이 닿은 방울을 모아 둔다. 튕긴 다음에 없앤다.
class _Pops extends ContactListener {
  _Pops(this.popped);
  final Set<Body> popped;

  @override
  void endContact(Contact contact) {
    for (final b in [contact.bodyA, contact.bodyB]) {
      if (b.userData case MarbleBlock(kind: MarbleBlockKind.bubble)) popped.add(b);
    }
  }
}

/// 한 판의 길. 양옆 벽은 처음부터 끝까지 이어지고, 구간을 섞어 이어 붙인다.
class _Course {
  _Course(this.r) {
    final parts = [_bend, _pins, _slats, _wheels, _bubbles, _bumpers, _fork, _zigzag, _mill]
      ..shuffle(r);
    for (final part in parts.take(5)) {
      part();
    }
    _finish();
    lines
      ..add(_left)
      ..add(_right);
  }

  final Random r;
  final lines = <List<MarblePoint>>[];
  final blocks = <MarbleBlock>[];
  final _left = <MarblePoint>[(3.6, -3), (3.6, 3)], _right = <MarblePoint>[(8.4, -3), (8.4, 3)];
  double _y = 3;
  late final double gate, goal;

  static const _l = 0.35, _r = MarbleRace.width - 0.35;

  double _between(double a, double b) => a + r.nextDouble() * (b - a);
  int get _side => r.nextBool() ? 1 : -1;

  /// 양쪽 벽을 [l]·[right]로 옮긴다. 좁아질 때는 구슬이 멈추지 않게 비탈을 준다.
  void _to(double l, double right, {double slope = 0.62, double atLeast = 0}) {
    final a = _left.last.$1, b = _right.last.$1;
    _y += max(atLeast, max((l - a).abs(), (right - b).abs()) * slope);
    _left.add((l, _y));
    _right.add((right, _y));
  }

  void _wide() => _to(_l, _r, slope: 0.5);
  void _down(double h) => _to(_left.last.$1, _right.last.$1, atLeast: h);

  void _bar(double x, double y, double hw, double angle, {double spin = 0, double hh = 0.1}) =>
      blocks.add(MarbleBlock(spin == 0 ? MarbleBlockKind.bar : MarbleBlockKind.spinner, x, y,
          hw: hw, hh: hh, angle: angle, spin: spin));
  void _pin(double x, double y) =>
      blocks.add(MarbleBlock(MarbleBlockKind.pin, x, y, hw: 0.2, hh: 0.2, angle: pi / 4));

  /// 굽이굽이 미끄럼길
  void _bend() {
    var c = r.nextBool() ? 3.0 : 9.0;
    const half = 1.45;
    for (var i = 0; i < 4; i++) {
      _to(c - half, c + half, slope: 0.7);
      _down(_between(0.8, 1.6));
      if (i.isOdd) _pin(c + _between(-0.3, 0.3), _y);
      c = c < 6 ? _between(8, 9.8) : _between(2.2, 4);
    }
  }

  /// 다이아몬드 못밭
  void _pins() {
    _wide();
    final top = _y + 0.6;
    for (var row = 0; row < 5; row++) {
      for (var x = row.isEven ? 1.6 : 2.7; x < _r - 0.9; x += 2.2) {
        _pin(x + _between(-0.12, 0.12), top + row * 1.35);
      }
    }
    _down(7);
  }

  /// 엇갈린 빗살
  void _slats() {
    _wide();
    final side = _side;
    for (var row = 0; row < 3; row++) {
      for (var i = 0; i < 6; i++) {
        _bar(1.5 + i * 1.8, _y + 1 + row * 2, 0.6, pi / 4 * (row.isEven ? side : -side));
      }
    }
    _down(6.4);
  }

  /// 서로 반대로 도는 바람개비 두 줄
  void _wheels() {
    _wide();
    final spin = _between(2.4, 3.6) * _side;
    for (var i = 0; i < 4; i++) {
      _bar(1.95 + i * 2.7, _y + 1.6, 1.0, _between(0, pi), spin: i.isEven ? spin : -spin);
    }
    for (var i = 0; i < 3; i++) {
      _bar(3.3 + i * 2.7, _y + 4.3, 1.0, _between(0, pi), spin: i.isEven ? -spin : spin);
    }
    _down(6.2);
  }

  /// 닿으면 터지는 방울
  void _bubbles() {
    _wide();
    for (var row = 0; row < 5; row++) {
      for (var i = 0; i < (row.isEven ? 8 : 7); i++) {
        blocks.add(MarbleBlock(
            MarbleBlockKind.bubble, (row.isEven ? 1.1 : 1.8) + i * 1.4, _y + 0.9 + row * 1.25,
            r: 0.46));
      }
    }
    _down(6.8);
  }

  /// 세게 튕기는 범퍼
  void _bumpers() {
    _wide();
    for (final (x, dy) in [(2.6, 1.3), (9.4, 1.3), (6.0, 3.0), (2.4, 4.8), (9.6, 4.8)]) {
      blocks.add(MarbleBlock(
          MarbleBlockKind.bumper, x + _between(-0.4, 0.4), _y + dy + _between(-0.2, 0.2),
          r: _between(0.6, 0.85)));
    }
    _down(6.4);
  }

  /// 갈림길: 한쪽은 못 사이로 빨리, 다른 쪽은 계단으로 천천히
  void _fork() {
    _wide();
    final y = _y + 0.8, flip = r.nextBool();
    double at(double x) => flip ? MarbleRace.width - x : x;
    lines.add([
      (6, y),
      (at(7.1), y + 1.6),
      (at(7.1), y + 6.2),
      (6, y + 7.4),
      (at(4.9), y + 6.2),
      (at(4.9), y + 1.6),
      (6, y),
    ]);
    for (var i = 0; i < 3; i++) {
      final dy = y + 1.8 + i * 1.7;
      lines.add(i.isEven
          ? [(at(_l), dy), (at(3.4), dy + 1.0)]
          : [(at(4.9), dy), (at(1.8), dy + 1.0)]);
      _pin(at(8.4), dy + 0.3);
      _pin(at(10.3), dy + 0.3);
      _pin(at(9.35), dy + 1.1);
    }
    _down(8.6);
  }

  /// 지그재그 선반
  void _zigzag() {
    _wide();
    var left = r.nextBool();
    for (var i = 0; i < 3; i++) {
      final y = _y + 0.4 + i * 2.7, gap = _between(1.7, 2.6), drop = _between(1.9, 2.5);
      final a = left ? _l : _r, b = left ? _r - gap : _l + gap;
      lines.add([(a, y), (b, y + drop)]);
      left = !left;
    }
    _down(8.8);
  }

  /// 천천히 도는 큰 풍차
  void _mill() {
    _to(1.6, 10.4);
    final spin = _between(1.0, 1.7) * _side, start = _between(0, pi);
    for (var i = 0; i < 2; i++) {
      _bar(6, _y + 3.6, 3.0, start + i * pi / 2, spin: spin, hh: 0.13);
    }
    _pin(2.1, _y + 0.9);
    _pin(9.9, _y + 0.9);
    _down(7.4);
  }

  /// 마지막: 깔때기 끝의 좁은 문을 막대가 돌며 막아선다.
  void _finish() {
    _wide();
    for (var i = 0; i < 5; i++) {
      _pin(1.9 + i * 2.05, _y + 0.8);
      if (i < 4) _pin(2.9 + i * 2.05, _y + 2.1);
    }
    _down(3.2);
    _to(5.38, 6.62, slope: 0.85);
    gate = _y;
    final side = _side;
    _bar(6 + side * 1.35, gate - 0.45, 1.75, _between(0, pi),
        spin: -side * _between(1.0, 1.5), hh: 0.12);
    _down(3.4);
    goal = _y;
  }
}
