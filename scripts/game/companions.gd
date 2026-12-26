# Added: 동료 — 핵심 뽑기 콘텐츠 (사용자 설계 2026-12-20, D:\agent\CheatHero_동료_뽑기_설계.md)
# 동료마다 이름·직업·일러스트·액티브 스킬·패시브·별 강화(중복 조각)·레벨(골드)·전용 무기·전용 장신구·코스튬.
# 데이터: data/companions.csv (등급은 codex_rarity.csv 공용). 동료를 추가하려면 CSV 한 줄 + tools/gen_comp_illust.py 실행.
# 획득: 동료 소환 — 늘어난 holdings[2] 를 sync() 가 같은 등급 묶음(Codex.rarity_of_grade)의 동료로 바꿈.
# 효과: 편성(3칸)한 동료의 패시브 + 쿨타임마다 자동 발동하는 스킬 버프. 보유 동료 수만큼 도감 보너스.
class_name Companions
extends RefCounted

const SYS := 2
const SLOTS := 3
const SKILL_NAMES := ["전투력", "보스 피해", "골드 획득"]
# Removed: const PASSIVE_NAMES := ["전투력", "골드 획득", "보스 피해", "오프라인 시간"]
# Modified: C-25 역할군 — 같은 종류끼리는 더하고, 공격력·체력·회복력·보스 피해는 서로 곱함 → 탱·딜·힐을 섞을수록 강함
# Removed: const PASSIVE_NAMES := ["공격력", "골드 획득", "보스 피해", "오프라인 시간", "스킬 쿨타임", "체력", "회복력"]
const PASSIVE_NAMES := ["공격력", "골드 획득", "보스 피해", "방치 시간", "스킬 쿨타임", "체력", "회복력"]   # Modified: C-309 — 방치 보상 창과 같은 말로
enum { ATK, GOLD, BOSS, OFFLINE, CDR, HP, HEAL }
const ROLES := ["탱커", "딜러", "힐러", "지원"]
const ROLE_SKILL := {"탱커": [16.0, 0.6], "딜러": [8.0, 1.0], "힐러": [8.0, 0.6], "지원": [12.0, 0.7]}   # [스킬 지속 초, 스킬 세기]
const HEAL_CD_CUT := 5.0       # 힐러 스킬: 다른 동료의 남은 쿨타임 -5초
const SECOND_STAR := 3         # 두 번째 패시브가 열리는 별
const SECOND_RATE := 0.5       # 두 번째 패시브 = 첫 번째의 절반
const SK_STEP := 0.01          # 스킬 강화 1단계당 +1% x 등급 효율  (강화 폭이 크면 한 회차에 너무 멀리 가서 환생이 끊김 — 측정으로 정함)
const PAS_STEP := 0.01         # 패시브 강화 1단계당 +1% x 등급 효율
const GEAR_RATE := [0.0, 0.0, 0.0, 0.3, 0.6, 1.0]   # 등급별: 그 동료를 1장 뽑을 때 전용 장비가 함께 나올 확률
const TIER_STEP := 0.05        # 전용 장비 1등급당 효과 +5%
const TIER_LV := 10            # 전용 장비 1등급당 강화 한도 +10
const SET_CD := 0.8            # 무기·장신구를 둘 다 가지면 쿨타임 x0.8
const MAT := {"skill": 1, "pas": 2, "w": 0, "a": 4}   # 강화 재료 (Enhance.MAT_NAMES: 비전서·영혼석·단조석·보석)
# Removed: const PASSIVE_BASE := [0.03, 0.06, 0.12, 0.25, 0.5, 1.0]   # 등급별 (N → EX)
const PASSIVE_BASE := [0.02, 0.04, 0.08, 0.18, 0.4, 0.9]   # Modified: C-25 — 등급별 (N → EX), 한 등급마다 2배 이상 (사용자 요청: 높은 등급의 기본값·강화 효율을 훨씬 높게)
const POWER_BASE := [0.1, 0.2, 0.5, 1.2, 3.0, 8.0]          # Added: P-2 — 전투 패시브(공격력·체력·회복력·보스 피해)의 기본값. 골드·방치 시간·쿨타임과 스킬은 PASSIVE_BASE 그대로
const GROW_R := [1.0, 1.25, 1.6, 2.0, 2.5, 3.0]            # Added: C-25 — 등급별 강화 효율: 별·레벨·스킬·패시브 1단계 효과에 곱함
const GEAR_MIN := 3            # Added: C-25 — 전용 장비는 SSR 부터 (사용자 요청)
const STAR_STEP := 0.2         # 별 1개당 +20% x 등급 효율 (Modified: C-25, 예전 25%)
const LV_STEP := 0.005         # 레벨 1당 +0.5% x 등급 효율 (Modified: C-25, 예전 3%)
const WEAPON_STEP := 0.03      # 전용 무기 1단계당 패시브 +3% (Modified: C-25, 예전 10%)
const ACC_STEP := 0.03         # 전용 장신구 1단계당 스킬 +3% (Modified: C-25, 예전 15%)
const COSTUME_MULT := 1.1
const COSTUME_GEMS := 1000.0   # x (등급 번호 + 1)
const SKILL_DUR := 8.0
# Removed: const OWN_PCT := 0.005         # 보유 동료 1명당 전투력 +0.5% (도감)
# Removed: const OWN_PCT := 0.003
const OWN_PCT := 0.01         # Modified: C-25 — 보유 효과: 0.3% x (등급+1) x (1 + 0.1 x 별). 편성하지 않은 동료를 뽑고 키워도 강해짐
# Removed: const SYNERGY_PCT := 0.05      # 서로 다른 직업 3명 → +5%
const SYNERGY_PCT := 0.1       # Modified: C-25 — 서로 다른 역할 3명 → +10%
# 상태 p.comp[id] = [얻은 장수, 쓴 조각, 별, 레벨, 전용 무기, 전용 장신구, 코스튬 보유(0/1), 코스튬 착용(0/1)]
# Removed: enum { N, SPENT, STAR, LV, WPN, ACC, COS, WEAR }
enum { N, SPENT, STAR, LV, WPN, ACC, COS, WEAR, SK, PAS, WN, AN }   # Modified: C-25 — 스킬 강화·패시브 강화·얻은 전용 무기 수·장신구 수 (옛 저장은 8칸 → _s 가 늘림)

