# Heartcraft 데이터 설계 (DB v18)

규칙은 [PLAN.md](PLAN.md), 지금 구조는 [SCHEMA-NOW.md](SCHEMA-NOW.md).

> **기본 원칙이 바뀌었다(2026-12-21):** 할 일은 기록만, 하트는 칭찬 카드와 함께만([PLAN 0장](PLAN.md)).
> 그래서 아래 2장의 '받는 이유' 표 중 기본·보너스·노력·도전·전부 해냄·주간 하트 줄과,
> 할 일의 `hearts`·`verify`·`fadeStep`, 하루의 `settledAt`, 체크의 승인 칸은 **없앴다.**
> 원장 source는 `praise`(칭찬 하트) / `wish`(소원) / `fix`(정정) 셋뿐이다.

**구현 상태 (2026-12-21, `heart-db` 브랜치):** 표·마이그레이션·계산·소원·백업까지 만들었다.
코드는 `lib/data/heart_tables.dart`, `lib/services/heart_calc.dart`, `lib/services/heart_service.dart`.
아이별·월별 동기화도 만들었다(`lib/services/heart_sync.dart`, 문서 `families/{code}/heart/{childId}_{yyyyMM}`·`{childId}_meta`·`family_meta`). 화면은 아직이다. 만들면서 바뀐 점:
- 표 이름: `Notes`→`HeartNotes`, `Activities`→`HeartActivities`, `Seasons`→`HeartSeasons`(다른 기능과 헷갈리지 않게).
  할 일 묶음 열은 SQL 예약어를 피해 `group`→`taskGroup`. 작성자 열은 다른 표와 같게 `editedBy`.
- `HeartDays.settledAt` 추가: 아침 지급을 끝낸 시각. 이후 그날 체크는 잠긴다.
- 노력·도전도 **승인 즉시가 아니라 다음 날 아침에** 기본과 함께 준다. 지급·잠금 시점이 하나라 단순하다.
- '전부 해냄'(+2)은 기본 말고 노력·도전이 있는 날에만. 기본만 있는 날은 '기본 넷 다'(+1)로 끝난다(기본 최대 5 유지).
- 소원 신청 상태에 `rejected`(부모 거절) 추가.

## 0. 설계 원칙
1. **원장이 진실.** 하트 잔액은 저장하지 않고 `HeartLedger`를 더해서 계산한다(모의 투자 InvestTrades와 같은 방식).
2. **고정 id.** 같은 일은 어느 폰에서 해도 같은 id → 동기화 병합에서 한 줄로 합쳐진다(이자 `int_…`와 같은 방식).
3. **지우지 않고 표시.** 모든 표에 `updatedAt`, `deletedAt`. 체크 해제 = `deletedAt` 기록, 다시 체크 = `deletedAt` null로 되돌림.
4. **그날의 목록을 남긴다.** 할 일 목록을 나중에 바꿔도 지난 기록이 흔들리지 않게 하루 기록에 그날 목록을 복사해 둔다.
5. 기존 표를 쓸 수 있으면 새로 만들지 않는다: 아이의 할 일 제안은 `Requests`(type `heartTask`)를 그대로 쓴다.

## 1. 새 표 (9개)

| 표 | 하는 일 | id 규칙 |
|---|---|---|
| `HeartTasks` | 할 일 정의(부모가 관리) | uuid |
| `HeartDays` | 하루 묶음: 쉼 여부, 그날 할 일 목록 사본 | `hd_{childId}_{yyyyMMdd}` |
| `HeartChecks` | 할 일 하나의 체크·승인 상태 | `hc_{childId}_{yyyyMMdd}_{taskId}` |
| `HeartLedger` | 하트 받기·쓰기 원장 | 아래 2장 |
| `Wishes` | 소원 목록과 가격 | uuid |
| `WishOrders` | 소원 신청(신청 당시 이름·가격 저장) | uuid |
| `HeartNotes` | 칭찬 카드·자랑·고마워 한마디 | uuid |
| `HeartActivities` | 영어 일기·독서 기록·마음 일기·만든 것 | uuid |
| `HeartSeasons` | 시즌 주제(키울 마음)와 기간 | uuid |

```text
HeartTasks   childId, group(basic|effort|challenge|power), power?(1~6), title, timeLabel?,
             weekdays(월~일 비트 7개), hearts, verify(self|parent), sortOrder,
             startedAt, graduatedAt?, fadeStep(0=그대로, 1=반, 2=기록만)
HeartDays    childId, date, rest(bool), tasksSnapshot(JSON: 그날 할 일 id·제목·하트·확인방식)
HeartChecks  childId, date, taskId, checkedAt, status(done|waiting|approved|rejected),
             decidedBy?, decidedAt?, autoApproved(bool), memo?
HeartLedger  childId, date, kind(earn|spend|fix), source, amount(+/-), refId?, reason?, by
Wishes       childId?(null=가족 공통), title, price, icon, sortOrder, enabled
WishOrders   childId, wishId, titleAtOrder, priceAtOrder, status(requested|done|cancelled),
             requestedAt, decidedBy?, decidedAt?
Notes        childId(누구에 대한), author(아빠|엄마|첫째|둘째), kind(praise|brag|thanks),
             power?(1~6), message, date, photoKey?, ledgerId?(깜짝 하트를 같이 줬으면)
Activities   childId, type(english|reading|mind|made), date, title?, body?, photoKey?,
             aiHint?, parentReply?, repliedBy?, repliedAt?
Seasons      childId, power(1~6), title, startedAt, endedAt?, askedAt?(바꿀지 물어본 날)
```
- `Children`에 `heartEnabled`(bool, 기본 false) 추가. 둘째는 크면 켠다.
- 캐릭터 선택·사진첩 캐릭터 그림은 **기기 설정**(AppSettings)에 둔다. 동기화하지 않는다.

