# 월드 오픈 이벤트 (26 문서 6장). 새 월드(2+)에 처음 들어가면 7일 동안 미션 6개 + 완료 보상.
# 보상 근사: 등급 선택권·소환권은 다이아로 환산(1장 = 100), 월드 테마 스킨은 전투력 없음이라 칭호 표시만. 한계(차기): 월드 패키지(결제)
class_name WorldOpen
extends RefCounted

const DAYS := 7
const GEMS := [0.0, 2000.0, 500.0, 2000.0, 500.0, 2000.0, 3000.0]   # 미션 보상 다이아. 첫 칸은 등급 선택권, 끝 칸은 모두 완료


# 새 게임의 첫 7일. 하루에 한 줄씩 열리고, 지난 줄도 채울 수 있음. 목표는 그날쯤 닿는 것. [글, 집계 이름들, 목표]
const FIRST := [
	["승급 2회", ["promo"], 2], ["월드 2 도달", ["world"], 2], ["영웅 4명 편성", ["team"], 4],
	["던전 소탕 30회", ["dungeon"], 30], ["월드 3 도달", ["world"], 3], ["소환 1500회", ["pulls"], 1500]]
const FIRST_X := 1.5   # 도중에 열리던 2·3월드 이벤트의 몫


# 시즌마다 첫 7일에 열리는 이벤트. 보상은 위와 같고, 늦은 월드에서는 승급이 거의 없어 빠른 사냥으로. 돌파와 보스는 환생한 주에만 채워져 반복 사냥도 세는 처치와 돌발 이벤트로
const SEASON := [
	["몬스터 5000마리 처치", ["kill", "hunt"], 5000], ["레이드·탑·원정 20회", ["raid", "tower", "exp"], 20], ["돌발 이벤트 15회", ["events"], 15],
	["소환 800회", ["pulls"], 800], ["던전 소탕 80회", ["dungeon"], 80], ["빠른 사냥 10회", ["qh"], 10]]


# 새 월드(2+). 사나흘이면 끝나게
const WORLD := [
	["몬스터 2500마리 처치", ["kill", "hunt"], 2500], ["레이드·탑·원정 10회", ["raid", "tower", "exp"], 10], ["돌발 이벤트 10회", ["events"], 10],
	["소환 400회", ["pulls"], 400], ["던전 소탕 40회", ["dungeon"], 40], ["빠른 사냥 5회", ["qh"], 5]]


static func gem(p, i: int) -> float:   # 새 월드는 뒤로 갈수록 드물어 보상도 커짐
	return GEMS[i] * (1.0 if p.wopen_season > 0 or p.batch_cheat else FIRST_X if first(p) else world_x(p.wopen_world))


static func first(p) -> bool:   # 신규 모험단 7일
	return p.wopen_world == 1 and p.wopen_season == 0


static func locked(p, i: int) -> bool:
	return first(p) and i < 6 and p.day - p.wopen_day < i


static func world_x(w: int) -> float:
	return 1.0 + 0.5 * maxi(w - 2, 0)


static func goals(p) -> Array:
	return SEASON if p.wopen_season > 0 else FIRST if first(p) else WORLD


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
	if active(p) and (p.wopen_season > 0 or first(p)) and not p.batch_cheat:   # 시즌이나 신규 이벤트 중이면 끝난 뒤에 (tick)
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
	return p.pool_world() if key == "world" else Companions.party(p).size() if key == "team" else int(p.wprog.get(key, 0))


static func prog(p, i: int) -> Array:   # [지금, 목표] (화면 막대와 완료 판정이 같은 수를 쓰게)
	if i == 6:
		return [range(6).filter(func(k): return done(p, k)).size(), 6]
	var g: Array = goals(p)[i]
	return [mini(g[1].reduce(func(a, k): return a + _n(p, k), 0), g[2]), g[2]]


static func done(p, i: int) -> bool:
	if locked(p, i):
		return false
	var a := prog(p, i)
	return a[0] >= a[1]


static func claim(p, i: int) -> bool:
	if i < 0 or i >= GEMS.size() or not active(p) or p.wopen_claimed.has(i) or not done(p, i):
		return false
	p.wopen_claimed.append(i)
	p.gems += gem(p, i)
	if i == 0:
		p.bonus_tickets += 1
	return true
