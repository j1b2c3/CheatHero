# Added: 방치형 RPG 장르 요소 — ① 시스템 옵션 3칸(초월 단계로 해금, 룬으로 재설정, 잠금) ② 전용 장비(시스템당 1개, 제작·강화)
# 옵션 종류: 전투력 / 골드 획득 / 재료 획득 / 오프라인 시간. 치트 봇 경로는 쓰지 않으므로 기존 기준선은 그대로.
class_name Options
extends RefCounted

# Removed: const TYPES := ["전투력", "골드 획득", "재료 획득", "오프라인 시간"]
const TYPES := ["전투력", "골드 획득", "재료 획득", "방치 시간"]   # Modified: C-309 — 방치 보상 창과 같은 말로
# Removed: const TIER_NAMES := ["일반", "희귀", "영웅", "전설"]
# Removed: const TIER_NAMES := ["일반", "희귀", "영웅", "전설", "SSR", "UR", "LR", "EX"]
const TIER_RARITY := [0, 1, 2, 2, 3, 4, 4, 5]   # Added: C-538 — 단계마다 도감 등급 (색)
const TIER_NAMES := ["N", "R", "SR", "SR+", "SSR", "UR", "UR+", "EX"]   # Modified: C-538 — "전설" 다음이 SSR 이라 순서를 알 수 없던 것 → 도감과 같은 이름   # Modified: C-515 — 430일쯤 모두 LR 이 되고 룬만 쌓이던 것 → EX /  C-486 — 60일차면 다 끝나고 룬만 쌓이던 것 (엔딩까지 75만 개)
# Removed: const TIER_RATE := [0.60, 0.28, 0.10, 0.02]   # P-28 — 빈 칸은 일반부터
# Modified: P-11 — 전투력 2·4·7·12% 더하기 → 5·10·20·40% 곱하기
# Removed: const VALUE := [[0.05, 0.10, 0.20, 0.40], [0.05, 0.10, 0.18, 0.30], [0.05, 0.10, 0.18, 0.30], [0.5, 1.0, 2.0, 3.0]]
const VALUE := [[0.05, 0.10, 0.20, 0.40, 0.60, 0.80, 1.00, 1.20], [0.05, 0.10, 0.18, 0.30, 0.45, 0.60, 0.80, 1.00], [0.05, 0.10, 0.18, 0.30, 0.45, 0.60, 0.80, 1.00], [0.5, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0]]   # Modified: C-486  # 전투력·골드·재료는 비율, 오프라인은 시간
const SLOT_NEED := [1, 5, 10]       # 칸이 열리는 초월 단계
const REROLL_RUNES := 10.0
# Removed: const RANK_UP := [0.25, 0.06, 0.025]
const RANK_UP := [0.25, 0.06, 0.025, 0.006, 0.0015, 0.0004, 0.0002]   # Modified: C-486  # Added: P-28 — 재설정할 때 다음 등급으로 오를 확률. 등급은 내려가지 않음
# Removed: const EXCL_NAMES := ["전용 무기", "전용 기술서", "전용 계약서", "전용 알", "전용 성유물"]   # P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
# Removed: const EXCL_GRADE := 5               # 이 등급(신화) 이상을 보유해야 제작 가능   # P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
# Removed: const EXCL_MAX := 10   # P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)


static func slot_open(p, s: int, i: int) -> bool:
	return Enhance.lvl(p, s, 2) >= SLOT_NEED[i]


# Removed: P-28
# static func roll_tier(p) -> int:
# 	var r: float = p._rng.randf()
# 	for t in range(4):
# 		r -= TIER_RATE[t]
# 		if r < 0.0:
# 			return t
# 	return 0


static func reroll_cost(p, s: int) -> float:
	# Removed: 잠근 칸 수만큼 비싸지던 것   # C-486 — 칸마다 따로 돌리는데 다른 칸을 잠갔다고 세 배를 내던 것
	# Removed: var locked := 0
	# Removed: for i in range(3):
	# Removed: 	if p.opt_locks[s][i]:
	# Removed: 		locked += 1
	# Removed: return REROLL_RUNES * (1 + locked)
	return REROLL_RUNES


static func reroll(p, s: int, i: int) -> bool:
	if not slot_open(p, s, i) or p.opt_locks[s][i] or p.runes < reroll_cost(p, s):
		return false
	p.runes -= reroll_cost(p, s)
	var o: Array = p.opts[s][i]   # Modified: P-28 — 종류는 새로 뽑고 등급은 그대로거나 한 칸 오름
	var was: int = int(o[1]) if o.size() == 2 else 0
	# Removed: var up: bool = o.size() == 2 and was < RANK_UP.size() and p._rng.randf() < RANK_UP[was]
	var up: bool = o.size() == 2 and was < RANK_UP.size() and (p._rng.randf() < RANK_UP[was] or up_left(p, s, i) <= 1)   # Modified: C-563
	if o.size() == 2:
		p.opt_pity[s][i] = 0 if up or was >= RANK_UP.size() else int(p.opt_pity[s][i]) + 1
	p.opts[s][i] = [p._rng.randi() % 4, was + int(up)]
	if up and was >= 2:   # Modified: C-486 (== 2) / Added: C-309 — 전설은 저절로 잠금 (연달아 누르다 날리던 것)
		p.opt_locks[s][i] = true
	p._cp = -1.0
	return true


