import 'package:drift/drift.dart';

// Heartcraft(하트) 표. 설계: docs/heart/DATA-DESIGN.md (heart-plan 브랜치)
//
// 기본 원칙 (2026-12-21 확정)
// - 할 일은 **기록만** 한다. 체크해도 하트가 생기지 않는다.
// - 하트는 부모가 **칭찬 카드(무엇을 잘했는지)와 함께**만 준다. 아이는 언제 받을지 모른다.
//   미리 정해진 보상은 스스로 하려는 마음을 깎고(Deci 1999), 예상 못 한 보상과
//   구체적인 칭찬 말은 그렇지 않다는 근거를 따른 것(docs/heart/EDU-REVIEW.md).
//
// 공통 규칙
// - 원장이 진실: 하트 잔액은 저장하지 않고 HeartLedger를 더해서 얻는다.
// - 고정 id: 같은 일은 어느 폰에서 해도 같은 id → 동기화 병합에서 한 줄로 합쳐진다.
// - 지우지 않고 표시: 모든 표에 updatedAt/deletedAt. 체크 해제 = deletedAt 기록.
// - 하트는 돈과 섞지 않는다(computeSummary에 들어가지 않는다).

/// 할 일 정의. 부모가 관리한다. 하트는 붙지 않는다(기록만).
class HeartTasks extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();

  /// 'basic'(기본) | 'effort'(노력) | 'challenge'(도전) | 'power'(여섯 가지 힘). 화면 묶음용.
  TextColumn get taskGroup => text()();

  /// 여섯 가지 힘 중 어디에 속하는지(1~6). 없으면 null.
  IntColumn get power => integer().nullable()();
  TextColumn get title => text()();

  /// "20:30" 같은 표시용 시각
  TextColumn get timeLabel => text().nullable()();

  /// 하는 요일. 비트 0=월 … 6=일. 기본 127 = 매일.
  IntColumn get weekdays => integer().withDefault(const Constant(127))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// 시작일. 8~10주 지나면 "졸업할까요?"를 묻는 기준.
  DateTimeColumn get startedAt => dateTime().withDefault(currentDateAndTime)();

  /// 졸업한 날. 이후로는 매일 목록에서 빠진다(크게 축하하고 새 도전을 넣는다).
  DateTimeColumn get graduatedAt => dateTime().nullable()();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 하루 묶음. id = hd_{childId}_{yyyyMMdd}
///
/// 그날의 할 일 목록을 [tasksSnapshot]에 복사해 둔다. 나중에 할 일을 바꿔도
/// 지난 기록(기록 격자, '이번 주 해낸 날 수')이 흔들리지 않게 하려는 것이다.
class HeartDays extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  DateTimeColumn get date => dateTime()();

  /// 아프거나 여행 가는 날. '해낸 날'에 세지 않고 회색으로도 표시하지 않는다.
  BoolColumn get rest => boolean().withDefault(const Constant(false))();

  /// JSON 배열: [{id, title, group}]
  TextColumn get tasksSnapshot => text().withDefault(const Constant('[]'))();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 할 일 하나의 체크. id = hc_{childId}_{yyyyMMdd}_{taskId}
class HeartChecks extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get taskId => text()();
  DateTimeColumn get checkedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get memo => text().nullable()();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 하트 원장. 받으면 +, 쓰면 −. id 규칙은 HeartService 참고.
@DataClassName('HeartLedgerEntry')
class HeartLedger extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  DateTimeColumn get date => dateTime()();

  /// 'earn' | 'spend' | 'fix'
  TextColumn get kind => text()();

  /// 'praise'(칭찬 카드와 함께 받은 하트) | 'wish'(소원에 씀) | 'ticket'(뽑기권을 삼) | 'fix'(부모 정정)
  TextColumn get source => text()();
  IntColumn get amount => integer()();

  /// 관련 행 id(할 일·소원 신청·칭찬 카드 등)
  TextColumn get refId => text().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 하트 가게의 소원. childId가 null이면 가족 공통.
@DataClassName('Wish')
class Wishes extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text().nullable()();
  TextColumn get title => text()();
  IntColumn get price => integer()();
  TextColumn get icon => text().withDefault(const Constant(''))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 소원 신청. 신청 당시 이름·가격을 남겨 소원을 나중에 고쳐도 내역이 그대로다.
