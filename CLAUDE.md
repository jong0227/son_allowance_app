# Lifecraft (하트 + 용돈 가족 앱, 옛 이름 Moneycraft)

부모(아빠/엄마)가 각자 안드로이드 폰에서 아이의 용돈을 관리하고, 아이는 자기 폰에서
잔액·목표를 보고 경제를 배우는 Flutter 앱. 로컬 저장(drift) + Firebase 실시간 동기화.
대상 기기: 갤럭시 Z 폴드7 / 플립5 (안드로이드 전용).

## 📍 현재 진행 상황 / 다음 할 일 (이어받기용)
현재 버전: **v2.12.0+85** (앱 표시명 "Lifecraft"). 배포 이력은 `gh release list`로 확인.

- **설정**(`settings_screen.dart`): 첫 화면은 자주 쓰는 것과 묶음 목록(`SettingsGroup`)뿐이다. 새 설정은 알맞은 묶음 안에 넣을 것.
  Heart에서는 톱니바퀴가 `SettingsPage`를 연다.
- **맨 위 줄**(`LifeTopBar`): 왼쪽 Lifecraft 글씨, **정가운데** 지금 모드 단추(누르면 Heart·Money / Math·Science / Time이 펼쳐짐), 오른쪽 얼굴과 톱니바퀴. 폰 카메라에 가리지 않게 단추를 키우지 말 것. 다섯 모드에서 자리가 같다(테스트 있음).
- **아이 고르기**(`children_screen.dart`): 부모 폰에 아이가 둘 이상이면 설정 맨 위 '아이 바꾸기'에서 고르고 빈 프로필을 치운다. 고른 아이는 `selectedChildId`로 이 폰에만 기억한다.
  가족에 연결할 때는 가족이 쓰던 아이를 먼저 보여 준다(`reconcileToSingleChild(family:)`). 이름이 다른 프로필은 저절로 지우지 않는다. 저절로 들어간 기본 할 일은 기록으로 세지 않는다.
- **수학·과학 지도**(`map_screen.dart`, `assets/maps/`): 웹 화면으로 띄우는 HTML 한 파일. 소스는 저장소 밖 `C:\dev\lifecraft-maps`. 약속과 '놀이터'는 `docs/MAPS.md`.
  유튜브 영상은 앱 안의 `video_screen.dart`에서 그 영상 하나만 연다(아이 폰은 유튜브가 막혀 있다).
- **시간표 모드 Time**(`time_screen.dart`, `lib/timetable/`): 가족 시간표 앱(family_timetable) 0.1.21의 '오늘'·'시간표'·일정 자세히 화면을 **그대로 옮긴 것**. 고치는 단추만 뺐다.
  그 앱의 화면이나 '오늘 쓰는 시간표' 규칙이 바뀌면 여기에도 옮길 것(`time_logic_test`는 그 앱의 테스트). 색과 글씨는 `lib/timetable/core/design`이고 Lifecraft 토큰과 섞지 않는다.
  Firestore `timetable_families/{코드}`를 읽는다(`schedule_provider.dart`). 쓰는 것은 부모의 **시간표 붙여넣기** 하나뿐이다. 그 앱의 가족 코드는 폰마다 한 번 넣고 이 폰에만 둔다. 체험·시험용 앱은 `schedule_sample.dart`의 예시만.
  붙여넣기(`paste_screen.dart`, `timetable_text.dart`)는 클로드가 짠 `[가족시간표]` 글을 읽어 바뀌는 곳을 보여 준 뒤 넣는다. 형식은 가족 시간표 앱의 같은 파일, 스킬(`skill/family-timetable-paste`)과 **셋을 같이** 고칠 것.
  저장은 그 앱과 같은 문서를 같은 차례로 쓰고(`paste_writer.dart`, 수정 기록 포함) 그 앱에서 되돌린다. 아이 폰과 체험에서는 단추가 없다.
- **구버전 용돈 디자인**(`lib/classic/`, `classic_provider.dart`): v1.33.1 화면을 옮겨 둔 것. 용돈 홈 맨 위 단추나 설정에서 오가고 이 폰에만 기억한다.
  용돈 화면에 새 기능을 넣으면 **구버전에도 같이** 넣을 것. 계산과 저장은 두 디자인이 같은 코드를 쓴다.
- **앱 안 업데이트**(`update_service.dart`, `widgets/update_dialog.dart`, `AppUpdater.kt`): 하루 한 번 앱을 열 때 `releases/latest`를 보고,
  APK를 캐시에 받아 GitHub의 sha256과 견준 뒤 PackageInstaller로 자기 자신을 업데이트한다. 같은 패키지·높은 versionCode·같은 서명만 받는다.
  끊기면 받은 데서부터 이어받고(Range), 까닭을 화면에 말로 보여 준다. 아이 폰은 브라우저가 막혀 있어 앱 안에서 끝나야 한다.
  릴리스에는 진짜 앱 APK를 **하나만** 올릴 것(첫 번째 .apk를 받는다). 시험용 앱과 디버그 빌드에서는 저절로 확인하지 않는다.
