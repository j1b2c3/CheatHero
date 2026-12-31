# 영웅 — 핵심 뽑기 콘텐츠 (사용자 설계 2026-12-20, 문서/지난기록/CheatHero_동료_뽑기_설계.md)
# 영웅마다 이름·직업·일러스트·액티브 스킬·패시브·돌파(중복 조각)·레벨(영혼석과 역할 훈련서)·전용 무기·전용 장신구·코스튬.
# 데이터: data/companions.csv (등급은 codex_rarity.csv 공용). 영웅을 추가하려면 CSV 한 줄 + tools/gen_comp_illust.py 실행.
# 획득: 영웅 소환 — 늘어난 holdings[2] 를 sync() 가 같은 등급 묶음(Codex.rarity_of_grade)의 영웅으로 바꿈.
# 효과: 편성(5칸)한 영웅의 패시브 + 쿨타임마다 자동 발동하는 스킬 버프. 보유 영웅 수만큼 도감 보너스.
class_name Companions
extends RefCounted

const SYS := 2
const HERO := "c20"   # 처음부터 가진 영웅. 다른 영웅처럼 키우고 편성에서 뺄 수도 있음
const SLOTS := 5
const SLOT_OPEN := [0, 0, 0, 7501, 17501]   # 편성 칸이 열리는 최고 기록
const FRONT := 2   # 첫 두 칸이 앞줄, 나머지가 뒷줄 (세븐나이츠 리버스의 기본 진형)
const ROW_X := 1.5   # 앞줄은 체력·회복력, 뒷줄은 공격력·보스 피해 패시브에 곱함
const SKILL_NAMES := ["전투력", "보스 피해", "골드 획득"]
const PASSIVE_NAMES := ["공격력", "골드 획득", "보스 피해", "방치 시간", "스킬 쿨타임", "체력", "회복력"]   # 방치 보상 창과 같은 말로
enum { ATK, GOLD, BOSS, OFFLINE, CDR, HP, HEAL }
const ROLES := ["탱커", "딜러", "힐러", "지원"]
const ROLE_SKILL := {"탱커": [16.0, 0.6], "딜러": [8.0, 1.0], "힐러": [8.0, 0.6], "지원": [12.0, 0.7]}   # [스킬 지속 초, 스킬 세기]
const HEAL_CD_CUT := 5.0       # 힐러 스킬: 다른 영웅의 남은 쿨타임 -5초
const SECOND_STAR := 2         # 두 번째 패시브가 열리는 별
const CD_STAR := 4             # 스킬 대기가 줄어드는 별
const CD_STAR_X := 0.9
const SECOND_UP_STAR := 6      # 두 번째 패시브가 커지는 별
const DUR_STAR := 9            # 스킬이 오래 가는 별
const DUR_STAR_X := 1.25
const SECOND_MAX_STAR := 12    # 두 번째 패시브가 첫 번째만큼 커지는 별
const POWER_STAR := 15         # 스킬이 세지는 별
const POWER_STAR_X := 1.5
const MILESTONE := {SECOND_STAR: "두 번째 패시브", CD_STAR: "스킬 대기 -10%", SECOND_UP_STAR: "두 번째 패시브 강화", DUR_STAR: "스킬 지속 +25%", SECOND_MAX_STAR: "두 번째 패시브 최대", POWER_STAR: "스킬 위력 +50%"}
# 스킬 특성: [이름, 평소 세기, 조건이 맞으면 더 곱하는 값, 자동 편성이 셈하는 평균, 설명, 전용 무기로 커지는 값(없음·얻음·4등급)]. 보스전 평균이 특성 없는 스킬과 비슷하고, 한 단계마다 10% 남짓 세지게
const TRAITS := {
	"open": ["선제", 0.7, 2.3, 1.0, "보스전 첫 %d초 x2.3", [10, 13, 16]],
	"end": ["마무리", 0.6, 3.0, 0.95, "보스 체력 %d%% 아래 x3", [30, 37, 45]],
	"link": ["협공", 0.7, 1.8, 1.05, "다른 영웅 스킬과 겹치면 x%s", [1.8, 2.0, 2.2]],
	"time": ["지연", 0.9, 1.0, 0.95, "보스 시간 +1초, 최대 %d초", [3, 4, 5]],
	"burst": ["일격", 2.0, 1.0, 2.0, "", [2.0, 2.2, 2.4]],   # 지속 시간이 절반
	"luck": ["행운", 0.4, 7.0, 1.0, "%d%% 확률로 x7", [25, 29, 33]],
}
const TRAIT_TIER := [1, 4]     # 특성이 커지는 전용 무기 등급
const LV_X := 1.023            # 레벨 1당 패시브에 곱함
const LV_SK_X := 1.017         # 레벨 1당 스킬 세기에 곱함
const LV_BASE := 20            # N등급의 돌파 전 최대 레벨
const LV_STAR := 15            # 돌파 한 번, 또는 등급 하나에 오르는 최대 레벨
const LV_COST_X := 1.08        # 레벨 1당 재료
const BOOK_RATE := 0.2         # 방치 보상의 훈련서는 영혼석의 이만큼씩 네 역할 모두
const BOOK_COST := 0.5         # 레벨에 드는 훈련서는 영혼석의 이만큼. 한 역할에 몰아 키우면 그 역할의 훈련서가 모자람
const BOOK_NAMES := ["수호 훈련서", "투지 훈련서", "치유 훈련서", "지휘 훈련서"]   # ROLES 순서
const GEAR_RATE := [0.0, 0.0, 0.0, 0.3, 0.6, 1.0]   # 등급별: 그 영웅을 1장 뽑을 때 전용 장비가 함께 나올 확률
const TIER_STEP := [0.3, 0.05]   # 전용 장비 1등급당 +30% 와 +5% 를 곱함
const OLD_TIER_LV := 10        # 옛 저장: 전용 장비 1등급당 강화 한도였던 값
const SET_CD := 0.8            # 무기·장신구를 둘 다 가지면 쿨타임 x0.8
const MAT := 2   # 레벨 재료 (Enhance.MAT_NAMES: 영혼석). 역할 훈련서도 듦
const PASSIVE_BASE := [0.02, 0.04, 0.08, 0.18, 0.4, 0.9]   # 등급별, 한 등급마다 2배 이상 (사용자 요청: 높은 등급의 기본값·강화 효율을 훨씬 높게)
const POWER_BASE := [0.1, 0.2, 0.5, 1.2, 3.0, 8.0]   # 전투 패시브(공격력·체력·회복력·보스 피해)의 기본값. 골드·방치 시간·쿨타임과 스킬은 PASSIVE_BASE 그대로
const GROW_R := [1.0, 1.25, 1.6, 2.0, 2.5, 3.0]   # 등급별 돌파 효율
const GEAR_MIN := 3   # 전용 장비는 SSR 부터 (사용자 요청)
const STAR_STEP := 0.2   # 돌파 1번당 +20% x 등급 효율
const COSTUME_MULT := 1.1
const COSTUME_GEMS := 1000.0   # x (등급 번호 + 1)
const OWN_PCT := 0.01   # 보유 효과: 1% x (등급+1) x (1 + 0.1 x 별). 편성하지 않은 영웅을 뽑고 키워도 강해짐
const SYNERGY := {3: 0.1, 4: 0.2}   # 편성한 다섯 명의 역할 가짓수 → 전투력
# 소환하면 조각 PULL_SHARDS 개. 조각을 UNLOCK 개 모으거나, 1/UNLOCK 확률로 바로 합류한다.
# 해방에 드는 조각 = 이미 있는 영웅이 통째로 나왔을 때 받는 조각 = 첫 별에 드는 조각 (쿠키런: 킹덤의 영혼석과 같은 비율)
const UNLOCK := [5, 5, 10, 20, 30, 40]   # 해방에 드는 조각 (N → EX)
const PULL_SHARDS := 2
# 상태 p.comp_shard[id] = 아직 없는 영웅의 조각. 합류하면 지움
# 상태 p.comp[id] = [1 + 얻은 조각, 쓴 조각, 별, 레벨, 옛 전용 무기 강화, 옛 전용 장신구 강화, 코스튬 보유(0/1), 코스튬 착용(0/1)]
enum { N, SPENT, STAR, LV, WPN, ACC, COS, WEAR, SK, PAS, WN, AN }   # 옛 스킬·패시브 강화(레벨로 합침)·얻은 전용 무기 수·장신구 수

