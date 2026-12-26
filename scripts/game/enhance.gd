# Added: 시스템별 3트랙 강화 (뽑기 보유 장수와 별개). 5종 × (레벨·각성·초월) = 15개 소모처, 재화 3종류:
#   레벨 = 골드(전 시스템 공통, 진행도에 비례해 오름) / 각성 = 그 시스템의 조각(16장 초과 잉여 장수를 분해) / 초월 = 시스템별 희귀 재화(콘텐츠 보상)
# 비중 W: 장비·동료(영웅)·유물은 효과가 크고, 스킬·펫은 절반 근처. 봇(치트 경로)은 쓰지 않아 기존 기준선(엔딩 약 284분)은 그대로.
class_name Enhance
extends RefCounted

const W := [1.0, 0.6, 1.0, 0.6, 1.0]
const MAT_NAMES := ["단조석", "비전서", "영혼석", "펫 먹이", "보석"]
const MAT_SRC := ["레이드", "무한의 탑", "원정대", "일일 상자", "접속 선물"]   # Modified: P-26
const TRACKS := ["레벨", "각성", "초월"]   # Modified: P-27 — 돌파 없앰 /   # Modified: 4번째 트랙 돌파(콘텐츠 코인) 추가
const CAP := [30, 20, 20, 10]
# Removed: const BR_MULT := 1.04   # Added: 돌파 단계당 배수   # P-27 — 돌파 없앰 (초월과 같은 전투력을 올리고 재화만 다름)
# Removed: const COIN_NAMES := ["레이드 코인", "레이드 코인", "원정 코인", "원정 코인", "원정 코인"]   # Added: 시스템별 돌파 재화   # P-27 — 돌파 없앰 (초월과 같은 전투력을 올리고 재화만 다름)
const LV_PCT := 0.02
const AW_MULT := 1.025
const TR_MULT := 1.05   # Modified: P-27 — 1.03 → 1.05 (돌파·전용 장비·펫 진화의 몫)
const GOLD_SHARE := 0.5   # 자동 강화가 한 번에 쓰는 골드 비율 (나머지는 골드 능력치 몫)


# Added: 방치형 공통 — 골드 레벨은 승급(tier)으로 상한이 열리고(10+2/단계, 최대 80), 10레벨마다 마일스톤 보너스
# Removed: const LV_CAP_MAX := 80
const LV_CAP_MAX := 128   # Modified: C-487 — 60일차에 80으로 끝나 엔딩까지 540일 동안 안 오르던 것 → 승급 100단 · 10월드에서 딱 끝  # Modified: 60 → 150 (후반 재화 과잉 해소: 월드 개방으로 상한이 계속 늘어남)
# Removed: const LATE_W := 7
const LATE_W := 5   # Modified: C-514 — 6 · 7월드에 80일씩 머물게 되어(C-495) 그동안 각성·초월이 하나도 안 오르던 것 → 월드 6부터 / Added: C-472 — 월드 8부터는 월드마다 3 대신 LATE_STEP 스테이지마다 1 (60일차에 모두 최대가 되어 재료 수억이 쓸 곳 없이 쌓이던 것)
const LATE_STEP := 250
const MILE_EVERY := 10
const MILE_MULT := 1.10


static func cap(p, t: int) -> int:
	# Removed: var w: int = maxi(Formulas.world_of(p.max_g) - 1, 0)
	var w: int = maxi(p.pool_world() - 1, 0)   # Added: 월드가 열릴 때마다 상한 확장 (레벨·각성·초월 +5, 돌파 +1) / Modified: pool_world(마지막 월드 고정) — 엔딩 뒤 max_g=TOTAL+1 이 월드 11 상한을 열던 것
	if t == 0:
		return mini(LV_CAP_MAX, 10 + int(p.tier) + 2 * w)
	# Removed: return CAP[t] + (w if t == 3 else 3 * w)
	return CAP[t] + 3 * mini(w, LATE_W) + maxi(mini(p.max_g, Formulas.TOTAL) - LATE_W * Formulas.STAGES, 0) / LATE_STEP   # Modified: C-472


static func late_x(gx: int) -> float:   # Added: C-475 — C-472 로 늘어난 상한이 주는 전투력. 그 스테이지의 벽에 곱해 엔딩이 705일 → 160일쯤으로 당겨지던 것을 되돌림
	var extra := maxf(gx - LATE_W * Formulas.STAGES, 0.0) * (1.0 / LATE_STEP - 3.0 / Formulas.STAGES)
	return pow(AW_MULT * TR_MULT, extra * W.reduce(func(a, b): return a + b))


