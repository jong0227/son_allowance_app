import 'package:drift/drift.dart';

// Heartcraft(하트) 표. 설계: docs/heart/DATA-DESIGN.md (heart-plan 브랜치)
//
// 공통 규칙
// - 원장이 진실: 하트 잔액은 저장하지 않고 HeartLedger를 더해서 얻는다.
// - 고정 id: 같은 일은 어느 폰에서 해도 같은 id → 동기화 병합에서 한 줄로 합쳐진다.
// - 지우지 않고 표시: 모든 표에 updatedAt/deletedAt. 체크 해제 = deletedAt 기록.
// - 하트는 돈과 섞지 않는다(computeSummary에 들어가지 않는다).

/// 할 일 정의. 부모가 관리한다.
class HeartTasks extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();

  /// 'basic'(기본) | 'effort'(노력) | 'challenge'(도전) | 'power'(여섯 가지 힘, 기록만)
  TextColumn get taskGroup => text()();

  /// 여섯 가지 힘 중 어디에 속하는지(1~6). 없으면 null.
  IntColumn get power => integer().nullable()();
  TextColumn get title => text()();

  /// "20:30" 같은 표시용 시각
  TextColumn get timeLabel => text().nullable()();

  /// 하는 요일. 비트 0=월 … 6=일. 기본 127 = 매일.
  IntColumn get weekdays => integer().withDefault(const Constant(127))();
  IntColumn get hearts => integer().withDefault(const Constant(0))();

  /// 'self'(스스로 체크로 끝) | 'parent'(부모 승인, 하루 지나면 자동 승인)
  TextColumn get verify => text().withDefault(const Constant('self'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// 시작일. 8~10주 지나면 "졸업할까요?"를 묻는 기준.
  DateTimeColumn get startedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get graduatedAt => dateTime().nullable()();

  /// 졸업 단계: 0=그대로, 1=하트 반, 2=기록만(하트 0)
  IntColumn get fadeStep => integer().withDefault(const Constant(0))();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 하루 묶음. id = hd_{childId}_{yyyyMMdd}
///
/// 그날의 할 일 목록을 [tasksSnapshot]에 복사해 둔다. 나중에 할 일을 바꿔도
/// 지난 기록과 하트가 흔들리지 않게 하려는 것이다.
class HeartDays extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  DateTimeColumn get date => dateTime()();

  /// 아프거나 여행 가는 날. 하트도 없고 '해낸 날'에도 세지 않는다.
  BoolColumn get rest => boolean().withDefault(const Constant(false))();

  /// JSON 배열: [{id, title, group, hearts, verify}]. hearts는 졸업 단계를 반영한 값.
  TextColumn get tasksSnapshot => text().withDefault(const Constant('[]'))();

  /// 아침 지급을 끝낸 시각. 이후 그날 체크는 잠긴다(정정은 fix 줄로만).
  DateTimeColumn get settledAt => dateTime().nullable()();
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

  /// 'done'(스스로 확인) | 'waiting'(부모 승인 대기) | 'approved' | 'rejected'
  TextColumn get status => text().withDefault(const Constant('done'))();
  TextColumn get decidedBy => text().nullable()();
  DateTimeColumn get decidedAt => dateTime().nullable()();
  BoolColumn get autoApproved => boolean().withDefault(const Constant(false))();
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

  /// basic | basicAll | effort | challenge | allDone | week | surprise | wish | fix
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

/// 칭찬 카드·자랑·고마워 한마디.
class HeartNotes extends Table {
  TextColumn get id => text()();

  /// 누구에 대한 글인지
  TextColumn get childId => text()();

  /// 쓴 사람(아빠/엄마/아이 역할)
  TextColumn get author => text()();

  /// 'praise'(칭찬 카드) | 'brag'(자랑) | 'thanks'(고마워)
  TextColumn get kind => text()();
  IntColumn get power => integer().nullable()();
  TextColumn get message => text()();
  DateTimeColumn get date => dateTime()();

  /// 사진은 Storage에 두고 키만 남긴다.
  TextColumn get photoKey => text().nullable()();

  /// 깜짝 하트를 같이 줬으면 그 원장 id
  TextColumn get ledgerId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 아이가 앱에서 직접 하는 활동. 정해진 하트가 없다(부모가 보고 깜짝 하트).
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
