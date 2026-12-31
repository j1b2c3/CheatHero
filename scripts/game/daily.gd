# 출석부·일일 미션 (13 문서 4~5장, data/attendance.csv · missions.csv). 상태는 PlayerGame, 규칙은 여기.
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
	["돌발 이벤트 1회", "events", 1],
	["빠른 사냥 1회", "qh", 1],
	["일일 상점 상자 받기", "dshop", 1],
	["원정 보상 받기", "exp", 1],   # 2-0 해금 전에는 골드 강화 60회로 바뀜 (아래 slot_info)
	["환생 또는 기록 갱신 1회", "record", 1],
]
const CHEST_POINTS := [20, 40, 60, 80, 100]
const CHEST_GEMS := [450.0, 550.0, 650.0, 750.0, 900.0]   # 길드 상점의 하루 다이아 300을 옮김 / 광고에서 줄인 다이아의 일부를 미션으로
const ATTEND_CYCLE := [["tk_2", 2.0], ["cur_gold", 4.0], ["tk_0", 6.0], ["cur_stone", 1.0], ["tk_4", 8.0], ["mat_2", 4.0], ["tk_2", 40.0]]
const ATTEND_BATCH := [200.0, 300.0, 400.0, 500.0, 500.0, 700.0, 3000.0]   # 압축 시뮬레이션은 옛 값 (파이썬 모델과 같게)


const ATTEND_HERO := "c34"   # 별빛 궁수 아린
const ATTEND_SR := ["c24", "c26", "c22", "c27", "c21", "c23", "c25", "c28"]   # 넷째 날과 둘째 주 넷째 날에 없는 영웅부터 한 명씩
const ATTEND_SR_DAYS := [4, 11]


static func attend_hero(p, n: int) -> String:   # n번째 출석에 오는 영웅. 받기 전에 물어야 함
	if n == ATTEND_CYCLE.size():
		return ATTEND_HERO
	return (ATTEND_SR.filter(func(id): return not Companions.owned(p, id)) + [ATTEND_SR[0]])[0] if n in ATTEND_SR_DAYS else ""


static func slot_info(p, i: int) -> Array:
	var s: Array = SLOTS[i]
	if i == 8 and int(p.daily.get("best0", 0)) < 2000:   # 원정이 열리기 전 대체 칸. 하루 도중에 바뀌면 채운 점수가 사라지므로 하루를 시작할 때의 기록으로
		return ["스테이지 300개 돌파", "kill", 300]
	if int(p.daily.get("best0", 0)) >= Formulas.STAGES * 4:   # 5월드부터 환생한 날이 아니면 보스는 하루 몇 마리, 골드 강화는 구매자가 며칠에 한 번
		return ["레이드 1회 도전", "raid", 1] if i == 1 else ["몬스터 300마리 처치", "mon", 300] if i == 3 else ["주간 이벤트 1회", "wev", 1] if i == 9 else s   # 막히면 기록도 환생도 며칠에 한 번
	return s


static func count(p, key: String) -> int:
	if key == "wev":
		return count(p, "spin") + count(p, "dice") + count(p, "bingo")
	return int(p.daily.get(key, 0)) + (count(p, "kill") + count(p, "hunt") if key == "mon" else 0)   # 돌파와 반복 사냥을 더한 수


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
	p.weekly[key] = int(p.weekly.get(key, 0)) + n
	p.wprog[key] = int(p.wprog.get(key, 0)) + n   # 월드 오픈 이벤트 집계
	Tutorial.count(p, key, n)   # 가이드 퀘스트 집계


# 주간 미션 8칸 (칸마다 15포인트, 상자 30·60·90·120 → 다이아 500·700·800·1,000). 미구현 칸은 대체 칸으로 고정
const WSLOTS := [
	["일일 미션 100점 5일", "boxdays", 5],
	["소환 500회", "pulls", 500],
	["승급 1회", "promo", 1],
	["레이드 3회 도전", "raid", 3],
	["무한의 탑 5층 오르기", "tower", 5],
	["보스 50마리 처치", "boss", 50],
	["골드 강화 100회", "upg", 100],
	["돌발 이벤트 7회", "events", 7],
]
const WCHEST_POINTS := [30, 60, 90, 120]
const WCHEST_GEMS := [2000.0, 2500.0, 3300.0, 4200.0]   # 리그 주간 정산(한 주 약 8,000)을 옮김 / 길드 주간 우편을 옮김


