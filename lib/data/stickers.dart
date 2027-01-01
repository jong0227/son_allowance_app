/// 스티커 도감. 이야기를 남길 때마다 하나씩 받는다. 어느 세트에서 받을지는 아이가 고르고,
/// 그 안에서 아직 없는 것 가운데 하나가 무작위로 나온다(같은 것이 또 나오지 않는다).
///
/// - 받을 수 있는 수는 남긴 이야기에서 센다. 고르기 전의 스티커는 차례대로 열린 것으로 본다([StickerBook.base]).
/// - 고른 뒤의 스티커는 한 장에 한 줄씩 저장한다(HeartNotes kind 'sticker').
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
const stickerCountOnce = 96;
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
  StickerSet('우주 탐험', [
    (id: 'sp_sun', name: '태양'),
    (id: 'sp_mercury', name: '수성'),
    (id: 'sp_venus', name: '금성'),
    (id: 'sp_earth', name: '지구'),
    (id: 'sp_moon', name: '달'),
    (id: 'sp_mars', name: '화성'),
    (id: 'sp_jupiter', name: '목성'),
    (id: 'sp_saturn', name: '토성'),
    (id: 'sp_halley', name: '핼리 혜성'),
    (id: 'sp_andromeda', name: '안드로메다은하'),
    (id: 'sp_horsehead', name: '말머리성운'),
    (id: 'sp_blackhole', name: '블랙홀'),
  ]),
  StickerSet('수학 나라', [
    (id: 'ma_pi', name: '파이'),
    (id: 'ma_four', name: '네 가지 셈'),
    (id: 'ma_dice', name: '주사위'),
    (id: 'ma_infinity', name: '무한대'),
    (id: 'ma_triangle', name: '직각삼각형'),
    (id: 'ma_venn', name: '벤 다이어그램'),
    (id: 'ma_mobius', name: '뫼비우스 띠'),
    (id: 'ma_magic', name: '마방진'),
    (id: 'ma_tangram', name: '칠교놀이'),
    (id: 'ma_spiral', name: '피보나치 나선'),
    (id: 'ma_sierpinski', name: '시에르핀스키'),
    (id: 'ma_integral', name: '적분 기호'),
  ]),
  StickerSet('원소 친구들', [
    (id: 'el_h', name: '수소'),
    (id: 'el_he', name: '헬륨'),
    (id: 'el_c', name: '탄소'),
    (id: 'el_o', name: '산소'),
    (id: 'el_ne', name: '네온'),
    (id: 'el_na', name: '소듐'),
    (id: 'el_al', name: '알루미늄'),
    (id: 'el_si', name: '규소'),
    (id: 'el_ca', name: '칼슘'),
    (id: 'el_fe', name: '철'),
    (id: 'el_cu', name: '구리'),
    (id: 'el_au', name: '금'),
  ]),
  StickerSet('이집트 상형문자', [
    (id: 'hg_ankh', name: '앙크'),
    (id: 'hg_ra', name: '해'),
    (id: 'hg_water', name: '물결'),
    (id: 'hg_eye', name: '호루스의 눈'),
    (id: 'hg_reed', name: '갈대'),
    (id: 'hg_owl', name: '올빼미'),
    (id: 'hg_leg', name: '다리'),
    (id: 'hg_viper', name: '뿔뱀'),
    (id: 'hg_house', name: '집'),
    (id: 'hg_vulture', name: '독수리'),
    (id: 'hg_scarab', name: '풍뎅이'),
    (id: 'hg_cartouche', name: '카르투슈'),
  ]),
  StickerSet('실뜨기', [
    (id: 'st_cradle', name: '날틀'),
    (id: 'st_tray', name: '쟁반'),
    (id: 'st_chopsticks', name: '젓가락'),
    (id: 'st_loom', name: '베틀'),
    (id: 'st_cushion', name: '방석'),
    (id: 'st_fish', name: '물고기'),
    (id: 'st_ladder', name: '사다리'),
    (id: 'st_broom', name: '빗자루'),
    (id: 'st_twins', name: '쌍둥이별'),
    (id: 'st_rabbit', name: '토끼'),
    (id: 'st_tent', name: '천막 문'),
    (id: 'st_stars', name: '별무리'),
  ]),
];

