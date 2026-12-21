# 하트 도입 전 데이터 구조

현재 SQLite에 저장하는 **Drift 스키마는 v17**이고, 백업과 가족 동기화에 쓰는 **JSON 형식은 v3**이다.
DB에 선언된 표 14개 중 13개를 내보낸다. [하트 계획](PLAN.md)의 v18과 하트 원장은 아직 구현되지 않았다.

## 로컬 표와 JSON 배열

앱은 문서 디렉터리의 `son_allowance.sqlite`에 데이터를 저장한다.
아래 표와 열 이름은 [app_database.dart](../../lib/data/app_database.dart#L15)의 Dart 선언을 따른다. 내보낸 열 이름은 JSON에서도 그대로 쓴다.

| Drift 표 | JSON 배열 | 저장 내용 |
|---|---|---|
| `Children` | `children` | 자녀 프로필과 지급·보상·투자 설정. `avatarPath`는 기기에만 남는다. |
| `AllowanceSchedules` | `allowanceSchedules` | 정기용돈 지급 예정일, 금액, 지급 여부 |
| `TransactionEntries` | `transactionEntries` | 수입(`income`)과 지출(`expense`) 원장 |
| `StockTransfers` | `stockTransfers` | 실제 주식계좌 이체와 선택 입력한 매수 정보 |
| `Goals` | `goals` | 저축 목표 금액과 달성 시각 |
| `AllowanceRates` | `allowanceRates` | 용돈 금액 변경 이력과 사유 |
| `Requests` | `requests` | 보너스·저축 목표·주식 요청과 처리 결과 |
| `Tiers` | `tiers` | 가족 공통 저축 등급(`savings`, `weekly`)과 보상 |
| `Promises` | `promises` | 약속별 적용 여부와 연이율 가산 폭 |
| `PromiseComments` | `promiseComments` | 약속 댓글(`comment`)과 상태 변경(`status`) |
| `QuizAttempts` | `quizAttempts` | 문제별 답변, 정답 여부, 지급한 보상 |
| `Investments` | `investments` | 구버전 모의 투자 건별 매수·청산 기록 |
| `InvestTrades` | `investTrades` | 현재 모의 투자 주 단위 매수(`buy`)·매도(`sell`) 원장 |
| `ChangeLogs` | 제외 | 기기 내 변경 이력 |

### 열과 DB 기본값

- 모든 표의 기본 키는 문자열 `id` 하나다. `ChangeLogs` 외 13개 표에는 `DateTime updatedAt=현재`와 `DateTime deletedAt?`가 있다.
- 이 중 `Children`과 `Tiers`를 뺀 11개 표에서 `String childId`는 `Children.id`를 가리킨다.
- 일반 조회와 잔액 계산은 `deletedAt`이 null인 행을 사용한다. 소프트 삭제 시 행을 남기고 `deletedAt`과 `updatedAt`을 함께 갱신한다.
- `linkedScheduleId`는 `AllowanceSchedules.id`, `promiseId`는 `Promises.id`를 가리킨다. DB 외래 키 제약은 선언하지 않았다.
- 아래는 공통 열을 뺀 목록이다. `?`는 null 허용, `=`는 DB 기본값, `현재`는 `currentDateAndTime`을 뜻한다.

```text
Children
  String   name, stockAccountLabel?, avatarPath?
  int      weeklyAllowanceDefault=0, payDayOfWeek=1, autoTransferThreshold=100000
  int      bonusDayOfWeek=4, bonusThreshold=1000, bonusAmount=500, interestPeriod=0, quizReward=10
  bool     bonusEnabled=true, interestEnabled=false, interestUseBankRate=true
  double   interestPercent=1.0, interestMultiplier=1.0, investLimitPercent=10.0
  DateTime createdAt=현재
AllowanceSchedules
  DateTime scheduledDate, paidDate?
  int      amount
  bool     isPaid=false
  String   editedBy=''
TransactionEntries
  DateTime date
  String   flow, category, memo?, linkedScheduleId?, giver?, editedBy=''
  int      amount
StockTransfers
  DateTime date
  int      amount
  String   memo?, ticker?, companyName?, editedBy=''
  double   shares?
Goals
  String   title, editedBy=''
  int      targetAmount
  DateTime createdAt=현재, achievedAt?
AllowanceRates
  int      amount
  String   note?, editedBy=''
  DateTime changedAt=현재
Requests
  String   type, title?, memo?, status='pending', createdBy='', resolvedBy?, editedBy=''
  int      amount=0
  DateTime createdAt=현재, resolvedAt?
Tiers
  String   kind, title, icon, reward?
  int      sortOrder, threshold
Promises
  String   title
  double   bonusPercent=0.3
  bool     enabled=true
  int      sortOrder=0
  DateTime createdAt=현재
PromiseComments
  String   promiseId, author='', kind='comment', message?
  bool     statusEnabled?
  DateTime createdAt=현재
QuizAttempts
  String   questionId
  DateTime weekStart, answeredAt=현재
  bool     firstTry=false, correct=false
  int      pickedIndex?, reward=0
Investments
  String   indexKey, label, symbol
  int      amount, returned?
  double   buyValue, sellValue?
  DateTime buyAt=현재, soldAt?
InvestTrades
  String   indexKey, label, symbol, kind
  int      shares, pricePerShare, fee=0
  double   indexValue=0
  DateTime tradedAt=현재
ChangeLogs
  String   entityType, entityId, editedBy, summary
  DateTime changedAt=현재
```

## 마이그레이션과 잔액

- 소스에서 [`@DriftDatabase`](../../lib/data/app_database.dart#L310) 바로 뒤에 선언된 클래스는 `TierScoreStep`이다. `AppDatabase`는 [390행](../../lib/data/app_database.dart#L390)에 있다.
- [마이그레이션](../../lib/data/app_database.dart#L401)은 새 DB에서 `createAll()`을 호출하고, 기존 DB에서는 `onUpgrade`의 `from < 버전` 조건을 순서대로 실행한다.
- v17에서 `InvestTrades`를 만들고 삭제되지 않은 `Investments`를 `mig_buy_{원본id}`로 옮긴다. 매도한 건은 `mig_sell_{원본id}`도 만든다. 수수료는 0이다.
- 구형 표도 백업·병합에 남는다. 이미 v17인 DB에 `investments`만 들어 있는 JSON을 가져올 때는 이 변환을 실행하지 않는다.
- [computeSummary](../../lib/data/app_database.dart#L2253)는 자녀별 미삭제 행에서 잔액을 계산한다. 잔액은 수입 합계 + 이월잔액 − 지출 − 주식계좌 이체 − 모의 투자 잔여 매수원가다. 원가는 `InvestTrades`에서 집계한다.

## 두 기기에서 같은 지급을 식별하는 방법

| 대상 | 고정 ID와 기준 |
|---|---|
| 정기용돈 | 새 일정은 `as_{childId}_{yyyyMMdd}`(지급 예정일), 지급 거래는 `sch_{scheduleId}`. 일정 ID가 이미 쓰였으면 새 일정에 UUID를 쓸 수 있다. |
| 절약 보너스 | 직접 지급과 요청 승인 모두 `bonus_{childId}_{yyyyMMdd}`를 쓴다. 날짜는 지급 주의 월요일이다. |
| 이자 | 수동·자동 지급 모두 `int_{childId}_{yyyyMMdd}`를 쓴다. 주간은 월요일, 월간은 1일이 기준이다. |
| 퀴즈 | 답변은 `quiz_{childId}_{questionId}`, 보상이 양수이면 수입은 `quizr_{childId}_{questionId}`다. |
| 요청 처리 | `wishlist`의 목표와 `stock`의 이체는 각 표에 `req_{requestId}`로 기록한다. `bonus`는 주간 보너스 규칙을 따른다. |

- `approveRequest`와 `fulfillStockRequest`는 로컬에서 요청이 삭제되지 않았고 여전히 `pending`인지 확인한다. 승인하면 `approved`, 거절하면 `rejected`로 남는다.
- 정기용돈·보너스·이자 재지급 시 같은 거래의 `deletedAt`을 명시적으로 null로 되돌린다.
- 고정 ID는 같은 표의 같은 지급을 한 행으로 합친다. 서로 다른 ID로 두 기기가 동시에 쓴 금액의 합계가 잔액을 넘는지는 이 병합으로 검증할 수 없다.

## JSON 백업과 가져오기

- [serializeAll](../../lib/services/export_import_service.dart#L32)은 `all…Raw()`로 삭제 행까지 읽고 `version`, `exportedAt`, `exportedBy`와 13개 배열을 담는다. 일시는 ISO 8601 문자열이다.
- `buildExportFiles`는 복원용 JSON과 참고용 TXT를 만든다. 전달받은 `settings`는 JSON에만 선택적으로 담고, `applyImport`는 표만 병합한다.
- [previewImportData](../../lib/services/export_import_service.dart#L148)와 [applyImport](../../lib/services/export_import_service.dart#L204)는 표별로 `id`를 비교한다. 새 ID는 추가하고, 기존 ID는 수신한 `updatedAt`이 더 늦을 때만 갱신한다. 동률이면 로컬 행을 유지한다.
- 삭제도 `deletedAt`이 있는 행으로 전파한다. 수신 배열에 빠진 로컬 행은 유지한다. 배열이 없으면 빈 목록으로 보고, 유효한 문자열 ID가 없거나 적용에 실패한 행은 건너뛴다.
- `updatedAt`을 읽지 못하면 비교에는 유닉스 기준 시각을, 삽입 시에는 현재 시각을 쓴다. `Promises.bonusPercent` 누락 시 가져오기 기본값은 0.1이다.

## Firestore 가족 동기화

- [FamilySyncService](../../lib/services/sync_service.dart#L19)는 로그인 사용자가 없으면 익명 로그인하고 `families/{code}` 문서 하나를 구독한다.
- `tableUpdates()`의 마지막 변경 후 1.2초가 지나면 `_pushNow`가 `serializeAll()`을 호출한다. 이때 `settings`는 전달하지 않는다.
- `set`에 `SetOptions(merge: true)`를 지정해 `data`에 표별 배열 전체를 쓴다. 문서의 `updatedAt`은 서버 시각이고 `updatedBy`는 기기 사용자다. 행별 병합에는 각 행의 `updatedAt`을 쓴다.
- 아이 기기(`_editedBy == '아들'`)는 업로드할 때 `children`만 뺀다. 다른 배열은 모두 전송하며 수신 시에도 자녀별 필터가 없다. 이 경로에는 부모 승인 권한 검사가 없다.
- 부모 암호 정보가 있으면 문서 최상위 `parentPasscode`에 `hash`와 `salt`를 담는다. 수신 시 데이터 비교보다 먼저 처리한다.
- `_signatureOf`는 맵 키를 정렬한 JSON 문자열이다. 배열 순서와 `exportedAt`도 비교에 포함되므로 행이 같아도 내보낸 시각이 다르면 다른 값이 된다.
- 이전 비교값과 같으면 일반 업로드나 [원격 데이터 병합](../../lib/services/sync_service.dart#L155)을 건너뛴다. 강제 업로드는 비교 결과와 무관하게 진행한다.
- 수신한 `data`는 파일과 같은 절차로 기기에서 병합한다. 이어서 `reconcileToSingleChild`로 프로필을 정리하고 `tidySchedulesAfterSync`로 자녀별 중복 일정을 정리한다.
- **다자녀 주의** — [프로필 정리](../../lib/data/app_database.dart#L763)에서는 미삭제 거래와 주식계좌 이체 건수의 합이 가장 큰 자녀를 대표로 고른다. 나머지 자녀는 두 건수가 모두 0이면 약속·퀴즈 기록이 있어도 프로필을 소프트 삭제한다.
