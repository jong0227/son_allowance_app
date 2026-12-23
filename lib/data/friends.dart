import 'dart:math';

/// 기본 친구(여우)를 가리키는 이름. 스킨 친구는 자기 폴더 이름을 쓴다.
const foxKey = '';

/// 친구들을 섞어 한 번씩 뽑는다. 부모 설정과 별개로 기기에서만 순서를 정한다.
class CastRotation {
  final _random = Random();
  final _remaining = <String>[];
  String? _last;

  String next(List<String> cast) {
    _remaining.removeWhere((k) => !cast.contains(k)); // 스킨이 바뀌었을 때
    if (_remaining.isEmpty) {
      _remaining.addAll(cast);
      // 한 바퀴가 끝나는 지점에서도 같은 친구가 연달아 나오지 않게 한다.
      do {
        _remaining.shuffle(_random);
      } while (cast.length > 1 && _remaining.last == _last);
    }
    return _last = _remaining.removeLast();
  }
}

/// 부모가 추가로 고를 수 있는 동물 친구들(assets/heart/friends).
/// 이름(enum name)은 파일 이름이자 저장되는 값이라 바꾸지 말 것.
enum HeartFriend {
  penguin('뚜벅', '펭귄'),
  turtle('느긋', '거북이'),
  owl('밤톨', '부엉이'),
  frog('폴짝', '개구리'),
  dino('쿵쿵', '공룡'),
  whale('퐁당', '고래');

  const HeartFriend(this.title, this.animal);
  final String title;
  final String animal;
}

/// 추가 동물 친구가 나올 확률
const friendChance = 0.4;

/// 0 이상 1 미만의 [draw]로 나올 친구를 정한다. null이면 기본 친구.
HeartFriend? drawFriend(List<HeartFriend> on, double draw) =>
    on.isEmpty || draw >= friendChance ? null : on[(draw / friendChance * on.length).floor()];

/// 저장한 글('penguin,owl')에서 켜진 친구들. 아직 정한 적이 없으면(null) 모두 나온다.
List<HeartFriend> decodeFriends(String? saved) {
  if (saved == null) return HeartFriend.values;
  final names = saved.split(',');
  return [
    for (final f in HeartFriend.values)
      if (names.contains(f.name)) f,
  ];
}
