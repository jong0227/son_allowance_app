/// 하트 가게에 넣으면 좋은 추천 소원. 부모가 골라 넣는다.
///
/// - 물건보다 **같이 보내는 시간**과 **스스로 정하는 일**을 많이 둔다.
/// - '숙제 안 하기'처럼 할 일을 빼 주는 것은 넣지 않는다(할 일이 벌처럼 느껴진다).
/// - 가격은 HeartRules.wishPrices 여섯 칸만. 일주일에 하트 50개쯤이 기준이다.
/// - [WishIdea.key]는 소원 id가 되므로 바꾸지 말 것.
library;

typedef WishIdea = ({String key, String title, int price, String icon});

const wishIdeas = <(String, List<WishIdea>)>[
  (
    '작은 즐거움',
    [
      (key: 'snack', title: '오늘 간식 내가 고르기', price: 10, icon: 'task_meal'),
      (key: 'music', title: '차에서 들을 노래 고르기', price: 10, icon: 'ticket'),
      (key: 'story', title: '아빠 엄마 어릴 때 이야기 듣기', price: 10, icon: 'act_reading'),
      (key: 'piggyback', title: '업어 주기 이용권', price: 10, icon: 'wish_gift'),
      (key: 'bubble', title: '거품 목욕 하기', price: 25, icon: 'day_rest'),
    ],
  ),
  (
    '같이 보내는 시간',
    [
      (key: 'board', title: '보드게임 한 판 같이 하기', price: 25, icon: 'act_made'),
      (key: 'walk', title: '둘이서만 밤 산책', price: 25, icon: 'power_5_health'),
      (key: 'cookie', title: '같이 쿠키 만들기', price: 50, icon: 'task_meal'),
      (key: 'blocks', title: '블록으로 큰 작품 같이 만들기', price: 50, icon: 'act_made'),
      (key: 'date', title: '엄마나 아빠와 단둘이 데이트', price: 100, icon: 'ticket'),
    ],
  ),
  (
    '내가 정하는 날',
    [
      (key: 'dinner', title: '저녁 메뉴 정하기', price: 25, icon: 'task_meal'),
      (key: 'pajama', title: '하루 종일 잠옷으로 지내기', price: 25, icon: 'day_rest'),
      (key: 'captain', title: '하루 가족 대장 되기', price: 100, icon: 'tier_gem'),
      (key: 'outing', title: '주말 나들이 장소 정하기', price: 200, icon: 'ticket'),
    ],
  ),
  (
    '배우고 만들기',
    [
      (key: 'book', title: '새 책 한 권 고르기', price: 50, icon: 'act_reading'),
      (key: 'craft', title: '만들기 재료 고르기', price: 50, icon: 'act_made'),
      (key: 'science', title: '집에서 과학 실험 하기', price: 50, icon: 'tier_gem'),
      (key: 'museum', title: '과학관이나 박물관 가기', price: 200, icon: 'ticket'),
    ],
  ),
  (
    '특별한 날',
    [
      (key: 'tent', title: '거실에 텐트 치고 자기', price: 50, icon: 'day_rest'),
      (key: 'friend', title: '친구 초대해서 놀기', price: 100, icon: 'wish_gift'),
      (key: 'bike', title: '자전거 타러 멀리 가기', price: 100, icon: 'power_5_health'),
      (key: 'pool', title: '수영장 가기', price: 200, icon: 'power_5_health'),
      (key: 'camp', title: '하룻밤 캠핑 가기', price: 500, icon: 'day_rest'),
    ],
  ),
];
