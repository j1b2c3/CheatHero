# 시스템별 3트랙 강화 (뽑기 보유 장수와 별개). 5종 × (레벨·각성·초월). 영웅은 골드를 쓰지 않아 각성·초월만. 재화 3종류:
#   레벨 = 골드(전 시스템 공통, 진행도에 비례해 오름) / 각성 = 그 시스템의 조각(16장 초과 잉여 장수를 분해) / 초월 = 시스템별 희귀 재화(콘텐츠 보상)
# 비중 W: 장비·영웅·유물은 효과가 크고, 펫은 절반 근처. 봇(치트 경로)은 쓰지 않아 기존 기준선(엔딩 약 284분)은 그대로.
class_name Enhance
extends RefCounted

const W := [1.0, 0.0, 1.0, 0.6, 1.0]
const MAT_NAMES := ["단조석", "", "영혼석", "펫 먹이", "보석"]
const TRACKS := ["레벨", "각성", "초월"]   # 4번째 트랙 돌파(콘텐츠 코인) 추가
const CAP := [30, 20, 20, 10]
const LV_PCT := 0.02
const AW_MULT := 1.025
const TR_MULT := 1.05
const GOLD_SHARE := 0.5   # 자동 강화가 한 번에 쓰는 골드 비율 (나머지는 골드 능력치 몫)


# 방치형 공통 — 골드 레벨은 승급(tier)으로 상한이 열리고(10+2/단계, 최대 80), 10레벨마다 마일스톤 보너스
const LV_CAP_MAX := 128
const LATE_W := 5   # 5월드는 월드마다 3 대신 MID_STEP, 6월드부터는 LATE_STEP 스테이지마다 1
const MID_STEP := 500
const LATE_STEP := 250
const MILE_EVERY := 10
const MILE_MULT := 1.10


static func cap(p, t: int) -> int:
	var w: int = maxi(p.pool_world() - 1, 0)   # 월드가 열릴 때마다 상한 확장 (레벨·각성·초월 +5, 돌파 +1)
	if t == 0:
		return mini(LV_CAP_MAX, 10 + int(p.tier) + 2 * w)
	var over: int = mini(p.max_g, Formulas.TOTAL) - LATE_W * Formulas.STAGES
	var h := 1 if t == 2 else 0   # 초월은 각성과 반 걸음 어긋나게 올라, 무언가 오르는 날이 두 배
	return CAP[t] + 3 * mini(w, LATE_W - 1) + (clampi(over + Formulas.STAGES, 0, Formulas.STAGES) + h * MID_STEP / 2) / MID_STEP + (maxi(over, 0) + h * LATE_STEP / 2) / LATE_STEP


static func late_x(gx: int) -> float:   # 월드마다 3보다 더 열린 만큼 벽도 높임. 5월드는 앞쪽일수록 덜 높임
	var over := gx - LATE_W * Formulas.STAGES
	var extra := pow(clampf(1.0 + float(over) / Formulas.STAGES, 0.0, 1.0), 2.0) * (float(Formulas.STAGES) / MID_STEP - 3.0) + maxf(over, 0.0) * (1.0 / LATE_STEP - 3.0 / Formulas.STAGES)
	return pow(AW_MULT * TR_MULT, extra * W.reduce(func(a, b): return a + b))


static func cap_stage(p, t := 0) -> int:   # 각성(1)·초월(2)·둘 가운데 먼저(0) 상한이 다음에 오르는 스테이지, 더 없으면 0
	var late: int = LATE_W * Formulas.STAGES
	var step: int = MID_STEP if p.max_g < late else LATE_STEP
	if t == 0:
		step /= 2
	var h: int = step / 2 if t == 2 else 0
	var g: int = p.pool_world() * Formulas.STAGES + 1 if p.max_g <= late - Formulas.STAGES else ((p.max_g + h) / step + 1) * step - h
	if t == 2 and p.max_g < late and g > late:   # 5월드에서 6월드로 넘어가며 간격이 바뀌는 곳
		g = late + LATE_STEP / 2
	return g if g <= Formulas.TOTAL else 0


static func wait_tier(p, s: int, t: int) -> bool:   # 승급해야 더 오름
	return t == 0 and lvl(p, s, 0) >= cap(p, 0) and cap(p, 0) < LV_CAP_MAX


static func off(s: int, t: int) -> bool:   # 영웅 레벨은 영웅마다 영혼석과 훈련서로 올림 (Companions)
	return s == 1 or s == 2 and t == 0