static var all: Array = []
static var _by_id := {}


static func slots(p) -> int:   # 열린 편성 칸 수
	return 3 + int(p.max_g >= SLOT_OPEN[3]) + int(p.max_g >= SLOT_OPEN[4])


static func _ensure() -> void:
	if not all.is_empty():
		return
	Codex._ensure()
	var ri := {}
	for i in range(Codex.rarities.size()):
		ri[Codex.rarities[i]["id"]] = i
	var f := FileAccess.open("res://data/companions.csv", FileAccess.READ)
	var head := f.get_csv_line()
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() < head.size() or r[0] == "":
			continue
		var c := {}
		for i in range(head.size()):
			c[head[i]] = r[i]
		c["rarity"] = int(ri[c["rarity"]])
		c["skill_type"] = int(c["skill_type"])
		c["passive_type"] = int(c["passive_type"])
		c["passive2_type"] = int(c["passive2_type"])
		all.append(c)
		_by_id[c["id"]] = c


static func info(id: String) -> Dictionary:
	_ensure()
	return _by_id.get(id, {})


static func _g(p, id: String, i: int) -> int:
	return int(p.comp[id][i]) if p.comp.has(id) and p.comp[id].size() > i else 0


static func _s(p, id: String, i: int, v: int) -> void:
	while p.comp[id].size() <= AN:   # 옛 저장 대응
		p.comp[id].append(0)
	p.comp[id][i] = v
	p._cp = -1.0


static func copies(p, id: String) -> int:
	return _g(p, id, N)


static func owned(p, id: String) -> bool:
	return copies(p, id) > 0


static func star(p, id: String) -> int:
	return _g(p, id, STAR)


static func lv(p, id: String) -> int:
	return _g(p, id, LV)


static func shards(p, id: String) -> int:   # 없는 영웅은 해방까지 모은 조각
	if not owned(p, id):
		return int(p.comp_shard.get(id, 0))
	return maxi(0, copies(p, id) - 1 - _g(p, id, SPENT))


static func discovered(p) -> int:
	_ensure()
	return all.filter(func(c): return owned(p, c["id"])).size()


# ── 성장 ──
static func unlock(id: String) -> int:
	return UNLOCK[info(id)["rarity"]]


static func star_need(p, id: String) -> int:   # 다음 별에 드는 조각 (구간제 곡선 Codex.shard_need), 없는 영웅은 해방에 드는 조각
	return Codex.shard_need(star(p, id), info(id)["rarity"]) * unlock(id) if owned(p, id) else unlock(id)


static func star_up(p, id: String) -> bool:
	if not owned(p, id) or shards(p, id) < star_need(p, id):
		return false
	_s(p, id, SPENT, _g(p, id, SPENT) + star_need(p, id))
	_s(p, id, STAR, star(p, id) + 1)
	if info(id)["rarity"] >= 5:
		Packages.trigger(p, "lim_hero", id)
	Tutorial.count(p, "grow")
	return true


static func lv_cap(p, id: String) -> int:
	return LV_BASE + LV_STAR * (int(info(id)["rarity"]) + star(p, id))


static func role_i(id: String) -> int:
	return ROLES.find(info(id)["role"])


static func book_cost(id: String, n: int) -> float:
	return ceilf(_cost(id, n) * BOOK_COST)


static func scale_old(p) -> void:   # 옛 저장: 한 장을 해방에 드는 조각 수로 (별에 드는 조각도 그만큼이라 진행은 그대로)
	for id in p.comp:
		if owned(p, id):
			_s(p, id, N, 1 + (copies(p, id) - 1) * unlock(id))
			_s(p, id, SPENT, _g(p, id, SPENT) * unlock(id))


static func merge_old(p) -> void:   # 옛 저장: 골드 레벨·스킬 강화·패시브 강화를 같은 세기의 레벨로 합침
	for id in p.comp:
		var g: float = GROW_R[info(id)["rarity"]]
		var x := (1.0 + g * 0.005 * lv(p, id)) * (1.0 + g * 0.01 * _g(p, id, PAS))
		_s(p, id, LV, mini(roundi(log(x) / log(LV_X)), lv_cap(p, id)))
		_s(p, id, SK, 0)
		_s(p, id, PAS, 0)


static func _cost(id: String, n: int) -> float:
	return ceilf(5.0 * (info(id)["rarity"] + 1) * pow(LV_COST_X, n))


static func cost_at(id: String, n: int) -> float:   # 영혼석은 처음 40레벨까지 깎아 줌 (40%에서 100%로). 훈련서는 그대로
	return ceilf(_cost(id, n) * minf(1.0, 0.4 + 0.6 * n / 40.0))


