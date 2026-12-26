# Added: 월드 오픈 이벤트 (26 문서 6장). 새 월드(2+)에 처음 들어가면 7일 동안 미션 6개 + 완료 보상.
# 보상 근사: 등급 선택권·소환권은 다이아로 환산(1장 = 100), 월드 테마 스킨은 전투력 없음이라 칭호 표시만. 한계(차기): 월드 패키지(결제), 일차별 순차 해금(지금은 7일 안에 아무 순서)
class_name WorldOpen
extends RefCounted

const DAYS := 7
# [글, 보상 다이아]
const MISSIONS := [
	# Removed: ["새 월드 50스테이지 돌파 (등급 선택권 1장)", 0.0],
	["새 월드 50스테이지 돌파", 0.0],   # Modified: C-42 — 글 줄임
	# Removed: ["해금 콘텐츠 1회 이용 (레이드·탑·원정)", 2000.0],
	["레이드·탑·원정 1회", 2000.0],   # Modified: C-42 — 글 줄임
	["보스 10마리 처치", 500.0],
	["소환 100회", 2000.0],
	["던전 소탕 3회", 500.0],
	["승급 1회 또는 탑 5층", 2000.0],
	# Removed: ["1~6 모두 완료 → 월드 테마 스킨", 0.0],
	# Removed: ["월드 미션 모두 완료", 0.0],   # Modified: C-42 — 글 줄임
	["월드 미션 모두 완료", 3000.0],   # Modified: C-187 — "칭호"라고 적혀 있었지만 아무것도 주지 않던 것
]


# Added: C-535 — 첫 월드(새 게임의 첫 7일)의 미션. 보상은 위와 같고 목표만 7일에 맞게. [글, 집계 이름들, 목표]
const FIRST := [
	["스테이지 15000회 돌파", ["kill"], 15000], ["레이드·탑·원정 30회", ["raid", "tower", "exp"], 30], ["보스 250마리 처치", ["boss"], 250],
	["소환 800회", ["pulls"], 800], ["던전 소탕 45회", ["dungeon"], 45], ["승급 5회", ["promo"], 5]]


static func title(p, i: int) -> String:   # Added: C-535
	return FIRST[i][0] if p.wopen_world == 1 and i < FIRST.size() else MISSIONS[i][0]


static func start(p, world: int) -> void:
	if world < 2 or world <= p.wopen_world:
		return
	if active(p) and not p.batch_cheat:   # Added: C-535 — 7일이 다 가기 전에 다음 월드로 가면 못 받은 것은 우편으로
		Mailbox.keep(p, "못 받은 보상", func():
			for i in range(MISSIONS.size()):
				claim(p, i))
	p.wopen_world = world
	p.wopen_day = p.day
	p.wopen_claimed = []
	p.wprog = {}


static func active(p) -> bool:
	return p.wopen_world >= 1 and p.day - p.wopen_day < DAYS   # Modified: C-535 — 첫 월드도 (2)


static func _n(p, key: String) -> int:
	return int(p.wprog.get(key, 0))


# Removed: static func done(p, i: int) -> bool:
# Removed: 	match i:
# Removed: 		0: return _n(p, "kill") >= 50
# Removed: 		1: return _n(p, "raid") + _n(p, "tower") + _n(p, "exp") >= 1
# Removed: 		2: return _n(p, "boss") >= 10
# Removed: 		3: return _n(p, "pulls") >= 100
# Removed: 		4: return _n(p, "dungeon") >= 3
# Removed: 		5: return _n(p, "promo") >= 1 or _n(p, "tower") >= 5
# Removed: 		6:
# Removed: 			for k in range(6):
# Removed: 				if not p.wopen_claimed.has(k):
# Removed: 					return false
# Removed: 			return true
# Removed: 	return false
static func prog(p, i: int) -> Array:   # Added: C-42 — [지금, 목표] (화면 막대와 완료 판정이 같은 수를 쓰게)
	var c := 0
	var m := 1
	if p.wopen_world == 1 and i < FIRST.size():   # Added: C-535
		m = FIRST[i][2]
		return [mini(FIRST[i][1].reduce(func(a, k): return a + _n(p, k), 0), m), m]
	match i:
		0: c = _n(p, "kill"); m = 50
		1: c = _n(p, "raid") + _n(p, "tower") + _n(p, "exp")
		2: c = _n(p, "boss"); m = 10
		3: c = _n(p, "pulls"); m = 100
		4: c = _n(p, "dungeon"); m = 3
		5:
			m = 5   # 승급 1회면 바로 완료
			c = 5 if _n(p, "promo") >= 1 else _n(p, "tower")
		# Removed: 6: c = range(6).filter(func(k): return p.wopen_claimed.has(k)).size(); m = 6
		6: c = range(6).filter(func(k): return done(p, k)).size(); m = 6   # Modified: C-112 — 다 끝냈는데 받기 전이라 0 / 6 으로 보이던 것
	return [mini(c, m), m]


static func done(p, i: int) -> bool:   # Modified: C-42
	var a := prog(p, i)
	return i >= 0 and i < MISSIONS.size() and a[0] >= a[1]


static func claim(p, i: int) -> bool:
	if i < 0 or i >= MISSIONS.size() or not active(p) or p.wopen_claimed.has(i) or not done(p, i):
		return false
	p.wopen_claimed.append(i)
	p.gems += MISSIONS[i][1]
	if i == 0:
		p.bonus_tickets += 1   # Modified: 1일차 보상은 다이아 환산이 아니라 실제 등급 선택권 (10 문서 4장)
	return true
