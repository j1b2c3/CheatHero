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
	# Removed: ["돌발 이벤트 2회 처리", "events", 2],
	["돌발 이벤트 2회", "events", 2],   # Modified: C-257
	# Removed: ["보스 20마리 처치 (광고 대체)", "boss", 20],
	# Removed: ["소환 60회 (월드 보스 대체)", "pulls", 60],
	["빠른 사냥 1회", "qh", 1],   # Modified: 루프 16회차 — 개발용 "(… 대체)" 칸을 실제 콘텐츠로 (장르 공통 일일 미션)
	["일일 상점 상자 받기", "dshop", 1],
	["원정 보상 받기", "exp", 1],   # 2-0 해금 전에는 골드 강화 60회로 바뀜 (아래 slot_info)
	["환생 또는 기록 갱신 1회", "record", 1],
]
const CHEST_POINTS := [20, 40, 60, 80, 100]
# Removed: const CHEST_GEMS := [200.0, 250.0, 300.0, 350.0, 400.0]
const CHEST_GEMS := [450.0, 550.0, 650.0, 750.0, 900.0]   # Modified: P-25 — 길드 상점의 하루 다이아 300을 옮김   # Modified: P-3 — 광고에서 줄인 다이아의 일부를 미션으로
# Removed: const ATTEND_CYCLE := [["다이아", 200.0], ["소환권", 5.0], ["다이아", 300.0], ["소환권", 5.0], ["다이아", 400.0], ["소환권", 7.0], ["소환권", 30.0]]
# Modified: C-463 — 이레 내내 다이아뿐이던 것 → 2일 골드(시간)·4일 승급석(일)·6일 동료 재료(던전 횟수). 다이아 합 5600 은 그대로, 7일차에 몰아줌
const ATTEND_CYCLE := [["cur_gem", 200.0], ["cur_gold", 4.0], ["cur_gem", 600.0], ["cur_stone", 1.0], ["cur_gem", 800.0], ["mat_2", 4.0], ["cur_gem", 4000.0]]
const ATTEND_BATCH := [200.0, 300.0, 400.0, 500.0, 500.0, 700.0, 3000.0]   # Added: C-463 — 압축 시뮬레이션은 옛 값 (파이썬 모델과 같게)
# Removed: const ATTEND_CYCLE := [["다이아", 200.0], ["다이아", 300.0], ["다이아", 400.0], ["다이아", 500.0], ["다이아", 500.0], ["다이아", 700.0], ["다이아", 3000.0]]   # Modified: C-372 — 500 다음 날 300 으로 줄던 순서 → 날이 갈수록 큼 (합은 같음)
# Removed: const ATTEND_CYCLE := [["다이아", 200.0], ["다이아", 500.0], ["다이아", 300.0], ["다이아", 500.0], ["다이아", 400.0], ["다이아", 700.0], ["다이아", 3000.0]]   # Modified: C-73 — 소환권이라 적고 다이아(1장 = 100)를 주던 칸을 실제로 주는 것으로


const ATTEND_HERO := "c34"   # Added: C-430 — 별빛 궁수 아린


static func slot_info(p, i: int) -> Array:
	var s: Array = SLOTS[i]
	if i == 8 and p.best < 2000:   # 원정이 열리기 전 대체 칸
		# Removed: return ["골드 강화 60회", "upg", 60]   (2번 칸 "골드 강화 30회"와 같은 집계)
		return ["스테이지 300개 돌파", "kill", 300]   # Modified: 루프 39회차 — 겹치지 않는 대체 칸 (장르 공통 "몬스터 처치" 미션)
	# C-211 — 길·시련 없앰
	# Removed: if i == 5 and p.path == "idle":   # Added: C-169 — 방치의 길은 돌발 이벤트가 없음
	# Removed: 	return ["골드 강화 60회", "upg", 60]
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
	p.weekly[key] = int(p.weekly.get(key, 0)) + n
	p.wprog[key] = int(p.wprog.get(key, 0)) + n   # Added: 월드 오픈 이벤트 집계
	Tutorial.count(p, key, n)   # Added: C-20 — 가이드 퀘스트 집계