static func up_cost(p, id: String) -> float:
	return cost_at(id, lv(p, id))


static func can_up(p, id: String) -> bool:
	return owned(p, id) and lv(p, id) < lv_cap(p, id) and float(p.mats[MAT]) >= up_cost(p, id) \
		and float(p.books[role_i(id)]) >= book_cost(id, lv(p, id))


static func up(p, id: String) -> bool:
	if not can_up(p, id):
		return false
	p.mats[MAT] = float(p.mats[MAT]) - up_cost(p, id)
	p.books[role_i(id)] = float(p.books[role_i(id)]) - book_cost(id, lv(p, id))
	_s(p, id, LV, lv(p, id) + 1)
	Tutorial.count(p, "grow")
	return true


const RESET_GEMS := 300.0   # 초기화 비용


static func reset_gain(p, id: String) -> Array:   # 초기화하면 돌려받는 [재료, 양]. 돌파와 전용 장비는 그대로
	var n := lv(p, id)
	if n == 0:
		return []
	return [["mat_%d" % MAT, range(n).reduce(func(a, i): return a + cost_at(id, i), 0.0)],
		["book_%d" % role_i(id), range(n).reduce(func(a, i): return a + book_cost(id, i), 0.0)]]


static func reset(p, id: String) -> bool:
	var got := reset_gain(p, id)
	if got.is_empty() or p.gems < RESET_GEMS:
		return false
	p.gems -= RESET_GEMS
	for g in got:
		var box: Array = p.books if g[0].begins_with("book") else p.mats
		var k := int(g[0].get_slice("_", 1))
		box[k] = float(box[k]) + g[1]
	_s(p, id, LV, 0)
	return true


static func has_gear(id: String) -> bool:   # 전용 장비를 쓸 수 있는 등급인지
	return int(info(id)["rarity"]) >= GEAR_MIN


static func gear_n(p, id: String, slot: int) -> int:   # 얻은 전용 장비 수 — 소환 전에 강화해 둔 옛 저장은 그만큼 가진 것으로 침
	if not has_gear(id):
		return 0
	var t := ceili(_g(p, id, WPN if slot == 0 else ACC) / float(OLD_TIER_LV))
	return maxi(_g(p, id, WN if slot == 0 else AN), _tier_sum(id, t))


static func _tier_sum(id: String, t: int) -> int:   # t등급까지 모아야 하는 수: 첫 1개로 1등급, 그 뒤는 k, 2k, 3k… (k = SSR 3 · UR 2 · EX 1)
	return 1 + (6 - int(info(id)["rarity"])) * t * (t - 1) / 2 if t > 0 else 0


static func gear_tier(p, id: String, slot: int) -> int:
	var n := gear_n(p, id, slot)
	return int((sqrt(8.0 * (n - 1) / (6 - int(info(id)["rarity"])) + 1.0) + 1.0) / 2.0 + 1e-9) if n > 0 else 0


static func gear_next(p, id: String, slot: int) -> Array:   # [지금 등급에서 모은 수, 다음 등급까지 필요한 수]
	var t := gear_tier(p, id, slot)
	return [gear_n(p, id, slot) - _tier_sum(id, t), _tier_sum(id, t + 1) - _tier_sum(id, t)]


static func gear_x(p, id: String, slot: int) -> float:   # 무기는 패시브에, 장신구는 스킬에 곱함
	return TIER_STEP.reduce(func(m, s): return m * (1.0 + s * gear_tier(p, id, slot)), 1.0)


static func has_set(p, id: String) -> bool:
	return gear_tier(p, id, 0) > 0 and gear_tier(p, id, 1) > 0


# 한 번에 키우기: 모든 영웅의 돌파 → 고른 영웅(없으면 편성한 영웅)을 싼 것부터. 반환 = 강화한 횟수
static func lack(p, team := []) -> String:   # [모두 강화]가 막힌 까닭: 영혼석은 되는데 모자란 훈련서, 아니면 ""
	for id in party(p) if team.is_empty() else team:
		if lv(p, id) < lv_cap(p, id) and up_cost(p, id) <= float(p.mats[MAT]) and not can_up(p, id):
			return BOOK_NAMES[role_i(id)]
	return ""


static func grow_all(p, team := []) -> int:
	_ensure()
	var n := 0
	for c in all:
		while star_up(p, c["id"]):
			n += 1
	var pt: Array = party(p) if team.is_empty() else team
	while true:
		var best := ""
		for id in pt:
			if can_up(p, id) and (best == "" or up_cost(p, id) < up_cost(p, best)):
				best = id
		if best == "" or not up(p, best):
			break
		n += 1
	return n


static func costume_cost(id: String) -> float:
	return COSTUME_GEMS * (info(id)["rarity"] + 1)


static func has_costume(p, id: String) -> bool:
	return _g(p, id, COS) == 1


static func wearing(p, id: String) -> bool:
	return has_costume(p, id) and _g(p, id, WEAR) == 1


static func buy_costume(p, id: String) -> bool:
	if not owned(p, id) or info(id)["costume"] == "" or has_costume(p, id) or p.gems < costume_cost(id):
		return false
	p.gems -= costume_cost(id)
	wear_new(p, id)
	return true


static func wear_new(p, id: String) -> void:
	_s(p, id, COS, 1)
	_s(p, id, WEAR, 1)


static func toggle_wear(p, id: String) -> void:
	if has_costume(p, id):
		_s(p, id, WEAR, 0 if wearing(p, id) else 1)


# ── 효과 ──


static func passive(p, id: String, second := false) -> float:   # 패시브 강화·전용 무기 등급 포함
	var r: int = info(id)["rarity"]
	var base: float = (POWER_BASE if int(info(id)["passive2_type" if second else "passive_type"]) in [ATK, HP, HEAL, BOSS] else PASSIVE_BASE)[r]
	if int(info(id)["passive2_type" if second else "passive_type"]) == 3:   # 방치 시간은 레벨로 불어나면 수천 시간이 되어 별로만
		return base * (1.0 + STAR_STEP * star(p, id))
	return base * grown(p, id)


static func grown(p, id: String) -> float:   # 키운 만큼 패시브에 곱하는 값
	return (1.0 + GROW_R[info(id)["rarity"]] * STAR_STEP * star(p, id)) * pow(LV_X, lv(p, id)) \
		* gear_x(p, id, 0) * (COSTUME_MULT if has_costume(p, id) else 1.0)


