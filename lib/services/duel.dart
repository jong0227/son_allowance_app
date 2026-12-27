import 'dart:math';

/// 대결 게임의 계산. 화면과 따로 두어 테스트에서도 돌린다.
/// 모두 알아서 싸우고 마지막에 남은 선수가 이긴다. 거리의 단위는 [Duel.width]×[Duel.height] 판의 칸이다(칸 하나가 [Duel.tile]).

/// 쏘아 보내는 것 하나의 성질
class DuelShotSpec {
  const DuelShotSpec({
    required this.speed,
    this.life = 0,
    required this.radius,
    required this.damage,
    this.slow = 0,
    this.bounce = 0,
    this.pierce = false,
    this.back = false,
    this.lob = false,
    this.boom = 0,
    this.fire = 0,
    this.push = 55,
    this.home = 0,
  });
  final double speed, life, radius, damage, slow, push, home;

  /// 벽에 튕기는 횟수
  final int bounce;

  /// 맞혀도 지나간다 / 되돌아온다 / 던져서 벽을 넘는다
  final bool pierce, back, lob;

  /// 터지는 반지름, 불이 남는 시간
  final double boom, fire;
}

/// 무기마다 쏘는 방식이 다르다. [power]는 이기는 비율이 비슷하도록 맞춘 값(테스트가 지킨다).
enum DuelWeapon {
  shotgun('샷건', 0xFFFF9A4D, 1.9, 1.25, 210,
      DuelShotSpec(speed: 620, life: .36, radius: 8, damage: 9), fan: 6, spread: .62),
  snowball('눈덩이 대포', 0xFFBDE8FF, 1.55, 1.15, 330,
      DuelShotSpec(speed: 470, life: .8, radius: 15, damage: 19, slow: 1.3)),
  shell('튕기는 등딱지', 0xFF4FD17A, 1.5, 1.35, 380,
      DuelShotSpec(speed: 520, life: 1.9, radius: 14, damage: 20, bounce: 4)),
  sniper('저격총', 0xFFFFE27A, .86, 2.3, 560,
      DuelShotSpec(speed: 1250, life: .55, radius: 7, damage: 36, pierce: true)),
  pistols('쌍권총', 0xFFA6E84F, 1.29, 1.2, 320,
      DuelShotSpec(speed: 680, life: .55, radius: 7, damage: 9), burst: 4, gap: .11, twin: true),
  firebomb('화염병', 0xFFFF7A2E, 1.75, 1.9, 310,
      DuelShotSpec(speed: 480, radius: 12, damage: 16, lob: true, boom: 74, fire: 2.8)),
  water('물대포', 0xFF5AB4FF, 1.36, 1.5, 250,
      DuelShotSpec(speed: 560, life: .52, radius: 12, damage: 5.5, push: 150), burst: 9, gap: .06),
  rocket('로켓', 0xFFFF5A4D, 1.21, 2.1, 430,
      DuelShotSpec(speed: 430, life: 1.25, radius: 12, damage: 32, boom: 88)),
  acorns('도토리 기관총', 0xFFD98A4A, 1.55, 1.7, 330,
      DuelShotSpec(speed: 640, life: .58, radius: 6, damage: 5.5), burst: 11, gap: .065, wild: .3),
  spikes('사방 가시', 0xFFC9A27C, 1.95, 1.1, 250,
      DuelShotSpec(speed: 560, life: .6, radius: 9, damage: 17), ring: 14),
  claw('집게 부메랑', 0xFFFF8878, 1.7, 1.6, 280,
      DuelShotSpec(speed: 520, life: 1.25, radius: 15, damage: 16, back: true, pierce: true)),
  ink('먹물 세 줄기', 0xFFA77BFF, 2.35, 1.5, 300,
      DuelShotSpec(speed: 430, life: .8, radius: 12, damage: 12, slow: .7), fan: 3, spread: .5),
  laser('레이저', 0xFF7CF3FF, 1.15, 1.7, 420, null),
  stars('유도 별 미사일', 0xFFFFD33D, .93, 1.8, 400,
      DuelShotSpec(speed: 330, life: 1.7, radius: 10, damage: 13, home: 3.2), fan: 3, spread: 1.3);

  const DuelWeapon(this.label, this.color, this.power, this.cooldown, this.range, this.shot,
      {this.fan = 0, this.spread = 0, this.burst = 0, this.gap = 0, this.twin = false, this.wild = 0, this.ring = 0});
  final String label;
  final int color;
  final double power, cooldown, range;

  /// null이면 레이저(곧은 빛)
  final DuelShotSpec? shot;
  final int fan, burst, ring;
  final double spread, gap, wild;
  final bool twin;