static var all: Array = []
static var _by_id := {}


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
		c["passive2_type"] = int(c["passive2_type"])   # Added: C-25
		all.append(c)
		_by_id[c["id"]] = c


static func info(id: String) -> Dictionary:
	_ensure()
	return _by_id.get(id, {})


static func _g(p, id: String, i: int) -> int:
	return int(p.comp[id][i]) if p.comp.has(id) and p.comp[id].size() > i else 0   # Modified: C-25 — 옛 저장 대응


static func _s(p, id: String, i: int, v: int) -> void:
	while p.comp[id].size() <= AN:   # Added: C-25 — 옛 저장 대응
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


static func weapon(p, id: String) -> int:
	return _g(p, id, WPN) if has_gear(id) else 0   # Modified: C-25


static func acc(p, id: String) -> int:
	return _g(p, id, ACC) if has_gear(id) else 0   # Modified: C-25


static func shards(p, id: String) -> int:
	return maxi(0, copies(p, id) - 1 - _g(p, id, SPENT))


static func discovered(p) -> int:
	_ensure()
	return all.filter(func(c): return owned(p, c["id"])).size()


# ── 성장 ──
static func star_need(p, id: String) -> int:   # 다음 별에 드는 조각 — 도감과 같은 구간제 곡선 (Codex.shard_need)
	# Removed: return star(p, id) + 1
	return Codex.shard_need(star(p, id), info(id)["rarity"])   # Modified: 구간제


static func star_up(p, id: String) -> bool:
	if not owned(p, id) or shards(p, id) < star_need(p, id):
		return false
	_s(p, id, SPENT, _g(p, id, SPENT) + star_need(p, id))
	_s(p, id, STAR, star(p, id) + 1)
	if info(id)["rarity"] >= 5:   # Added: C-488
		Packages.trigger(p, "lim_hero", id)
	Tutorial.count(p, "grow")   # Added: C-20
	return true


static func lv_cost(p, id: String) -> float:   # 골드 — 지금 스테이지 수입에 맞춤 (Training.income)
	return Training.income(maxi(p.best, 1)) * 15.0 * pow(1.07, lv(p, id))


static func lv_up(p, id: String) -> bool:
	if not owned(p, id) or p.gold < lv_cost(p, id):
		return false
	p.gold -= lv_cost(p, id)
	_s(p, id, LV, lv(p, id) + 1)
	Tutorial.count(p, "grow")   # Added: C-20
	return true


# Removed: static func gear_cost(p, id: String, slot: int) -> float:   # 영혼석 (mats[2]) — slot 0 무기 / 1 장신구
# Removed: 	return 5.0 * (info(id)["rarity"] + 1) * ((weapon(p, id) if slot == 0 else acc(p, id)) + 1)
#
#
# Removed: static func gear_up(p, id: String, slot: int) -> bool:
# Removed: 	if not owned(p, id) or float(p.mats[SYS]) < gear_cost(p, id, slot):
# Removed: 		return false
# Removed: 	p.mats[SYS] = float(p.mats[SYS]) - gear_cost(p, id, slot)
# Removed: 	_s(p, id, WPN if slot == 0 else ACC, (weapon(p, id) if slot == 0 else acc(p, id)) + 1)
# Removed: 	return true


# Added: C-25 — 재료 강화 네 갈래 (skill 스킬 / pas 패시브 / w 전용 무기 / a 전용 장신구)
const _IDX := {"skill": SK, "pas": PAS, "w": WPN, "a": ACC}


static func up_lv(p, id: String, key: String) -> int:
	return _g(p, id, _IDX[key])


static func up_cost(p, id: String, key: String) -> float:
	# Removed: return 5.0 * (info(id)["rarity"] + 1) * (up_lv(p, id, key) + 1)
	return cost_at(id, up_lv(p, id, key))


static func cost_at(id: String, n: int) -> float:   # Added: C-476 — 재료는 초월 단계마다 1.35배로 느는데 비용은 레벨에 비례해, 200일차에 스킬·패시브가 25만 레벨이던 것. 1800 위로는 50레벨마다 1.35배
	return 5.0 * (info(id)["rarity"] + 1) * (n + 1) * pow(1.35, maxi(n - 1800, 0) / 50.0)


static func up_cap(p, id: String, key: String) -> int:   # 전용 장비는 등급만큼, 나머지는 무제한
	return TIER_LV * gear_tier(p, id, 0 if key == "w" else 1) if key in ["w", "a"] else 1 << 30


static func can_up(p, id: String, key: String) -> bool:
	return owned(p, id) and up_lv(p, id, key) < up_cap(p, id, key) and float(p.mats[MAT[key]]) >= up_cost(p, id, key)


static func can_grow(p, id: String, key: String) -> bool:   # Added: C-327 — [모두 강화]와 빨간 점이 함께 쓰는 기준: 재료 절반은 초월 몫으로 남김
	return can_up(p, id, key) and up_cost(p, id, key) <= float(p.mats[MAT[key]]) * 0.5


static func up(p, id: String, key: String) -> bool:
	if not can_up(p, id, key):
		return false
	p.mats[MAT[key]] = float(p.mats[MAT[key]]) - up_cost(p, id, key)
	_s(p, id, _IDX[key], up_lv(p, id, key) + 1)
	Tutorial.count(p, "grow")
	return true


static var _sums := PackedFloat64Array([0.0])   # Added: C-528


static func _cost_sum(n: int) -> float:   # Added: C-528 — 0단계부터 n단계까지 드는 재료 합 (N등급 첫 단계 = 1)
	while _sums.size() <= n:
		var i := _sums.size() - 1
		_sums.append(_sums[i] + (i + 1) * pow(1.35, maxi(i - 1800, 0) / 50.0))   # cost_at 과 같은 식
	return _sums[n]