static func gain(p, id: String, key: String) -> float:   # 한 단계 올리면 패시브가 지금보다 몇 배로 커지는지 (화면 표시용)
	var i: int = STAR if key == "star" else LV
	var ts: Array = [int(info(id)["passive_type"])]
	if int(info(id)["passive2_type"]) in [ATK, HP, HEAL, BOSS] and not ts.has(int(info(id)["passive2_type"])):
		ts.append(int(info(id)["passive2_type"]))
	var ids: Array = party(p) if party(p).has(id) else [id]
	var val := func() -> float: return ts.reduce(func(m, t): return m * (1.0 + passive_sum(p, ids, t, party(p).has(id))), 1.0) - 1.0
	var old := _g(p, id, i)
	var a: float = val.call()
	_s(p, id, i, old + 1)
	var b: float = val.call()
	_s(p, id, i, old)
	return (1.0 + b) / (1.0 + a) - 1.0


static func second_open(p, id: String) -> bool:
	return star(p, id) >= SECOND_STAR


static func second_rate(p, id: String) -> float:   # 두 번째 패시브는 첫 번째의 절반, 별 6부터 0.7, 별 12부터 같음
	return 1.0 if star(p, id) >= SECOND_MAX_STAR else 0.7 if star(p, id) >= SECOND_UP_STAR else 0.5


static func trait_i(id: String, i: int, none = 1.0):
	return TRAITS[info(id)["trait"]][i] if info(id)["trait"] != "" else none


static func trait_lv(p, id: String) -> int:
	return TRAIT_TIER.filter(func(t): return gear_tier(p, id, 0) >= t).size() if info(id)["trait"] != "" else 0


static func trait_v(p, id: String) -> float:   # 전용 무기로 커지는 값
	return trait_i(id, 5)[trait_lv(p, id)]


static func trait_base(p, id: String) -> float:   # 평소 세기
	return trait_v(p, id) if info(id)["trait"] == "burst" else trait_i(id, 1)


static func trait_mult(p, id: String) -> float:   # 조건이 맞으면 더 곱하는 값
	return trait_v(p, id) if info(id)["trait"] == "link" else trait_i(id, 2)


static func trait_name(p, id: String) -> String:
	return trait_i(id, 0) + (" +%d" % trait_lv(p, id) if trait_lv(p, id) > 0 else "")


static func trait_text(p, id: String) -> String:
	var t: String = trait_i(id, 4, "")
	return t % (str(trait_v(p, id)).trim_suffix(".0") if t.contains("%s") else int(trait_v(p, id))) if t != "" else ""


static func trait_x(p, id: String) -> float:   # 켜진 스킬에 지금 곱하는 값
	var on := false
	match info(id)["trait"]:
		"open": on = p.is_boss() and (p.boss_g != p.g or p.boss_t < trait_v(p, id))
		"end": on = p.is_boss() and p.boss_g == p.g and p.boss_dmg > 1.0 - trait_v(p, id) / 100.0
		"link": on = p.comp_buffs.any(func(b): return b[4] != id)
	return trait_mult(p, id) if on else 1.0


static func skill_value(p, id: String) -> float:
	var r: int = info(id)["rarity"]
	return Codex.eff(p, 7) * PASSIVE_BASE[r] * ROLE_SKILL[info(id)["role"]][1] * (1.0 + GROW_R[r] * STAR_STEP * star(p, id)) * pow(LV_SK_X, lv(p, id)) \
		* gear_x(p, id, 1) * (POWER_STAR_X if star(p, id) >= POWER_STAR else 1.0)


static func skill_dur(p, id: String) -> float:
	return Codex.eff(p, 29) * ROLE_SKILL[info(id)["role"]][0] * (0.5 if info(id)["trait"] == "burst" else 1.0) * (DUR_STAR_X if star(p, id) >= DUR_STAR else 1.0)


static func skill_cd(p, id: String) -> float:   # 파티의 "스킬 쿨타임" 패시브는 합쳐서 최대 절반까지
	var v := passive_sum(p, party(p), CDR)
	return (40.0 - 3.0 * info(id)["rarity"]) * (SET_CD if has_set(p, id) else 1.0) * (CD_STAR_X if star(p, id) >= CD_STAR else 1.0) * (1.0 - 0.5 * v / (1.0 + v)) * Codex.eff(p, 10)


static func row_x(i: int, t: int) -> float:   # i번째 자리에서 그 패시브에 곱하는 값
	return ROW_X if t in ([HP, HEAL] if i < FRONT else [ATK, BOSS]) else 1.0


static func row_fit(id: String, i: int) -> bool:   # 첫 패시브가 그 줄에서 커지는지
	return row_x(i, info(id)["passive_type"]) > 1.0


static func passive_sum(p, ids: Array, t: int, rows := false) -> float:   # rows: ids 를 선 순서로 보고 줄 효과를 셈
	var v := 0.0
	for i in range(ids.size()):
		var id: String = ids[i]
		var c := info(id)
		var x := row_x(i, t) if rows else 1.0
		if c["passive_type"] == t:
			v += x * passive(p, id)
		if c["passive2_type"] == t and second_open(p, id):
			v += x * second_rate(p, id) * passive(p, id, true)
	return v


static func party(p) -> Array:
	return p.comp_party.filter(func(id): return owned(p, id))


static func toggle(p, id: String) -> bool:
	if party(p).has(id):
		if party(p).size() == 1:   # 싸울 한 명은 남김
			return false
		p.comp_party.erase(id)
	elif owned(p, id) and party(p).size() < slots(p):
		p.comp_party = party(p)
		p.comp_party.append(id)
	else:
		return false
	p._cp = -1.0
	return true


const GOLD_W := 0.01   # 자동 편성에서 골드의 무게. 후반에는 골드가 10배여도 전투력이 1% 남짓만 오름 (잰 값 0.002~0.09제곱)


static func team_value(p, ids: Array) -> float:   # 자동 편성 기준: 실제 계산 그대로 (보스를 넘는 힘 위주, 골드는 조금). ids 는 선 순서
	return _value(ids.map(func(id): return _vec(p, id)))


static func _vec(p, id: String) -> Array:   # [공격력, 보스 피해, 체력, 회복력, 골드, 스킬 전투력·보스 피해·골드(켜져 있는 시간만큼), 역할]
	var v: Array = [ATK, BOSS, HP, HEAL, GOLD].map(func(t): return passive_sum(p, [id], t))
	var sk := [0.0, 0.0, 0.0]
	sk[int(info(id)["skill_type"])] = skill_value(p, id) * trait_i(id, 3) * (1.0 + 0.1 * trait_lv(p, id)) * skill_dur(p, id) / (40.0 - 3.0 * info(id)["rarity"])
	return v + sk + [1 << role_i(id)]