- **하트 모드(Heartcraft) 추가** (PR #4~#7, DB v18). v1.34.0은 **시험판(pre-release)**으로만 올렸다.
  시험판은 앱의 업데이트 확인(`releases/latest`)에 안 잡힌다. 정식 v1.34.1은 시험판 폰에서도 업데이트를 확인할 수 있다.
  - **아이 폰에서는 하트가 늘 켜져 있다**(`LifeShell`이 꺼져 있으면 켜서 동기화한다). 부모 폰에서는 하트가 켜진 아이(`Children.heartEnabled`)에게만 모드 단추가 나온다.
  - 원칙: **할 일은 기록만, 하트는 부모의 칭찬 카드로만** 생긴다(`HeartService.praise`).
    마음·도전 할 일도 다른 할 일처럼 한 번 눌러 체크한다. 이야기는 체크한 뒤 남기고 싶을 때만 쓴다.
  - 부모 탭은 칭찬하기 / 아이 기록 / 할 일·소원 / 가족회의. '아이 기록'은 아이 화면을 **보기만** 한다(체크·쓰기 없음).
    칭찬하기는 오늘 / 어제 / 이야기 / 보낸 카드 중 하나만 보여 준다(위아래로 길어지지 않게). 오늘·어제 카드에는 한 일과 아직 안 한 일이 모두 나온다. Heart|Money 단추와 얼굴은 두 모드에서 같은 자리다.
  - **스티커 도감**(`data/stickers.dart`, `sticker_screen.dart`): 이야기를 남기면 아이가 **세트를 고르고** 그 세트에서 없는 것 하나가 무작위로 나온다(`sticker_pick.dart`).
    받을 수는 이야기 수에서 센다(하루 3개까지). 고르기 전에 모은 것은 차례대로 센 수를 `HeartNotes` kind `'stickerbase'`에 한 번 적고, 그 뒤에 받은 것은 kind `'sticker'`로 남긴다(`StickerBook`). 이야기를 지워도 모은 스티커는 남는다. 하트와 이어 주지 않고, '연속 ○일'도 세지 않는다.
    이어 쓴 날은 **영어 일기에서만** 불꽃으로 보여 준다(`diaryStreak`, 저장하지 않고 센다). 끊겨도 끊겼다고 말하지 않는다.
    순서를 바꾸면 이미 모은 스티커가 바뀌므로 **새 그림은 뒤에만** 붙일 것(8판 96장, 새 판은 금빛 바퀴 앞에 끼므로 누가 96장을 넘긴 뒤에는 순서를 다시 생각할 것). 뒤의 다섯 판은 `C:\dev\lifecraft-maps\stickers`의 도구로 만들고 `stickerFacts`에 한 줄 사실이 있다. 모은 스티커는 눌러서 갤러리에 저장한다(`Gallery.kt`, 체험에서는 막음).
    맨 아래 '저축 등급' 판은 용돈 모드 등급(Tiers 'savings')이다. 역대 최고 저축 점수(`TierScoreBreakdown.peakScore`)로 열려
    돈을 써도 사라지지 않는다. 주간 저축률 등급은 월요일마다 100%로 시작해 스티커로 쓰지 않는다.
  - **하트 게임 7가지**(`games_screen.dart`, `game_stages.dart`, `marble_stage.dart`, `roulette_screen.dart`): 구슬·사다리·낚시·상자·룰렛.
    모두 `HeartService.spin` 하나를 쓴다. 결과를 **먼저 저장**하고 화면은 그 결과에서 끝난다. 선물·확률·횟수를 게임마다 다르게 하지 말 것.
    구슬은 `marble_race.dart`가 Forge2D(순수 다트인 **0.14 고정**, 0.15부터 C 컴파일 필요)로 승자를 정하고, 뽑힌 선물을 이긴 구슬에 넣는다.
    lazygyu/roulette(MIT)의 카메라·슬로모션 생각을 참고했고 코드·지도는 새로 만들었다. '마블 룰렛'은 상표라 이름으로 쓰지 않는다.
    대결(`services/duel.dart`, `duel_stage.dart`, `data/duel_cast.dart`)은 모두 자동으로 싸우고, 뽑힌 선물을 마지막에 남은 선수에게 준다. 무기 세기(`DuelWeapon.power`)를 바꾸면 `duel_test`가 이기는 비율을 본다.
    스킨을 쓰면 스킨 친구가 선수로 나오고, 스티커 선수 그림은 `assets/heart/duel/`이다. 다른 회사 게임의 이름이나 그림은 쓰지 않는다.
    **하트 없이** 한다. 게임으로 하트가 생기지는 않고 할인권(3·5개)이 나와 가게에서 쓴다. 부모가 선물을 빼면 그 횟수를 돌려준다.
    나온 선물과 할인권은 **쿠폰함**(`coupon_box.dart`)에 모인다. 상태는 `requested`(상자에 있음) → 아이가 부탁하면 `asked` → `done`.
    부모 화면 맨 위에는 `asked`만 올라온다. 새 쿠폰 수는 아이 폰의 `openedCardsProvider`(`box_{id}`)로 센다.
    **뽑기권**: 놀이터 완주(장면마다 만져야 함)·지도 심화 문제·이번 주 퀴즈 3문제·Brilliant 체크로 받는다(`earnTicket`, `HeartNotes` kind `'ticket'`).
    하루 1장(퀴즈는 따로)·일주일 3장(`HeartRules.ticketsPerWeek`), 같은 놀이로는 한 번만, 안 쓰면 남는다. 부모가 준 특별 뽑기권(`giveTickets`, message가 `gift.`로 시작)은 한도에 넣지 않는다. 무료 2번을 먼저 쓴다. 쓴 줄은 `spint_{뽑기권 id}~`.
    지금 받을 수 있는지는 `ticketGuideProvider`가 정하고 하트 게임 맨 위(`ticket_guide.dart`)와 놀이터·퀴즈의 한 줄(`ticket_strip.dart`)이 같이 쓴다. 규칙은 `HeartService.ticketChance` 하나다.
    **돌아가며 하기**: 한 게임은 모든 게임을 한 번씩 할 때까지 잠긴다(`playedGames`, `HeartNotes` kind `'game'`, id `hg_{뽑기 줄 id}`). 체험에서는 잠기지 않는다.
    부모가 켜야 나온다. 꽝 없음·같은 확률·무료는 일주일 2번. 새 표 없이 `Wishes`(꺼짐+가격 0 = 선물)와
    `WishOrders`(`spin_gift` / `spin_coupon`)를 쓴다. 할인권 줄의 `priceAtOrder`는 **할인 하트 수**다.
  - **보물 광산**(`mine_stage.dart`, 규칙 `services/mine.dart`): 블록을 두드리고 문질러 깬다. 나올 선물은 먼저 저장돼 있고 잘하고 못하는 것은 선물을 바꾸지 않는다.
    가만히 있어도 꼭 끝난다(테스트 있음). 폭탄 비율을 올리면 저절로 끝없이 터지니 주의할 것.
  - **뽑기 초기화 쿠폰**(`resetCoupon`, `useReset`): 모든 게임의 선물에 늘 하나 들어 있고 아이가 부탁 없이 바로 쓴다. `HeartNotes` kind `'game'`에 `reset`을 남겨 바퀴를 새로 시작한다.
    합치면 뽑기권(`bonus.`, 한도에 안 셈)이 한 장씩 더 붙고, 히든은 `free`를 남겨 그 주 일요일까지 잠그지 않는다.
    게임을 새로 더하면 `_gameSince`에 날짜를 적는다(적지 않으면 지난 바퀴가 다시 계산돼 모두 잠긴다).
  - **하트로 뽑기권 사기**(`HeartRules.ticketPrices`, `buyTickets`): 1·2·3·5장이 하트 20·30·40·50개. 사면 바로 쓸 수 있고 받는 한도에 안 세며 되돌릴 수 없다. 장부 source는 `'ticket'`이다.
  - **저축 등급 보상 쿠폰**(`giveTierCoupons`, id `tc_{아이}_{등급}`): 용돈 등급에 닿으면 `LifeShell`이 쿠폰함에 넣는다. 등급마다 한 번뿐이고 합치거나 섞을 수 없다.
    이미 현실에서 준 보상은 부모가 '이미 줬어요'로 치운다.
  - **쿠폰 합치기**(`data/coupon_levels.dart`, `coupon_merge.dart`): 똑같은 쿠폰 두 장이 다음 단계 한 장이 된다(1~5단계, 5단계는 '히든'). 아이만 합치고 되돌리지 못한다.
    이름이 다른 같은 단계 두 장은 **섞기**(`mixCoupons`)로 같은 단계의 다른 쿠폰 한 장이 된다. 나올 것은 `mixPool`이 정하고 모두 같은 확률이다.
    단계는 **이름에서 읽는다**(새 칸 없음). 사다리 이름을 바꾸면 이미 가진 쿠폰의 단계가 사라지니 바꾸지 말 것. 첫 이름은 `spinStarters`와 같아야 한다(테스트 있음).
    합친 두 장은 `WishOrders.status` `'merged'`, 새 쿠폰 id는 `cm_`로 시작한다. 할인권은 하트 수를 더한다.
  - **사진 붙이기**(`photo_store.dart`, `widgets/photos.dart`): 이야기(3장)·댓글(1장)·바라는 점(3장). 긴 변 1080, 150KB 안의 JPG로 줄이고 위치 정보를 버린다.
    그림은 DB에 넣지 않고 폰 폴더 `photos/`와 Firestore `heart/ph_{key}`(month `'photo'`)에 둔다. 어느 글의 사진인지는 `HeartNotes` kind `'photo'`, id `hj_{글 id}`.
    AI에 보내지 않고, 체험에서는 막고, 내보내기와 안드로이드 백업에는 들어가지 않는다.
  - **칭찬 카드 하트 고치기**(`HeartService.setPraiseHearts`): 보낸 카드의 하트를 부모가 나중에 준다. 장부 id가 `hl_{카드 id}`로 정해져 두 폰에서 해도 한 번만 센다.
  - **가족회의**(`week_pitch.dart`, `meeting_screen.dart`): 아이가 요일마다 한 일을 돌아보고(자랑 최대 7개) → 한 줄씩 덧붙이고 → 한 장씩 넘기며 발표한다. `HeartNotes` kind `'week'`,
    id `hw_{아이}_{월요일}`. **부모가 써 준 칭찬 글은 아이의 자랑(`picks`)에 넣지 않는다.** 카드 id로 `cards`에 따로 두고 늘 누가 썼는지와 함께 보인다.
    들은 부모는 한마디(`'weekback'`)와 주말 선물(`'weekgift'`)을 정한다. 선물은 정해진 뒤에만 아이에게 보인다. 빠뜨린 일은 아이에게 보여 주지 않고, 하트나 보상을 약속하지 않는다.
  - **AI 영어 친구**(`buddy_screen.dart`, `buddy_provider.dart`, `services/english_buddy.dart`): Claude API와 이야기하며 영어 일기를 쓴다.
    인증키는 **폰의 파일(`ai_key.txt`)에만** 둔다. 코드·동기화·내보내기·안드로이드 백업(`res/xml`)에 그대로 넣지 말 것.
    부모 폰의 키는 `KeyShare`·`KeyBox`가 아이 폰의 자물쇠로 잠가서만 건넨다(`keyask`·`keymail`, 받으면 비운다). 처음 한 번은 부모가 두 폰의 숫자를 견주고 눌러야 간다. 그 뒤 같은 폰의 부탁은 묻지 않고 보낸다(`keyResendProvider`). 아이 폰은 제가 부탁한 것만 받는다. 여는 열쇠는 아이 폰의 `ai_box.txt`. 아이가 켤 때 부모 암호는 묻지 않는다.
    이름은 보내지 않는다. 대화는 `HeartNotes` kind `'chat'`으로 남아 부모가 설정에서 본다. 시험용 앱은 정해진 대답(`SampleBuddy`). 부모가 하루 횟수·월 사용량을 정하고 아이는 그 안에서 오늘의 목표를 정한다.
    AI가 말마다 `topic`(diary/off/worry)을 고르고, diary가 아니면 **앱이 AI의 말을 버리고 정해 둔 말만** 보여 준다(`buddyOffLine`·`buddyWorryLine`).
    **번역기가 아니라 영어 선생님이다.** 아이가 먼저 영어로 쓰고 AI는 틀린 곳만 고치거나(`BuddyHelp.fix`) 힌트만 준다(`hint`). 새 표현은 `more`로 하나씩.
    거의 한국어로 쓴 말(`mostlyKorean`)은 앱이 표시해서 보내고, AI가 번역해도 버리고 힌트만 보여 준다. 보내기를 막지는 말 것(걱정되는 말을 AI가 알아들어야 한다).
    하루 횟수는 처음부터 '마음껏'(`buddyFree`)이고 한 달 토큰이 요금을 막는다. 한도는 부모가 정하고(하루 횟수·한 달 토큰, `BuddyUse`), 아이는 그 안에서 오늘 횟수를 정한다. 이 폰의 SharedPreferences에만 센다.
    토큰은 응답의 usage로 세며 나온 토큰은 5배로 친다. 계정에 남은 요금은 인증키로 볼 수 없다.
  - **가족회의 탭·AI 한 주 정리**(`family_tab.dart`, `week_report.dart`, `services/week_reporter.dart`): 아이 하트 화면의 다섯째 탭. 고르기 → 내 말로 쓰기 → 발표하기.
    ⚠️ **AI는 기록을 정리하고 질문만 한다.** 자랑을 고르거나, 이유나 발표할 말을 대신 쓰지 않는다. 아이가 스스로 돌아보는 것이 뜻이라 그런 칸을 `WeekReport`에 다시 넣지 말 것.
    금요일 저녁 6시(`isMeetingTime`)부터 AI가 **먼저** 정리해 둔다. `HeartNotes` kind `'report'`, id `hr_{아이}_{월요일}`. 정리한 내용은 아이가 고른 칸(`WeekPitch.show`)만 발표에 나온다.
    AI가 꺼진 폰에서는 앱이 정해 둔 질문이 나온다. 영어 친구와 같은 인증키·횟수·토큰을 쓴다. 보내기 전에 이름을 가리고(`hideNames`), 주고받은 말은 `'chat'`으로 남는다. 체험은 `SampleReporter`.
    자랑 글 'O번 중 O번'의 숫자는 날마다 바뀌므로 볼 때마다 `WeekPitch.renew`로 맞춘다. 부모 가족회의의 '발표 화면 같이 보기'는 아이와 같은 `PitchShowPage`다.
  - **숙제가 없었어요**: 제목에 '숙제'가 든 할 일(`canBeNone`). `noneOf(할 일 id)`를 체크 줄로 남기고 `DayView`가 목록에서 뺀다. 한 것으로도 안 한 것으로도 세지 않는다.
  - **소원 물어보기·앱에 바라는 점**(`ask_screen.dart`, `Ask`): `HeartNotes` kind `'ask'`·`'idea'`, id `hq_{uuid}`. 소원은 부모가 하트 수를 정해 가게에 넣거나 말로 답한다.
    바라는 점은 맨 위 Lifecraft 글씨를 **두 번 누르거나** 설정에서 누구나 적고, 부모가 한꺼번에 복사한다. 상태는 올렸어요(`wait`)·해결 중(`later`)·해결했어요(`yes`)이고 부모만 바꾼다.
    댓글은 이야기 댓글과 같은 kind `'comment'`(storyId 자리에 바라는 점 id)와 `StoryTalk`·`CommentBar`를 쓴다. 새 소식(`ideaNewsProvider`)은 Lifecraft 글씨의 빨간 점.
  - **가족 소식 알림**(`services/family_news.dart` 규칙, `services/news_watch.dart` 확인, `providers/news_provider.dart`의 `NewsGate`, `screens/news_settings.dart`):
    서버 없이 WorkManager가 15~17분마다(매번 무작위) Firestore의 이번 달·지난달 하트 문서를 읽어, 이 폰이 본 적 없는 소식만 알린다. 뒤에서는 **폰 DB를 열지 않는다**(읽기만).
    앱을 내려놓을 때 폰에 있는 소식을 본 것으로 적는다(`newsSeen`). 이야기·댓글 내용은 잠금 화면에 뜨므로 알림에 넣지 않는다. 종류 이름(`NewsKind`)은 저장값이다.
    조용한 시간 기본은 21:30~07:30이고 그동안은 확인도 쉬었다가 아침에 모아 알린다. 설정은 폰마다 따로다. 부모에게 알릴 새 기능을 만들면 `newsIn`에 더할 것.
  - **하트 친구들**(`data/friends.dart`, `widgets/life_art.dart`): `Fox`의 기본은 여우이고, 켜 둔 동물 친구(`assets/heart/friends/*.svg`)가 40% 확률로 나온다.
    영어 일기에는 동물 친구가 끼어들지 않는다. 부모가 설정에서 고르고 `HeartNotes` kind `'friends'`, id `hf_{아이}`로 동기화한다.
    enum 이름은 파일 이름이자 저장값이라 바꾸지 말 것. 용돈 마스코트(`widgets/money_mascot.dart`)는 블록 탐험가 SVG 10장(`assets/mascot/`).
  - **튀어나오는 캐릭터**(`widgets/character_pop.dart`): `popFox`·`popMascot`은 화면 위로 크게 띄우고, 누르면 동작·표정·말이 바뀐다.
    단추가 있는 창이나 카드에서는 띄우지 말고 `ActingFigure`를 그 안에 넣을 것(띄우면 단추를 가려 눌리지 않는다). 하트나 보상을 약속하는 말은 쓰지 않는다.
  - **스킨**(`services/skin_package.dart`, `providers/skin_provider.dart`, `screens/skin_screen.dart`): 주인이 넣고 싶은 그림은 앱이 아니라 스킨 zip으로 각 폰에 넣는다.
    zip 약속은 `docs/SKIN-TOOL.md`. 하트 친구·용돈 캐릭터·저축 등급 셋 중 있는 것만 바뀐다. 저축 등급은 **스킨 그림 → 직접 넣은 그림 → 이모지** 순서다(`TierIcon`, 구버전도 같이).
    적용했던 스킨은 `skins/` 아래 폴더로 모두 남아 다시 고를 수 있다(이름이 같으면 새 것으로 바꾼다).
    이 폰의 `skins/` 폴더에만 두고 동기화·내보내기·안드로이드 백업(`res/xml`)에 넣지 않는다. 아이 폰에서도 적용·바꾸기는 암호 없이 되고, 보내기·지우기만 부모 암호를 묻는다.
    카톡 등에서 zip을 열면 `SkinOpenActivity.kt`가 캐시에 복사하고 앱을 부르며, `SkinInbox`가 미리보기를 연다.
    ⚠️ **저장소와 APK에는 우리가 그린 SVG만 둔다**(`life_art_test`가 막는다). 주인 그림 원본은 이 PC의 `C:\dev\lifecraft-skins`(공개 금지).
  - **기다리는 날**(`data/dday.dart`, `dday_screen.dart`): 디데이. `HeartNotes` kind `'dday'`, id `hy_{아이}_{key}`. 크리스마스·어린이날·새해·어버이날·핼러윈은 코드에 있고
    나머지는 아이와 부모가 넣는다. 태어난 해는 받지 않는다. '오늘'에 보여 줄 날은 `ddayPinProvider`가 이 폰에만 기억한다(동기화 안 함). 음력은 지원하지 않는다. 지우면 줄을 지우지 않고 숨김으로 덮어쓴다.
  - **기본 할 일**: 할 일이 한 번도 없던 아이에게 저절로 들어간다(`seedStarters`, `LifeShell`). `updatedAt`이 2020년이라 다른 폰에서 고치거나 지운 것이 늘 이긴다.
  - **주말 중 하루**: `HeartTasks.weekdays`에 128(`onceAWeek`)을 더하면 고른 요일 중 하루만 하면 된다. 다른 날에 했으면
    `settleOnce`가 그날 목록에서 뺀다. 둘 다 안 했으면 마지막 요일에만 빠진 것으로 센다. 옛 버전 폰은 고른 날마다 보여 준다.
    `_autoStarters`(급식·분리수거·도서관)는 쓰던 가족에게도 묻지 않고 넣는다.
  - **새 기본 할 일**: `HeartService.starters` 뒤에만 붙인다. 이미 쓰던 가족에게는 부모의 할 일 화면에서 넣을지 한 번 묻는다(`newStartersProvider`).
  - **부모 체험**(`practice.dart`): '아이 기록'과 게임 설정에서 연다. 기록을 메모리 DB에 복사하고 앱 화면을 통째로 바꿔 끼워, 끝내면 사라진다.
    동기화·백업·알림·설정·AI 인증키는 체험에서 쓰지 않는다. **파일이나 인터넷에 직접 쓰는 기능을 새로 만들면 `practiceProvider`로 막을 것.**
  - **칭찬 예시 문구**(`data/praise_lines.dart`): 힘마다 50개. 본 행동만 적고, 됨됨이 칭찬·견주기·하트 약속은 넣지 않는다(테스트가 막는다).
  - **또 한 일**(`did_sheet.dart`): 정해 둔 할 일 말고 한 일은 `HeartNotes` kind `'did'`로 남긴다(새 표 없음).
    최근 두 달 것이 목록에 나와 한 번 누르면 다시 적힌다. 하트·스티커로 세지 않는다(누르기만 하면 되는 일이라서).
  - **내 기록 그래프**(`growth_card.dart`): 할 일 해낸 비율 + 힘마다 쓴 횟수(`tallyPowers`). 견주는 상대는 지난번의 나뿐이다.
  - **이야기 댓글**(`story_talk.dart`): 댓글 `'comment'`, 좋아요 `'like'`(모으는 하트와 무관), 부모 얼굴 `'face'`(96px로 줄여 동기화). 이야기는 아이와 부모 누구나 지운다(`deleteStory`).
  - **놀이터 현황**(`play_status.dart`, `data/playgrounds.dart`): 부모에게 과목마다 남은 놀이 수를 보여 주고, 끝내면 알린다(부모 앱이 켜져 있을 때).
  - **이야기 책**(`story_book.dart`): 종류별·낱말 찾기·책장·넘겨 읽기. 아이와 부모가 같이 쓴다.
  - **추천 소원**(`data/wish_ideas.dart`): 소원 id가 `wi_r_{key}`라 **key를 바꾸지 말 것**.
  - 화면 `lib/screens/heart/`, 규칙 `heart_service.dart`·`heart_calc.dart`, 동기화 `heart_sync.dart`,
    표 `lib/data/heart_tables.dart`. 아이 오늘 화면은 360×740에서 스크롤이 없고, 긴 폰에서는 마지막 칸이 바닥까지 늘어난다(테스트 있음).
  - 설계 문서는 **`heart-plan` 브랜치의 `docs/heart/`** (PLAN, ROADMAP, SECURITY 등).
  - 하트 데이터는 `families/{코드}/heart/{문서}`에 저장한다 → Firestore 규칙이 이 하위 경로를 허용해야 한다.
  - `flutter_svg`는 **2.5.0 고정**(2.6.0은 sqlite3·drift까지 올린다). Flutter 3.44 이상 필요.
  - ⚠️ **남은 일**: 콘솔에 Firestore 규칙 적용, 실기기에서 v17→v18 업데이트 설치(`adb install -r`) 확인,
    두 폰 하트 수 일치 확인.

- **v1.27.0** — 모의 투자를 **금액 덩이 → 주(株) 단위 거래**로 전면 교체 (DB v17).
  - 예전엔 "1만원 투자" 한 건이 덩이 하나로 남아서, 세 번 사면 세 덩이가 따로 놀고
    덩이째로만 팔 수 있었다. 실제 주식과 달라서 아이가 배우는 개념이 어긋났다.
  - 이제 **1주 가격**이 있고, 같은 지수는 **평단가 하나로 합쳐지며**, **부분 매도**가 된다.
  - 1주 가격 = 지수 × 지수별 배수(`kSharePriceMultiplier`). 배수는 1주가 300~800원대에
    들어오도록 정했다 — 안 그러면 코스닥 720원 vs 인도 78,095원으로 100배가 벌어져
    아이 한도(수천 원)로는 비싼 지수를 한 주도 못 산다. 실제 ETF와 같은 개념.
  - **수수료를 실제 증권사와 같게** 넣었다: 매수 0.015%, 매도 0.215%(위탁 0.015% +
    증권거래세 0.20%), **최소 수수료 30원**. 아이 거래 규모(수천 원)에선 비율이 7원밖에
    안 돼 "사고팔면 돈이 든다"가 체감되지 않아서 최소액을 뒀다(이것도 실제 제도).
    사기·팔기 화면에 수수료를 **항목으로 따로** 보여주고, 팔기 화면엔 자주 사고팔면
    수수료만 쌓인다는 경고를 넣었다.
  - 평단가에 **매수 수수료를 포함**시켰다 → 평가손익이 곧 "수수료까지 뺀 진짜 손익".
  - ⚠️ 전량 매도 시 원가를 통째로 털어 **정확히 0**으로 맞춘다(비례 배분 반올림 찌꺼기가
    원금에 남으면 잔액이 조금씩 어긋난다). `computeHoldings` / `quoteSell` 참고.
  - ⚠️ 거래 시각이 같으면 **매수를 먼저** 처리한다. 뒤집히면 매도가 "보유보다 많이 판
    기록"으로 무시돼 주식이 공짜로 남는다.
  - 기존 Investments 데이터는 v17 마이그레이션에서 매수/매도 거래로 변환한다.
    id가 `mig_buy_{원본id}` / `mig_sell_{원본id}`로 **고정**이라 두 기기가 각자
    마이그레이션해도 거래가 중복되지 않는다. 주수는 반올림하고 1주 가격을 역산해
    **원금 총액이 원래 금액과 정확히 같도록** 맞춘다. 소급 수수료는 물리지 않는다(fee=0).
  - 계산은 전부 `lib/services/invest_calc.dart`(순수 함수)에 모았다.
    테스트 `test/invest_calc_test.dart`(계산) + `test/invest_test.dart`(DB·잔액 연동).
  - ⚠️ **실기기 확인 아직 못 함** (디버그 키만 있는 PC 문제, 아래 v1.26.0 항목과 같은 이유).
- **v1.26.0** — 경제상식 주제 **67 → 101개** + **환율 계산기** 추가(경제왕 탭).
  - 빠져 있던 기본 개념을 채웠다: 희소성(기회비용의 전제인데 없었음), 경제 주체,
    시장, 분업, 자산과 부채, 소득의 종류. 생활 장면(통장·이체·ATM·환전·할부,
    포인트·배달비·휴대폰 요금, 리뷰/유명인 광고/무료 체험의 함정)도 보강.
  - 환율 계산기: 달러·엔·유로·위안 4종, 원↔외화 양방향 입력, 금액 버튼(1천~10만).
    엔화는 관행대로 100엔 기준 표시. 환율은 야후 `{통화}KRW=X`라 **API 키 불필요**
    (기존 `StockSearchService._fxToKrw`를 공개로 바꾸고 `fxRates()` 추가).
  - ⚠️ **실기기 확인 아직 못 함** — 서명 키가 없는 PC는 디버그 키라 릴리스 앱이 깔린 폰에
    설치가 막힌다(INSTALL_FAILED_UPDATE_INCOMPATIBLE). 노트북에서 릴리스 빌드로 확인할 것.
  - 💡 디버그/릴리스 공존 방법: `build.gradle.kts`의 `debug`에 `applicationIdSuffix = ".debug"`.
    단 Firebase 콘솔에 `com.moneycraft.app.debug` 앱을 등록하고 google-services.json을
    갱신해야 빌드가 통과한다(google-services 플러그인이 패키지 일치를 요구). 아직 미적용.
- **v1.25.0** — 홈의 "이번 주 용돈"을 `AllowanceHomeCard`로 전환(지급 취소 버튼 제거,
  되돌리려면 내역 탭에서 삭제) + 디자인 토큰 전면 도입 826곳.
- **v1.25.4 작업 중** — 이자 카드에 다음 회차 예상 금액을 작은 글씨로 덧붙였다
  ("다음 달엔 약 341원"). 접힌 미니바에도 둘째 줄로 들어간다(`MiniBar.subtext`).
  지금 잔액으로 계산한 예상치라 "약"을 붙이고, 받는 날 잔액에 따라 달라진다고 적었다.
- **v1.25.3** — ⚠️ **"받은 금액"은 절대 다시 계산하지 말 것.**
  홈 이자 카드가 `computeInterest`의 결과(= 지금 잔액 × 이자율)를 "○○원 받음"으로
  보여줘서, 실제로 87원 받았는데 341원 받았다고 표시됐다. 이자를 받은 뒤 용돈이
  들어와 잔액이 늘면 표시 금액도 같이 부풀어 오르는 구조였다.
  이미 받은 금액은 `AppDatabase.grantedInterestAmount(childId, period)`로 **기록된
  거래에서 읽어온다**. 회귀 테스트 `test/interest_grant_test.dart`.
- **v1.25.2** — 이자 카드를 접으면 **부모님과 약속 카드도 같이 접힌다**.
  약속은 이자율을 올려주는 장치라 이자 카드가 데리고 있는 구조로 합쳤다
  (`InterestHomeCard`가 `PromisesHomeCard`를 품는다). 접힌 미니바에는 연이율 대신
  약속 개수를 보여줘 거기 숨어 있다는 걸 알린다.
  ⚠️ 이자 기능이 꺼져 있거나 이자가 0원이면 약속 카드를 **단독으로** 보여준다.
  아이가 댓글을 남기는 곳이라 이자 사정으로 사라지면 안 된다.
- **v1.25.1** — v1.25.0을 실기기에서 써보고 나온 지적 반영
  - **이체 권장 알림이 잔액 바뀔 때마다 울리던 문제** → 기준액을 넘는 순간 1회만.
    `AppSettings.transferNotified`에 저장하므로 앱을 다시 켜도 안 울리고, 기준액 아래로
    내려가면 풀린다.
  - 홈의 "주식계좌 이체를 고려해보세요" 배너에 **X(닫기)** 추가 → 닫으면 기준액 아래로
    내려갈 때까지 안 뜬다(`transferBannerDismissed`).
  - **홈 카드 간격 통일** — 카드마다 여백이 8/0/5/12/0으로 달랐다. 이제 홈 전용 카드는
    자체 마진 없이(`margin: EdgeInsets.zero`) 두고, `_homeGap()`이 12씩 띄운다.
    숨겨진 카드(`SizedBox.shrink`)는 통과시켜 빈 간격이 남지 않는다.
  - **백업 배너 오표시 수정** — 가족 동기화 중인데도 "아직 백업을 공유한 적이 없어요"가
    떴다. `lastExportedAt`만 보고 `familyCode`를 안 봤던 것.
  - 내역 탭 기본 기간을 **이번 달**로, 칩 순서를 이번 달/지난 달/올해/전체 기간으로.
    제목도 고른 기간을 따라간다.
  - 경제상식 20주제 + 퀴즈 20문제 추가.
  - **남은 일**: 폴드·플립 실기기 확인.

- **가족끼리만 쓰는 앱**이다. 플레이스토어 공개 계획은 접었다.
  - applicationId는 그때 정한 **`com.moneycraft.app`** 그대로 쓴다. 바꾸면 다른 앱으로 설치돼
    기존 데이터와 끊긴다. namespace는 `com.family.son_allowance_app`(Gradle에서 둘은 별개).

## 개발 환경
- 프로젝트: `C:\dev\son_allowance_app` (⚠️ OneDrive 안에 두지 말 것 — build/ 임시파일이 동기화 충돌)
- 주 개발 PC(릴리스 가능): Flutter `C:\dev\flutter`, Android SDK `C:\dev\android-sdk`,
  JDK 17 `C:\Program Files\Microsoft\jdk-17.0.19.10-hotspot`
- 다른 PC에서는 경로를 먼저 확인할 것. Gradle이 AF_UNIX 소켓 문제로 실패하면
  `$env:_JAVA_OPTIONS = "-Djdk.net.unixdomain.tmpdir=C:\Android\tmp"`를 준다.
- **릴리스 서명 keystore는 주 개발 PC에만 있음**: `C:\dev\son_allowance.jks` (alias `son_allowance`),
  비밀번호는 `android/key.properties`(git 미포함). **릴리스 빌드·배포는 이 두 파일이 있는 PC에서만.**
  키 없이 빌드하면 디버그 키로 서명돼 기존 앱 업데이트가 불가능함.

### 명령 실행 시 환경변수 (PowerShell, 새 터미널마다)
```powershell
$env:JAVA_HOME = "C:\Program Files\Microsoft\jdk-17.0.19.10-hotspot"  # PC에 맞게
$env:Path = "C:\dev\flutter\bin;$env:JAVA_HOME\bin;C:\dev\android-sdk\platform-tools;$env:Path"
Set-Location "C:\dev\son_allowance_app"
```

## 자주 쓰는 명령
- 코드 생성(drift 스키마 변경 시 필수): `dart run build_runner build --delete-conflicting-outputs`
- 정적 분석: `flutter analyze` / 테스트: `flutter test`
- 디버그 빌드: `flutter build apk --debug`
- 릴리스 빌드(서명됨): `flutter build apk --release --target-platform android-arm64` (릴리스에는 arm64만 들어간다. `build.gradle.kts`가 나머지를 뺀다) → `build/app/outputs/flutter-apk/app-release.apk`
- 시험용 앱 빌드: `flutter build apk --release --dart-define=DEMO=true` (`lib/demo.dart`)
  - 패키지 `com.moneycraft.app.demo`, 이름 "시험 Lifecraft". 진짜 앱과 나란히 깔리고 Firebase가 빠져 가족 기록과 섞이지 않는다.
    맨 위 줄에서 아이·부모 화면을 오가고 '처음으로'로 예시 기록을 되돌린다.
  - ⚠️ 출력 파일 이름이 진짜 앱과 같다(`app-release.apk`). 릴리스 전에는 반드시 DEMO 없이 다시 빌드할 것.
  - 태그 `test-N`, **시험판(pre-release)**으로 올린다(정식으로 올리면 가족 폰에 업데이트 알림이 간다).
- 데이터 유지 업데이트 설치: `adb install -r <apk경로>`
  - ⚠️ `flutter install`은 기존 앱 삭제 후 설치(데이터 손실). 업데이트는 반드시 `adb install -r`.
- 릴리스 게시: APK를 `Lifecraft-v<버전>.apk`로 복사 → `git tag v1.x.x && git push origin v1.x.x`
  → `gh release create v1.x.x Lifecraft-v1.x.x.apk --title "Lifecraft v1.x.x" --notes-file <노트>`

## 작업 규칙 (1인 개발)
- 공개 저장소와 APK에는 새로 그린 캐릭터만 올린다. 주인이 제공한 그림과 다른 회사 캐릭터는 올리지 않고 스킨으로만 쓴다.
  삭제 후에도 이력·복사본에 남을 수 있다. 개인정보·인증정보는 제외한다. `main` 병합과 정식 릴리스는 별도 지시가 필요하다.
- 저장소 https://github.com/jong0227/son_allowance_app — 주인 jong0227이 **혼자 개발**한다.
  다른 사람의 검토나 승인을 기다리지 않는다.
- 온라인 작업 시 `git fetch && git log origin/main`으로 최신 확인 후 최신 main에서 브랜치를 딸 것. 오프라인 지시 시 `git status -sb`와 로컬 기록만 확인하고 지정한 브랜치에서 작업한다.
  (PC를 옮겨 가며 작업하면 옛 main에서 시작하기 쉽다. 과거에 작업을 되돌릴 뻔한 사고가 있었음).
- 큰 변경은 브랜치 + PR로 남긴다. 합치기는 주인이 하라고 할 때 한다.
- 쌓은 PR은 스쿼시하지 말고 **merge commit**으로 앞 번호부터 합친다.
- push 전 `gh auth status`로 jong0227 계정인지 확인.

## 아키텍처
- 상태관리: Riverpod (`lib/providers/`)
- 로컬 DB: drift(SQLite) — `lib/data/app_database.dart` (+ 생성물 `app_database.g.dart`, 커밋됨)
- **탭 5개** (`main_shell`): 홈 / 내역 / 주식 / 경제왕 / 설정
- 화면 (`lib/screens/`):
  - `overview`(홈+통계, 최대 파일), `ledger`(용돈일정+사용내역), `stock_transfer`(주식+모의투자),
    `economy`(경제왕 탭), `settings`
  - 경제교육: `quiz`, `quiz_history`, `topic_explainer`, `interest_explainer`, `rates_explainer`,
    `cofix_explainer`, `compound_simulator`
  - 모의투자: `invest`, `invest_detail`
  - 기타: `onboarding`, `lock`, `avatar_crop`, `tier_settings`, `promise_detail`,
    `allowance_history`, `category_history`
- 공용 위젯 (`lib/widgets/`): `ui_kit`(TagChip/StatTile/SectionHeader), 홈 카드
  (`bonus_home_card`, `interest_home_card`, `promises_home_card`), 스트립
  (`market_index_strip`, `rates_strip`, `invest_status_strip`), `tier_widgets`,
  `tier_cinematic`, `interest_celebration`, `child_avatar`, `stock_search`, `responsive_scaffold`
- 테마: `lib/theme/app_theme.dart` — 파스텔 + Noto Sans KR, `AppPalette` ThemeExtension
  (income/expense/savings/special/allowance + tags 팔레트). 카테고리 색은 원 등분 방식으로 배정.

용돈 화면(v1.36.0~)은 `MoneySurface`가 배경과 색을 정한다. 새로 띄우는 용돈 화면도 `MoneySurface(child: Scaffold(...))`로 감쌀 것.

### 디자인 토큰 (v1.25.0~) ⚠️ 새 화면 만들 때 반드시 지킬 것
숫자를 직접 쓰지 말고 `lib/theme/app_theme.dart`의 토큰을 쓴다. 전에는 fontSize가 34가지,
라운드가 12가지로 흩어져 있어서 같은 뜻의 글씨가 화면마다 12 / 12.5 / 13으로 달랐다
(화면을 따로따로 만들다 보니 더 벌어졌다).

- `AppText` — micro 10 / caption 11 / label 12 / body 13 / bodyLg 14 / title 15 /
  titleLg 16 / heading 18 / numSm 20 / numMd 22 / numLg 24 / numXl 28 / numHero 34
- `AppEmoji` — sm 32 / md 40 / lg 48 / hero 96. 이모지는 읽는 글자가 아니라 그림이라
  글씨 스케일과 섞지 않는다.
- `AppRadius` — xs 6 / sm 10 / md 12 / lg 16(카드 기본) / xl 20
- `AppGap` — 2 / 4 / 6 / 8 / 10 / 12 / 16 / 20 / 24. `SizedBox`와 `EdgeInsets.all`에 쓴다.
- `FontWeight`는 **w600 / w700 / w800 / w900 네 가지만**. `FontWeight.bold`는 w700과 같은
  값인데 이름만 달라 헷갈리므로 쓰지 않는다.

예외로 남겨둔 것:
- `EdgeInsets.symmetric` · `only` · `fromLTRB`는 숫자를 그대로 쓴다. "칩 안쪽 여백 가로 9
  세로 4"처럼 그 컴포넌트에서만 의미 있는 미세조정이라 공통 스케일로 묶으면 뜻이 흐려진다.
- 차트 높이(`SizedBox(height: 520)` 등)도 간격이 아니라 크기라 토큰 대상이 아니다.

애매하면 **한 단계 작은 쪽**을 고른다(폴드·플립 좁은 화면에서 잘리는 걸 피하려고).
"본문 글씨를 키우자" 같은 요구는 `AppText.body` 한 줄만 고치면 앱 전체가 따라온다.
- 데이터 서비스 (`lib/services/`): `export_import`(스마트 병합), `sync`(Firebase), `interest_calc`,
  `rates`(ECOS), `cofix`(은행연합회), `stock_search`(야후), `notification`, `backup`, `update`

## DB 스키마 (현재 v18)
테이블: Children, AllowanceSchedules, TransactionEntries, StockTransfers, ChangeLogs, Goals,
AllowanceRates, Requests, Tiers, **Promises, PromiseComments, QuizAttempts, Investments,
InvestTrades**.

- **스키마 변경 시**: 테이블/컬럼 수정 → `schemaVersion` 증가 → `migration`의 onUpgrade에
  addColumn/createTable 추가 → **build_runner 재실행** → export_import 직렬화에도 반영(동기화 누락 방지).
- ⚠️ 자녀 부분 컬럼 갱신은 반드시 `updateChildPartial(id, changes)` 사용.
  `upsertChild`는 INSERT 경로에서 name(NOT NULL)이 없으면 실패 → 규칙 편집이 조용히 안 되던 버그 원인.
- v11 Promises(부모-자녀 약속), v13 PromiseComments(약속 댓글/ON·OFF 기록),
  v14 QuizAttempts(퀴즈 풀이), v15 Children.quizReward + QuizAttempts.pickedIndex, v16 Investments(모의투자),
  v17 InvestTrades(주 단위 매매 원장) + Investments → InvestTrades 자동 변환,
  v18 하트 표 9개(`lib/data/heart_tables.dart`) + Children.heartEnabled.
  ⚠️ Investments 테이블은 **읽기 전용 유물**로 남겨뒀다(옛 백업 복원용). 새 코드는 InvestTrades만 쓴다.
- 시스템 예약 카테고리: `정기용돈`, `절약보너스`, `이자`, `퀴즈보상`, `이월잔액`
  (`AppDatabase.isSystemCategory`로 판별, 받은사람별 통계에서 제외).
- 시작 잔액(이월잔액): computeSummary에서 balance엔 포함하되 수입 통계에선 제외(initialBalance 키로 분리).

## 주요 기능
### 용돈 관리
- 정기 용돈: 마지막 지급일 이후 매주 백필 → 못 준 주는 "밀린 용돈"으로 표시. 개별/일괄 지급,
  "건너뛰기"(영구 제외) 가능. 같은 날짜 중복 일정 자동 정리. 백필 최대 12건.
  로직 테스트 `test/schedule_logic_test.dart`.
- 특별 수입(설날/생일) + "받은 사람" 기록, 지출 내역, 주식계좌 이체(수동 기록형).
- 절약 보너스(조건부), 저축 목표(위시리스트), 이번 주 예산, 용돈 변경 이력.
- 통계: 저축비율, 카테고리별/받은사람별/월별/연간 요약.

### 저축 이자 (`lib/services/interest_calc.dart`)
- 이자율 = **실제 은행 정기예금 금리(ECOS) × 배수(기본 1)** = 은행과 동일 수준.
  약속 1개당 **연 +0.3%p**. 표기는 "은행의 N배" 대신 **연이율 + 이번 회차 금액(원)**.
- 지급 주기 기본 **매주**. 아이도 직접 "받기" 가능(동전 축하 연출).
  아무도 안 누르고 주가 넘어가면 **직전 주기분 자동 지급** 후 앱 열 때 축하 연출.
- ⚠️ 이자 내역 id는 `int_{childId}_{yyyymmdd}` **고정** — 두 기기가 각자 자동지급해도 한 건으로 합쳐짐.
  같은 행을 덮어쓰므로 `_writeInterestTx`에서 **`deletedAt`을 반드시 null로 비울 것**
  (안 비우면 지급 취소 후 재지급 시 내역이 영영 안 보임). 회귀 테스트 `test/interest_grant_test.dart`.
- 예금금리는 기기에 캐시 → 오프라인에서도 계산, 못 받아오면 고정 이율로 폴백.

### 경제교육 (경제왕 탭)
- **퀴즈**: 주 1회 3문제, 정답 시 자녀별 설정 보상(`Children.quizReward`) 자동 적립.
  틀리면 **해설 5초 이상 읽어야** 재도전 열리고, 재도전 시 **보기 순서를 섞어** 위치 암기 방지.
  재도전 정답은 절반 지급. 문제은행 **225개**(`lib/data/quiz_bank.dart`), 한 번 푼 문제는 재출제 안 함.
  남은 문제 5개 이하면 부모에게 안내. 기록 화면에서 보기·고른 답·해설 확인(남은 문제는 부모만).
- **경제상식**: **101주제**(`lib/data/economy_topics.dart`) — 데이터만 추가하면 화면은 공용 렌더러 재사용.
  초등 2~6학년 눈높이. 뒤쪽 20개는 생활 밀착 주제(구독료, 게임 확률형 아이템, 중고거래,
  온라인 사기, 저작권, 세뱃돈 관리, 용돈 협상 등)로, 퀴즈 `q4_01`~`q4_20`과 짝을 이룬다.
  "오늘의 경제상식" 1개 로테이션 + 읽음 체크/진행률(기기 로컬 저장).
- **경제 놀이터**(`EconomyPlayScreen`, `assets/maps/economy.html`): 가격·할인·뽑기·물가·무역·위험 놀이 6개. 소스는 `C:\dev\lifecraft-maps\economy`.
  경제상식 주제와의 짝은 `map_screen.dart`의 `economyPlays`(글 위쪽 '직접 만져 보며 알아보기'). 구버전 화면에도 같이 있다.
- **복리 시뮬레이터**: 매주 저축액·기간 조절 → 미래 금액 그래프, 약속 지킬 때/안 지킬 때 비교.
- **환율 계산기**(`exchange_calculator_screen.dart`): 달러·엔·유로·위안. 원↔외화 양방향.
  통화 목록은 `market_provider.dart`의 `kFxCurrencies`(야후에 시세가 있는 것만 — 베트남 동은 없음).
- **지표**: 홈에 코스피/코스닥/나스닥 지수 + 기준금리·정기예금·COFIX. 경제왕 탭에 물가상승률·환율.
  - ECOS(한국은행) 인증키는 `cofix_provider.dart`의 `kDefaultEcosApiKey`에 내장(무료 키).
  - COFIX는 ECOS에 없어 **은행연합회 페이지 파싱**(키 불필요). 헤더/meta 인코딩이 어긋나 있어
    latin1 디코딩 + ASCII 전용 정규식으로 파싱. 대출 기능 만들 때 재사용 예정.

### 모의 투자 (주식 탭) — v1.36.0에서 진짜 ETF로 교체
- 국내 상장 **ETF 19개**(나라 9, 산업 10)를 실제 가격으로 사고판다. 목록·설명·뉴스 찾는 말·회사는 `lib/data/etf_themes.dart`.
  **id는 거래 기록의 `etf_{id}`라 바꾸지 말 것.** 시세 한 번에 묻는 수가 20개까지다.
- 시세·회사·뉴스는 `lib/services/etf_market.dart`(야후 spark, Google 뉴스 RSS. 키 없음). 가격을 못 받으면 저장해 둔 값을 보여 주되 **사고팔기를 막는다**.
  가격을 모를 때 손익을 0으로 보여 주지 말 것. 장이 닫힌 시간에는 마지막 가격으로 연습한다(진짜와 다른 점).
- **ETF 거래의 `InvestTrades`**: `shares` = 1/1000주 조각 수(`kPieces`), `indexValue` = 진짜 1주 가격, `pricePerShare` = 조각 하나의 반올림 값(옛 버전 폰용).
  금액은 꼭 `tradeAmount`로 센다. 수수료 0.015%(최소 1원), 국내 ETF라 팔 때 거래세가 없다.
- 살 때 고른 까닭은 `HeartNotes` kind `'invest'`, id `iv_{거래 id}`. 팔 때 다시 보여 준다.
- 옛 지수 보유(`isEtfKey`가 거짓)는 그대로 두고 **팔기만** 된다(`invest_detail_screen.dart`). 위 v1.27.0의 1주 = 지수×배수 규칙은 이것에만 쓴다.
- 한도(총 저축의 N%)는 추가 매수만 막는다. 매도 확정 손익만 `투자수익`/`투자손실`로 남는다.
- 무엇을 사라고 권하는 말은 넣지 않는다. 투자 화면은 부모와 아이가 같이 보므로 해요체다.
- 화면 `invest_screen`(주식 탭) → `etf_detail_screen`, `etf_flow_screen`. 테스트 `test/etf_test.dart`, 옛 방식은 `invest_calc_test`·`invest_test`.

### 티어(등급)
- Tiers 테이블: kind='savings'(누적 저축액, 마인크래프트 테마 27단계) / 'weekly'(주간 저축률).
  기본값은 앱 시작 시 시드(고정 과거 updatedAt=2020이라 부모 수정이 항상 동기화 우선).
- 등급 아이콘 **7번 연속 탭 = 이스터에그**: 블럭 폭발 → 6.2초 시네마틱
  (블럭 낙하 → 채굴 → 파괴 → 아이템 등장 → 폭죽). 코드로 그려서 APK 용량 증가 없음.
  티어 27종 고유 색, 다이아 이상은 무지갯빛. `lib/widgets/tier_cinematic.dart`.

### 동기화 · 보안
- **실시간 자동 동기화 (Firebase)**: `lib/services/sync_service.dart`. Firestore `kids-allowance-48c8e`,
  문서 하나(`families/{6자리코드}`)에 `serializeAll()` 결과를 통째로 저장.
  익명 로그인 + `db.tableUpdates()` 구독으로 자동 업로드(디바운스 1.2s), `snapshots()`로 자동 병합.
  병합은 Export/Import의 id+updatedAt 로직 재사용. 신호값 비교로 자기 변경의 반향을 걸러냄.
  Firestore 규칙은 `request.auth != null`만 요구(가족 코드가 사실상의 비밀번호).
  google-services.json은 공개 저장소에 커밋됨(클라이언트 설정은 비밀 아님, 보안은 Rules 담당).
- Export/Import: 전체 JSON + 사람이 읽는 요약 txt. 방어적 파싱(구버전 백업 호환).
  avatarPath는 기기 로컬이라 동기화 제외.
- **자녀 모드(deviceOwner='아들')**: 지급/승인/규칙편집/이체추가 UI 숨김(`AppSettings.isChild`).
  본인 지출 기록·잔액/통계 조회·요청·이자 받기·퀴즈 가능.
- **부모 암호**: 자녀가 부모 모드로 전환하는 걸 막는 4~6자리. 해시+salt만 보관하고
  가족 문서 top-level `parentPasscode`로 전파.
- 앱 잠금(PIN/생체), 다크모드, 폴드/플립 반응형.

## 주의사항 / 함정
- OneDrive 폴더에서 빌드 금지(파일 잠금 에러).
- 빌드 후 파일 잠금이 남으면 `cd android; ./gradlew --stop` 후 재시도.
- drift 부분 컬럼 갱신은 `upsert` 대신 `update().write()` 사용(NOT NULL 제약 회피).
- drift Table에서 `text`는 예약어 — 컬럼명으로 쓸 수 없음(PromiseComments는 `message`로 우회).
- 스키마를 바꾸면 export_import_service의 직렬화/역직렬화에도 **반드시** 반영할 것(동기화 누락).
- applicationId `com.moneycraft.app`, namespace `com.family.son_allowance_app`, 표시명 "Lifecraft".