static func wslot_info(p, i: int) -> Array:
	var s: Array = WSLOTS[i]
	var b := int(p.weekly.get("best0", 0))   # 한 주를 시작할 때의 기록
	if i == 3 and b < 1000:
		return ["던전 소탕 7회", "dungeon", 7]
	if (i == 4 and b < 3000) or (i == 2 and b >= Formulas.STAGES * 4):   # 5월드부터는 승급이 몇 주에 한 번이라 120점을 채울 수 없음
		return ["빠른 사냥 10회", "qh", 10]
	if i == 4 and b >= Formulas.STAGES * 4:   # 막힌 뒤에는 몇 주 동안 한 층도 못 오름
		return ["던전 소탕 30회", "dungeon", 30]
	if b >= Formulas.STAGES * 4:
		return ["몬스터 3000마리 처치", "mon", 3000] if i == 5 else ["원정 10회 완료", "exp", 10] if i == 6 else s
	return s


static func wcount(p, key: String) -> int:
	return int(p.weekly.get(key, 0)) + (wcount(p, "kill") + wcount(p, "hunt") if key == "mon" else 0)


static func wslot_done(p, i: int) -> bool:
	var s := wslot_info(p, i)
	return wcount(p, s[1]) >= s[2]


static func wpoints(p) -> int:
	var n := 0
	for i in range(WSLOTS.size()):
		if wslot_done(p, i):
			n += 15
	return n


static func claim_wchest(p, i: int) -> bool:
	if i < 0 or i >= WCHEST_POINTS.size() or p.weekly_chests.has(i) or wpoints(p) < WCHEST_POINTS[i]:
		return false
	p.weekly_chests.append(i)
	p.gems += WCHEST_GEMS[i]
	return true


# 주간 처치 레이스 (25 문서 3장). 처치 = 스테이지 클리어 수, 구간 7개(문서 1만~30만의 1/10 근사), 봇 순위표·고등급 상자는 차기
const RACE_KILLS := [1000, 3000, 6000, 10000, 15000, 22000, 30000]
const RACE_GEMS := [150.0, 200.0, 250.0, 300.0, 350.0, 350.0, 400.0]


# 주간 소환 레이스 (장르 공통). 칸 번호는 처치 칸 뒤에 이어짐
const RACE_PULLS := [300, 1000, 2000, 3000, 10000, 30000, 60000]
const RACE_PULL_GEMS := [800.0, 1500.0, 1500.0, 1500.0, 1e4, 2e4, 3e4]


static func race_row(p, i: int) -> Array:   # [집계 이름, 필요한 수, 다이아]
	var k := i - RACE_KILLS.size()
	return ["kill", RACE_KILLS[i] * (2 if p.day <= 7 else 1), RACE_GEMS[i]] if k < 0 else ["pulls", RACE_PULLS[k], RACE_PULL_GEMS[k]]


static func race_n(p, key: String) -> int:   # 처치는 돌파(kill)와 막혀서 되풀이한 사냥(hunt)을 더함
	return wcount(p, "mon" if key == "kill" else key)


static func race_can(p, i: int) -> bool:
	return not p.race_claimed.has(i) and race_n(p, race_row(p, i)[0]) >= race_row(p, i)[1]


static func claim_race(p, i: int) -> bool:
	if not race_can(p, i):
		return false
	p.race_claimed.append(i)
	p.gems += race_row(p, i)[2]
	return true


# 룰렛 → 주사위 → 빙고가 한 주에 하나씩 돌아가며 열림. 어느 주나 셋을 함께 열던 때의 한 주 몫(다이아로 약 11,200)과 비슷함
static func week_event(p) -> int:   # 0 룰렛, 1 주사위, 2 빙고
	return week_of(p, p.day) % 3


# 주간 행운 룰렛 (25 문서 3장). 하루 2회, 한 주에 10회 돌리면 완주 상자. 보상표·완주 상자는 근사, 황금 룰렛 결제는 없음
const ROULETTE := [["cur_gem", 300.0], ["cur_gold", 6.0], ["cur_gem", 600.0], ["cur_stone", 1.5], ["cur_gem", 1200.0], ["cur_gold", 12.0], ["cur_gem", 3000.0], ["mat_2", 6.0]]
const ROULETTE_DAILY := 2
const ROULETTE_GOAL := 10
const ROULETTE_BOX := 3000.0


const STONE_GEMS := 400.0   # 승급석 하루 몫 대신