static func _value(vs: Array) -> float:
	var a := 1.0
	var b := 1.0
	var h := 1.0
	var e := 1.0
	var g := 1.0
	var s0 := 1.0
	var s1 := 1.0
	var s2 := 1.0
	var bits := 0
	for i in range(vs.size()):
		var v: Array = vs[i]
		var fx: float = ROW_X if i < FRONT else 1.0
		var bx: float = 1.0 if i < FRONT else ROW_X
		a += v[0] * bx
		b += v[1] * bx
		h += v[2] * fx
		e += v[3] * fx
		g += v[4]
		s0 += v[5]
		s1 += v[6]
		s2 += v[7]
		bits |= v[8]
	var n := (bits & 1) + (bits >> 1 & 1) + (bits >> 2 & 1) + (bits >> 3 & 1)
	return a * b * h * e * s0 * s1 * pow(g * s2, GOLD_W) * (1.0 + SYNERGY.get(n, 0.0))


static func put(ids: Array, i: int, id: String) -> Array:   # i번째에 id 를 세움. 이미 편성한 영웅이면 자리를 맞바꿈
	var out := ids.duplicate()
	if out.has(id):
		out[out.find(id)] = out[i]
	out[i] = id
	return out


static func swap_gain(p, i: int, id: String) -> float:   # 편성 i번째에 id 를 세우면 달라지는 비율
	return team_value(p, put(party(p), i, id)) / team_value(p, party(p)) - 1.0


static func moved_gain(p, i: int, id: String) -> float:   # 물러나는 영웅을 초기화한 재료로 id 를 키우면 달라지는 비율
	var old: String = party(p)[i]
	var r := role_i(id)
	var mat: float = p.mats[MAT] + range(lv(p, old)).reduce(func(a, k): return a + cost_at(old, k), 0.0)
	var book: float = p.books[r] + (range(lv(p, old)).reduce(func(a, k): return a + book_cost(old, k), 0.0) if role_i(old) == r else 0.0)
	var n := lv(p, id)
	while n < lv_cap(p, id) and mat >= cost_at(id, n) and book >= book_cost(id, n):
		mat -= cost_at(id, n)
		book -= book_cost(id, n)
		n += 1
	var was := team_value(p, party(p))
	var real: int = lv(p, id)
	var cp_was: float = p._cp
	_s(p, id, LV, n)
	var now := team_value(p, put(party(p), i, id))
	_s(p, id, LV, real)
	p._cp = cp_was
	return now / was - 1.0


static func join_star(p, id: String) -> int:   # 끝까지 키웠을 때 지금 편성을 이기는 첫 별 (없으면 0)
	var was := [star(p, id), lv(p, id), p._cp]
	var out := 0
	for n in range(was[0], POWER_STAR + 1):
		_s(p, id, STAR, n)
		_s(p, id, LV, lv_cap(p, id))
		if range(party(p).size()).any(func(i): return swap_gain(p, i, id) > 0.0):
			out = n
			break
	_s(p, id, STAR, was[0])
	_s(p, id, LV, was[1])
	p._cp = was[2]
	return out


static func rising(p) -> String:   # 편성 밖에서, 재료를 옮겨 키우면 10% 넘게 세지는 영웅 (없으면 "")
	var pt := party(p)
	var best := ""
	var top := 0.1
	for id in best_team(p, true) if pt.size() >= slots(p) else []:
		if not pt.has(id):
			var x: float = range(pt.size()).map(func(i): return moved_gain(p, i, id)).max()
			if x > top:
				top = x
				best = id
	return best


static func best_team(p, equal := false) -> Array:   # 역할마다 센 영웅 3명씩 추려 모든 조합을 비교 (최대 792가지). equal: 모두 지금 편성만큼 키웠다고 치고 비교 (측정 봇이 누구로 갈아탈지 정할 때)
	_ensure()
	var real: Dictionary = p.comp
	if equal:
		var top: int = party(p).map(func(id): return lv(p, id)).max()
		p.comp = real.duplicate(true)
		for id in real:
			_s(p, id, LV, maxi(lv(p, id), mini(top, lv_cap(p, id))))
	var pool: Array = []
	for r in ROLES:
		var c: Array = all.filter(func(x): return x["role"] == r and owned(p, x["id"])).map(func(x): return x["id"])
		var w := {}   # 전투 패시브 합 x 스킬 (고르는 점수와 같은 뜻, 혼자 세운 점수는 두 종류를 가진 쪽이 부풀려짐)
		for id in c:
			w[id] = [ATK, HP, HEAL, BOSS].reduce(func(m, t): return m + passive_sum(p, [id], t), 0.01) * (1.0 + skill_value(p, id))
		c.sort_custom(func(a, b): return w[a] > w[b])
		pool.append_array(c.slice(0, 3))
	var n := mini(slots(p), p.comp.keys().filter(func(x): return owned(p, x)).size())
	if pool.size() < n:   # 한 역할만 많이 가진 초반
		pool.append_array(all.map(func(x): return x["id"]).filter(func(x): return owned(p, x) and not pool.has(x)).slice(-(n - pool.size())))
	var vec := {}
	var guard := {}   # 체력·회복력 몫이 큰 영웅부터: 조합의 앞 두 명이 앞줄
	for id in pool:
		var v := _vec(p, id)
		vec[id] = v
		guard[id] = (v[2] + v[3]) / (v[0] + v[1] + v[2] + v[3] + 0.001)
	pool.sort_custom(func(x, y): return guard[x] > guard[y])
	var best: Array = []
	var top_v := 0.0
	var at := range(n)
	while n > 0:   # n명 조합을 차례로
		var v := _value(at.map(func(i): return vec[pool[i]]))
		if v > top_v:
			top_v = v
			best = at.map(func(i): return pool[i])
		var k := n - 1
		while k >= 0 and at[k] == pool.size() - n + k:
			k -= 1
		if k < 0:
			break
		at[k] += 1
		for q in range(k + 1, n):
			at[q] = at[q - 1] + 1
	for i in range(mini(FRONT, n)):   # 고른 뒤에는 줄을 바꿔 보며 더 센 쪽으로
		for q in range(FRONT, n):
			var alt := put(best, i, best[q])
			if _value(alt.map(func(x): return vec[x])) > _value(best.map(func(x): return vec[x])):
				best = alt
	var line := best.slice(0, FRONT)
	line.sort_custom(func(a, b): return role_i(a) < role_i(b))   # 맨 앞은 탱커부터
	p.comp = real
	return line + best.slice(FRONT)


