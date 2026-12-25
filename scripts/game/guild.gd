# Removed: P-25 — 게임에서 뺌. 아무 데서도 쓰지 않음 (옛 저장의 guild 값만 그대로 둠)
# Added: 길드 (방치형 공통 — 출석·기부·길드 보스·길드 상점·길드 버프). 서버가 없으므로 봇 길드원과 함께하는 가상 길드.
# D:\agent\CheatHero_장르비교_보완.md. 상태 p.guild = {"lv", "exp", "coin"} (저장), 하루 횟수는 p.daily 의 g_* 키 (매일 초기화).
class_name Guild
extends RefCounted

const OPEN_STAGE := 300
# Removed: const NAME := "치트용사단"
const NAME := "새벽용사단"   # Modified: 루프 15회차 — 인게임 치트 표기 금지(사용자 지시)
# Removed: const MEMBERS := ["불꽃검객", "달빛궁수", "철벽방패", "새벽마법사", "바람도적", "은빛성녀", "강철망치", "별빛소환사", "그림자"]
const MEMBERS := ["만렙백수", "밥먹고옴", "주말만해요", "딸둘아빠", "버스기사", "도토리", "심야식당", "곰돌이", "우리막내"]   # Modified: C-360 — "철벽방패"가 수녀 그림이던 것 → 직업이 없는 별명
const MAX_LV := 30
# Removed: const BUFF_STEP := 0.02        # 길드 레벨 1당 전투력 +2%
const BUFF_STEP := 0.05        # Modified: P-10 — 길드 레벨마다 전투력 x1.05 (더하기 → 곱하기)
const SKILL_STEP := 0.1        # Added: P-10 — 길드 기술 레벨마다 전투력 x1.1, 한도 없음
const DONATE_N := 3
const BOSS_N := 3
const BOT_EXP := 30            # 길드원(봇)이 하루에 쌓아 주는 경험치
# 길드 상점 [이름, 코인, 종류(gems 또는 mats 번호), 수량]
# Removed: const SHOP := [["다이아 300", 100, "gems", 300.0], ["영혼석 10", 60, 2, 10.0], ["단조석 10", 40, 0, 10.0], ["비전서 10", 40, 1, 10.0], ["펫 먹이 10", 40, 3, 10.0], ["보석 10", 40, 4, 10.0]]
const SHOP := [["다이아 300", 100, "gems", 300.0], ["단조석 10", 40, 0, 10.0], ["비전서 10", 40, 1, 10.0], ["영혼석 10", 60, 2, 10.0], ["펫 먹이 10", 40, 3, 10.0], ["보석 10", 40, 4, 10.0]]   # Modified: C-403 — 일일 상점·보상 창과 같은 순서


static func is_open(p) -> bool:
	return p.best >= OPEN_STAGE


static func lv(p) -> int:
	return int(p.guild.get("lv", 1))


static func coin(p) -> int:
	return int(p.guild.get("coin", 0))


static func exp_need(p) -> int:
	return 100 * lv(p)


static func _used(p, k: String) -> int:
	return int(p.daily.get(k, 0))


static func _add_exp(p, n: int) -> void:
	var e: int = int(p.guild.get("exp", 0)) + n
	while lv(p) < MAX_LV and e >= exp_need(p):
		e -= exp_need(p)
		p.guild["lv"] = lv(p) + 1
		p._cp = -1.0
	p.guild["exp"] = e if lv(p) < MAX_LV else 0


static func _add_coin(p, n: int) -> void:
	p.guild["coin"] = coin(p) + n


static func check_in(p) -> bool:
	if not is_open(p) or _used(p, "g_check") > 0:
		return false
	p.daily["g_check"] = 1
	_add_exp(p, 10)
	_add_coin(p, 10)
	return true


static func donate_cost(p) -> float:   # 골드 — 지금 스테이지 수입 기준
	return Training.income(maxi(p.best, 1)) * 30.0


static func donate_n(p) -> int:   # Added: C-391 — 한 번 눌러 이어서 할 기부 (남은 횟수와 골드만큼)
	return clampi(int(p.gold / donate_cost(p)), 1, maxi(DONATE_N - _used(p, "g_don"), 1))


static func boss_n(p) -> int:   # Added: C-391 — 한 번 눌러 이어서 할 보스
	return maxi(BOSS_N - _used(p, "g_boss"), 1)


static func donate(p) -> bool:
	if not is_open(p) or _used(p, "g_don") >= DONATE_N or p.gold < donate_cost(p):
		return false
	p.gold -= donate_cost(p)
	p.daily["g_don"] = _used(p, "g_don") + 1
	_add_exp(p, 20)
	_add_coin(p, 5)
	return true


static func boss_world(p) -> int:   # Added: C-256 — 늘 같은 해골이던 길드 보스 → 월드 보스 열이 주마다 돌아가며 나옴
	return (int(p.day) / 7) % Formulas.WORLDS + 1


