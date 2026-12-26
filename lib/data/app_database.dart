import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../services/interest_calc.dart';
import 'heart_tables.dart';
import '../services/invest_calc.dart';

part 'app_database.g.dart';

/// 자녀 프로필. 지금은 아들 한 명만 쓰지만 다자녀 확장 가능하도록 별도 테이블로 분리.
/// drift의 자동 단수화는 "Children"(불규칙 복수형)을 "Child"로 바꾸지 못하므로 명시 지정.
@DataClassName('Child')
class Children extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get stockAccountLabel => text().nullable()();
  /// 프로필 사진 파일 경로 (기기 로컬. 동기화 시에는 전파하지 않음)
  TextColumn get avatarPath => text().nullable()();
  IntColumn get weeklyAllowanceDefault => integer().withDefault(const Constant(0))();
  IntColumn get payDayOfWeek => integer().withDefault(const Constant(1))(); // 1=Mon..7=Sun
  IntColumn get autoTransferThreshold => integer().withDefault(const Constant(100000))();
  // 조건부 절약 보너스 규칙 (예: 매주 목요일까지 1000원 이상 남아있으면 500원 추가)
  BoolColumn get bonusEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get bonusDayOfWeek => integer().withDefault(const Constant(4))(); // 4=목
  IntColumn get bonusThreshold => integer().withDefault(const Constant(1000))();
  IntColumn get bonusAmount => integer().withDefault(const Constant(500))();
  // 저축 이자 규칙 (잔액에 주기적으로 이자를 붙여 저축 장려)
  BoolColumn get interestEnabled => boolean().withDefault(const Constant(false))();
  RealColumn get interestPercent => real().withDefault(const Constant(1.0))(); // 회당 % (은행연동 안 쓸 때)
  IntColumn get interestPeriod => integer().withDefault(const Constant(0))(); // 0=주간,1=월간
  /// true면 이자율을 "실제 은행 예금금리 × 배수"로 계산한다(교육 목적: 진짜 금리와 연동).
  /// 은행 금리를 못 가져온 경우엔 interestPercent로 폴백.
  BoolColumn get interestUseBankRate => boolean().withDefault(const Constant(true))();
  /// 은행 예금금리의 몇 배를 줄지. 기본 1배(은행 정기예금과 동일한 현실적 이자율).
  RealColumn get interestMultiplier => real().withDefault(const Constant(1.0))();
  /// 경제왕 퀴즈 정답 1문제당 보상(원). 해설 보고 다시 맞히면 이 금액의 절반.
  IntColumn get quizReward => integer().withDefault(const Constant(10))();
  /// 모의 투자에 넣을 수 있는 저축 포인트 상한(총 저축의 %). 부모가 설정에서 조절.
  RealColumn get investLimitPercent => real().withDefault(const Constant(10.0))();
  /// 하트(Heartcraft)를 쓰는지. 둘째는 크면 켠다. (v18)
  BoolColumn get heartEnabled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 정기 용돈 지급 일정 (매주 자동 생성, 지급 여부 체크)
class AllowanceSchedules extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  DateTimeColumn get scheduledDate => dateTime()();
  IntColumn get amount => integer()();
  BoolColumn get isPaid => boolean().withDefault(const Constant(false))();
  DateTimeColumn get paidDate => dateTime().nullable()();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 수입(정기용돈/명절/생일/기타보너스) + 지출 통합 내역
class TransactionEntries extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get flow => text()(); // 'income' | 'expense'
  TextColumn get category => text()();
  IntColumn get amount => integer()();
  TextColumn get memo => text().nullable()();
  TextColumn get linkedScheduleId => text().nullable()();
  /// 특별 수입일 때 "누가 줬는지" (엄마/아빠/할머니 등). 정기용돈·지출에는 사용 안 함.
  TextColumn get giver => text().nullable()();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 주식계좌 이체 이력 (수동 기록형).
/// amount = 이 종목 매수에 들어간 금액(원). 종목 정보(ticker/회사명/수량)는 선택.
class StockTransfers extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  DateTimeColumn get date => dateTime()();
  IntColumn get amount => integer()();
  TextColumn get memo => text().nullable()();
  // 매수한 종목 정보(자녀 요청 기반 매수 시 채워짐)
  TextColumn get ticker => text().nullable()();
  TextColumn get companyName => text().nullable()();
  RealColumn get shares => real().nullable()();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 변경 이력 최소 보관 (누가 언제 무엇을 바꿨는지)
class ChangeLogs extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get editedBy => text()();
  DateTimeColumn get changedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get summary => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 저축 목표(위시리스트). 현재 잔액 대비 진행률로 표시.
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  TextColumn get title => text()();
  IntColumn get targetAmount => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get achievedAt => dateTime().nullable()();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 용돈 인상/변경 이력.
class AllowanceRates extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  IntColumn get amount => integer()();
  TextColumn get note => text().nullable()(); // 변경 사유 코멘트
  DateTimeColumn get changedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 자녀가 부모에게 보내는 요청. 자녀 모드에서 생성하고, 부모 모드에서 승인/거절한다.
/// - type='bonus': 절약 보너스 지급 요청 (amount = 보너스 금액)
/// - type='wishlist': 위시리스트(저축 목표) 등록 요청 (title=품목, amount=목표금액)
/// 승인 시 각각 보너스 수입 내역 / 저축 목표가 자동 생성된다.
class Requests extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  TextColumn get type => text()(); // 'bonus' | 'wishlist'
  TextColumn get title => text().nullable()();
  IntColumn get amount => integer().withDefault(const Constant(0))();
  TextColumn get memo => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending|approved|rejected
  TextColumn get createdBy => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get resolvedBy => text().nullable()();
  DateTimeColumn get resolvedAt => dateTime().nullable()();
  TextColumn get editedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 저축 티어(등급) 설정. kind='savings'(누적 저축액 기준, threshold=원) 또는
/// kind='weekly'(주간 저축률 기준, threshold=퍼센트 하한). 부모가 수정하고
/// 가족 동기화로 공유된다. 기본값은 앱 첫 실행 시 시드된다.
class Tiers extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()(); // 'savings' | 'weekly'
  IntColumn get sortOrder => integer()();
  IntColumn get threshold => integer()(); // savings: 원, weekly: %
  TextColumn get title => text()();
  TextColumn get icon => text()(); // 이모지
  TextColumn get reward => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 부모-자녀 약속. 지키면(enabled=true=ON) 저축 "연" 이자율을 bonusPercent 만큼 올려준다.
/// 약속 안 지킨 주엔 부모가 OFF(enabled=false)로 돌려 그만큼 낮은 이자를 적용한다.
/// 가족 동기화(부부 폰) 대상.
class Promises extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  TextColumn get title => text()(); // 약속 내용 (예: 매일 이 닦기)
  RealColumn get bonusPercent => real().withDefault(const Constant(0.3))(); // ON일 때 더할 "연" 이자율 %p
  BoolColumn get enabled => boolean().withDefault(const Constant(true))(); // true=지킴(ON)
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 약속에 달리는 댓글 + 상태변경 기록.
/// - kind='comment': 아이가 "이렇게 지키고 있어요" 남기거나 부모가 답글을 단다.
/// - kind='status' : 부모가 ON/OFF로 바꾼 기록(이유를 [text]에 적을 수 있음).
/// 누가 남겼는지는 [author]에 기기 주인(엄마/아빠/아들)을 저장한다. 가족 동기화 대상.
class PromiseComments extends Table {
  TextColumn get id => text()();
  TextColumn get promiseId => text()();
  TextColumn get childId => text()();
  TextColumn get author => text().withDefault(const Constant(''))(); // 엄마/아빠/아들
  TextColumn get kind => text().withDefault(const Constant('comment'))(); // comment|status
  // 컬럼명을 text로 두면 drift Table의 text() 빌더와 충돌하므로 message를 쓴다.
  TextColumn get message => text().nullable()();
  BoolColumn get statusEnabled => boolean().nullable()(); // kind='status'일 때 바뀐 값
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 경제 퀴즈 응답 기록. 주 1회(3문제) 풀이 이력과 지급한 보상을 남긴다.
/// 같은 문제를 다시 내지 않기 위한 "이미 푼 문제" 목록 역할도 한다. 가족 동기화 대상.
class QuizAttempts extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  TextColumn get questionId => text()();
  /// 그 주의 월요일(주차 식별용).
  DateTimeColumn get weekStart => dateTime()();
  /// 첫 시도에 맞췄는지 (true면 전액, 해설 보고 재시도로 맞추면 false)
  BoolColumn get firstTry => boolean().withDefault(const Constant(false))();
  BoolColumn get correct => boolean().withDefault(const Constant(false))();
  /// 마지막으로 고른 보기 번호(기록 화면에서 "내가 뭘 골랐는지" 보여주려고 저장).
  IntColumn get pickedIndex => integer().nullable()();
  IntColumn get reward => integer().withDefault(const Constant(0))(); // 지급한 원
  DateTimeColumn get answeredAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 모의 투자 보유/청산 기록. 실제 돈이 아니라 저축 포인트로 지수에 투자해본다.
/// 보유 중(soldAt == null)이면 원금이 잔액에서 잠기고, 팔면 원금이 돌아오면서
/// 손익만큼 '투자수익'/'투자손실' 내역이 생긴다.
/// 가족 동기화(부부 폰) 대상.
class Investments extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  TextColumn get indexKey => text()(); // kospi, nasdaq 등 안정적인 키
  TextColumn get label => text()(); // 코스피 등 표시명
  TextColumn get symbol => text()(); // ^KS11 등 야후 심볼
  IntColumn get amount => integer()(); // 투자한 원금(포인트)
  RealColumn get buyValue => real()(); // 매수 시점 지수값
  DateTimeColumn get buyAt => dateTime().withDefault(currentDateAndTime)();
  /// 판 시각. null이면 아직 보유 중.
  DateTimeColumn get soldAt => dateTime().nullable()();
  RealColumn get sellValue => real().nullable()(); // 매도 시점 지수값
  IntColumn get returned => integer().nullable()(); // 회수한 금액(원금+손익)
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 모의 투자 거래 원장. 매수·매도를 각각 한 행으로 남기고 보유는 계산해서 얻는다.
///
/// 예전 [Investments]는 매수 한 번이 한 행이고 그 덩어리를 통째로만 팔 수 있어서,
/// 같은 지수를 여러 번 사면 따로 표시되고 부분 매도가 불가능했다. 실제 증권 계좌처럼
/// 거래를 쌓고 보유를 집계하면 합산·평단가·부분매도가 자연스럽게 나온다.
/// 집계는 `services/invest_calc.dart`의 computeHoldings가 담당한다.
class InvestTrades extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text()();
  TextColumn get indexKey => text()(); // kospi, nasdaq 등 안정적인 키
  TextColumn get label => text()(); // 코스피 등 표시명
  TextColumn get symbol => text()(); // ^KS11 등 야후 심볼
  TextColumn get kind => text()(); // 'buy' | 'sell'
  IntColumn get shares => integer()(); // 주수(정수만)
  IntColumn get pricePerShare => integer()(); // 체결 1주 가격(원)
  IntColumn get fee => integer().withDefault(const Constant(0))(); // 수수료(원)
  /// 체결 당시 지수값. 계산엔 안 쓰고 기록·표시용.
  RealColumn get indexValue => real().withDefault(const Constant(0))();
  DateTimeColumn get tradedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 과거 정기용돈 일괄 내역을 주 단위로 복원했을 때 한 주의 지급 항목.
class PastAllowancePayment {
  final DateTime date;
  final int amount;
  const PastAllowancePayment(this.date, this.amount);
}

/// 저축 점수가 거래 하나로 얼마나 움직였는지(화면 설명용 한 줄).
class TierScoreStep {
  final DateTime date;
  final String category;
  final String? memo;
  final int amount;

  /// 수입이면 true, 지출이면 false
  final bool isIncome;

  /// 수입일 때 "선물 주머니"로 들어갔는지(점수 10%만 반영)
  final bool isGift;

  /// 지출일 때 각 주머니에서 빠져나간 금액(지출이 아니면 0)
  final int fromGift;
  final int fromRegular;

  /// 이 거래로 점수가 움직인 폭 / 움직인 뒤의 점수
  final int scoreDelta;
  final int scoreAfter;

  const TierScoreStep({
    required this.date,
    required this.category,
    required this.memo,
    required this.amount,
    required this.isIncome,
    required this.isGift,
    required this.fromGift,
    required this.fromRegular,
    required this.scoreDelta,
    required this.scoreAfter,
  });

  /// 지출이 두 주머니에 걸쳐 빠진 경우(선물이 모자라 용돈에서도 뺀 경우)
  bool get isSplitSpend => !isIncome && fromGift > 0 && fromRegular > 0;
}

/// 저축 점수 계산 과정 전체. 두 주머니에 남은 돈과 거래별 내역을 함께 담는다.
class TierScoreBreakdown {
  /// 최신 거래가 앞에 오도록 정렬됨
  final List<TierScoreStep> steps;

  /// 용돈 주머니에 남은 돈(점수에 100% 반영)
  final int regularPool;

  /// 선물 주머니에 남은 돈(점수에 10%만 반영)
  final int giftPool;

  final int tierScore;

  const TierScoreBreakdown({
    required this.steps,
    required this.regularPool,
    required this.giftPool,
    required this.tierScore,
  });

  /// 지금까지 점수가 가장 높았던 때. 등급 스티커는 이 값으로 연다
  /// (돈을 써서 점수가 내려가도 모은 스티커가 사라지지 않게).
  int get peakScore {
    if (steps.isEmpty) return tierScore;
    final start = steps.last.scoreAfter - steps.last.scoreDelta;
    return steps.fold(start, (a, s) => s.scoreAfter > a ? s.scoreAfter : a);
  }

