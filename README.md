# 돈무한 모험단 키우기

모험단을 후원해 마왕성까지 5만 스테이지를 자동으로 돌파하는 세로형 방치 RPG입니다. Godot 4.8로 만들고 있습니다.

<table>
<tr>
<td><img src="docs/images/battle.jpg" width="240" alt="심해 왕국에서 영웅 다섯이 자동으로 싸우는 전투 화면"></td>
<td><img src="docs/images/summon.jpg" width="240" alt="UR 영웅이 가운데 선 소환 화면"></td>
<td><img src="docs/images/companions.jpg" width="240" alt="영웅 다섯을 편성하는 화면"></td>
</tr>
<tr>
<td align="center">자동 전투</td>
<td align="center">소환</td>
<td align="center">영웅 편성</td>
</tr>
<tr>
<td><img src="docs/images/dungeon.jpg" width="240" alt="골드, 강화, 스탯 던전 목록"></td>
<td><img src="docs/images/event.jpg" width="240" alt="주사위와 시즌 교환소가 있는 이벤트 화면"></td>
<td><img src="docs/images/shop.jpg" width="240" alt="일간 패키지 상점"></td>
</tr>
<tr>
<td align="center">던전</td>
<td align="center">시즌 이벤트</td>
<td align="center">상점</td>
</tr>
</table>

## 게임 소개

| 항목 | 내용 |
|---|---|
| 장르 | 방치형 성장 RPG |
| 화면 | 세로 720×1280 |
| 환경 | Windows, 인터넷 연결 없이 혼자 플레이 |
| 언어 | 한국어, 영어 |
| 결제 | 상품에 정가가 보이지만 실제 결제는 없음(0원) |

- **전투:** 월드 10개, 월드마다 5,000스테이지. 50스테이지마다 보스가 나옵니다. 게임을 꺼 두어도 보상이 쌓입니다.
- **소환:** 장비, 영웅, 펫, 유물을 다이아나 종류별 티켓(동료 모집권, 장비 의뢰서, 펫 소환권, 유물 소환권)으로 뽑습니다. 등급은 N부터 EX까지 여섯 가지이고, 원하는 영웅은 등급마다 한 명씩 찜해 둘 수 있습니다.
- **영웅:** 41명이 저마다 역할과 스킬이 다릅니다. 처음부터 함께하는 용사 말고는 소환으로 만나고, 최대 다섯 명을 골라 앞줄과 뒷줄에 세웁니다. 다섯 명이 모두 스킬을 씁니다. 같은 영웅을 다시 얻어 돌파하면 최대 레벨이 오르고, 영웅의 탑에는 여덟 명, 레이드에는 다섯 명씩 세 팀이 나섭니다.
- **성장:** 능력치 강화, 승급, 도감을 쌓고, 막히면 환생해서 더 빠르게 다시 오릅니다.
- **던전과 도전:** 던전 일곱 가지, 레이드, 무한의 탑, 영웅의 탑, 원정대가 있습니다. 던전은 새 단계를 깬 뒤 소탕합니다.
- **이벤트:** 룰렛, 주사위, 빙고, 처치·소환 레이스가 매주 열립니다. 두 번째 시즌부터는 모두 1단계에서 시작하는 균열 토벌이 시즌마다 7일 동안 열립니다.

10-5000의 마왕을 쓰러뜨리면 엔딩이고, 그 뒤에도 스테이지는 이어집니다.

## 실행

[Godot 4.8](https://godotengine.org/)에서 `project.godot`을 열고 F5를 누릅니다. 처음 열 때는 그림을 가져오느라 시간이 걸립니다.

명령으로 실행할 때:

```
godot --headless --path . --import
godot --path .
```

## 검사

```
godot --headless --path . --script tests/run_tests.gd
godot --headless --path . --script tests/run_lang.gd
godot --headless --path . --script tests/ui_portrait.gd
```

차례로 규칙과 진행, 영어 번역, 화면 폭 검사입니다.

## 폴더

| 폴더 | 내용 |
|---|---|
| `scripts/core` | 전투력, 확률 계산 |
| `scripts/game` | 게임 규칙, 저장 |
| `scripts/ui` | 화면 |
| `data` | 수치 표, 영어 글 |
| `assets` | 그림, 소리, 글꼴 |
| `tests` | 검사, 진행 측정 |
| `tools` | 그림·소리·표를 만드는 도구 |

## 쓴 자료

- 글꼴: [Noto Sans KR](assets/fonts/NotoSansKR_LICENSE.txt)
- 전투 효과: [라이선스](assets/fx/PIXELFX_LICENSE.txt)
- 던전 아이콘 두 개(`dg_5`, `dg_6`)와 높은 등급 등장 소리(`rare`): [OpenVFX](https://openvfx.ai/assets/), CC0 1.0
- 개발 도구: [Claude Code Game Studios](.claude/CCGS_LICENSE)
