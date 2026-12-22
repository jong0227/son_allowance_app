/// 여우 대신 가끔 나오는 동물 친구들(assets/heart/friends). 우리 앱만의 그림이다.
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

/// 여우가 아니라 친구가 나올 확률
const friendChance = 0.4;

/// 0 이상 1 미만의 [draw]로 나올 친구를 정한다. null이면 여우.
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
