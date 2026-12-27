# 지시문: 스킨 만들기 도구

너는 `C:\dev\son_allowance_app` 저장소에서 일한다. 이 문서대로 **스킨 만들기 도구만** 만든다.
앱 코드(`lib/`)는 고치지 않는다. 앱의 불러오기(`lib/services/skin_package.dart`)는 이미 있고, 이 문서의 zip 모양을 그대로 읽는다.

그림을 그릴 AI에게 줄 글은 `assets/skin_guide.txt`에 있다(부모 폰 스킨 화면의 '지침 복사'). 이름 목록을 바꾸면 같이 고칠 것(`skin_test`가 견준다).

## 1. 무엇을 만드나

그림 폴더 하나를 받아 검사하고, 크기를 맞추고, 폰으로 보낼 zip 하나와 미리보기 그림 하나를 만드는 윈도우용 도구.
쓰는 사람은 개발자가 아니다. 폴더를 `스킨만들기.bat` 위에 끌어다 놓으면 끝나야 한다.

만들 파일은 네 개다.

| 파일 | 역할 |
|---|---|
| `tool/skin/make_skin.py` | 도구 본체. Python 3과 Pillow만 쓴다 |
| `tool/skin/스킨만들기.bat` | 끌어다 놓은 폴더를 넘겨 실행하고, 결과를 읽을 수 있게 창을 멈춰 둔다 |
| `tool/skin/test_make_skin.py` | 표준 `unittest` 테스트 |
| `tool/skin/README.md` | 쓰는 방법. 한국어 존댓말, 한 화면 분량 |

## 2. 지킬 것

- 인터넷에서 아무것도 받지 말 것. Pillow가 없으면 설치하지 말고, 없다고 알리고 멈춘다.
- 스킨 그림과 완성된 zip을 저장소 안에 두지 말 것. 입력 폴더나 출력 폴더가 저장소 안이면 오류로 멈춘다.
- 테스트 그림은 코드로 그린 동그라미와 네모만 쓴다. 실제 캐릭터 그림을 테스트나 예시에 넣지 않는다.
- 원본 그림은 고치거나 지우지 않는다. 읽기만 한다.
- 비밀번호, 서명 키, 가족 코드, API 키, 아이 이름이나 사진을 읽거나 적지 않는다.
- 커밋, 푸시, 배포는 하지 않는다. 다른 파일의 커밋 안 된 변경도 건드리지 않는다.

## 3. 입력 폴더

저장소 밖에 둔다. 예: `C:\dev\lifecraft-skins\우리집\`

```
우리집\
├─ heart\
│  └─ bear\            친구 한 명에 폴더 하나
│     ├─ normal.png    (꼭 필요)
│     ├─ cheer.png
│     ├─ encourage.png
│     ├─ sleepy.png
│     └─ thinking.png
├─ money\
│  ├─ normal.png       (money를 쓰면 꼭 필요)
│  └─ hello, cheer, think, point, save, bill, study, oops, sleep
├─ tiers\              필요한 것만
└─ skin.json           없어도 된다
```

- `heart`, `money`, `tiers`는 셋 중 하나만 있어도 된다.
- 친구 폴더 이름은 영어 소문자, 숫자, `_`만 쓰고 1~20자다. 친구는 1~12명.
- 그림은 PNG나 WebP만 받는다. JPG는 배경이 투명할 수 없어 받지 않는다.
- `tiers` 파일 이름은 다음 31개만 쓴다:
  `dirt wood wheat_seeds wheat glass coal water diorite stone copper iron gold lapis redstone emerald diamond netherite obsidian nether_portal beacon ender_ruins ender_portal ender_dragon nether_star end_crystal herobrine mojang torch sweden great_richest how_did_we_get_here`
  뒤의 셋은 앱 v2.7.0부터 받는다. 그보다 옛 앱에서는 이 셋이 든 스킨을 열 수 없다.

사람이 쓰는 `skin.json`은 아래 값만 받는다. 없는 값은 기본값을 쓴다.

```json
{
  "name": "우리집",
  "version": 1,
  "heartMode": "replace",
  "friends": { "bear": "곰돌이" }
}
```

| 값 | 뜻 | 기본값 |
|---|---|---|
| `name` | 앱에 보일 이름, 1~20자 | 폴더 이름 |
| `version` | 1 이상의 정수 | 1 |
| `heartMode` | `replace`: 기본 친구 대신 나온다. `add`: 기본 친구와 함께 나온다 | `replace` |
| `friends` | 친구 폴더 이름과 보일 이름(1~10자) | 폴더 이름 그대로 |

## 4. 그림 맞추기

모든 결과는 RGBA PNG다. EXIF 같은 부가 정보는 남기지 않는다.

**heart, money → 512×512**
1. 정사각형이 아니면 투명한 가장자리를 잘라 낸다. 비율을 지켜 472×472 안에 맞추고, 가로는 가운데, 아래쪽은 20px을 띄워 놓는다.
2. 이미 정사각형이면 여백도 그린 사람의 뜻으로 보고, 자르지 않고 크기만 맞춘다.
3. 크기를 바꿀 때 `LANCZOS`를 쓴다.

**tiers → 256×256**
1. 비율을 지켜 256×256 안에 맞추고 가운데에 놓는다. 가장자리는 자르지 않는다.
2. 원본의 긴 쪽이 128px 이하면 픽셀 그림으로 보고 `NEAREST`, 더 크면 `LANCZOS`를 쓴다.

## 5. 검사

**오류: zip을 만들지 않는다.** 처음 하나에서 멈추지 말고 모두 모아 한꺼번에 알린다.
- 세 폴더에 쓸 그림이 하나도 없음
- 친구 폴더나 `money`에 `normal`이 없음
- 정해진 이름이 아닌 그림, 확장자만 다른 같은 이름의 그림
- 열 수 없는 그림, 움직이는 그림, 한 변이 32px 미만이거나 4096px 초과인 그림
- `heart`, `money` 그림이 완전히 비었거나, 투명한 픽셀이 하나도 없음
- 친구가 12명 초과, 친구 폴더 이름이 규칙과 다름
- `skin.json`을 읽을 수 없거나 값이 규칙과 다름
- 완성된 zip이 30MB 초과

**알림: 만들되 알려 준다.**
- 빠진 표정과 자세(앱에서 `normal`이 대신 나온다)
- 한 변이 256px 미만인 `heart`, `money` 그림(흐릴 수 있다)
- 폴더에 섞여 있어 넣지 않은 다른 파일. `Thumbs.db`와 `desktop.ini`는 말없이 건너뛴다.

알림과 오류는 한국어 존댓말로, **어느 파일을 어떻게 고치면 되는지** 적는다.
예: `heart\bear\smile.png: 쓸 수 없는 이름이에요. normal, cheer, encourage, sleepy, thinking 중 하나로 바꿔 주세요.`

## 6. 결과

입력 폴더의 옆에 두 파일을 만든다. 같은 이름이 있으면 새것으로 바꾼다.
- `우리집-스킨-v1.zip` (폰으로 보낼 파일)
- `우리집-미리보기.png` (모든 그림과 이름을 한 장에. 밝은 바탕과 어두운 바탕에서 모두 보이게)

파일 이름에 쓸 수 없는 글자(`\ / : * ? " < > |`)는 `_`로 바꾼다.
임시 파일에 먼저 쓰고 다 되면 이름을 바꿔, 실패해도 전에 만든 zip이 남게 한다.

