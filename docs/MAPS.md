# 수학·과학 지도 (Mathcraft / Sciencecraft)

맨 위 모드 단추의 Math와 Science. 앱에 든 HTML 한 파일(`assets/maps/math.html`, `science.html`)을 웹 화면에 띄운다. 인터넷이 없어도 열린다.
지도 소스와 만드는 도구는 이 저장소 밖 `C:\dev\lifecraft-maps`에 있다(지도는 GPT가 만들고 Claude가 검토해 넣는다).
고칠 때는 그 폴더에서 고치고 `node build.cjs` → `node check-app.cjs`를 지난 뒤 `dist/`의 파일을 복사한다. 여기 있는 HTML을 직접 고치지 말 것.

## 앱과 지도의 약속
| 방향 | 무엇 | 뜻 |
|---|---|---|
| 앱 → 지도 | `<!--LIFE-->` 자리에 `window.LIFE={"dark":bool,"state":{…}}` | 처음 밝기와 배운 만큼 |
| 앱 → 지도 | `lifeDark(bool)` | 켜 둔 채로 밝기가 바뀔 때 |
| 앱 → 지도 | `lifeBack()` | 뒤로가기. 지도 안에서 닫을 것이 있었으면 `true`, 없으면 `false`(그러면 Heart로 간다) |
| 지도 → 앱 | `LifeSave.postMessage(JSON)` | 배운 만큼 저장(`v`, `level`, `done`, `play`) |
| 지도 → 앱 | `LifeDone.postMessage({"id":"play.gacha","miss":[2]})` | 놀이 끝(`play.`) 또는 심화 문제 정답(`topic.`). `miss`가 비면 뽑기권을 준다 |
| 앱 → 지도 | `LIFE.paced` | 아이 폰에서만 true. 놀이터를 과목마다 하루에 놀이 하나만 연다(하던 놀이는 이어서 할 수 있다) |
| 앱 → 지도 | `LIFE.open` | 경제 놀이터만. 곧바로 열 놀이 id. 뒤로가기는 부른 화면으로 돌아간다 |

- 배운 만큼은 `HeartNotes` kind `'map'`, id `hm_{아이}_{math|science}` 한 줄에 덮어쓴다. 가족 동기화로 부모도 본다. **부모 폰에서는 저장하지 않는다.**
- 지도가 여는 유튜브 영상 링크(`youtube.com/watch?v=`, `youtu.be/`)는 **앱 안의 영상 화면**(`video_screen.dart`)에서 열린다. 아이 폰은 유튜브가 막혀 있어서다.
  그 영상 하나만 나오고, 다른 영상이나 유튜브 사이트로 나가지 못한다. 나머지 https 링크는 폰의 브라우저에서 열리고, 다른 주소는 막는다.
- 파일에 아이 이름, 글꼴, 인터넷에서 받아 오는 것을 넣지 않는다.

## 놀이터
경제왕의 놀이터는 지도 없이 놀이만 있는 `economy.html`이다(`MapWeb` 하나를 세 과목이 같이 쓴다).
수학은 '뇌정지 수학'·'프라임 수학', 과학은 '세모과학'·'리뷰엉이'·'석군' 영상의 주제를 직접 만지는 도구로 만든다. 영상의 글·그림은 옮기지 않고 개념만 새로 만들며, 끝 장면과 놀이 목록에 '영상 보기'를 단다(`play-list.json`의 `video`).
두 지도가 `math/play.js`·`play.css`·`play-kit.js`를 같이 쓴다. 넣기 전에 `check-app.cjs`와 서브에이전트의 직접 플레이 검토를 지난다.
한 편씩 더하는 목록은 `C:\dev\lifecraft-maps\PLAYGROUND.md`.

## 하루 하나와 부모에게 보이는 현황
- 지도의 기록에 `play:{놀이:[만진 장면]}`, `fin:{놀이:'yyyyMMdd'}`(다 한 날), `day:{d,id,over}`(오늘 고른 놀이)가 있다.
- 부모의 '칭찬하기 → 놀이터'는 이 기록을 `lib/data/playgrounds.dart`의 목록과 견주어 센다.
  **놀이를 더하면 그 목록에도 한 줄을 더한다**(`playgrounds_test`가 HTML과 다르면 알려 준다).
- 놀이를 다 하면 부모 폰에 알림이 뜬다. 서버가 없어 부모 앱이 켜져 있거나 다시 열릴 때 뜬다.
- '전체 지도'는 가운데에서 가지가 뻗는 마인드맵이다. 다른 단원과 이어지는 선도 함께 그린다.
