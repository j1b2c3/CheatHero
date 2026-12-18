# Added: 프레임 누적 게임 루프 (28 문서 3장). dt 만큼 흐른 시간을 스테이지 처치 시간으로 바꿔 쓴다.
#        질주 중에는 스테이지당 1/속도 초만 쓰고, 다음 보스·월드·승급에서 멈춘다. 렌더링과 무관해 헤드리스로 가속 가능.
class_name GameLoop

const DT_MAX := 0.25   # 창 최소화 뒤 복귀처럼 dt 가 크면 호출 쪽에서 0.25초씩 나눠 넣는다


static func step(s: GameState, dt: float) -> void:
	s.t += dt
	var used := minf(s.busy, dt)
	s.busy -= used
	dt -= used
	if dt <= 0.0 or s.ended or s.wall != "":
		return
	s.eb = CheatModel.event_buff(s.t, s.rate * s.ev)
	s.budget += dt
	while s.budget > 0.0:
		if s.needs_action():
			return   # 봇이 월드 진입·승급을 처리한 뒤 이어서 진행 (남은 시간은 budget 에 보관)
		var ratio := s.ratio()
		var boss := s.g % CheatModel.BOSS_EVERY == 0
		var cost: float
		if ratio >= CheatModel.DASH_RATIO:
			cost = 0.2 if boss else 1.0 / s.dash_speed()
		elif boss and ratio < CheatModel.PRESTIGE_RATIO and s.g - 1 > s.prev_best:
			s.wall = "recommend"
			s.budget = 0.0
			return
		elif ratio >= 1.0:
			cost = CheatModel.stage_seconds(ratio, s.g, CheatModel.SPEED)
		else:
			s.wall = "stall"
			s.budget = 0.0
			return
		if s.budget < cost:
			return
		s.budget -= cost
		s.g += 1
		s.on_stage_cleared()
		if s.ended:
			return