static func _fill(p, ids: Array) -> Array:   # 빈 칸을 하나씩 가장 세지는 영웅으로
	var out := ids.duplicate()
	while out.size() < slots(p):
		var left: Array = p.comp.keys().filter(func(x): return owned(p, x) and not out.has(x))
		if left.is_empty():
			break
		var val := {}
		for id in left:
			val[id] = team_value(p, out + [id])
		out.append(left.reduce(func(a, b): return b if val[b] > val[a] else a))
	return out


static func auto_better(p, x := 1.01) -> bool:   # [자동 편성]을 누르면 영웅 전투력이 x배 넘게 되는지
	var best := best_team(p)
	return team_value(p, best) > team_value(p, party(p)) * x or best.size() > party(p).size()   # 빈자리가 채워지면 늘 이득


static func auto_shows(p) -> bool:   # [자동 편성]을 눌러도 화면의 전투력이 떨어지지 않는지 (고르는 기준에는 보스 피해와 스킬도 들어 있음). 보스에 막혔으면 보스를 넘는 힘이 먼저
	if p.blocked:
		return true
	var mine: Array = p.comp_party
	var was := cp_mult(p)
	p.comp_party = best_team(p)
	var now := cp_mult(p)
	p.comp_party = mine
	return now >= was


static func fill(p) -> void:   # 새로 열린 칸만 채움
	p.comp_party = _fill(p, party(p))
	p._cp = -1.0


static func auto_form(p) -> void:
	p.comp_party = best_team(p)
	p._cp = -1.0


static func _roles(ids: Array) -> int:
	var r := {}
	for id in ids:
		r[info(id)["role"]] = true
	return r.size()


static func synergy(ids: Array) -> float:
	return SYNERGY.get(_roles(ids), 0.0)


static var sim_off := false   # 밸런스 원인 분리 실험용 (tests/alpha_playthrough.gd "nocomp") — 게임에서는 늘 false


static func _off(p) -> bool:   # 치트(봇) 경로·홀로 시련은 영웅 효과 없음
	return p.batch_cheat or sim_off


static func passive_mult(p, t: int) -> float:
	if _off(p):
		return 1.0
	return 1.0 + passive_sum(p, party(p), t, true)


static func cp_mult(p) -> float:
	if _off(p):
		return 1.0
	return passive_mult(p, ATK) * passive_mult(p, HP) * passive_mult(p, HEAL) * own_mult(p) * bond_mult(p) * (1.0 + synergy(party(p)))


# 인연: 정해진 세 명을 모두 모으면 켜고, 셋의 별이 함께 오를 때마다 한 단계. 모두 한 곳 이상에 들어 있음. p.bonds[이름] = 켠 단계
const BOND_STEP := 0.005   # 한 단계 = 0.5% x 세 명의 등급 순서(N 1 ~ EX 6) 합
const BONDS := [
	["시골 친구들", ["c01", "c02", "c03"]],
	["첫 모험", ["c20", "c01", "c12"]],
	["든든한 어깨", ["c05", "c11", "c16"]],
	["장터 사람들", ["c14", "c15", "c28"]],
	["불꽃의 맹세", ["c12", "c25", "c31"]],
	["유랑 악단", ["c17", "c22", "c38"]],
	["성기사단", ["c21", "c26", "c33"]],
	["치유의 손길", ["c24", "c27", "c36"]],
	["설원의 추적자", ["c13", "c37", "c42"]],
	["운명의 내기", ["c04", "c35", "c53"]],
	["별을 읽는 자들", ["c32", "c34", "c51"]],
	["폭풍 전야", ["c23", "c41", "c43"]],
	["세계수의 숲", ["c13", "c45", "c47"]],
	["최후의 성벽", ["c05", "c46", "c54"]],
	["빛의 신전", ["c44", "c52", "c55"]],
]


static func bond_can(p, i: int) -> int:   # 지금 켤 수 있는 단계 (못 모았으면 0)
	var lo := 1 << 30
	for id in BONDS[i][1]:
		if not owned(p, id):
			return 0
		lo = mini(lo, star(p, id))
	return lo + 1


static func bond_lv(p, i: int) -> int:
	return int(p.bonds.get(BONDS[i][0], 0))


static func bond_pct(i: int, n: int) -> float:
	return BOND_STEP * n * BONDS[i][1].reduce(func(a, id): return a + int(info(id)["rarity"]) + 1, 0)


static func bond_ready(p, i: int) -> bool:
	return bond_can(p, i) > bond_lv(p, i)


static func bond_all(p) -> Array:   # 켤 수 있는 것을 모두 켬. 반환 = 오른 인연 번호
	_ensure()
	var up_: Array = range(BONDS.size()).filter(func(i): return bond_ready(p, i))
	for i in up_:
		p.bonds[BONDS[i][0]] = bond_can(p, i)
	p._cp = -1.0
	return up_


static func bond_mult(p) -> float:
	var v := 1.0
	for i in range(BONDS.size()):
		v += bond_pct(i, bond_lv(p, i))
	return v


static func own_pct(p, id: String) -> float:   # 그 영웅 한 명의 보유 효과
	return OWN_PCT * (info(id)["rarity"] + 1) * (1.0 + 0.1 * star(p, id))


static func own_mult(p) -> float:   # 보유 효과
	var v := 0.0
	for id in p.comp:
		if owned(p, id):
			v += own_pct(p, id)
	return 1.0 + v


# ── 스킬 자동 발동 (저장 안 함: p.comp_cd 남은 쿨타임, p.comp_buffs [[종류, 배율, 남은 초, 이름]]) ──
static func tick(p, dt: float) -> void:
	if _off(p):
		return
	for b in p.comp_buffs:
		b[2] -= dt
	p.comp_buffs = p.comp_buffs.filter(func(b): return b[2] > 0.0)
	var pt := party(p)
	p.comp_gap = maxf(p.comp_gap - dt, -dt)
	for id in pt:
		p.comp_cd[id] = maxf(0.0, float(p.comp_cd.get(id, 3.0)) - dt)
		if p.skill_auto and p.comp_gap <= 0.0 and cast(p, id):   # 한꺼번에 터지고 조용해지지 않게 차례로
			p.comp_gap += skill_cd(p, id) / pt.size()


