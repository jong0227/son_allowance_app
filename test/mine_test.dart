import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/services/mine.dart';

void main() {
  double run(MineGame g, {void Function(int frame)? touch}) {
    g.start();
    var t = 0.0;
    for (var i = 0; g.phase != MinePhase.done && t < 120; i++) {
      touch?.call(i);
      g.step(1 / 60);
      g.events.clear();
      for (final c in g.columns) {
        expect(c, hasLength(MineGame.rows), reason: '깨진 만큼 새로 내려온다');
      }
      t += 1 / 60;
    }
    expect(g.phase, MinePhase.done);
    return t;
  }

  test('손대지 않아도 끝까지 간다', () {
    for (var seed = 0; seed < 20; seed++) {
      expect(run(MineGame(Random(seed))), lessThan(60));
    }
  });

  test('두드리면 너무 짧지도 길지도 않게 끝난다', () {
    for (var seed = 0; seed < 20; seed++) {
      final g = MineGame(Random(seed)), r = Random(seed + 100);
      // 1초에 다섯 번
      final t = run(
        g,
        touch: (i) {
          if (i % 12 == 0) g.hit(r.nextDouble() * MineGame.cols, r.nextDouble() * MineGame.rows);
        },
      );
      expect(t, inInclusiveRange(8, 35), reason: 'seed $seed');
      expect(g.broken, greaterThanOrEqualTo(g.goal));
      expect(g.chest, MineGame.chestHits);
    }
  });
}
