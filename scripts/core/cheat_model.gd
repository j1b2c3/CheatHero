# Added: 용사키우기_v3_시뮬.py 의 run_cheat (v7.0, 치트 플레이 엔딩 시간 모델) 이식.
#        실제 게임 루프·봇이 맞춰야 할 기준 모델. 카드·갈림길·월드 규칙·수련장(v6.0 제거)은 이식하지 않음.
class_name CheatModel

const NORMAL_MIN := 15
const LOOP_OVERHEAD := 60.0
const WORLD_OVERHEAD := 48.0
const MIDWORLD_SCENE := 10.0
const SPEND_SCENES := 5
const SPEND_SCENE_SEC := 3.0
const FINALE_SEC := 120.0
const TIER_OVERHEAD := 11.5
const STALL := 60.0
const PRESTIGE_RATIO := 4.0
const F2P_PULLS_FIRST15 := 120.0
const BOSS_EVERY := 50
const ZONE := 500
const MAX_TIER := 100
const SPEED := 2.0
const DASH_RATIO := 10.0
const DASH_PER_SEC := 50.0
const UNLOCK_OVERHEAD := 15.0
const UNLOCK_STAGES := [300, 300, 300, 300, 1000, 2000, 3000, 7500]
const AUTO_POINTS := 6
const START2_POINTS := 10
const PATH_POINTS := 15
const REPEAT_FROM := 17
const REPEAT_MAX := 20
const IDLE_DASH := 1.15
const HAND_EVENT := 2.0
const AUTO_STALL := 10.0
const AUTO_OVERHEAD := 15.0
const AUTO_TIER_OVH := 4.0
const EVENT_EVERY := 90.0
const EVENT_BUFF_SEC := 60.0
const EVENT_CP := 1.5
const EVENT_DASH := 1.5
const STONE_BUY_PER_DAY := 2
const SEASON_DAYS := 28
const HERO_DASH := 1.15
const HERO_MARKS := 1.10
const STYLES := {"idle": 0.0, "casual": 0.5, "event": 1.0}


static func ad_buff() -> float:
	return sqrt(1.5)


static func stone_per_tier(t: int) -> int:
	return 10 * (t + 1)


static func stone_per_day(t: int) -> int:
	return 30 + 2 * t


# 무과금 전투력으로 넘을 수 있는 최고 스테이지 (보스 기준)
static func f2p_stage(pulls_each: float, world: int, tier: int) -> int:
	var per := [pulls_each, pulls_each, pulls_each, pulls_each, pulls_each]
	var g := 1
	while true:
		var w := Formulas.world_of(g)
		var t := maxi(tier, 0)
		var c := Formulas.cp(per, maxi(world, w), t, Formulas.stat_cap(t), 0, false) * ad_buff()
		var nxt := g + 1
		if c < Formulas.req_cp(nxt) and nxt % BOSS_EVERY == 0:
			return g
		g = nxt
		if g >= Formulas.TOTAL:
			return Formulas.TOTAL
	return g


static func trait_state(points: int, build: String) -> Dictionary:
	if points >= AUTO_POINTS:
		return {
			"overhead": AUTO_OVERHEAD, "stall": AUTO_STALL, "tier_ovh": AUTO_TIER_OVH,
			"start": 0.5 if points >= START2_POINTS else 0.25,
			"path": build if points >= PATH_POINTS else "",
			"marks": 1.0 + 0.01 * minf(REPEAT_MAX, maxf(0, points - REPEAT_FROM)),
		}
	return {
		"overhead": 25.0 if points >= 1 else LOOP_OVERHEAD, "stall": STALL, "tier_ovh": TIER_OVERHEAD,
		"start": 0.25 if points >= 3 else 0.0, "path": "", "marks": 1.0,
	}


# 실제 시각 t(초)의 (전투력 배율, 질주 배율). 처리율만큼 기대값
static func event_buff(t: float, rate: float) -> Vector2:
	var ph := fposmod(t, 2.0 * EVENT_EVERY)
	if ph < EVENT_BUFF_SEC:
		return Vector2(1.0 + (EVENT_CP - 1.0) * rate, 1.0)
	if ph >= EVENT_EVERY and ph < EVENT_EVERY + EVENT_BUFF_SEC:
		return Vector2(1.0, 1.0 + (EVENT_DASH - 1.0) * rate)
	return Vector2(1.0, 1.0)


# 시즌마다 영웅 패키지: 첫 시즌 질풍형, 28일 뒤부터 수확형 (v6.0 이후 월드 규칙이 없어 질풍형은 첫 시즌 한정)
static func cheat_hero(days: float) -> String:
	return "marks" if int(days / SEASON_DAYS) >= 1 else "dash"