static func cap_stage(p) -> int:   # Added: C-472 — 각성·초월 상한이 다음에 오르는 스테이지, 더 없으면 0
	var late: int = LATE_W * Formulas.STAGES
	var g: int = p.pool_world() * Formulas.STAGES + 1 if p.max_g <= late else late + ((p.max_g - late) / LATE_STEP + 1) * LATE_STEP
	return g if g <= Formulas.TOTAL else 0


static func wait_tier(p, s: int, t: int) -> bool:   # Added: C-605 — 승급해야 더 오름
	return t == 0 and lvl(p, s, 0) >= cap(p, 0) and cap(p, 0) < LV_CAP_MAX


static func lvl(p, s: int, t: int) -> int:
	return int(p.enh[s][t]) if p.enh[s].size() > t else 0   # Modified: 옛 저장(3트랙) 대응


static func mult(p, s: int) -> float:
	return pow((1.0 + LV_PCT * lvl(p, s, 0)) * pow(MILE_MULT, lvl(p, s, 0) / MILE_EVERY) * pow(AW_MULT, lvl(p, s, 1)) * pow(TR_MULT, lvl(p, s, 2)), W[s])   # Modified: P-27


# Added: 펫 진화 3단계 — 펫 최고 등급 조건 + 펫 먹이·펫 조각. 단계당 x1.15 (비중 W 적용)
# Removed: const EVO_GRADE := [4, 7, 10]   # P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
# Removed: const EVO_MULT := 1.15   # P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)


# Removed: P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
# static func evo_lv(p) -> int:
# 	return int(p.pet_evo)


# Removed: P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
# static func evo_cost(p) -> Array:   # [펫 조각, 펫 먹이]
# 	var n := evo_lv(p)
# 	return [500.0 * pow(3.0, n), 200.0 * pow(3.0, n)]


# Removed: P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
# static func evo_need(p) -> int:   # Added: C-241 — 다음 진화에 모자란 도감 등급, 있으면 -1 (옛 15단계로 재서 UR 펫이 있어도 이유 없이 막히던 것)
# 	var n := evo_lv(p)
# 	if n >= EVO_GRADE.size():
# 		return -1
# 	var r := Codex.rarity_of_grade(EVO_GRADE[n])
# 	return -1 if range(Formulas.GRADE_COUNT).any(func(k): return p.holdings[3][k] > 0 and Codex.rarity_of_grade(k) >= r) else r


# Removed: P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
# static func evo_can(p) -> bool:
# 	var n := evo_lv(p)
# 	if n >= EVO_GRADE.size():
# 		return false
# 	# Removed: var top := -1
# 	# Removed: for k in range(Formulas.GRADE_COUNT):
# 	# Removed: 	if p.holdings[3][k] > 0:
# 	# Removed: 		top = k
# 	var c := evo_cost(p)
# 	# Removed: return top >= EVO_GRADE[n] and p.frag[3] >= c[0] and p.mats[3] >= c[1]
# 	return evo_need(p) < 0 and p.frag[3] >= c[0] and p.mats[3] >= c[1]   # Modified: C-241


# Removed: P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
# static func evo_buy(p) -> bool:
# 	if not evo_can(p):
# 		return false
# 	var c := evo_cost(p)
# 	p.frag[3] = float(p.frag[3]) - c[0]
# 	p.mats[3] = float(p.mats[3]) - c[1]
# 	p.pet_evo = evo_lv(p) + 1
# 	p._cp = -1.0
# 	return true


static func total_mult(p) -> float:
	# Removed: var m := pow(pow(EVO_MULT, evo_lv(p)), W[3])
	var m := 1.0
	for s in range(Formulas.SYSTEM_COUNT):
		# Removed: m *= mult(p, s)
		m *= shown_mult(p, s)   # Modified: C-366 — 값은 같음
	return m


static func shown_mult(p, s: int) -> float:   # Added: C-366 — 강화 화면 머리의 배율: 펫은 진화까지 (진화해도 숫자가 그대로이던 것)
	return mult(p, s)   # Modified: P-27


const RUN_SHARE := 0.02   # Added: C-474


static func run_x(p, t: int, per_run: float) -> float:   # Added: C-474 — 던전 한 번 몫이 적어도 다음 비용(다섯 종류 평균 단계)의 2%가 되게 하는 배율. 비용은 단계마다 1.35배인데 보상은 스테이지에 비례해, 60일차에 던전 4만 번이 한 단계이던 것
	var n := 0.0
	for s in range(Formulas.SYSTEM_COUNT):
		n += lvl(p, s, t)
	return maxf(1.0, [0.0, 100.0, 20.0][t] * pow(1.35, n / Formulas.SYSTEM_COUNT) * RUN_SHARE / maxf(per_run, 1.0))