# Added: C-25 — 계승: from 에 쓴 강화 재료를 to 에 그대로 다시 쓰고(남으면 돌려줌), 레벨은 높은 쪽을 가짐. 새로 뽑은 높은 등급이 처음부터 키워야 해서 못 쓰이던 것 방지
static func inherit(p, from: String, to: String) -> void:
	for key in _IDX:
		var n := up_lv(p, from, key)
		# Removed: var budget: float = 5.0 * (info(from)["rarity"] + 1) * n * (n + 1) / 2.0
		# Removed: var budget: float = range(n).reduce(func(a, i): return a + cost_at(from, i), 0.0)   # Modified: C-476
		# Removed: _s(p, from, _IDX[key], 0)
		# Removed: while up_lv(p, to, key) < up_cap(p, to, key) and budget >= up_cost(p, to, key):
		# Removed: budget -= up_cost(p, to, key)
		# Removed: _s(p, to, _IDX[key], up_lv(p, to, key) + 1)
		# Removed: p.mats[MAT[key]] = float(p.mats[MAT[key]]) + budget
		# Modified: C-528 — 수천 단계를 하나씩 더하고 빼 500일차에는 [교체] 창 하나가 0.2초씩 멈추던 것 → 미리 더해 둔 표로 (결과는 같음)
		var unit := cost_at(to, 0)
		var budget: float = cost_at(from, 0) * _cost_sum(n)
		if not is_finite(budget):   # Added: C-620 — C-476 이전 저장(강화 25만 단계)은 재료 합이 무한대라 10억 번을 헤아리다 게임이 얼던 것 → 레벨처럼 높은 쪽을 넘김
			var o := up_lv(p, to, key)
			_s(p, from, _IDX[key], mini(n, o))
			_s(p, to, _IDX[key], mini(maxi(n, o), up_cap(p, to, key)))
			continue
		_s(p, from, _IDX[key], 0)
		var k0 := up_lv(p, to, key)
		var k := k0
		var top := up_cap(p, to, key)
		var goal: float = (_cost_sum(k0) + budget / unit) * (1.0 + 1e-12)
		while k < top and _cost_sum(k + 1) <= goal:
			k += 1
		_s(p, to, _IDX[key], k)
		p.mats[MAT[key]] = float(p.mats[MAT[key]]) + maxf(0.0, budget - unit * (_cost_sum(k) - _cost_sum(k0)))
	var a := lv(p, from)
	var b := lv(p, to)
	_s(p, from, LV, mini(a, b))
	_s(p, to, LV, maxi(a, b))


static func has_gear(id: String) -> bool:   # 전용 장비를 쓸 수 있는 등급인지
	return int(info(id)["rarity"]) >= GEAR_MIN


static func gear_n(p, id: String, slot: int) -> int:   # 얻은 전용 장비 수 — 소환 전에 강화해 둔 옛 저장은 그만큼 가진 것으로 침
	if not has_gear(id):
		return 0
	var t := ceili((weapon(p, id) if slot == 0 else acc(p, id)) / float(TIER_LV))
	return maxi(_g(p, id, WN if slot == 0 else AN), _tier_sum(id, t))


static func _tier_sum(id: String, t: int) -> int:   # t등급까지 모아야 하는 수: 첫 1개로 1등급, 그 뒤는 k, 2k, 3k… (k = SSR 3 · UR 2 · EX 1)
	return 1 + (6 - int(info(id)["rarity"])) * t * (t - 1) / 2 if t > 0 else 0


static func gear_tier(p, id: String, slot: int) -> int:
	var n := gear_n(p, id, slot)
	return int((sqrt(8.0 * (n - 1) / (6 - int(info(id)["rarity"])) + 1.0) + 1.0) / 2.0 + 1e-9) if n > 0 else 0


static func gear_next(p, id: String, slot: int) -> Array:   # [지금 등급에서 모은 수, 다음 등급까지 필요한 수]
	var t := gear_tier(p, id, slot)
	return [gear_n(p, id, slot) - _tier_sum(id, t), _tier_sum(id, t + 1) - _tier_sum(id, t)]


static func has_set(p, id: String) -> bool:
	return gear_tier(p, id, 0) > 0 and gear_tier(p, id, 1) > 0


# 한 번에 키우기: 모든 동료의 별 → 편성 동료의 레벨(골드의 5% 까지)·재료 강화를 싼 것부터 (재료는 절반까지: 장비 초월과 나눠 씀). 반환 = 강화한 횟수
# Removed: static func grow_all(p) -> int:
static func grow_all(p, part := 0.05) -> int:   # Modified: C-86 — 직접 누르면 골드를 더 씀 (자동은 5% 그대로)
	_ensure()
	var n := 0
	for c in all:
		while star_up(p, c["id"]):
			n += 1
	var pt := party(p)
	var budget: float = p.gold * part   # Modified: C-86
	# Removed: for id in pt:
	# Removed: 	while lv_cost(p, id) <= budget and lv_up(p, id):
	# Removed: 		budget -= lv_cost(p, id) / 1.07
	# Removed: 		n += 1
	while not pt.is_empty():   # Modified: C-565 — 앞 칸 동료가 골드를 다 써 레벨이 236·212·187 로 벌어지던 것 → 싼 동료부터
		var lid: String = pt.reduce(func(a, b): return b if lv_cost(p, b) < lv_cost(p, a) else a)
		var lc := lv_cost(p, lid)
		if lc > budget or not lv_up(p, lid):
			break
		budget -= lc
		n += 1
	for key in _IDX:
		# Removed: var keep: float = float(p.mats[MAT[key]]) * 0.5
		# Removed: while true:
		# Removed: var best := ""
		# Removed: for id in pt:
				# Removed: if can_up(p, id, key) and (best == "" or up_cost(p, id, key) < up_cost(p, best, key)):
		# Removed: if can_grow(p, id, key) and (best == "" or up_cost(p, id, key) < up_cost(p, best, key)):   # Modified: C-327
		# Removed: best = id
			# Removed: if best == "" or float(p.mats[MAT[key]]) - up_cost(p, best, key) < keep or not up(p, best, key):
		# Removed: if best == "" or not up(p, best, key):   # Modified: C-327
		# Removed: break
		# Removed: n += 1
		# Modified: C-528 — 한 단계마다 셋의 비용을 두 번씩 다시 세어, 재료를 많이 모았으면 0.6초 멈추던 것 → 오른 동료 것만 다시 셈 (고르는 순서는 같음)
		var have: float = p.mats[MAT[key]]
		var lvs: Array = pt.map(func(id): return up_lv(p, id, key))
		var caps: Array = pt.map(func(id): return up_cap(p, id, key))
		var costs: Array = pt.map(func(id): return up_cost(p, id, key))
		var done := 0
		while true:
			var best := -1
			for i in range(pt.size()):
				if lvs[i] < caps[i] and costs[i] <= have * 0.5 and (best < 0 or costs[i] < costs[best]):   # can_grow 와 같은 기준
					best = i
			if best < 0:
				break
			have -= costs[best]
			lvs[best] += 1
			costs[best] = cost_at(pt[best], lvs[best])
			done += 1
		if done > 0:
			p.mats[MAT[key]] = have
			for i in range(pt.size()):
				_s(p, pt[i], _IDX[key], lvs[i])
			Tutorial.count(p, "grow", done)
			n += done
	return n


