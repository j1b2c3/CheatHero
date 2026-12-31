# 방치형 RPG 장르 요소 — ① 시스템 옵션 3칸(초월 단계로 해금, 룬으로 재설정, 잠금) ② 전용 장비(시스템당 1개, 제작·강화)
# 첫째·둘째 칸은 늘 전투력, 셋째 칸(PICK)은 조각 / 재료 / 방치 시간 가운데 하나
class_name Options
extends RefCounted

const PICK := 2
const TYPES := ["전투력", "조각 획득", "재료 획득", "방치 시간"]   # 방치 보상 창과 같은 말로
const TIER_RARITY := [0, 1, 2, 2, 3, 4, 4, 5]   # 단계마다 도감 등급 (색)
const TIER_NAMES := ["N", "R", "SR", "SR+", "SSR", "UR", "UR+", "EX"]
const VALUE := [[0.08, 0.15, 0.30, 0.65, 1.00, 1.40, 1.80, 2.25], [0.05, 0.10, 0.18, 0.30, 0.45, 0.60, 0.80, 1.00], [0.05, 0.10, 0.18, 0.30, 0.45, 0.60, 0.80, 1.00], [0.5, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0]]   # 전투력·조각·재료는 비율, 오프라인은 시간
const SLOT_NEED := [1, 5, 10]       # 칸이 열리는 초월 단계
const OPEN := 2000   # 옵션 탭이 열리는 스테이지
const REROLL_RUNES := 10.0
const RANK_UP := [0.25, 0.06, 0.025, 0.006, 0.0015, 0.0004, 0.0002]   # 재설정할 때 다음 등급으로 오를 확률. 등급은 내려가지 않음


static func slot_open(p, s: int, i: int) -> bool:
	return Enhance.lvl(p, s, 2) >= SLOT_NEED[i]


static func reroll_cost(p, s: int) -> float:
	return REROLL_RUNES


static func reroll(p, s: int, i: int) -> bool:
	if not slot_open(p, s, i) or p.opt_locks[s][i] or p.runes < reroll_cost(p, s):
		return false
	var o: Array = p.opts[s][i]   # 셋째 칸은 종류를 새로 뽑고, 등급은 그대로거나 한 칸 오름
	if maxed(p, s, i):
		return false
	p.runes -= reroll_cost(p, s)
	var was: int = int(o[1]) if o.size() == 2 else 0
	var up: bool = o.size() == 2 and was < RANK_UP.size() and (p._rng.randf() < RANK_UP[was] or up_left(p, s, i) <= 1)
	if o.size() == 2:
		p.opt_pity[s][i] = 0 if up or was >= RANK_UP.size() else int(p.opt_pity[s][i]) + 1
	p.opts[s][i] = [1 + p._rng.randi() % 3 if i == PICK else 0, was + int(up)]
	if up and was >= 2 and i == PICK:   # 셋째 칸은 종류가 바뀌므로 저절로 잠금. 전투력 칸은 돌려도 잃을 것이 없음
		p.opt_locks[s][i] = true
	p._cp = -1.0
	return true


static func maxed(p, s: int, i: int) -> bool:   # 더 돌릴 것이 없는 전투력 칸
	return i != PICK and p.opts[s][i].size() == 2 and int(p.opts[s][i][1]) >= RANK_UP.size()


static func fix_old(p) -> void:   # 옛 저장: 칸마다 정해진 종류로. 등급은 그대로
	for s in PlayerGame.SYS:
		for i in range(3):
			var o: Array = p.opts[s][i]
			if o.size() == 2:
				p.opts[s][i] = [(int(o[0]) if int(o[0]) > 0 else 2) if i == PICK else 0, int(o[1])]
			if i != PICK:
				p.opt_locks[s][i] = false


static func up_left(p, s: int, i: int) -> int:
	return ceili(2.0 / RANK_UP[int(p.opts[s][i][1])]) - int(p.opt_pity[s][i])


static func batch_n(p) -> int:   # "100회"로 돌릴 때의 횟수
	return clampi(int(p.runes / REROLL_RUNES), 1, 100)


static func reroll_many(p, s: int, i: int, n: int) -> bool:   # 종류는 그대로 두고 등급이 오를 때까지 n번. 올랐으면 true
	var o: Array = p.opts[s][i]
	if o.size() < 2 or p.opt_locks[s][i] or int(o[1]) >= RANK_UP.size():   # 끝 등급은 종류만 한 번씩
		reroll(p, s, i)
		return false
	var kind := int(o[0])
	var was := int(o[1])
	var k := 0
	while k < n and int(p.opts[s][i][1]) == was:
		p.opt_locks[s][i] = false
		if not reroll(p, s, i):
			break
		k += 1
	p.opts[s][i][0] = kind
	p._cp = -1.0
	var up := int(p.opts[s][i][1]) > was
	p.opt_locks[s][i] = up and i == PICK and int(p.opts[s][i][1]) >= 3
	return up