static func lvl(p, s: int, t: int) -> int:
	return int(p.enh[s][t]) if p.enh[s].size() > t and not off(s, t) else 0


static func mult(p, s: int) -> float:
	return pow((1.0 + LV_PCT * lvl(p, s, 0)) * pow(MILE_MULT, lvl(p, s, 0) / MILE_EVERY) * pow(AW_MULT, lvl(p, s, 1)) * pow(TR_MULT, lvl(p, s, 2)), W[s])


static func total_mult(p) -> float:
	var m := 1.0
	for s in PlayerGame.SYS:
		m *= shown_mult(p, s)
	return m


static func shown_mult(p, s: int) -> float:   # 강화 화면 머리의 배율: 펫은 진화까지
	return mult(p, s)


const RUN_SHARE := 0.02


static func run_x(p, t: int, per_run: float) -> float:
	var n := 0.0
	for s in PlayerGame.SYS:
		n += lvl(p, s, t)
	return maxf(1.0, [0.0, 100.0, 20.0][t] * pow(1.35, n / PlayerGame.SYS.size()) * RUN_SHARE / maxf(per_run, 1.0))


# 이 트랙의 다음 단계 비용. 단위: 0 골드 / 1 조각 / 2 시스템 재화
static func cost(p, s: int, t: int) -> float:
	var n := lvl(p, s, t)
	match t:
		0: return Training.income(maxi(p.best, 1)) * 20.0 * Codex.eff(p, 23)
		1: return 100.0 * pow(1.35, n)
		_: return 20.0 * pow(1.35, n)


static func next_cost(p, s: int, t: int, n: int) -> float:   # 앞으로 n단계에 드는 재료 (각성·초월·돌파)
	var r := 1.35
	return ceilf(cost(p, s, t) * (pow(r, n) - 1.0) / (r - 1.0))


static func more_cost(p, s: int, t: int, n: int) -> float:   # 가진 재료로 오를 단계 다음부터 n단계. 상품을 이어 사도 적힌 횟수만큼 오르게
	var k := clampi(cap(p, t) + 3 - lvl(p, s, t), 0, steps(p, s, t))   # 상한 위는 세 단계까지만 (full 과 같은 기준)
	return next_cost(p, s, t, k + n) - next_cost(p, s, t, k)


static func steps(p, s: int, t: int) -> int:   # 가진 재료로 오를 단계 (상한 위까지)
	var k := 0
	while have(p, s, t) >= next_cost(p, s, t, k + 1):
		k += 1
	return k


static func full(p, s: int, t: int) -> bool:   # 상한에 닿았고 다음 세 단계 몫도 이미 가짐 (재료를 더 살 까닭이 없음)
	return lvl(p, s, t) >= cap(p, t) and have(p, s, t) >= next_cost(p, s, t, 3)


static func give(p, s: int, t: int, x: float) -> void:   # 재료 지급
	match t:
		1: p.frag[s] = float(p.frag[s]) + x
		2: p.mats[s] = float(p.mats[s]) + x


static func have(p, s: int, t: int) -> float:
	match t:
		0: return p.gold
		1: return float(p.frag[s])
		_: return float(p.mats[s])


static func power(p, enh: Array) -> float:   # 상품의 재료 [[종류, 트랙, 회]]를 다 쓰면 오르는 전투력 배수
	var old: Array = p.enh.duplicate(true)
	var was := total_mult(p)
	for e in enh:
		for s in (PlayerGame.SYS if e[0] < 0 else [e[0]]):
			while p.enh[s].size() <= e[1]:
				p.enh[s].append(0)
			p.enh[s][e[1]] = maxi(int(p.enh[s][e[1]]), mini(int(p.enh[s][e[1]]) + e[2], cap(p, e[1])))
	var out := total_mult(p) / was
	p.enh = old
	return out


static func gain(p, s: int, t: int) -> float:   # 다음 한 단계로 오르는 전투력 비율 (화면 표시용)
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
	return not off(s, t) and lvl(p, s, t) < cap(p, t) and have(p, s, t) >= cost(p, s, t)


