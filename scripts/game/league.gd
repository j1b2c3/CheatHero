# Added: 리그 (22 문서 3.3). 봇 99명과 순위 경쟁, 주간 정산(승급·강등·보상). data/league_curves.csv 는 체급별 기준 스테이지 곡선.
# 한계(차기): 치트 5인방 고정 라이벌, 추월·승급 패키지, 정산 카운트다운, 전체 공지 연동, 리그 스킨·테두리는 없음.
class_name League
extends RefCounted

const NAMES := ["브론즈", "실버", "골드", "플래티넘", "다이아", "마스터", "챌린저", "치트 리그"]
const UNLOCK_STAGE := 300
const BOTS := 99
const REWARDS := [[1, 60.0, 3000.0], [10, 40.0, 2000.0], [30, 30.0, 1000.0], [70, 20.0, 500.0], [100, 10.0, 0.0]]   # [순위 상한, 소환권, 다이아]
static var _curve := []   # [day, 브론즈..챌린저]


static func _ensure() -> void:
	if not _curve.is_empty():
		return
	var f := FileAccess.open("res://data/league_curves.csv", FileAccess.READ)
	if f == null:
		return
	f.get_csv_line()
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() >= 8 and r[0] != "":
			_curve.append([int(r[0]), int(r[1]), int(r[2]), int(r[3]), int(r[4]), int(r[5]), int(r[6]), int(r[7])])


static func base_stage(day: int, tier: int) -> float:
	_ensure()
	if _curve.is_empty():
		return 1.0
	var row: Array = _curve[0]
	for r in _curve:
		if r[0] <= day:
			row = r
		else:
			break
	return float(row[1 + mini(tier, 6)])


static func unlocked(p) -> bool:
	return p.best >= UNLOCK_STAGE


static func power(p) -> float:
	return p.cp() * p.ad_buff()


# 한 주의 봇 99명의 전투력을 새로 만든다 (내림차순)
static func make_bots(p) -> Array:
	var rng: RandomNumberGenerator = p._rng
	var out: Array = []
	for _i in range(BOTS):
		if p.league_tier >= 7:   # 치트 리그: 플레이어 역대 최고 전투력 x 0.5~1.2
			out.append(p.cp_best * rng.randf_range(0.5, 1.2))
		else:
			var st := clampf(base_stage(p.day, p.league_tier) * rng.randf_range(0.8, 1.2), 1.0, 50000.0)
			out.append(Formulas.req_cp(int(st)) * rng.randf_range(1.0, 4.0))
	out.sort()
	out.reverse()
	return out


static func start(p) -> void:
	if p.league_tier < 0 and unlocked(p):
		p.league_tier = 0
		p.league_bots = make_bots(p)
		p.say("league_1", true)


static func rank(p) -> int:
	var mine := power(p)
	var r := 1
	for b in p.league_bots:
		if b > mine:
			r += 1
	return r


# 바로 위 순위 봇의 전투력 (1위면 0)
static func rival_power(p) -> float:
	var mine := power(p)
	var lowest_above := INF
	for b in p.league_bots:
		if b > mine and b < lowest_above:
			lowest_above = b
	return 0.0 if lowest_above == INF else lowest_above


static func reward_for(rank_: int, tier: int) -> Array:
	var mult := pow(1.25, mini(tier, 6))
	for r in REWARDS:
		if rank_ <= r[0]:
			return [r[1] * mult, (r[2] * mult) if tier < 7 else 0.0]
	return [0.0, 0.0]


# 주간 정산: 보상 지급 → 승급(1~10위)/강등(91~100위) → 새 리그 봇 배정. 반환은 결과 글
static func settle(p) -> String:
	if p.league_tier < 0:
		return ""
	var rk := rank(p)
	var rw := reward_for(rk, p.league_tier)
	p.gems += rw[0] * Unlocks.TICKET_GEMS + rw[1]
	var old: int = p.league_tier
	if rk <= 10 and p.league_tier < 7:
		p.league_tier += 1
		p.league_up += 1
	elif rk >= 91 and p.league_tier > 0 and p.league_tier < 7:
		p.league_tier -= 1
	if rk == 1:
		p.league_firsts += 1
	p.league_best_tier = maxi(p.league_best_tier, p.league_tier)
	p.league_settles += 1
	p.cp_best = maxf(p.cp_best, p.cp())
	p.league_bots = make_bots(p)
	if p.league_tier > old:
		p.say("league_up")
	return "%s %d위 → %s" % [NAMES[old], rk, NAMES[p.league_tier]]
