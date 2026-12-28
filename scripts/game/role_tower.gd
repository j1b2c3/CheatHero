# 역할의 탑: 탱커·딜러·힐러·지원 탑에 그 역할 동료만 다섯 명까지 들어감. 용사와 장비 힘은 쓰지 않아 여러 동료를 키우게 됨
class_name RoleTower
extends RefCounted

const OPEN := 4001
const SIZE := 5
const STEP := 1.05   # 한 층마다 필요한 힘
const GEMS := 30.0
const TEN_GEMS := 300.0   # 10층마다


static func open(p) -> bool:
	return p.best >= OPEN or p.max_g >= OPEN


static func power(p, id: String) -> float:   # 동료 한 명의 힘
	return (1.0 + Companions.POWER_BASE[Companions.info(id)["rarity"]] * Companions.grown(p, id)) * (1.0 + Companions.skill_value(p, id))


static func team(p, r: int) -> Array:   # 그 역할에서 센 순서로 다섯
	Companions._ensure()
	var w := {}
	for c in Companions.all:
		if c["role"] == Companions.ROLES[r] and Companions.owned(p, c["id"]):
			w[c["id"]] = power(p, c["id"])
	var ids: Array = w.keys()
	ids.sort_custom(func(a, b): return w[a] > w[b])
	return ids.slice(0, SIZE)


static func _level(p, r: int) -> float:   # 다섯의 힘을 곱하므로 모두 고르게 키우는 쪽이 유리
	return team(p, r).reduce(func(a, id): return a + log(power(p, id)), 0.0) / log(STEP) + 1e-9


static func reach(p, r: int) -> int:
	return maxi(int(p.role_floor[r]), int(_level(p, r)))


static func near(p, r: int) -> float:   # 다음 층까지 얼마나 찼는지
	return clampf(_level(p, r) - int(p.role_floor[r]), 0.0, 1.0)


static func can(p, r: int) -> bool:
	return open(p) and reach(p, r) > int(p.role_floor[r])


static func any(p) -> bool:
	return open(p) and range(Companions.ROLES.size()).any(func(r): return can(p, r))


static func gain(from: int, to: int) -> Array:   # [다이아, 비전서와 영혼석 각각]
	return [(to - from) * GEMS + (to / 10 - from / 10) * TEN_GEMS, float(to - from)]


static func climb(p, r: int) -> int:   # 닿는 층까지 한 번에. 오른 층 수를 돌려줌
	if not can(p, r):
		return 0
	var f: int = p.role_floor[r]
	var to := reach(p, r)
	var g := gain(f, to)
	p.role_floor[r] = to
	p.gems += g[0]
	Options.add_mat(p, 1, g[1])
	Options.add_mat(p, 2, g[1])
	return to - f