static func buy(p, s: int, t: int) -> bool:
	if not can_buy(p, s, t):
		return false
	var c := cost(p, s, t)
	match t:
		0: p.gold -= c
		1: p.frag[s] = float(p.frag[s]) - c
		2: p.mats[s] = float(p.mats[s]) - c
	while p.enh[s].size() <= t:
		p.enh[s].append(0)
	p.enh[s][t] = lvl(p, s, t) + 1
	p._cp = -1.0
	Tutorial.count(p, "grow")   # [강화] 화면에서 올린 것도 "강화 n회" 퀘스트로
	return true


# 한 시스템의 강화를 살 수 있는 만큼 모두
static func all(p, s: int) -> int:
	var n := 0
	for t in range(TRACKS.size()):
		while buy(p, s, t):
			n += 1
	return n


static func gear(p) -> Array:   # [모두 강화]가 함께 올리는 종류: 열린 장비·펫·유물
	return PlayerGame.SYS.filter(func(s): return s != Companions.SYS and Ads.sys_open(p, s))


static func any_all(p, s: int) -> bool:   # 이 화면의 [모두 강화]로 오를 것이 있는지
	return any(p, s) or (s != Companions.SYS and gear(p).any(func(x): return any(p, x)))


static func worth(p, s: int) -> bool:   # 권할 만큼 모였는지. 골드는 몇 초마다 한 단계씩 차서 다섯 단계(한도까지 남은 만큼)부터
	return (gear(p) if s != Companions.SYS else [s]).any(func(x): return can_buy(p, x, 1) or can_buy(p, x, 2) or can_buy(p, x, 0) and p.gold >= cost(p, x, 0) * mini(5, cap(p, 0) - lvl(p, x, 0)))


static func gear_x(p) -> float:   # [모두 강화]를 누르면 오르는 전투력 배수
	var q := PlayerGame.new()
	q.from_dict(p.to_dict().duplicate(true))   # 배열까지 복사해야 진짜 재료가 줄지 않음
	var was := total_mult(q)
	for s in gear(q):
		all(q, s)
	return total_mult(q) / was


static func mats_all(p) -> int:   # 모은 재료로 모든 종류를 강화 (골드는 쓰지 않음). 영혼석은 영웅 레벨에 먼저
	var n := Companions.grow_all(p)
	for s in PlayerGame.SYS:
		for t in range(1, TRACKS.size()):
			while buy(p, s, t):
				n += 1
	return n


const SWAP_RATE := 20.0


# 재료 교환: 초월이 상한에 닿은 장비·펫·유물의 재료에서 다음 세 단계 몫을 뺀 나머지.
#   패키지를 사면 30일차부터 늘 상한이라 수십억 개씩 쌓이고, 영웅 레벨에 드는 영혼석만 모자람
static func surplus(p, s: int) -> float:
	if s == 2 or lvl(p, s, 2) < cap(p, 2):
		return 0.0
	return maxf(float(p.mats[s]) - next_cost(p, s, 2, 3), 0.0)


const BOOK_RATE := 4.0


static func gear_soul(p) -> float:   # 장비·펫·유물의 남는 재료로 받을 영혼석
	return PlayerGame.SYS.reduce(func(a, s): return a + surplus(p, s), 0.0) / SWAP_RATE


static func swap_worth(p) -> bool:   # 다음 레벨 값의 10%는 되어야 권함
	var id := swap_hero(p)
	var need := 0.0 if id == "" else Companions.up_cost(p, id) if swap_to(p) < 0 else Companions.book_cost(id, Companions.lv(p, id))
	return swap_gain(p) >= maxf(need * 0.1, 1.0)


static func swap_hero(p) -> String:   # 편성에서 다음 레벨이 가장 싼 영웅
	var best := ""
	for id in Companions.party(p):
		if Companions.lv(p, id) < Companions.lv_cap(p, id) and (best == "" or Companions.up_cost(p, id) < Companions.up_cost(p, best)):
			best = id
	return best


static func swap_to(p) -> int:   # 교환해 받을 것. 영혼석은 넉넉하고 훈련서만 모자라면 그 역할, 아니면 -1(영혼석)
	var id := swap_hero(p)
	return Companions.role_i(id) if gear_soul(p) < 1.0 and id != "" and not Companions.can_up(p, id) and float(p.mats[2]) >= Companions.up_cost(p, id) else -1


