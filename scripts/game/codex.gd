# Added: 장비·유물 도감 (사용자 설계 2026-12-20) — 등급 N·R·SR·SSR·UR·EX, 아이템마다 고유 효과, 중복 획득은 그 아이템 조각 → 강화(무제한).
# 데이터: data/codex_rarity.csv(등급: 이름·시작 소환 등급·기본 효과·색), data/codex_items.csv(아이템: 시스템·등급·이름·효과·그림 모양).
#   확장: 등급·아이템은 CSV 줄만 추가하면 됨 (그림은 tools/gen_codex_icons.py 다시 실행).
# 획득: 소환만. 소환 결과(holdings 등급 장수)가 늘어난 만큼 sync() 가 그 등급에 맞는 도감 등급 아이템으로 바꿔 넣음
#   → 소환 레벨·소원·선택권·패키지 등 holdings 를 늘리는 모든 경로가 그대로 도감으로 이어짐.
#   소환 15단계 → 도감 6등급 묶음: min_grade 기준 (SR 까지 월드 1, SSR 월드 2, UR 월드 4, EX 월드 7부터).
# 효과: 보유한 아이템 모두(도감형). 등급 전투력 배율(system_mult)은 진행 밸런스용으로 그대로 두고, 아이템 효과는 그 위에 곱함.
class_name Codex
extends RefCounted

# Removed: const SYS := [0, 4]   # 장비 · 유물
# Removed: const SYS := [0, 3, 4]   # 장비 · 펫 · 유물
const SYS := [0, 1, 3, 4]   # Modified: 장비 · 스킬 · 펫 · 유물 (루프 2회차 — 스킬도 N~EX 도감: 베기·찌르기·폭발·낙뢰·회오리 x 6등급)
# Removed: const EFFECT_NAMES := ["공격력", "체력", "치명 피해", "골드 획득", "보스 피해", "오프라인 시간"]
# Removed: const EFFECT_NAMES := ["공격력", "체력", "치명 피해", "골드 획득", "보스 피해", "방치 시간"]
# Modified: C-455 — 6번부터는 유물 하나씩만 갖는 고유 효과 (사용자 지시: 모으면 유물에 따라 고유한 효과)
const EFFECT_NAMES := ["공격력", "체력", "치명 피해", "골드 획득", "보스 피해", "방치 시간",
	"치명 확률", "스킬 피해", "스킬 쿨타임", "동료 공격력", "동료 쿨타임", "보스전 시간", "레이드 피해", "탑 피해", "던전 조각", "강화 재료",
	"경험치", "소환 경험치", "추가 소환", "방치 골드", "골드 던전", "빠른 사냥", "능력치 비용", "강화 비용", "장비 공격력", "펫 공격력",
	"룬 획득", "원정 보상", "환생 등반", "스킬 지속", "방치 다이아", "보스 다이아"]   # Modified: C-546 — "스킬 대기" → 동료 창과 같은 "쿨타임"   # Modified: C-309 — 방치 보상 창과 같은 말로
# Removed: const CP_EFFECTS := [0, 1, 2]
const CP_EFFECTS := [0, 1, 2, 6, 9, 24, 25]   # Modified: C-455
const CUT_EFFECTS := [8, 10, 22, 23]   # Added: C-455 — 줄어드는 효과 (1 / (1 + 값) 이라 0 이 되지 않음)
const ONE_EFFECTS := [0, 1, 2, 5, 6, 9, 11, 18, 24, 25]   # 배수 1, 나머지는 2
const RELIC_X := 1.5   # Added: C-455 — 같은 효과를 여러 유물이 나눠 갖던 것이 하나로 모여 그만큼 크게
# Removed: const EFFECT_SCALE := [1.0, 1.0, 1.0, 2.0, 2.0, 1.0]   # 전투력 외 효과는 체감되게 2배
const LV_STEP := 0.25   # 강화 1단계당 기본 효과 +25%

static var rarities: Array = []   # [{id, name, min_grade, base, color}]
static var items: Array = []      # [{id, system, rarity(번호), name, effect, shape}]
static var _by_id := {}
static var _by_sys := {}   # Added: C-447