static func up_left(p, s: int, i: int) -> int:   # Added: C-563 — 등급업 확정까지 남은 재설정 (평균의 두 배). 0.04% 칸에 한 달 내내 룬을 부어도 아무것도 안 바뀌던 것
	return ceili(2.0 / RANK_UP[int(p.opts[s][i][1])]) - int(p.opt_pity[s][i])


static func batch_n(p) -> int:   # Added: C-486 — "100회"로 돌릴 때의 횟수 (종류를 되돌릴 룬 10번치는 남김)
	return clampi(int(p.runes / REROLL_RUNES) - 10, 1, 100)


static func reroll_many(p, s: int, i: int, n: int) -> bool:   # Added: C-486 — 종류는 그대로 두고 등급이 오를 때까지 n번. 올랐으면 true
	var o: Array = p.opts[s][i]
	if o.size() < 2 or p.opt_locks[s][i] or int(o[1]) >= RANK_UP.size():   # 끝 등급은 종류만 한 번씩
		reroll(p, s, i)
		return false
	var kind := int(o[0])
	var was := int(o[1])
	var k := 0
	while (k < n and int(p.opts[s][i][1]) == was) or int(p.opts[s][i][0]) != kind:
		p.opt_locks[s][i] = false
		if not reroll(p, s, i):
			break
		k += 1
	var up := int(p.opts[s][i][1]) > was
	p.opt_locks[s][i] = up and int(p.opts[s][i][1]) >= 3
	return up


static func _sum(p, kind: int) -> float:
	var v := 0.0
	for s in range(Formulas.SYSTEM_COUNT):
		for i in range(3):
			var o: Array = p.opts[s][i]
			if o.size() == 2 and int(o[0]) == kind and slot_open(p, s, i):
				v += VALUE[kind][int(o[1])]
	return v


static func atk_mult(p) -> float:   # Added: P-11 — 전투력 옵션은 칸끼리 곱함
	var m := 1.0
	for s in range(Formulas.SYSTEM_COUNT):
		for i in range(3):
			var o: Array = p.opts[s][i]
			if o.size() == 2 and int(o[0]) == 0 and slot_open(p, s, i):
				m *= 1.0 + VALUE[0][int(o[1])]
	return m


static func gold_mult(p) -> float:
	return 1.0 + _sum(p, 1)


static func mat_gain(p) -> float:
	return (1.0 + _sum(p, 2)) * Codex.eff(p, 15) * Enhance.run_x(p, 2, Dungeons.max_level(p) * 0.2)   # Modified: C-474   # Removed: 직업 삭제 (Jobs.mat_mult)


static func offline_hours(p) -> float:
	return _sum(p, 3)


static func add_mat(p, s: int, n: float) -> void:
	p.mats[s] = float(p.mats[s]) + n * mat_gain(p)


# ── 옵션 연마: 등급을 한 단계 올림 (룬, 확률 성공 — 실패해도 룬은 소모) ──
# Removed: const POLISH_RATE := [0.8, 0.5, 0.25]   # P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)


# Removed: P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)
# static func polish_cost(p, s: int, i: int) -> float:
# 	var o: Array = p.opts[s][i]
# 	return 30.0 * pow(int(o[1]) + 1, 2) if o.size() == 2 else 0.0


# Removed: P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)
# static func polish_can(p, s: int, i: int) -> bool:
# 	var o: Array = p.opts[s][i]
# 	return slot_open(p, s, i) and o.size() == 2 and int(o[1]) < 3 and p.runes >= polish_cost(p, s, i)


# Removed: P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)
# static func polish(p, s: int, i: int) -> bool:   # 성공 여부 (불가능하면 false)
# 	if not polish_can(p, s, i):
# 		return false
# 	var t: int = int(p.opts[s][i][1])
# 	p.runes -= polish_cost(p, s, i)
# 	if p._rng.randf() < POLISH_RATE[t]:
# 		p.opts[s][i][1] = t + 1
# 		if t + 1 == 3:   # Added: C-309
# 			p.opt_locks[s][i] = true
# 		p._cp = -1.0
# 		return true
# 	return false


# ── 전용 장비 ──
# Removed: P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
# static func excl_lv(p, s: int) -> int:
# 	return int(p.excl[s])