# 이 트랙의 다음 단계 비용. 단위: 0 골드 / 1 조각 / 2 시스템 재화
static func cost(p, s: int, t: int) -> float:
	var n := lvl(p, s, t)
	match t:
		0: return Training.income(maxi(p.best, 1)) * 20.0 * Codex.eff(p, 23)   # Modified: C-455 / 골드 수입 기준 통일 * pow(1.15, n)
		1: return 100.0 * pow(1.35, n)
		_: return 20.0 * pow(1.35, n)   # Modified: P-27
		# Removed: _: return 100.0 * pow(1.5, n)   # 돌파: 콘텐츠 코인   # P-27 — 돌파 없앰 (초월과 같은 전투력을 올리고 재화만 다름)


static func next_cost(p, s: int, t: int, n: int) -> float:   # Added: BM — 앞으로 n단계에 드는 재료 (각성·초월·돌파)
	var r := 1.35   # Modified: P-27
	return ceilf(cost(p, s, t) * (pow(r, n) - 1.0) / (r - 1.0))


static func give(p, s: int, t: int, x: float) -> void:   # Added: BM — 재료 지급
	match t:
		1: p.frag[s] = float(p.frag[s]) + x
		2: p.mats[s] = float(p.mats[s]) + x
		# Removed: 3:   # P-27 — 돌파 없앰 (초월과 같은 전투력을 올리고 재화만 다름)
			# if s < 2:
				# p.raid_coins += x
			# else:
				# p.exp_coins += x


static func have(p, s: int, t: int) -> float:
	match t:
		0: return p.gold
		1: return float(p.frag[s])
		_: return float(p.mats[s])   # Modified: P-27
		# Removed: _: return p.raid_coins if s < 2 else p.exp_coins   # P-27 — 돌파 없앰 (초월과 같은 전투력을 올리고 재화만 다름)


static func gain(p, s: int, t: int) -> float:   # Added: C-61 — 다음 한 단계로 오르는 전투력 비율 (화면 표시용)
	var old: Array = p.enh[s]
	var up := old.duplicate()
	while up.size() <= t:
		up.append(0)
	var a := mult(p, s)
	up[t] = int(up[t]) + 1
	p.enh[s] = up
	var b := mult(p, s)
	p.enh[s] = old
	return b / a - 1.0


static func can_buy(p, s: int, t: int) -> bool:
	return lvl(p, s, t) < cap(p, t) and have(p, s, t) >= cost(p, s, t)


static func buy(p, s: int, t: int) -> bool:
	if not can_buy(p, s, t):
		return false
	var c := cost(p, s, t)
	match t:
		0: p.gold -= c
		1: p.frag[s] = float(p.frag[s]) - c
		2: p.mats[s] = float(p.mats[s]) - c
		# Removed: _:   # P-27 — 돌파 없앰 (초월과 같은 전투력을 올리고 재화만 다름)
			# if s < 2:
				# p.raid_coins -= c
			# else:
				# p.exp_coins -= c
	while p.enh[s].size() <= t:
		p.enh[s].append(0)
	p.enh[s][t] = lvl(p, s, t) + 1
	p._cp = -1.0
	Tutorial.count(p, "grow")   # Added: C-31 — [강화] 화면에서 올린 것도 "강화 n회" 퀘스트로 (안 세서 몇 시간씩 멈추던 것)
	return true


# Added: C-28 — 한 시스템의 강화를 살 수 있는 만큼 모두 (골드는 절반까지)
static func all(p, s: int) -> int:
	var n := 0
	var gold_floor: float = p.gold * (1.0 - GOLD_SHARE)
	for t in range(TRACKS.size()):
		while can_buy(p, s, t) and (t > 0 or p.gold - cost(p, s, 0) >= gold_floor) and buy(p, s, t):
			n += 1
	return n


static func mats_all(p) -> int:   # Added: C-450 — 모은 재료로 다섯 종류를 모두 강화 (골드는 쓰지 않음)
	var n := 0
	for s in range(Formulas.SYSTEM_COUNT):
		for t in range(1, TRACKS.size()):
			while buy(p, s, t):
				n += 1
	return n


const SWAP_RATE := 20.0   # Added: C-574