static func _ensure() -> void:
	if not items.is_empty():
		return
	var f := FileAccess.open("res://data/codex_rarity.csv", FileAccess.READ)
	f.get_csv_line()
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() >= 5 and r[0] != "":
			rarities.append({"id": r[0], "name": r[1], "min_grade": int(r[2]), "base": float(r[3]), "color": Color.html(r[4])})
	var ri := {}
	for i in range(rarities.size()):
		ri[rarities[i]["id"]] = i
	f = FileAccess.open("res://data/codex_items.csv", FileAccess.READ)
	f.get_csv_line()
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() >= 6 and r[0] != "":
			var it := {"id": r[0], "system": int(r[1]), "rarity": int(ri[r[2]]), "name": r[3], "effect": int(r[4]), "shape": r[5]}
			items.append(it)
			_by_id[r[0]] = it


static func item(id: String) -> Dictionary:
	_ensure()
	return _by_id.get(id, {})


static func list(s: int) -> Array:   # 시스템 s 의 아이템 (등급 순, CSV 순)
	_ensure()
	# Removed: return items.filter(func(it): return it["system"] == s)
	if not _by_sys.has(s):   # Modified: C-447 — 화면을 갱신할 때마다 도감 전체를 거르던 것 (내용은 CSV 라 바뀌지 않음)
		_by_sys[s] = items.filter(func(it): return it["system"] == s)
		_by_sys[s].make_read_only()
	return _by_sys[s]


static func rarity_of_grade(k: int) -> int:   # 소환 등급 k → 도감 등급 번호
	_ensure()
	var r := 0
	for i in range(rarities.size()):
		if k >= int(rarities[i]["min_grade"]):
			r = i
	return r


static func rarity_open(p, r: int) -> bool:   # 지금 소환 풀에서 나올 수 있는 등급인지
	_ensure()
	return p.pool_top() >= int(rarities[r]["min_grade"])


static func rarity_lock(p, r: int) -> String:   # Added: C-233 — 아직 안 나오는 등급이면 여는 월드, 나오면 ""
	return "" if rarity_open(p, r) else "월드 %d 개방" % maxi(1, int(rarities[r]["min_grade"]) - Formulas.max_grade(0))


# ── 보유 상태: p.codex = {id: [얻은 장수, 강화 단계, 쓴 조각]} ──
static func copies(p, id: String) -> int:
	return int(p.codex[id][0]) if p.codex.has(id) else 0


static func lv(p, id: String) -> int:
	return int(p.codex[id][1]) if p.codex.has(id) else 0


static func shards(p, id: String) -> int:   # 첫 장 뒤 중복 = 조각
	return maxi(0, copies(p, id) - 1 - (int(p.codex[id][2]) if p.codex.has(id) else 0))


# Added: 구간제 조각 곡선 (사용자 요청 2026-12-20 — 처음엔 금방, 후반엔 여러 번 뽑아야, 단계 간극 크게)
# 뽑기 게임의 색 별 초월 구조: 5단계마다 별 색이 바뀌고(노랑→주황→빨강→보라→무지개) 색이 바뀔 때마다 요구 조각이 크게 뜀.
# 첫 색(1~5단계)은 1~3조각이라 금방, 그 뒤는 흔한 등급일수록 조각이 많이 듦(흔한 등급은 중복이 잘 나오니까).
const SHARD_STEPS := [1, 1, 2, 2, 3, 5, 6, 8, 10, 12, 20, 25, 30, 40, 50, 80, 100, 130, 160, 200]
const SHARD_GROWTH := 1.2      # 20단계 넘으면 단계마다 x1.2 (무제한)
const SHARD_RARITY := [3.0, 2.5, 2.0, 1.5, 1.2, 1.0]   # 6단계부터 등급별 배수 (N → EX)
const STAR_TIERS := ["노랑", "주황", "빨강", "보라", "무지개"]


static func shard_need(at_lv: int, rarity: int) -> int:
	var b: float = SHARD_STEPS[at_lv] if at_lv < SHARD_STEPS.size() else SHARD_STEPS[-1] * pow(SHARD_GROWTH, at_lv - SHARD_STEPS.size() + 1)
	return int(ceil(b * (SHARD_RARITY[mini(rarity, SHARD_RARITY.size() - 1)] if at_lv >= 5 else 1.0)))


static func star_text(at_lv: int) -> String:   # 예: 12단계 → "빨강★2"
	if at_lv <= 0:
		return "★0"
	return "%s★%d" % [STAR_TIERS[mini((at_lv - 1) / 5, STAR_TIERS.size() - 1)], (at_lv - 1) % 5 + 1 if at_lv <= 5 * STAR_TIERS.size() else at_lv - 5 * (STAR_TIERS.size() - 1)]