static func costume_cost(id: String) -> float:
	return COSTUME_GEMS * (info(id)["rarity"] + 1)


static func has_costume(p, id: String) -> bool:
	return _g(p, id, COS) == 1


static func wearing(p, id: String) -> bool:
	return has_costume(p, id) and _g(p, id, WEAR) == 1


static func buy_costume(p, id: String) -> bool:
	if not owned(p, id) or has_costume(p, id) or p.gems < costume_cost(id):
		return false
	p.gems -= costume_cost(id)
	wear_new(p, id)   # Modified: C-489 — 코스튬 패키지와 함께 씀
	return true


static func wear_new(p, id: String) -> void:   # Added: C-489
	_s(p, id, COS, 1)
	_s(p, id, WEAR, 1)


static func toggle_wear(p, id: String) -> void:
	if has_costume(p, id):
		_s(p, id, WEAR, 0 if wearing(p, id) else 1)


# ── 효과 ──
# Removed: static func passive(p, id: String, at_star := -1, at_lv := -1) -> float:
# Removed: 	var c := info(id)
# Removed: 	return PASSIVE_BASE[c["rarity"]] * (1.0 + STAR_STEP * (star(p, id) if at_star < 0 else at_star)) * (1.0 + LV_STEP * (lv(p, id) if at_lv < 0 else at_lv)) \
# Removed: 		* (1.0 + WEAPON_STEP * weapon(p, id)) * (COSTUME_MULT if has_costume(p, id) else 1.0)
#
#
# Removed: static func skill_value(p, id: String) -> float:
# Removed: 	return 2.0 * PASSIVE_BASE[info(id)["rarity"]] * (1.0 + STAR_STEP * star(p, id)) * (1.0 + ACC_STEP * acc(p, id))
#
#
# Removed: static func skill_cd(id: String) -> float:
# Removed: 	return 40.0 - 3.0 * info(id)["rarity"]


static func passive(p, id: String, second := false) -> float:   # Modified: C-25 — 패시브 강화·전용 무기 등급 포함
	var r: int = info(id)["rarity"]
	var base: float = (POWER_BASE if int(info(id)["passive2_type" if second else "passive_type"]) in [ATK, HP, HEAL, BOSS] else PASSIVE_BASE)[r]   # Added: P-2
	# Removed: return PASSIVE_BASE[r] * (1.0 + ... )
	return base * (1.0 + GROW_R[r] * STAR_STEP * star(p, id)) * (1.0 + GROW_R[r] * LV_STEP * lv(p, id)) * (1.0 + GROW_R[r] * PAS_STEP * up_lv(p, id, "pas")) \
		* (1.0 + WEAPON_STEP * weapon(p, id)) * (1.0 + TIER_STEP * gear_tier(p, id, 0)) * (COSTUME_MULT if has_costume(p, id) else 1.0)


static func gain(p, id: String, key: String) -> float:   # Added: C-68 — 한 단계 올리면 패시브(스킬·장신구는 스킬)가 지금보다 몇 배로 커지는지 (화면 표시용)
	var i: int = {"lv": LV, "star": STAR}.get(key, _IDX.get(key, LV))
	# Removed: var val := func() -> float: return skill_value(p, id) if key in ["skill", "a"] else passive(p, id)
	var ts: Array = [int(info(id)["passive_type"])]   # Added: C-560 — 두 번째 능력이 열리는 별은 전투력이 137% 오르는데 +20% 로만 적히던 것 → 실제 규칙처럼 편성한 동료끼리 같은 능력을 더해서 셈
	if int(info(id)["passive2_type"]) in [ATK, HP, HEAL, BOSS] and not ts.has(int(info(id)["passive2_type"])):
		ts.append(int(info(id)["passive2_type"]))
	var ids: Array = party(p) if party(p).has(id) else [id]
	var val := func() -> float: return skill_value(p, id) if key in ["skill", "a"] else ts.reduce(func(m, t): return m * (1.0 + passive_sum(p, ids, t)), 1.0) - 1.0   # Modified: C-560
	var old := _g(p, id, i)
	var a: float = val.call()
	_s(p, id, i, old + 1)
	var b: float = val.call()
	_s(p, id, i, old)
	# Removed: return b - a
	return (1.0 + b) / (1.0 + a) - 1.0   # Modified: C-559 — 늘어나는 수치를 그대로 적어 후반에 전투력 0.5% 오르는 레벨이 "+7159%" 로 보이던 것 → 강화·성장 화면과 같은 기준


static func second_open(p, id: String) -> bool:
	return star(p, id) >= SECOND_STAR


static func skill_value(p, id: String) -> float:
	var r: int = info(id)["rarity"]
	return PASSIVE_BASE[r] * ROLE_SKILL[info(id)["role"]][1] * (1.0 + GROW_R[r] * STAR_STEP * star(p, id)) * (1.0 + GROW_R[r] * SK_STEP * up_lv(p, id, "skill")) \
		* (1.0 + ACC_STEP * acc(p, id)) * (1.0 + TIER_STEP * gear_tier(p, id, 1))