# Added: C-574 — 재료 교환: 초월이 상한에 닿은 장비·펫·유물의 재료(단조석·펫 먹이·보석)에서 다음 세 단계 몫을 뺀 나머지.
#   패키지를 사면 30일차부터 늘 상한이라 셋은 수십억 개씩 쌓이고, 동료·스킬이 쓰는 비전서·영혼석만 모자라던 것
static func surplus(p, s: int) -> float:
	if not s in [0, 3, 4] or lvl(p, s, 2) < cap(p, 2):
		return 0.0
	return maxf(float(p.mats[s]) - next_cost(p, s, 2, 3), 0.0)


static func swap_gain(p) -> float:   # 교환하면 비전서와 영혼석을 각각 이만큼 받음
	return floorf(range(Formulas.SYSTEM_COUNT).reduce(func(a, s): return a + surplus(p, s), 0.0) / SWAP_RATE / 2.0)


static func swap(p) -> float:
	var got := swap_gain(p)
	if got < 1.0:
		return 0.0
	for s in range(Formulas.SYSTEM_COUNT):
		p.mats[s] = float(p.mats[s]) - surplus(p, s)
	for s in [1, 2]:
		p.mats[s] = float(p.mats[s]) + got
	return got


static func any(p, s: int) -> bool:   # 지금 살 수 있는 강화가 있는지 (표시용)
	# Removed: return range(4).any(func(t): return can_buy(p, s, t))
	return range(TRACKS.size()).any(func(t): return can_buy(p, s, t) and (t > 0 or cost(p, s, 0) <= p.gold * GOLD_SHARE))   # Modified: C-407 — all 과 같은 기준 (금색 [모두 강화]를 눌러도 아무 일이 없던 것)


static func mat_ready(p, s: int) -> bool:   # Added: C-241 — 빨간 점 기준: 모아 둔 재료로 할 강화가 있는지 (골드 강화는 늘 할 수 있어서 뺌, 강화 탭은 1-100 부터)
	# Removed: return p.best >= 100 and range(1, 4).any(func(t): return can_buy(p, s, t))
	return p.best >= 100 and range(1, TRACKS.size()).any(func(t): return can_buy(p, s, t))   # Modified: C-366 — 펫 진화가 준비돼도 점이 안 뜨던 것


# 16장(5성)을 넘긴 잉여 장수를 조각으로: 등급이 높을수록 많이 (등급 번호+1 장당)
static func melt(p, s: int) -> int:
	var got := 0
	for k in range(Formulas.GRADE_COUNT):
		var extra: int = int(p.holdings[s][k]) - Formulas.STAR_COPIES[-1]
		if extra > 0:
			p.holdings[s][k] = Formulas.STAR_COPIES[-1]
			p.codex_conv[s][k] -= extra   # Added: C-36 — 도감 기준도 같이 줄임 (안 줄이면 그만큼 다시 뽑을 때까지 소환이 도감·동료에 안 들어감)
			got += extra * (k + 1)
	p.frag[s] = float(p.frag[s]) + got
	p.runes += got * 0.05   # Added: 분해하면 룬도 조금
	return got


# Added: 합성 — 16장 초과 잉여 8장 → 바로 위 등급 1장 (낮은 등급부터 연쇄). 최고 등급은 합성으로 못 만듦(풀 최고 등급 미만까지). 반환: 만든 장수
const SYNTH_N := 8


static func synth(p, s: int) -> int:
	var made := 0
	for k in range(p.pool_top()):
		var extra: int = int(p.holdings[s][k]) - Formulas.STAR_COPIES[-1]
		var n: int = extra / SYNTH_N if extra > 0 else 0
		if n > 0:
			p.holdings[s][k] -= n * SYNTH_N
			p.codex_conv[s][k] -= n * SYNTH_N   # Added: C-36
			p.holdings[s][k + 1] += n
			made += n
	if made > 0:
		p._cp = -1.0
	return made


# 일괄 처리용: 분해 후 살 수 있는 강화를 비용이 싼 순서로 모두 산다 (골드는 GOLD_SHARE 만큼만)
static func auto(p) -> int:
	var n := 0
	var gold_floor: float = p.gold * (1.0 - GOLD_SHARE)
	synth(p, 4)   # Added: 유물은 먼저 합성(상위 등급 강화), 나머지 잉여는 분해
	for s in range(Formulas.SYSTEM_COUNT):
		melt(p, s)
	# Removed: while evo_buy(p):   # P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
		# n += 1
	var again := true
	while again:
		again = false
		for s in range(Formulas.SYSTEM_COUNT):
			for t in range(TRACKS.size()):
				if t == 0 and p.gold - cost(p, s, 0) < gold_floor:
					continue
				if buy(p, s, t):
					n += 1
					again = true
	return n