# 주간 미션 8칸 (칸마다 15포인트, 상자 30·60·90·120 → 다이아 500·700·800·1,000). 미구현 칸은 대체 칸으로 고정
const WSLOTS := [
	# Removed: ["일일 미션 상자(100점) 5일 완료", "boxdays", 5],
	["일일 미션 100점 5일", "boxdays", 5],   # Modified: C-332 — 글 줄임
	["소환 500회", "pulls", 500],
	["승급 1회", "promo", 1],
	["레이드 3회 도전", "raid", 3],
	["무한의 탑 5층 오르기", "tower", 5],
	["보스 50마리 처치", "boss", 50],   # Modified: 루프 16회차 — "(… 대체)" 표기 삭제
	["골드 강화 100회", "upg", 100],
	# Removed: ["돌발 이벤트 20회 처리", "events", 20],
	["돌발 이벤트 20회", "events", 20],   # Modified: C-257
]
const WCHEST_POINTS := [30, 60, 90, 120]
const WCHEST_GEMS := [2000.0, 2500.0, 3300.0, 4200.0]   # Modified: P-26 — 리그 주간 정산(한 주 약 8,000)을 옮김   # Modified: P-25 — 길드 주간 우편을 옮김


static func wslot_info(p, i: int) -> Array:
	var s: Array = WSLOTS[i]
	if i == 3 and p.best < 1000:
		return ["던전 소탕 7회", "dungeon", 7]   # Modified: 표기 삭제
	if i == 4 and p.best < 3000:
		# Removed: return ["보스 100마리 처치", "boss", 100]   (5번 칸 "보스 50마리"와 같은 집계라 둘이 동시에 끝남)
		return ["빠른 사냥 10회", "qh", 10]   # Modified: 루프 38회차 — 겹치지 않는 대체 칸
	# C-211 — 길·시련 없앰
	# Removed: if i == 7 and p.path == "idle":   # Added: C-169
	# Removed: 	return ["골드 강화 200회", "upg", 200]
	return s


static func wcount(p, key: String) -> int:
	return int(p.weekly.get(key, 0))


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


# Added: 주간 처치 레이스 (25 문서 3장). 처치 = 스테이지 클리어 수, 구간 7개(문서 1만~30만의 1/10 근사), 봇 순위표·고등급 상자는 차기
const RACE_KILLS := [1000, 3000, 6000, 10000, 15000, 22000, 30000]
# Removed: const RACE_GEMS := [200.0, 250.0, 250.0, 300.0, 350.0, 400.0, 250.0]
const RACE_GEMS := [150.0, 200.0, 250.0, 300.0, 350.0, 350.0, 400.0]   # Modified: C-211 — 마지막 칸이 앞 칸보다 적던 것 (합계 2000 은 그대로)


# Added: C-530 — 주간 소환 레이스 (장르 공통). 칸 번호는 처치 칸 뒤에 이어짐
const RACE_PULLS := [100, 300, 1000, 3000, 10000, 30000, 60000]
const RACE_PULL_GEMS := [300.0, 500.0, 1500.0, 3000.0, 1e4, 2e4, 3e4]


static func race_row(i: int) -> Array:   # Added: C-530 — [집계 이름, 필요한 수, 다이아]
	var k := i - RACE_KILLS.size()
	return ["kill", RACE_KILLS[i], RACE_GEMS[i]] if k < 0 else ["pulls", RACE_PULLS[k], RACE_PULL_GEMS[k]]


static func race_can(p, i: int) -> bool:   # Added: C-530
	return not p.race_claimed.has(i) and wcount(p, race_row(i)[0]) >= race_row(i)[1]


static func claim_race(p, i: int) -> bool:
	# Removed: if i < 0 or i >= RACE_KILLS.size() or p.race_claimed.has(i) or wcount(p, "kill") < RACE_KILLS[i]:
	if not race_can(p, i):   # Modified: C-530 — 소환 칸도
		return false
	p.race_claimed.append(i)
	# Removed: p.gems += RACE_GEMS[i]
	p.gems += race_row(i)[2]
	return true


# Added: 주간 행운 룰렛 (25 문서 3장). 하루 2회, 한 주에 10회 돌리면 완주 상자. 보상표·완주 상자(고등급 확정 상자 → 다이아 1,000 대체)는 근사, 황금 룰렛 결제는 없음
# Removed: const ROULETTE_GEMS := [100.0, 100.0, 150.0, 150.0, 200.0, 300.0, 500.0]
# Modified: C-460 — 다이아뿐이던 돌림판 → 여덟 칸 중 넷은 골드(시간)·승급석(일)·동료 재료(던전 횟수). 다이아 평균 214 → 212
const ROULETTE := [["cur_gem", 100.0], ["cur_gold", 2.0], ["cur_gem", 200.0], ["cur_stone", 0.5], ["cur_gem", 400.0], ["cur_gold", 4.0], ["cur_gem", 1000.0], ["mat_2", 2.0]]
const ROULETTE_DAILY := 2
const ROULETTE_GOAL := 10
const ROULETTE_BOX := 1000.0