static func skill_dur(id: String) -> float:
	return ROLE_SKILL[info(id)["role"]][0]


static func skill_cd(p, id: String) -> float:   # 파티의 "스킬 쿨타임" 패시브는 합쳐서 최대 절반까지
	var v := passive_sum(p, party(p), CDR)
	return (40.0 - 3.0 * info(id)["rarity"]) * (SET_CD if has_set(p, id) else 1.0) * (1.0 - 0.5 * v / (1.0 + v)) * Codex.eff(p, 10)   # Modified: C-455


static func passive_sum(p, ids: Array, t: int) -> float:
	var v := 0.0
	for id in ids:
		var c := info(id)
		if c["passive_type"] == t:
			v += passive(p, id)
		if c["passive2_type"] == t and second_open(p, id):
			v += SECOND_RATE * passive(p, id, true)   # Modified: P-2
	return v


static func party(p) -> Array:
	return p.comp_party.filter(func(id): return owned(p, id))


static func toggle(p, id: String) -> bool:
	if p.comp_party.has(id):
		p.comp_party.erase(id)
	elif owned(p, id) and party(p).size() < SLOTS:
		p.comp_party = party(p)
		p.comp_party.append(id)
	else:
		return false
	p._cp = -1.0
	return true


# Removed: static func score(p, id: String) -> float:   # 자동 편성 기준: 전투력 패시브 우선
# Removed: 	return passive(p, id) * (2.0 if info(id)["passive_type"] == 0 else 1.0) + skill_value(p, id) * 0.3
#
#
# Removed: static func auto_form(p) -> void:
# Removed: 	_ensure()
# Removed: 	var c: Array = all.filter(func(x): return owned(p, x["id"]))
# Removed: 	c.sort_custom(func(a, b): return score(p, a["id"]) > score(p, b["id"]))
# Removed: 	var t: Array = []
# Removed: 	var used := {}
# Removed: 	for x in c:   # 서로 다른 직업 먼저 (시너지)
# Removed: 		if t.size() < SLOTS and not used.has(x["class"]):
# Removed: 			t.append(x["id"])
# Removed: 			used[x["class"]] = true
# Removed: 	for x in c:
# Removed: 		if t.size() < SLOTS and not t.has(x["id"]):
# Removed: 			t.append(x["id"])
# Removed: 	p.comp_party = t
# Removed: 	p._cp = -1.0


const GOLD_W := 0.01   # Added: C-567 — 자동 편성에서 골드의 무게. 후반에는 골드가 10배여도 전투력이 1% 남짓만 오름 (잰 값 0.002~0.09제곱)


static func team_value(p, ids: Array) -> float:   # Added: C-25 — 자동 편성 기준: 실제 곱셈 그대로 (보스를 넘는 힘 위주, 골드는 조금)
	var m := (1.0 + passive_sum(p, ids, ATK)) * (1.0 + passive_sum(p, ids, HP)) * (1.0 + passive_sum(p, ids, HEAL)) * (1.0 + passive_sum(p, ids, BOSS)) * pow(1.0 + passive_sum(p, ids, GOLD), GOLD_W)   # Modified: C-567 — 골드 0.3제곱 → GOLD_W
	for id in ids:
		# Removed: m *= pow(1.0 + skill_value(p, id), 0.3 if info(id)["skill_type"] != 2 else 0.1)
		var up: float = 1.0 + skill_value(p, id) * skill_dur(id) / (40.0 - 3.0 * info(id)["rarity"])   # Modified: C-567 — 스킬이 수백 배면 0.3제곱이 너무 낮아 3.8배 약한 팀을 고르던 것 → 켜져 있는 시간만큼 그대로 곱함
		m *= up if info(id)["skill_type"] != 2 else pow(up, GOLD_W)
	return m * (1.0 + SYNERGY_PCT if _roles(ids) >= SLOTS else 1.0)


static func swap_gain(p, i: int, id: String) -> float:   # Added: C-327 — 편성 i번째를 id 로 바꾸고 계승까지 하면 달라지는 비율
	var ids := party(p)
	var was := team_value(p, ids)
	var comp0: Dictionary = p.comp
	var mats0: Array = p.mats
	p.comp = comp0.duplicate(true)
	p.mats = mats0.duplicate()
	inherit(p, ids[i], id)
	ids[i] = id
	var v := team_value(p, ids) / was - 1.0
	p.comp = comp0
	p.mats = mats0
	return v


static func best_team(p) -> Array:   # Modified: C-362 — auto_form 에서 고르는 부분만 떼어 냄 (단추를 켤지 볼 때도 씀) / 역할마다 센 동료 3명씩만 추려 모든 조합을 비교 (최대 220가지)
	_ensure()
	var real: Dictionary = p.comp   # 모두 지금 편성만큼 키웠다고 치고 비교한 뒤 계승 (키운 정도가 아니라 등급·별로 고름)
	var before := party(p)
	var top := {SK: 0, PAS: 0, WPN: 0, ACC: 0, LV: 0}
	for id in before:
		for i in top:
			top[i] = maxi(top[i], _g(p, id, i))
	p.comp = real.duplicate(true)
	for id in real:
		for i in top:
			_s(p, id, i, maxi(_g(p, id, i), top[i] if i in [SK, PAS, LV] else mini(top[i], TIER_LV * gear_tier(p, id, 0 if i == WPN else 1))))
	var pool: Array = []
	for r in ROLES:
		var c: Array = all.filter(func(x): return x["role"] == r and owned(p, x["id"])).map(func(x): return x["id"])
		# Removed: c.sort_custom(func(a, b): return passive(p, a) + skill_value(p, a) * 0.3 > passive(p, b) + skill_value(p, b) * 0.3)
		var w := {}   # Modified: C-567 — 전투 패시브 합 x 스킬 (고르는 점수와 같은 뜻, 혼자 세운 점수는 두 종류를 가진 쪽이 부풀려짐)
		for id in c:
			w[id] = [ATK, HP, HEAL, BOSS].reduce(func(m, t): return m + passive_sum(p, [id], t), 0.01) * (1.0 + skill_value(p, id))
		c.sort_custom(func(a, b): return w[a] > w[b])
		pool.append_array(c.slice(0, 3))
	var best: Array = pool.slice(0, SLOTS)
	var bv := 0.0
	if pool.size() > SLOTS:
		for i in range(pool.size()):
			for j in range(i + 1, pool.size()):
				for k in range(j + 1, pool.size()):
					var v := team_value(p, [pool[i], pool[j], pool[k]])
					if v > bv:
						bv = v
						best = [pool[i], pool[j], pool[k]]
	p.comp = real
	return best


