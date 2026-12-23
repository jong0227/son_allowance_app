/// 모의 투자에서 고르는 것: 나라와 산업을 대표하는 진짜 ETF.
///
/// 가격은 앱이 실제 시세로 받아 온다. 회사 목록은 2026년 12월에 각 ETF의 구성 종목을 보고 골랐다.
/// 베트남·유럽은 구성 종목이 보이지 않는 상품이라, 그 나라 지수의 대표 회사를 적었다.
/// id는 거래 기록에 남으므로 **바꾸지 말 것**.
library;

enum EtfKind { country, sector }

typedef EtfCompany = ({String name, String symbol, String what});

class EtfTheme {
  const EtfTheme(
    this.id,
    this.kind,
    this.emoji,
    this.name,
    this.etf,
    this.code,
    this.what, {
    required this.up,
    required this.down,
    required this.news,
    required this.about,
    this.companies = const [],
  });

  final String id;
  final EtfKind kind;
  final String emoji;

  /// 아이가 부르는 이름
  final String name;

  /// 증권사 앱에서 찾을 수 있는 진짜 이름과 종목 번호
  final String etf;
  final String code;
  final String what;

  /// 이런 소식이 있으면 오르거나 내리기 쉽다.
  final String up;
  final String down;

  /// 뉴스 찾는 말과, 제목에 있어야 하는 말(다른 소식을 거른다)
  final String news;
  final String about;
  final List<EtfCompany> companies;

  String get key => 'etf_$id';
  String get symbol => '$code.KS';
}

EtfTheme? etfOfKey(String key) => etfThemes.where((t) => t.key == key).firstOrNull;