static func gift(p, it: Array) -> Array:   # Added: C-460 — [그림, 다이아·시간·일·횟수] → [그림, 실제로 받는 양]
	match it[0]:
		"cur_gold": return [it[0], gold_hours(p, it[1])]
		"cur_stone": return [it[0], ceilf(CheatModel.stone_per_day(p.tier) * it[1])]
		"cur_gem": return it
	return [it[0], maxf(Dungeons.rewards(p, 1)[2][1], 15.0) * it[1]]


static func roulette_left(p) -> int:
	return ROULETTE_DAILY - count(p, "spin")


# 멈춘 칸을 돌려준다. 횟수가 없으면 -1   # Modified: C-460 — 다이아 양 → 칸 번호
static func spin_roulette(p) -> int:
	if roulette_left(p) <= 0:
		return -1
	var slot: int = p._rng.randi() % ROULETTE.size()
	Passes._give(p, gift(p, ROULETTE[slot]))
	add(p, "spin")
	if wcount(p, "spin") == ROULETTE_GOAL:   # 완주 상자는 한 주에 한 번
		p.gems += ROULETTE_BOX
	return slot


# Added: 주간 주사위 보드 (25 문서 3장). 하루 주사위 3개, 칸 20개, 던질 때마다 다이아 50, 한 바퀴(20칸) 넘으면 완주 상자(다이아 1,000 대체) 한 번. 주 단위 초기화(weekly 재사용), 유료 주사위는 없음
const DICE_DAILY := 3
const DICE_TILES := 20
const DICE_STEP_GEMS := 50.0
const DICE_BOX := 1000.0
# Added: C-222 — 어느 칸이든 50 이던 것 → 칸마다 다른 다이아 (1~20번 칸, 평균은 그대로 50)
# Removed: const DICE_GEMS := [30.0, 30.0, 50.0, 30.0, 100.0, 30.0, 50.0, 30.0, 30.0, 100.0, 30.0, 50.0, 30.0, 30.0, 100.0, 30.0, 50.0, 30.0, 30.0, 140.0]
const DICE_GEMS := [40.0, 40.0, 100.0, 40.0, 0.0, 40.0, 100.0, 40.0, 40.0, 0.0, 40.0, 100.0, 40.0, 40.0, 0.0, 40.0, 100.0, 40.0, 40.0, 120.0]   # Modified: C-460 — 0 인 칸은 DICE_GIFT, 평균 50 은 그대로
const DICE_GIFT := {5: ["cur_gold", 2.0], 10: ["cur_stone", 0.5], 15: ["mat_2", 1.0]}   # Added: C-460


static func dice_gift(p, tile: int) -> Array:   # Added: C-460 — 그 칸에서 받는 것 [그림, 양]
	return gift(p, DICE_GIFT.get(tile, ["cur_gem", DICE_GEMS[tile - 1]]))


static func dice_left(p) -> int:
	return DICE_DAILY - count(p, "dice")


static func dice_pos(p) -> int:
	# Removed: return mini(wcount(p, "dicepos"), DICE_TILES)
	return dice_tile(wcount(p, "dicepos"))   # Modified: C-222 — 끝 칸에 멈춰 있던 말이 다시 1번 칸부터 돎


static func dice_tile(n: int) -> int:   # Added: C-222 — 이번 주에 간 칸 수 → 말판 칸 (0 은 출발)
	return 0 if n <= 0 else (n - 1) % DICE_TILES + 1


# 던진 눈을 돌려준다. 주사위가 없으면 0
static func roll_dice(p) -> int:
	if dice_left(p) <= 0:
		return 0
	var n: int = 1 + p._rng.randi() % 6
	# Removed: var before := dice_pos(p)
	var before := wcount(p, "dicepos")   # Modified: C-222
	add(p, "dice")
	p.weekly["dicepos"] = wcount(p, "dicepos") + n
	# Removed: p.gems += DICE_STEP_GEMS
	# Removed: if before < DICE_TILES and dice_pos(p) >= DICE_TILES:
	# Removed: p.gems += DICE_GEMS[dice_pos(p) - 1]
	Passes._give(p, dice_gift(p, dice_pos(p)))   # Modified: C-460 / C-222
	if before < DICE_TILES and wcount(p, "dicepos") >= DICE_TILES:   # 완주 상자는 한 주에 한 번
		p.gems += DICE_BOX
	return n