static func _sum(p, kind: int) -> float:
	var v := 0.0
	for s in PlayerGame.SYS:
		for i in range(3):
			var o: Array = p.opts[s][i]
			if o.size() == 2 and int(o[0]) == kind and slot_open(p, s, i):
				v += VALUE[kind][int(o[1])]
	return v


static func atk_mult(p) -> float:   # 전투력 옵션은 칸끼리 곱함
	var m := 1.0
	for s in PlayerGame.SYS:
		for i in range(3):
			var o: Array = p.opts[s][i]
			if o.size() == 2 and int(o[0]) == 0 and slot_open(p, s, i):
				m *= 1.0 + VALUE[0][int(o[1])]
	return m


static func frag_gain(p) -> float:
	return 1.0 + _sum(p, 1)


static func mat_gain(p) -> float:
	return (1.0 + _sum(p, 2)) * Codex.eff(p, 15) * Enhance.run_x(p, 2, Dungeons.max_level(p) * 0.2)


static func offline_hours(p) -> float:
	return _sum(p, 3)


static func add_mat(p, s: int, n: float) -> void:
	p.mats[s] = float(p.mats[s]) + n * mat_gain(p)


# ── 전용 장비 ──


static func cp_mult(p) -> float:
	var m := atk_mult(p)
	return m


static func empty(p, s: int) -> bool:   # 룬으로 바로 채울 수 있는 빈 칸 (점)
	return p.best >= OPEN and p.runes >= REROLL_RUNES and range(3).any(func(i): return slot_open(p, s, i) and p.opts[s][i].is_empty())


static func dot(p, s: int) -> bool:   # 옵션 탭의 점. 장비·펫·유물은 장비 화면 한 곳에 모여 있음
	var on: Array = [s] if s == Companions.SYS else Enhance.gear(p) if s == 0 else []
	return on.any(func(x): return empty(p, x) or spare(p, x) >= 0)


const SPARE := 1000.0


static func spare(p, s: int) -> int:   # 룬이 많이 남았을 때 돌릴 칸: 네 종류에서 등급이 가장 낮은 칸이 이 종류면 그 번호, 아니면 -1
	if p.best < OPEN or p.runes < SPARE:
		return -1
	var low := _low(p, false)
	return low[2] if low[1] == s and low[0] >= 0 and low[0] < RANK_UP.size() and up_chance(p, s, low[2], int(p.runes / REROLL_RUNES)) >= 0.5 else -1   # 다 써도 안 오를 재설정은 권하지 않음


static func up_chance(p, s: int, i: int, n: int) -> float:   # n번 돌리면 등급이 오를 확률
	return 1.0 if up_left(p, s, i) <= n else 1.0 - pow(1.0 - RANK_UP[int(p.opts[s][i][1])], n)


static func fill(p) -> void:   # 빈 칸만 채움
	for s in PlayerGame.SYS:
		for i in range(3):
			if slot_open(p, s, i) and p.opts[s][i].is_empty():
				reroll(p, s, i)


static func _low(p, locked: bool) -> Array:   # 등급이 가장 낮은 열린 칸 [등급(빈 칸은 -1), 시스템, 칸]. locked: 잠긴 칸도
	var low := [RANK_UP.size(), 0, 0]
	for s in PlayerGame.SYS:
		for i in range(3):
			var t: int = int(p.opts[s][i][1]) if p.opts[s][i].size() == 2 else -1
			if slot_open(p, s, i) and (locked or not p.opt_locks[s][i]) and t < low[0]:
				low = [t, s, i]
	return low


# 일괄 처리용: 낮은 칸부터 SR 까지 채우고, 그 뒤로는 룬이 넉넉할 때만. SR 이 된 셋째 칸은 잠금
static func auto(p, spend := true) -> void:
	for n in range(600):
		var low := _low(p, false)
		if low[0] >= 2 or not reroll(p, low[1], low[2]):
			break
	for s in PlayerGame.SYS:
		if p.opts[s][PICK].size() == 2 and int(p.opts[s][PICK][1]) >= 2:
			p.opt_locks[s][PICK] = true
	while spend and p.runes >= REROLL_RUNES * 110.0:
		var low := _low(p, true)
		if low[0] >= RANK_UP.size():
			break
		p.opt_locks[low[1]][low[2]] = false
		reroll_many(p, low[1], low[2], 100)
		p.opt_locks[low[1]][low[2]] = low[2] == PICK