static func boss_name(p) -> String:
	return WorldData.zone_info(boss_world(p) * Formulas.STAGES)["name"]


static func boss_coin(p) -> int:   # 승급 단계가 높을수록 많이
	return 20 + 2 * int(p.tier)


static func boss(p) -> int:
	if not is_open(p) or _used(p, "g_boss") >= BOSS_N:
		return 0
	p.daily["g_boss"] = _used(p, "g_boss") + 1
	var n := boss_coin(p)
	_add_coin(p, n)
	_add_exp(p, 5)
	return n


static func bought(p, i: int) -> bool:   # Added: 길드 상점은 품목마다 하루 1회 (다이아 무한 교환 방지)
	return _used(p, "gs%d" % i) > 0


static func all_cost(p) -> int:   # Added: C-403 — [모두 구매]가 실제로 쓸 코인 (모자라면 살 수 있는 것까지만)
	var c := 0
	for i in range(SHOP.size()):
		if not bought(p, i) and coin(p) - c >= int(SHOP[i][1]):
			c += int(SHOP[i][1])
	return c


static func item(p, i: int) -> Array:   # Added: 루프 26회차 — 전용 장비를 만든 뒤 단조석·비전서·보석 칸은 골드 주머니 (일일 상점과 같은 규칙)
	var it: Array = SHOP[i]
	# Removed: if typeof(it[2]) == TYPE_INT and int(it[2]) in [0, 1, 4] and Options.excl_lv(p, int(it[2])) >= 1:
	# Removed: 	return ["골드 주머니 1시간", it[1], "gold", 1.0]
	# Modified: C-33 — 재료는 이제 동료 강화에 계속 쓰임 (같은 골드 주머니가 세 칸 나오던 것)
	return it


static func buy(p, i: int) -> bool:
	# Removed: var it: Array = SHOP[i]
	var it: Array = item(p, i)   # Modified: 루프 26회차
	if not is_open(p) or coin(p) < int(it[1]) or bought(p, i):   # Modified: 하루 1회
		return false
	p.daily["gs%d" % i] = 1   # Added
	_add_coin(p, -int(it[1]))
	if str(it[2]) == "gems":
		p.gems += float(it[3])
	elif str(it[2]) == "gold":   # Added: 루프 26회차
		p.gold += Daily.gold_hours(p, float(it[3]))
	else:
		p.mats[int(it[2])] = float(p.mats[int(it[2])]) + float(it[3])
	return true


static func cp_mult(p) -> float:
	if p.batch_cheat or not is_open(p):
		return 1.0
	# Removed: return 1.0 + BUFF_STEP * (lv(p) - 1)
	return pow(1.0 + BUFF_STEP, lv(p) - 1) * pow(1.0 + SKILL_STEP, skill(p))   # Modified: P-10


static func skill(p) -> int:   # Added: P-10 — 길드 기술: 남는 길드 코인으로 영구 전투력
	return int(p.guild.get("skill", 0))


static func skill_cost(p) -> int:
	return 100 * (skill(p) + 1)


static func skill_up(p) -> bool:
	if not is_open(p) or coin(p) < skill_cost(p):
		return false
	_add_coin(p, -skill_cost(p))
	p.guild["skill"] = skill(p) + 1
	p._cp = -1.0
	return true


static func left(p) -> int:   # 오늘 남은 할 일 수 (메뉴 빨간 점)
	if not is_open(p):
		return 0
	return (1 - _used(p, "g_check")) + (DONATE_N - _used(p, "g_don")) + (BOSS_N - _used(p, "g_boss"))


# 하루가 바뀔 때: 길드원(봇) 활동 경험치, 주가 바뀌면 길드 주간 보상 우편
static func on_new_day(p, week_changed: bool) -> void:
	if p.batch_cheat or not is_open(p):
		return
	_add_exp(p, BOT_EXP)
	if week_changed:
		# Removed: Mailbox.send(p, "길드 주간 보상", "%s Lv %d — 이번 주도 수고했어요!" % [NAME, lv(p)], 100.0 * lv(p))
		Mailbox.send(p, "길드 주간 보상", "%s Lv %d" % [NAME, lv(p)], 100.0 * lv(p))   # Modified: C-256 — 글 줄임


static func member_rows(p) -> Array:   # [[이름, 승급 단계, 오늘 기여]] — 봇은 플레이어 근처 단계
	var out: Array = [["나 (용사)", int(p.tier), _used(p, "g_check") * 10 + _used(p, "g_don") * 20 + _used(p, "g_boss") * 5]]
	for i in range(MEMBERS.size()):
		var h := absi(hash("%s%d" % [MEMBERS[i], p.day]))
		out.append([MEMBERS[i], maxi(0, int(p.tier) + (h % 9) - 4), 10 + (h >> 4) % 50])
	return out
