# Added: 실제 게임 상태. 분석 모델(CheatModel)과 달리 프레임마다 시간이 흐르고, 모델의 변수가 상태 필드로 나뉜다.
#        세션 시간 t 는 처음 15분 일반 플레이 뒤(무과금 진행분)에서 시작한다 (시뮬레이션 NORMAL_MIN).
class_name GameState

var style: String
var rate: float
var t := CheatModel.NORMAL_MIN * 60.0   # 세션 시간(초)
var busy := 0.0                          # 연출·메뉴 조작으로 진행이 멈춘 남은 시간
var budget := 0.0                        # 아직 스테이지로 바꾸지 못한 프레임 시간
var g := 1
var best_ever := 0
var prev_best := 0
var tier := 0
var marks := 0
var days := 0.0
var world := 1       # 지금 전투력에 쓰는 뽑기 풀 월드
var bought := 0      # 일괄 소환으로 포화시킨 최고 월드
var pulls_total := 0.0
var loops: Array = []
var start_t := 0.0
var ts: Dictionary = {}
var path := ""
var ev := 1.0
var hero := "dash"
var eb := Vector2.ONE
var wall := ""          # "" | "recommend"(환생 추천) | "stall"(보스에 막힘)
var stall_paid := false
var mid_i := 0
var unlock_i := 0
var ended := false

var _base_cp := 0.0
var _base_key := Vector3i(-1, -1, -1)


func _init(p_style: String = "casual") -> void:
	style = p_style
	rate = CheatModel.STYLES[p_style]
	best_ever = CheatModel.f2p_stage(CheatModel.F2P_PULLS_FIRST15, 1, 0)
	start_loop()


# 회차 시작 (환생 직후 포함): 특성 상태에 따라 출발 지점과 UI 시간이 정해진다
func start_loop() -> void:
	start_t = t
	prev_best = best_ever
	ts = CheatModel.trait_state(loops.size(), "idle" if style == "idle" else "hand")
	path = ts["path"]
	ev = 0.0 if path == "idle" else (CheatModel.HAND_EVENT if path == "hand" else 1.0)
	g = 1
	if loops.size() > 0:
		g = maxi(1, int(prev_best * minf(0.8, ts["start"])) / CheatModel.BOSS_EVERY * CheatModel.BOSS_EVERY + 1)
	busy += ts["overhead"]
	world = maxi(1, Formulas.world_of(maxi(best_ever, 1)))
	hero = CheatModel.cheat_hero(days)
	for w in range(bought + 1, world + 1):
		pulls_total += Formulas.SYSTEM_COUNT * Formulas.pulls_to_max(w)
	bought = maxi(bought, world)
	wall = ""
	stall_paid = false
	budget = 0.0


func dash_speed() -> float:
	return CheatModel.DASH_PER_SEC * eb.y * (CheatModel.HERO_DASH if hero == "dash" else 1.0) * (CheatModel.IDLE_DASH if path == "idle" else 1.0)


# 전투력은 월드·승급·증표가 바뀔 때만 다시 계산한다
func _base() -> float:
	var key := Vector3i(world, tier, marks)
	if key != _base_key:
		var ptm := Formulas.pulls_to_max(world)
		_base_cp = Formulas.cp([ptm, ptm, ptm, ptm, ptm], world, tier, Formulas.stat_cap(tier), marks) * CheatModel.ad_buff()
		_base_key = key
	return _base_cp


# 압도 비율 = 전투력 / 권장 전투력
func ratio() -> float:
	return _base() * eb.x / Formulas.req_cp(g)


func wanted_tier() -> int:
	return mini(CheatModel.MAX_TIER, (g - 1) / CheatModel.ZONE)


# 진행을 멈추고 플레이어(봇)의 조작이 필요한 일: 새 월드 진입, 승급 시험
func needs_action() -> bool:
	return Formulas.world_of(g) > world or wanted_tier() > tier


# 승급: 하루 종료로 승급석을 모아 시험 (치트)
func promote() -> void:
	var want := wanted_tier()
	var d := 0.0
	for x in range(tier, want):
		d += float(CheatModel.stone_per_tier(x)) / CheatModel.stone_per_day(x)
	days += d / (1 + CheatModel.STONE_BUY_PER_DAY)
	tier = want
	busy += ts["tier_ovh"]


# 새 월드 진입: 새 최고 등급까지 일괄 소환
func enter_world() -> void:
	world = Formulas.world_of(g)
	if world > bought:
		pulls_total += Formulas.SYSTEM_COUNT * Formulas.pulls_to_max(world)
		bought = world
		busy += CheatModel.WORLD_OVERHEAD


# 스테이지를 넘긴 직후: 기록 갱신, 월드 중간·해금 장면, 엔딩
func on_stage_cleared() -> void:
	best_ever = maxi(best_ever, g - 1)
	while mid_i < Formulas.WORLDS and best_ever >= mid_i * Formulas.STAGES + Formulas.STAGES / 2:
		busy += CheatModel.MIDWORLD_SCENE
		mid_i += 1
	while unlock_i < CheatModel.UNLOCK_STAGES.size() and best_ever >= CheatModel.UNLOCK_STAGES[unlock_i]:
		busy += CheatModel.UNLOCK_OVERHEAD
		unlock_i += 1
	if g > Formulas.TOTAL:
		t += busy + CheatModel.FINALE_SEC + CheatModel.SPEND_SCENES * CheatModel.SPEND_SCENE_SEC
		busy = 0.0
		loops.append([start_t, t, Formulas.TOTAL, marks])
		ended = true


# 환생: 기록을 넘겼으면 증표 지급 후 새 회차
func prestige() -> void:
	var best := g - 1
	loops.append([start_t, t, best, marks])
	var hm := CheatModel.HERO_MARKS if hero == "marks" else 1.0
	marks = mini(Formulas.mark_cap(tier), marks + int(Formulas.marks_from(best, prev_best) * hm * ts["marks"]))
	start_loop()
