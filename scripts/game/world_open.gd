# 월드 오픈 이벤트 (26 문서 6장). 새 월드(2+)에 처음 들어가면 7일 동안 미션 6개 + 완료 보상.
# 보상 근사: 등급 선택권·소환권은 다이아로 환산(1장 = 100), 월드 테마 스킨은 전투력 없음이라 칭호 표시만. 한계(차기): 월드 패키지(결제), 일차별 순차 해금(지금은 7일 안에 아무 순서)
class_name WorldOpen
extends RefCounted

const DAYS := 7
const GEMS := [0.0, 2000.0, 500.0, 2000.0, 500.0, 2000.0, 3000.0]   # 미션 보상 다이아. 첫 칸은 등급 선택권, 끝 칸은 모두 완료


# 첫 월드(새 게임의 첫 7일)의 미션. 보상은 위와 같고 목표만 7일에 맞게. [글, 집계 이름들, 목표]
const FIRST := [
	["스테이지 15000회 돌파", ["kill"], 15000], ["레이드·탑·원정 30회", ["raid", "tower", "exp"], 30], ["보스 250마리 처치", ["boss"], 250],
	["소환 800회", ["pulls"], 800], ["던전 소탕 45회", ["dungeon"], 45], ["승급 5회", ["promo"], 5]]


# 시즌마다 첫 7일에 열리는 이벤트. 보상은 위와 같고, 늦은 월드에서는 승급이 거의 없어 빠른 사냥으로
const SEASON := [
	["스테이지 3000회 돌파", ["kill"], 3000], ["레이드·탑·원정 20회", ["raid", "tower", "exp"], 20], ["보스 100마리 처치", ["boss"], 100],
	["소환 800회", ["pulls"], 800], ["던전 소탕 80회", ["dungeon"], 80], ["빠른 사냥 10회", ["qh"], 10]]


# 새 월드(2+). 사나흘이면 끝나게
const WORLD := [
	["스테이지 1500회 돌파", ["kill"], 1500], ["레이드·탑·원정 10회", ["raid", "tower", "exp"], 10], ["보스 50마리 처치", ["boss"], 50],
	["소환 400회", ["pulls"], 400], ["던전 소탕 40회", ["dungeon"], 40], ["빠른 사냥 5회", ["qh"], 5]]


static func goals(p) -> Array:
	return SEASON if p.wopen_season > 0 else FIRST if p.wopen_world == 1 else WORLD


static func key(p, i: int) -> String:   # 줄의 그림과 [이동]이 쓰는 집계 이름
	return goals(p)[i][1][0] if i < 6 else ""


static func title(p, i: int) -> String:
	return goals(p)[i][0] if i < 6 else "미션 모두 완료"


static func tick(p) -> void:   # 하루에 한 번. 다른 이벤트와 겹쳐 미뤄 둔 것을 엶
	if active(p):
		return
	if p.wopen_sdone <= p.season_idx:
		start_season(p)
	else:
		start(p, p.pool_world())


static func start_season(p) -> void:   # 새 시즌. 월드 이벤트가 열려 있으면 끝난 뒤에 (tick)
	if active(p):
		return
	p.wopen_sdone = p.season_idx + 1
	p.wopen_season = p.season_idx + 1
	p.wopen_day = p.day
	p.wopen_claimed = []
	p.wprog = {}


static func start(p, world: int) -> void:
	if world < 2 or world <= p.wopen_world:
		return
	if active(p) and p.wopen_season > 0 and not p.batch_cheat:   # 시즌 이벤트 중이면 끝난 뒤에 (tick)
		return
	if active(p) and not p.batch_cheat:   # 7일이 다 가기 전에 다음 월드로 가면 못 받은 것은 우편으로
		Mailbox.keep(p, "못 받은 보상", func():
			for i in range(GEMS.size()):
				claim(p, i))
	p.wopen_world = world
	p.wopen_season = 0
	p.wopen_day = p.day
	p.wopen_claimed = []
	p.wprog = {}


static func active(p) -> bool:
	return p.wopen_world >= 1 and p.day - p.wopen_day < DAYS


static func _n(p, key: String) -> int:
	return int(p.wprog.get(key, 0))


static func prog(p, i: int) -> Array:   # [지금, 목표] (화면 막대와 완료 판정이 같은 수를 쓰게)
	if i == 6:
		return [range(6).filter(func(k): return done(p, k)).size(), 6]
	var g: Array = goals(p)[i]
	return [mini(g[1].reduce(func(a, k): return a + _n(p, k), 0), g[2]), g[2]]


static func done(p, i: int) -> bool:
	var a := prog(p, i)
	return a[0] >= a[1]


static func claim(p, i: int) -> bool:
	if i < 0 or i >= GEMS.size() or not active(p) or p.wopen_claimed.has(i) or not done(p, i):
		return false
	p.wopen_claimed.append(i)
	p.gems += GEMS[i]
	if i == 0:
		p.bonus_tickets += 1
	return true