## 2. 하트 원장 id (중복 지급을 막는 핵심)

| 받는 이유 | source | id | 언제 생기나 |
|---|---|---|---|
| 기본 할 일 하나 | basic | `hg_{child}_{yyyyMMdd}_{taskId}` | 다음 날 아침, 승인된 체크마다 |
| 기본 넷 다 | basicAll | `hb_{child}_{yyyyMMdd}` | 다음 날 아침 |
| 노력·도전 | effort, challenge | `hg_{child}_{yyyyMMdd}_{taskId}` | 다음 날 아침(도전은 시도에) |
| 전부 해냄 | allDone | `ha_{child}_{yyyyMMdd}` | 다음 날 아침 |
| 이번 주 5일 이상 | week | `hw_{child}_{월요일}` | 가족회의에서 부모가 |
| 깜짝 하트 | surprise | uuid | 부모가 줄 때(칭찬 카드·활동에 붙일 수 있음) |
| 소원 쓰기 | wish | `hp_{orderId}` | 신청할 때(결정). 거절·취소 시 이 줄을 지워 돌려준다 |
| 부모 정정 | fix | uuid | 잘못 들어간 것만, 이유 필수 |

- **아침 지급은 어느 폰이든** 앱을 먼저 연 쪽이 계산해서 쓴다. id가 같으니 두 폰이 동시에 해도 한 줄.
- 지급이 끝난 날의 체크는 잠긴다(아이 화면에서 해제 불가). 부모 정정은 `fix` 줄로만 남긴다 — 원래 줄을 지우지 않는다.
- 하루 지나면 자동 승인: 아침 지급 계산 때 `waiting`이 하루 넘은 체크를 `approved` + `autoApproved=true`로 바꾼다.
- 잔액 = 삭제 안 된 원장 합계. 하트는 돈과 섞지 않으므로 `computeSummary`(돈 잔액)에 들어가지 않는다.

## 3. 먼저 고쳐야 할 지금 구조의 문제 ⚠️

1. **둘째를 넣으면 지워진다.** 동기화 뒤 `reconcileToSingleChild`가 거래가 가장 많은 아이 하나만 남기고,
   거래가 없는 다른 아이 프로필을 지운다. 하트를 쓰는 둘째가 돈 거래가 없으면 사라진다.
   → v18에서 이 정리를 '이름이 같은 중복 프로필만 합치기'로 바꾼다.
2. **아이 기기 판별이 '아들' 글자 하나.** `editedBy == '아들'`로 아이 폰을 알아본다.
   → 기기 설정에 `deviceChildId`를 두고 "이 폰은 어느 아이 것"으로 바꾼다(PLAN 5장).
3. **문서 하나에 전부 넣는 동기화의 크기 한계.** 지금은 가족 데이터 전체를 Firestore 문서 하나에 넣는다.
   Firestore 문서 하나는 최대 1MiB다. 하트는 날마다 줄이 쌓이고, 일기 글까지 들어가면 1~2년 안에 넘을 수 있다.
   → (결정 2026-12-21) 하트 데이터는 **아이별·월별 문서**(`families/{code}/heart/{childId}_{yyyyMM}`)로 나눠 올린다.
      돈 데이터는 지금처럼 두어 기존 동작을 건드리지 않는다.
4. **형제 분리.** 지금 구조는 아이 폰도 가족 데이터 전체를 받는다. 3번처럼 아이별 문서로 나누면
   동생 폰이 형의 하트 문서를 아예 받지 않게 할 수 있다(Firestore 규칙은 둘째 단계에서).

## 4. 사진
- 사진(밥 사진, 만든 것)은 동기화 문서에 넣지 않는다. `photoKey`만 저장하고 파일은 Firebase Storage
  `families/{code}/photos/{photoKey}.jpg`. 올리기 전에 긴 변 1280px로 줄인다.
- Storage·Firestore 규칙을 "그 가족 코드에 들어온 기기만"으로 고치는 게 사진 기능(PLAN 2단계)의 전제.

## 5. 내보내기·동기화에 넣을 것
- `serializeAll`/`applyImport`에 9개 배열 추가. JSON 형식 v3 → v4(옛 백업은 하트 배열이 없어도 열린다).
- 3번을 택하면 하트 배열은 `families/{code}` 문서가 아니라 아이별·월별 문서로 따로 올리고 받는다.

## 6. 테스트(만들 때 같이)
- 두 폰이 같은 날 아침 지급을 동시에 해도 하트가 한 번만 들어간다.
- 체크 → 해제 → 다시 체크 → 지급: 한 번만 들어간다. 지급 뒤 해제는 막힌다.
- 할 일 목록을 바꿔도 지난 날 기록·하트가 그대로다.
- 소원 신청 취소 시 하트가 돌아온다(쓰기 줄 `deletedAt`).
- 둘째를 추가하고 동기화해도 첫째·둘째가 모두 남는다.