zip 안의 모습이다. 맨 위에 다른 폴더를 한 겹 더 두지 않는다.

```
skin.json
heart/bear/normal.png
money/hello.png
tiers/diamond.png
```

zip 안의 `skin.json`은 도구가 새로 만든다. **앱이 읽는 약속이므로 이 모양을 바꾸지 말 것.**

```json
{
  "format": 1,
  "id": "a1b2c3d4e5f60718",
  "name": "우리집",
  "version": 1,
  "heartMode": "replace",
  "friends": [{ "key": "bear", "name": "곰돌이" }],
  "files": {
    "heart/bear/normal.png": { "bytes": 40162, "sha256": "…" }
  }
}
```

- UTF-8, BOM 없음. `friends`는 `key` 순서, `files`는 경로 순서로 적는다.
- `heart`가 없으면 `friends`는 빈 목록이다.
- `id`는 `files`의 `경로:sha256` 줄을 경로 순서대로 `\n`으로 이어 구한 SHA-256의 앞 16자다.
- zip 안의 경로는 `/`로 나누고, 날짜는 1980-01-01로 고정한다. 같은 입력이면 zip도 똑같아야 한다.
- `files`에는 `skin.json`을 뺀 모든 파일이 들어가고, 그 밖의 파일은 zip에 넣지 않는다.

## 7. 실행

```
python tool/skin/make_skin.py "C:\dev\lifecraft-skins\우리집"
python tool/skin/make_skin.py "C:\dev\lifecraft-skins\우리집" --check
```

- `--check`는 검사만 하고 파일을 만들지 않는다.
- 성공은 종료 코드 0, 오류는 1이다. 알림만 있으면 0이다.
- 끝나면 친구 수, 그림 수, zip 크기, 결과 파일 위치를 보여 준다.
- bat은 한글과 띄어쓰기가 든 경로에서도 되어야 한다. 폴더 없이 두 번 누르면 쓰는 방법을 보여 준다.

## 8. 테스트

임시 폴더에서 코드로 그린 그림으로 확인한다.
1. 세 자리를 모두 채운 스킨: zip 목록, `skin.json`, 크기(512, 256), 해시가 맞다.
2. `money`만 있는 스킨이 만들어지고 `friends`가 빈 목록이다.
3. 오류가 여러 개면 모두 나오고, zip은 생기지 않으며, 전에 만든 zip은 그대로다.
4. 5번의 오류 조건을 하나씩 확인한다.
5. 표정이 빠지면 알림만 나오고 만들어진다.
6. 같은 입력으로 두 번 만들면 zip이 바이트까지 같다.
7. 원본 파일이 바뀌지 않는다.
8. 한글과 띄어쓰기가 든 폴더 이름으로 된다.
9. 저장소 안의 폴더는 거절한다.

실행: `python -m unittest discover -s tool/skin -p "test_*.py"`

## 9. 끝났다고 말하기 전에

- 테스트를 모두 통과시키고, bat도 한글 경로로 직접 한 번 실행한다.
- 미리보기 그림을 열어 글자 깨짐, 겹침, 잘림이 없는지 본다.
- `git status --short`로 새 파일이 위의 네 개뿐인지 확인한다.
- 만든 것, 테스트 결과, 확인하지 못한 것을 쉬운 한국어 존댓말로 짧게 알린다.
- 이 문서와 다르게 해야 할 이유가 생기면 마음대로 바꾸지 말고 먼저 묻는다.
