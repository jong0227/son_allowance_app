import 'app_database.dart';

// 쿠폰 합치기: 똑같은 쿠폰 두 장이 한 단계 위의 한 장이 된다. 마지막은 히든 5단계.
// 단계를 따로 저장하지 않고 이름에서 알아낸다 → 새 표도, 옛 앱이 모르는 칸도 없다.

const couponMaxLevel = 5;

/// 기본 게임 선물이 단계마다 바뀌는 이름. 첫 이름은 HeartService.spinStarters와 같아야 한다.
/// 앞 단계 두 장을 따로 쓰는 것보다 늘 좋아야 한다. 이미 받은 쿠폰이 이 이름으로 남으므로 고치지 말고 새로 더할 것.
const _ladders = [
  _resets,
  ['잠자는 시간 10분 연장권', '잠자는 시간 20분 연장권', '잠자는 시간 40분 연장권', '잠자는 시간 1시간 연장권', '히든 밤새 가족 영화 상영권'],
  ['간식 하나 고르기', '간식 세 개 고르기', '간식 파티', '배달 주문 메뉴 정하기', '히든 온 가족 외식'],
  [
    '부모님과 간식 사러 산책 가기',
    '부모님과 공원까지 간식 산책 가기',
    '부모님과 새로운 동네 간식 산책 가기',
    '부모님과 반나절 간식 나들이 가기',
    '히든 온 가족 간식 여행',
  ],
  ['아빠 코스터 1회권', '아빠 코스터 2단계 1회권', '아빠 코스터 3단계 1회권', '아빠 코스터 4단계 1회권', '히든 아빠 코스터 집 전체 놀이공원 모드'],
  ['차에서 들을 노래 정하기', '차에서 들을 노래 다섯 곡 정하기', '가는 길 내내 노래 정하기', '오가는 길 내내 노래 정하기', '히든 하루 종일 자동차 DJ'],
  [
    '모험 놀이 아빠 이용권',
    '모험 놀이 아빠 공룡 섬 탐험권',
    '모험 놀이 아빠 바닷속 보물 왕국 탐험권',
    '모험 놀이 아빠 우주 정거장 탐험권',
    '히든 모험 놀이 아빠 용의 하늘성 탐험권',
  ],
  ['댄스타임 10분', '댄스타임 20분', '댄스타임 40분', '온 가족 댄스타임 40분', '히든 우리 집 댄스 파티'],
];

/// 이름만으로는 무엇이 세졌는지 모르는 쿠폰의 한 줄
const _details = {
  resetCoupon: '잠긴 게임이 모두 다시 열려요',
  '뽑기 초기화 + 뽑기 1번 더': '잠긴 게임이 모두 열리고 한 번 더 뽑아요',
  '뽑기 초기화 + 뽑기 2번 더': '잠긴 게임이 모두 열리고 두 번 더 뽑아요',
  '뽑기 초기화 + 뽑기 3번 더': '잠긴 게임이 모두 열리고 세 번 더 뽑아요',
  '히든 이번 주 자유 뽑기': '이번 주 내내 잠기지 않아요! 좋아하는 게임만 골라 네 번 더 뽑아요',
  '모험 놀이 아빠 공룡 섬 탐험권': '티라노 몰래 공룡알을 구해요',
  '모험 놀이 아빠 바닷속 보물 왕국 탐험권': '잠수함을 타고 가라앉은 보물선을 찾아요',
  '모험 놀이 아빠 우주 정거장 탐험권': '로켓을 타고 외계인 친구를 만나요',
  '히든 모험 놀이 아빠 용의 하늘성 탐험권': '용을 타고 구름 위 성으로! 마법사가 되어 모험해요',
};

final _step = RegExp(r' ([2-5])단계$');

/// 할인권은 3, 5개에서 시작해 두 배씩 커진다.
int _couponLevel(int hearts) {
  for (var level = 1, odd = hearts; level <= couponMaxLevel; level++, odd ~/= 2) {
    if (odd == 3 || odd == 5) return level;
    if (odd.isOdd) break;
  }
  return 1;
}

/// 게임 선물 [title]의 단계
int giftLevel(String title) {
  for (final l in _ladders) {
    final i = l.indexOf(title);
    if (i >= 0) return i + 1;
  }
  return int.tryParse(_step.firstMatch(title)?.group(1) ?? '') ?? 1;
}

