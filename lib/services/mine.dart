import 'dart:math';

// 보물 광산(하트 게임)의 규칙. 그림 없이 셈만 한다.
// 나올 선물은 이미 정해져 있고, 여기서 잘하고 못하는 것은 선물을 바꾸지 않는다.

enum MineKind { dirt, stone, gem, bomb, bolt }

/// dig 블록 깨기 → blast 대폭발 → chest 상자 두드리기 → open 열림 → done
enum MinePhase { ready, dig, blast, chest, open, done }

class MineBlock {
  MineBlock(this.kind, this.look, this.y) : hp = kind == MineKind.stone ? 2 : 1;
  final MineKind kind;

  /// 무늬와 보석 색
  final int look;
  int hp;

  /// 지금 그려질 줄(떨어지는 동안은 소수)
  double y;
  double speed = 0;
}

/// 화면이 보여 줄 일
sealed class MineEvent {
  const MineEvent(this.x, this.y);
  final double x, y;
}

class MineHit extends MineEvent {
  const MineHit(super.x, super.y);
}

class MineBreak extends MineEvent {
  const MineBreak(super.x, super.y, this.block);
  final MineBlock block;
}

class MineBoom extends MineEvent {
  const MineBoom(super.x, super.y, {this.size = 1.6, this.cross = false});
  final double size;

  /// 번개: 가로줄과 세로줄
  final bool cross;
}

class MineGame {
  MineGame(this.random, {this.goal = 320}) {
    for (var c = 0; c < cols; c++) {
      columns.add([for (var i = 0; i < rows; i++) _block(rows - 1.0 - i)]);
    }
  }

  static const cols = 6, rows = 7;

  /// 이만큼 깨면 대폭발이 일어난다.
  final int goal;
  static const chestHits = 6;
  static const feverCombo = 25;

  final Random random;

  /// 세로줄마다 아래에서 위로
  final List<List<MineBlock>> columns = [];
  final List<MineEvent> events = [];
  final List<(double, int, int, MineKind)> _fuse = [];

  MinePhase phase = MinePhase.ready;

  /// 지금 단계에 들어온 뒤 지난 초
  double time = 0;
  double power = 0;
  int broken = 0, gems = 0, combo = 0, bestCombo = 0, chest = 0;
  double _sinceBreak = 0, _idle = 0;

  bool get fever => phase == MinePhase.dig && combo >= feverCombo;

  MineBlock _block(double y) {
    final r = random.nextDouble();
    final kind = r < .40
        ? MineKind.dirt
        : r < .56
        ? MineKind.stone
        : r < .885
        ? MineKind.gem
        : r < .955
        ? MineKind.bomb
        : MineKind.bolt;
    return MineBlock(kind, random.nextInt(1 << 16), y);
  }

  void start() => _go(MinePhase.dig);

  void _go(MinePhase to) {
    phase = to;
    time = 0;
    _idle = 0;
  }

  MineBlock? _at(int c, int r) {
    if (c < 0 || c >= cols || r < 0 || r >= rows) return null;
    for (final b in columns[c]) {
      if ((b.y - r).abs() < .6) return b;
    }
    return null;
  }

  /// 칸 단위 자리를 두드린다.
  void hit(double x, double y) {
    _idle = 0;
    if (phase == MinePhase.chest) return _hitChest();
    if (phase != MinePhase.dig) return;
    final c = x.floor(), r = y.floor();
    final b = _at(c, r);
    if (b == null) return;
    _strike(c, b, fever ? 2 : 1);
    // 신나는 시간에는 옆 블록도 함께 맞는다.
    if (!fever) return;
    for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final n = _at(c + dx, r + dy);
      if (n != null) _strike(c + dx, n, 1);
    }
  }

  void _strike(int c, MineBlock b, int damage) {
    b.hp -= damage;
    if (b.hp > 0) {
      events.add(MineHit(c + .5, b.y + .5));
      return;
    }
    _break(c, b);
  }

  void _break(int c, MineBlock b) {
    if (!columns[c].remove(b)) return;
    broken++;
    combo++;
    bestCombo = max(bestCombo, combo);
    _sinceBreak = 0;
    power = min(1, power + 1 / goal);
    if (b.kind == MineKind.gem) gems++;
    events.add(MineBreak(c + .5, b.y + .5, b));
    if (b.kind == MineKind.bomb || b.kind == MineKind.bolt) {
      _fuse.add((.09, c, b.y.round(), b.kind));
    }
    columns[c].add(_block(min(-1.0, columns[c].isEmpty ? -1 : columns[c].last.y - 1)));
  }

  void _boom(int c, int r, MineKind kind) {
    final cross = kind == MineKind.bolt;
    events.add(MineBoom(c + .5, r + .5, cross: cross));
    final all = [
      for (var x = 0; x < cols; x++)
        for (final b in columns[x])
          if (b.y > -.6 &&
              (cross
                  ? x == c || (b.y - r).abs() < .6
                  : (x - c).abs() <= 1 && (b.y - r).abs() < 1.6))
            (x, b),
    ];
    for (final (x, b) in all) {
      _break(x, b);
    }
  }

  void _hitChest() {
    if (time < .45) return; // 떨어지는 중
    chest++;
    events.add(const MineHit(cols / 2, rows / 2));
    if (chest >= chestHits) {
      events.add(const MineBoom(cols / 2, rows / 2, size: 4));
      _go(MinePhase.open);
    }
  }

  void step(double dt) {
    if (phase == MinePhase.ready || phase == MinePhase.done) return;
    time += dt;
    _idle += dt;
    for (var c = 0; c < cols; c++) {
      for (final (i, b) in columns[c].indexed) {
        final to = rows - 1.0 - i;
        if (b.y >= to) continue;
        b.speed += 46 * dt;
        b.y += b.speed * dt;
        if (b.y >= to) {
          b.y = to;
          b.speed = 0;
        }
      }
    }
    switch (phase) {
      case MinePhase.dig:
        _sinceBreak += dt;
        if (_sinceBreak > 1) combo = 0;
        final due = <(int, int, MineKind)>[];
        for (var i = _fuse.length - 1; i >= 0; i--) {
          final (left, c, r, k) = _fuse[i];
          if (left <= dt) {
            due.add((c, r, k));
            _fuse.removeAt(i);
          } else {
            _fuse[i] = (left - dt, c, r, k);
          }
        }
        for (final (c, r, k) in due) {
          _boom(c, r, k);
        }
        // 가만히 있어도 곡괭이가 대신 캐서 꼭 끝까지 간다.
        if (_idle > 1.4) {
          _idle = 1.25;
          _help();
        }
        if (power >= 1) {
          _fuse.clear();
          events.add(const MineBoom(cols / 2, rows / 2, size: 6));
          _go(MinePhase.blast);
        }
      case MinePhase.blast:
        if (time > .9) _go(MinePhase.chest);
      case MinePhase.chest:
        if (_idle > 1.2) {
          _idle = .5;
          _hitChest();
        }
      case MinePhase.open:
        if (time > 1.6) _go(MinePhase.done);
      case MinePhase.ready || MinePhase.done:
    }
  }

  void _help() {
    final seen = [
      for (var c = 0; c < cols; c++)
        for (final b in columns[c])
          if (b.y >= 0) (c, b),
    ];
    if (seen.isEmpty) return;
    final loud = seen.where((e) => e.$2.kind == MineKind.bomb || e.$2.kind == MineKind.bolt);
    final (c, b) = loud.isNotEmpty ? loud.first : seen[random.nextInt(seen.length)];
    _strike(c, b, 2);
  }
}
