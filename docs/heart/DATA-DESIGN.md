# Heartcraft 데이터 설계 (DB v18)

규칙은 [PLAN.md](PLAN.md), 지금 구조는 [SCHEMA-NOW.md](SCHEMA-NOW.md).

**구현 상태 (2026-12-22, `heart-db` 브랜치):** 표·마이그레이션·계산·소원·백업·동기화까지 만들었다. 화면은 아직이다.
칸의 정확한 정의는 코드가 기준이다: `lib/data/heart_tables.dart`, `heart_calc.dart`, `heart_service.dart`, `heart_sync.dart`.

## 0. 설계 원칙
1. **원장이 진실.** 하트 잔액은 저장하지 않고 `HeartLedger`를 더해서 계산한다(모의 투자 InvestTrades와 같은 방식).
2. **고정 id.** 같은 일은 어느 폰에서 해도 같은 id → 동기화 병합에서 한 줄로 합쳐진다(이자 `int_…`와 같은 방식).
3. **지우지 않고 표시.** 모든 표에 `updatedAt`, `deletedAt`. 체크 해제 = `deletedAt` 기록, 다시 체크 = `deletedAt` null로 되돌림.
4. **그날의 목록을 남긴다.** 할 일 목록을 나중에 바꿔도 지난 기록이 흔들리지 않게 하루 기록에 그날 목록을 복사해 둔다.
5. 기존 표를 쓸 수 있으면 새로 만들지 않는다: 아이의 할 일 제안은 `HeartNotes`(kind `suggest`)를 쓴다(하트 문서로만 오가게).

## 1. 새 표 (9개)

| 표 | 하는 일 | id 규칙 |
|---|---|---|
| `HeartTasks` | 할 일 정의(부모가 관리) | uuid |
| `HeartDays` | 하루 묶음: 쉼 여부, 그날 할 일 목록 사본 | `hd_{childId}_{yyyyMMdd}` |
| `HeartChecks` | 할 일 하나의 체크(기록만) | `hc_{childId}_{yyyyMMdd}_{taskId}` |
| `HeartLedger` | 하트 받기·쓰기 원장 | 아래 2장 |
| `Wishes` | 소원 목록과 가격 | uuid |
| `WishOrders` | 소원 신청(신청 당시 이름·가격 저장) | uuid |
| `HeartNotes` | 칭찬 카드·자랑·고마워 한마디 | uuid |
| `HeartActivities` | 영어 일기·독서 기록·마음 일기·만든 것 | uuid |
| `HeartSeasons` | 시즌 주제(키울 마음)와 기간 | uuid |

```text
HeartTasks      childId, taskGroup(basic|effort|challenge|power), power?(1~6), title, timeLabel?,
                weekdays(월~일 비트 7개), sortOrder, startedAt, graduatedAt?
HeartDays       childId, date, rest(bool), tasksSnapshot(JSON: 그날 할 일 id·제목·묶음)
HeartChecks     childId, date, taskId, checkedAt, memo?
HeartLedger     childId, date, kind(earn|spend|fix), source(praise|wish|fix), amount(+/-), refId?, reason?
Wishes          childId?(null=가족 공통), title, price, icon, sortOrder, enabled
WishOrders      childId, wishId, titleAtOrder, priceAtOrder, status(requested|done|cancelled|rejected),
                requestedAt, decidedBy?, decidedAt?
HeartNotes      childId(누구에 대한), author, kind(praise|brag|thanks), power?, message, date, photoKey?, ledgerId?
HeartActivities childId, type(english|reading|mind|made), date, title?, body?, photoKey?,
                aiHint?, parentReply?, repliedBy?, repliedAt?
HeartSeasons    childId, power, title, startedAt, endedAt?, askedAt?
```
- `HeartNotes.kind`는 praise(칭찬) · brag(자랑) · suggest(할 일 제안) · seen('봤어요')를 쓴다. seen의 id는 `hs_{대상 id}`로 고정이라 두 부모가 눌러도 한 줄이고, 답장 글이 있으면 message에 담는다.
- `Children`에 `heartEnabled`(bool, 기본 false) 추가. 둘째는 크면 켠다.
- 캐릭터 선택·사진첩 캐릭터 그림은 **기기 설정**(AppSettings)에 둔다. 동기화하지 않는다.

## 2. 하트 원장 id

| 이유 | source | id | 언제 생기나 |
|---|---|---|---|
| 칭찬 하트 | praise | uuid | 부모가 칭찬 카드와 함께 줄 때 |
| 소원 쓰기 | wish | `hp_{orderId}` | 신청할 때. 거절·취소하면 이 줄을 지워 돌려준다 |
| 부모 정정 | fix | uuid | 잘못 들어간 것만, 이유 필수. 원래 줄은 지우지 않는다 |

- 체크해도 하트는 생기지 않는다. 아침 지급·승인·보너스는 없앴다([PLAN 0장](PLAN.md)).
- 잔액 = 삭제 안 된 원장 합계. 돈 잔액(`computeSummary`)과 섞지 않는다.
- 소원을 들어줄 때도 `hp_` 줄을 같은 시각으로 다시 적는다. 취소와 들어주기가 두 폰에서 겹쳐도 신청과 하트가 같은 쪽으로 합쳐진다.
- 지난 날의 할 일 목록은 고정하고, **오늘** 목록은 부모가 할 일을 바꾸면 따라간다.
- 자동으로 만든 하루 기록은 '지금' 시각을 쓰지 않는다. 다른 폰에서 부모가 정한 '쉼'을 덮어쓰지 않기 위해서다.

## 3. 먼저 고쳐야 했던 구조의 문제 (1·2는 PR #4, 3·4는 `heart-db`에서 고침)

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
[SECURITY.md](SECURITY.md)의 '사진 저장'이 기준이다: Firestore 문서 하나에 한 장, 300KB 이하로 줄여 넣는다. 표에는 `photoKey`만 둔다.

## 5. 내보내기·동기화에 넣을 것
- `serializeAll`/`applyImport`에 9개 배열 추가. JSON 형식 v3 → v4(옛 백업은 하트 배열이 없어도 열린다).
- 3번을 택하면 하트 배열은 `families/{code}` 문서가 아니라 아이별·월별 문서로 따로 올리고 받는다.

## 6. 테스트(만들 때 같이)
- 체크 → 해제 → 다시 체크한 것이 다른 폰에서도 살아난다.
- 소원 취소와 들어주기가 두 폰에서 겹쳐도 하트가 공짜로 돌아오지 않는다.
- 할 일 목록을 바꿔도 지난 날 기록·하트가 그대로다.
- 소원 신청 취소 시 하트가 돌아온다(쓰기 줄 `deletedAt`).
- 둘째를 추가하고 동기화해도 첫째·둘째가 모두 남는다.