/// 크게 볼 때 이름 아래에 나오는 한 줄. 없는 스티커도 있다.
const stickerFacts = {
  'sp_sun': '지구를 109개나 나란히 놓아야 태양의 지름과 같아.',
  'sp_mercury': '태양에 가장 가깝고 가장 작은 행성이야.',
  'sp_venus': '태양계에서 가장 뜨거운 행성이야.',
  'sp_earth': '생명이 산다고 알려진 단 하나의 행성이야.',
  'sp_moon': '지구를 돌면서 늘 같은 얼굴만 보여 줘.',
  'sp_mars': '흙에 녹슨 철이 많아서 붉은 행성이야.',
  'sp_jupiter': '가장 큰 행성. 붉은 점은 지구보다 큰 폭풍이야.',
  'sp_saturn': '고리는 거의 다 얼음 조각이야.',
  'sp_halley': '75년쯤에 한 번 찾아와. 2061년에 또 만나!',
  'sp_andromeda': '빛의 속도로 가도 250만 년쯤 걸려.',
  'sp_horsehead': '오리온자리에 있는 말 머리 모양 먼지구름이야.',
  'sp_blackhole': '빛도 한번 들어가면 빠져나오지 못해.',
  'ma_pi': '동그라미의 둘레는 지름의 3.14…배야.',
  'ma_four': '더하고, 빼고, 곱하고, 나누기!',
  'ma_dice': '마주 보는 두 면의 눈을 더하면 언제나 7이야.',
  'ma_infinity': '끝없이 계속된다는 기호야.',
  'ma_triangle': '세 변이 3, 4, 5면 꼭 직각이 생겨.',
  'ma_venn': '겹친 곳은 두 가지에 모두 들어가.',
  'ma_mobius': '한 번 꼬아 이으면 면이 하나뿐인 띠가 돼.',
  'ma_magic': '가로, 세로, 대각선 어디를 더해도 15야.',
  'ma_tangram': '일곱 조각으로 별별 모양을 다 만들어.',
  'ma_spiral': '1, 1, 2, 3, 5, 8… 앞의 두 수를 더해 가는 나선이야.',
  'ma_sierpinski': '세모 속에 똑같은 세모가 끝없이 들어 있어.',
  'ma_integral': '아주 작은 조각을 모두 더하라는 기호야.',
  'el_h': '1번 원소. 가장 가볍고 태양에 가장 많아.',
  'el_he': '2번 원소. 풍선을 둥실 띄워 줘.',
  'el_c': '6번 원소. 연필심도 다이아몬드도 탄소야.',
  'el_o': '8번 원소. 숨 쉴 때 꼭 필요해.',
  'el_ne': '10번 원소. 전기를 흘리면 주황빛으로 빛나.',
  'el_na': '11번 원소. 소금 속에 들어 있어. 나트륨이라고도 불러.',
  'el_al': '13번 원소. 가벼워서 음료 캔과 비행기를 만들어.',
  'el_si': '14번 원소. 모래에도 컴퓨터 칩에도 들어 있어.',
  'el_ca': '20번 원소. 뼈와 이를 단단하게 해 줘.',
  'el_fe': '26번 원소. 자석에 척 붙고, 우리 피에도 들어 있어.',
  'el_cu': '29번 원소. 전기가 잘 통해서 전선을 만들어.',
  'el_au': '79번 원소. 아주 오래되어도 녹슬지 않고 반짝여.',
  'hg_ankh': '생명이라는 뜻이야.',
  'hg_ra': '둥근 해. 해나 하루를 뜻해.',
  'hg_water': 'ㄴ 소리를 적는 글자야. 물결을 그렸어.',
  'hg_eye': '지켜 주고 낫게 해 준다고 믿은 눈이야.',
  'hg_reed': '이 소리와 비슷한 글자야.',
  'hg_owl': 'ㅁ 소리를 적는 글자야.',
  'hg_leg': 'ㅂ 소리를 적는 글자야.',
  'hg_viper': '영어 F 같은 소리를 적는 글자야.',
  'hg_house': '위에서 내려다본 방. 집을 뜻해.',
  'hg_vulture': '아 소리와 비슷한 글자야.',
  'hg_scarab': '생겨난다는 뜻이야. 아침 해를 떠올렸대.',
  'hg_cartouche': '왕의 이름을 둘러싸는 테두리야.',
  'st_cradle': '둘이 하는 실뜨기의 첫 모양이야.',
  'st_tray': '날틀을 떠서 만들어. 바둑판이라고도 불러.',
  'st_chopsticks': '쟁반을 뜨면 줄이 나란히 펴져.',
  'st_loom': '젓가락에서 새끼손가락으로 줄을 엇걸어.',
  'st_cushion': '가운데 마름모가 생겨. 소 눈이라고도 불러.',
  'st_fish': '가운데 두 매듭 사이가 물고기 몸이야.',
  'st_ladder': '혼자서 만드는 네 칸 마름모야.',
  'st_broom': '한쪽은 한 줄로 모이고 한쪽은 세 갈래야.',
  'st_twins': '미국 나바호 사람들의 마름모 두 개야.',
  'st_rabbit': '긴 귀 두 개가 쫑긋! 미국 클래머스 사람들의 실뜨기야.',
  'st_tent': '미국 아파치 사람들의 천막 문이야.',
  'st_stars': '나바호 사람들이 만든 밤하늘 별이야.',
};