  static const beamLength = 520.0, beamDamage = 34.0, beamWait = .3;
}

/// #벽, o나무 상자(로켓에 부서짐), ~물(총알만 지나감), g풀숲(숨는 곳), .길
enum DuelTile { road, wall, crate, water, bush }

/// 사람이 움직이는 판의 난이도. 주고받는 피해는 늘 같고 상대가 얼마나 잘 겨누고 피하는지만 다르다.
/// 이름은 저장값이라 바꾸지 말 것.
enum DuelLevel {
  easy('쉬움', '천천히 쏘고 자주 빗나가요', wobble: .6, lead: 0, wait: 2.8, think: .5, dodge: 0),
  normal('보통', '가끔 피하고 조금 빗나가요', wobble: .3, lead: .3, wait: 1.35, think: .35, dodge: .25),
  hard('어려움', '잘 겨누고 총알을 자주 피해요', wobble: .15, lead: .6, wait: 1.1, think: .25, dodge: .6),
  expert(
    '아주 어려움',
    '움직일 곳을 미리 겨누고 굴러서 피해요',
    wobble: .05,
    lead: .9,
    wait: .95,
    think: .15,
    dodge: .9,
    rolls: true,
  );

  const DuelLevel(
    this.label,
    this.hint, {
    required this.wobble,
    required this.lead,
    required this.wait,
    required this.think,
    required this.dodge,
    this.rolls = false,
  });
  final String label, hint;

  /// 겨눈 곳에서 빗나가는 정도, 움직일 곳을 미리 겨누는 정도, 다음에 쏠 때까지의 배수,
  /// 생각하는 간격(초), 날아오는 것을 알아채고 피할 확률
  final double wobble, lead, wait, think, dodge;
  final bool rolls;

  static DuelLevel of(String? name) => values.asNameMap()[name] ?? normal;
}

class DuelFighter {
  DuelFighter(this.id, this.weapon, this.x, this.y);

  /// 화면이 붙인 번호
  final int id;
  final DuelWeapon weapon;
  double x, y, vx = 0, vy = 0, hp = Duel.maxHp, aim = 0;
  double cooldown = 1, hit = 0, slow = 0, flash = 0, turn = 1;

  /// 쏘거나 맞아서 풀숲에서도 보이는 남은 시간
  double shown = 0;

  /// 0보다 크면 진 뒤로 흐른 시간
  double out = 0;
  DuelFighter? beatenBy;

  /// 사람이 움직이는 선수. 가는 쪽은 [moveX], [moveY]
  bool direct = false;
  double moveX = 0, moveY = 0;

  /// 구르기를 다시 할 수 있을 때까지 남은 시간, 구르는 동안 맞지 않는 남은 시간
  double rollWait = 0, safe = 0;

  /// 별을 주워 세진 만큼(1이 보통)
  double boost = 1;

  /// 레이저를 모으는 남은 시간
  double lock = 0;

  /// 풀숲에 숨어 있던 시간. 나와 있으면 줄어든다.
  double lurk = 0;

  double _calm = 0, _think = 0, _burn = 0, _gap = 0, _side = 0;
  int _left = 0;
  bool _weak = false;
  DuelFighter? _target;
  Point<double>? _go, _roam;

  bool get playing => out == 0;
}

class DuelShot {
  DuelShot(this.by, this.spec, this.x, this.y, this.vx, this.vy, this.left) : total = left;
  final DuelFighter by;
  final DuelShotSpec spec;
  double x, y, vx, vy, left, total, spin = 0;
  late int _bounce = spec.bounce;
  bool _back = false;
  final _seen = <DuelFighter>{};

  /// 이 총알을 알아채고 피하는 선수인지
  final _noticed = <DuelFighter, bool>{};
}

/// 진 선수가 떨어뜨리는 별. 주우면 체력이 차고 조금 세진다. 직접 하는 판에만 나온다.
class DuelStar {
  DuelStar(this.x, this.y);
  final double x, y;
}

class DuelFire {
  DuelFire(this.by, this.x, this.y, this.radius, this.left);
  final DuelFighter by;
  final double x, y, radius;
  double left;
}

enum DuelFxKind { number, out, boom, crate, beam, puff }

class DuelFx {
  DuelFx(this.kind, this.x, this.y, this.left,
      {this.color = 0, this.radius = 0, this.number = 0, this.x2 = 0, this.y2 = 0})
      : total = left;
  final DuelFxKind kind;
  final double x, y, x2, y2, radius, total;
  final int color, number;
  double left;
}