static func gift(p, it: Array) -> Array:   # [그림, 다이아·시간·일·횟수] → [그림, 실제로 받는 양]
	match it[0]:
		"cur_gold": return [it[0], gold_hours(p, it[1])]
		"cur_stone":   # 쓸 곳 없이 쌓였으면 다이아로
			return ["cur_gem", STONE_GEMS * it[1]] if p.stones_rich() else [it[0], ceilf(CheatModel.stone_per_day(p.tier) * it[1])]
		"cur_gem", "tk_0", "tk_2", "tk_4": return it
	return [it[0], maxf(Dungeons.rewards(p, 1)[2][1], 15.0) * it[1]]


const EV_POINTS := 60   # 하루 횟수 가운데 마지막 하나는 일일 미션 60점에서


static func ev_bonus(p) -> bool:
	return points(p) >= EV_POINTS


static func _tries(p, k: int, key: String, daily: int) -> int:
	return maxi(daily - int(not ev_bonus(p)) - count(p, key), 0) if week_event(p) == k else 0


static func roulette_left(p) -> int:
	return _tries(p, 0, "spin", ROULETTE_DAILY)


# 멈춘 칸을 돌려준다. 횟수가 없으면 -1
static func spin_roulette(p) -> int:
	if roulette_left(p) <= 0:
		return -1
	var slot: int = p._rng.randi() % ROULETTE.size()
	Passes._give(p, gift(p, ROULETTE[slot]))
	add(p, "spin")
	if wcount(p, "spin") == ROULETTE_GOAL:   # 완주 상자는 한 주에 한 번
		p.gems += ROULETTE_BOX
	return slot


# 주간 주사위 보드 (25 문서 3장). 하루 주사위 3개, 칸 20개, 던질 때마다 다이아 평균 300, 한 바퀴(20칸) 넘으면 완주 상자(다이아) 한 번. 주 단위 초기화(weekly 재사용), 유료 주사위는 없음
const DICE_DAILY := 3
const DICE_TILES := 20
const DICE_BOX := [1000.0, 1500.0, 2500.0]   # 바퀴마다. 한 주 21번이면 세 바퀴 반쯤
const DICE_GEMS := [240.0, 240.0, 600.0, 240.0, 0.0, 240.0, 600.0, 240.0, 240.0, 0.0, 240.0, 600.0, 240.0, 240.0, 0.0, 240.0, 600.0, 240.0, 240.0, 720.0]   # 0 인 칸은 DICE_GIFT, 평균 300
const DICE_GIFT := {5: ["cur_gold", 8.0], 10: ["cur_stone", 2.0], 15: ["mat_2", 4.0]}


static func dice_gift(p, tile: int) -> Array:   # 그 칸에서 받는 것 [그림, 양]
	return gift(p, DICE_GIFT.get(tile, ["cur_gem", DICE_GEMS[tile - 1]]))


static func dice_box(from: int, to: int) -> float:   # 이번에 넘은 바퀴의 완주 상자
	var lap := from / DICE_TILES
	return DICE_BOX[lap] if to / DICE_TILES > lap and lap < DICE_BOX.size() else 0.0


static func dice_left(p) -> int:
	return _tries(p, 1, "dice", DICE_DAILY)


static func dice_pos(p) -> int:
	return dice_tile(wcount(p, "dicepos"))


static func dice_tile(n: int) -> int:   # 이번 주에 간 칸 수 → 말판 칸 (0 은 출발)
	return 0 if n <= 0 else (n - 1) % DICE_TILES + 1


# 던진 눈을 돌려준다. 주사위가 없으면 0
static func roll_dice(p) -> int:
	if dice_left(p) <= 0:
		return 0
	var n: int = 1 + p._rng.randi() % 6
	var before := wcount(p, "dicepos")
	add(p, "dice")
	p.weekly["dicepos"] = wcount(p, "dicepos") + n
	Passes._give(p, dice_gift(p, dice_pos(p)))
	p.gems += dice_box(before, wcount(p, "dicepos"))
	return n


# 주간 빙고 (25 문서 3장). 5x5 판, 하루 칸 4개 열기(무료), 완성한 줄마다 펫 소환권, 줄 5개 완성 시 완주 상자(다이아). 열린 칸은 weekly["bingocells"] 에 저장(주 초기화), 칸 열기권 결제는 없음
const BINGO_DAILY := 4   # 하루 빠져도 24칸
const BINGO_LINE_TK := 8
const BINGO_BOX := 2000.0


static func bingo_lines(cells: Array) -> int:
	return bingo_done(cells).size()