# Added: 주간 빙고 (25 문서 3장). 5x5 판, 하루 칸 3개 열기(무료), 완성한 줄마다 소환권 6(다이아 600), 줄 5개 완성 시 완주 상자(다이아 1,000 대체). 열린 칸은 weekly["bingocells"] 에 저장(주 초기화), 칸 열기권 결제는 없음
const BINGO_DAILY := 3
const BINGO_LINE_GEMS := 600.0
const BINGO_BOX := 1000.0


# Removed: static func bingo_lines(cells: Array) -> int:
# Removed: 	var n := 0
# Removed: 	var lines: Array = []
# Removed: 	for r in range(5):
# Removed: 		lines.append(range(r * 5, r * 5 + 5))
# Removed: 		lines.append([r, r + 5, r + 10, r + 15, r + 20])
# Removed: 	lines.append([0, 6, 12, 18, 24])
# Removed: 	lines.append([4, 8, 12, 16, 20])
# Removed: 	for l in lines:
# Removed: 		var ok := true
# Removed: 		for c in l:
# Removed: 			if not cells.has(c):
# Removed: 				ok = false
# Removed: 		if ok:
# Removed: 			n += 1
# Removed: 	return n


static func bingo_lines(cells: Array) -> int:
	return bingo_done(cells).size()


static func bingo_done(cells: Array) -> Array:   # Modified: C-92 — 완성한 줄 목록 (빙고 창이 선을 그음)
	var lines: Array = [[0, 6, 12, 18, 24], [4, 8, 12, 16, 20]]
	for r in range(5):
		lines.append(range(r * 5, r * 5 + 5))
		lines.append(range(r, 25, 5))
	return lines.filter(func(l): return l.all(func(c): return cells.has(c)))


static func bingo_cells(p) -> Array:
	return p.weekly.get("bingocells", [])


static func bingo_left(p) -> int:
	return BINGO_DAILY - count(p, "bingo")


static func open_bingo(p, i: int) -> bool:
	var cells := bingo_cells(p).duplicate()
	if i < 0 or i >= 25 or cells.has(i) or bingo_left(p) <= 0:
		return false
	var before := bingo_lines(cells)
	cells.append(i)
	p.weekly["bingocells"] = cells
	add(p, "bingo")
	var after := bingo_lines(cells)
	p.gems += (after - before) * BINGO_LINE_GEMS
	if before < 5 and after >= 5:
		p.gems += BINGO_BOX
	return true


static func week_of(p, d: int) -> int:
	return (d - 1) / 7


# Added: 루프 48회차 — 이번 주(리그 정산·주간 초기화)가 끝나기까지 남은 게임 날짜 (오늘 포함)
static func week_days_left(p) -> int:
	return 7 - (p.day - 1) % 7


static func claim_chest(p, i: int) -> bool:
	if i < 0 or i >= CHEST_POINTS.size() or p.daily_chests.has(i) or points(p) < CHEST_POINTS[i]:
		return false
	p.daily_chests.append(i)
	p.gems += CHEST_GEMS[i]
	var mn := maxf(5.0, floorf(Dungeons.mat_run(p) / Options.mat_gain(p) / 4.0))   # Modified: C-474 — add_mat 이 다시 곱해 재료 획득이 두 번 들어가던 것   # Added: C-440
	Options.add_mat(p, 3, mn)   # Modified: C-440 (5) / Added: 펫 먹이 (펫 초월)
	Options.add_mat(p, i, mn)   # Modified: C-440 (5)   # Added: P-25 — 길드 상점의 재료를 옮김 (상자마다 한 종류)
	p.runes += 3.0   # Added: 룬
	if i == CHEST_POINTS.size() - 1:
		p.weekly["boxdays"] = int(p.weekly.get("boxdays", 0)) + 1   # 100점 상자를 연 날
	return true


static func attend_ready(p) -> bool:
	return p.attend_day != p.day