static func cast(p, id: String) -> bool:   # 영웅 스킬 발동 (손으로·AUTO 공통)
	if _off(p) or not party(p).has(id) or float(p.comp_cd.get(id, 3.0)) > 0.0:
		return false
	var c := info(id)
	p.comp_cd[id] = skill_cd(p, id)
	p.comp_buffs = p.comp_buffs.filter(func(b): return b[4] != id)   # 다시 쓰면 겹치지 않고 새로 고침
	if c["role"] == "힐러":   # 힐러 스킬은 다른 영웅의 쿨타임을 줄임
		for o in party(p):
			if o != id:
				p.comp_cd[o] = maxf(0.0, float(p.comp_cd.get(o, 3.0)) - HEAL_CD_CUT)
	var x := trait_base(p, id)
	var hit := ""   # 특성이 터졌으면 스킬 이름 옆에 보일 글
	if c["trait"] == "luck" and p._rng.randf() < trait_v(p, id) / 100.0:
		x *= trait_i(id, 2)
		hit = "  x%d" % trait_i(id, 2)
	if c["trait"] == "time" and p.is_boss() and p.boss_plus < trait_v(p, id):
		p.boss_plus += 1.0
		hit = "  +1초"
	p.comp_buffs.append([c["skill_type"], 1.0 + skill_value(p, id) * x, skill_dur(p, id), "%s · %s" % [c["name"], c["skill"]], id])   # 5번째 = 누가 쓴 버프인지 (버튼 "발동" 표시용)
	if trait_x(p, id) > 1.0:
		hit = "  x" + str(trait_mult(p, id)).trim_suffix(".0")
	p.comp_casts.append([id, hit])
	return true


static func active_left(p, id: String) -> float:   # 그 영웅 스킬 버프 남은 초 (0 = 꺼짐)
	var t := 0.0
	for b in p.comp_buffs:
		if b.size() > 4 and b[4] == id:
			t = maxf(t, b[2])
	return t


static func skill_mult(p, t: int) -> float:   # 영웅끼리는 더함: 다섯이 함께 써도 높은 등급만 끝없이 곱해지지 않게
	var m := 1.0
	for b in p.comp_buffs:
		if b[0] == t:
			m += (b[1] - 1.0) * trait_x(p, b[4])
	return m


# ponytail: 상황에 따라 달라지는 특성과 힐러의 쿨타임 감소는 빼고 셈
static func skill_avg(p, t: int) -> float:   # 켜져 있는 시간으로 고르게 편 스킬 배율 (한꺼번에 받는 골드가 누른 순간에 따라 달라지지 않게)
	var m := 1.0
	if not _off(p):
		for id in party(p):
			if info(id)["skill_type"] == t:
				m += skill_value(p, id) * trait_base(p, id) * minf(skill_dur(p, id) / skill_cd(p, id), 1.0)
	return m


# ── 소환 → 영웅 (Codex.sync 와 같은 방식, codex_conv[2] 공용) ──
static var last_gear := []   # 마지막 sync 에서 얻은 전용 장비 [[영웅, 0 무기/1 장신구, 개수]]
static var last_gain := {}   # 마지막 sync 에서 영웅별로 뽑은 횟수 (소환 결과 창용)
static var last_full := {}   # 그 가운데 완성된 영웅으로 나온 횟수
static var last_shard := {}   # 얻은 조각 (완성된 영웅이 겹치면 그 몫까지)


static func sync(p) -> Array:
	_ensure()
	last_gain = {}
	last_gear = []
	last_full = {}
	last_shard = {}
	var fresh: Array = []
	for k in range(Formulas.GRADE_COUNT):
		var d: int = int(p.holdings[SYS][k]) - int(p.codex_conv[SYS][k])
		if d <= 0:
			continue
		p.codex_conv[SYS][k] = int(p.holdings[SYS][k])
		var r := Codex.rarity_of_grade(k)
		var pool: Array = all.filter(func(c): return c["rarity"] == r)
		if pool.is_empty():
			continue
		var sure := mini(int(p.comp_sure.get(r, 0)), d)   # 확정으로 나온 완성된 영웅
		p.comp_sure[r] = int(p.comp_sure.get(r, 0)) - sure
		var full := sure + PullSampler.binomial(p._rng, d - sure, 1.0 / UNLOCK[r])
		var fa := _spread(p, pool, full, wished(p, r))
		var sa := _spread(p, pool, d - full, wished(p, r))
		for c in pool:
			var id: String = c["id"]
			var f := int(fa.get(id, 0))
			var n := int(sa.get(id, 0))
			if f + n == 0:
				continue
			last_gain[id] = int(last_gain.get(id, 0)) + f + n
			last_full[id] = int(last_full.get(id, 0)) + f
			last_shard[id] = int(last_shard.get(id, 0)) + n * PULL_SHARDS + f * UNLOCK[r]
			if _add(p, id, f, n * PULL_SHARDS):
				fresh.append(id)
	p.comp_sure.clear()
	for id in fresh:   # 새 SSR 이상 영웅
		if info(id)["rarity"] >= 3:
			Packages.trigger(p, "lim_hero", id)
	if not fresh.is_empty():
		p._cp = -1.0
		if party(p).size() < slots(p):   # 빈 칸이 있으면 바로 편성 (처음 뽑은 영웅이 곧바로 싸움). 세워 둔 자리는 그대로
			fill(p)
	return fresh


const WISH_MIN := 2      # 찜은 SR 부터, 영웅과 장비와 유물에서 등급마다 하나
const WISH_SYS := [SYS, 0, 4]
const WISH_RATE := 0.4   # 그 등급이 나올 때 찜한 것일 확률. 나머지는 모두 같은 확률
# 상태 p.wish_hero = 찜한 영웅과 유물들


static func wished(p, r: int, sys := SYS) -> String:   # 그 등급에서 찜한 영웅이나 유물 (없으면 "")
	for id in p.wish_hero:
		var it := Codex.item(id)   # 영웅은 도감 표에 없어서 비어 있음
		if it.get("system", SYS) == sys and int((info(id) if it.is_empty() else it)["rarity"]) == r:
			return id
	return ""


static func goal(p) -> String:   # 다음에 노릴 영웅: 찜한 영웅 가운데 못 얻은 높은 등급부터, 없으면 해방에 가장 가까운 영웅
	var out := ""
	for r in range(Codex.rarities.size() - 1, WISH_MIN - 1, -1):
		var id := wished(p, r)
		if id != "" and Codex.rarity_open(p, r):
			if not owned(p, id):
				return id
			if out == "":
				out = id
	if out != "":
		return out
	var near := 0.3
	for c in all:
		var x := float(shards(p, c["id"])) / unlock(c["id"])
		if not owned(p, c["id"]) and x >= near:
			near = x
			out = c["id"]
	return out