static func bingo_done(cells: Array) -> Array:   # 완성한 줄 목록 (빙고 창이 선을 그음)
	var lines: Array = [[0, 6, 12, 18, 24], [4, 8, 12, 16, 20]]
	for r in range(5):
		lines.append(range(r * 5, r * 5 + 5))
		lines.append(range(r, 25, 5))
	return lines.filter(func(l): return l.all(func(c): return cells.has(c)))


static func bingo_cells(p) -> Array:
	return p.weekly.get("bingocells", [])


static func bingo_left(p) -> int:
	return _tries(p, 2, "bingo", BINGO_DAILY)


static func open_bingo(p, i: int) -> bool:
	var cells := bingo_cells(p).duplicate()
	if i < 0 or i >= 25 or cells.has(i) or bingo_left(p) <= 0:
		return false
	var before := bingo_lines(cells)
	cells.append(i)
	p.weekly["bingocells"] = cells
	add(p, "bingo")
	var after := bingo_lines(cells)
	p.give_tk(3, (after - before) * BINGO_LINE_TK)
	if before < 5 and after >= 5:
		p.gems += BINGO_BOX
	return true


static func week_of(p, d: int) -> int:
	return (d - 1) / 7


# 이번 주(주간 초기화)가 끝나기까지 남은 게임 날짜 (오늘 포함)
static func week_days_left(p) -> int:
	return 7 - (p.day - 1) % 7


static func claim_chest(p, i: int) -> bool:
	if i < 0 or i >= CHEST_POINTS.size() or p.daily_chests.has(i) or points(p) < CHEST_POINTS[i]:
		return false
	p.daily_chests.append(i)
	p.gems += CHEST_GEMS[i]
	var mn := maxf(5.0, floorf(Dungeons.mat_run(p) / Options.mat_gain(p) / 4.0))
	Options.add_mat(p, 3, mn)   # 펫 먹이 (펫 초월)
	Options.add_mat(p, 0 if i == 1 else i, mn)   # 상자마다 한 종류
	p.runes += 3.0
	if i == CHEST_POINTS.size() - 1:
		p.weekly["boxdays"] = int(p.weekly.get("boxdays", 0)) + 1   # 100점 상자를 연 날
	return true


static func attend_ready(p) -> bool:
	return p.attend_day != p.day


static func attend_reward(p) -> Array:   # [그림, 실제로 받는 양] (2배는 빼고)
	var i: int = p.attend_count % ATTEND_CYCLE.size()
	return ["cur_gem", ATTEND_BATCH[i]] if p.batch_cheat else gift(p, ATTEND_CYCLE[i])


static func attend_item(p, i: int) -> Array:
	var r := gift(p, ATTEND_CYCLE[i])
	var x2: bool = Ads.skip(p) and (i != int(p.attend_count) % ATTEND_CYCLE.size() or not attend_ready(p) or Ads.left(p, "attend") > 0)
	return [r[0], r[1] * (2.0 if x2 else 1.0)]


# 출석: 하루 한 번, 누적 출석 (빠져도 초기화 없음)
static func claim_attend(p) -> bool:
	if not attend_ready(p):
		return false
	if Ads.skip(p) and Ads.left(p, "attend") > 0:   # 광고 제거를 샀으면 어디서 받든 2배 (watch 가 횟수를 먼저 쓰고 다시 부르므로 한 번만)
		return Ads.watch(p, "attend")
	Passes._give(p, attend_reward(p))
	p.attend_count += 1
	var hid := attend_hero(p, p.attend_count)
	if hid != "" and not p.batch_cheat:   # 첫 7일을 채우면 SSR, 4일째와 11일째에 SR 영웅. 무과금은 9~13일째에 새 영웅이 없었음
		Companions.grant(p, hid, 1)
	if p.attend_count % 28 == 0:
		p.bonus_tickets += 1   # 출석 28일차는 등급 선택권 1장 (10 문서 4장)
	p.attend_day = p.day
	return true


# 접속 선물 (상용 공통) — 오늘 화면을 켜 둔 시간 5·10·20·30분마다 다이아. daily 사전에 저장되어 날마다 초기화
# 실제 화면 시간만 셈(game_ui 가 호출) — 압축 시뮬레이션·자리 비움엔 쌓이지 않음
const GIFT_MIN := [10, 30]
const GIFT_GEMS := [350.0, 550.0]   # 채굴장의 다이아를 옮김


static func online_tick(p, dt: float) -> void:
	p.daily["online"] = float(p.daily.get("online", 0.0)) + dt


