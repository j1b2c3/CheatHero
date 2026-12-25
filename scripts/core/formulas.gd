# Added: 용사키우기_v3_시뮬.py (v7.0) 핵심 공식의 GDScript 이식. 수치 원본은 Python 시뮬레이션이며,
#        tests/run_tests.gd 가 tools/gen_expected.py 가 뽑은 값과 대조한다. 상수를 바꾸면 시뮬레이션부터 바꾼다.
class_name Formulas

const WORLDS := 10
const STAGES := 5000
const TOTAL := 50000
const H0 := 7e7
const R := 1.0026
const R_INF := 1.01
const T_BOSS := 30.0
const STEP_EVERY := 1000   # Added: 구간 배수 간격
const STEP_MULT := 1.2     # Added: 구간 배수 (시뮬레이션 STEP_MULT 와 동일)

const GRADE_COUNT := 15
const GRADE_MULT := 2.0
const GRADE_RATE := 0.3
const STAR_COPIES := [1, 2, 4, 8, 16]
const STAR_MULT := [1.0, 1.25, 1.5, 1.75, 2.0]
const COMPLETE_MULT := 1.1

const TIER_MULT := 1.18 / 1.1
const STAT_PCT := 0.02
const STAT_BREAK := 1.1
const COSMETIC_MULT := 3.375 # 1.5^3
const MARK_MULT := 1.015
const MARK_PER := 250
const MARK_CAP_PER_TIER := 50
const BASE_CP := 10.0
const SYSTEM_COUNT := 5


static func boss_hp(g: int) -> float:
	if g > TOTAL:
		return H0 * pow(R, TOTAL) * pow(STEP_MULT, TOTAL / STEP_EVERY) * pow(R_INF, g - TOTAL)   # Modified: 구간 배수 포함
	return H0 * pow(R, g) * pow(STEP_MULT, g / STEP_EVERY)   # Modified: 1000 스테이지마다 체력 x1.2 (시뮬레이션과 동일)


static func req_cp(g: int) -> float:
	return boss_hp(g) / T_BOSS


static func world_of(g: int) -> int:
	# Removed: return (g - 1) / STAGES + 1
	return mini((g - 1) / STAGES + 1, WORLDS)   # Modified: P-24 — 엔딩 뒤 스테이지도 마지막 월드


static func label(g: int) -> String:
	# Removed: return "%d-%d" % [world_of(g), (g - 1) % STAGES + 1]
	return "%d-%d" % [world_of(g), g - (world_of(g) - 1) * STAGES]   # Modified: P-24 — 엔딩 뒤는 10-5001 부터


static func max_grade(world: int) -> int:
	return mini(GRADE_COUNT - 1, 4 + world)


static func grade_rates(world: int) -> Array:
	var k := max_grade(world)
	var w: Array = []
	var s := 0.0
	for i in range(k + 1):
		var x := pow(GRADE_RATE, i)
		w.append(x)
		s += x
	for i in range(w.size()):
		w[i] = w[i] / s
	return w


# 파이썬 int(math.log2(n)) 과 같게: 2의 거듭제곱 경계에서 부동소수 오차가 나지 않도록 아주 작은 보정
static func _floor_log2(n: float) -> int:
	return int(floor(log(n) / log(2.0) + 1e-12))


static func system_mult(pulls: float, world: int) -> float:
	var best := 1.0
	var rates := grade_rates(world)
	for k in range(rates.size()):
		var n: float = pulls * rates[k]
		if n < 1.0:
			continue
		var star := mini(4, _floor_log2(n))
		best = maxf(best, pow(GRADE_MULT, k) * STAR_MULT[star])
	return best


static func pulls_to_max(world: int) -> float:
	var r := grade_rates(world)
	return STAR_COPIES[-1] / r[r.size() - 1]


static func coll_mult(n: float, world: int) -> float:
	var cnt := 0
	for p in grade_rates(world):
		if n * p >= STAR_COPIES[-1]:
			cnt += 1
	return pow(COMPLETE_MULT, cnt)


static func stat_cap(tier: int) -> int:
	return 100 * (tier + 1)


static func stat_mult(level: int) -> float:
	return (1.0 + STAT_PCT * level) * pow(STAT_BREAK, level / 100)


static func mark_cap(tier: int) -> int:
	return MARK_CAP_PER_TIER * (tier + 1)


# 이전 최고 기록을 넘긴 회차만 증표 지급
static func marks_from(best: int, prev_best: int) -> int:
	return best / MARK_PER if best > prev_best else 0


# 전투력. pulls_each: 시스템 5종의 소환 수 배열, floors: 확정 보상 시스템별 배율(없으면 빈 배열)
static func cp(pulls_each: Array, world: int, tier: int, stat_lv: int, marks: int, cosmetic := true, floors: Array = []) -> float:
	var m := BASE_CP
	for i in range(pulls_each.size()):
		var n: float = pulls_each[i]
		var sm := system_mult(n, world)
		if floors.size() > i:
			sm = maxf(sm, floors[i])
		m *= sm
		m *= coll_mult(snappedf(n, 0.001), world)
	m *= pow(TIER_MULT, tier) * stat_mult(stat_lv) * pow(MARK_MULT, marks)
	if cosmetic:
		m *= COSMETIC_MULT
	return m