const STAR_COLS := [Color("ffd84a"), Color("ff9a3c"), Color("ff5c5c"), Color("c58bff"), Color("ff9df5")]   # Added: C-36 — 노랑~무지개 별 색


static func star_parts(at_lv: int) -> Array:   # Added: C-36 — [색 단계, 별 수]
	if at_lv <= 0:
		return [0, 0]
	var t := mini((at_lv - 1) / 5, STAR_TIERS.size() - 1)
	return [t, at_lv - 5 * t]


static func need(p, id: String) -> int:   # 다음 강화에 드는 조각 — 구간제 곡선
	# Removed: return lv(p, id) + 1
	return shard_need(lv(p, id), int(item(id)["rarity"]))   # Modified: 구간제


static func can_up(p, id: String) -> bool:
	return copies(p, id) > 0 and shards(p, id) >= need(p, id)


static func upgrade(p, id: String) -> bool:
	if not can_up(p, id):
		return false
	var e: Array = p.codex[id]
	e[2] = int(e[2]) + need(p, id)
	e[1] = int(e[1]) + 1
	if item(id)["rarity"] >= 5:   # Added: C-488 — 다 모은 뒤(60일차)로는 "SSR 획득" 한정 패키지가 한 번도 안 뜨던 것 → 가장 높은 등급의 별이 오를 때도
		Packages.trigger(p, "lim_gear", str(item(id)["system"]))
	p._cp = -1.0
	Tutorial.count(p, "grow")   # Added: C-20
	return true


static func upgrade_all(p, s := -1) -> int:   # 조각이 되는 만큼 전부 (시스템 s, -1 = 둘 다)
	var n := 0
	for it in items:
		if s >= 0 and it["system"] != s:
			continue
		while upgrade(p, it["id"]):
			n += 1
	return n


static func value(p, id: String, at_lv := -1) -> float:   # 효과 비율 (0.05 = +5%)
	var it := item(id)
	var l := lv(p, id) if at_lv < 0 else at_lv
	# Removed: return float(rarities[it["rarity"]]["base"]) * EFFECT_SCALE[it["effect"]] * (1.0 + LV_STEP * l)
	return float(rarities[it["rarity"]]["base"]) * (1.0 if ONE_EFFECTS.has(it["effect"]) else 2.0) * (RELIC_X if it["system"] == 4 else 1.0) * (1.0 + LV_STEP * l)   # Modified: C-455


static var _relic_of := {}   # Added: C-455 — 효과 번호 → 유물


static func eff(p, e: int) -> float:   # Added: C-455 — 유물 고유 효과(6번부터)의 배율. 없으면 1, 줄어드는 효과는 1보다 작음
	if p.batch_cheat or sim_off:
		return 1.0
	if _relic_of.is_empty():
		for it in list(4):
			_relic_of[it["effect"]] = it["id"]
	if copies(p, _relic_of[e]) <= 0:
		return 1.0
	var v := 1.0 + value(p, _relic_of[e])
	return 1.0 / v if CUT_EFFECTS.has(e) else v


static func eff_text(p, id: String, at_lv := -1) -> String:   # Added: C-455 — "+16.0%" 또는 "-10.7%"
	var v := value(p, id, at_lv)
	return "-%.1f%%" % ((1.0 - 1.0 / (1.0 + v)) * 100.0) if CUT_EFFECTS.has(item(id)["effect"]) else "+%.1f%%" % (v * 100.0)


static func pet(p) -> String:   # Added: C-102 — 함께 다니는 펫: 고른 것, 없으면 가장 좋은 것 (등급, 강화 순)
	if copies(p, p.pet_pick) > 0:
		return p.pet_pick
	var top := ""
	for it in list(3):
		if copies(p, it["id"]) > 0 and (top == "" or [it["rarity"], lv(p, it["id"])] > [item(top)["rarity"], lv(p, top)]):
			top = it["id"]
	return top


static func discovered(p, s: int) -> int:
	var n := 0
	for it in list(s):
		if copies(p, it["id"]) > 0:
			n += 1
	return n


# 소환으로 늘어난 holdings 를 도감 아이템으로. 새로 발견한 아이템 id 목록
static var last_gain := {}   # Added: 루프 6회차 — 마지막 sync 에서 아이템별로 얻은 장수 (소환 결과 창의 아이템 카드용)