# 역할마다 남는 훈련서: 편성과 레이드 영웅이 열 레벨씩 더 오를 몫을 뺀 나머지. 편성이 모두 최대면 룬 교환 쪽에 맡김
static func book_spare(p) -> Array:
	var ids := Companions.party(p).duplicate()
	var next := swap_hero(p)
	if next == "" or Companions.can_up(p, next) or swap_to(p) < 0 and float(p.mats[2]) >= Companions.up_cost(p, next):
		return [0.0, 0.0, 0.0, 0.0]
	for id in HeroParty.team(p, "raid"):
		if not ids.has(id):
			ids.append(id)
	var left: Array = p.books.map(func(x): return float(x))
	for id in ids:
		for i in range(Companions.lv(p, id), Companions.lv(p, id) + 10):
			left[Companions.role_i(id)] -= Companions.book_cost(id, i)
	return left.map(func(x): return maxf(x, 0.0))


static func swap_gain(p) -> float:   # 교환하면 받는 영혼석이나 훈련서 (swap_to)
	return floorf(gear_soul(p) + book_spare(p).reduce(func(a, x): return a + x, 0.0) / BOOK_RATE)


static func swap_ready(p) -> bool:   # 교환하면 편성 영웅 하나가 바로 오를 만큼 (빨간 점)
	var id := swap_hero(p)
	if id == "" or Companions.can_up(p, id):
		return false
	var r := swap_to(p)
	return swap_gain(p) + float(p.mats[2] if r < 0 else p.books[r]) >= (Companions.up_cost(p, id) if r < 0 else Companions.book_cost(id, Companions.lv(p, id)))


static func swap(p) -> float:
	var got := swap_gain(p)
	if got < 1.0:
		return 0.0
	var to := swap_to(p)
	var bs := book_spare(p)
	for r in range(bs.size()):
		p.books[r] = float(p.books[r]) - bs[r]
	for s in PlayerGame.SYS:
		p.mats[s] = float(p.mats[s]) - surplus(p, s)
	if to < 0:
		p.mats[2] = float(p.mats[2]) + got
	else:
		p.books[to] = float(p.books[to]) + got
	return got


const RUNE_RATE := 4.0   # 강화 던전 이만큼의 영혼석이나 훈련서가 던전 1회분 룬으로


# 룬 교환: 싸우는 영웅과 레이드 영웅이 모두 최대 레벨이면, 한 번 더 돌파해 오를 레벨 몫을 뺀 [영혼석, [역할 훈련서 넷]]
#   패키지를 사면 60일차부터 늘 최대라 영혼석과 훈련서도 쓸 곳이 없음
static func hero_spare(p) -> Array:
	var none := [0.0, [0.0, 0.0, 0.0, 0.0]]
	if lvl(p, 2, 2) < cap(p, 2):
		return none
	var ids := Companions.party(p).duplicate()
	for id in HeroParty.team(p, "raid"):
		if not ids.has(id):
			ids.append(id)
	var soul: float = float(p.mats[2]) - next_cost(p, 2, 2, 3)
	var books: Array = p.books.map(func(x): return float(x))
	for id in ids:
		var n := Companions.lv(p, id)
		if n < Companions.lv_cap(p, id):
			return none
		for i in range(n, n + Companions.LV_STAR):
			soul -= Companions.cost_at(id, i)
			books[Companions.role_i(id)] -= Companions.book_cost(id, i)
	return none if ids.is_empty() else [maxf(soul, 0.0), books.map(func(x): return maxf(x, 0.0))]


const FRAG_RATE := 30.0   # 강화 던전 이만큼의 조각이 던전 1회분 룬으로 (하루치가 1회 남짓)


static func frag_spare(p, s: int) -> float:   # 각성이 상한이면 다음 세 단계 몫을 뺀 조각
	return maxf(have(p, s, 1) - next_cost(p, s, 1, 3), 0.0) if lvl(p, s, 1) >= cap(p, 1) else 0.0


static func rune_gain(p) -> float:
	var sp := hero_spare(p)
	var run := Dungeons.rewards(p, 1)
	var fr: float = PlayerGame.SYS.reduce(func(a, s): return a + frag_spare(p, s), 0.0) / maxf(run[0][1], 1.0) / FRAG_RATE
	return floorf((sp[1].reduce(func(a, x): return a + x, sp[0]) / maxf(run[2][1], 1.0) / RUNE_RATE + fr) * run[1][1])


static func swap_rune(p) -> float:
	var got := rune_gain(p)
	if got < 1.0:
		return 0.0
	var sp := hero_spare(p)
	p.mats[2] = float(p.mats[2]) - sp[0]
	for r in range(p.books.size()):
		p.books[r] = float(p.books[r]) - sp[1][r]
	for s in PlayerGame.SYS:
		p.frag[s] = float(p.frag[s]) - frag_spare(p, s)
	p.runes += got
	return got