class Duel {
  /// [direct]번째 선수를 사람이 움직이면 판의 규칙이 달라진다([byHand]).
  Duel(List<DuelWeapon> cast, {int? seed, int? direct, this.level = DuelLevel.normal})
    : byHand = direct != null,
      _random = Random(seed) {
    if (direct != null) {
      _startByHand(cast, direct);
      return;
    }
    final turn = _random.nextInt(8);
    for (final (i, w) in cast.indexed) {
      final (c, r) = _starts[(i * 8 ~/ cast.length + turn) % 8];
      fighters.add(DuelFighter(i, w, _mid(c), _mid(r))
        ..aim = atan2(centerY - _mid(r), centerX - _mid(c))
        ..cooldown = _between(.8, 1.6)
        ..turn = _random.nextBool() ? 1 : -1
        .._think = _between(0, .3));
    }
  }

  /// 사람은 아래 가운데에서 혼자 시작하고, 나머지는 멀리 떨어진 곳에 선다. 별도 몇 개 흩어 둔다.
  void _startByHand(List<DuelWeapon> cast, int direct) {
    final spots = [(0, 0), (39, 0), (0, 14), (39, 14), (13, 0), (26, 0), (19, 0)]..shuffle(_random);
    for (final (i, w) in cast.indexed) {
      final me = i == direct;
      final (c, r) = me ? (20, 25) : spots.removeLast();
      fighters.add(DuelFighter(i, w, _mid(c), _mid(r))
        ..aim = atan2(centerY - _mid(r), centerX - _mid(c))
        ..cooldown = me ? readyTime : _between(readyTime, readyTime + 1)
        ..turn = _random.nextBool() ? 1 : -1
        .._think = _between(0, .3)
        ..direct = me);
    }
    while (stars.length < 10) {
      final x = _mid(_random.nextInt(cols)), y = _mid(_random.nextInt(rows));
      if (_tileAt(x, y) != DuelTile.road) continue;
      if (fighters.any((p) => _far(p.x - x, p.y - y) < 250)) continue;
      if (stars.any((s) => _far(s.x - x, s.y - y) < 200)) continue;
      stars.add(DuelStar(x, y));
    }
  }

  /// 사람이 움직이는 판. 혼자 숨어 있기보다 피하고 싸우고 별을 줍는 쪽이 유리하게 한다.
  /// 큰 맵에서 떨어져 시작하고, 판이 천천히 좁아지고, 한 사람에게 몰려들지 않고, 별과 구르기가 있다.
  final bool byHand;
  final DuelLevel level;
  static const readyTime = 2.5, rollEvery = 1.0, starHeal = 45.0, handCast = 8;
  List<DuelStar> stars = [];

  /// 가던 쪽으로 구른다. 구르는 동안은 맞지 않는다.
  bool roll(DuelFighter p) {
    if (!p.playing || p.rollWait > 0 || winner != null) return false;
    var x = p.moveX, y = p.moveY;
    if (x == 0 && y == 0) (x, y) = (cos(p.aim), sin(p.aim));
    p
      ..vx = x * 760
      ..vy = y * 760
      ..safe = .4
      ..rollWait = p.direct ? rollEvery : rollEvery * 3;
    return true;
  }

  static const tile = 50.0, body = 23.0, maxHp = 130.0;
  late final cols = byHand ? 40 : 16, rows = byHand ? 28 : 19;
  late final width = cols * tile, height = rows * tile;
  late final centerX = width / 2, centerY = height / 2;

  static const _starts = [(0, 0), (7, 0), (15, 0), (15, 9), (15, 18), (8, 18), (0, 18), (0, 9)];

  /// 왼쪽 위 1/4만 그리고 가로·세로로 접어 펼친다. 어느 자리에서 시작해도 똑같다.
  static const _quarter = [
    '........',
    '.gg..o..',
    '.g#....g',
    '..#.~~.g',
    'o...~...',
    '.##...##',
    '..g.g...',
    '#.gg....',
    '#..o....',
    '....g...',
  ];

  /// 사람이 움직이는 판의 큰 맵. 화면이 따라다닌다.
  static const _wide = [
    '....................',
    '..gg......##....gg..',
    '..gg..o...#.....gg..',
    '......o...#..o......',
    '..##......g..o...~~~',
    '...#..gg..g......~~~',
    '...#..gg.....##.....',
    'g.......o....#...gg.',
    'gg..~~..o..g.#...gg.',
    'g...~~.....g........',
    '..#.......##...o....',
    '..#..gg....#...o..##',
    '..g..gg.......g.....',
    '..g.......o...g...#.',
  ];

