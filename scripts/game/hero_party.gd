# 여러 영웅이 나서는 콘텐츠의 편성과 힘: 영웅의 탑(8명)과 레이드(5명씩 세 팀). 용사와 장비 힘은 쓰지 않아 여러 영웅을 키우게 됨
class_name HeroParty
extends RefCounted

const SIZE := {"tower": 8, "raid": 15}
const RAID_TEAM := 5
const TOWER_OPEN := 4001
const TOWER_STEP := 1.08   # 한 층마다 필요한 힘
const GEMS := 30.0
const TEN_GEMS := 300.0   # 10층마다
const MIX_N := 2   # 네 역할을 모두 이만큼 넣으면
const MIX_X := 2.0   # 탑에서 힘에 곱함
const WEAK_X := 2.0   # 레이드 보스의 약점 역할은 한 명마다 힘 2배
const BOSS_TRAITS := [["burst", "end"], ["link", "luck"], ["open", "time"]]   # 보스마다 잘 통하는 스킬 특성 (Unlocks.RAID_NAMES 순서)
const TRAIT_X := [1.5, 1.75, 2.0]   # 그 특성의 영웅 힘에 곱함. 전용 무기로 특성이 커지면 더 큼


static func power(p, id: String) -> float:   # 영웅 한 명의 힘
	return (1.0 + Companions.POWER_BASE[Companions.info(id)["rarity"]] * Companions.grown(p, id)) * (1.0 + Companions.skill_value(p, id))


static func weak(p) -> int:   # 오늘 레이드 보스의 약점 역할. 그 역할의 훈련서가 나옴
	return p.day % Companions.ROLES.size()


static func traits(p) -> Array:   # 지금 싸우는 레이드 보스에 통하는 특성
	var open := Unlocks.raid_unlocked(p)
	return BOSS_TRAITS[open[-1] if not open.is_empty() else 0]


static func fits(p, id: String) -> bool:
	return traits(p).has(Companions.info(id)["trait"])


static func _score(p, kind: String, id: String) -> float:
	if kind != "raid":
		return log(power(p, id))
	return log(power(p, id) * (WEAK_X if Companions.role_i(id) == weak(p) else 1.0) * (TRAIT_X[Companions.trait_lv(p, id)] if fits(p, id) else 1.0))


static func mixed(ids: Array) -> bool:
	return range(Companions.ROLES.size()).all(func(r): return ids.filter(func(id): return Companions.role_i(id) == r).size() >= MIX_N)


static func total(p, kind: String, ids: Array) -> float:   # 힘을 곱한 값의 로그. 곱하므로 고르게 키우는 쪽이 유리
	return ids.reduce(func(a, id): return a + _score(p, kind, id), 0.0) + (log(MIX_X) if kind == "tower" and mixed(ids) else 0.0)


static func best(p, kind: String) -> Array:
	Companions._ensure()
	var w := {}
	for c in Companions.all:
		if Companions.owned(p, c["id"]):
			w[c["id"]] = _score(p, kind, c["id"])
	var ids: Array = w.keys()
	ids.sort_custom(func(a, b): return w[a] > w[b])
	var top := ids.slice(0, SIZE[kind])
	if kind != "tower":
		return top
	var mix: Array = []   # 역할마다 둘씩 센 순서로 뽑은 편성이 더 세면 그쪽
	for r in range(Companions.ROLES.size()):
		mix.append_array(ids.filter(func(id): return Companions.role_i(id) == r).slice(0, MIX_N))
	mix.sort_custom(func(a, b): return w[a] > w[b])
	return mix if mixed(mix) and total(p, kind, mix) > total(p, kind, top) else top


static func team(p, kind: String) -> Array:
	var ids: Array = p.hero_teams.get(kind, []).filter(func(id): return Companions.owned(p, id))
	return best(p, kind) if ids.is_empty() else ids


static func toggle(p, kind: String, id: String) -> bool:   # 직접 고르기
	var ids := team(p, kind).duplicate()
	if ids.has(id):
		if ids.size() == 1:
			return false
		ids.erase(id)
	elif Companions.owned(p, id) and ids.size() < SIZE[kind]:
		ids.append(id)
	else:
		return false
	p.hero_teams[kind] = ids
	return true


static func auto(p, kind: String) -> void:
	p.hero_teams.erase(kind)


# ── 영웅의 탑 ──
static func tower_open(p) -> bool:
	return maxi(p.best, p.max_g) >= TOWER_OPEN


static func _floor(p) -> float:
	return total(p, "tower", team(p, "tower")) / log(TOWER_STEP) + 1e-9


static func reach(p) -> int:
	return maxi(p.hero_floor, int(_floor(p)))


static func near(p) -> float:   # 다음 층까지 얼마나 찼는지
	return clampf(_floor(p) - p.hero_floor, 0.0, 1.0)


static func tower_can(p) -> bool:
	return tower_open(p) and reach(p) > p.hero_floor


static func gain(from: int, to: int) -> Array:   # [다이아, 영혼석과 네 훈련서 각각]
	return [(to - from) * GEMS + (to / 10 - from / 10) * TEN_GEMS, float(to - from)]


static func climb(p) -> int:   # 닿는 층까지 한 번에. 오른 층 수를 돌려줌
	if not tower_can(p):
		return 0
	var f: int = p.hero_floor
	var g := gain(f, reach(p))
	p.hero_floor = reach(p)
	p.gems += g[0]
	Options.add_mat(p, 2, g[1])
	p.add_books(g[1])
	return p.hero_floor - f


# ── 레이드 ──
static func raid_books(p) -> float:   # 한 번에 받는 약점 역할의 훈련서
	return Dungeons.mat_run(p) * Codex.eff(p, 8)
