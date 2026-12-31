# 여러 영웅이 나서는 콘텐츠의 편성과 힘: 영웅의 탑(8명)과 레이드(5명씩 세 팀). 용사와 장비 힘은 쓰지 않아 여러 영웅을 키우게 됨
class_name HeroParty
extends RefCounted

const SIZE := {"tower": 8, "raid": 15}
const RAID_TEAM := 5
const TOWER_OPEN := 4001
const TOWER_STEP := 1.08   # 한 층마다 필요한 힘
const GEMS := 30.0
const TEN_GEMS := 300.0   # 10층마다
const MATS := 3.0   # 한 층의 영혼석과 네 훈련서
const MIX_N := 2   # 네 역할을 모두 이만큼 넣으면
const MIX_X := 2.0   # 탑에서 힘에 곱함
const BOND_UP := 0.2   # 탑에서 인연 세 명이 함께면 그 셋이 올려 주는 층이 이만큼 늘어남. 배수로 두면 영웅이 클수록 묻힘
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


static func mvp(p, kind: String) -> String:   # 이 편성에서 가장 크게 기여한 영웅
	return team(p, kind).reduce(func(a, b): return b if _score(p, kind, b) > _score(p, kind, a) else a)


static func mixed(ids: Array) -> bool:
	return range(Companions.ROLES.size()).all(func(r): return ids.filter(func(id): return Companions.role_i(id) == r).size() >= MIX_N)


static func bonds(ids: Array) -> Array:   # 셋이 다 들어간 인연의 영웅들
	return Companions.BONDS.map(func(x): return x[1]).filter(func(x): return x.all(func(id): return ids.has(id)))


static func bond_log(p, ids: Array, w := {}) -> float:   # w: 미리 셈한 힘의 로그
	return BOND_UP * bonds(ids).reduce(func(a, x): return a + x.reduce(func(b, id): return b + (w[id] if w.has(id) else log(power(p, id))), 0.0), 0.0)


static func total(p, kind: String, ids: Array, w := {}) -> float:   # 힘을 곱한 값의 로그. 곱하므로 고르게 키우는 쪽이 유리
	return ids.reduce(func(a, id): return a + (w[id] if w.has(id) else _score(p, kind, id)), 0.0) + ((log(MIX_X) if mixed(ids) else 0.0) + bond_log(p, ids, w) if kind == "tower" else 0.0)


static func best(p, kind: String) -> Array:
	Companions._ensure()
	var key := [p.comp.hash(), Codex.eff(p, 7)]   # 갱신마다 여러 번 불려서 영웅이 바뀔 때만 다시 고름
	if kind == "tower" and _memo[0] == key:
		return _memo[1].duplicate()
	var w := {}
	for c in Companions.all:
		if Companions.owned(p, c["id"]):
			w[c["id"]] = _score(p, kind, c["id"])
	var ids: Array = w.keys()
	ids.sort_custom(func(a, b): return w[a] > w[b])
	if kind != "tower":
		return ids.slice(0, SIZE[kind])
	var out: Array = []
	var top := -1.0
	var base: Array = []
	var sets: Array = [[]] + Companions.BONDS.map(func(x): return x[1]).filter(func(x): return x.all(func(id): return w.has(id)))
	for _i in range(2):   # 인연을 하나씩 더 넣어 보며 가장 센 편성. 여덟 칸이라 둘까지
		var from := base
		for x in sets:
			var want: Array = from + x.filter(func(id): return not from.has(id))
			for mix in [false, true]:
				var t := _fill(want, ids, mix)
				var v := total(p, kind, t, w)
				if t.size() <= SIZE[kind] and v > top + 1e-9:
					top = v
					out = t
					base = want
	out.sort_custom(func(a, b): return w[a] > w[b])
	_memo = [key, out]
	return out.duplicate()


static var _memo: Array = [null, []]


static func _fill(want: Array, ids: Array, mix: bool) -> Array:   # 꼭 넣을 영웅에 (역할마다 둘씩 채우고) 센 순서로 더함
	var t := want.duplicate()
	if mix:
		for r in range(Companions.ROLES.size()):
			var of_r := func(id): return Companions.role_i(id) == r
			t.append_array(ids.filter(func(id): return of_r.call(id) and not t.has(id)).slice(0, maxi(0, MIX_N - t.filter(of_r).size())))
	for id in ids:
		if t.size() >= SIZE["tower"]:
			break
		if not t.has(id):
			t.append(id)
	return t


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


static func auto_better(p, kind: String) -> bool:   # 직접 짠 편성보다 자동 편성이 더 센지 (레이드 약점은 날마다 바뀜)
	return p.hero_teams.has(kind) and total(p, kind, best(p, kind)) > total(p, kind, team(p, kind)) + 1e-6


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


static func tower_new(p) -> bool:   # 알림은 하루 한 번만 (영웅을 강화할 때마다 다시 켜지지 않게)
	return not p.daily.has("ht") and tower_can(p)


static func gain(from: int, to: int) -> Array:   # [다이아, 영혼석과 네 훈련서 각각]
	return [(to - from) * GEMS + (to / 10 - from / 10) * TEN_GEMS, MATS * (to - from)]


static func climb(p) -> int:   # 닿는 층까지 한 번에. 오른 층 수를 돌려줌
	if not tower_can(p):
		return 0
	var f: int = p.hero_floor
	var g := gain(f, reach(p))
	p.hero_floor = reach(p)
	p.daily["ht"] = 1
	p.gems += g[0]
	Options.add_mat(p, 2, g[1])
	p.add_books(g[1])
	return p.hero_floor - f


# ── 레이드 ──
static func raid_books(p) -> float:   # 한 번에 받는 약점 역할의 훈련서
	return Dungeons.mat_run(p) * Codex.eff(p, 8)