  final Random _random;
  late final map = [
    for (var y = 0; y < rows; y++)
      [
        for (var x = 0; x < cols; x++)
          DuelTile.values['.#o~g'.indexOf(
              (byHand ? _wide : _quarter)[min(y, rows - 1 - y)][min(x, cols - 1 - x)])],
      ],
  ];
  final fighters = <DuelFighter>[];

  /// 진 차례대로
  final beaten = <DuelFighter>[];
  List<DuelShot> shots = [];
  List<DuelFire> fires = [];
  List<DuelFx> effects = [];
  double time = 0;

  /// 이 반지름 밖은 독구름이다. 갈수록 좁아진다.
  late double zone = byHand ? 1230 : 660;
  DuelFighter? winner;

  static double _mid(int c) => c * tile + tile / 2;
  double _between(double a, double b) => a + _random.nextDouble() * (b - a);
  static double _wrap(double a) => atan2(sin(a), cos(a));
  static double _far(double x, double y) => sqrt(x * x + y * y);

  Iterable<DuelFighter> get playing => fighters.where((p) => p.playing);

  DuelTile _tileAt(double x, double y) {
    final c = (x / tile).floor(), r = (y / tile).floor();
    return c < 0 || r < 0 || c >= cols || r >= rows ? DuelTile.road : map[r][c];
  }

  static bool _stops(DuelTile t) =>
      t == DuelTile.wall || t == DuelTile.crate || t == DuelTile.water;

  bool _blocks(double x, double y) {
    final t = _tileAt(x, y);
    return t == DuelTile.wall || t == DuelTile.crate;
  }

  /// 풀숲에 숨어 있다. 쏘거나 맞으면 잠깐 보인다.
  bool hidden(DuelFighter p) =>
      p.shown <= 0 && _tileAt(p.x, p.y) == DuelTile.bush && !(byHand && p.lurk >= lurkMax);

  /// 직접 하는 판에서는 이만큼 숨어 있으면 풀숲이 흔들려 들킨다.
  static const lurkMax = 4.0;

  bool _sees(DuelFighter a, DuelFighter b) {
    final n = (_far(b.x - a.x, b.y - a.y) / 14).ceil();
    for (var i = 1; i < n; i++) {
      if (_blocks(a.x + (b.x - a.x) * i / n, a.y + (b.y - a.y) * i / n)) return false;
    }
    return true;
  }

