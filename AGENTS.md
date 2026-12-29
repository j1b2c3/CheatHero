# 돈무한 모험단 키우기

Godot 4.8, GDScript, 세로 720x1280 방치형 RPG. Claude Code와 Codex가 함께 만든다. 두 도구 모두 이 파일을 따른다.

## 폴더

이 저장소는 `D:\CheatHero\game`이다. 저장소에 넣지 않는 자료는 바로 옆에 있다.

| 폴더 | 내용 |
|---|---|
| `scripts/core`, `scripts/game`, `scripts/ui` | 계산, 게임 규칙과 저장, 화면 |
| `data` | 수치 표, 영어 글 |
| `assets` | 게임에 들어가는 그림, 소리, 글꼴 |
| `tests`, `tools` | 검사와 진행 측정, 그림·소리·표를 만드는 도구 |
| `../기획서` | 지금 구현을 기준으로 쓴 기획서. `00_문서_안내.md`부터 읽는다 |
| `../문서` | 일러스트 의뢰서, 확인 필요 사항, 밸런스 엑셀. 끝난 문서는 `지난기록` |
| `../그림원본` | 자르기 전 그림. 완성 일러스트는 `완성`에 넣는다 |
| `../수치원본` | 수치의 바탕이 된 시뮬레이션과 v3 기획서 |
| `../빌드` | 내보낸 실행 파일 |

## 규칙

- 답은 한국어로 한다.
- 파일을 쓸 때마다 허락을 묻지 않고 스스로 판단해 진행한다. 파일 이름을 바꾸거나 옮길 때는 먼저 묻는다.
- 옛 코드는 주석으로 남기지 않고 바로 지운다. 까닭은 커밋 메시지에만 쓴다.
- 커밋은 검사를 통과할 때마다 하고, 푸시는 묶음이 끝났을 때 한 번 한다. 메시지는 한국어 문장 뒤에 `(C-번호)`를 붙인다. 만든이 표시 줄은 넣지 않는다.
- 새 문서는 `../문서`에 만든다. 임의로 정한 값은 `../문서/CheatHero_확인필요사항.md`에 적는다.
- 다른 방치형 RPG에 있는 방식만 쓴다. 게임 화면의 글은 짧게 한다. 비싼 과금과 가짜 광고는 정해 둔 컨셉이다.
- 게임 창은 서브 모니터에만 띄우고, 나머지 검사는 `--headless`로 한다. `user://settings.cfg`는 건드리지 않는다.
- 새 화면 글은 `data/lang_en.json`에 영어도 넣는다.
- 이 저장소는 공개되어 있다. 개인정보와 비밀 값을 커밋하지 않는다.

## 함께 작업할 때

- 시작하기 전에 `git status`와 `git log -5`를 본다. 내가 만들지 않은 미커밋 변경은 고치거나 되돌리거나 커밋하지 않는다.
- 같은 파일을 두 도구가 동시에 고치지 않는다.
- 커밋에는 내가 바꾼 파일만 담는다. 번호는 `git log`의 마지막 번호에 1을 더한다.
- 끝낼 때는 커밋해 두고, 남은 일은 답에 적는다.

## 검사

```
godot --headless --path . --import
godot --headless --path . --script tests/run_tests.gd
godot --headless --path . --script tests/run_lang.gd
godot --headless --path . --script tests/ui_popup.gd
godot --headless --path . --script tests/ui_portrait.gd
godot --headless --path . --script tools/plan_doc.gd
```

- `--import`는 새 그림이나 `class_name`을 넣은 뒤에만 한다.
- 규칙 검사만으로는 화면 코드의 오류를 잡지 못한다. `scripts/ui`를 고치면 `ui_popup`과 `ui_portrait`도 돌린다.
- 수치를 바꾸면 `plan_doc.gd`로 부록 수치표를 다시 뽑는다. 본문 수치가 코드와 다르면 알려 준다.
- Godot 참고 문서: `docs/engine-reference/godot/VERSION.md` (4.7까지)
