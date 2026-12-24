import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/services/marble_race.dart';

void main() {
  test('구슬 경기: 언제나 끝나고, 벽을 벗어나지 않고, 한 구슬만 남는다', () {
    final wins = List.filled(10, 0);
    for (var seed = 0; seed < 40; seed++) {
      final race = MarbleRace.run(10, seed);
      wins[race.winner]++;
      expect(race.seconds, inInclusiveRange(16, 50));
      expect(race.outAt.where((f) => f >= race.frames), [race.frames]);
      expect(race.standing(race.decidedAt), [race.winner]);
      for (var i = 1; i < race.frames; i++) {
        expect(race.clock[i], greaterThan(race.clock[i - 1]));
      }
      for (final f in race.xs) {
        for (final x in f) {
          expect(x, inInclusiveRange(0, MarbleRace.width));
        }
      }
    }
    expect(wins.where((w) => w > 0).length, greaterThan(6)); // 자리로 정해지지 않는다
  });

  test('구슬 경기: 선물이 적어 구슬이 네댓 개여도 끝나고 한 구슬만 남는다', () {
    for (final n in [4, 5]) {
      final wins = <int>{};
      for (var seed = 0; seed < 20; seed++) {
        final race = MarbleRace.run(n, seed);
        wins.add(race.winner);
        expect(race.outAt.where((f) => f >= race.frames), [race.frames]);
        expect(race.seconds, inInclusiveRange(8, 50));
      }
      expect(wins, hasLength(greaterThan(2)));
    }
  });

  test('구슬 경기: 같은 씨앗이면 같은 경기, 구슬이 여섯 개여도 된다', () {
    final a = MarbleRace.run(6, 5), b = MarbleRace.run(6, 5);
    expect(a.outAt, b.outAt);
    expect(a.ys.last, b.ys.last);
    expect(MarbleRace.run(6, 6).outAt, isNot(a.outAt));
    expect(a.frameAt(0), 0);
    expect(a.frameAt(a.seconds + 1), a.frames - 1);
    expect(a.frameAt(a.clock[100]), closeTo(100, 1e-6));
  });
}
