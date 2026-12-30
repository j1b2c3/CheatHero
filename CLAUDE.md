# 돈무한 용사 키우기

Godot 4.8, GDScript, 세로 720x1280 방치형 RPG. 규칙은 `scripts/game`, 계산은 `scripts/core`, 화면은 `scripts/ui`, 수치는 `data`, 검사는 `tests`에 있다.
Claude Code Game Studios 1.3.0(`.claude/`, 설정은 `project.yaml`)을 이 프로젝트에 맞춰 넣었다. 틀의 문서나 스킬이 아래와 다르면 아래를 따른다.

## 이 프로젝트의 규칙

- 답은 한국어로 한다.
- 파일을 쓸 때마다 허락을 묻지 않고 스스로 판단해 진행한다. 파일 이름을 바꾸거나 옮길 때는 먼저 묻는다.
- 옛 코드는 주석으로 남기지 않고 바로 지운다. 까닭은 커밋 메시지에만 쓴다.
- 커밋은 검사를 통과할 때마다 하고, 푸시는 묶음이 끝났을 때 한 번 한다. 메시지는 한국어 문장 뒤에 `(C-번호)`를 붙인다. 만든이 표시 줄은 넣지 않는다.
- 기획서는 `D:\agent\CheatHero_기획서`에 있고 지금 구현을 기준으로 쓴다. 틀이 말하는 `design/gdd`는 쓰지 않는다. 새 문서는 `D:\agent`에 만든다. 임의로 정한 값은 `D:\agent\CheatHero_확인필요사항.md`에 적는다.
- 다른 방치형 RPG에 있는 방식만 쓴다. 게임 화면의 글은 짧게 한다. 비싼 과금과 가짜 광고는 정해 둔 컨셉이다.
- 게임 창은 서브 모니터에만 띄우고, 나머지 검사는 `--headless`로 한다. `user://settings.cfg`는 건드리지 않는다.
- 에이전트는 사용자가 말했을 때만 띄운다.
- 새 화면 글은 `data/lang_en.json`에 영어도 넣는다.

## Codex와 나눠 맡기

- 화면과 그림(`scripts/ui`, `scenes`, `assets`에서 소리 빼고)은 Codex가, 나머지 코드와 검토·병합은 Claude가 맡는다. Codex 규칙은 `AGENTS.md`, 정확한 범위는 `tools/check_scope.py`에 있다.
- 화면을 바꿔야 하는 일은 필요한 규칙 함수까지만 만들고, Codex에게 줄 요청문(어느 화면, 무엇을, 부를 함수)을 답변에 적는다. 함수 이름이나 인자를 바꿔 화면이 깨질 때는 `scripts/ui`의 그 호출만 고친다.
- Codex의 PR(`codex/` 가지)은 규칙·저장을 건드렸는지, 캡처가 나빠지지 않았는지 보고 검사를 돌린다. 화면 쪽 문제는 고칠 점을 적어 Codex에게 돌려준다.
- 사용자가 합치라고 하면 스쿼시로 합치고, 메시지 끝에 다음 `(C-번호)`를 붙인다.

## 참고

- 스킬 목록: `.claude/docs/skills-reference.md`, 에이전트 목록: `.claude/docs/agent-roster.md`
- Godot 참고 문서: `docs/engine-reference/godot/VERSION.md` (4.7까지)