static func sync(p) -> Array:
	_ensure()
	last_gain = {}
	var fresh: Array = []
	for s in SYS:
		for k in range(Formulas.GRADE_COUNT):
			var d: int = int(p.holdings[s][k]) - int(p.codex_conv[s][k])
			if d <= 0:
				continue
			p.codex_conv[s][k] = int(p.holdings[s][k])
			var r := rarity_of_grade(k)
			var pool: Array = list(s).filter(func(it): return it["rarity"] == r)
			if pool.is_empty():
				continue
			var add := {}
			if d > 200:   # ponytail: 대량은 고르게 나누고 나머지만 무작위 (후반 수십만 장)
				for it in pool:
					add[it["id"]] = d / pool.size()
				d %= pool.size()
			for _i in range(d):
				var id: String = pool[p._rng.randi() % pool.size()]["id"]
				add[id] = int(add.get(id, 0)) + 1
			for id in add:
				if not p.codex.has(id):
					p.codex[id] = [0, 0, 0]
					fresh.append(id)
				p.codex[id][0] = int(p.codex[id][0]) + int(add[id])
				last_gain[id] = int(last_gain.get(id, 0)) + int(add[id])   # Modified: C-36 — 한 도감 등급이 두 단계로 나뉘면 앞 단계 수를 덮어쓰던 것
	for id in fresh:   # Added: BM — 새 SSR 이상 장비·스킬·펫·유물
		if item(id)["rarity"] >= 3:
			Packages.trigger(p, "lim_gear", str(item(id)["system"]))
	if not fresh.is_empty():
		p._cp = -1.0
	return fresh


static var sim_off := false   # Added: 밸런스 원인 분리 실험용 (tests/alpha_playthrough.gd "nocodex") — 게임에서는 늘 false


static func _mult(p, effs: Array) -> float:
	if p.batch_cheat or sim_off:   # Modified: 실험 스위치   # 치트(봇) 경로는 꺼 둠 — 시뮬레이션 대조 기준선 유지 (items.gd codex_mult 와 같게)
		return 1.0
	var keep: bool = p._cp >= 0.0 and effs.size() == 1   # Added: C-527 — 골드·보스 배율을 초마다 수십 번 도감 전체를 훑어 세던 것 → 도감이 바뀌면 전투력도 다시 세므로(_cp = -1) 그때만
	if keep and p._codex_m.has(effs[0]):
		return p._codex_m[effs[0]]
	var m := 1.0
	for id in p.codex:
		var it := item(id)
		if not it.is_empty() and copies(p, id) > 0 and effs.has(it["effect"]):
			# Removed: m *= 1.0 + value(p, id)
			m += value(p, id)   # Modified: 곱 → 합 (64종이 서로 곱해져 강화 전에도 x4.5 — 무과금 엔딩 속도 보정 2026-12-20)
	if keep:   # Added: C-527
		p._codex_m[effs[0]] = m
	return m


# Added: C-575 — 몬스터 도감: 월드마다 일반 몬스터 셋과 보스, 잡은 수로 레벨이 오르고 레벨마다 전투력 (방치형 공통: 처치 수 → 단계 → 능력치)
const MON_STEPS := [10, 50, 150, 300, 600, 1000, 1500, 2500, 4000, 6000]
const MON_BOSS := 20.0   # 보스는 50스테이지에 한 번이라 필요한 수를 이만큼 나눔
const MON_CP := 0.005


static func mon_need(i: int, at_lv: int) -> int:   # i = (월드 - 1) * 4 + 몬스터 (3 = 보스)
	return ceili(MON_STEPS[at_lv] / (MON_BOSS if i % 4 == 3 else 1.0)) if at_lv < MON_STEPS.size() else 0


static func mon_lv(p, i: int) -> int:
	var l := 0
	while l < MON_STEPS.size() and int(p.mon_kills[i]) >= mon_need(i, l):
		l += 1
	return l


static func mon_kill(p, g: int, n := 1) -> void:
	var i := (mini(Formulas.world_of(g), Formulas.TOTAL / Formulas.STAGES) - 1) * 4 + (3 if g % 50 == 0 else g % 3)
	var was := mon_lv(p, i)
	p.mon_kills[i] = int(p.mon_kills[i]) + n
	if mon_lv(p, i) != was:
		p._cp = -1.0


static func mon_pass(p, upto: int) -> void:   # Added: C-578 — 1 ~ upto 스테이지를 한 번씩 지나온 만큼
	for i in range(p.mon_kills.size()):
		p.mon_kills[i] = int(p.mon_kills[i]) + clampi(upto - i / 4 * Formulas.STAGES, 0, Formulas.STAGES) / (50 if i % 4 == 3 else 3)
	p._cp = -1.0