static func attend_reward(p) -> Array:   # Modified: C-463 — [그림, 실제로 받는 양] (2배는 빼고)
	var i: int = p.attend_count % ATTEND_CYCLE.size()
	return ["cur_gem", ATTEND_BATCH[i]] if p.batch_cheat else gift(p, ATTEND_CYCLE[i])


static func attend_item(p, i: int) -> Array:   # Modified: C-463 — 이름 attend_gems, 다이아 양만 돌려주던 것 → [그림, 양]
# Removed: static func attend_gems(p, i: int) -> float:   # Added: C-389 — 칸에 적을 양 = 실제로 받는 양 (광고 제거를 샀으면 날마다 2배)
	var r := gift(p, ATTEND_CYCLE[i])   # Modified: C-463
	var x2: bool = Ads.skip(p) and (i != int(p.attend_count) % ATTEND_CYCLE.size() or not attend_ready(p) or Ads.left(p, "attend") > 0)
	return [r[0], r[1] * (2.0 if x2 else 1.0)]   # Modified: C-463


# 출석: 하루 한 번, 누적 출석 (빠져도 초기화 없음). 소환권 1장 = 다이아 100
static func claim_attend(p) -> bool:
	if not attend_ready(p):
		return false
	if Ads.skip(p) and Ads.left(p, "attend") > 0:   # Added: C-364 — 광고 제거를 샀으면 어디서 받든 2배 (watch 가 횟수를 먼저 쓰고 다시 부르므로 한 번만)
		return Ads.watch(p, "attend")
	Passes._give(p, attend_reward(p))   # Modified: C-463 — 다이아만 넣던 것
	p.attend_count += 1
	if p.attend_count == ATTEND_CYCLE.size() and not p.batch_cheat:   # Added: C-430 — 첫 7일을 채우면 SSR 동료. 무과금은 첫 SSR 확정까지 한 달 가까이 걸렸음
		Companions.grant(p, ATTEND_HERO, 1)
	if p.attend_count % 28 == 0:
		p.bonus_tickets += 1   # Added: 출석 28일차는 등급 선택권 1장 (10 문서 4장)
	p.attend_day = p.day
	return true


# Added: 접속 선물 (상용 공통) — 오늘 화면을 켜 둔 시간 5·10·20·30분마다 다이아. daily 사전에 저장되어 날마다 초기화
# 실제 화면 시간만 셈(game_ui 가 호출) — 압축 시뮬레이션·자리 비움엔 쌓이지 않음
const GIFT_MIN := [5, 10, 20, 30]
const GIFT_GEMS := [150.0, 200.0, 250.0, 300.0]   # Modified: P-26 — 채굴장의 다이아를 옮김


static func online_tick(p, dt: float) -> void:
	p.daily["online"] = float(p.daily.get("online", 0.0)) + dt


# 다음 선물까지 남은 초 (0 이하면 받을 수 있음, -1 이면 오늘 다 받음)
static func gift_wait(p) -> float:
	var n := int(p.daily.get("gift", 0))
	if n >= GIFT_MIN.size():
		return -1.0
	return maxf(GIFT_MIN[n] * 60.0 - float(p.daily.get("online", 0.0)), 0.0)


static func claim_gift(p) -> float:
	if gift_wait(p) != 0.0:
		return 0.0
	var n := int(p.daily.get("gift", 0))
	p.gems += GIFT_GEMS[n]
	Options.add_mat(p, 4, maxf(10.0, floorf(Dungeons.mat_run(p) / Options.mat_gain(p) / 2.0)))   # Modified: C-474   # Modified: C-440 (10) / Added: P-26 — 채굴장의 보석
	p.daily["gift"] = n + 1
	return GIFT_GEMS[n]


# Removed: F51 하루 1회 행운 룰렛 — 이미 있던 주간 행운 룰렛(spin_roulette, 하루 2회)과 겹쳐 걷어 냄. 칸 돌림 연출은 그 룰렛에 붙임 (game_ui _wheel)
# # Added: 행운 룰렛 (상용 공통 — 하루 1회 무료). 칸 = [다이아, 가중치]. 기댓값 약 300 다이아
# const WHEEL := [[50.0, 20], [100.0, 20], [150.0, 15], [200.0, 15], [300.0, 12], [500.0, 10], [1000.0, 6], [3000.0, 2]]
#
#
# static func wheel_ready(p) -> bool:
# 	return int(p.daily.get("wheel", 0)) < 1
#
#
# # 칸 번호를 돌려줌 (보상은 바로 지급, 못 돌리면 -1)
# static func spin(p) -> int:
# 	if not wheel_ready(p):
# 		return -1
# 	var r := randi() % 100
# 	var i := 0
# 	while r >= WHEEL[i][1]:
# 		r -= WHEEL[i][1]
# 		i += 1
# 	p.daily["wheel"] = 1
# 	p.gems += WHEEL[i][0]
# 	return i