# 다음 선물까지 남은 초 (0 이하면 받을 수 있음, -1 이면 오늘 다 받음)
static func gift_wait(p) -> float:
	var n := int(p.daily.get("gift", 0))
	if n >= GIFT_MIN.size():
		return -1.0
	if p.daily.has("eve"):   # 저녁에 다시 켜면 기다리지 않음
		return 0.0
	return maxf(GIFT_MIN[n] * 60.0 - float(p.daily.get("online", 0.0)), 0.0)


static func gift_gems(p) -> float:   # 지금 받을 접속 선물의 다이아 (저녁에는 남은 것을 한 번에)
	var n := int(p.daily.get("gift", 0))
	return GIFT_GEMS.slice(n, GIFT_GEMS.size() if p.daily.has("eve") else n + 1).reduce(func(a, b): return a + b, 0.0)


static func claim_gift(p) -> float:
	if gift_wait(p) != 0.0:
		return 0.0
	var n := int(p.daily.get("gift", 0))
	p.gems += GIFT_GEMS[n]
	Options.add_mat(p, 4, maxf(20.0, floorf(Dungeons.mat_run(p) / Options.mat_gain(p))))   # 채굴장의 보석
	p.daily["gift"] = n + 1
	return GIFT_GEMS[n]


# 하루가 바뀔 때: 오늘 미션 초기화. auto 이면 (치트 하루 종료) 그날 출석과 상자를 자동 수령
# 빠른 사냥 (방치형 공통 — 지금 스테이지 사냥 2시간치 골드를 즉시). 하루 무료 2회 + 다이아 100·200·…·500 (최대 7회)
const QH_SEC := 7200.0
const QH_FREE := 2
const QH_MAX := 7


static func qh_free(p) -> int:   # VIP 5·15 에서 한 번씩 더
	return QH_FREE + int(p.vip_sum("hunt"))


static func qh_used(p) -> int:
	return int(p.daily.get("qh", 0))


static func qh_cost(p) -> float:   # 다음 빠른 사냥 다이아 (무료면 0, 다 썼으면 -1)
	var u := qh_used(p)
	if u >= QH_MAX:
		return -1.0
	return 0.0 if u < qh_free(p) else 100.0 * (u - qh_free(p) + 1)


static func quick_hunt(p) -> float:   # 받은 골드 (못 하면 -1)
	var c := qh_cost(p)
	if c < 0.0 or p.gems < c:
		return -1.0
	p.gems -= c
	add(p, "qh")
	var before: float = p.gold
	p._farm_gold(QH_SEC, true)
	p.gold += (p.gold - before) * (Codex.eff(p, 21) - 1.0)
	p.give_idle(p.idle_items(QH_SEC / 3600.0))   # 방치 보상과 같은 재료
	return p.gold - before


# 일일 상점 (방치형 공통 — 매일 초기화되는 무료 상자 + 다이아 특가). [이름, 다이아, 종류(gems = 다이아 받기 / mats 번호), 수량]
const SHOP := [["무료 다이아 상자", 0.0, "gems", 50.0], ["단조석 20", 150.0, 0, 20.0], ["영혼석 15", 250.0, 2, 15.0], ["펫 먹이 20", 150.0, 3, 20.0], ["보석 20", 150.0, 4, 20.0], ["골드 4시간", 150.0, "gold", 4.0]]


static func shop_bought(p, i: int) -> bool:
	return int(p.daily.get("ds%d" % i, 0)) > 0


# 단조석·보석은 전용 장비 제작(1회)에만 쓰여, 만든 뒤엔 골드 주머니로 바꿔 팖
static func shop_item(p, i: int) -> Array:
	var it: Array = SHOP[i]
	# 재료는 이제 영웅 강화에 계속 쓰임
	if it[2] is int:   # 재료 칸은 강화 던전 한 번 몫까지 늘어남 (값은 그대로)
		var n := maxf(it[3], floorf(Dungeons.mat_run(p) * it[3] / 20.0))
		return ["%s %s" % [str(it[0]).get_slice(" 20", 0).get_slice(" 15", 0), NumFmt.korean(n)], it[1], it[2], n]
	return it


static func gold_hours(p, h: float) -> float:   # 지금 사냥 속도로 h 시간분 골드 (교환소 골드 주머니와 같은 식)
	var pg: int = p.farm_stage()
	var per: float = CheatModel.stage_seconds(maxf(p.cp() * p.ad_buff() / (Formulas.req_cp(pg) * p.wall(pg)), 0.01), pg, p.speed())
	return h * 3600.0 / per * Training.income(pg) * p.gold_mult(true)