  /// 선물 주머니가 점수에 보태는 몫
  int get giftScore => (giftPool * 0.1).round();
}

@DriftDatabase(
  tables: [
    Children,
    AllowanceSchedules,
    TransactionEntries,
    StockTransfers,
    ChangeLogs,
    Goals,
    AllowanceRates,
    Requests,
    Tiers,
    Promises,
    PromiseComments,
    QuizAttempts,
    Investments,
    InvestTrades,
    HeartTasks,
    HeartDays,
    HeartChecks,
    HeartLedger,
    Wishes,
    WishOrders,
    HeartNotes,
    HeartActivities,
    HeartSeasons,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  // 자녀별 ensureUpcomingSchedule 동시 실행 방지용.
  // (하단 탭이 IndexedStack이라 내역 탭도 앱 시작과 동시에 조용히 마운트되는데,
  // 거기서도 같은 함수를 호출한다. 홈 탭 쪽 트리거와 겹치면 두 호출이 서로의
  // 쓰기를 못 보고 각자 같은 주의 일정을 하나씩 더 만들어 중복이 생겼었다.)
  final Map<String, Future<void>> _scheduleSyncInFlight = {};

  @override
  int get schemaVersion => 18;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(transactionEntries, transactionEntries.giver);
          }
          if (from < 3) {
            await m.addColumn(children, children.avatarPath);
          }
          if (from < 4) {
            await m.addColumn(children, children.bonusEnabled);
            await m.addColumn(children, children.bonusDayOfWeek);
            await m.addColumn(children, children.bonusThreshold);
            await m.addColumn(children, children.bonusAmount);
          }
          if (from < 5) {
            await m.createTable(goals);
            await m.createTable(allowanceRates);
          }
          if (from < 6) {
            await m.addColumn(children, children.interestEnabled);
            await m.addColumn(children, children.interestPercent);
            await m.addColumn(children, children.interestPeriod);
          }
          if (from < 7) {
            await m.createTable(requests);
          }
          if (from < 8) {
            await m.addColumn(stockTransfers, stockTransfers.ticker);
            await m.addColumn(stockTransfers, stockTransfers.companyName);
            await m.addColumn(stockTransfers, stockTransfers.shares);
          }
          if (from < 9) {
            await m.addColumn(allowanceRates, allowanceRates.note);
          }
          if (from < 10) {
            await m.createTable(tiers);
          }
          if (from < 11) {
            await m.createTable(promises);
          }
          if (from < 12) {
            await m.addColumn(children, children.interestUseBankRate);
            await m.addColumn(children, children.interestMultiplier);
            // 이자를 매주 지급으로 전환(부모 요청). 주기는 설정에서 다시 바꿀 수 있다.
            await customStatement('UPDATE children SET interest_period = 0');
          }
          if (from < 13) {
            await m.createTable(promiseComments);
          }
          if (from < 14) {
            await m.createTable(quizAttempts);
          }
          if (from < 15) {
            await m.addColumn(children, children.quizReward);
            await m.addColumn(quizAttempts, quizAttempts.pickedIndex);
          }
          if (from < 16) {
            await m.createTable(investments);
            await m.addColumn(children, children.investLimitPercent);
          }
          if (from < 17) {
            await m.createTable(investTrades);
            await _migrateInvestmentsToTrades();
          }
          if (from < 18) {
            // 하트(Heartcraft). 새 표만 늘어나고 기존 데이터는 건드리지 않는다.
            await m.addColumn(children, children.heartEnabled);
            await m.createTable(heartTasks);
            await m.createTable(heartDays);
            await m.createTable(heartChecks);
            await m.createTable(heartLedger);
            await m.createTable(wishes);
            await m.createTable(wishOrders);
            await m.createTable(heartNotes);
            await m.createTable(heartActivities);
            await m.createTable(heartSeasons);
          }
        },
      );

  /// v17: 덩어리 포지션(Investments) → 주 단위 거래 원장(InvestTrades)으로 옮긴다.
  ///
  /// ⚠️ 돈이 늘거나 줄면 안 된다. 주수를 정수로 맞추느라 1주 가격이 딱 안 떨어지므로,
  /// 주수를 반올림한 뒤 **1주 가격을 역산**해서 총액이 원금과 정확히 같게 만든다.
  /// (평단가가 그때 지수와 미세하게 달라지는 건 허용 — 금액 보존이 우선)
  ///
  /// ⚠️ 거래 id를 원본 포지션 id에서 만들어낸다(랜덤 UUID 금지). 부모 두 기기가 각자
  /// 마이그레이션해도 같은 id가 나와야 동기화 때 한 건으로 합쳐진다. 랜덤이면 같은
  /// 거래가 두 벌로 쌓여 보유 주수가 두 배가 된다.
  ///
  /// 과거 거래에는 수수료를 소급 부과하지 않는다(fee = 0).
  Future<void> _migrateInvestmentsToTrades() async {
    final olds = await select(investments).get();
    for (final p in olds) {
      if (p.deletedAt != null) continue;

      final buyUnit = sharePriceOf(p.indexKey, p.buyValue);
      // 원금이 1주 값보다 작아도 0주가 되면 돈이 사라지므로 최소 1주로 둔다.
      var shares = buyUnit <= 0 ? 1 : (p.amount / buyUnit).round();
      if (shares < 1) shares = 1;
      // 총액이 원금과 같아지도록 1주 가격을 역산한다.
      final buyPrice = (p.amount / shares).round();

      await into(investTrades).insertOnConflictUpdate(
        InvestTradesCompanion.insert(
          id: 'mig_buy_${p.id}',
          childId: p.childId,
          indexKey: p.indexKey,
          label: p.label,
          symbol: p.symbol,
          kind: 'buy',
          shares: shares,
          pricePerShare: buyPrice,
          fee: const Value(0),
          indexValue: Value(p.buyValue),
          tradedAt: Value(p.buyAt),
          updatedAt: Value(p.updatedAt),
        ),
      );

      // 이미 판 포지션은 매도 기록까지 남겨 이력을 보존한다.
      if (p.soldAt != null) {
        final returned = p.returned ?? p.amount;
        final sellPrice = (returned / shares).round();
        await into(investTrades).insertOnConflictUpdate(
          InvestTradesCompanion.insert(
            id: 'mig_sell_${p.id}',
            childId: p.childId,
            indexKey: p.indexKey,
            label: p.label,
            symbol: p.symbol,
            kind: 'sell',
            shares: shares,
            pricePerShare: sellPrice,
            fee: const Value(0),
            indexValue: Value(p.sellValue ?? 0),
            tradedAt: Value(p.soldAt!),
            updatedAt: Value(p.updatedAt),
          ),
        );
      }
    }
  }

  /// 시스템 예약 카테고리 (사용자 편집 목록과 분리)
  static const kRegularAllowance = '정기용돈';
  static const kSavingsBonus = '절약보너스';
  static const kInterest = '이자';
  static const kQuizReward = '퀴즈보상';
  static const kInvestProfit = '투자수익';
  static const kInvestLoss = '투자손실';
  static const kInitialBalance = '이월잔액';
  /// 앱 사용 전 지출을 한 번에 뭉뚱그린 항목(과거 지출 일괄). 실제 잔액엔 반영되지만
  /// 카테고리가 없는 뭉치라 카테고리/월별/연간 통계에서는 제외한다.
  static const kPastExpense = '과거 지출';

  // ---------------- 시작 잔액(앱 사용 전부터 모은 용돈) ----------------
  /// 자녀당 1건만 존재하는 특수 수입 항목. 설정 화면에서만 생성/수정하며,
  /// 있으면 편집, 없으면 새로 만드는 방식이라 upsert 대신 조회 후 분기한다.
  Future<TransactionEntry?> findInitialBalance(String childId) => (select(transactionEntries)
        ..where((t) =>
            t.childId.equals(childId) &
            t.category.equals(kInitialBalance) &
            t.deletedAt.isNull()))
      .getSingleOrNull();

  /// 시작일부터 지난 지급일(오늘 이전)까지 받았을 정기용돈 총액을 추정한다.
  /// 기본용돈 변경 이력(AllowanceRates)을 반영해 각 주의 적용 금액을 계산.
  /// (변경 이력 이전 구간은 가장 오래된 기록 금액으로 근사)
  Future<int> estimatePastAllowance(Child child, DateTime startDate) async {
    final rates = await (select(allowanceRates)
          ..where((t) => t.childId.equals(child.id) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.changedAt)]))
        .get();
    int amountAt(DateTime d) {
      if (rates.isEmpty) return child.weeklyAllowanceDefault;
      if (d.isBefore(rates.first.changedAt)) return rates.first.amount;
      var a = rates.first.amount;
      for (final r in rates) {
        if (!r.changedAt.isAfter(d)) a = r.amount;
      }
      return a;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    var d = _nextOccurrence(child.payDayOfWeek, start);
    var total = 0;
    var guard = 0;
    // 오늘 이전의 지급일만(이번 주 예정은 일정 시스템이 따로 처리 → 중복 방지)
    while (d.isBefore(today) && guard < 2000) {
      total += amountAt(d);
      d = _nextOccurrence(child.payDayOfWeek, d.add(const Duration(days: 1)));
      guard++;
    }
    return total;
  }

  /// 과거 정기용돈 "일괄" 내역(하나의 큰 수입)을 주(週) 단위 지급 목록으로 복원한다.
  /// 실제 거래는 한 건으로 유지하되, 이력 화면에서 "언제 얼마씩 줬는지" 보여주기 위함.
  /// estimatePastAllowance와 같은 규칙(지급 요일 + 시점별 용돈액)으로 재구성하며,
  /// 합계가 lumpAmount와 정확히 맞도록 마지막 주를 보정한다.
  Future<List<PastAllowancePayment>> expandPastAllowancePayments(
      Child child, DateTime startDate, int lumpAmount) async {
    final rates = await (select(allowanceRates)
          ..where((t) => t.childId.equals(child.id) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.changedAt)]))
        .get();
    int amountAt(DateTime d) {
      if (rates.isEmpty) return child.weeklyAllowanceDefault;
      if (d.isBefore(rates.first.changedAt)) return rates.first.amount;
      var a = rates.first.amount;
      for (final r in rates) {
        if (!r.changedAt.isAfter(d)) a = r.amount;
      }
      return a;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    var d = _nextOccurrence(child.payDayOfWeek, start);
    final out = <PastAllowancePayment>[];
    var sum = 0;
    var guard = 0;
    while (d.isBefore(today) && guard < 2000 && sum < lumpAmount) {
      var amt = amountAt(d);
      if (sum + amt > lumpAmount) amt = lumpAmount - sum; // 마지막 조각 보정
      if (amt <= 0) break;
      out.add(PastAllowancePayment(d, amt));
      sum += amt;
      d = _nextOccurrence(child.payDayOfWeek, d.add(const Duration(days: 1)));
      guard++;
    }
    return out;
  }

  /// 시작 설정: 시작 날짜 + "지금까지 모은 돈(savedAmount)"만 넣으면,
  /// 그 기간 받은 정기용돈(추정)을 수입으로 넣고, 소비는 자동 계산해서 넣는다.
  ///   소비 = 받은 정기용돈 총액 - 모은 돈
  /// 결과적으로 이 설정만으로 현재 잔액이 정확히 "모은 돈"이 되도록 맞춘다.
  /// - 모은 돈이 받은 용돈보다 많으면(선물 등) 그 차액을 "이월잔액" 수입으로 보충.
  /// 기존 "시작 잔액(이월잔액)"이 있으면 삭제하고 대체한다.
  Future<void> applyPastAllowance(
      Child child, DateTime startDate, int savedAmount, String editedBy) async {
    final total = await estimatePastAllowance(child, startDate);
    final now = DateTime.now();
    final d = DateTime(startDate.year, startDate.month, startDate.day);
    final existingInit = await findInitialBalance(child.id);
    if (existingInit != null) await softDeleteTransaction(existingInit.id, editedBy);

    if (total > 0) {
      await upsertTransaction(TransactionEntriesCompanion.insert(
        id: const Uuid().v4(),
        childId: child.id,
        date: d,
        flow: 'income',
        category: kRegularAllowance,
        amount: total,
        memo: Value('과거 정기용돈 일괄 (${d.year}.${d.month}.${d.day}부터)'),
        editedBy: Value(editedBy),
        updatedAt: Value(now),
      ));
    }

    final diff = total - savedAmount; // 양수면 소비, 음수면 추가로 모은 돈
    if (diff > 0) {
      await upsertTransaction(TransactionEntriesCompanion.insert(
        id: const Uuid().v4(),
        childId: child.id,
        date: d,
        flow: 'expense',
        category: kPastExpense,
        amount: diff,
        memo: const Value('과거 지출 일괄(자동 계산)'),
        editedBy: Value(editedBy),
        updatedAt: Value(now),
      ));
    } else if (diff < 0) {
      await upsertTransaction(TransactionEntriesCompanion.insert(
        id: const Uuid().v4(),
        childId: child.id,
        date: d,
        flow: 'income',
        category: kInitialBalance,
        amount: -diff,
        memo: const Value('과거에 따로 모은 돈'),
        editedBy: Value(editedBy),
        updatedAt: Value(now),
      ));
    }
  }

  /// 예전 버전에서 '기타'로 들어갔던 "과거 지출 일괄"을 전용 카테고리로 옮긴다.
  /// (기타가 과대 계상되어 카테고리 통계가 무의미해지던 문제 정리)
  /// 이미 옮겨졌으면 아무것도 하지 않는다.
  Future<int> reclassifyPastExpense(String editedBy) async {
    final rows = await (select(transactionEntries)
          ..where((t) =>
              t.deletedAt.isNull() &
              t.flow.equals('expense') &
              t.category.equals('기타')))
        .get();
    var moved = 0;
    for (final t in rows) {
      if (!(t.memo ?? '').startsWith('과거 지출 일괄')) continue;
      await updateTransactionFields(
        t.id,
        date: t.date,
        amount: t.amount,
        category: kPastExpense,
        memo: t.memo,
        giver: t.giver,
        editedBy: editedBy,
      );
      moved++;
    }
    return moved;
  }

  /// 이자율을 현실적인 수준(은행 정기예금과 동일 = 배수 1)으로 1회 정규화한다.
  /// 예전엔 은행의 6배 + 약속 주당 +0.1%p라 연 15%를 훌쩍 넘어 아이 경제관념을
  /// 왜곡할 수 있었다. 이제 기본은 은행 그대로, 약속은 1개당 연 +0.3%p로 맞춘다.
  /// (부모가 나중에 설정에서 배수/보너스를 다시 조절할 수 있다)
  Future<void> normalizeInterestRates(String editedBy) async {
    final kids = await (select(children)..where((t) => t.deletedAt.isNull())).get();
    for (final c in kids) {
      await updateChildPartial(
        c.id,
        ChildrenCompanion(
          interestUseBankRate: const Value(true),
          interestMultiplier: const Value(1.0),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
    final proms = await (select(promises)..where((t) => t.deletedAt.isNull())).get();
    for (final p in proms) {
      await updatePromiseFields(p.id, bonusPercent: 0.3);
    }
  }

  // ---------------- Children ----------------
  Stream<List<Child>> watchChildren() =>
      (select(children)..where((t) => t.deletedAt.isNull())).watch();

  Future<void> upsertChild(ChildrenCompanion c) => into(children).insertOnConflictUpdate(c);

  /// 기존 자녀의 일부 컬럼만 갱신. upsert는 INSERT 경로에서 name(NOT NULL) 등이
  /// 없으면 실패하므로, 부분 갱신은 반드시 update().write()로 처리한다.
  Future<void> updateChildPartial(String id, ChildrenCompanion changes) =>
      (update(children)..where((t) => t.id.equals(id))).write(changes);

  Future<void> updateChildAvatar(String childId, String path) =>
      (update(children)..where((t) => t.id.equals(childId))).write(ChildrenCompanion(
        avatarPath: Value(path),
        updatedAt: Value(DateTime.now()),
      ));

  // ----- 동기화(Export/Import)용: 삭제된 것 포함 전체 조회 -----
  Future<List<Child>> allChildrenRaw() => select(children).get();
  Future<List<AllowanceSchedule>> allSchedulesRaw() => select(allowanceSchedules).get();
  Future<List<TransactionEntry>> allTransactionsRaw() => select(transactionEntries).get();
  Future<List<StockTransfer>> allStockTransfersRaw() => select(stockTransfers).get();

  /// 서로 다른 기기에서 각각 온보딩하면 같은 아이의 프로필이 2개(서로 다른 id) 생긴다.
  /// Import 후/앱 시작 시 이걸 호출해 그 빈 복제본을 정리한다.
  /// - 데이터가 가장 많은 프로필을 대표(primary)로 골라 반환
  /// - **이름이 같은** 프로필끼리만 비교해, 그중 대표가 아니면서 완전히 빈 것만 소프트 삭제
  /// - 이름이 다르면 다른 아이(둘째)로 보고 절대 지우지 않는다.
  ///   예전엔 이름을 안 보고 "거래 0건"이면 지워서, 아직 돈 기록이 없는 둘째가 동기화 때마다 사라졌다.
  /// - "빈" 기준: 거래·이체·목표·약속·퀴즈·모의투자·지급된 용돈·하트 기록이 하나도 없음
  ///
  /// [family]는 방금 연결한 가족이 이미 쓰던 아이들이다. 이 폰에서 만든 프로필보다 먼저 고르고
  /// 지우지 않는다(하트 기록은 나중에 따로 와서, 처음에는 빈 것처럼 보일 수 있다).
  Future<String?> reconcileToSingleChild(String editedBy, {Set<String> family = const {}}) async {
    final kids = await (select(children)..where((t) => t.deletedAt.isNull())).get();
    if (kids.isEmpty) return null;
    if (kids.length == 1) return kids.first.id;

    final scores = <String, int>{};
    for (final k in kids) {
      scores[k.id] = await childDataCount(k.id);
    }

    bool better(Child a, Child b) {
      final fa = family.contains(a.id), fb = family.contains(b.id);
      return fa == fb ? scores[a.id]! > scores[b.id]! : fa;
    }

    final primary = kids.reduce((best, k) => better(k, best) ? k : best).id;

    // 이름별로 묶어서, 묶음마다 데이터가 가장 많은 하나를 남기고 빈 복제본만 정리
    final groups = <String, List<Child>>{};
    for (final k in kids) {
      groups.putIfAbsent(k.name.trim(), () => []).add(k);
    }
    final now = DateTime.now();
    for (final group in groups.values) {
      if (group.length < 2) continue;
      final keep = group.reduce((best, k) => better(k, best) ? k : best);
      for (final k in group) {
        if (k.id == keep.id || k.id == primary || family.contains(k.id)) continue;
        if (scores[k.id] == 0) {
          await (update(children)..where((t) => t.id.equals(k.id))).write(
            ChildrenCompanion(deletedAt: Value(now), updatedAt: Value(now)),
          );
        }
      }
    }
    return primary;
  }

  /// 잘못 생긴 프로필을 치운다. 줄은 남기고 숨기기만 하며, 가족의 다른 폰에서도 사라진다.
  /// 하나 남은 아이는 치우지 않는다.
  Future<bool> hideChild(String id) => transaction(() async {
    final kids = await (select(children)..where((t) => t.deletedAt.isNull())).get();
    if (kids.length < 2 || kids.every((k) => k.id != id)) return false;
    final now = DateTime.now();
    await updateChildPartial(id, ChildrenCompanion(deletedAt: Value(now), updatedAt: Value(now)));
    return true;
  });

  /// 아이에게 딸린 "진짜 기록" 수. 0이면 온보딩 잔여물(빈 프로필)로 본다.
  /// 아직 지급 안 된 용돈 일정과 저절로 들어간 기본 할 일(고친 시각이 2020년)은
  /// 앱이 만드는 것이라 세지 않는다.
  Future<int> childDataCount(String cid) async {
    Future<int> count<T extends HasResultSet, R>(
        ResultSetImplementation<T, R> table, Expression<bool> where) async {
      final c = countAll();
      final q = selectOnly(table)
        ..addColumns([c])
        ..where(where);
      return (await q.getSingle()).read(c) ?? 0;
    }

    return await count(transactionEntries,
            transactionEntries.childId.equals(cid) & transactionEntries.deletedAt.isNull()) +
        await count(stockTransfers,
            stockTransfers.childId.equals(cid) & stockTransfers.deletedAt.isNull()) +
        await count(goals, goals.childId.equals(cid) & goals.deletedAt.isNull()) +
        await count(promises, promises.childId.equals(cid) & promises.deletedAt.isNull()) +
        await count(
            quizAttempts, quizAttempts.childId.equals(cid) & quizAttempts.deletedAt.isNull()) +
        await count(
            investTrades, investTrades.childId.equals(cid) & investTrades.deletedAt.isNull()) +
        await count(
            allowanceSchedules,
            allowanceSchedules.childId.equals(cid) &
                allowanceSchedules.deletedAt.isNull() &
                allowanceSchedules.isPaid.equals(true)) +
        // 하트만 쓰는 아이(돈 기록이 없는 둘째)도 빈 프로필이 아니다.
        await count(
            heartTasks,
            heartTasks.childId.equals(cid) &
                heartTasks.deletedAt.isNull() &
                heartTasks.updatedAt.isBiggerThanValue(DateTime(2021))) +
        await count(heartNotes, heartNotes.childId.equals(cid) & heartNotes.deletedAt.isNull()) +
        await count(
            heartLedger, heartLedger.childId.equals(cid) & heartLedger.deletedAt.isNull()) +
        await count(heartActivities,
            heartActivities.childId.equals(cid) & heartActivities.deletedAt.isNull());
  }

  /// 프로필이 지워지지 않고 살아 있는지.
  Future<bool> isChildAlive(String id) async =>
      (await (select(children)..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull()) !=
      null;

  // ---------------- Allowance schedules ----------------
  /// 정기용돈 일정 id = 자녀 + 지급일. 엄마·아빠·아이 폰이 동기화 전에 각자 같은 날
  /// 일정을 만들어도 같은 id라 합치면 한 줄이 된다(무작위 id면 카드가 두 장 떴다).
  static String scheduleIdFor(String childId, DateTime date) =>
      'as_${childId}_${date.year}${date.month.toString().padLeft(2, '0')}'
      '${date.day.toString().padLeft(2, '0')}';

  /// 가족 동기화로 원격 데이터를 합친 직후 호출. 예전 버전 폰이 만든 같은 날 중복 일정을
  /// 바로 정리한다(전에는 앱을 다시 켜거나 지급을 눌러야 정리돼서 그 사이 카드가 두 장 보였다).
  Future<void> tidySchedulesAfterSync(String editedBy) async {
    for (final c in await allChildrenRaw()) {
      if (c.deletedAt != null) continue;
      await ensureUpcomingSchedule(c, editedBy);
    }
  }

  /// 같은 날 일정이 여러 줄이면 어느 것을 남길지. 지급된 것 우선, 그다음 id 순.
  /// 화면 표시([onePerDay])와 정리(ensureUpcomingSchedule)가 같은 규칙을 써야
  /// 화면에서 누른 카드가 정리 뒤에도 살아남는다.
  static int _keepOrder(AllowanceSchedule a, AllowanceSchedule b) {
    if (a.isPaid != b.isPaid) return a.isPaid ? -1 : 1;
    return a.id.compareTo(b.id);
  }

  /// 같은 날짜 일정은 한 줄만 남긴다(원래 순서 유지). 정리가 돌기 전이라도
  /// 카드가 두 장 뜨지 않게 하는 화면용 안전장치.
  static List<AllowanceSchedule> onePerDay(List<AllowanceSchedule> rows) {
    final keep = <DateTime, AllowanceSchedule>{};
    for (final s in rows) {
      final day = DateTime(s.scheduledDate.year, s.scheduledDate.month, s.scheduledDate.day);
      final cur = keep[day];
      if (cur == null || _keepOrder(s, cur) < 0) keep[day] = s;
    }
    final kept = keep.values.toSet();
    return rows.where(kept.contains).toList();
  }

  Stream<List<AllowanceSchedule>> watchSchedules(String childId) => (select(allowanceSchedules)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.scheduledDate)]))
      .watch()
      .map(onePerDay);

  Future<void> upsertSchedule(AllowanceSchedulesCompanion s) =>
      into(allowanceSchedules).insertOnConflictUpdate(s);

  /// 과거 날짜의 정기용돈을 소급 지급한다.
  /// 자동 백필은 "마지막 지급일 이후"만 채우므로, 지급 기록이 전혀 없거나 앱을
  /// 늦게 시작한 경우 그 이전 주는 나타나지 않는다. 이 메서드로 부모가 특정 과거
  /// 지급일을 직접 지정해 지급 처리할 수 있다.
  /// - 해당 날짜(±0일)에 이미 일정이 있으면 그것을 지급 처리(중복 방지)
  /// - 없으면 지급 완료 상태의 일정 + 그 날짜로 기록된 정기용돈 수입 내역을 생성
  Future<void> addPastAllowance(
      Child child, DateTime date, int amount, String editedBy) async {
    final now = DateTime.now();
    final d = DateTime(date.year, date.month, date.day);

    // 같은 날짜의 기존 일정이 있으면 재활용
    final existing = await (select(allowanceSchedules)
          ..where((t) => t.childId.equals(child.id) & t.deletedAt.isNull()))
        .get();
    AllowanceSchedule? sameDay;
    for (final s in existing) {
      final sd = DateTime(s.scheduledDate.year, s.scheduledDate.month, s.scheduledDate.day);
      if (sd == d) {
        sameDay = s;
        break;
      }
    }

    // 두 폰에서 같은 날짜를 소급 지급해도 합치면 한 줄이 되도록 고정 id를 쓴다.
    final fixedId = scheduleIdFor(child.id, d);
    final fixedTaken = (await (select(allowanceSchedules)..where((t) => t.id.equals(fixedId)))
            .getSingleOrNull()) !=
        null;
    final scheduleId = sameDay?.id ?? (fixedTaken ? const Uuid().v4() : fixedId);
    if (sameDay == null) {
      await upsertSchedule(AllowanceSchedulesCompanion.insert(
        id: scheduleId,
        childId: child.id,
        scheduledDate: d,
        amount: amount,
        isPaid: const Value(true),
        paidDate: Value(now),
        editedBy: Value(editedBy),
        updatedAt: Value(now),
      ));
    } else {
      await (update(allowanceSchedules)..where((t) => t.id.equals(scheduleId))).write(
        AllowanceSchedulesCompanion(
          amount: Value(amount),
          isPaid: const Value(true),
          paidDate: Value(now),
          editedBy: Value(editedBy),
          updatedAt: Value(now),
        ),
      );
    }
    // 연결된 정기용돈 수입 내역이 없으면 과거 날짜로 생성
    final linked = await findTransactionByScheduleId(scheduleId);
    if (linked == null) {
      await upsertTransaction(TransactionEntriesCompanion.insert(
        // markSchedulePaid와 같은 규칙: 일정 id로 고정해 두 폰이 각자 만들어도 한 건.
        id: 'sch_$scheduleId',
        childId: child.id,
        date: d,
        flow: 'income',
        category: kRegularAllowance,
        amount: amount,
        memo: Value('${d.month}/${d.day} 정기용돈 (소급 지급)'),
        linkedScheduleId: Value(scheduleId),
        editedBy: Value(editedBy),
        deletedAt: const Value(null),
        updatedAt: Value(now),
      ));
    }
  }

  /// 용돈 "지급" 처리. 부분 컬럼만 갱신하므로 upsert가 아니라 update로 처리한다.
  /// (upsert에 일부 컬럼만 넘기면 NOT NULL 제약으로 실패 → 예전에 지급 버튼이 무반응이던 버그)
  /// 지급과 동시에 연결된 수입 내역을 자동 생성하고, 다음 주 예정 일정을 만든다.
  /// 밀린 주(예정일이 오늘 이전)를 늦게 지급하면 내역 메모에 원래 예정일을 남긴다.
  Future<void> markSchedulePaid(AllowanceSchedule s, String editedBy, Child child) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sched = DateTime(s.scheduledDate.year, s.scheduledDate.month, s.scheduledDate.day);
    await (update(allowanceSchedules)..where((t) => t.id.equals(s.id))).write(
      AllowanceSchedulesCompanion(
        isPaid: const Value(true),
        paidDate: Value(now),
        editedBy: Value(editedBy),
        updatedAt: Value(now),
      ),
    );
    // 이중 입력 방지: 연결된 거래가 없을 때만 생성
    final existing = await findTransactionByScheduleId(s.id);
    if (existing == null) {
      final late = sched.isBefore(today);
      await upsertTransaction(TransactionEntriesCompanion.insert(
        // 일정 id로 고정한다. 무작위 id면 엄마·아빠가 각자 폰에서 같은 주 용돈을
        // 동기화 전에 "지급"했을 때 내역이 두 개 생겨 용돈이 두 번 들어갔다.
        id: 'sch_${s.id}',
        childId: s.childId,
        date: now,
        flow: 'income',
        category: '정기용돈',
        amount: s.amount,
        memo: late ? Value('${sched.month}/${sched.day} 밀린 용돈') : const Value.absent(),
        linkedScheduleId: Value(s.id),
        editedBy: Value(editedBy),
        // 지급 취소(소프트 삭제) 뒤 다시 지급하면 같은 id 행을 덮어쓰므로,
        // 삭제 표시를 명시적으로 지워야 다시 살아난다.
        deletedAt: const Value(null),
        updatedAt: Value(now),
      ));
    }
    // 지급했으니 다음 예정 일정을 즉시 확보
    await ensureUpcomingSchedule(child, editedBy);
  }

  /// 밀린 용돈 "건너뛰기": 그 주는 안 주기로 하고 목록에서 제거(소프트 삭제).
  /// 소프트 삭제된 일정은 백필 시 다시 생성되지 않으므로 영구히 건너뛴 것으로 남는다.
  /// 같은 날 중복 일정(동기화 산물)이 있으면 함께 지운다. 화면엔 한 장만 보이므로
  /// 그것만 지우면 숨어 있던 다른 한 줄이 다시 카드로 떴다.
  Future<void> skipSchedule(AllowanceSchedule s, String editedBy) async {
    final now = DateTime.now();
    final day = DateTime(s.scheduledDate.year, s.scheduledDate.month, s.scheduledDate.day);
    final rows = await (select(allowanceSchedules)
          ..where((t) => t.childId.equals(s.childId) & t.deletedAt.isNull()))
        .get();
    for (final r in rows) {
      final d = DateTime(r.scheduledDate.year, r.scheduledDate.month, r.scheduledDate.day);
      if (r.id != s.id && (d != day || r.isPaid)) continue;
      await (update(allowanceSchedules)..where((t) => t.id.equals(r.id))).write(
        AllowanceSchedulesCompanion(
          deletedAt: Value(now),
          editedBy: Value(editedBy),
          updatedAt: Value(now),
        ),
      );
    }
  }

  /// 정기 용돈 일정 유지 규칙 (v1.4 개편: "밀린 용돈" 지원).
  /// 예전에는 미지급 일정을 1개만 유지하며 날짜가 지나면 다음 지급일로 밀어버려서
  /// 못 준 주가 기록 없이 사라졌다. 이제는:
  /// 1. 같은 날짜에 일정이 2개 이상이면 하나만 남긴다 (부부 동기화로 양쪽 기기가
  ///    각자 자동 생성한 중복 정리. 지급된 것 우선 보존, 이중 수입 내역도 정리).
  /// 2. 지급요일이 바뀌면 "오늘 이후" 미지급 일정만 새 요일로 옮긴다.
  ///    지난 미지급(밀린 용돈)은 역사적 사실이므로 그대로 둔다.
  /// 3. 마지막 지급 완료일 이후 ~ 다음 지급일까지 매주 지급일마다 일정을 백필한다.
  ///    → 못 준 주는 "밀린 용돈"으로 화면에 남고, 나중에 지급하거나 건너뛸 수 있다.
  ///    건너뛴(소프트 삭제) 날짜는 다시 만들지 않는다. 백필은 최근 12건까지만.
  ///    새 일정 id는 [scheduleIdFor](자녀+날짜)로 고정해 폰마다 따로 만들어도 한 줄로 합쳐진다.
  Future<void> ensureUpcomingSchedule(Child child, String editedBy) {
    // 동시 호출이 서로의 쓰기를 못 보고 같은 주 일정을 중복 생성하는 것을 막는다.
    // 진행 중인 게 있으면 그 뒤에 "이어서" 실행한다(그냥 진행 중인 future를 돌려주면
    // markSchedulePaid처럼 방금 바뀐 데이터 기준으로 꼭 다시 계산해야 하는 호출이
    // 통째로 무시된다). 순차 실행이라 뒤에 오는 호출은 앞의 결과를 보고 시작한다.
    final prev = _scheduleSyncInFlight[child.id];
    Future<void> run() => _ensureUpcomingScheduleImpl(child, editedBy);
    final chained = prev == null
        ? run()
        : prev.then((_) => run(), onError: (_, __) => run());
    late final Future<void> tracked;
    tracked = chained.whenComplete(() {
      // 내 뒤에 또 붙은 호출이 없을 때만 정리(더 최신 체인을 지우지 않도록).
      if (identical(_scheduleSyncInFlight[child.id], tracked)) {
        _scheduleSyncInFlight.remove(child.id);
      }
    });
    _scheduleSyncInFlight[child.id] = tracked;
    return tracked;
  }

  Future<void> _ensureUpcomingScheduleImpl(Child child, String editedBy) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

    // 소프트 삭제 포함 전체 (건너뛴 날짜에 재생성하지 않기 위해 필요)
    final allRows = await (select(allowanceSchedules)
          ..where((t) => t.childId.equals(child.id)))
        .get();
    var alive = allRows.where((s) => s.deletedAt == null).toList();

    // ---- 1) 같은 날짜 중복 정리 (동기화 산물) ----
    final byDay = <DateTime, List<AllowanceSchedule>>{};
    for (final s in alive) {
      byDay.putIfAbsent(dateOnly(s.scheduledDate), () => []).add(s);
    }
    final removedIds = <String>{};
    for (final entry in byDay.entries) {
      if (entry.value.length <= 1) continue;
      // 지급된 것 우선, 그다음 id 순으로 대표 1개만 남긴다(화면 표시와 같은 규칙)
      final list = entry.value..sort(_keepOrder);
      final keep = list.first;
      for (final dup in list.skip(1)) {
        removedIds.add(dup.id);
        await (update(allowanceSchedules)..where((t) => t.id.equals(dup.id))).write(
          AllowanceSchedulesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
        // 둘 다 지급됐던 중복이면 수입 내역도 이중 계상되므로 중복분 내역을 정리
        if (keep.isPaid && dup.isPaid) {
          final linked = await findTransactionByScheduleId(dup.id);
          if (linked != null) await softDeleteTransaction(linked.id, editedBy);
        }
      }
    }
    alive = alive.where((s) => !removedIds.contains(s.id)).toList();

    final nextUpcoming = _nextOccurrence(child.payDayOfWeek, today);

    // ---- 1.5) 너무 먼 미래(다음 지급일 이후)의 미지급 일정 정리 ----
    // 규칙상 미래 예정은 nextUpcoming 1개까지만 유지. 예전 로직이 만든
    // 다다음주 등 잉여 미래 일정을 제거해 표시 기준을 명확히 한다.
    for (final s in alive.where(
        (s) => !s.isPaid && dateOnly(s.scheduledDate).isAfter(nextUpcoming))) {
      removedIds.add(s.id);
      await (update(allowanceSchedules)..where((t) => t.id.equals(s.id))).write(
        AllowanceSchedulesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    }
    alive = alive.where((s) => !removedIds.contains(s.id)).toList();

    // ---- 2) 지급요일 변경: 오늘 이후 미지급 일정만 새 요일로 이동 ----
    final hasAtNext = alive.any((s) => dateOnly(s.scheduledDate) == nextUpcoming);
    for (final s in alive.where((s) =>
        !s.isPaid &&
        !dateOnly(s.scheduledDate).isBefore(today) &&
        s.scheduledDate.weekday != child.payDayOfWeek)) {
      if (hasAtNext) {
        // 새 지급일에 이미 일정이 있으면 중복 방지 위해 이 일정은 제거
        await (update(allowanceSchedules)..where((t) => t.id.equals(s.id))).write(
          AllowanceSchedulesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
      } else {
        await (update(allowanceSchedules)..where((t) => t.id.equals(s.id))).write(
          AllowanceSchedulesCompanion(
            scheduledDate: Value(nextUpcoming),
            editedBy: Value(editedBy),
            updatedAt: Value(now),
          ),
        );
      }
    }
    // 이동 반영 후 최신 상태로 다시 조회
    final refreshed = await (select(allowanceSchedules)
          ..where((t) => t.childId.equals(child.id)))
        .get();

    // (v1.24.4~v1.32의 2.5단계 "자가 치유"는 v1.33에서 뺐다. 같은 날 삭제된 일정이
    // 2개 이상이면 동시 실행 경합의 잔재로 보고 하나를 되살렸는데, 두 폰이 쓰면서 생긴
    // 중복을 정리한 뒤 부모가 그 주를 건너뛰어도 삭제 행이 2개가 되어 건너뛰기가
    // 되돌려졌다. 경합 자체는 v1.24.4에서 막혔고, 그 시절 잔재는 이후 지급으로
    // "마지막 지급일 이후" 조건 밖이라 더는 되살릴 대상도 없다.)
    DateTime? lastPaid;
    for (final s in refreshed.where((s) => s.isPaid && s.deletedAt == null)) {
      final d = dateOnly(s.scheduledDate);
      if (lastPaid == null || d.isAfter(lastPaid)) lastPaid = d;
    }

    // ---- 3) 백필: 마지막 지급 완료일 다음부터 다음 지급일까지 ----
    // 건너뛴(삭제된) 것 포함, 이미 일정이 있는 "주"에는 만들지 않는다.
    // 지급요일이 바뀌었어도 ±3일 안에 일정이 있으면 같은 주기의 용돈으로 간주
    // (지급일 간격이 7일이라 ±3일 창은 이웃 후보와 겹치지 않는다).
    final existingDates = refreshed.map((s) => dateOnly(s.scheduledDate)).toList();
    bool weekOccupied(DateTime d) =>
        existingDates.any((e) => (e.difference(d).inDays).abs() <= 3);

    // 규칙(명확화): 미래 예정 일정은 "오늘 이후 첫 지급일(nextUpcoming)" 딱 1개까지만
    // 만든다. 다다음주 등 그 이상 미래는 만들지 않는다(예: 이번 주를 미리 지급해도
    // 다음 주 예정을 미리 만들지 않음 — 지급일이 지나면 자연히 생성됨).
    // 과거(밀린) 지급일은 마지막 지급일 다음부터 오늘까지 전부 채운다.
    final horizon = nextUpcoming;
    var candidates = <DateTime>[];
    var d = lastPaid == null
        ? nextUpcoming
        : _nextOccurrence(child.payDayOfWeek, lastPaid.add(const Duration(days: 1)));
    while (!d.isAfter(horizon)) {
      candidates.add(d);
      d = _nextOccurrence(child.payDayOfWeek, d.add(const Duration(days: 1)));
    }
    // 오래 방치했을 때 수십 개가 쏟아지지 않게 최근 12건으로 제한
    if (candidates.length > 12) {
      candidates = candidates.sublist(candidates.length - 12);
    }
    final usedIds = refreshed.map((s) => s.id).toSet();
    for (final date in candidates) {
      if (weekOccupied(date)) continue;
      // 고정 id가 이미 쓰였으면(그 날짜로 만들었다가 지급요일 변경으로 옮겨진 일정)
      // 덮어쓰지 않도록 그때만 무작위 id를 쓴다.
      final fixedId = scheduleIdFor(child.id, date);
      await upsertSchedule(AllowanceSchedulesCompanion.insert(
        id: usedIds.contains(fixedId) ? const Uuid().v4() : fixedId,
        childId: child.id,
        scheduledDate: date,
        amount: child.weeklyAllowanceDefault,
        editedBy: Value(editedBy),
        updatedAt: Value(now),
      ));
    }
  }

  /// 지급 예정 금액 수정 (부분 갱신)
  Future<void> updateScheduleAmount(String id, int amount, String editedBy) =>
      (update(allowanceSchedules)..where((t) => t.id.equals(id))).write(
        AllowanceSchedulesCompanion(
          amount: Value(amount),
          editedBy: Value(editedBy),
          updatedAt: Value(DateTime.now()),
        ),
      );

  DateTime _nextOccurrence(int isoWeekday, DateTime from) {
    var d = from;
    while (d.weekday != isoWeekday) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  // ---------------- Transactions (income/expense) ----------------
  Stream<List<TransactionEntry>> watchTransactions(String childId) => (select(transactionEntries)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Future<void> upsertTransaction(TransactionEntriesCompanion t) =>
      into(transactionEntries).insertOnConflictUpdate(t);

  /// 일정에 연결된 정기용돈 내역. 여러 개면 가장 먼저 만든 것.
  ///
  /// 예전 버전에서 두 폰이 같은 일정을 동시에 지급하면 연결 내역이 두 개 생길 수 있었다.
  /// 그 상태에서 getSingleOrNull은 예외를 던져 지급 취소·내역 삭제·일정 정리가 전부
  /// 멈췄다. 이미 그런 데이터가 있어도 죽지 않도록 하나만 집는다.
  Future<TransactionEntry?> findTransactionByScheduleId(String scheduleId) =>
      (select(transactionEntries)
            ..where((t) => t.linkedScheduleId.equals(scheduleId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.updatedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> softDeleteTransaction(String id, String editedBy) => (update(transactionEntries)
        ..where((t) => t.id.equals(id)))
      .write(TransactionEntriesCompanion(
    deletedAt: Value(DateTime.now()),
    editedBy: Value(editedBy),
    updatedAt: Value(DateTime.now()),
  ));

  /// 내역 삭제. 만약 정기용돈 지급으로 자동 생성된 내역이면, 연결된 일정의 지급을
  /// 함께 취소한다("정기용돈 내역 삭제 = 지급 취소"). 그리고 예정 일정을 재정리한다.
  Future<void> deleteTransaction(TransactionEntry t, String editedBy, Child child) async {
    await softDeleteTransaction(t.id, editedBy);
    if (t.linkedScheduleId != null) {
      await _setSchedulePaid(t.linkedScheduleId!, false, editedBy);
      await ensureUpcomingSchedule(child, editedBy);
    }
  }

  /// 내역 항목 수정 (날짜/금액/카테고리/메모/받은사람 부분 갱신)
  Future<void> updateTransactionFields(
    String id, {
    required DateTime date,
    required int amount,
    required String category,
    String? memo,
    String? giver,
    required String editedBy,
  }) =>
      (update(transactionEntries)..where((t) => t.id.equals(id))).write(
        TransactionEntriesCompanion(
          date: Value(date),
          amount: Value(amount),
          category: Value(category),
          memo: Value(memo),
          giver: Value(giver),
          editedBy: Value(editedBy),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> _setSchedulePaid(String scheduleId, bool paid, String editedBy) =>
      (update(allowanceSchedules)..where((t) => t.id.equals(scheduleId))).write(
        AllowanceSchedulesCompanion(
          isPaid: Value(paid),
          paidDate: Value(paid ? DateTime.now() : null),
          editedBy: Value(editedBy),
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// 지급 취소: 일정을 미지급으로 되돌리고 연결된 정기용돈 내역을 삭제한 뒤 예정 일정을 재정리.
  Future<void> markScheduleUnpaid(AllowanceSchedule s, String editedBy, Child child) async {
    await _setSchedulePaid(s.id, false, editedBy);
    final linked = await findTransactionByScheduleId(s.id);
    if (linked != null) {
      await softDeleteTransaction(linked.id, editedBy);
    }
    await ensureUpcomingSchedule(child, editedBy);
  }

  /// 조건부 절약 보너스 지급 (원버튼). 이번 주에 이미 받았으면 중복 지급하지 않는다.
  Future<bool> giveSavingsBonus(Child child, String editedBy) async {
    final now = DateTime.now();
    if (await bonusGivenThisWeek(child.id)) return false;
    await _writeWeeklyBonusTx(child.id, child.bonusAmount, '절약 목표 달성 보너스', editedBy, now);
    return true;
  }

  /// 이번 주 절약 보너스 내역. id를 "자녀 + 그 주 월요일"로 고정한다.
  ///
  /// 보너스는 한 주에 한 번이 규칙인데, "이번 주에 이미 줬나"는 각 폰의 로컬 기록만 본다.
  /// 무작위 id면 엄마·아빠가 동기화 전에 각자 주거나, 한쪽은 홈 카드로 주고 다른 쪽은
  /// 아이 요청을 승인하면 보너스가 두 번 나갔다. 같은 id면 동기화 때 한 건으로 합쳐진다.
  Future<void> _writeWeeklyBonusTx(
      String childId, int amount, String memo, String editedBy, DateTime now) {
    final weekStart =
        DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final ymd = '${weekStart.year}${weekStart.month.toString().padLeft(2, '0')}'
        '${weekStart.day.toString().padLeft(2, '0')}';
    return upsertTransaction(TransactionEntriesCompanion.insert(
      id: 'bonus_${childId}_$ymd',
      childId: childId,
      date: now,
      flow: 'income',
      category: kSavingsBonus,
      amount: amount,
      memo: Value(memo),
      editedBy: Value(editedBy),
      // 이번 주 보너스를 지웠다가 다시 주면 같은 행을 덮어쓰므로 삭제 표시를 지운다.
      deletedAt: const Value(null),
      updatedAt: Value(now),
    ));
  }

  Future<bool> bonusGivenThisWeek(String childId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final rows = await (select(transactionEntries)
          ..where((t) =>
              t.childId.equals(childId) &
              t.deletedAt.isNull() &
              t.category.equals(kSavingsBonus) &
              t.date.isBiggerOrEqualValue(weekStart) &
              t.date.isSmallerThanValue(weekEnd)))
        .get();
    return rows.isNotEmpty;
  }

  // ---------------- 저축 이자 ----------------
  /// 현재 주기(주간/월간)의 시작 시각.
  DateTime _periodStart(int period, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    if (period == 0) {
      return today.subtract(Duration(days: now.weekday - 1)); // 이번 주 월요일
    }
    return DateTime(now.year, now.month, 1); // 이번 달 1일
  }

  /// 직전 주기의 시작 시각(못 받고 넘어간 이자를 자동 지급할 때 쓴다).
  DateTime _previousPeriodStart(int period, DateTime now) {
    final start = _periodStart(period, now);
    if (period == 0) return start.subtract(const Duration(days: 7));
    return DateTime(start.year, start.month - 1, 1);
  }

  Future<bool> interestGivenThisPeriod(String childId, int period) async {
    return _interestGivenIn(childId, _periodStart(period, DateTime.now()), null);
  }

  /// 이번 주기에 **실제로 지급된** 이자 합계(원). 아직 안 받았으면 null.
  ///
  /// ⚠️ "이번 달 이자 ○○원 받음"처럼 이미 받은 금액을 보여줄 때는 반드시 이 값을 쓴다.
  /// `computeInterest`의 amount는 "지금 잔액으로 계산하면 얼마"라서, 이자를 받은 뒤에
  /// 용돈이 들어와 잔액이 늘면 실제로 받은 금액과 달라진다.
  /// (실제로 87원 받았는데 홈에는 341원 받았다고 표시되던 버그의 원인)
  Future<int?> grantedInterestAmount(String childId, int period) async {
    final start = _periodStart(period, DateTime.now());
    final rows = await (select(transactionEntries)
          ..where((t) =>
              t.childId.equals(childId) &
              t.deletedAt.isNull() &
              t.category.equals(kInterest) &
              t.date.isBiggerOrEqualValue(start)))
        .get();
    if (rows.isEmpty) return null;
    return rows.fold<int>(0, (sum, t) => sum + t.amount);
  }

  /// [start] 이상 [end] 미만 구간에 이자 내역이 있는지. [end]가 null이면 이후 전체.
  Future<bool> _interestGivenIn(String childId, DateTime start, DateTime? end) async {
    final rows = await (select(transactionEntries)
          ..where((t) {
            var w = t.childId.equals(childId) &
                t.deletedAt.isNull() &
                t.category.equals(kInterest) &
                t.date.isBiggerOrEqualValue(start);
            if (end != null) w = w & t.date.isSmallerThanValue(end);
            return w;
          }))
        .get();
    return rows.isNotEmpty;
  }

  /// 이자 내역 id를 "자녀 + 주기 시작일"로 고정한다.
  /// 두 기기가 각자 자동 지급해도 동기화될 때 한 건으로 합쳐져 중복 지급을 막는다.
  static String _interestTxId(String childId, DateTime periodStart) {
    final d = periodStart;
    final ymd =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    return 'int_${childId}_$ymd';
  }

  /// 켜진(ON) 약속들의 이자 보너스 합계 %. 약속이 없거나 모두 OFF면 0.
  Future<double> promiseBonusPercent(String childId) async {
    final rows = await (select(promises)
          ..where((t) =>
              t.childId.equals(childId) & t.deletedAt.isNull() & t.enabled.equals(true)))
        .get();
    return rows.fold<double>(0, (sum, p) => sum + p.bonusPercent);
  }

  /// 이자 계산 내역(은행 대비 비교 포함).
  /// [bankAnnualPercent]는 실제 예금금리(연 %)로, 네트워크를 모르는 DB 대신
  /// 화면(프로바이더)에서 넘겨준다. 없으면 고정 이율로 폴백한다.
  Future<InterestBreakdown> interestBreakdown(Child child,
      {double? bankAnnualPercent}) async {
    final summary = await computeSummary(child.id);
    return computeInterest(
      balance: summary['balance'] ?? 0,
      period: child.interestPeriod,
      useBankRate: child.interestUseBankRate,
      multiplier: child.interestMultiplier,
      fixedPercent: child.interestPercent,
      promiseBonusAnnualPercent: await promiseBonusPercent(child.id),
      bankAnnualPercent: bankAnnualPercent,
    );
  }

  /// 이번 주기에 지급 가능한 이자 금액. 원 단위 반올림.
  Future<int> pendingInterestAmount(Child child, {double? bankAnnualPercent}) async {
    final b = await interestBreakdown(child, bankAnnualPercent: bankAnnualPercent);
    return b.amount;
  }

  /// 이자 지급 (원버튼). 이번 주기에 이미 받았으면 null.
  /// 지급했으면 계산 내역을 돌려줘 축하 연출에 쓴다.
  Future<InterestBreakdown?> giveInterest(Child child, String editedBy,
      {double? bankAnnualPercent}) async {
    if (await interestGivenThisPeriod(child.id, child.interestPeriod)) return null;
    final b = await interestBreakdown(child, bankAnnualPercent: bankAnnualPercent);
    if (b.amount <= 0) return null;
    await _writeInterestTx(child, b, editedBy,
        _periodStart(child.interestPeriod, DateTime.now()), DateTime.now());
    return b;
  }

  /// 아무도 받지 않고 주기가 넘어갔을 때, 직전 주기 이자를 자동으로 지급한다.
  /// 지급했으면 내역을 반환(앱을 열 때 축하 연출), 지급할 게 없으면 null.
  Future<InterestBreakdown?> autoGrantMissedInterest(Child child, String editedBy,
      {double? bankAnnualPercent}) async {
    if (!child.interestEnabled) return null;
    final now = DateTime.now();
    final curStart = _periodStart(child.interestPeriod, now);
    final prevStart = _previousPeriodStart(child.interestPeriod, now);
    // 아이 프로필이 그 주기에 없었으면 소급 지급하지 않는다.
    if (child.createdAt.isAfter(prevStart)) return null;
    if (await _interestGivenIn(child.id, prevStart, curStart)) return null;
    final b = await interestBreakdown(child, bankAnnualPercent: bankAnnualPercent);
    if (b.amount <= 0) return null;
    // 날짜는 그 주기의 마지막 순간으로 남겨 통계가 해당 주에 잡히게 한다.
    await _writeInterestTx(child, b, editedBy, prevStart,
        curStart.subtract(const Duration(minutes: 1)),
        auto: true);
    return b;
  }

  Future<void> _writeInterestTx(
    Child child,
    InterestBreakdown b,
    String editedBy,
    DateTime periodStart,
    DateTime date, {
    bool auto = false,
  }) async {
    // 메모엔 연이율로 남긴다(은행 정기예금 연이율과 바로 비교되도록).
    final base = b.hasBankRate
        ? '저축 이자 연 ${_trimPercent(b.annualPercent)}% (은행 ${_trimPercent(b.bankAnnualPercent)}%)'
        : '저축 이자 연 ${_trimPercent(b.annualPercent)}%';
    await upsertTransaction(TransactionEntriesCompanion.insert(
      id: _interestTxId(child.id, periodStart),
      childId: child.id,
      date: date,
      flow: 'income',
      category: kInterest,
      amount: b.amount,
      memo: Value(auto ? '$base · 자동 지급' : base),
      editedBy: Value(editedBy),
      // id가 주기별 고정값이라, 이 주기 이자를 지웠다가(소프트 삭제) 다시 주면
      // 같은 행을 덮어쓰게 된다. deletedAt을 명시적으로 비워야 되살아난다.
      // (비우지 않으면 "삭제됨" 상태가 남아 다시 줘도 내역에 안 보인다)
      deletedAt: const Value(null),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// 1.20 -> "1.2", 1.00 -> "1" 처럼 불필요한 0을 없앤 퍼센트 문자열.
  static String _trimPercent(double v) {
    final s = v.toStringAsFixed(2);
    return s.contains('.') ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '') : s;
  }

  // ---------------- 부모-자녀 약속 (이자 보너스) ----------------
  Stream<List<Promise>> watchPromises(String childId) => (select(promises)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.createdAt)]))
      .watch();

  Future<List<Promise>> allPromisesRaw() => select(promises).get();

  Future<void> upsertPromise(PromisesCompanion p) => into(promises).insertOnConflictUpdate(p);

  /// 약속 필드 수정(부모). 수정 시각을 now로 갱신해 동기화 시 우선 반영되게 한다.
  Future<void> updatePromiseFields(
    String id, {
    String? title,
    double? bonusPercent,
    bool? enabled,
    int? sortOrder,
  }) =>
      (update(promises)..where((t) => t.id.equals(id))).write(PromisesCompanion(
        title: title == null ? const Value.absent() : Value(title),
        bonusPercent: bonusPercent == null ? const Value.absent() : Value(bonusPercent),
        enabled: enabled == null ? const Value.absent() : Value(enabled),
        sortOrder: sortOrder == null ? const Value.absent() : Value(sortOrder),
        updatedAt: Value(DateTime.now()),
      ));

  Future<void> softDeletePromise(String id) =>
      (update(promises)..where((t) => t.id.equals(id))).write(PromisesCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ));

  /// 부모가 약속을 ON/OFF로 바꾸고, 그 이유를 기록으로 남긴다.
  /// 상태 변경도 댓글 타임라인에 함께 보여서 아이가 "왜 꺼졌는지" 알 수 있게 한다.
  Future<void> setPromiseEnabled(
    Promise promise, {
    required bool enabled,
    required String author,
    String? reason,
  }) async {
    await updatePromiseFields(promise.id, enabled: enabled);
    await addPromiseComment(
      promiseId: promise.id,
      childId: promise.childId,
      author: author,
      kind: 'status',
      text: (reason != null && reason.trim().isNotEmpty) ? reason.trim() : null,
      statusEnabled: enabled,
    );
  }

  // ---------------- 약속 댓글 ----------------
  /// 한 약속의 댓글/상태기록 (오래된 것부터).
  Stream<List<PromiseComment>> watchPromiseComments(String promiseId) =>
      (select(promiseComments)
            ..where((t) => t.promiseId.equals(promiseId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  /// 자녀의 모든 약속 댓글 (홈 카드에서 개수 표시용).
  Stream<List<PromiseComment>> watchAllPromiseComments(String childId) =>
      (select(promiseComments)
            ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull()))
          .watch();

  Future<List<PromiseComment>> allPromiseCommentsRaw() => select(promiseComments).get();

  Future<void> upsertPromiseComment(PromiseCommentsCompanion c) =>
      into(promiseComments).insertOnConflictUpdate(c);

  Future<void> addPromiseComment({
    required String promiseId,
    required String childId,
    required String author,
    String kind = 'comment',
    String? text,
    bool? statusEnabled,
  }) async {
    final now = DateTime.now();
    await upsertPromiseComment(PromiseCommentsCompanion.insert(
      id: const Uuid().v4(),
      promiseId: promiseId,
      childId: childId,
      author: Value(author),
      kind: Value(kind),
      message: Value(text),
      statusEnabled: Value(statusEnabled),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));
  }

  // ---------------- 경제 퀴즈 ----------------
  /// 이번 주(월요일 기준) 시작일.
  static DateTime weekStartOf(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return today.subtract(Duration(days: today.weekday - 1));
  }

  Stream<List<QuizAttempt>> watchQuizAttempts(String childId) =>
      (select(quizAttempts)
            ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.answeredAt)]))
          .watch();

  Future<List<QuizAttempt>> allQuizAttemptsRaw() => select(quizAttempts).get();

  Future<void> upsertQuizAttempt(QuizAttemptsCompanion a) =>
      into(quizAttempts).insertOnConflictUpdate(a);

  /// 퀴즈 한 문제 결과를 기록하고 보상을 자동 적립한다.
  /// 보상이 0보다 크면 '퀴즈보상' 수입 내역이 함께 생성된다.
  Future<void> recordQuizAnswer({
    required String childId,
    required String questionId,
    required bool correct,
    required bool firstTry,
    required int reward,
    required String editedBy,
    int? pickedIndex,
  }) async {
    final now = DateTime.now();
    // 한 문제는 한 번만 나오므로 (자녀, 문제)로 id를 고정한다.
    // 버튼 연타 등으로 같은 기록이 두 번 저장돼도 결과·보상이 한 건으로 남는다.
    await upsertQuizAttempt(QuizAttemptsCompanion.insert(
      id: 'quiz_${childId}_$questionId',
      childId: childId,
      questionId: questionId,
      weekStart: weekStartOf(now),
      firstTry: Value(firstTry),
      correct: Value(correct),
      pickedIndex: Value(pickedIndex),
      reward: Value(reward),
      answeredAt: Value(now),
      updatedAt: Value(now),
    ));
    if (reward > 0) {
      await upsertTransaction(TransactionEntriesCompanion.insert(
        id: 'quizr_${childId}_$questionId',
        childId: childId,
        date: now,
        flow: 'income',
        category: kQuizReward,
        amount: reward,
        memo: Value(firstTry ? '경제왕 퀴즈 정답' : '경제왕 퀴즈 정답(해설 보고 다시 맞춤)'),
        editedBy: Value(editedBy),
        updatedAt: Value(now),
      ));
    }
  }

  Future<void> softDeletePromiseComment(String id) =>
      (update(promiseComments)..where((t) => t.id.equals(id)))
          .write(PromiseCommentsCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ));

  // ---------------- 모의 투자 ----------------
  /// 이 자녀의 모의 투자 기록(보유 + 청산). 최근 매수 순.
  Stream<List<Investment>> watchInvestments(String childId) => (select(investments)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.buyAt)]))
      .watch();

  Future<List<Investment>> allInvestmentsRaw() => select(investments).get();

  Future<void> upsertInvestment(InvestmentsCompanion i) =>
      into(investments).insertOnConflictUpdate(i);

  /// 보유 중인(안 판) 포지션들.
  Future<List<Investment>> openInvestments(String childId) => (select(investments)
        ..where((t) =>
            t.childId.equals(childId) & t.deletedAt.isNull() & t.soldAt.isNull()))
      .get();

  // ---------------- 모의 투자: 주 단위 거래 원장 ----------------
  /// 이 자녀의 모든 매매 기록(최근 순).
  Stream<List<InvestTrade>> watchInvestTrades(String childId) =>
      (select(investTrades)
            ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.tradedAt)]))
          .watch();

  Future<List<InvestTrade>> allInvestTradesRaw() => select(investTrades).get();

  Future<void> upsertInvestTrade(InvestTradesCompanion t) =>
      into(investTrades).insertOnConflictUpdate(t);

  Future<List<InvestTrade>> _tradesOf(String childId) => (select(investTrades)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull()))
      .get();

  /// DB 행을 계산용 입력으로 바꾼다. invest_calc가 drift 타입에 묶이지 않게 하려는 것.
  static List<InvestTradeInput> tradesToInputs(List<InvestTrade> rows) => [
        for (final t in rows)
          (
            indexKey: t.indexKey,
            label: t.label,
            symbol: t.symbol,
            isBuy: t.kind == kTradeBuy,
            shares: t.shares,
            pricePerShare: t.pricePerShare,
            fee: t.fee,
            indexValue: t.indexValue,
            at: t.tradedAt,
          ),
      ];

  /// 거래 원장을 접어 만든 지수별 보유 상태.
  Future<List<Holding>> holdingsOf(String childId) async =>
      computeHoldings(tradesToInputs(await _tradesOf(childId)));

  /// 모의 투자 매수(주 단위). 저축 포인트에서 (주수×가격 + 수수료)만큼 잠근다.
  /// 잔액이 모자라거나 한도를 넘으면 실패 사유를, 성공하면 null을 돌려준다.
  Future<String?> buySharesInvest({
    required Child child,
    required String indexKey,
    required String label,
    required String symbol,
    required int shares,
    required double indexValue,
    String? reason,
    String by = '',
  }) async {
    if (shares <= 0) return '얼마나 살지 입력해주세요.';
    if (indexValue <= 0) return '가격을 불러오지 못했어요. 잠시 후 다시 시도해주세요.';
    final etf = isEtfKey(indexKey);
    final price = etf
        ? (indexValue / kPieces).round().clamp(1, 1 << 31)
        : sharePriceOf(indexKey, indexValue);
    if (price <= 0) return '지금은 가격을 계산할 수 없어요. 잠시 후 다시 시도해주세요.';

    final amount = tradeAmount(indexKey, shares, price, indexValue);
    if (amount <= 0) return '너무 조금이에요. 조금 더 사 볼까요?';
    final fee = etf ? etfFeeOf(amount) : buyFeeOf(amount);
    final cost = amount + fee; // 실제로 빠지는 돈

    // 잔액·한도 검사와 기록을 한 트랜잭션으로 묶는다. 버튼을 연타해도
    // 두 번째 매수는 첫 매수가 반영된 잔액으로 검사받는다.
    return transaction(() async {
      final s = await computeSummary(child.id);
      final balance = s['balance'] ?? 0;
      final invested = s['invested'] ?? 0;
      final totalSavings = balance + invested; // 주식이체분은 제외한 "쓸 수 있는 저축"
      final cap = (totalSavings * child.investLimitPercent / 100).floor();

      if (cost > balance) {
        return '저축 포인트가 모자라요. '
            '(${etf ? piecesLabel(shares) : '$shares주'} $amount원 + 수수료 $fee원 = ${formatWonPlain(cost)}, '
            '쓸 수 있는 돈 ${formatWonPlain(balance)})';
      }
      if (invested + cost > cap) {
        final left = cap - invested;
        return '투자 한도를 넘었어요. 지금은 ${formatWonPlain(left < 0 ? 0 : left)}까지 넣을 수 있어요.'
            ' (한도: 총 저축의 ${_trimPercent(child.investLimitPercent)}%)';
      }

      final now = DateTime.now();
      final id = const Uuid().v4();
      if (reason != null) {
        await into(heartNotes).insert(HeartNotesCompanion.insert(
          id: 'iv_$id',
          childId: child.id,
          author: by,
          kind: 'invest',
          message: reason,
          date: now,
          updatedAt: Value(now),
        ));
      }
      await upsertInvestTrade(InvestTradesCompanion.insert(
        id: id,
        childId: child.id,
        indexKey: indexKey,
        label: label,
        symbol: symbol,
        kind: 'buy',
        shares: shares,
        pricePerShare: price,
        fee: Value(fee),
        indexValue: Value(indexValue),
        tradedAt: Value(now),
        updatedAt: Value(now),
      ));
      return null;
    });
  }

  /// 모의 투자 매도(주 단위, 부분 매도 가능).
  /// 판 만큼 원가가 풀리고 확정 손익이 '투자수익'/'투자손실' 내역으로 남는다.
  /// 실제로 손에 들어온 금액을 돌려준다. 실패하면 null.
  Future<int?> sellSharesInvest({
    required Child child,
    required Holding holding,
    required int shares,
    required double indexValue,
    required String editedBy,
  }) async {
    if (shares <= 0) return null;
    if (indexValue <= 0) return null;
    final etf = isEtfKey(holding.indexKey);
    final price = etf
        ? (indexValue / kPieces).round().clamp(1, 1 << 31)
        : sharePriceOf(holding.indexKey, indexValue);
    if (price <= 0) return null;

    return transaction(() async {
      // 화면이 넘겨준 holding은 판매 시트를 열 때의 옛 정보일 수 있다(팔기 연타).
      // 트랜잭션 안에서 원장으로 지금 보유량을 다시 계산해 그걸로 판다.
      Holding? current;
      for (final h in await holdingsOf(child.id)) {
        if (h.indexKey == holding.indexKey) current = h;
      }
      if (current == null || current.shares <= 0) return null;
      final holdingNow = current;

      final quote = quoteSell(
        holding: holdingNow,
        sellShares: shares,
        pricePerShare: price,
        indexValue: indexValue,
      );
      if (quote.shares <= 0) return null;

      final now = DateTime.now();
      await upsertInvestTrade(InvestTradesCompanion.insert(
        id: const Uuid().v4(),
        childId: child.id,
        indexKey: holdingNow.indexKey,
        label: holdingNow.label,
        symbol: holdingNow.symbol,
        kind: 'sell',
        shares: quote.shares,
        pricePerShare: price,
        fee: Value(quote.fee),
        indexValue: Value(indexValue),
        tradedAt: Value(now),
        updatedAt: Value(now),
      ));

      // 확정 손익(매수·매도 수수료 모두 반영)을 내역으로 남긴다.
      final diff = quote.realizedProfit;
      if (diff != 0) {
        await upsertTransaction(TransactionEntriesCompanion.insert(
          id: const Uuid().v4(),
          childId: child.id,
          date: now,
          flow: diff > 0 ? 'income' : 'expense',
          category: diff > 0 ? kInvestProfit : kInvestLoss,
          amount: diff.abs(),
          // 옛 거래는 지수로 "우리가 만든 ETF"라서 이름을 다르게 남긴다.
          memo: Value('모의투자 '
              '${etf ? '${holdingNow.label} ${piecesLabel(quote.shares)}' : '아빠표 ${holdingNow.label} ETF ${quote.shares}주'} '
              '${diff > 0 ? '수익' : '손실'} (수수료 ${quote.fee}원 포함)'),
          editedBy: Value(editedBy),
          updatedAt: Value(now),
        ));
      }
      return quote.netProceeds;
    });
  }

  /// 콤마 찍은 금액 문자열(원). intl 의존 없이 DB 계층에서 메시지 만들 때 쓴다.
  static String formatWonPlain(int won) {
    final s = won.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return '${won < 0 ? '-' : ''}$buf원';
  }

  // ---------------- 연간 통계 ----------------
  /// 연도별 집계. key: 연도, value: {regular, special, bonus, interest, expense, transfer}
  Future<Map<int, Map<String, int>>> yearlyBreakdown(String childId) =>
      _breakdownBy<int>(childId, (d) => d.year);

  /// 월별 집계. key: 'YYYY-MM', value: yearlyBreakdown과 같은 항목들.
  Future<Map<String, Map<String, int>>> monthlyBreakdown(String childId) =>
      _breakdownBy<String>(
          childId, (d) => '${d.year}-${d.month.toString().padLeft(2, '0')}');

  /// 기간 키를 만드는 함수([keyOf])만 바꿔 연간/월별 집계를 공유한다.
  Future<Map<K, Map<String, int>>> _breakdownBy<K>(
      String childId, K Function(DateTime) keyOf) async {
    final txs = await (select(transactionEntries)
          ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull()))
        .get();
    final transfers = await (select(stockTransfers)
          ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull()))
        .get();
    final map = <K, Map<String, int>>{};
    Map<String, int> bucketOf(DateTime d) => map.putIfAbsent(
        keyOf(d),
        () => {
              'regular': 0,
              'special': 0,
              'bonus': 0,
              'interest': 0,
              'quiz': 0,
              'expense': 0,
              'transfer': 0,
            });
    for (final t in txs) {
      // 시작 잔액(이월잔액)은 수입 통계에서 제외
      if (t.flow == 'income' && t.category == kInitialBalance) continue;
      // 과거 일괄 시딩(정기용돈/지출)은 한 날짜에 뭉쳐 추세를 왜곡 → 제외
      if (isPastSeedTx(t)) continue;
      final b = bucketOf(t.date);
      if (t.flow == 'expense') {
        b['expense'] = b['expense']! + t.amount;
      } else {
        switch (t.category) {
          case kRegularAllowance:
            b['regular'] = b['regular']! + t.amount;
          case kSavingsBonus:
            b['bonus'] = b['bonus']! + t.amount;
          case kInterest:
            b['interest'] = b['interest']! + t.amount;
          case kQuizReward:
            b['quiz'] = b['quiz']! + t.amount;
          default:
            b['special'] = b['special']! + t.amount;
        }
      }
    }
    for (final s in transfers) {
      final b = bucketOf(s.date);
      b['transfer'] = b['transfer']! + s.amount;
    }
    return map;
  }

  // ---------------- Stock transfers ----------------
  Stream<List<StockTransfer>> watchStockTransfers(String childId) => (select(stockTransfers)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Future<void> upsertStockTransfer(StockTransfersCompanion s) =>
      into(stockTransfers).insertOnConflictUpdate(s);

  // ---------------- Change log ----------------
  Future<void> addChangeLog(ChangeLogsCompanion c) => into(changeLogs).insertOnConflictUpdate(c);

  Stream<List<ChangeLog>> watchChangeLogs() =>
      (select(changeLogs)..orderBy([(t) => OrderingTerm.desc(t.changedAt)])).watch();

  // ---------------- 저축 목표 ----------------
  Stream<List<Goal>> watchGoals(String childId) => (select(goals)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
      .watch();

  Future<void> upsertGoal(GoalsCompanion g) => into(goals).insertOnConflictUpdate(g);

  Future<void> softDeleteGoal(String id, String editedBy) =>
      (update(goals)..where((t) => t.id.equals(id))).write(GoalsCompanion(
        deletedAt: Value(DateTime.now()),
        editedBy: Value(editedBy),
        updatedAt: Value(DateTime.now()),
      ));

  Future<void> updateGoalFields(String id,
          {required String title, required int targetAmount, required String editedBy}) =>
      (update(goals)..where((t) => t.id.equals(id))).write(GoalsCompanion(
        title: Value(title),
        targetAmount: Value(targetAmount),
        editedBy: Value(editedBy),
        updatedAt: Value(DateTime.now()),
      ));

  Future<void> setGoalAchieved(String id, bool achieved, String editedBy) =>
      (update(goals)..where((t) => t.id.equals(id))).write(GoalsCompanion(
        achievedAt: Value(achieved ? DateTime.now() : null),
        editedBy: Value(editedBy),
        updatedAt: Value(DateTime.now()),
      ));

  Future<List<Goal>> allGoalsRaw() => select(goals).get();

  // ---------------- 자녀 요청 (보너스/위시리스트) ----------------
  Stream<List<Request>> watchRequests(String childId) => (select(requests)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch();

  /// 대기 중(pending) 요청만. 부모 홈 화면의 "요청함"에 표시.
  Stream<List<Request>> watchPendingRequests(String childId) => (select(requests)
        ..where((t) =>
            t.childId.equals(childId) &
            t.deletedAt.isNull() &
            t.status.equals('pending'))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch();

  Future<void> upsertRequest(RequestsCompanion r) =>
      into(requests).insertOnConflictUpdate(r);

  Future<List<Request>> allRequestsRaw() => select(requests).get();

  /// 자녀가 보너스 지급을 요청. 이미 대기 중인 보너스 요청이 있으면 중복 생성하지 않는다.
  Future<bool> requestBonus(Child child, String createdBy) async {
    final pending = await (select(requests)
          ..where((t) =>
              t.childId.equals(child.id) &
              t.deletedAt.isNull() &
              t.type.equals('bonus') &
              t.status.equals('pending')))
        .get();
    if (pending.isNotEmpty) return false;
    final now = DateTime.now();
    await upsertRequest(RequestsCompanion.insert(
      id: const Uuid().v4(),
      childId: child.id,
      type: 'bonus',
      amount: Value(child.bonusAmount),
      memo: const Value('절약 보너스 지급 요청'),
      createdBy: Value(createdBy),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));
    return true;
  }

  /// 자녀가 위시리스트(저축 목표) 등록을 요청.
  Future<void> requestWishlist(
      Child child, String title, int targetAmount, String createdBy) async {
    final now = DateTime.now();
    await upsertRequest(RequestsCompanion.insert(
      id: const Uuid().v4(),
      childId: child.id,
      type: 'wishlist',
      title: Value(title),
      amount: Value(targetAmount),
      createdBy: Value(createdBy),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));
  }

  /// 자녀가 "○○ 주식 얼마치 사주세요" 요청.
  /// title=회사명, memo=티커(symbol), amount=요청 금액(원).
  Future<void> requestStock(
      Child child, String companyName, String ticker, int amount, String createdBy) async {
    final now = DateTime.now();
    await upsertRequest(RequestsCompanion.insert(
      id: const Uuid().v4(),
      childId: child.id,
      type: 'stock',
      title: Value(companyName),
      memo: Value(ticker),
      amount: Value(amount),
      createdBy: Value(createdBy),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));
  }

  /// 부모가 주식 요청을 실제 매수하고 결과를 입력해 승인.
  /// 주식계좌 이체(매수) 내역을 종목 정보와 함께 남기고 요청을 approved 처리한다.
  Future<void> fulfillStockRequest(
    Request r, {
    required int actualAmount,
    double? shares,
    String? memo,
    required String resolvedBy,
  }) async {
    final now = DateTime.now();
    // approveRequest와 같은 이유: 이미 처리된 요청이면 멈추고, 이체 id를 요청 id로
    // 고정해 두 번 처리(연타·두 폰 동시 처리)돼도 주식계좌로 돈이 두 번 빠지지 않게 한다.
    final current = await (select(requests)..where((t) => t.id.equals(r.id)))
        .getSingleOrNull();
    if (current == null || current.deletedAt != null || current.status != 'pending') {
      return;
    }
    await upsertStockTransfer(StockTransfersCompanion.insert(
      id: 'req_${r.id}',
      childId: r.childId,
      date: now,
      amount: actualAmount,
      memo: Value(memo),
      ticker: Value(r.memo),
      companyName: Value(r.title),
      shares: Value(shares),
      editedBy: Value(resolvedBy),
      updatedAt: Value(now),
    ));
    await (update(requests)..where((t) => t.id.equals(r.id))).write(RequestsCompanion(
      status: const Value('approved'),
      resolvedBy: Value(resolvedBy),
      resolvedAt: Value(now),
      editedBy: Value(resolvedBy),
      updatedAt: Value(now),
    ));
  }

  /// 부모가 요청을 승인. 승인하면 자동으로 반영된다:
  /// - bonus: 절약보너스 수입 내역 생성
  /// - wishlist: 저축 목표 생성
  ///
  /// ⚠️ 두 번 승인돼도 돈이 두 번 나가면 안 된다. 예전엔 무작위 id로 내역을 만들고
  /// 요청 상태도 다시 확인하지 않아서, 승인 버튼을 두 번 누르거나 엄마·아빠가 각자
  /// 폰에서 승인하면 보너스가 두 번 들어갔다(동기화는 id로 합치는데 id가 달라 둘 다 남음).
  /// 그래서 (1) 지금 DB의 요청 상태를 다시 보고, (2) 내역/목표 id를 요청 id로 고정한다 —
  /// 다른 폰에서 동시에 승인해도 동기화 때 한 건으로 합쳐진다.
  Future<void> approveRequest(Request r, String resolvedBy) async {
    final now = DateTime.now();
    final current = await (select(requests)..where((t) => t.id.equals(r.id)))
        .getSingleOrNull();
    if (current == null || current.deletedAt != null || current.status != 'pending') {
      return; // 이미 처리됐거나 취소된 요청
    }
    if (r.type == 'bonus') {
      // 부모가 홈 카드에서 이번 주 보너스를 이미 줬다면 아이 요청은 이미 이뤄진 것.
      // 또 주면 같은 주에 보너스가 두 번 나간다.
      // 홈 카드로 준 보너스와 같은 "이번 주 보너스" id를 써서, 다른 폰에서 카드로 준
      // 것과 동기화될 때도 한 건으로 합쳐진다.
      if (!await bonusGivenThisWeek(r.childId)) {
        await _writeWeeklyBonusTx(r.childId, r.amount, '자녀 요청 승인 보너스', resolvedBy, now);
      }
    } else if (r.type == 'wishlist') {
      await upsertGoal(GoalsCompanion.insert(
        id: 'req_${r.id}',
        childId: r.childId,
        title: r.title ?? '위시리스트',
        targetAmount: r.amount,
        editedBy: Value(resolvedBy),
        updatedAt: Value(now),
      ));
    }
    await (update(requests)..where((t) => t.id.equals(r.id))).write(RequestsCompanion(
      status: const Value('approved'),
      resolvedBy: Value(resolvedBy),
      resolvedAt: Value(now),
      editedBy: Value(resolvedBy),
      updatedAt: Value(now),
    ));
  }

  Future<void> rejectRequest(Request r, String resolvedBy) =>
      (update(requests)..where((t) => t.id.equals(r.id))).write(RequestsCompanion(
        status: const Value('rejected'),
        resolvedBy: Value(resolvedBy),
        resolvedAt: Value(DateTime.now()),
        editedBy: Value(resolvedBy),
        updatedAt: Value(DateTime.now()),
      ));

  /// 자녀가 아직 처리되지 않은 자기 요청을 취소(소프트 삭제).
  Future<void> cancelRequest(String id, String editedBy) =>
      (update(requests)..where((t) => t.id.equals(id))).write(RequestsCompanion(
        deletedAt: Value(DateTime.now()),
        editedBy: Value(editedBy),
        updatedAt: Value(DateTime.now()),
      ));

  // ---------------- 저축 티어(등급) ----------------
  Stream<List<Tier>> watchTiers(String kind) => (select(tiers)
        ..where((t) => t.kind.equals(kind) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
      .watch();

  Future<List<Tier>> allTiersRaw() => select(tiers).get();

  Future<void> upsertTier(TiersCompanion t) => into(tiers).insertOnConflictUpdate(t);

  /// 티어 내용 수정(부모). 수정 시각을 now로 갱신해 동기화 시 우선 반영되게 한다.
  Future<void> updateTierFields(String id,
          {required int threshold, required String title, required String icon, String? reward}) =>
      (update(tiers)..where((t) => t.id.equals(id))).write(TiersCompanion(
        threshold: Value(threshold),
        title: Value(title),
        icon: Value(icon),
        reward: Value(reward),
        updatedAt: Value(DateTime.now()),
      ));

  /// 티어가 하나도 없으면 기본값을 시드한다(앱 첫 실행/신규 기기).
  /// 시드는 고정 과거 시각(updatedAt)을 써서, 부모가 나중에 수정하면(now) 그 값이
  /// 항상 동기화 우선권을 갖도록 한다. 고정 id라 여러 기기가 시드해도 충돌 없음.
  Future<void> seedTiersIfEmpty() async {
    final existing = await (select(tiers)..limit(1)).get();
    if (existing.isNotEmpty) return;
    final seedTime = DateTime(2020, 1, 1);
    for (final t in _defaultTiers) {
      await into(tiers).insertOnConflictUpdate(TiersCompanion.insert(
        id: t.$1,
        kind: t.$2,
        sortOrder: t.$3,
        threshold: t.$4,
        title: t.$5,
        icon: t.$6,
        reward: Value(t.$7),
        updatedAt: Value(seedTime),
      ));
    }
  }

  /// 티어 기본값 버전. 올리면 앱 시작 시 기존 기기의 티어를 이 기본값으로 재적용한다.
  /// ⚠️ 올릴 때 [tierSeedTime]도 그 릴리즈 날짜로 같이 올릴 것.
  static const int tierSeedVersion = 5;

  /// 이번 기본값 재적용의 기준 시각. **버전마다 그 릴리즈 날짜로 올려야 한다.**
  ///
  /// 가족 동기화는 "updatedAt이 더 최신인 쪽이 이긴다"라서, 예전처럼 매번 같은
  /// 시각(2025-07-01)으로 재적용하면 그 뒤(2026년)에 부모가 설정 화면에서 고쳐 둔
  /// 옛 값이 다른 폰에서 동기화로 되살아나 새 기본값을 덮어썼다. 릴리즈 날짜로 두면
  /// - 이전의 모든 수정보다 최신이라 새 기본값이 확실히 퍼지고,
  /// - 업데이트를 늦게 한 폰도 같은 시각을 쓰므로, 그사이 부모가 새로 고친 값을
  ///   (그쪽이 더 최신이라) 덮어쓰지 않는다. now()를 쓰면 이게 깨진다.
  static final DateTime tierSeedTime = DateTime(2026, 9, 28);

  /// 기존 기기의 티어를 기본값으로 재적용(재구성). 고정 시각으로 upsert해서
  /// 모든 기기가 동일해지고, 기본에 없는 옛 티어 id는 소프트 삭제한다.
  Future<void> reseedTiers() async {
    final seedTime = tierSeedTime;
    final keepIds = <String>{};
    for (final t in _defaultTiers) {
      keepIds.add(t.$1);
      await into(tiers).insertOnConflictUpdate(TiersCompanion.insert(
        id: t.$1,
        kind: t.$2,
        sortOrder: t.$3,
        threshold: t.$4,
        title: t.$5,
        icon: t.$6,
        reward: Value(t.$7),
        updatedAt: Value(seedTime),
      ));
    }
    // 기본 목록에 없는 옛 티어 정리
    final all = await select(tiers).get();
    for (final t in all) {
      if (!keepIds.contains(t.id) && t.deletedAt == null) {
        await (update(tiers)..where((x) => x.id.equals(t.id))).write(
          TiersCompanion(deletedAt: Value(seedTime), updatedAt: Value(seedTime)),
        );
      }
    }
  }

  /// (id, kind, order, threshold, title, icon(이모지 폴백), reward)
  /// 누적 저축 티어는 서원이 표(25단계, 마인크래프트) 기준.
  static const List<(String, String, int, int, String, String, String?)> _defaultTiers = [
    ('sav_01', 'savings', 1, 0, '흙', '🟫', null),
    ('sav_02', 'savings', 2, 30000, '나무', '🪵', '좋아하는 간식 1개'),
    ('sav_03', 'savings', 3, 35000, '밀 씨앗', '🌱', '좋아하는 간식 2개'),
    ('sav_04', 'savings', 4, 40000, '밀', '🌾', '베스킨라빈스 아이스크림 콘'),
    ('sav_05', 'savings', 5, 45000, '유리', '🫙', '좋아하는 간식 3개'),
    ('sav_06', 'savings', 6, 50000, '석탄', '⬛', 'Minecraft 15분 플레이권 1회(평일 가능)'),
    // 횃불: 물과 석탄 사이에 새로 끼워넣은 등급(2026-08 서원 표 갱신). 기존 sav_07~27은
    // id/색상/아이콘 매핑을 그대로 두고 정렬순서(sortOrder)와 가격만 한 칸씩 밀었다.
    ('sav_28', 'savings', 7, 60000, '횃불', '🔥', 'Minecraft 30분 플레이권 1회(평일 가능)'),
    ('sav_07', 'savings', 8, 70000, '물', '💧', '아이스크림 & 음료'),
    ('sav_08', 'savings', 9, 80000, '안산암', '⬜', '원하는 책 1권'),
    ('sav_09', 'savings', 10, 90000, '돌', '🪨', '치킨 or 피자'),
    ('sav_10', 'savings', 11, 100000, '구리', '🟧', '치킨 or 피자 or 파스타 + 주간 저축률 10% 단위 open'),
    ('sav_11', 'savings', 12, 120000, '철', '⚙️', '마크 아이템/스킨'),
    ('sav_12', 'savings', 13, 140000, '금', '🟨', '키즈카페'),
    ('sav_13', 'savings', 14, 160000, '청금석', '🔵', '장난감(1.5만원 내)'),
    ('sav_14', 'savings', 15, 180000, '레드스톤', '🔴', '장난감(2만원 내)'),
    ('sav_15', 'savings', 16, 200000, '에메랄드', '💚', '원하는 식당 외식권'),
    ('sav_16', 'savings', 17, 250000, '다이아몬드', '💎', 'PPT or Excel 1시간'),
    ('sav_17', 'savings', 18, 300000, '네더라이트', '🖤', '레고 세트(4만원 내)'),
    ('sav_18', 'savings', 19, 350000, '흑요석', '🟪', '놀이공원 하루'),
    ('sav_19', 'savings', 20, 400000, '네더포탈', '🌀', 'Minecraft 1시간 플레이권 1회(평일 가능)'),
    ('sav_20', 'savings', 21, 500000, '신호기', '🔆', '원하는 학원 등록'),
    ('sav_21', 'savings', 22, 700000, '엔더 유적', '🏛️', '원하는 장난감(5만원 내)'),
    ('sav_22', 'savings', 23, 1000000, '엔더 포탈', '🌌', '서울 여행 원하는 곳'),
    ('sav_23', 'savings', 24, 1500000, '엔더 드래곤', '🐉', '원하는 장난감(10만원 내)'),
    ('sav_24', 'savings', 25, 2000000, '네더의 별', '🌟', '가족여행 선택권'),
    ('sav_25', 'savings', 26, 3000000, '엔드 크리스탈', '🔮', '원하는 장난감(20만원 내)'),
    ('sav_26', 'savings', 27, 5000000, '히로빈', '👤', '원하는 장난감(30만원 내)'),
    ('sav_27', 'savings', 28, 7000000, '모장', '🟥', '부모님과 협의'),
    // 모장 이후 신설 등급(2026-08). 마인크래프트 테마 밖이라 커스텀 이미지 없이 이모지만 쓴다.
    ('sav_29', 'savings', 29, 10000000, '스웨덴', '🇸🇪', '원하는 전자기기'),
    ('sav_30', 'savings', 30, 15000000, '대애애바아악부우우자아아', '💰', '원하는 장난감(40만원 내)'),
    ('sav_31', 'savings', 31, 20000000, '어떻게 여기까지 왔지?', '😱', '부모님과 자유 협의'),
    // 주간 저축률 티어 (threshold=퍼센트 하한). 2026-09에 5단계 → 10% 단위 11단계로.
    // 기존 id(wk_01~05)는 같은 기준(0/40/60/80/100%) 자리에 그대로 두어, 아직 업데이트
    // 안 한 가족 폰과 동기화해도 같은 id끼리 기준이 어긋나지 않게 했다. 사이 구간만 새
    // id(wk_06~11). 40%의 "새싹"은 등급 위치에 비해 약해 보여 다람쥐로 바꿨다.
    ('wk_01', 'weekly', 1, 0, '일반 저축가', '🐜', null),
    ('wk_06', 'weekly', 2, 10, '저축 알', '🥚', null),
    ('wk_07', 'weekly', 3, 20, '병아리 저축가', '🐣', null),
    ('wk_08', 'weekly', 4, 30, '햄스터 저축가', '🐹', null),
    ('wk_02', 'weekly', 5, 40, '다람쥐 저축가', '🐿️', null),
    ('wk_09', 'weekly', 6, 50, '꿀벌 저축가', '🐝', null),
    ('wk_03', 'weekly', 7, 60, '저축 요정', '⭐', null),
    ('wk_10', 'weekly', 8, 70, '부엉이 저축가', '🦉', null),
    ('wk_04', 'weekly', 9, 80, '부자 후보자', '💪', null),
    ('wk_11', 'weekly', 10, 90, '로켓 저축가', '🚀', null),
    ('wk_05', 'weekly', 11, 100, '완벽 저축왕', '👑', null),
  ];

  // ---------------- 용돈 변경 이력 ----------------
  Stream<List<AllowanceRate>> watchAllowanceRates(String childId) => (select(allowanceRates)
        ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.changedAt)]))
      .watch();

  Future<void> addAllowanceRate(String childId, int amount, String editedBy,
          {String? note}) =>
      into(allowanceRates).insert(AllowanceRatesCompanion.insert(
        id: const Uuid().v4(),
        childId: childId,
        amount: amount,
        note: Value(note),
        editedBy: Value(editedBy),
      ));

  Future<void> upsertAllowanceRate(AllowanceRatesCompanion r) =>
      into(allowanceRates).insertOnConflictUpdate(r);

  Future<List<AllowanceRate>> allAllowanceRatesRaw() => select(allowanceRates).get();

  // ---------------- Aggregates for dashboard ----------------
  Future<Map<String, int>> computeSummary(String childId) async {
    final txs = await (select(transactionEntries)
          ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull()))
        .get();
    final transfers = await (select(stockTransfers)
          ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull()))
        .get();

    int totalRegularIncome = 0;
    int totalSpecialIncome = 0; // 특별용돈(선물). 저축점수엔 10%만 반영
    int rewardIncome = 0; // 절약보너스+이자: 저축 보상 → 100% 반영
    int initialBalance = 0; // 시작 잔액(이월잔액): 잔액엔 포함, "받은 수입" 통계엔 제외
    int totalExpense = 0;
    for (final t in txs) {
      if (t.flow == 'income') {
        if (t.category == kRegularAllowance) {
          totalRegularIncome += t.amount;
        } else if (t.category == kInitialBalance) {
          initialBalance += t.amount;
        } else if (t.category == kSavingsBonus ||
            t.category == kInterest ||
            t.category == kQuizReward ||
            t.category == kInvestProfit) {
          rewardIncome += t.amount;
        } else {
          totalSpecialIncome += t.amount;
        }
      } else {
        totalExpense += t.amount;
      }
    }
    final totalTransfer = transfers.fold<int>(0, (sum, s) => sum + s.amount);
    // 모의 투자로 잠긴 원금. 팔면 그만큼 자동으로 풀린다.
    // 부분 매도가 가능해지면서 포지션의 원금이 변하므로, 거래 원장을 접어
    // "남은 매수원가(매수 수수료 포함)"를 다시 계산한다.
    final holdings = computeHoldings(tradesToInputs(await _tradesOf(childId)));
    final invested = holdings.fold<int>(0, (sum, h) => sum + h.costBasis);
    // "총 수입"은 실제로 받은 것(정기+특별+보상)만. 시작 잔액은 별도.
    final totalIncome = totalRegularIncome + totalSpecialIncome + rewardIncome;
    // 쓸 수 있는 잔액에선 투자로 잠긴 원금을 뺀다(팔면 돌아옴).
    final balance =
        totalIncome + initialBalance - totalExpense - totalTransfer - invested;
    // 총 저축엔 투자 원금도 포함(형태만 다를 뿐 내 돈).
    final totalSavings = totalTransfer + balance + invested;

    // 저축 티어 점수: 정기용돈/보너스/이자/시작잔액은 100%, 특별용돈은 10%.
    // 지출은 "그 시점까지 들어와 있던 특별용돈부터 먼저 쓴 것"으로 계산해 큰
    // 선물이 티어를 수직상승시키는 걸 막는다. 반드시 날짜 순으로 계산해야
    // 한다 — 총합만으로 계산하면, 선물을 받기도 전에 이미 써버린 지출까지
    // 그 선물이 메워준 것으로 소급 처리되어, 선물이 들어오는 순간 예전
    // 지출 페널티가 통째로 사라지는 버그가 생긴다.
    final chrono = txs.where((t) => t.category != kInitialBalance).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    int regularPool = initialBalance; // 이월잔액은 처음부터 있던 돈이라 100% 반영
    int giftPool = 0;
    for (final t in chrono) {
      if (t.flow == 'income') {
        if (t.category == kRegularAllowance ||
            t.category == kSavingsBonus ||
            t.category == kInterest ||
            t.category == kQuizReward ||
            t.category == kInvestProfit) {
          regularPool += t.amount;
        } else {
          giftPool += t.amount;
        }
      } else {
        if (giftPool >= t.amount) {
          giftPool -= t.amount;
        } else {
          regularPool -= (t.amount - giftPool);
          giftPool = 0;
        }
      }
    }
    final tierScore = regularPool + (giftPool * 0.1).round();

    return {
      'totalRegularIncome': totalRegularIncome,
      'totalSpecialIncome': totalSpecialIncome,
      'rewardIncome': rewardIncome,
      'initialBalance': initialBalance,
      'totalIncome': totalIncome,
      'totalExpense': totalExpense,
      'totalTransfer': totalTransfer,
      'balance': balance,
      'totalSavings': totalSavings,
      'invested': invested,
      'tierScore': tierScore < 0 ? 0 : tierScore,
    };
  }

  /// 저축 점수가 거래 하나하나로 어떻게 움직였는지 되짚어 준다(화면 설명용).
  ///
  /// ⚠️ computeSummary의 점수 계산과 **같은 규칙을 그대로** 따라야 한다. 여기서만
  /// 슬쩍 다르게 계산하면, 아이에게 보여주는 내역의 합과 실제 점수가 어긋나
  /// "왜 숫자가 안 맞아?"가 된다. 두 값이 항상 같은지는 테스트로 고정해 둔다.
  Future<TierScoreBreakdown> tierScoreBreakdown(String childId) async {
    final txs = await (select(transactionEntries)
          ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull()))
        .get();

    // 이월잔액은 "처음부터 있던 돈"이라 용돈 주머니의 출발값으로 두고, 내역에는
    // 넣지 않는다(computeSummary와 동일).
    var regularPool = 0;
    for (final t in txs) {
      if (t.flow == 'income' && t.category == kInitialBalance) {
        regularPool += t.amount;
      }
    }
    var giftPool = 0;

    int scoreOf() => regularPool + (giftPool * 0.1).round();
    var prevScore = scoreOf();

    final chrono = txs.where((t) => t.category != kInitialBalance).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final steps = <TierScoreStep>[];
    for (final t in chrono) {
      var fromGift = 0;
      var fromRegular = 0;
      final isIncome = t.flow == 'income';
      final isGift = isIncome && !_countsAsRegularPool(t.category);

      if (isIncome) {
        if (isGift) {
          giftPool += t.amount;
        } else {
          regularPool += t.amount;
        }
      } else {
        // 지출은 선물 주머니에서 먼저 빠진다(모자라면 나머지를 용돈 주머니에서).
        if (giftPool >= t.amount) {
          fromGift = t.amount;
          giftPool -= t.amount;
        } else {
          fromGift = giftPool;
          fromRegular = t.amount - giftPool;
          regularPool -= fromRegular;
          giftPool = 0;
        }
      }

      final after = scoreOf();
      steps.add(TierScoreStep(
        date: t.date,
        category: t.category,
        memo: t.memo,
        amount: t.amount,
        isIncome: isIncome,
        isGift: isGift,
        fromGift: fromGift,
        fromRegular: fromRegular,
        scoreDelta: after - prevScore,
        scoreAfter: after,
      ));
      prevScore = after;
    }

    return TierScoreBreakdown(
      steps: steps.reversed.toList(), // 최신 거래가 위로
      regularPool: regularPool,
      giftPool: giftPool,
      tierScore: scoreOf() < 0 ? 0 : scoreOf(),
    );
  }

  /// 점수에 100% 반영되는 수입(내가 모으거나 노력해서 번 돈)인지.
  static bool _countsAsRegularPool(String category) =>
      category == kRegularAllowance ||
      category == kSavingsBonus ||
      category == kInterest ||
      category == kQuizReward ||
      category == kInvestProfit;

  /// 시스템 예약 카테고리(정기용돈/절약보너스/이자/이월잔액)인지 여부.
  /// 이들은 "특별수입"이 아니므로 받은사람별 통계에서 제외한다.
  static bool isSystemCategory(String category) =>
      category == kRegularAllowance ||
      category == kSavingsBonus ||
      category == kInterest ||
      category == kQuizReward ||
      category == kInvestProfit ||
      category == kInvestLoss ||
      category == kInitialBalance;

  /// 앱 사용 전 상태를 맞추려고 넣은 "일괄 시딩" 내역인지 여부.
  /// - 과거 지출 일괄(kPastExpense)
  /// - 과거 정기용돈 일괄(정기용돈 카테고리 + 특정 메모)
  /// 이들은 실제 잔액/저축점수엔 반영되지만, 카테고리·월별·연간 "추세" 통계에선
  /// 한 날짜에 뭉쳐 있어 통계를 왜곡하므로 제외한다.
  static bool isPastSeedTx(TransactionEntry t) {
    if (t.flow == 'expense' && t.category == kPastExpense) return true;
    if (t.flow == 'income' &&
        t.category == kRegularAllowance &&
        (t.memo ?? '').startsWith('과거 정기용돈 일괄')) {
      return true;
    }
    return false;
  }

  /// 받은 사람별 특별 수입 합계.
  /// 정기용돈/절약보너스/이자/이월잔액 같은 시스템 수입은 특별수입이 아니므로 제외한다.
  /// (예전엔 giver 값 유무로만 걸렀는데, 정기용돈 내역을 편집하면 giver가
  ///  실수로 붙어 통계에 잡히던 문제가 있어 카테고리로도 명시적으로 거른다.)
  Future<Map<String, int>> incomeByGiver(String childId) async {
    final txs = await (select(transactionEntries)
          ..where((t) =>
              t.childId.equals(childId) & t.deletedAt.isNull() & t.flow.equals('income')))
        .get();
    final map = <String, int>{};
    for (final t in txs) {
      if (isSystemCategory(t.category)) continue;
      final g = t.giver;
      if (g == null || g.isEmpty) continue;
      map[g] = (map[g] ?? 0) + t.amount;
    }
    return map;
  }

  Future<Map<String, int>> expenseByCategory(String childId) async {
    final txs = await (select(transactionEntries)
          ..where((t) =>
              t.childId.equals(childId) & t.deletedAt.isNull() & t.flow.equals('expense')))
        .get();
    final map = <String, int>{};
    for (final t in txs) {
      // 과거 지출 일괄은 카테고리 없는 뭉치라 카테고리 통계에서 제외
      if (isPastSeedTx(t)) continue;
      // 투자 손실은 "무엇에 썼나"가 아니라 투자 결과라 소비 통계에서 제외
      if (t.category == kInvestLoss) continue;
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  /// key: 'yyyy-MM' -> {income: x, expense: y}
  Future<Map<String, Map<String, int>>> monthlyIncomeExpense(String childId) async {
    final txs = await (select(transactionEntries)
          ..where((t) => t.childId.equals(childId) & t.deletedAt.isNull()))
        .get();
    final map = <String, Map<String, int>>{};
    for (final t in txs) {
      // 시작 잔액(이월잔액)은 "받은 수입"이 아니므로 월별 수입 통계에서 제외
      if (t.flow == 'income' && t.category == kInitialBalance) continue;
      // 과거 일괄 시딩(정기용돈/지출)은 한 날짜에 뭉쳐 추세를 왜곡 → 제외
      if (isPastSeedTx(t)) continue;
      final key =
          '${t.date.year.toString().padLeft(4, '0')}-${t.date.month.toString().padLeft(2, '0')}';
      map.putIfAbsent(key, () => {'income': 0, 'expense': 0});
      if (t.flow == 'income') {
        map[key]!['income'] = map[key]!['income']! + t.amount;
      } else {
        map[key]!['expense'] = map[key]!['expense']! + t.amount;
      }
    }
    return map;
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'son_allowance.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