# Added: 쿠폰 (상용 공통 — 코드 입력 보상, 코드당 1회). 보상은 다이아.
# Removed: const COUPONS := {"WELCOME": 1000.0, "HERO2026": 2000.0, "IDLEKING": 500.0}


# 결과 문구를 돌려줌 (대소문자·공백 무시)
# Removed: P-25 — 쿠폰 없앰
# static func redeem(p, code: String) -> String:
# 	var c := code.strip_edges().to_upper()
# 	if not COUPONS.has(c):
# 		return "없는 쿠폰 코드입니다."
# 	if p.coupons.has(c):
# 		return "이미 사용한 쿠폰입니다."
# 	p.coupons.append(c)
# 	p.gems += COUPONS[c]
# 	return "쿠폰 보상: 다이아 %d" % int(COUPONS[c])
#
#
# # 하루가 바뀔 때: 오늘 미션 초기화. auto 이면 (치트 하루 종료) 그날 출석과 상자를 자동 수령   # Modified: 접속 선물 블록이 끼어들어 떨어진 설명을 함수 바로 위로
# # Added: 빠른 사냥 (방치형 공통 — 지금 스테이지 사냥 2시간치 골드를 즉시). 하루 무료 2회 + 다이아 100·200·…·500 (최대 7회)


const QH_SEC := 7200.0
const QH_FREE := 2
const QH_MAX := 7


static func qh_free(p) -> int:   # Added: C-189 — VIP 5·15 에서 한 번씩 더
	# Removed: return QH_FREE + int(p.vip_level() >= 5) + int(p.vip_level() >= 15)
	return QH_FREE + int(p.vip_sum("hunt"))   # Modified: C-443


static func qh_used(p) -> int:
	return int(p.daily.get("qh", 0))


static func qh_cost(p) -> float:   # 다음 빠른 사냥 다이아 (무료면 0, 다 썼으면 -1)
	var u := qh_used(p)
	if u >= QH_MAX:
		return -1.0
	# Removed: return 0.0 if u < QH_FREE else 100.0 * (u - QH_FREE + 1)
	return 0.0 if u < qh_free(p) else 100.0 * (u - qh_free(p) + 1)   # Modified: C-189


static func quick_hunt(p) -> float:   # 받은 골드 (못 하면 -1)
	var c := qh_cost(p)
	if c < 0.0 or p.gems < c:
		return -1.0
	p.gems -= c
	# Removed: p.daily["qh"] = qh_used(p) + 1
	add(p, "qh")   # Modified: 루프 16회차 — 일일 미션 집계 겸용 (daily["qh"] 같은 값)
	var before: float = p.gold
	p._farm_gold(QH_SEC)
	p.gold += (p.gold - before) * (Codex.eff(p, 21) - 1.0)   # Added: C-455
	p.give_idle(p.idle_items(QH_SEC / 3600.0))   # Added: C-428 — 방치 보상과 같은 재료
	return p.gold - before


# Added: 일일 상점 (방치형 공통 — 매일 초기화되는 무료 상자 + 다이아 특가). [이름, 다이아, 종류(gems = 다이아 받기 / mats 번호), 수량]
const SHOP := [["무료 다이아 상자", 0.0, "gems", 50.0], ["단조석 20", 150.0, 0, 20.0], ["비전서 20", 150.0, 1, 20.0], ["영혼석 15", 250.0, 2, 15.0], ["펫 먹이 20", 150.0, 3, 20.0], ["보석 20", 150.0, 4, 20.0]]


static func shop_bought(p, i: int) -> bool:
	return int(p.daily.get("ds%d" % i, 0)) > 0