/// 두 장을 합치면 될 이름. 이미 마지막 단계면 null.
String? nextGiftTitle(String title) {
  final level = giftLevel(title);
  if (level >= couponMaxLevel) return null;
  for (final l in _ladders) {
    if (l.contains(title)) return l[level];
  }
  // 부모가 직접 넣은 선물
  final base = title.replaceFirst(_step, '');
  return '${level + 1 == couponMaxLevel ? '히든 ' : ''}$base ${level + 1}단계';
}

/// 게임에서 나오는 '뽑기 초기화' 쿠폰. 부모에게 부탁하지 않고 아이가 바로 쓴다.
/// 합칠 때마다 뽑기가 1번씩 더 붙고([resetBonus]), 히든은 그 주 내내 잠기지 않는다.
const resetCoupon = '이번 주 뽑기 초기화';
const _resets = [
  resetCoupon,
  '뽑기 초기화 + 뽑기 1번 더',
  '뽑기 초기화 + 뽑기 2번 더',
  '뽑기 초기화 + 뽑기 3번 더',
  '히든 이번 주 자유 뽑기',
];

/// 초기화 쿠폰 [level]단계를 쓰면 더 받는 뽑기 횟수
int resetBonus(int level) => level - 1;

extension CouponLevel on WishOrder {
  /// 아이가 스스로 쓰면 잠긴 게임이 모두 다시 열리는 쿠폰
  bool get isReset => wishId == 'spin_gift' && _resets.contains(titleAtOrder);

  /// 용돈 모드의 저축 등급 보상(HeartService.tierCouponId)
  bool get isTier => id.startsWith('tc_');

  bool get isDiscount => wishId == 'spin_coupon';
  int get level => isTier
      ? 1
      : isDiscount
      ? _couponLevel(priceAtOrder)
      : giftLevel(titleAtOrder);
  String? get detail => isDiscount ? null : _details[titleAtOrder];
}

typedef CouponPair = ({WishOrder a, WishOrder b, String title, int discount, int level});

/// 지금 합칠 수 있는 쿠폰들. 같은 이름마다 한 쌍씩. 부탁해 둔 쿠폰은 넣지 않는다.
List<CouponPair> couponPairs(Iterable<WishOrder> box) {
  final same = <(String, int), List<WishOrder>>{};
  for (final o in box) {
    if (o.status == 'asked' || o.isTier || o.level >= couponMaxLevel) continue;
    same.putIfAbsent((o.titleAtOrder, o.priceAtOrder), () => []).add(o);
  }
  return [
    for (final l in same.values)
      if (l.length > 1) mergeCoupons(l[0], l[1]),
  ];
}

CouponPair mergeCoupons(WishOrder a, WishOrder b) {
  final hearts = a.isDiscount ? a.priceAtOrder * 2 : 0;
  return (
    a: a,
    b: b,
    title: a.isDiscount
        ? couponTitle(hearts, a.level + 1)
        : nextGiftTitle(a.titleAtOrder)!,
    discount: hearts,
    level: a.level + 1,
  );
}

/// 섞을 수 있는 쿠폰들: 단계가 같고 이름이 다른 것이 또 있는 쿠폰.
List<WishOrder> mixableCoupons(Iterable<WishOrder> box) {
  final free = [
    for (final o in box)
      if (o.status != 'asked' && !o.isTier) o,
  ];
  return [
    for (final o in free)
      if (free.any((x) => canMix(o, x))) o,
  ];
}

bool canMix(WishOrder a, WishOrder b) => a.level == b.level && a.titleAtOrder != b.titleAtOrder;

/// 섞으면 나올 수 있는 [level]단계 쿠폰들: 지금 게임 선물 [gifts]와 초기화, 할인권 [coupons].
/// 넣은 두 장([without])과 같은 것은 나오지 않는다.
List<({String title, int discount})> mixPool(
  Iterable<String> gifts,
  Iterable<int> coupons,
  int level,
  Set<String> without,
) {
  String up(String title) {
    for (var i = giftLevel(title); i < level; i++) {
      title = nextGiftTitle(title)!;
    }
    return title;
  }

  return [
    for (final t in {...gifts, resetCoupon}) (title: up(t), discount: 0),
    for (final c in coupons)
      (title: couponTitle(c << (level - 1), level), discount: c << (level - 1)),
  ].where((x) => !without.contains(x.title)).toList();
}

String couponTitle(int hearts, int level) =>
    '${level == couponMaxLevel ? '히든 ' : ''}하트 $hearts개 할인권';
