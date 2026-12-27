import 'dart:io';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/duel_cast.dart';
import 'package:son_allowance_app/providers/skin_provider.dart';
import 'package:son_allowance_app/services/duel.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/services/skin_package.dart';

void main() {
  test('대결은 늘 한 명이 남아 끝나고, 어느 무기도 너무 세거나 약하지 않다', () {
    final won = {for (final w in DuelWeapon.values) w: 0}, played = {...won};
    final times = <double>[];
    for (var seed = 0; seed < 900; seed++) {
      final cast = ([...DuelWeapon.values]..shuffle(Random(seed))).take(8).toList();
      final duel = Duel(cast, seed: seed);
      while (duel.winner == null && duel.time < 95) {
        duel.step(1 / 40);
      }
      expect(duel.winner, isNotNull, reason: '$seed번째 판이 안 끝났다');
      expect(duel.beaten, hasLength(7));
      times.add(duel.time);
      for (final w in cast) {
        played[w] = played[w]! + 1;
      }
      won[duel.winner!.weapon] = won[duel.winner!.weapon]! + 1;
    }
    times.sort();
    final rate = {for (final w in DuelWeapon.values) w.name: won[w]! / played[w]! * 8};
    // ignore: avoid_print
    if (Platform.environment['SHOW'] != null) print('$rate ${times[450]} ${times.last}');
    printOnFailure('$rate\n중간 ${times[450]}초, 가장 긴 판 ${times.last}초');
    expect(times[450], inInclusiveRange(13, 27));
    expect(times.last, lessThan(50));
    for (final e in rate.entries) {
      expect(e.value, inInclusiveRange(.5, 1.7), reason: '${e.key}이(가) 이기는 비율(1이 보통)');
    }
  });

  test('직접 움직이는 선수는 시킨 쪽으로 가고, 가만히 있어도 끝난다', () {
    final duel = Duel([DuelWeapon.shotgun, DuelWeapon.sniper, DuelWeapon.ink], seed: 3, direct: 0);
    final me = duel.fighters.first;
    final before = (me.x - duel.centerX).abs() + (me.y - duel.centerY).abs();
    me
      ..moveX = (duel.centerX - me.x).sign
      ..moveY = (duel.centerY - me.y).sign;
    for (var i = 0; i < 40; i++) {
      duel.step(1 / 60);
    }
    expect((me.x - duel.centerX).abs() + (me.y - duel.centerY).abs(), lessThan(before - 20));
    me
      ..moveX = 0
      ..moveY = 0;
    while (duel.winner == null && duel.time < 70) {
      duel.step(1 / 60);
    }
    expect(duel.winner, isNotNull);
  });

  test('직접 하는 판: 떨어져서 시작하고, 구르면 안 맞고, 오래 숨으면 들킨다', () {
    for (var seed = 0; seed < 40; seed++) {
      final cast = ([...DuelWeapon.values]..shuffle(Random(seed))).take(Duel.handCast).toList();
      final duel = Duel(cast, seed: seed, direct: seed % cast.length);
      final me = duel.fighters.singleWhere((p) => p.direct);
      for (final p in duel.fighters) {
        final tile = duel.map[p.y ~/ Duel.tile][p.x ~/ Duel.tile];
        expect(tile, DuelTile.road, reason: '벽 속에서 시작하지 않는다');
        if (p != me) expect(sqrt(pow(p.x - me.x, 2) + pow(p.y - me.y, 2)), greaterThan(500));
      }
      while (duel.time < Duel.readyTime - .1) {
        duel.step(1 / 60);
      }
      expect(duel.fighters.every((p) => p.hp == Duel.maxHp), isTrue, reason: '처음엔 아무도 안 쏜다');
    }
    final duel = Duel([DuelWeapon.shotgun, DuelWeapon.sniper], seed: 1, direct: 0);
    final me = duel.fighters.first;
    expect(duel.roll(me), isTrue);
    expect(me.safe, greaterThan(0));
    expect(duel.roll(me), isFalse, reason: '바로 또 구를 수는 없다');
    final y = duel.map.indexWhere((r) => r.contains(DuelTile.bush));
    me
      ..safe = 0
      ..x = duel.map[y].indexOf(DuelTile.bush) * Duel.tile + 25
      ..y = y * Duel.tile + 25;
    expect(duel.hidden(me), isTrue);
    me.lurk = Duel.lurkMax;
    expect(duel.hidden(me), isFalse);
  });

  test('난이도가 오르면 상대가 더 잘한다. 저장값을 모르면 보통이다', () {
    expect(DuelLevel.of(null), DuelLevel.normal);
    expect(DuelLevel.of('??'), DuelLevel.normal);
    expect(DuelLevel.of('hard'), DuelLevel.hard);
    // 가만히 서 있는 사람이 얼마나 오래 버티는지로 견준다.
    double lasts(DuelLevel level) {
      var sum = 0.0;
      for (var seed = 0; seed < 60; seed++) {
        final cast = ([...DuelWeapon.values]..shuffle(Random(seed))).take(Duel.handCast).toList();
        final duel = Duel(cast, seed: seed, direct: 0, level: level);
        while (duel.winner == null && duel.fighters.first.playing && duel.time < 95) {
          duel.step(1 / 40);
        }
        sum += duel.time;
      }
      return sum / 60;
    }

    expect(lasts(DuelLevel.easy), greaterThan(lasts(DuelLevel.expert) + 3));
  });

  test('큰 맵은 어디든 걸어갈 수 있다', () {
    final duel = Duel(DuelWeapon.values.take(3).toList(), seed: 1, direct: 0);
    bool open(int x, int y) => duel.map[y][x] == DuelTile.road || duel.map[y][x] == DuelTile.bush;
    final seen = {(0, 0)};
    final queue = [(0, 0)];
    while (queue.isNotEmpty) {
      final (x, y) = queue.removeLast();
      for (final (a, b) in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]) {
        if (a < 0 || b < 0 || a >= duel.cols || b >= duel.rows || !open(a, b)) continue;
        if (seen.add((a, b))) queue.add((a, b));
      }
    }
    for (var y = 0; y < duel.rows; y++) {
      for (var x = 0; x < duel.cols; x++) {
        if (open(x, y)) expect(seen, contains((x, y)));
      }
    }
  });

  test('영어 일기 이어 쓴 날과 이레 묶음', () {
    DateTime day(int i) => DateTime(2026, 12, 16 + i, 20);
    final week = [for (var i = 0; i < 7; i++) day(i)];
    expect(diaryStreak(week, day(6)), 7);
    expect(diaryStreak(week, day(7)), 7, reason: '오늘 아직 안 썼어도 어제까지 이어져 있다');
    expect(diaryStreak(week, day(8)), 0);
    expect(diaryStreak([...week, day(6)], day(6)), 7, reason: '하루에 두 번 써도 하루');
    expect(diaryStreak(const [], day(0)), 0);

    expect(fullDiaryWeek(week), DateTime(2026, 12, 16), reason: '수요일에 시작해도 된다');
    for (var i = 0; i < 7; i++) {
      expect(fullDiaryWeek([...week]..removeAt(i)), isNull, reason: '$i일째');
    }
    // 이어서 쓰는 동안은 같은 묶음이고, 열나흘째에 새 묶음이 된다.
    expect(fullDiaryWeek([for (var i = 0; i < 13; i++) day(i)]), DateTime(2026, 12, 16));
    expect(fullDiaryWeek([for (var i = 0; i < 14; i++) day(i)]), DateTime(2026, 12, 23));
  });

  test('선수 뽑기: 고른 친구는 꼭 나오고, 못 연 친구는 안 나오고, 무기는 겹치지 않는다', () {
    final box = ProviderContainer(
      overrides: [activeSkinProvider.overrideWithValue(null)],
    );
    addTearDown(box.dispose);
    final all = box.read(duelCharactersProvider);
    expect(all, hasLength(DuelWeapon.values.length));
    expect(all.map((c) => c.weapon).toSet(), hasLength(all.length));
    for (var i = 0; i < 50; i++) {
      for (final n in [0, 9, 72]) {
        final cast = drawDuelCast(all, all.first, n);
        expect(cast.length, inInclusiveRange(6, 8));
        expect(cast, contains(all.first));
        expect(cast.every((c) => c.stickers <= n), isTrue);
        expect(cast.map((c) => c.weapon).toSet(), hasLength(cast.length));
      }
    }
  });

  test('스킨을 쓰면 스킨 친구가 선수로 나오고, 모자라면 한 번 더 나온다', () {
    SkinInfo skin(int n) => SkinInfo(
      id: 'a1b2c3d4e5f60718',
      name: '시험',
      version: 1,
      replace: true,
      friends: [for (var i = 0; i < n; i++) (key: 'f$i', name: '친구$i')],
      files: {for (var i = 0; i < n; i++) 'heart/f$i/normal.png': ''},
    );
    for (final (n, own) in [(1, 1), (3, 3), (12, 8)]) {
      final box = ProviderContainer(
        overrides: [activeSkinProvider.overrideWithValue(ActiveSkin(skin(n), 'dir'))],
      );
      addTearDown(box.dispose);
      final all = box.read(duelCharactersProvider);
      expect(all.any((c) => c.id == 'fox'), isFalse);
      final cast = drawDuelCast(all, all.first, 0);
      expect(cast.length, inInclusiveRange(6, 8));
      expect(cast.every((c) => c.id.startsWith('skin_')), isTrue);
      expect(cast.map((c) => c.id.replaceAll('+', '')).toSet(), hasLength(own));
      expect(cast.map((c) => c.id).toSet(), hasLength(cast.length));
      expect(cast.map((c) => c.weapon).toSet(), hasLength(cast.length));
    }
  });
}