const etfThemes = <EtfTheme>[
  EtfTheme(
    'kr',
    EtfKind.country,
    '🇰🇷',
    '한국 큰 회사',
    'KODEX 200',
    '069500',
    '우리나라에서 큰 회사 200곳을 한 바구니에 담았어요.',
    up: '반도체나 자동차가 외국에 많이 팔릴 때',
    down: '외국에 물건이 덜 팔리거나, 세계 경기가 나빠질 때',
    news: '코스피 증시',
    about: '코스피|삼성전자|하이닉스|현대차',
    companies: [
      (name: '삼성전자', symbol: '005930.KS', what: '휴대폰과 반도체를 만들어요'),
      (name: 'SK하이닉스', symbol: '000660.KS', what: 'AI 컴퓨터에 들어가는 기억 반도체를 만들어요'),
      (name: '현대차', symbol: '005380.KS', what: '자동차를 만들어 여러 나라에 팔아요'),
    ],
  ),
  EtfTheme(
    'kosdaq',
    EtfKind.country,
    '🌱',
    '한국 새싹 회사',
    'KODEX 코스닥150',
    '229200',
    '새로운 기술로 크고 있는 우리나라 회사 150곳이에요.',
    up: '새 약이나 새 기술이 성공했다는 소식이 많을 때',
    down: '금리가 올라서 새 회사가 돈을 빌리기 어려울 때',
    news: '코스닥 증시',
    about: '코스닥|알테오젠|에코프로',
    companies: [
      (name: '알테오젠', symbol: '196170.KQ', what: '약을 편하게 맞는 기술을 만들어요'),
      (name: '에코프로', symbol: '086520.KQ', what: '전기차 배터리 재료를 만들어요'),
      (name: '레인보우로보틱스', symbol: '277810.KQ', what: '사람을 돕는 로봇을 만들어요'),
    ],
  ),
  EtfTheme(
    'us',
    EtfKind.country,
    '🇺🇸',
    '미국 큰 회사',
    'KODEX 미국S&P500',
    '379800',
    '미국을 대표하는 큰 회사 500곳쯤을 한 바구니에 담았어요.',
    up: '미국 사람들이 물건을 많이 사고 회사들이 돈을 잘 벌 때',
    down: '미국 금리가 오르거나, 달러가 싸질 때',
    news: '뉴욕증시 S&P500',
    about: '뉴욕|S&P|다우|미국 ?증시|애플|아마존',
    companies: [
      (name: '애플', symbol: 'AAPL', what: '아이폰과 아이패드를 만들어요'),
      (name: '마이크로소프트', symbol: 'MSFT', what: '컴퓨터 프로그램과 마인크래프트를 만들어요'),
      (name: '아마존', symbol: 'AMZN', what: '인터넷에서 물건을 팔고 컴퓨터를 빌려줘요'),
    ],
  ),
  EtfTheme(
    'ustech',
    EtfKind.country,
    '💻',
    '미국 기술 회사',
    'TIGER 미국나스닥100',
    '133690',
    '컴퓨터와 인터넷을 잘하는 미국 회사 100곳쯤이에요.',
    up: 'AI를 쓰는 사람과 회사가 늘어날 때',
    down: '금리가 오르거나, AI에 쓴 돈만큼 못 벌까 걱정할 때',
    news: '나스닥 빅테크',
    about: '나스닥|빅테크|엔비디아|애플|넷플릭스',
    companies: [
      (name: '엔비디아', symbol: 'NVDA', what: 'AI 컴퓨터의 두뇌를 만들어요'),
      (name: '애플', symbol: 'AAPL', what: '아이폰과 아이패드를 만들어요'),
      (name: '넷플릭스', symbol: 'NFLX', what: '영화와 드라마를 인터넷으로 보여줘요'),
    ],
  ),
  EtfTheme(
    'jp',
    EtfKind.country,
    '🇯🇵',
    '일본',
    'TIGER 일본니케이225',
    '241180',
    '일본을 대표하는 회사 225곳이에요.',
    up: '일본 물건이 외국에 많이 팔릴 때',
    down: '일본 금리가 오르거나, 엔화가 갑자기 비싸질 때',
    news: '일본 증시 닛케이',
    about: '일본|닛케이|엔화|도쿄|소프트뱅크',
    companies: [
      (name: '소프트뱅크그룹', symbol: '9984.T', what: '세계 여러 기술 회사에 투자해요'),
      (name: '도쿄일렉트론', symbol: '8035.T', what: '반도체 만드는 기계를 만들어요'),
      (name: 'TDK', symbol: '6762.T', what: '전자 부품과 작은 배터리를 만들어요'),
    ],
  ),
  EtfTheme(
    'cn',
    EtfKind.country,
    '🇨🇳',
    '중국',
    'TIGER 차이나CSI300',
    '192090',
    '중국 본토의 큰 회사 300곳이에요.',
    up: '중국 정부가 경제를 살리려고 돈을 풀 때',
    down: '집이 안 팔리거나, 미국과 다툼이 커질 때',
    news: '중국 증시 경제',
    about: '중국|상하이|위안|中',
    companies: [
      (name: '공상은행', symbol: '601398.SS', what: '세계에서 손꼽히게 큰 은행이에요'),
      (name: 'BOE', symbol: '000725.SZ', what: '텔레비전과 휴대폰 화면을 만들어요'),
    ],
  ),
  EtfTheme(
    'in',
    EtfKind.country,
    '🇮🇳',
    '인도',
    'KODEX 인도Nifty50',
    '453810',
    '사람이 아주 많은 나라, 인도의 큰 회사 50곳이에요.',
    up: '일하고 물건을 사는 젊은 사람이 늘어날 때',
    down: '기름값이 많이 오를 때 (인도는 기름을 많이 사 와요)',
    news: '인도 증시 경제',
    about: '인도|센섹스|니프티',
    companies: [
      (name: 'HDFC은행', symbol: 'HDFCBANK.NS', what: '인도의 큰 은행이에요'),
      (name: '릴라이언스', symbol: 'RELIANCE.NS', what: '기름, 휴대폰 통신, 가게를 함께 해요'),
      (name: '타타스틸', symbol: 'TATASTEEL.NS', what: '건물과 차에 쓰는 철을 만들어요'),
    ],
  ),
  EtfTheme(
    'vn',
    EtfKind.country,
    '🇻🇳',
    '베트남',
    'ACE 베트남VN30(합성)',
    '245710',
    '빠르게 크는 나라, 베트남의 큰 회사 30곳을 따라가요.',
    up: '세계의 공장이 베트남으로 많이 옮겨 갈 때',
    down: '미국에 파는 물건에 세금이 많이 붙을 때',
    news: '베트남 증시 경제',
    about: '베트남|VN',
    companies: [
      (name: 'FPT', symbol: 'FPT.VN', what: '컴퓨터 프로그램을 만들고 학교도 운영해요'),
      (name: '비나밀크', symbol: 'VNM.VN', what: '우유와 요구르트를 만들어요'),
      (name: '호아팟', symbol: 'HPG.VN', what: '집과 다리에 쓰는 철을 만들어요'),
    ],
  ),
  EtfTheme(
    'eu',
    EtfKind.country,
    '🇪🇺',
    '유럽',
    'TIGER 유로스탁스50(합성 H)',
    '195930',
    '유럽 여러 나라의 큰 회사 50곳을 따라가요.',
    up: '비싼 가방이나 반도체 기계가 세계에 잘 팔릴 때',
    down: '전기와 가스 값이 오르거나 전쟁 걱정이 커질 때',
    news: '유럽증시',
    about: '유럽|독일|프랑스|ASML',
    companies: [
      (name: 'ASML', symbol: 'ASML.AS', what: '반도체를 그리는 특별한 기계를 만들어요'),
      (name: 'SAP', symbol: 'SAP.DE', what: '회사들이 쓰는 프로그램을 만들어요'),
      (name: 'LVMH', symbol: 'MC.PA', what: '루이비통 같은 비싼 가방을 만들어요'),
    ],
  ),
  EtfTheme(
    'chip',
    EtfKind.sector,
    '🔲',
    '반도체',
    'KODEX 반도체',
    '091160',
    '휴대폰, 게임기, AI에 들어가는 아주 작은 두뇌예요.',
    up: 'AI 컴퓨터가 많이 팔려서 반도체가 모자랄 때',
    down: '반도체를 너무 많이 만들어서 값이 떨어질 때',
    news: '반도체 주가',
    about: '반도체|삼성전자|하이닉스|메모리|HBM',
    companies: [
      (name: '삼성전자', symbol: '005930.KS', what: '휴대폰과 반도체를 만들어요'),
      (name: 'SK하이닉스', symbol: '000660.KS', what: 'AI 컴퓨터에 들어가는 기억 반도체를 만들어요'),
      (name: '한미반도체', symbol: '042700.KS', what: '반도체를 붙이는 기계를 만들어요'),
    ],
  ),
  EtfTheme(
    'battery',
    EtfKind.sector,
    '🔋',
    '배터리',
    'KODEX 2차전지산업',
    '305720',
    '충전해서 다시 쓰는 배터리예요. 전기차에 많이 들어가요.',
    up: '전기차나 전기 저장 창고가 많이 팔릴 때',
    down: '전기차가 덜 팔리거나, 중국 배터리가 더 싸게 나올 때',
    news: '2차전지 주가',
    about: '2차전지|이차전지|배터리|LG에너지|삼성SDI|에코프로|전기차',
    companies: [
      (name: 'LG에너지솔루션', symbol: '373220.KS', what: '전기차 배터리를 만들어요'),
      (name: '삼성SDI', symbol: '006400.KS', what: '전기차와 전동 기구 배터리를 만들어요'),
      (name: '에코프로', symbol: '086520.KQ', what: '배터리 재료를 만들어요'),
    ],
  ),
  EtfTheme(
    'car',
    EtfKind.sector,
    '🚗',
    '자동차',
    'KODEX 자동차',
    '091180',
    '자동차와 자동차 부품을 만드는 회사들이에요.',
    up: '우리 차가 미국과 유럽에서 많이 팔릴 때',
    down: '다른 나라가 수입 차에 세금(관세)을 많이 붙일 때',
    news: '자동차 현대차 주가',
    about: '자동차|현대차|기아|모비스|車',
    companies: [
      (name: '현대차', symbol: '005380.KS', what: '자동차를 만들어 여러 나라에 팔아요'),
      (name: '기아', symbol: '000270.KS', what: '카니발과 전기차를 만들어요'),
      (name: '현대모비스', symbol: '012330.KS', what: '자동차 부품을 만들어요'),
    ],
  ),
  EtfTheme(
    'robot',
    EtfKind.sector,
    '🤖',
    '로봇',
    'KODEX 로봇액티브',
    '445290',
    '공장과 집에서 사람을 돕는 로봇을 만드는 회사들이에요.',
    up: '큰 회사가 로봇을 많이 쓰겠다고 할 때',
    down: '기대는 컸는데 로봇이 생각보다 안 팔릴 때',
    news: '로봇 관련주 휴머노이드',
    about: '로봇|휴머노이드|로보',
    companies: [
      (name: '레인보우로보틱스', symbol: '277810.KQ', what: '두 팔 로봇과 로봇 개를 만들어요'),
      (name: '로보티즈', symbol: '108490.KQ', what: '로봇 관절을 만들어요'),
      (name: '현대오토에버', symbol: '307950.KS', what: '차와 공장에 쓰는 프로그램을 만들어요'),
    ],
  ),
  EtfTheme(
    'power',
    EtfKind.sector,
    '⚡',
    '전기 설비',
    'KODEX AI전력핵심설비',
    '487240',
    '전기를 멀리 보내는 기계와 전선을 만드는 회사들이에요.',
    up: 'AI 컴퓨터 창고가 늘어서 전기가 많이 필요할 때',
    down: 'AI에 쓰는 돈을 줄인다는 소식이 나올 때',
    news: '전력기기 주가',
    about: '전력|변압기|전선|일렉트릭|효성중공업',
    companies: [
      (name: 'HD현대일렉트릭', symbol: '267260.KS', what: '전기 세기를 바꾸는 변압기를 만들어요'),
      (name: 'LS일렉트릭', symbol: '010120.KS', what: '전기를 나누고 지키는 기계를 만들어요'),
      (name: '효성중공업', symbol: '298040.KS', what: '큰 변압기를 만들어요'),
    ],
  ),
  EtfTheme(
    'ship',
    EtfKind.sector,
    '🚢',
    '배 만들기',
    'SOL 조선TOP3플러스',
    '466920',
    '바다를 건너는 아주 큰 배를 만드는 회사들이에요.',
    up: '다른 나라에서 큰 배를 많이 주문할 때',
    down: '주문이 줄거나, 철 값이 많이 오를 때',
    news: '조선 수주 주가',
    about: '조선|선박|한화오션|중공업|LNG',
    companies: [
      (name: '한화오션', symbol: '042660.KS', what: '가스를 싣는 배와 잠수함을 만들어요'),
      (name: 'HD현대중공업', symbol: '329180.KS', what: '세계에서 손꼽히게 배를 많이 만들어요'),
      (name: '삼성중공업', symbol: '010140.KS', what: '큰 배와 바다 위 공장을 만들어요'),
    ],
  ),
  EtfTheme(
    'bio',
    EtfKind.sector,
    '💊',
    '약과 바이오',
    'TIGER 바이오TOP10',
    '364970',
    '아픈 사람을 낫게 하는 약을 만드는 회사들이에요.',
    up: '새 약이 시험에 성공했다는 소식이 나올 때',
    down: '새 약 시험이 실패했을 때',
    news: '바이오 주가',
    about: '바이오|신약|제약|임상|셀트리온|알테오젠',
    companies: [
      (name: '셀트리온', symbol: '068270.KS', what: '병을 고치는 주사약을 만들어요'),
      (name: '삼성바이오로직스', symbol: '207940.KS', what: '다른 회사의 약을 대신 만들어 줘요'),
      (name: '알테오젠', symbol: '196170.KQ', what: '약을 편하게 맞는 기술을 만들어요'),
    ],
  ),
  EtfTheme(
    'beauty',
    EtfKind.sector,
    '🧴',
    '화장품',
    'TIGER 화장품',
    '228790',
    '로션과 선크림 같은 화장품을 만드는 회사들이에요.',
    up: '한국 화장품이 외국에서 인기 있을 때',
    down: '외국 손님이 줄거나, 비슷한 물건이 많아질 때',
    news: '화장품 K뷰티 주가',
    about: '화장품|뷰티|아모레|콜마|코스맥스',
    companies: [
      (name: '아모레퍼시픽', symbol: '090430.KS', what: '여러 화장품 브랜드를 가지고 있어요'),
      (name: '코스맥스', symbol: '192820.KS', what: '다른 회사의 화장품을 대신 만들어 줘요'),
      (name: '한국콜마', symbol: '161890.KS', what: '선크림 같은 화장품을 대신 만들어 줘요'),
    ],
  ),
  EtfTheme(
    'media',
    EtfKind.sector,
    '🎤',
    '노래와 드라마',
    'TIGER 미디어컨텐츠',
    '228810',
    '노래와 드라마를 만드는 회사들이에요.',
    up: '우리 가수의 공연과 드라마가 세계에서 인기 있을 때',
    down: '인기 가수가 쉬거나, 드라마를 만드는 돈이 많이 들 때',
    news: '엔터 K팝 주가',
    about: '엔터|K팝|케이팝|하이브|JYP|SM|드라마|콘텐츠',
    companies: [
      (name: '하이브', symbol: '352820.KS', what: 'BTS가 있는 회사예요'),
      (name: 'JYP', symbol: '035900.KQ', what: '트와이스와 스트레이 키즈가 있어요'),
      (name: '스튜디오드래곤', symbol: '253450.KQ', what: '드라마를 만들어요'),
    ],
  ),
  EtfTheme(
    'gold',
    EtfKind.sector,
    '🥇',
    '금',
    'ACE KRX금현물',
    '411060',
    '회사가 아니라 진짜 금의 값을 따라가요.',
    up: '전쟁이나 물가 걱정으로 사람들이 금을 찾을 때',
    down: '세상이 편안하거나, 은행 이자가 높을 때',
    news: '금값 시세',
    about: '금값|금 ?시세|국제 ?금|금 ?현물',
  ),
];