/// 새로 연 스티커
typedef StickerPick = ({Sticker sticker, bool gold});

/// 모은 스티커. [earned]는 이야기에서 센 수, [picks]는 세트를 골라 연 것(오래된 것부터, 금빛은 뒤에 '*').
class StickerBook {
  StickerBook({required int earned, int? base, List<String> picks = const []})
    : base = (base ?? earned).clamp(0, stickerMax),
      waiting = base == null
          ? 0
          : (earned - base - picks.length).clamp(0, stickerMax - base - picks.length) {
    for (var i = 0; i < this.base; i++) {
      _have.add('${stickerIdAt(i)}${i >= stickerCountOnce ? '*' : ''}');
    }
    _have.addAll(picks);
  }

  /// 차례대로 모은 수
  final int base;

  /// 받았지만 아직 세트를 안 고른 수
  final int waiting;

  /// 모은 차례대로. 금빛은 뒤에 '*'
  final _have = <String>{};

  int get count => _have.length;
  bool has(String id, {bool gold = false}) => _have.contains(gold ? '$id*' : id);

  /// 도감을 다 채워 금빛을 모으는 중인지
  late final bool gold = stickerPages.every((p) => p.stickers.every((s) => has(s.id)));

  /// 이 세트에서 아직 없는 스티커(금빛을 모을 때는 금빛이 없는 것)
  List<Sticker> left(StickerSet set) => [
    for (final s in set.stickers)
      if (!has(s.id, gold: gold)) s,
  ];

  int haveOf(StickerSet set) => set.stickers.length - left(set).length;

  /// 최근에 모은 스티커 [n]장의 id
  List<String> latest(int n) => [
    for (final id in _have.skip(count > n ? count - n : 0)) id.replaceAll('*', ''),
  ];

  /// 마지막으로 스티커를 받은, 아직 안 끝난 세트
  StickerSet? get current {
    if (_have.isEmpty) return null;
    final id = latest(1).single;
    final set = stickerPages.firstWhere(
      (p) => p.stickers.any((s) => s.id == id),
      orElse: () => stickerPages.first,
    );
    return left(set).isEmpty ? null : set;
  }
}

/// 세트를 고르기 전, 차례대로 [i]번째(0부터)에 열리던 스티커
String stickerIdAt(int i) {
  final once = i % stickerCountOnce;
  return stickerPages[once ~/ 12].stickers[once % 12].id;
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
