import 'app_database.dart';

// 쿠폰 합치기: 똑같은 쿠폰 두 장이 한 단계 위의 한 장이 된다. 마지막은 히든 5단계.
// 단계를 따로 저장하지 않고 이름에서 알아낸다 → 새 표도, 옛 앱이 모르는 칸도 없다.

const couponMaxLevel = 5;

/// 기본 게임 선물이 단계마다 바뀌는 이름. 첫 이름은 HeartService.spinStarters와 같아야 한다.
/// 앞 단계 두 장을 따로 쓰는 것보다 늘 좋아야 한다. 이미 받은 쿠폰이 이 이름으로 남으므로 고치지 말고 새로 더할 것.
const _ladders = [
  [
    '잠자는 시간 10분 연장권',
    '잠자는 시간 20분 연장권',
    '잠자는 시간 40분 연장권',
    '잠자는 시간 1시간 연장권 + 보드게임 한 판',
    '히든 늦은 밤 가족 영화 상영권',
  ],
  ['간식 하나 고르기', '간식 두 개 고르기', '아이스크림 가게 가서 고르기', '간식 파티 메뉴 정하기', '히든 온 가족 간식 파티'],
  [
    '부모님과 간식 사러 산책 가기',
    '부모님과 공원까지 간식 산책 가기',
    '부모님과 새로운 동네 간식 산책 가기',
    '부모님과 반나절 간식 나들이 가기',
    '히든 온 가족 간식 여행',
  ],
  ['아빠 코스터 1회권', '아빠 코스터 2단계 1회권', '아빠 코스터 3단계 1회권', '아빠 코스터 4단계 1회권', '히든 아빠 코스터 5단계 1회권'],
  ['차에서 들을 노래 정하기', '차에서 들을 노래 다섯 곡 정하기', '가는 길 내내 노래 정하기', '오가는 길 내내 노래 정하기', '히든 하루 종일 자동차 DJ'],
  [
    '모험 놀이 아빠 이용권',
    '모험 놀이 아빠 2단계 이용권',
    '모험 놀이 아빠 3단계 이용권',
    '모험 놀이 아빠 4단계 이용권',
    '히든 모험 놀이 아빠 5단계 이용권',
  ],
  ['댄스타임 10분', '댄스타임 20분', '댄스타임 40분', '온 가족 댄스타임 40분', '히든 우리 집 댄스 파티'],
];

/// 이름만으로는 무엇이 세졌는지 모르는 쿠폰의 한 줄
const _details = {
  '아빠 코스터 2단계 1회권': '두 배로 길게 달려요',
  '아빠 코스터 3단계 1회권': '빙글빙글 도는 길이 생겨요',
  '아빠 코스터 4단계 1회권': '달릴 길을 직접 정해요',
  '히든 아빠 코스터 5단계 1회권': '집 전체가 놀이공원! 내가 만든 길을 원하는 만큼 달려요',
  '모험 놀이 아빠 2단계 이용권': '두 배로 길게 모험해요',
  '모험 놀이 아빠 3단계 이용권': '모험 장소를 직접 정해요',
  '모험 놀이 아빠 4단계 이용권': '보물찾기 지도가 생겨요',
  '히든 모험 놀이 아빠 5단계 이용권': '하루 동안 진짜 탐험을 떠나요',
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

extension CouponLevel on WishOrder {
  bool get isDiscount => wishId == 'spin_coupon';
  int get level => isDiscount ? _couponLevel(priceAtOrder) : giftLevel(titleAtOrder);
  String? get detail => isDiscount ? null : _details[titleAtOrder];
}

typedef CouponPair = ({WishOrder a, WishOrder b, String title, int discount, int level});

/// 지금 합칠 수 있는 쿠폰들. 같은 이름마다 한 쌍씩. 부탁해 둔 쿠폰은 넣지 않는다.
List<CouponPair> couponPairs(Iterable<WishOrder> box) {
  final same = <(String, int), List<WishOrder>>{};
  for (final o in box) {
    if (o.status == 'asked' || o.level >= couponMaxLevel) continue;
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
        ? '${a.level + 1 == couponMaxLevel ? '히든 ' : ''}하트 $hearts개 할인권'
        : nextGiftTitle(a.titleAtOrder)!,
    discount: hearts,
    level: a.level + 1,
  );
}
