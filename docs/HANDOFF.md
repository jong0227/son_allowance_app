# 이어받기 (2026-12-22)

브랜치 `heart-polish`. `main`에는 아직 합치지 않았다. 최신 시험용 앱은 `test-8`, 가족이 쓰는 정식은 `v1.33.1`.

## test-8까지 끝난 것
- Money 아이콘 지폐, 가족회의 발표 준비, 식기 정리, 습관 졸업 안내
- 하트 게임 5가지(구슬은 Forge2D 물리), 동물 친구 6종과 부모 설정, AI 영어 일기
- `flutter analyze` 문제 없음, `flutter test` 344개 통과

## 다음 할 일
1. **블록 탐험가**: 그림 10장이 `docs/drafts/explorer/explorer_{자세}.svg`에 있다. 파일 이름의 자세는 `MascotPose`와 같다.
   **주인이 그림을 보고 좋다고 한 뒤에만** 앱에 넣는다. 그때까지 `MoneyMascot`은 공룡 '쿵쿵'이다.
   - 넣을 때: 그림을 `assets/heart/explorer/`로 옮기고 `pubspec.yaml`에 등록, `lib/widgets/money_mascot.dart`의 `MoneyMascot`이 자세별 파일을 쓰게 바꾼다.
   - `test/life_art_test.dart`에 10장을 추가하고, `CLAUDE.md`의 마스코트 줄도 고친다. 이름은 주인이 정한다. 쿵쿵은 동물 친구로 남긴다.
2. **진짜 앱 1.34.1을 시험판으로 만들지**는 주인에게 물어보고 한다. AI 영어 일기는 시험용 앱에서 정해진 대답만 하므로 진짜 앱이 있어야 연결된다.

## 아직 확인하지 못한 것
- 진짜 폰에서 실행, DB v17→v18 업데이트 설치(`adb install -r`), 두 폰 하트 동기화
- 진짜 인증키로 AI 영어 일기 대화. 인증키는 주인이 아이 폰의 설정에 직접 넣는다. 채팅으로 받지 않는다.
