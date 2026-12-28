# 균열 토벌: 시즌 셋째 주 7일 동안 열리는 별도 전장. 모두 1단계에서 시작하고 본편 전투력은 쓰지 않음. 끝나면 보상만 남음
class_name Rift
extends RefCounted

const OPEN := 14   # 시즌이 시작하고 지난 날
const DAYS := 7
const TOP := 300
const STEP := 30   # 보상과 축복 간격
const POW := 1.1   # 단계마다 필요한 전투력과 주화, 레벨마다 오르는 전투력
const COST := 20.0
const COST_POW := 1.13   # 이벤트 길이를 정하는 값 (하루 5번 접속이 6일째에 끝남)
const AWAY_MAX := 12.0 * 3600.0
const GEMS := [500.0, 500.0, 500.0, 1000.0, 1000.0, 1000.0, 1000.0, 1000.0, 1500.0, 2000.0]   # 마지막은 등급 선택권 1장도
const BLESS := [["힘", 1.2], ["황금", 1.3], ["휴식", 1.35]]   # 전투력, 주화, 꺼 둔 동안 주화. 어느 것만 골라도 끝나는 때가 비슷하게 맞춤


static func active(p) -> bool:   # 첫 시즌은 신규 용사 이벤트가 있어 쉼
	var d: int = (p.day - 1) % Passes.SEASON_DAYS - OPEN
	return p.day > Passes.SEASON_DAYS and d >= 0 and d < DAYS


static func days_left(p) -> int:
	return OPEN + DAYS - (p.day - 1) % Passes.SEASON_DAYS


static func fresh(season: int) -> Dictionary:
	return {"season": season, "s": 1, "lv": 0, "coin": 0.0, "bless": [0, 0, 0], "got": []}


static func st(p) -> Dictionary:   # 이번 이벤트의 진행 (열려 있을 때만 부름)
	var now := Passes.season_of(p)
	if p.rift.get("season", -1) != now:
		p.rift = fresh(now)
	return p.rift


static func from_save(v) -> Dictionary:   # JSON 을 거치면 정수가 실수가 됨
	if not v is Dictionary or not v.has("season"):
		return {}
	var r := fresh(int(v["season"]))
	r["s"] = clampi(int(v["s"]), 1, TOP)
	r["lv"] = int(v["lv"])
	r["coin"] = float(v["coin"])
	r["bless"] = v["bless"].map(func(x): return int(x))
	r["got"] = v["got"].map(func(x): return int(x))
	return r


static func mult(r: Dictionary, i: int) -> float:
	return pow(BLESS[i][1], r["bless"][i])


static func advance(p, sec: float, away := false) -> void:
	if not active(p):
		return
	var r := st(p)
	if r["s"] >= TOP:
		return
	r["coin"] += pow(POW, r["s"]) * mult(r, 1) * (minf(sec, AWAY_MAX) * mult(r, 2) if away else sec)
	_grow(r)


static func _grow(r: Dictionary) -> void:   # 주화로 레벨, 전투력으로 단계
	while r["s"] < TOP:
		var cost := COST * pow(COST_POW, r["lv"])
		if pow(POW, r["lv"]) * mult(r, 0) >= pow(POW, r["s"]) * 0.999999:
			r["s"] += 1
		elif r["coin"] >= cost:
			r["coin"] -= cost
			r["lv"] += 1
		else:
			return


static func picks(p) -> int:   # 고를 수 있는 축복 수
	if not active(p):
		return 0
	var r := st(p)
	return mini(r["s"] / STEP, TOP / STEP - 1) - (r["bless"][0] + r["bless"][1] + r["bless"][2])


static func pick(p, i: int) -> bool:
	if picks(p) <= 0:
		return false
	var r := st(p)
	r["bless"][i] += 1
	_grow(r)
	return true


static func can(p, i: int) -> bool:
	return active(p) and i >= 0 and i < GEMS.size() and st(p)["s"] >= STEP * (i + 1) and not st(p)["got"].has(i)


static func ready(p) -> bool:
	return active(p) and range(GEMS.size()).any(func(i): return can(p, i))


static func claim(p, i: int) -> bool:
	if not can(p, i):
		return false
	st(p)["got"].append(i)
	p.gems += GEMS[i]
	if i == GEMS.size() - 1:
		p.bonus_tickets += 1
	return true


static func claim_all(p) -> int:
	return range(GEMS.size()).filter(func(i): return claim(p, i)).size()