# 오늘의 할인: 소환권, 강화 재료, 골드나 룬 가운데 하루에 하나. 정가의 60%
const DEAL_OFF := 0.6
const DEAL_TK := 40
const DEAL_RUNS := 10.0   # 강화 던전 몇 번 몫


static func deals(p) -> Array:   # [[그림, 양, 값], …]
	var ts := [2, 0, 4].filter(func(s): return Ads.sys_open(p, s))
	var m: Array = [SHOP[1], SHOP[2], SHOP[3], SHOP[4]][p.day % 4]
	var out := []
	if not ts.is_empty():
		out.append(["tk_%d" % ts[p.day % ts.size()], float(DEAL_TK), DEAL_TK * PlayerGame.PULL_GEMS * DEAL_OFF])
	out.append(["mat_%d" % m[2], floorf(maxf(Dungeons.mat_run(p), 20.0) * DEAL_RUNS), roundf(m[1] * 20.0 / m[3] * DEAL_RUNS * DEAL_OFF / 100.0) * 100.0])
	if p.day % 2 == 0:
		out.append(["cur_gold", gold_hours(p, 24.0), 24.0 / SHOP[5][3] * SHOP[5][1] * DEAL_OFF])
	else:
		out.append(["rune", floorf(float(Dungeons.rewards(p, 1)[1][1]) * DEAL_RUNS), SHOP[1][1] * DEAL_RUNS * DEAL_OFF])
	return out


static func deal_open(p) -> bool:
	return p.day >= 2


static func deal_new(p) -> bool:   # 오늘 아직 안 본 할인
	return deal_open(p) and not p.daily.has("deal") and not p.daily.has("deal_seen") and deals(p).any(func(d): return p.gems >= d[2])


static func deal_buy(p, i: int) -> bool:
	var d: Array = deals(p)[i]
	if not deal_open(p) or p.daily.has("deal") or p.gems < d[2]:
		return false
	p.gems -= d[2]
	p.daily["deal"] = i
	Passes._give(p, [d[0], d[1]])
	return true


static func shop_cost(p) -> float:   # 오늘 남은 칸을 모두 사는 값
	return range(SHOP.size()).reduce(func(c, k): return c + (0.0 if shop_bought(p, k) else float(shop_item(p, k)[1])), 0.0)


static func shop_buy(p, i: int) -> bool:
	var it: Array = shop_item(p, i)
	if shop_bought(p, i) or p.gems < float(it[1]):
		return false
	p.gems -= float(it[1])
	p.daily["ds%d" % i] = 1
	add(p, "dshop")   # 일일 미션 집계
	if str(it[2]) == "gems":
		p.gems += float(it[3])
	elif str(it[2]) == "gold":
		p.gold += gold_hours(p, float(it[3]))
	else:
		p.mats[int(it[2])] = float(p.mats[int(it[2])]) + float(it[3])
	return true


static func claim_left(p) -> void:   # 날·주·월드 이벤트가 끝날 때 채워 두고 못 받은 것
	for i in range(CHEST_POINTS.size()):
		claim_chest(p, i)
	while gift_wait(p) == 0.0:
		claim_gift(p)
	if week_of(p, p.day + 1) != week_of(p, p.day):
		for i in range(WCHEST_POINTS.size()):
			claim_wchest(p, i)
		for i in range(RACE_KILLS.size() + RACE_PULLS.size()):
			claim_race(p, i)
	if p.day + 1 - p.wopen_day >= WorldOpen.DAYS:
		for i in range(WorldOpen.GEMS.size()):
			WorldOpen.claim(p, i)
	if Rift.active(p) and Rift.days_left(p) <= 1:
		Rift.claim_all(p)


static func new_day(p, auto: bool) -> void:
	if auto:
		for i in range(CHEST_POINTS.size()):
			claim_chest(p, i)
	if week_of(p, p.day + 1) != week_of(p, p.day):   # 주가 바뀜: 남은 주간 상자 자동 수령 후 초기화 (day 는 호출 직후 +1)
		if auto:
			for i in range(WCHEST_POINTS.size()):
				claim_wchest(p, i)
		p.weekly = {"best0": p.best}
		p.weekly_chests = []
		p.race_claimed = []   # 처치 레이스 초기화
	p.daily = {"login": 1, "best0": p.best, "cp0": p.cp()}
	p.daily_chests = []
	if auto:
		claim_attend(p)
