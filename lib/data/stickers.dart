/// 스티커 도감. 이야기를 남길 때마다 순서대로 하나씩 열린다.
///
/// - 뽑기가 아니다. 순서가 정해져 있어 같은 것이 또 나오지 않는다.
/// - 저장하지 않는다. 남긴 이야기에서 센다 → 두 폰에서 늘 같고, 예전 이야기도 쳐 준다.
/// - 하루 [stickersPerDay]개까지. 스티커만 받으려고 아무 글이나 여러 번 쓰지 않게.
/// - 하루 빠져도 잃는 것이 없다('연속 ○일'을 세지 않는다. 이어 쓴 날은 영어 일기에서만 보여 준다).
library;

typedef Sticker = ({String id, String name});

class StickerSet {
  const StickerSet(this.title, this.stickers);
  final String title;
  final List<Sticker> stickers;
}

const stickersPerDay = 3;

/// 한 바퀴의 장수. 두 번째 바퀴는 같은 그림의 금빛 스티커다.
const stickerCountOnce = 36;
const stickerMax = stickerCountOnce * 2;

/// 판마다 꼭 열두 장. 그림은 assets/heart/stickers/{id}.svg
const stickerPages = [
  StickerSet('숲속 친구들', [
    (id: 'acorn', name: '도토리'),
    (id: 'bee', name: '꿀벌'),
    (id: 'bear', name: '아기 곰'),
    (id: 'mushroom', name: '버섯'),
    (id: 'frog', name: '개구리'),
    (id: 'flower', name: '들꽃'),
    (id: 'squirrel', name: '다람쥐'),
    (id: 'ladybug', name: '무당벌레'),
    (id: 'hedgehog', name: '고슴도치'),
    (id: 'butterfly', name: '나비'),
    (id: 'tree', name: '큰 나무'),
    (id: 'owl', name: '부엉이'),
  ]),
  StickerSet('바다 여행', [
    (id: 'shell', name: '조개'),
    (id: 'fish', name: '물고기'),
    (id: 'crab', name: '꽃게'),
    (id: 'boat', name: '돛단배'),
    (id: 'turtle', name: '바다거북'),
    (id: 'starfish', name: '불가사리'),
    (id: 'jellyfish', name: '해파리'),
    (id: 'penguin', name: '펭귄'),
    (id: 'lighthouse', name: '등대'),
    (id: 'octopus', name: '문어'),
    (id: 'whale', name: '고래'),
    (id: 'treasure', name: '보물 상자'),
  ]),
  StickerSet('하늘과 우주', [
    (id: 'cloud', name: '비구름'),
    (id: 'sun', name: '해님'),
    (id: 'rainbow', name: '무지개'),
    (id: 'star', name: '별'),
    (id: 'moon', name: '달님'),
    (id: 'rocket', name: '로켓'),
    (id: 'earth', name: '지구'),
    (id: 'satellite', name: '인공위성'),
    (id: 'saturn', name: '토성'),
    (id: 'ufo', name: '비행접시'),
    (id: 'alien', name: '외계인'),
    (id: 'astronaut', name: '우주인'),
  ]),
];

/// 0부터 센 [i]번째 스티커의 판, 판 안의 자리, 금빛인지
(StickerSet, int, bool) stickerAt(int i) {
  final once = i % stickerCountOnce;
  return (stickerPages[once ~/ 12], once % 12, i >= stickerCountOnce);
}

String stickerIdAt(int i) {
  final (page, index, _) = stickerAt(i);
  return page.stickers[index].id;
}

/// 이야기를 남긴 때를 모두 받아 스티커가 몇 개인지 센다.
int stickerCount(Iterable<DateTime> stories) {
  final perDay = <DateTime, int>{};
  for (final d in stories) {
    final day = DateTime(d.year, d.month, d.day);
    perDay[day] = (perDay[day] ?? 0) + 1;
  }
  final n = perDay.values.fold(0, (a, b) => a + (b > stickersPerDay ? stickersPerDay : b));
  return n > stickerMax ? stickerMax : n;
}
