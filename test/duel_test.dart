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
      while (duel.winner == null && duel.time < 70) {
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
    final before = (me.x - Duel.centerX).abs() + (me.y - Duel.centerY).abs();
    me
      ..moveX = (Duel.centerX - me.x).sign
      ..moveY = (Duel.centerY - me.y).sign;
    for (var i = 0; i < 40; i++) {
      duel.step(1 / 60);
    }
    expect((me.x - Duel.centerX).abs() + (me.y - Duel.centerY).abs(), lessThan(before - 20));
    me
      ..moveX = 0
      ..moveY = 0;
    while (duel.winner == null && duel.time < 70) {
      duel.step(1 / 60);
    }
    expect(duel.winner, isNotNull);
  });

  test('영어 일기를 토요일부터 금요일까지 다 쓰면 금요일 저녁부터 쳐 준다', () {
    final sat = DateTime(2026, 12, 19);
    final all = [for (var i = 0; i < 7; i++) DateTime(2026, 12, 19 + i, 20)];
    expect(fullDiaryWeek(all, DateTime(2026, 12, 25, 17, 59)), isNull);
    expect(fullDiaryWeek(all, DateTime(2026, 12, 25, 18)), sat);
    expect(fullDiaryWeek(all, DateTime(2027, 1, 3)), sat);
    for (var i = 0; i < 7; i++) {
      expect(fullDiaryWeek([...all]..removeAt(i), DateTime(2027, 1, 3)), isNull, reason: '$i일째');
    }
    // 일요일에 시작한 이레는 한 주가 아니다.
    final late = [for (final d in all) d.add(const Duration(days: 1))];
    expect(fullDiaryWeek(late, DateTime(2027, 1, 3)), isNull);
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