static func mon_mult(p) -> float:
	if p.batch_cheat or sim_off:
		return 1.0
	return 1.0 + MON_CP * range(p.mon_kills.size()).reduce(func(a, i): return a + mon_lv(p, i), 0)


static func cp_mult(p) -> float:
	return _mult(p, CP_EFFECTS)


# Added: C-457 — 장비 장착 효과. "장착" 이라고 적혀 있을 뿐 아무 효과가 없던 것 → 칸마다 가장 좋은 장비 하나가 공격력을 더 올림 (방치형 공통: 보유 효과 + 장착 효과)
const EQ_SHAPES := [["sword", "axe", "bow", "spear", "staff"], ["helmet"], ["armor"], ["gloves"], ["boots"], ["shield"]]
const EQ_X := 5.0   # 등급 기본값의 몇 배인지 — SR +10%, SSR +20%, UR +40%, EX +80%


static func equip_value(p, id: String, at_lv := -1) -> float:
	return float(rarities[item(id)["rarity"]]["base"]) * EQ_X * (1.0 + LV_STEP * (lv(p, id) if at_lv < 0 else at_lv))


static func worn(p, k: int) -> String:   # k번째 칸에서 장착 효과가 가장 큰 것 (자동 장착)
	var best := ""
	for it in list(0):
		if EQ_SHAPES[k].has(it["shape"]) and copies(p, it["id"]) > 0 and (best == "" or [equip_value(p, it["id"]), it["rarity"]] > [equip_value(p, best), item(best)["rarity"]]):
			best = it["id"]
	return best


static func equip_mult(p) -> float:
	if p.batch_cheat or sim_off:
		return 1.0
	var m := 1.0
	for k in range(EQ_SHAPES.size()):
		var id := worn(p, k)
		if id != "":
			m += equip_value(p, id)
	return m


static func gold_mult(p) -> float:
	return _mult(p, [3])


static func boss_mult(p) -> float:
	return _mult(p, [4])


static func offline_mult(p) -> float:
	return _mult(p, [5])


static func icon(id: String) -> String:
	return "res://assets/codex/%s.png" % id


static func rarity_name(id: String) -> String:
	return rarities[item(id)["rarity"]]["name"]


static func color(id: String) -> Color:
	return rarities[item(id)["rarity"]]["color"]


# 이름 + 상세 효과 (툴팁·상세 창 공용)
static func describe(p, id: String) -> String:
	var it := item(id)
	var c := copies(p, id)
	if c == 0:
		# Removed: return "???  [%s]\n얻으면 %s +%.1f%%\n아직 발견하지 못함 — %s 소환에서 얻을 수 있음%s" % [rarity_name(id), EFFECT_NAMES[it["effect"]], value(p, id) * 100.0, PlayerGame.SYSTEM_NAMES[it["system"]], "" if rarity_open(p, it["rarity"]) else "\n(이 등급은 더 높은 월드에서 소환에 나옴)"]   # Modified: C-17 — 효과 미리보기
		# Removed: return "???  [%s]\n%s +%.1f%%" % [rarity_name(id), EFFECT_NAMES[it["effect"]], value(p, id) * 100.0]   # Modified: C-17 — 효과 미리보기   # Modified: C-24 — 글 줄임
		return "%s  [%s]\n%s %s" % [it["name"], rarity_name(id), EFFECT_NAMES[it["effect"]], eff_text(p, id)]   # Modified: C-455 / C-69 — 이름도 보여 줌
	# Removed: return "%s  [%s]  %s (+%d강)\n효과: %s +%.1f%%  (다음 강화 +%.1f%%)\n보유 %s장 · 조각 %s / %s" % [it["name"], rarity_name(id), star_text(lv(p, id)), lv(p, id), EFFECT_NAMES[it["effect"]], value(p, id) * 100.0, value(p, id, lv(p, id) + 1) * 100.0, NumFmt.korean(float(c)), NumFmt.korean(float(shards(p, id))), NumFmt.korean(float(need(p, id)))]   # Modified: 큰 수 표시 (억·조)
	return "%s  [%s]  %s (+%d강)\n%s %s\n조각 %s / %s" % [it["name"], rarity_name(id), star_text(lv(p, id)), lv(p, id), EFFECT_NAMES[it["effect"]], eff_text(p, id), NumFmt.korean(float(shards(p, id))), NumFmt.korean(float(need(p, id)))]   # Modified: 큰 수 표시 (억·조)   # Modified: C-24 — 글 줄임
