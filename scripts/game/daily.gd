# Added: 출석부·일일 미션 (13 문서 4~5장, data/attendance.csv · missions.csv). 상태는 PlayerGame, 규칙은 여기.
# 한계(차기): 주간 미션, 28일 줄 보상, 업적·마일스톤, 시즌 패스는 없음. 광고 칸과 월드 보스 칸은 대체 칸(보스 20마리 / 소환 60회)으로 고정.
class_name Daily
extends RefCounted

# 일일 미션 10칸: [글, 카운터 키, 목표]. 칸마다 10포인트
const SLOTS := [
	["접속하기", "login", 1],
	["골드 강화 30회", "upg", 30],
	["소환 30회", "pulls", 30],
	["보스 10마리 처치", "boss", 10],
	["던전 소탕 1회", "dungeon", 1],
	["돌발 이벤트 2회 처리", "events", 2],
	["보스 20마리 처치 (광고 대체)", "boss", 20],
	["소환 60회 (월드 보스 대체)", "pulls", 60],
	["원정 보상 받기", "exp", 1],   # 2-0 해금 전에는 골드 강화 60회로 바뀜 (아래 slot_info)
	["환생 또는 기록 갱신 1회", "record", 1],
]
const CHEST_POINTS := [20, 40, 60, 80, 100]
const CHEST_GEMS := [200.0, 250.0, 300.0, 350.0, 400.0]
const ATTEND_CYCLE := [["다이아", 200.0], ["소환권", 5.0], ["다이아", 300.0], ["소환권", 5.0], ["다이아", 400.0], ["소환권", 7.0], ["소환권", 30.0]]


static func slot_info(p, i: int) -> Array:
	var s: Array = SLOTS[i]
	if i == 8 and p.best < 2000:   # 원정이 열리기 전 대체 칸
		return ["골드 강화 60회 (원정 대체)", "upg", 60]
	return s


static func count(p, key: String) -> int:
	return int(p.daily.get(key, 0))


static func slot_done(p, i: int) -> bool:
	var s := slot_info(p, i)
	return count(p, s[1]) >= s[2]


static func points(p) -> int:
	var n := 0
	for i in range(SLOTS.size()):
		if slot_done(p, i):
			n += 10
	return n


static func add(p, key: String, n: int = 1) -> void:
	p.daily[key] = count(p, key) + n


static func claim_chest(p, i: int) -> bool:
	if i < 0 or i >= CHEST_POINTS.size() or p.daily_chests.has(i) or points(p) < CHEST_POINTS[i]:
		return false
	p.daily_chests.append(i)
	p.gems += CHEST_GEMS[i]
	return true


static func attend_ready(p) -> bool:
	return p.attend_day != p.day


static func attend_reward(p) -> Array:
	return ATTEND_CYCLE[p.attend_count % ATTEND_CYCLE.size()]


# 출석: 하루 한 번, 누적 출석 (빠져도 초기화 없음). 소환권 1장 = 다이아 100
static func claim_attend(p) -> bool:
	if not attend_ready(p):
		return false
	var r := attend_reward(p)
	p.gems += r[1] * (100.0 if r[0] == "소환권" else 1.0)
	p.attend_count += 1
	p.attend_day = p.day
	return true


# 하루가 바뀔 때: 오늘 미션 초기화. auto 이면 (치트 하루 종료) 그날 출석과 상자를 자동 수령
static func new_day(p, auto: bool) -> void:
	if auto:
		for i in range(CHEST_POINTS.size()):
			claim_chest(p, i)
	p.daily = {"login": 1}
	p.daily_chests = []
	if auto:
		claim_attend(p)