static func wish_toggle(p, id: String) -> void:
	var it := Codex.item(id)
	var r := int((info(id) if it.is_empty() else it)["rarity"])
	var was := wished(p, r, it.get("system", SYS))
	p.wish_hero.erase(was)
	if was != id and r >= WISH_MIN:
		p.wish_hero.append(id)


static func _spread(p, pool: Array, d: int, want := "") -> Dictionary:   # d 장을 그 등급에 무작위로. want: 찜한 것
	var add := {}
	var w := PullSampler.binomial(p._rng, d, WISH_RATE) if want != "" else 0
	d -= w
	if want != "":
		pool = pool.filter(func(c): return c["id"] != want)
	if d > 200:   # ponytail: 대량은 고르게 나누고 나머지만 무작위
		for c in pool:
			add[c["id"]] = d / pool.size()
		d %= pool.size()
	for _i in range(d):
		var id: String = pool[p._rng.randi() % pool.size()]["id"]
		add[id] = int(add.get(id, 0)) + 1
	if w > 0:
		add[want] = int(add.get(want, 0)) + w
	return add


static func give_hero(p) -> void:   # 기본 지급
	p.comp[HERO] = [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	p.comp_shard.erase(HERO)
	if party(p).size() < slots(p):
		p.comp_party = party(p) + [HERO]


static func _add(p, id: String, full: int, n: int) -> bool:   # 완성된 영웅 full 명과 조각 n 개. 새로 합류하면 true
	var got := n + full * unlock(id)
	if owned(p, id):
		p.comp[id][N] = int(p.comp[id][N]) + got
		_drop_gear(p, id, full + n / PULL_SHARDS)
		return false
	var had := int(p.comp_shard.get(id, 0))
	if had + got < unlock(id):
		p.comp_shard[id] = had + got
		return false
	p.comp_shard.erase(id)
	p.comp[id] = [1 + had + got - unlock(id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	_drop_gear(p, id, full + (had + n) / PULL_SHARDS)   # 합류하기 전에 뽑은 몫의 전용 장비도 함께
	return true


static func grant(p, id: String, n: int) -> void:   # 정해진 영웅을 줌 (신규 영웅 패키지)
	sync(p)   # 밀린 장수를 먼저 나눠 줌
	var k := int(Codex.rarities[info(id)["rarity"]]["min_grade"])
	p.holdings[SYS][k] += n
	p.codex_conv[SYS][k] = int(p.codex_conv[SYS][k]) + n
	_add(p, id, n, 0)
	p._cp = -1.0
	if party(p).size() < slots(p):
		fill(p)


static func _drop_gear(p, id: String, copies_: int) -> void:   # 뽑은 영웅의 전용 무기·장신구가 등급별 확률로 함께 나옴
	var want: float = copies_ * GEAR_RATE[info(id)["rarity"]]
	var n := int(want) + (1 if p._rng.randf() < want - int(want) else 0)
	var w: int = n / 2 + (p._rng.randi() % 2 if n % 2 == 1 else 0)
	for part in [[0, w], [1, n - w]]:
		if part[1] > 0:
			_s(p, id, WN if part[0] == 0 else AN, gear_n(p, id, part[0]) + part[1])
			last_gear.append([id, part[0], part[1]])


# ── 그림 ──
static var _art_ok := {}


static func _art(p, id: String, pre: String) -> String:
	var a := "res://assets/art/%s%s%s.png" % [pre, "hero" if id == HERO else "comp_" + id, "_cos" if wearing(p, id) else ""]
	if not _art_ok.has(a):
		_art_ok[a] = a if ResourceLoader.exists(a) else ""
	return _art_ok[a]


static func face(p, id: String) -> String:   # 초상화
	var a := _art(p, id, "face_")
	return a if a != "" else sprite(p, id)


static func illust(p, id: String) -> String:
	if _art(p, id, "") != "":
		return _art(p, id, "")
	return "res://assets/comp/%s%s.png" % [id, "_cos" if wearing(p, id) else ""]


static func sprite(p, id: String) -> String:
	if _art(p, id, "") != "":
		return _art(p, id, "")
	return "res://assets/comp/%s%s_px.png" % [id, "_cos" if wearing(p, id) else ""]


const _SHAPE := {"bow": "e14", "staff": "e23", "lance": "e21", "hammer": "e24", "dagger": "e43"}


static func gear_icon(id: String, slot: int) -> String:   # 전용 장비 그림 (없으면 비슷한 무기·반지)
	var a := "res://assets/art/%s_%s.png" % ["gw" if slot == 0 else "ga", id]
	return a if ResourceLoader.exists(a) else "res://assets/art/%s.png" % (_SHAPE.get(info(id)["weapon_shape"], "e11") if slot == 0 else "r11")


static func color(id: String) -> Color:
	return Codex.rarities[info(id)["rarity"]]["color"]


static func rarity_name(id: String) -> String:
	return Codex.rarities[info(id)["rarity"]]["name"]


static func role_name(id: String) -> String:
	return info(id)["role"]


static func passive_text(p, id: String, second := false) -> String:
	var c := info(id)
	var ty: int = c["passive2_type"] if second else c["passive_type"]
	return "%s %s" % [PASSIVE_NAMES[ty], passive_num(ty, passive(p, id, second) * (second_rate(p, id) if second else 1.0))]


static func passive_num(ty: int, v: float) -> String:
	return "-%.1f%%" % (50.0 * v / (1.0 + v)) if ty == CDR else "+%.1f%%" % (v * 100.0) if v < 1.0 else "+" + NumFmt.pct(v * 100.0)


static func skill_gain(p, id: String) -> String:   # "보스 피해 +11%"
	return "%s +%s" % [SKILL_NAMES[info(id)["skill_type"]], NumFmt.pct(skill_value(p, id) * trait_base(p, id) * 100.0)]


static func skill_text(p, id: String, with_dur := true) -> String:
	var c := info(id)
	return "%s%s%s" % [skill_gain(p, id), "  %d초" % roundi(skill_dur(p, id)) if with_dur else "", "  · 영웅 쿨타임 -%d초" % int(HEAL_CD_CUT) if c["role"] == "힐러" else ""]


static func describe(p, id: String) -> String:   # 마우스 올림 설명은 짧게 (자세한 값은 영웅 창)
	var c := info(id)
	return "%s  [%s · %s]\n%s\n%s: %s" % [c["name"], rarity_name(id), c["role"], passive_text(p, id), c["skill"], skill_text(p, id)]