static func auto_better(p) -> bool:   # Added: C-362 — [자동 편성]을 누르면 전투력이 1% 넘게 오르는지 (해 보고 되돌림)
	var was := [p.comp, p.comp_party, p.mats, p.gold]
	var n0 := party(p).size()
	p._cp = -1.0
	# Removed: var cp0: float = p.cp()
	var tv0 := team_value(p, party(p))   # Modified: C-568 — 전투력에는 보스 피해·스킬이 없어, 더 센 편성이 있는데도 "최적 편성"이라 하던 것 → 고를 때와 같은 점수로
	p.comp = p.comp.duplicate(true)
	p.mats = p.mats.duplicate()
	auto_form(p)
	# Removed: var up: bool = p.cp() > cp0 * 1.01 or party(p).size() > n0
	var up: bool = team_value(p, party(p)) > tv0 * 1.01 or party(p).size() > n0   # 빈자리가 채워지면 늘 이득
	p.comp = was[0]
	p.comp_party = was[1]
	p.mats = was[2]
	p.gold = was[3]
	p._cp = -1.0
	return up


static func auto_form(p) -> void:   # Modified: C-362
	var before := party(p)
	var best := best_team(p)
	var out := before.filter(func(x): return not best.has(x))
	var into := best.filter(func(x): return not before.has(x))
	for i in range(mini(out.size(), into.size())):
		inherit(p, out[i], into[i])
	p.comp_party = best
	p._cp = -1.0


static func _roles(ids: Array) -> int:
	var r := {}
	for id in ids:
		r[info(id)["role"]] = true
	return r.size()


static func synergy(p) -> bool:
	# Removed: var cls := {} / for id in party(p): cls[info(id)["class"]] = true / return cls.size() >= SLOTS   (직업 → 역할)
	return _roles(party(p)) >= SLOTS   # Modified: C-25


static var sim_off := false   # Added: 밸런스 원인 분리 실험용 (tests/alpha_playthrough.gd "nocomp") — 게임에서는 늘 false


static func _off(p) -> bool:   # 치트(봇) 경로·홀로 시련은 동료 효과 없음
	# Removed: return p.batch_cheat or p.trial == "solo" or sim_off   # Modified: 실험 스위치
	return p.batch_cheat or sim_off   # Modified: 실험 스위치   # Modified: C-211


static func passive_mult(p, t: int) -> float:
	if _off(p):
		return 1.0
	# Removed: 동료끼리 모두 곱하던 것 (for id in party(p): m *= 1.0 + passive(p, id))
	return 1.0 + passive_sum(p, party(p), t)   # Modified: C-25 — 같은 종류끼리는 더함


static func cp_mult(p) -> float:
	if _off(p):
		return 1.0
	# Removed: return passive_mult(p, 0) * (1.0 + OWN_PCT * discovered(p)) * (1.0 + SYNERGY_PCT if synergy(p) else 1.0)
	# Removed: return passive_mult(p, ATK) * passive_mult(p, HP) * passive_mult(p, HEAL) * own_mult(p) * (1.0 + SYNERGY_PCT if synergy(p) else 1.0)   # Modified: C-25
	return passive_mult(p, ATK) * passive_mult(p, HP) * passive_mult(p, HEAL) * own_mult(p) * bond_mult(p) * (1.0 + SYNERGY_PCT if synergy(p) else 1.0)   # Modified: C-438 — 인연