static func stage_seconds(ratio: float, g: int, speed: float) -> float:
	if g % BOSS_EVERY == 0:
		return minf(Formulas.T_BOSS, Formulas.T_BOSS / ratio) / speed + 1.0
	# Removed: return maxf(0.15, 1.5 / ratio) / speed
	return maxf(0.15, 1.5 / maxf(ratio, 1.0)) / speed   # Modified: P-21 — 벽은 보스만. 보스 피해가 크면 보스는 넘고 일반 몬스터 한 마리에 몇 분씩 걸려 환생도 못 하던 것


static func run(style: String = "casual", max_hours: float = 24.0) -> Dictionary:
	var rate: float = STYLES[style]
	var t := NORMAL_MIN * 60.0
	var marks := 0
	var tier := 0
	var days := 0.0
	var pulls_total := 0.0
	var loops: Array = []
	var best_ever := f2p_stage(F2P_PULLS_FIRST15, 1, 0)
	var bought := 0
	var unlock_i := 0
	var mid_i := 0
	while t < max_hours * 3600.0:
		var start_t := t
		var prev_best := best_ever
		var build := "idle" if style == "idle" else "hand"
		var ts := trait_state(loops.size(), build)
		var path: String = ts["path"]
		var ev := 0.0 if path == "idle" else (HAND_EVENT if path == "hand" else 1.0)
		var start_ratio := minf(0.8, ts["start"])
		var g := 1
		if loops.size() > 0:
			g = maxi(1, int(prev_best * start_ratio) / BOSS_EVERY * BOSS_EVERY + 1)
		t += ts["overhead"]
		var world := maxi(1, Formulas.world_of(maxi(best_ever, 1)))
		var hero := cheat_hero(days)
		for w in range(bought + 1, world + 1):
			pulls_total += Formulas.SYSTEM_COUNT * Formulas.pulls_to_max(w)
		bought = maxi(bought, world)
		while true:
			var w := Formulas.world_of(g)
			if w > world:
				world = w
				if world > bought:
					pulls_total += Formulas.SYSTEM_COUNT * Formulas.pulls_to_max(world)
					bought = world
					t += WORLD_OVERHEAD
			var want := mini(MAX_TIER, (g - 1) / ZONE)
			if want > tier:
				var d := 0.0
				for x in range(tier, want):
					d += float(stone_per_tier(x)) / stone_per_day(x)
				days += d / (1 + STONE_BUY_PER_DAY)
				tier = want
				t += ts["tier_ovh"]
			var ptm := Formulas.pulls_to_max(world)
			var c := Formulas.cp([ptm, ptm, ptm, ptm, ptm], world, tier, Formulas.stat_cap(tier), marks) * ad_buff()
			var eb := event_buff(t, rate * ev)
			c *= eb.x
			var ratio := c / Formulas.req_cp(g)
			if ratio >= DASH_RATIO and g % BOSS_EVERY != 0:
				var v_dash := DASH_PER_SEC * eb.y * (HERO_DASH if hero == "dash" else 1.0) * (IDLE_DASH if path == "idle" else 1.0)
				var step := int(minf(v_dash, BOSS_EVERY - g % BOSS_EVERY))
				g += step
				t += step / v_dash
			elif ratio >= DASH_RATIO:
				g += 1
				t += 0.2
			elif g % BOSS_EVERY == 0 and ratio < PRESTIGE_RATIO and g - 1 > prev_best:
				break
			elif ratio >= 1.0:
				g += 1
				t += stage_seconds(ratio, g - 1, SPEED)
			else:
				t += ts["stall"]
				break
			best_ever = maxi(best_ever, g - 1)
			while mid_i < Formulas.WORLDS and best_ever >= mid_i * Formulas.STAGES + Formulas.STAGES / 2:
				t += MIDWORLD_SCENE
				mid_i += 1
			while unlock_i < UNLOCK_STAGES.size() and best_ever >= UNLOCK_STAGES[unlock_i]:
				t += UNLOCK_OVERHEAD
				unlock_i += 1
			if g > Formulas.TOTAL:
				t += FINALE_SEC + SPEND_SCENES * SPEND_SCENE_SEC
				loops.append([start_t, t, Formulas.TOTAL, marks])
				return _finish(loops, t, pulls_total, days, tier)
		var best := g - 1
		loops.append([start_t, t, best, marks])
		var hm := HERO_MARKS if hero == "marks" else 1.0
		marks = mini(Formulas.mark_cap(tier), marks + int(Formulas.marks_from(best, prev_best) * hm * ts["marks"]))
	return _finish(loops, t, pulls_total, days, tier)


static func _finish(loops: Array, t: float, pulls_total: float, days: float, tier: int) -> Dictionary:
	return {"loops": loops, "real_min": t / 60.0, "pulls": pulls_total, "days": maxf(days, 7.0), "tier": tier}
