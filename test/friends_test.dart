import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/friends.dart';
import 'package:son_allowance_app/services/heart_service.dart';

void main() {
  test('친구들은 매번 한 번씩 나오고, 바퀴가 바뀌어도 연달아 나오지 않는다', () {
    const cast = [foxKey, 'a', 'b', 'c'];
    final rotation = CastRotation();
    String? last;
    for (var i = 0; i < 20; i++) {
      final cycle = List.generate(cast.length, (_) => rotation.next(cast));
      expect(cycle.first, isNot(last));
      expect(cycle, unorderedEquals(cast));
      last = cycle.last;
    }
    // 스킨이 바뀌면 전 스킨 친구는 나오지 않고, 한 명뿐이어도 멈추지 않는다.
    rotation.next(cast);
    expect(
      [
        for (var i = 0; i < 3; i++) rotation.next(const ['z']),
      ],
      ['z', 'z', 'z'],
    );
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
