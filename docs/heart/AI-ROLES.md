# Claude와 GPT의 역할

Claude Code가 총괄한다. GPT(Codex)는 Claude가 맡긴 일만 한다. 마지막 결정은 사람이 한다.

| 일 | 담당 |
|---|---|
| 설계, 작업 나누기, 합치기 | Claude |
| 하트 계산, DB, 동기화, 보안 규칙 | Claude |
| 아이콘, 그림, 배경 | GPT |
| 정해진 틀대로 반복하는 일 (문구 목록, 예시 데이터, 단순 테스트) | GPT |
| GPT 결과 확인 | Claude |
| PR 검토 | GPT (`@codex review`) |

## 맡기는 방법
사람 PC에 Codex CLI가 설치되고 ChatGPT 계정으로 로그인돼 있어야 한다.
사람이 이 방식을 허락한 세션에서만 Claude Code가 실행한다.

```
codex exec --sandbox workspace-write "작업 내용"
```

- 한 번에 작업 하나. 고칠 수 있는 파일이나 폴더를 꼭 적는다.
- `danger-full-access`는 쓰지 않는다.
- GPT가 일하는 동안 Claude는 같은 파일을 고치지 않는다.
- 끝나면 Claude가 `git diff`를 확인하고 `flutter analyze`, `flutter test`를 돌린다.
- 설명하고 확인하는 게 직접 하는 것보다 오래 걸리는 작은 일은 맡기지 않는다.
- 비밀번호, 서명 키(`key.properties`, `*.jks`), 가족 코드, 아이 사진은 넘기지 않는다.

## 첫 그림 작업
`assets/heart/`에 넣는다. 1024x1024 PNG, 투명 배경, 글자 없음. 한 벌로 보이게 같은 모양과 색으로 만든다.

| 파일 | 내용 |
|---|---|
| `heart.png` | 하트 |
| `power_self.png` | 1 스스로 하기 |
| `power_first.png` | 2 할 일 먼저 하기 |
| `power_empathy.png` | 3 다른 사람 입장에서 생각하기 |
| `power_try.png` | 4 포기하지 않고 도전하기 |
| `power_health.png` | 5 건강하게 자라기 |
| `power_sibling.png` | 6 오빠 동생 사이좋게 |

스타일: 진한 분홍 #d1215a와 노랑 #ffd33d, 둥글고 단순한 모양, 32px로 줄여도 알아볼 것.
기존 게임이나 만화의 캐릭터·그림을 따라 하지 않는다.
앱에 넣기 전에 크기를 줄인다.