static func any(p, s: int) -> bool:   # 지금 살 수 있는 강화가 있는지 (표시용)
	return range(TRACKS.size()).any(func(t): return can_buy(p, s, t))


static func mat_ready(p, s: int) -> bool:   # 빨간 점 기준: 모아 둔 재료로 할 강화가 있는지 (골드 강화는 늘 할 수 있어서 뺌, 강화 탭은 1-100 부터)
	return p.best >= 100 and (range(1, TRACKS.size()).any(func(t): return can_buy(p, s, t)) or (s == 2 and (rune_gain(p) > maxf(p.runes, 1.0) or swap_ready(p))))   # 남는 재료로 받을 룬이 가진 것보다 많을 때도


static func dot(p, s: int) -> bool:   # 강화 탭의 점. [모두 강화]가 셋을 함께 올리므로 장비·펫·유물은 앞의 한 곳에만
	var g: Array = [s] if s == Companions.SYS else gear(p)
	return not g.is_empty() and g[0] == s and g.any(func(x): return mat_ready(p, x) or gold_ready(p, x))


static func gold_ready(p, s: int) -> bool:   # 한도까지 가진 골드의 10%면 되는 레벨 강화 (빨간 점). 값이 늘 싸지 않아 점이 꺼지지 않는 일은 없음
	var n := cap(p, 0) - lvl(p, s, 0)
	return p.best >= 100 and not off(s, 0) and Ads.sys_open(p, s) and n > 0 and cost(p, s, 0) * n <= p.gold * 0.1


# 16장(5성)을 넘긴 잉여 장수를 조각으로: 등급이 높을수록 많이 (등급 번호+1 장당)
static func melt(p, s: int, dry := false) -> int:   # dry: 받을 양만 셈
	var got := 0
	for k in range(Formulas.GRADE_COUNT):
		var extra: int = int(p.holdings[s][k]) - Formulas.STAR_COPIES[-1]
		if extra > 0 and not dry:
			p.holdings[s][k] = Formulas.STAR_COPIES[-1]
			p.codex_conv[s][k] -= extra   # 도감 기준도 같이 줄임 (안 줄이면 그만큼 다시 뽑을 때까지 소환이 도감·영웅에 안 들어감)
		got += maxi(extra, 0) * (k + 1)
	if dry:
		return got
	p.frag[s] = float(p.frag[s]) + got
	p.runes += got * 0.05   # 분해하면 룬도 조금
	return got


# 합성 — 16장 초과 잉여 8장 → 바로 위 등급 1장 (낮은 등급부터 연쇄). 최고 등급은 합성으로 못 만듦(풀 최고 등급 미만까지). 반환: 만든 장수
const SYNTH_N := 8


static func synth(p, s: int, dry := false) -> int:   # dry: 만들 장수만 셈
	var made := 0
	var up := 0
	for k in range(p.pool_top()):
		var extra: int = int(p.holdings[s][k]) + up - Formulas.STAR_COPIES[-1]
		var n: int = extra / SYNTH_N if extra > 0 else 0
		up = n if dry else 0   # 세기만 할 때는 만든 장수를 손에 들고 다음 등급으로
		if n > 0 and not dry:
			p.holdings[s][k] -= n * SYNTH_N
			p.codex_conv[s][k] -= n * SYNTH_N
			p.holdings[s][k + 1] += n
		made += n
	if made > 0 and not dry:
		p._cp = -1.0
	return made


# 일괄 처리용: 분해 후 살 수 있는 강화를 비용이 싼 순서로 모두 산다 (골드는 GOLD_SHARE 만큼만)
static func auto(p) -> int:
	var n := 0
	var gold_floor: float = p.gold * (1.0 - GOLD_SHARE)
	synth(p, 4)   # 유물은 먼저 합성(상위 등급 강화), 나머지 잉여는 분해. 장비·펫까지 합성하면 조각이 줄어 30일 도달이 5백 칸 느려짐
	for s in PlayerGame.SYS:
		melt(p, s)
	var again := true
	while again:
		again = false
		for s in PlayerGame.SYS:
			for t in range(TRACKS.size()):
				if t == 0 and p.gold - cost(p, s, 0) < gold_floor:
					continue
				if buy(p, s, t):
					n += 1
					again = true
	return n