# Added: 루프 25회차 — 단조석·비전서·보석은 전용 장비 제작(1회)에만 쓰여, 만든 뒤엔 골드 주머니로 바꿔 팖
static func shop_item(p, i: int) -> Array:
	var it: Array = SHOP[i]
	# Removed: if typeof(it[2]) == TYPE_INT and int(it[2]) in [0, 1, 4] and Options.excl_lv(p, int(it[2])) >= 1:
	# Removed: 	return ["골드 주머니 1시간", it[1], "gold", 1.0]
	# Modified: C-33 — 재료는 이제 동료 강화에 계속 쓰임 (같은 골드 주머니가 세 칸 나오던 것)
	if it[2] is int:   # Added: C-440 — 재료 칸은 강화 던전 한 번 몫까지 늘어남 (값은 그대로)
		var n := maxf(it[3], floorf(Dungeons.mat_run(p) * it[3] / 20.0))
		return ["%s %s" % [str(it[0]).get_slice(" 20", 0).get_slice(" 15", 0), NumFmt.korean(n)], it[1], it[2], n]
	return it


static func gold_hours(p, h: float) -> float:   # Added: 루프 25회차 — 지금 사냥 속도로 h 시간분 골드 (교환소 골드 주머니와 같은 식)
	# Removed: var per: float = CheatModel.stage_seconds(maxf(p.ratio(), 0.01), maxi(p.g - 1, 1), p.speed())
	# Removed: var pg := maxi(p.g - 1, 1)   # Modified: C-74 — 스킬이 켜질 때마다 골드 양이 몇 배씩 바뀌던 것 → 실제 반복 사냥(_farm_gold)과 같은 속도
	var pg: int = p.farm_stage()   # Modified: C-293
	var per: float = CheatModel.stage_seconds(maxf(p.cp() * p.ad_buff() / (Formulas.req_cp(pg) * p.wall(pg)), 0.01), pg, p.speed())
	# Removed: return h * 3600.0 / per * Training.income(maxi(p.g - 1, 1))
	# Removed: return h * 3600.0 / per * Training.income(maxi(p.g - 1, 1)) * p.gold_mult()   # Modified: 루프 50회차 — 골드 배수 빠져 실제 사냥 1시간치보다 적었음
	return h * 3600.0 / per * Training.income(pg) * p.gold_mult()   # Modified: C-293


static func shop_cost(p) -> float:   # Added: C-387 — 오늘 남은 칸을 모두 사는 값
	return range(SHOP.size()).reduce(func(c, k): return c + (0.0 if shop_bought(p, k) else float(shop_item(p, k)[1])), 0.0)


static func shop_buy(p, i: int) -> bool:
	# Removed: var it: Array = SHOP[i]
	var it: Array = shop_item(p, i)   # Modified: 루프 25회차
	if shop_bought(p, i) or p.gems < float(it[1]):
		return false
	p.gems -= float(it[1])
	p.daily["ds%d" % i] = 1
	add(p, "dshop")   # Added: 루프 16회차 — 일일 미션 집계
	if str(it[2]) == "gems":
		p.gems += float(it[3])
	elif str(it[2]) == "gold":   # Added: 루프 25회차
		p.gold += gold_hours(p, float(it[3]))
	else:
		p.mats[int(it[2])] = float(p.mats[int(it[2])]) + float(it[3])
	return true


static func claim_left(p) -> void:   # Added: C-531 — 날·주·월드 이벤트가 끝날 때 채워 두고 못 받은 것
	for i in range(CHEST_POINTS.size()):
		claim_chest(p, i)
	if week_of(p, p.day + 1) != week_of(p, p.day):
		for i in range(WCHEST_POINTS.size()):
			claim_wchest(p, i)
		for i in range(RACE_KILLS.size() + RACE_PULLS.size()):
			claim_race(p, i)
	if p.day + 1 - p.wopen_day >= WorldOpen.DAYS:
		for i in range(WorldOpen.MISSIONS.size()):
			WorldOpen.claim(p, i)


static func new_day(p, auto: bool) -> void:
	if auto:
		for i in range(CHEST_POINTS.size()):
			claim_chest(p, i)
	if week_of(p, p.day + 1) != week_of(p, p.day):   # 주가 바뀜: 남은 주간 상자 자동 수령 후 초기화 (day 는 호출 직후 +1)
		if auto:
			for i in range(WCHEST_POINTS.size()):
				claim_wchest(p, i)
		p.weekly = {}
		p.weekly_chests = []
		p.race_claimed = []   # Added: 처치 레이스 초기화
	p.daily = {"login": 1}
	p.daily_chests = []
	if auto:
		claim_attend(p)