  /// 벽과 물을 돌아가는 길에서 다음에 갈 칸
  Point<double> _next(double x, double y, Point<double> goal) {
    final start = (y / tile).floor() * cols + (x / tile).floor();
    final end = (goal.y / tile).floor().clamp(0, rows - 1) * cols +
        (goal.x / tile).floor().clamp(0, cols - 1);
    if (start == end) return goal;
    final from = List.filled(cols * rows, -1)..[end] = end;
    final queue = [end];
    for (var i = 0; i < queue.length; i++) {
      final n = queue[i], c = n % cols, r = n ~/ cols;
      if (n == start) return Point(_mid(from[n] % cols), _mid(from[n] ~/ cols));
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final a = c + dx, b = r + dy, m = b * cols + a;
        if (a < 0 || b < 0 || a >= cols || b >= rows || from[m] >= 0 || _stops(map[b][a])) continue;
        from[m] = n;
        queue.add(m);
      }
    }
    return goal;
  }

  /// 벽 밖으로 밀어낸다.
  void _keepOut(DuelFighter p) {
    final c = (p.x / tile).floor(), r = (p.y / tile).floor();
    for (var y = max(0, r - 1); y <= min(rows - 1, r + 1); y++) {
      for (var x = max(0, c - 1); x <= min(cols - 1, c + 1); x++) {
        if (!_stops(map[y][x])) continue;
        final dx = p.x - p.x.clamp(x * tile, (x + 1) * tile);
        final dy = p.y - p.y.clamp(y * tile, (y + 1) * tile);
        final d = _far(dx, dy);
        if (d == 0) {
          final u = p.x - _mid(x), v = p.y - _mid(y);
          if (u.abs() > v.abs()) {
            p.x = _mid(x) + u.sign * (tile / 2 + body);
          } else {
            p.y = _mid(y) + (v < 0 ? -1 : 1) * (tile / 2 + body);
          }
        } else if (d < body) {
          p.x += dx / d * (body - d);
          p.y += dy / d * (body - d);
        }
      }
    }
    p.x = p.x.clamp(body, width - body);
    p.y = p.y.clamp(body, height - body);
  }

  void _hurt(DuelFighter p, double damage, DuelFighter? by, [double kx = 0, double ky = 0]) {
    if (!p.playing || playing.length < 2 || (p.safe > 0 && by != null)) return;
    // 오래 끌면 점점 세져서 꼭 끝난다.
    final d = damage * (by == null ? 1 : by.weapon.power * by.boost) *
        (1 + max(0, time - (byHand ? 60 : 24)) * .12);
    p
      ..hp -= d
      ..hit = .16
      ..shown = max(p.shown, .8)
      .._calm = 0
      ..vx += kx
      ..vy += ky;
    if (by != null) {
      effects.add(DuelFx(DuelFxKind.number, p.x + _between(-16, 16), p.y - 40, .6,
          number: (d * 40).round()));
    }
    if (p.hp > 0) return;
    p
      ..hp = 0
      ..out = .001
      ..beatenBy = by;
    beaten.add(p);
    if (byHand) stars.add(DuelStar(p.x, p.y));
    effects.add(DuelFx(DuelFxKind.out, p.x, p.y, .7, color: p.weapon.color));
  }

  void _boom(DuelShot s) {
    final r = s.spec.boom;
    effects.add(DuelFx(DuelFxKind.boom, s.x, s.y, .4, radius: r));
    if (s.by.weapon == DuelWeapon.rocket) {
      for (var y = 0; y < rows; y++) {
        for (var x = 0; x < cols; x++) {
          if (map[y][x] != DuelTile.crate || _far(_mid(x) - s.x, _mid(y) - s.y) >= r + 20) continue;
          map[y][x] = DuelTile.road;
          effects.add(DuelFx(DuelFxKind.crate, _mid(x), _mid(y), .6, color: 0xFFD99A52));
        }
      }
    }
    for (final p in playing.toList()) {
      final d = _far(p.x - s.x, p.y - s.y);
      if (p == s.by || d >= r + body) continue;
      final k = 170 / max(d, 1);
      _hurt(p, s.spec.damage * (d < r * .6 ? 1 : .6), s.by, (p.x - s.x) * k, (p.y - s.y) * k);
    }
    if (s.spec.fire > 0) fires.add(DuelFire(s.by, s.x, s.y, r + 12, s.spec.fire));
  }

  void _shoot(DuelFighter p, double a, DuelFighter target) {
    final w = p.weapon, spec = w.shot!, ox = cos(a), oy = sin(a);
    p
      ..flash = .09
      ..shown = .9
      ..vx -= ox * 30
      ..vy -= oy * 30;
    void add(double b, [double side = 0]) {
      var x = p.x + cos(b) * 34 - oy * side, y = p.y + sin(b) * 34 + ox * side, life = spec.life;
      if (spec.lob) {
        life = _far(target.x - p.x, target.y - p.y).clamp(60, w.range + 40) / spec.speed;
      }
      if (spec.lob || _blocks(x, y)) (x, y) = (p.x, p.y);
      shots.add(DuelShot(p, spec, x, y, cos(b) * spec.speed, sin(b) * spec.speed, life));
    }

    if (w.ring > 0) {
      for (var i = 0; i < w.ring; i++) {
        add(a + i / w.ring * 2 * pi);
      }
    } else if (w.fan > 0) {
      for (var i = 0; i < w.fan; i++) {
        add(a + (i / (w.fan - 1) - .5) * w.spread);
      }
    } else {
      if (w.twin) p._side = p._side > 0 ? -11 : 11;
      add(a + _between(-w.wild, w.wild) / 2, p._side);
    }
  }

  void _beam(DuelFighter p) {
    final ox = cos(p.aim), oy = sin(p.aim);
    var n = 0.0;
    while (n < DuelWeapon.beamLength && !_blocks(p.x + ox * n, p.y + oy * n)) {
      n += 10;
    }
    effects.add(DuelFx(DuelFxKind.beam, p.x, p.y, .25,
        color: p.weapon.color, x2: p.x + ox * n, y2: p.y + oy * n));
    p
      ..flash = .1
      ..shown = .9;
    for (final q in playing.toList()) {
      if (q == p) continue;
      final u = ((q.x - p.x) * ox + (q.y - p.y) * oy).clamp(0.0, n);
      if (_far(q.x - p.x - ox * u, q.y - p.y - oy * u) < body + 9) {
        _hurt(q, DuelWeapon.beamDamage, p, ox * 90, oy * 90);
      }
    }
  }

  /// [d]초만큼 흐른다. 이긴 선수가 나오면 더 싸우지 않는다.
  void step(double d) {
    time += d;
    if (winner != null) return _fade(d);
    zone = byHand
        ? (time < 60 ? max(260, 1230 - max(0, time - 10) * 24) : max(0, 260 - (time - 60) * 12))
        : (time < 40 ? max(140, 660 - max(0, time - 5) * 25) : max(0, 140 - (time - 40) * 10));
    final live = playing.toList();
    for (final p in live) {
      if (p.playing) _act(p, live, d);
    }
    _moveShots(d);
    for (final f in fires) {
      f.left -= d;
      for (final p in live) {
        if (!p.playing || p == f.by || _far(p.x - f.x, p.y - f.y) >= f.radius) continue;
        if ((p._burn += d) <= .3) continue;
        p._burn = 0;
        _hurt(p, 6, f.by);
      }
    }
    fires.removeWhere((f) => f.left <= 0);
    _fade(d);
    stars.removeWhere((s) {
      for (final p in playing) {
        if (_far(p.x - s.x, p.y - s.y) >= body + 20) continue;
        p
          ..hp = min(maxHp, p.hp + starHeal)
          ..boost = min(1.6, p.boost + .15);
        effects.add(DuelFx(DuelFxKind.crate, s.x, s.y, .5, color: 0xFFFFD33D));
        return true;
      }
      return false;
    });
    final left = playing.toList();
    if (left.length == 1) winner = left.single;
  }

  void _fade(double d) {
    for (final f in effects) {
      f.left -= d;
    }
    effects.removeWhere((f) => f.left <= 0);
    for (final p in beaten) {
      p.out += d;
    }
  }

  void _act(DuelFighter p, List<DuelFighter> live, double d) {
    p
      ..hit = max(0, p.hit - d)
      ..slow = max(0, p.slow - d)
      ..flash = max(0, p.flash - d)
      ..shown = max(0, p.shown - d)
      ..safe = max(0, p.safe - d)
      ..rollWait = max(0, p.rollWait - d)
      .._calm += d;
    if (byHand) {
      final inside = _tileAt(p.x, p.y) == DuelTile.bush;
      p.lurk = (p.lurk + (inside ? d : -d * .7)).clamp(0, lurkMax + 1);
    }
    if (p._calm > 3 && time < (byHand ? 55 : 20)) p.hp = min(maxHp, p.hp + 14 * d); // 잠깐 쉬면 낫는다

    DuelFighter? e;
    var best = double.infinity;
    for (final q in live) {
      if (q == p || !q.playing) continue;
      var k = _far(q.x - p.x, q.y - p.y);
      if (hidden(q) && k > 85) continue;
      if (q == p._target) k *= .75;
      if (!_sees(p, q)) k += 160;
      if (byHand && !p.direct) {
        // 멀리 있는 선수는 아직 못 본다. 화면 밖에서 사람을 쏘지도 않는다.
        if (_far(q.x - p.x, q.y - p.y) > 430 || (q.direct && (q.y - p.y).abs() > 260)) continue;
        // 이미 다른 선수가 노리는 상대에게는 덜 몰려든다.
        if (live.any((o) => o != p && o.playing && !o.direct && o._target == q)) k += 200;
      }
      if (k < best) (best, e) = (k, q);
    }
    p._target = e;
    final m = e == null ? double.infinity : max(1.0, _far(e.x - p.x, e.y - p.y));
    final sees = e != null && _sees(p, e);
    final ux = e == null ? 0.0 : (e.x - p.x) / m, uy = e == null ? 0.0 : (e.y - p.y) / m;
    final off = _far(p.x - centerX, p.y - centerY);

    var (ax, ay) = p.direct ? (p.moveX, p.moveY) : _steer(p, e, m, sees, ux, uy, off, d);
    final still = ax == 0 && ay == 0;
    if (still && p.direct) {
      p.vx *= 1 - 8 * d;
      p.vy *= 1 - 8 * d;
    }
    final n = still ? 1.0 : _far(ax, ay);
    final push = still ? 0.0 : (p.slow > 0 ? 360 : 680) * (p.direct ? 1.25 : 1);
    p.vx = (p.vx + ax / n * push * d) * (1 - 3.6 * d);
    p.vy = (p.vy + ay / n * push * d) * (1 - 3.6 * d);
    final bx = p.x, by = p.y;
    p.x += p.vx * d;
    p.y += p.vy * d;
    _keepOut(p);
    if (_far(p.x - bx, p.y - by) < 18 * d && _random.nextDouble() < d * 4) p.turn *= -1;
    for (final q in live) {
      if (q == p || !q.playing) continue;
      final k = max(1.0, _far(q.x - p.x, q.y - p.y));
      if (k >= body * 2) continue;
      p.x -= (q.x - p.x) / k * (body * 2 - k) / 2;
      p.y -= (q.y - p.y) / k * (body * 2 - k) / 2;
    }
    if (off > zone) _hurt(p, 13 * d, null);
    if (!p.playing) return;

    if (e == null) {
      if (!still) p.aim = atan2(p.vy, p.vx);
      p
        ..cooldown = max(.15, p.cooldown - d)
        ..lock = 0
        .._left = 0;
      return;
    }
    p.aim += _wrap(atan2(uy, ux) - p.aim) * min(1, d * (p.lock > 0 ? 7 : 11));
    final w = p.weapon, spec = w.shot;
    if (p.lock > 0) {
      if ((p.lock -= d) <= 0) {
        p.lock = 0;
        _beam(p);
      }
    } else if (p._left > 0) {
      if ((p._gap -= d) <= 0) {
        p
          .._gap = w.gap
          .._left -= 1;
        _shoot(p, p.aim, e);
      }
    } else {
      p.cooldown -= d;
      final reach = sees || (spec != null && (spec.lob || spec.bounce > 0));
      if (p.cooldown > 0 || m >= w.range + 30 || !reach) return;
      final bot = byHand && !p.direct;
      p.cooldown = w.cooldown * _between(.85, 1.15) * (bot ? level.wait : 1);
      if (spec == null) {
        p.lock = DuelWeapon.beamWait;
        return;
      }
      final lead = spec.lob ? 0.0 : m / spec.speed * (bot ? level.lead : .5);
      p.aim = atan2(e.y + e.vy * lead - p.y, e.x + e.vx * lead - p.x) +
          (bot ? _between(-level.wobble, level.wobble) : _between(-.1, .1));
      if (w.burst > 0) {
        p
          .._left = w.burst
          .._gap = 0;
      } else {
        _shoot(p, p.aim, e);
      }
    }
  }

  /// 스스로 움직이는 선수가 갈 쪽
  (double, double) _steer(DuelFighter p, DuelFighter? e, double m, bool sees, double ux, double uy,
      double off, double d) {
    final want = p.weapon.range * .7;
    if ((p._think -= d) < 0) {
      p._think = byHand ? level.think : .25;
      p._weak = p.hp < 50 && m > 150 && time < (byHand ? 40 : 18);
      Point<double>? goal;
      if (off > zone - 70) {
        goal = Point(centerX, centerY);
      } else if (p._weak) {
        goal = _nearBush(p); // 힘이 빠지면 풀숲에 숨는다
      } else if (_nearStar(p) case final s?) {
        goal = s;
      } else if (e != null) {
        if (!sees || m > want + 30) goal = Point(e.x, e.y);
      } else {
        final r = p._roam;
        if (r == null || _far(r.x - p.x, r.y - p.y) < 60) {
          final r = zone * .6;
          p._roam = byHand
              ? Point(
                  (centerX + _between(-r, r)).clamp(tile, width - tile),
                  (centerY + _between(-r, r)).clamp(tile, height - tile),
                )
              : Point(centerX + _between(-200, 200), centerY + _between(-240, 240));
        }
        goal = p._roam;
      }
      p._go = goal == null ? null : _next(p.x, p.y, goal);
    }
    var ax = 0.0, ay = 0.0;
    if (p._go case final g?) {
      final k = _far(g.x - p.x, g.y - p.y);
      if (k > 8) (ax, ay) = ((g.x - p.x) / k, (g.y - p.y) / k);
    }
    if (_random.nextDouble() < d * .5) p.turn *= -1;
    if (sees && !p._weak && off < zone - 60) {
      final back = m < want - 50 ? .8 : 0;
      ax += -uy * p.turn * .8 - ux * back;
      ay += ux * p.turn * .8 - uy * back;
    }
    if (byHand && level.dodge > 0) (ax, ay) = _dodge(p, ax, ay);
    for (final f in fires) {
      if (f.by == p) continue;
      final k = max(1.0, _far(p.x - f.x, p.y - f.y));
      if (k >= f.radius + 30) continue;
      ax += (p.x - f.x) / k * 1.8;
      ay += (p.y - f.y) / k * 1.8;
    }
    return (ax, ay);
  }

  /// 나를 향해 날아오는 총알을 옆으로 비켜 선다. 가장 잘하는 상대는 구르기도 한다.
  (double, double) _dodge(DuelFighter p, double ax, double ay) {
    for (final s in shots) {
      if (s.by == p || s.spec.lob) continue;
      final dx = p.x - s.x, dy = p.y - s.y, m = _far(dx, dy), v = _far(s.vx, s.vy);
      if (m > 200 || v < 1 || (dx * s.vx + dy * s.vy) / max(1, m * v) < .92) continue;
      if (!s._noticed.putIfAbsent(p, () => _random.nextDouble() < level.dodge)) continue;
      // 총알이 지나가는 줄에서 이미 벗어난 쪽으로 간다.
      final side = s.vx * dy - s.vy * dx < 0 ? -1 : 1;
      final x = -s.vy / v * side, y = s.vx / v * side;
      if (level.rolls && m < 110 && p.rollWait <= 0) {
        p
          ..moveX = x
          ..moveY = y;
        roll(p);
      }
      return (x, y);
    }
    return (ax, ay);
  }

  Point<double>? _nearStar(DuelFighter p) {
    for (final s in stars) {
      if (_far(s.x - p.x, s.y - p.y) < 220) return Point(s.x, s.y);
    }
    return null;
  }

  Point<double>? _nearBush(DuelFighter p) {
    Point<double>? out;
    var best = double.infinity;
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        if (map[y][x] != DuelTile.bush) continue;
        if (_far(_mid(x) - centerX, _mid(y) - centerY) >= zone - 60) continue;
        final k = _far(_mid(x) - p.x, _mid(y) - p.y);
        if (k < best) (best, out) = (k, Point(_mid(x), _mid(y)));
      }
    }
    return out;
  }

  void _moveShots(double d) {
    for (final s in shots.toList()) {
      final k = s.spec;
      s.left -= d;
      s.spin += d * 14;
      if (k.lob) {
        s.x += s.vx * d;
        s.y += s.vy * d;
        if (s.left <= 0) _boom(s);
        continue;
      }
      if (k.home > 0) _follow(s, d);
      if (k.back) {
        if (!s._back && s.left < k.life * .55) {
          s._back = true;
          s._seen.clear();
        }
        if (s._back) {
          final u = max(1.0, _far(s.by.x - s.x, s.by.y - s.y));
          s.vx = (s.by.x - s.x) / u * k.speed;
          s.vy = (s.by.y - s.y) / u * k.speed;
          if (u < 30) s.left = 0;
        }
      }
      final px = s.x, py = s.y;
      s.x += s.vx * d;
      s.y += s.vy * d;
      final wall = (!s._back && _blocks(s.x, s.y)) ||
          s.x < 0 || s.x > width || s.y < 0 || s.y > height;
      if (wall && s._bounce > 0) {
        s._bounce--;
        if (_blocks(px, s.y) || s.y < 0 || s.y > height) {
          s.vy *= -1;
        } else {
          s.vx *= -1;
        }
        s
          ..x = px
          ..y = py;
        s._seen.clear();
      } else if (wall && !k.back) {
        s.left = 0;
        if (k.boom > 0) {
          s
          ..x = px
          ..y = py;
          _boom(s);
        } else {
          effects.add(DuelFx(DuelFxKind.puff, px, py, .2, color: s.by.weapon.color));
        }
        continue;
      }
      var done = false;
      for (final p in playing.toList()) {
        if (p == s.by || s.left <= 0 || s._seen.contains(p)) continue;
        if (_far(p.x - s.x, p.y - s.y) >= body + k.radius) continue;
        s._seen.add(p);
        if (k.boom > 0) {
          s.left = 0;
          done = true;
          _boom(s);
          break;
        }
        final v = max(1.0, _far(s.vx, s.vy));
        if (k.slow > 0) p.slow = k.slow;
        _hurt(p, k.damage, s.by, s.vx / v * k.push, s.vy / v * k.push);
        effects.add(DuelFx(DuelFxKind.puff, s.x, s.y, .2, color: s.by.weapon.color));
        if (!k.pierce) s.left = 0;
      }
      if (s.left <= 0 && k.boom > 0 && !done) _boom(s);
    }
    shots.removeWhere((s) => s.left <= 0);
  }

  /// 가까운 상대 쪽으로 조금씩 휜다.
  void _follow(DuelShot s, double d) {
    DuelFighter? e;
    var best = 260.0;
    for (final q in playing) {
      final u = _far(q.x - s.x, q.y - s.y);
      if (q != s.by && u < best) (best, e) = (u, q);
    }
    if (e == null) return;
    final a = atan2(s.vy, s.vx), max = s.spec.home * d;
    final b = a + _wrap(atan2(e.y - s.y, e.x - s.x) - a).clamp(-max, max);
    s.vx = cos(b) * s.spec.speed;
    s.vy = sin(b) * s.spec.speed;
  }
}