# Added: C-438 — 인연: 정해진 세 명을 모두 모으면 켜고, 셋의 별이 함께 오를 때마다 한 단계. 40명 모두 한 곳 이상에 들어 있음. p.bonds[이름] = 켠 단계
const BOND_STEP := 0.005   # 한 단계 = 0.5% x 세 명의 등급 순서(N 1 ~ EX 6) 합
const BONDS := [
	["시골 친구들", ["c01", "c02", "c03"]],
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


static func own_mult(p) -> float:   # Added: C-25 — 보유 효과
	var v := 0.0
	for id in p.comp:
		if owned(p, id):
			v += OWN_PCT * (info(id)["rarity"] + 1) * (1.0 + 0.1 * star(p, id))
	return 1.0 + v


# ── 스킬 자동 발동 (저장 안 함: p.comp_cd 남은 쿨타임, p.comp_buffs [[종류, 배율, 남은 초, 이름]]) ──
static func tick(p, dt: float) -> void:
	if _off(p):
		return
	for b in p.comp_buffs:
		b[2] -= dt
	p.comp_buffs = p.comp_buffs.filter(func(b): return b[2] > 0.0)
	# Removed: 쿨타임이 끝나면 늘 자동 발동하던 옛 루프 (아래로 교체)
	#for id in party(p):
	#	var cd: float = float(p.comp_cd.get(id, 3.0)) - dt
	#	if cd <= 0.0:
	#		cd = skill_cd(id)
	#		var c := info(id)
	#		p.comp_buffs.append([c["skill_type"], 1.0 + skill_value(p, id), SKILL_DUR, "%s · %s" % [c["name"], c["skill"]]])
	#		p.comp_casts.append(p.comp_buffs[-1][3])
	#	p.comp_cd[id] = cd
	for id in party(p):   # Modified: 동료 스킬도 용사 스킬처럼 AUTO 면 자동, 아니면 전투 화면 버튼으로 직접 발동
		p.comp_cd[id] = maxf(0.0, float(p.comp_cd.get(id, 3.0)) - dt)
		if p.skill_auto:
			cast(p, id)


static func cast(p, id: String) -> bool:   # Added: 동료 스킬 발동 (손으로·AUTO 공통)
	if _off(p) or not party(p).has(id) or float(p.comp_cd.get(id, 3.0)) > 0.0:   # Modified: P-24 — 엔딩 뒤에도 스테이지가 이어짐
		return false
	var c := info(id)
	p.comp_cd[id] = skill_cd(p, id)   # Modified: C-25
	p.comp_buffs = p.comp_buffs.filter(func(b): return b[4] != id)   # Added: C-25 — 다시 쓰면 겹치지 않고 새로 고침
	if c["role"] == "힐러":   # Added: C-25 — 힐러 스킬은 다른 동료의 쿨타임을 줄임
		for o in party(p):
			if o != id:
				p.comp_cd[o] = maxf(0.0, float(p.comp_cd.get(o, 3.0)) - HEAL_CD_CUT)
	p.comp_buffs.append([c["skill_type"], 1.0 + skill_value(p, id), skill_dur(id), "%s · %s" % [c["name"], c["skill"]], id])   # 5번째 = 누가 쓴 버프인지 (버튼 "발동" 표시용)
	# Removed: p.comp_casts.append(p.comp_buffs[-1][3])
	p.comp_casts.append(id)   # Modified: C-34 — 연출에 초상화·역할이 필요해 글 대신 동료 번호
	return true


static func active_left(p, id: String) -> float:   # Added: 그 동료 스킬 버프 남은 초 (0 = 꺼짐)
	var t := 0.0
	for b in p.comp_buffs:
		if b.size() > 4 and b[4] == id:
			t = maxf(t, b[2])
	return t


static func skill_mult(p, t: int) -> float:
	var m := 1.0
	for b in p.comp_buffs:
		if b[0] == t:
			m *= b[1]
	return m


# ── 소환 → 동료 (Codex.sync 와 같은 방식, codex_conv[2] 공용) ──
static var last_gear := []   # Added: C-25 — 마지막 sync 에서 얻은 전용 장비 [[동료, 0 무기/1 장신구, 개수]]
static var last_gain := {}   # Added: 루프 7회차 — 마지막 sync 에서 동료별로 얻은 장수 (소환 결과 창용)


static func sync(p) -> Array:
	_ensure()
	last_gain = {}
	last_gear = []   # Added: C-25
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
		var add := {}
		if d > 200:   # ponytail: 대량은 고르게 나누고 나머지만 무작위
			for c in pool:
				add[c["id"]] = d / pool.size()
			d %= pool.size()
		for _i in range(d):
			var id: String = pool[p._rng.randi() % pool.size()]["id"]
			add[id] = int(add.get(id, 0)) + 1
		for id in add:
			if not p.comp.has(id):
				p.comp[id] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
				fresh.append(id)
			p.comp[id][N] = int(p.comp[id][N]) + int(add[id])
			last_gain[id] = int(last_gain.get(id, 0)) + int(add[id])   # Modified: C-36
			_drop_gear(p, id, int(add[id]))   # Added: C-25
	for id in fresh:   # Added: BM — 새 SSR 이상 동료
		if info(id)["rarity"] >= 3:
			Packages.trigger(p, "lim_hero", id)
	if not fresh.is_empty():
		p._cp = -1.0
		if party(p).size() < SLOTS:   # 빈 칸이 있으면 바로 편성 (처음 뽑은 동료가 곧바로 싸움)
			auto_form(p)
	return fresh


static func grant(p, id: String, n: int) -> void:   # Added: BM — 정해진 동료를 줌 (신규 동료 패키지)
	sync(p)   # 밀린 장수를 먼저 나눠 줌
	var k := int(Codex.rarities[info(id)["rarity"]]["min_grade"])
	p.holdings[SYS][k] += n
	p.codex_conv[SYS][k] = int(p.codex_conv[SYS][k]) + n
	if not p.comp.has(id):
		p.comp[id] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	p.comp[id][N] = int(p.comp[id][N]) + n
	_drop_gear(p, id, n)
	p._cp = -1.0
	if party(p).size() < SLOTS:
		auto_form(p)


static func _drop_gear(p, id: String, copies_: int) -> void:   # Added: C-25 — 뽑은 동료의 전용 무기·장신구가 등급별 확률로 함께 나옴
	var want: float = copies_ * GEAR_RATE[info(id)["rarity"]]
	var n := int(want) + (1 if p._rng.randf() < want - int(want) else 0)
	var w: int = n / 2 + (p._rng.randi() % 2 if n % 2 == 1 else 0)
	for part in [[0, w], [1, n - w]]:
		if part[1] > 0:
			_s(p, id, WN if part[0] == 0 else AN, gear_n(p, id, part[0]) + part[1])
			last_gear.append([id, part[0], part[1]])


# ── 그림 ──
static var _art_ok := {}   # Added: C-527


static func _art(p, id: String, pre: String) -> String:   # Added: 그래픽 개편 — 새 그림 경로 (없으면 "")
	var a := "res://assets/art/%scomp_%s%s.png" % [pre, id, "_cos" if wearing(p, id) else ""]
	# Removed: return a if ResourceLoader.exists(a) else ""
	if not _art_ok.has(a):   # Modified: C-527 — 부를 때마다 디스크에 물어 0.1ms, 동료 목록이면 4ms 를 쓰던 것
		_art_ok[a] = a if ResourceLoader.exists(a) else ""
	return _art_ok[a]


static func face(p, id: String) -> String:   # Added: 초상화
	var a := _art(p, id, "face_")
	return a if a != "" else sprite(p, id)


static func illust(p, id: String) -> String:
	if _art(p, id, "") != "":   # Added: 그래픽 개편
		return _art(p, id, "")
	return "res://assets/comp/%s%s.png" % [id, "_cos" if wearing(p, id) else ""]


static func sprite(p, id: String) -> String:
	if _art(p, id, "") != "":   # Added: 그래픽 개편 — 전투에서도 같은 그림
		return _art(p, id, "")
	return "res://assets/comp/%s%s_px.png" % [id, "_cos" if wearing(p, id) else ""]


const _SHAPE := {"bow": "e14", "staff": "e23", "lance": "e21", "hammer": "e24", "dagger": "e43"}


static func gear_icon(id: String, slot: int) -> String:   # Added: C-25 — 전용 장비 그림 (없으면 비슷한 무기·반지)
	var a := "res://assets/art/%s_%s.png" % ["gw" if slot == 0 else "ga", id]
	return a if ResourceLoader.exists(a) else "res://assets/art/%s.png" % (_SHAPE.get(info(id)["weapon_shape"], "e11") if slot == 0 else "r11")


static func color(id: String) -> Color:
	return Codex.rarities[info(id)["rarity"]]["color"]


static func rarity_name(id: String) -> String:
	return Codex.rarities[info(id)["rarity"]]["name"]


# Removed: static func describe(p, id: String) -> String:
# Removed: 	var c := info(id)
# Removed: 	if not owned(p, id):
# Removed: 		# Removed: return "???  [%s · %s]\n아직 만나지 못함 — 동료 소환에서 얻을 수 있음" % [rarity_name(id), c["class"]]
# Removed: 		# Removed: return "%s  [%s · %s]\n아직 만나지 못한 동료입니다.\n\n합류하면\n패시브: 파티 %s +%.1f%%\n스킬 [%s]: %d초마다 %d초간 %s +%.0f%%\n\n%s" % [c["name"], rarity_name(id), c["class"],   # Modified: C-17 — 능력 미리보기
# Removed: 		return "%s  [%s · %s]\n패시브: 파티 %s +%.1f%%\n스킬 [%s]: %d초마다 %d초간 %s +%.0f%%" % [c["name"], rarity_name(id), c["class"],   # Modified: C-17 — 능력 미리보기   # Modified: C-24 — 글 줄임
# Removed: 			PASSIVE_NAMES[c["passive_type"]], passive(p, id) * 100.0, c["skill"], int(skill_cd(id)), int(SKILL_DUR), SKILL_NAMES[c["skill_type"]], skill_value(p, id) * 100.0,
# Removed: 			# Removed: "동료 소환에서 만날 수 있습니다." if Codex.rarity_open(p, c["rarity"]) else "이 등급은 더 높은 월드에 가면 소환에 나옵니다."]
# Removed: 			]   # Modified: C-24 — 글 줄임
# Removed: 	return "%s  [%s · %s]  %s · Lv %d\n패시브: 파티 %s +%.1f%%\n스킬 [%s]: %d초마다 %d초간 %s +%.0f%%\n전용 무기 %s +%d · 전용 장신구 %s +%d%s\n조각 %s / %s" % [
# Removed: 		c["name"], rarity_name(id), c["class"], Codex.star_text(star(p, id)), lv(p, id),   # Modified: 색 별
# Removed: 		PASSIVE_NAMES[c["passive_type"]], passive(p, id) * 100.0,
# Removed: 		c["skill"], int(skill_cd(id)), int(SKILL_DUR), SKILL_NAMES[c["skill_type"]], skill_value(p, id) * 100.0,
# Removed: 		c["weapon"], weapon(p, id), c["acc"], acc(p, id), ("\n코스튬: %s%s" % [c["costume"], " (착용 중)" if wearing(p, id) else ""]) if has_costume(p, id) else "",
# Removed: 		NumFmt.korean(float(shards(p, id))), NumFmt.korean(float(star_need(p, id)))]   # Modified: 큰 수 표시


static func role_name(id: String) -> String:   # Added: C-25
	return info(id)["role"]


static func passive_text(p, id: String, second := false) -> String:
	var c := info(id)
	# Removed: return "%s +%.1f%%" % [PASSIVE_NAMES[c["passive2_type"] if second else c["passive_type"]], passive(p, id) * (SECOND_RATE if second else 1.0) * 100.0] \
	# Removed: if (c["passive2_type"] if second else c["passive_type"]) != CDR else "스킬 쿨타임 감소"
	var ty: int = c["passive2_type"] if second else c["passive_type"]
	return "%s %s" % [PASSIVE_NAMES[ty], passive_num(ty, passive(p, id, second) * (SECOND_RATE if second else 1.0))]


static func passive_num(ty: int, v: float) -> String:   # Added: C-253 — 쿨타임 패시브만 수치가 없던 것 (혼자일 때 줄어드는 만큼, skill_cd 와 같은 식)
	return "-%.1f%%" % (50.0 * v / (1.0 + v)) if ty == CDR else "+%.1f%%" % (v * 100.0) if v < 1.0 else "+" + NumFmt.pct(v * 100.0)   # Modified: C-558   # Modified: P-2 — 100%부터는 소수점 없이


static func skill_text(p, id: String, with_dur := true) -> String:   # Modified: C-493 — with_dur
	var c := info(id)
	# Removed: return "%s +%.0f%%  %d초%s" % [SKILL_NAMES[c["skill_type"]], skill_value(p, id) * 100.0, int(skill_dur(id)), "  · 쿨타임 -%d초" % int(HEAL_CD_CUT) if c["role"] == "힐러" else ""]
	# Removed: return "%s +%.0f%%  %d초%s" % [SKILL_NAMES[c["skill_type"]], skill_value(p, id) * 100.0, int(skill_dur(id)), "  · 동료 쿨타임 -%d초" % int(HEAL_CD_CUT) if c["role"] == "힐러" else ""]   # Modified: C-181
	return "%s +%s%s%s" % [SKILL_NAMES[c["skill_type"]], NumFmt.pct(skill_value(p, id) * 100.0), "  %d초" % int(skill_dur(id)) if with_dur else "", "  · 동료 쿨타임 -%d초" % int(HEAL_CD_CUT) if c["role"] == "힐러" else ""]   # Modified: C-558   # Modified: C-493


static func describe(p, id: String) -> String:   # Modified: C-25 — 마우스 올림 설명은 짧게 (자세한 값은 동료 창)
	var c := info(id)
	return "%s  [%s · %s]\n%s\n%s: %s" % [c["name"], rarity_name(id), c["role"], passive_text(p, id), c["skill"], skill_text(p, id)]
