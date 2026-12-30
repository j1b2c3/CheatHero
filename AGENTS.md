# Codex 작업 규칙

돈무한 용사 키우기(Godot 4.8, 세로 720x1280 방치형 RPG)에서 Codex는 **화면과 그림**을 맡고, Claude는 규칙·수치·저장·검사 코드와 검토·병합을 맡는다.

시작할 때 `CLAUDE.md`의 "이 프로젝트의 규칙"과 `.claude/agents/TEAM_RULES.txt`를 읽고 따른다. 아래와 다르면 아래를 따른다. `.claude`의 나머지는 Claude용이라 읽지 않아도 된다.

## 고쳐도 되는 파일

- `scripts/ui/`, `scenes/`
- `assets/` (소리인 `assets/sfx/`는 빼고)
- `data/lang_en.json`: 새 화면 글의 영어
- `tools/`의 그림 도구, `docs/images/`

정확한 목록은 `tools/check_scope.py`에 있다. 이 밖의 파일은 읽기만 한다. 규칙, 수치, 저장, 검사를 바꿔야 풀리는 일은 고치지 말고 "Claude에게 넘길 것"으로 적는다.

화면은 `scripts/game`의 함수를 불러 쓰고, 비용·확률·보상 계산을 `scripts/ui`에 새로 만들지 않는다.

## 그림

- 용사, 동료, 펫, 몬스터, 배경, 아이콘, UI까지 모든 그림을 AI 이미지 생성으로 만들어도 된다.
- 바꿀 때는 파일 이름, 가로세로 크기, 투명 배경, 바라보는 방향을 원래 그림과 맞춘다.
- 같은 종류의 다른 그림과 나란히 놓고 그림체, 테두리, 색을 맞춘다. 쓰지 않은 시안은 저장소에 넣지 않는다.

## 순서

1. 최신 `origin/main`에서 `codex/<짧은-영어-이름>` 가지를 만든다. `main`에 직접 커밋하거나 푸시하지 않는다.
2. 새 작업 폴더면 `godot --headless --path . --import`를 한 번 돌린다.
3. 고치기 전과 뒤에 같은 화면을 찍어 견준다: `godot --path . --script tests/shot.gd -- <저장소 밖 폴더> 상점 동료`
4. 아래를 모두 통과시킨 뒤 커밋한다. 메시지는 한국어 문장으로 쓰고 `(C-번호)`는 붙이지 않는다. 번호는 Claude가 합칠 때 붙인다.

```
python tools/check_scope.py
godot --headless --path . --script tests/run_tests.gd
godot --headless --path . --script tests/run_lang.gd
godot --headless --path . --script tests/ui_portrait.gd
```

5. 가지를 푸시하고 `main`으로 PR을 연다. 본문에 바뀐 화면, 앞뒤 캡처, "Claude에게 넘길 것"을 적는다. PR을 열 수 없으면 같은 내용을 답변에 적는다.

합치기는 Claude가 한다. `main`이 앞서 나가 부딪히면 `origin/main`을 가지에 합쳐서 푼다. 강제 푸시는 하지 않는다.