/// 뉴스 제목에 나온 어려운 말. 까닭이 되는 말을 앞에, 값이 움직였다는 말은 뒤에 둔다.
const newsWords = <(String match, String word, String easy)>[
  ('관세', '관세', '다른 나라 물건에 붙이는 세금이에요. 높아지면 외국에 파는 회사가 힘들어져요.'),
  ('금리', '금리', '돈을 빌리는 값이에요. 오르면 회사도 사람도 돈을 아껴 써요.'),
  ('환율', '환율', '우리 돈과 다른 나라 돈을 바꾸는 값이에요. 외국에 투자한 값도 같이 움직여요.'),
  ('물가', '물가', '물건들의 평균 값이에요. 너무 빨리 오르면 사람들이 덜 사요.'),
  ('인플레', '인플레이션', '물건 값이 계속 오르는 거예요.'),
  ('영업이익|실적|흑자|적자', '실적', '회사가 돈을 얼마나 벌었는지 적은 성적표예요.'),
  ('수주|주문', '수주', '“우리 것 만들어 주세요” 하고 주문을 받는 거예요. 많으면 앞으로 일할 게 많아요.'),
  ('수출', '수출', '우리 물건을 외국에 파는 거예요.'),
  ('신약|임상', '임상', '새 약이 안전하고 잘 듣는지 시험하는 거예요.'),
  ('유가|기름값', '유가', '기름 값이에요. 오르면 공장도 비행기도 돈이 더 들어요.'),
  ('외국인', '외국인 투자자', '우리나라 주식을 사고파는 다른 나라 사람들이에요.'),
  ('공급|품귀|부족', '공급', '물건이 시장에 나오는 양이에요. 모자라면 값이 올라요.'),
  ('인공지능|AI', 'AI', '스스로 배우는 컴퓨터예요. 반도체와 전기를 많이 써요.'),
  ('최고치|신고가|사상 최고', '신고가', '지금까지 중에 가장 비싼 값이에요.'),
  ('급락|폭락|하락|약세', '하락', '값이 내렸다는 말이에요.'),
  ('급등|상승|강세', '상승', '값이 올랐다는 말이에요.'),
];

/// 살 때 고르는 까닭. 나중에 팔 때 맞았는지 돌아본다.
const buyReasons = ['뉴스를 보고', '아는 회사가 있어서', '요즘 올라서', '내려서 싸 보여서', '오래 두려고', '그냥 궁금해서'];
