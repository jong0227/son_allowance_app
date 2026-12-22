import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/friends.dart';
import 'package:son_allowance_app/services/heart_service.dart';

void main() {
  test('기본 친구 8명은 매번 한 번씩 나오고 다음 바퀴 첫 친구도 달라진다', () {
    final rotation = CompanionRotation();
    HeartCompanion? last;
    for (var i = 0; i < 20; i++) {
      final cycle = List.generate(8, (_) => rotation.next());
      expect(cycle.first, isNot(last));
      expect(cycle, unorderedEquals(HeartCompanion.values));
      last = cycle.last;
    }
  });

  test('친구 뽑기: 정해진 만큼만 나오고, 켜 둔 친구가 골고루 나온다', () {
    const on = [HeartFriend.owl, HeartFriend.frog];
    expect(drawFriend(on, 0), HeartFriend.owl);
    expect(drawFriend(on, friendChance / 2), HeartFriend.frog);
    expect(drawFriend(on, friendChance), null);
    expect(drawFriend(on, 0.999), null);
    expect(drawFriend(const [], 0), null);
  });

  test('친구 설정: 처음엔 모두, 다 끄면 기본 친구만, 모르는 이름은 무시', () async {
    expect(decodeFriends(null), HeartFriend.values);
    expect(decodeFriends(''), isEmpty);
    expect(decodeFriends('owl,nobody'), [HeartFriend.owl]);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final heart = HeartService(db);
    await heart.saveFriends('c', [HeartFriend.owl], by: '아빠');
    await heart.saveFriends('c', [HeartFriend.frog, HeartFriend.dino], by: '엄마');
    final rows = await db.select(db.heartNotes).get();
    expect(decodeFriends(rows.single.message), [HeartFriend.frog, HeartFriend.dino]);
  });
}
