# Added: 치트 플레이 자동 봇. 플레이어가 하는 조작(월드 진입 일괄 소환, 승급 시험, 막힘 확인 후 환생)을 대신한다.
#        헤드리스로 엔딩까지 돌려 CheatModel·Python 시뮬레이션과 엔딩 시간을 대조하는 QA 용 (28 문서 9장).
class_name CheatBot


static func tick(s: GameState) -> void:
	if s.busy > 0.0 or s.ended:
		return
	if s.wall == "stall" and not s.stall_paid:
		s.busy += s.ts["stall"]   # 보스에 막혔음을 확인하는 시간
		s.stall_paid = true
		return
	if s.wall != "":
		s.prestige()
		return
	if Formulas.world_of(s.g) > s.world:
		s.enter_world()
	if s.wanted_tier() > s.tier:
		s.promote()


# 렌더링 없이 dt 를 0.25초로 고정해 엔딩까지 가속 실행
static func run_headless(style: String = "casual", max_hours: float = 24.0) -> Dictionary:
	var s := GameState.new(style)
	while not s.ended and s.t < max_hours * 3600.0:
		tick(s)
		GameLoop.step(s, GameLoop.DT_MAX)
	return {"loops": s.loops, "real_min": s.t / 60.0, "pulls": s.pulls_total, "days": maxf(s.days, 7.0), "tier": s.tier, "ended": s.ended}