# Removed: P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
# static func excl_open(p, s: int) -> bool:
# 	for k in range(EXCL_GRADE, Formulas.GRADE_COUNT):
# 		if p.holdings[s][k] > 0:
# 			return true
# 	return false


# Removed: P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
# static func excl_mult(p, s: int) -> float:
# 	var lv := excl_lv(p, s)
# 	return pow(1.06 + 0.02 * (lv - 1), Enhance.W[s]) if lv > 0 else 1.0
#
#
# # 비용: [조각, 시스템 재화, 룬] (제작은 lv0 → 1)


# Removed: P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
# static func excl_cost(p, s: int) -> Array:
# 	var lv := excl_lv(p, s)
# 	if lv == 0:
# 		return [500.0, 100.0, 50.0]
# 	# Removed: return [300.0 * pow(1.4, lv), 0.0, 20.0 * pow(1.3, lv)]
# 	return [ceilf(300.0 * pow(1.4, lv)), 0.0, ceilf(20.0 * pow(1.3, lv))]   # Modified: C-175 — "룬 43.9" 처럼 소수로 나오던 것


# Removed: P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
# static func excl_can(p, s: int) -> bool:
# 	if not excl_open(p, s) or excl_lv(p, s) >= EXCL_MAX:
# 		return false
# 	var c := excl_cost(p, s)
# 	return p.frag[s] >= c[0] and p.mats[s] >= c[1] and p.runes >= c[2]


# Removed: P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
# static func excl_buy(p, s: int) -> bool:
# 	if not excl_can(p, s):
# 		return false
# 	var c := excl_cost(p, s)
# 	p.frag[s] = float(p.frag[s]) - c[0]
# 	p.mats[s] = float(p.mats[s]) - c[1]
# 	p.runes -= c[2]
# 	p.excl[s] = excl_lv(p, s) + 1
# 	p._cp = -1.0
# 	return true


static func cp_mult(p) -> float:
	var m := atk_mult(p)   # Modified: P-28 — 세트 뺌 /   # Modified: 수집 세트 효과(sets.gd) 포함
	# Removed: for s in range(Formulas.SYSTEM_COUNT):   # P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
		# m *= excl_mult(p, s)
	return m


# 일괄 처리용: 전용 장비를 만들고 올리고, 빈 칸을 채운 뒤 영웅 미만 칸은 룬이 있는 만큼 재설정, 영웅 이상은 잠금
static func auto(p) -> void:
	# Removed: for s in range(Formulas.SYSTEM_COUNT):   # P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
		# while excl_buy(p, s):
			# pass
	for s in range(Formulas.SYSTEM_COUNT):
		for i in range(3):
			var n := 0
			while slot_open(p, s, i) and not p.opt_locks[s][i] and n < 50:
				var o: Array = p.opts[s][i]
				if o.size() == 2 and int(o[1]) >= 2 and int(o[0]) == 0:   # Modified: P-28 — 영웅 이상 전투력이 나올 때까지
					p.opt_locks[s][i] = true
					break
				if not reroll(p, s, i):
					break
				n += 1
	# Removed: for s in range(Formulas.SYSTEM_COUNT):   # 잠근 칸은 룬이 남는 만큼 연마   # P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)
	# Removed: for s in range(Formulas.SYSTEM_COUNT):   # Added: C-486 — 남는 룬으로 등급 올리기
	# Removed: 	for i in range(3):
	# Removed: 		if slot_open(p, s, i) and p.opt_locks[s][i] and int(p.opts[s][i][1]) < RANK_UP.size() and p.runes >= REROLL_RUNES * 110.0:
	# Removed: 			p.opt_locks[s][i] = false
	# Removed: 			reroll_many(p, s, i, 100)
	# Removed: 			p.opt_locks[s][i] = true
	while p.runes >= REROLL_RUNES * 110.0:   # Modified: C-564 — 앞 칸부터 쓰느라 2.5% 칸 열넷을 두고 0.04% 칸 하나에만 룬을 붓던 것 → 가장 낮은 등급부터
		var low := [RANK_UP.size(), 0, 0]
		for s in range(Formulas.SYSTEM_COUNT):
			for i in range(3):
				if slot_open(p, s, i) and p.opt_locks[s][i] and int(p.opts[s][i][1]) < low[0]:
					low = [int(p.opts[s][i][1]), s, i]
		if low[0] >= RANK_UP.size():
			break
		p.opt_locks[low[1]][low[2]] = false
		reroll_many(p, low[1], low[2], 100)
		p.opt_locks[low[1]][low[2]] = true
		# for i in range(3):
			# var m := 0
			# while polish_can(p, s, i) and m < 200:
				# polish(p, s, i)
				# m += 1