class WishOrders extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  TextColumn get wishId => text()();
  TextColumn get titleAtOrder => text()();
  IntColumn get priceAtOrder => integer()();

  /// 'requested' | 'done'(들어줌) | 'cancelled'(아이가 취소) | 'rejected'(부모가 거절)
  /// 게임에서 나온 것(wishId가 spin_으로 시작): 'requested'(쿠폰함에 있음) → 'asked'(아이가 쓰고 싶다고 부탁)
  /// → 'done'. 할인권은 'coupon' → 'used'.
  /// 두 장을 합치면 쓴 두 장은 'merged'(새 쿠폰 id = cm_{uuid}).
  TextColumn get status => text().withDefault(const Constant('requested'))();
  DateTimeColumn get requestedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get decidedBy => text().nullable()();
  DateTimeColumn get decidedAt => dateTime().nullable()();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 칭찬 카드·자랑·할 일 제안·'봤어요' 도장.
class HeartNotes extends Table {
  TextColumn get id => text()();

  /// 누구에 대한 글인지
  TextColumn get childId => text()();

  /// 쓴 사람(아빠/엄마/아이 역할)
  TextColumn get author => text()();

  /// 'praise'(칭찬 카드) | 'brag'(자랑) | 'suggest'(할 일 제안) | 'thanks'(고마워)
  /// | 'did'(정해 둔 할 일 말고 그날 특별히 한 일. 이야기·스티커로 세지 않는다)
  /// | 'game'(한 게임) | 'direct'(직접 조종을 쓴 주)
  /// | 'week'(가족회의 발표. id = hw_{아이}_{월요일}) | 'chat'(AI와 나눈 영어 대화. id = hb_{아이}_{시각})
  /// | 'report'(AI가 정리한 한 주. WeekReport JSON. id = hr_{아이}_{월요일})
  /// | 'friends'(추가로 나올 동물 친구. 부모 설정. id = hf_{아이})
  /// | 'duel'(친구들 대결 난이도. 부모 설정. id = hu_{아이}, message = DuelLevel 이름)
  /// | 'dday'(기다리는 날. DDay 한 개. id = hy_{아이}_{key})
  /// | 'invest'(모의 투자에서 살 때 고른 까닭. id = iv_{거래 id})
  /// | 'map'(수학·과학 지도에서 배운 만큼. id = hm_{아이}_{과목})
  /// | 'seen'(부모의 '봤어요'. id = hs_{대상 id}, message = 답장 글, 없으면 빈 글)
  /// | 'comment'(이야기 댓글. StoryComment JSON) | 'like'(하트 누르기. id = hk_{대상}_{누가}, message = 대상 id)
  /// | 'face'(댓글 옆 엄마·아빠 얼굴. 작은 그림 base64. id = hv_{아이}_{누가})
  /// | 'ask'(아이가 물어본 소원) | 'idea'(앱에 바라는 점). 둘 다 Ask JSON, id = hq_{uuid}
  /// | 'keyask'(아이 폰의 자물쇠. id = ak_{아이}) | 'keymail'(그 자물쇠로 잠근 AI 인증키. id = ax_{아이}). KeyBox
  /// | 'weekback'(가족회의 부모 한마디. id = hwf_{아이}_{월요일}_{누가})
  /// | 'weekgift'(가족회의 주말 선물 목록 JSON. id = hwg_{아이}_{월요일})
  /// | 'sticker'(세트를 골라 연 스티커. id = hz_{아이}_{스티커}) | 'stickerbase'(그 전까지 모은 수. id = hzb_{아이})
  /// | 'photo'(붙인 사진 이름들. id = hj_{대상}. 그림은 PhotoStore)
  TextColumn get kind => text()();
  IntColumn get power => integer().nullable()();
  TextColumn get message => text()();
  DateTimeColumn get date => dateTime()();

  /// 사진은 Storage에 두고 키만 남긴다.
  TextColumn get photoKey => text().nullable()();

  /// 칭찬 카드에 하트를 같이 줬으면 그 원장 id
  TextColumn get ledgerId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 아이가 앱에서 직접 하는 활동. 정해진 하트가 없다(부모가 보고 칭찬 카드로).
@DataClassName('HeartActivity')
class HeartActivities extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();

  /// 'english'(영어 일기) | 'reading'(독서 기록) | 'mind'(마음 일기·감사) | 'made'(만든 것)
  TextColumn get type => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get title => text().nullable()();
  TextColumn get body => text().nullable()();
  TextColumn get photoKey => text().nullable()();
  TextColumn get aiHint => text().nullable()();
  TextColumn get parentReply => text().nullable()();
  TextColumn get repliedBy => text().nullable()();
  DateTimeColumn get repliedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 시즌: 지금 키우는 마음(여섯 가지 힘 중 하나)과 기간.
class HeartSeasons extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  IntColumn get power => integer()();
  TextColumn get title => text()();
  DateTimeColumn get startedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get endedAt => dateTime().nullable()();

  /// 부모에게 "바꿀까요?"를 마지막으로 물어본 날
  DateTimeColumn get askedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
