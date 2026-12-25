# Added: 개별 아이템 (장비·동료·펫·유물) — 등급별 5종(data/roster_*.csv 이름)을 하나씩 보유·강화·편성하고 도감으로 모음.
# 보유 장수는 기존 등급 보유 수(holdings)를 5종에 나눠 계산(첫 장은 등급마다 정해진 종류부터) — 뽑기·저장 구조는 그대로.
# 효과는 편성한 아이템만: 종류별로 전투력 또는 골드 획득 +%. 도감은 발견한 종류 수만큼 전투력 +0.2%씩.
# ponytail: 효과 종류 2개(전투력·골드) — 보스 피해·오프라인 등은 쓰는 곳이 생기면 EFFECT 에 추가
class_name Items
extends RefCounted

# Removed: const SYS := [0, 2, 3, 4]                  # 장비 · 동료 · 펫 · 유물 (스킬은 제외)
# Removed: const SYS := [2, 3]   # Modified: 동료 · 펫만
# Removed: const SYS := [3]
const SYS := []   # Modified: 펫도 도감(codex.gd)으로 옮김 — 개별 아이템 편성 시스템은 이제 쓰지 않음 (함수는 호환용으로 남김) / 옛: 펫만 — 동료는 companions.gd (핵심 뽑기) — 장비·유물은 등급 도감(codex.gd)으로 교체. SLOTS 의 0·4 는 함수 호환용으로 남김
const SLOTS := {0: 2, 2: 3, 3: 1, 4: 2}    # 시스템별 편성 칸
const VARIANTS := 5
# Removed: const EFFECT_NAMES := ["전투력", "골드 획득"]
# Removed: const EFFECT := {0: [0, 0, 0, 1, 1], 2: [0, 0, 0, 1, 0], 3: [1, 0, 1, 0, 1], 4: [0, 1, 0, 1, 0]}
# Removed: const EFFECT_NAMES := ["전투력", "골드 획득", "오프라인 시간"]   # Modified: 오프라인 시간 (자리 비움 보상 한도)
# Removed: const EFFECT_NAMES := ["전투력", "골드 획득", "오프라인 시간", "보스 피해"]   # Modified: 보스 피해 (보스전에서만 전투력 배율)
const EFFECT_NAMES := ["전투력", "골드 획득", "방치 시간", "보스 피해"]   # Modified: C-309 — 방치 보상 창과 같은 말로
# Removed: const EFFECT := {0: [0, 0, 0, 1, 1], 2: [0, 0, 0, 1, 0], 3: [1, 0, 1, 0, 1], 4: [0, 1, 0, 1, 2]}   # [시스템][종류] → 효과 (Modified: 유물 모래시계 = 오프라인 시간)
const EFFECT := {0: [0, 0, 0, 1, 1], 2: [0, 0, 0, 1, 0], 3: [1, 0, 1, 3, 1], 4: [0, 1, 0, 1, 2]}   # [시스템][종류] → 효과 (Modified: 펫 4번째 종류 = 보스 피해)
const MAX_LV := 20
const LV_STEP := 0.1      # 레벨당 효과 +10%
const CODEX_PCT := 0.002  # 도감 1종당 전투력 +0.2%


static func key(k: int, v: int) -> String:
	return "%d_%d" % [k, v]


# 등급 k 보유 장수 n 을 5종에 나눔: 종류 v 의 순번(order)이 n 보다 작으면 1장부터
static func count(p, s: int, k: int, v: int) -> int:
	var n: int = p.holdings[s][k]
	var order := (v + s + k) % VARIANTS
	# Removed: return 0 if n <= order else (n - 1 - order) / VARIANTS + 1
	return (0 if n <= order else (n - 1 - order) / VARIANTS + 1) + int(p.item_extra.get("%d_%d_%d" % [s, k, v], 0))   # Modified: 선택권·랜덤권으로 받은 종류별 추가분


# Added: 종류 선택권·랜덤권 — 소환 레벨 5단계마다 랜덤권, 10단계마다 선택권 (풀 최고 등급 바로 아래 등급)
#   (사용자 방향: 픽업 소환 대신 패키지·소환 레벨 단계 보상으로 원하는 종류를 모음)
const TICKET_EVERY := 5
const PICK_EVERY := 10


static func on_sumlv(p, s: int, lvl: int) -> void:
	if SYS.has(s) and lvl % TICKET_EVERY == 0:   # Modified: 동료·펫만 (장비·유물은 도감 — 선택권 대상 아님)
		p.item_tickets.append([s, maxi(p.pool_top() - 1, 0), lvl % PICK_EVERY == 0])
	elif lvl % TICKET_EVERY == 0 and not p.batch_cheat:   # Added: 루프 9회차 — 옛 편성 은퇴로 비어 있던 단계 보상 → 다이아 (장르 공통 소환 레벨 보상)
		p.gems += sumlv_gems(lvl)


static func sumlv_gems(lvl: int) -> float:   # Added: 소환 레벨 5단계마다 다이아 100 x 레벨
	return 100.0 * lvl


# 선택권은 v 를 골라야 함, 랜덤권은 v 무시. 받은 종류 v, 실패 -1
static func use_ticket(p, i: int, v := -1) -> int:
	if i < 0 or i >= p.item_tickets.size():
		return -1
	var t: Array = p.item_tickets[i]
	if t[2] and (v < 0 or v >= VARIANTS):
		return -1
	if not t[2]:
		v = randi() % VARIANTS
	var kk := "%d_%d_%d" % [t[0], t[1], v]
	p.item_extra[kk] = int(p.item_extra.get(kk, 0)) + 1
	p.item_tickets.remove_at(i)
	p._cp = -1.0
	return v


static func lv(p, s: int, k: int, v: int) -> int:
	return int(p.item_lv.get("%d_%s" % [s, key(k, v)], 0))


static func value(p, s: int, k: int, v: int) -> float:   # 효과 비율 (0.05 = +5%)
	return 0.01 * (k + 1) * (1.0 + LV_STEP * lv(p, s, k, v))


static func cost(p, s: int, k: int, v: int) -> float:   # 강화 비용 (그 시스템 조각)
	return 10.0 * (k + 1) * pow(1.3, lv(p, s, k, v))


static func can_up(p, s: int, k: int, v: int) -> bool:
	return count(p, s, k, v) > 0 and lv(p, s, k, v) < MAX_LV and float(p.frag[s]) >= cost(p, s, k, v)


static func upgrade(p, s: int, k: int, v: int) -> bool:
	if not can_up(p, s, k, v):
		return false
	p.frag[s] = float(p.frag[s]) - cost(p, s, k, v)
	p.item_lv["%d_%s" % [s, key(k, v)]] = lv(p, s, k, v) + 1
	p._cp = -1.0
	return true


static func team(p, s: int) -> Array:
	return p.formation.get(str(s), [])


# 편성 켜기/끄기. 칸이 차 있으면 false
static func toggle(p, s: int, k: int, v: int) -> bool:
	var t: Array = team(p, s).duplicate()
	var kk := key(k, v)
	if t.has(kk):
		t.erase(kk)
	elif count(p, s, k, v) > 0 and t.size() < SLOTS[s]:
		t.append(kk)
	else:
		return false
	p.formation[str(s)] = t
	p._cp = -1.0
	return true


# Added: 일괄 강화 — 편성한 아이템을 싼 것부터 조각이 될 때까지. 올린 횟수
static func upgrade_all(p, s: int) -> int:
	var n := 0
	while n < 1000:
		var best := []
		for kk in team(p, s):
			var kv: PackedStringArray = str(kk).split("_")
			var k := int(kv[0])
			var v := int(kv[1])
			if can_up(p, s, k, v) and (best.is_empty() or cost(p, s, k, v) < cost(p, s, best[0], best[1])):
				best = [k, v]
		if best.is_empty():
			break
		upgrade(p, s, best[0], best[1])
		n += 1
	return n


# 자동 편성: 보유한 것 중 효과가 큰 순서 (전투력 우선)
# Added: 자동 편성 결과가 지금 편성보다 좋은지 (점수 = 효과 값, 전투력 효과 +1 — auto_form 과 같은 기준)
static func _score(p, s: int, t: Array) -> float:
	var sc := 0.0
	for kk in t:
		var kv: PackedStringArray = str(kk).split("_")
		if count(p, s, int(kv[0]), int(kv[1])) > 0:
			sc += value(p, s, int(kv[0]), int(kv[1])) + (1.0 if EFFECT[s][int(kv[1])] == 0 else 0.0)
	return sc


# Added: 칸이 꽉 찼을 때 가장 약한(점수 낮은) 편성 아이템과 교체. 바뀐 아이템 키, 못 바꾸면 ""
static func weakest(p, s: int) -> String:
	var w := ""
	var ws := INF
	for kk in team(p, s):
		var sc := _score(p, s, [kk])
		if sc < ws:
			ws = sc
			w = str(kk)
	return w


# Added: 편성하면 이득인 아이템인지 (빈 칸이 있거나, 가장 약한 편성 아이템보다 점수가 높음)
static func is_upgrade(p, s: int, k: int, v: int) -> bool:
	if count(p, s, k, v) <= 0 or team(p, s).has(key(k, v)):
		return false
	if team(p, s).size() < SLOTS[s]:
		return true
	return _score(p, s, [key(k, v)]) > _score(p, s, [weakest(p, s)]) + 0.0001


static func replace_weakest(p, s: int, k: int, v: int) -> String:
	var t: Array = team(p, s)
	var w := weakest(p, s)
	if w == "" or t.has(key(k, v)) or count(p, s, k, v) <= 0:
		return ""
	t[t.find(w)] = key(k, v)
	p.formation[str(s)] = t
	p._cp = -1.0
	return w


static func auto_better(p, s: int) -> bool:
	var had: bool = p.formation.has(str(s))   # 한 번도 편성 안 한 상태(P9 자동 편성 조건)는 그대로 둠
	var cur: Array = team(p, s).duplicate()
	auto_form(p, s)
	var best := _score(p, s, team(p, s))
	if had:
		p.formation[str(s)] = cur
	else:
		p.formation.erase(str(s))
	p._cp = -1.0
	return best > _score(p, s, cur) + 0.0001


static func auto_form(p, s: int) -> void:
	var c: Array = []
	for k in range(Formulas.GRADE_COUNT):
		for v in range(VARIANTS):
			if count(p, s, k, v) > 0:
				c.append([value(p, s, k, v) + (1.0 if EFFECT[s][v] == 0 else 0.0), key(k, v)])
	c.sort_custom(func(a, b): return a[0] > b[0])
	var t: Array = []
	var used := {}   # Modified: 서로 다른 종류를 먼저 (동료 파티 시너지), 남는 칸은 그다음 순서
	for it in c:
		var vv: String = str(it[1]).split("_")[1]
		if t.size() < SLOTS[s] and (s != 2 or not used.has(vv)):   # Modified: 종류 우선은 시너지가 있는 동료만
			t.append(it[1])
			used[vv] = true
	for it in c:
		if t.size() < SLOTS[s] and not t.has(it[1]):
			t.append(it[1])
	# Removed: for i in range(mini(SLOTS[s], c.size())): t.append(c[i][1])
	p.formation[str(s)] = t
	p._cp = -1.0


static func _mult(p, eff: int) -> float:
	var m := 1.0
	for s in SYS:
		# C-211 — 길·시련 없앰
		# Removed: if p.trial == "solo" and (s == 2 or s == 3):
		# Removed: 	continue
		for kk in team(p, s):
			var kv: PackedStringArray = str(kk).split("_")
			var k := int(kv[0])
			var v := int(kv[1])
			if EFFECT[s][v] == eff and count(p, s, k, v) > 0:
				m *= 1.0 + value(p, s, k, v)
	return m


# Added: 오프라인 보상 한도 배율 (편성한 모래시계)
static func offline_mult(p) -> float:
	return _mult(p, 2)


# Added: 보스에 막혔을 때 추천할 보스 피해 펫 — 가진 것 중 가장 높은 등급, 이미 편성했으면 ""
static func boss_pet(p) -> String:
	if SYS.is_empty():   # Added: 펫이 도감으로 옮겨져 편성할 펫이 없음 (도감 펫은 늘 효과)
		return ""
	for k in range(Formulas.GRADE_COUNT - 1, -1, -1):
		for v in range(VARIANTS):
			if EFFECT[3][v] == 3 and count(p, 3, k, v) > 0:
				return "" if team(p, 3).has(key(k, v)) else key(k, v)
	return ""


# Added: 보스 피해 배율 (편성한 보스 피해 펫, 보스전에서만)
static func boss_mult(p) -> float:
	return _mult(p, 3)


static func discovered(p, s: int) -> int:
	var n := 0
	for k in range(Formulas.GRADE_COUNT):
		for v in range(VARIANTS):
			if count(p, s, k, v) > 0:
				n += 1
	return n


static func codex_mult(p) -> float:
	if p.batch_cheat:   # 치트(봇) 경로는 꺼 둠 — 수집 세트(sets.gd)와 같게, 시뮬레이션 기준선 유지
		return 1.0
	var n := 0
	for s in SYS:
		n += discovered(p, s)
	# Removed: return 1.0 + CODEX_PCT * n
	return (1.0 + CODEX_PCT * n) * (1.0 + SET_PCT * sets(p))   # Modified: 등급 세트 보너스


# Added: 등급 세트 — 한 시스템에서 같은 등급 5종을 모두 모으면 세트 1개 (세트당 전투력 +0.5%)
const SET_PCT := 0.005


static func grade_set(p, s: int, k: int) -> bool:
	for v in range(VARIANTS):
		if count(p, s, k, v) <= 0:
			return false
	return true


static func sets(p, only_s := -1) -> int:
	var n := 0
	for s in SYS:
		if only_s >= 0 and s != only_s:
			continue
		for k in range(Formulas.GRADE_COUNT):
			if grade_set(p, s, k):
				n += 1
	return n


# Added: 도감 달성 보상 — 발견 종류 수 단계마다 다이아 (한 번씩)
# Removed: const CODEX_GOALS := [10, 25, 50, 100, 150, 200, 250, 300]
# Removed: const CODEX_GOALS := [10, 25, 50, 75, 100, 150, 180, 214]   # Modified: 동료·펫 150종 + 장비·유물 64종
# Removed: const CODEX_GOALS := [10, 25, 40, 60, 80, 100, 120, 164]
# Removed: const CODEX_GOALS := [10, 25, 40, 55, 70, 85, 100, 119]
const CODEX_GOALS := [10, 25, 45, 65, 85, 105, 125, 149]   # Modified: 장비·스킬·펫·유물 124종 + 동료 25명 / Modified: 장비·펫·유물 94종 + 동료 25명 / Modified: 펫 75종 + 장비·유물 64종 + 동료 25명
const CODEX_GEMS := [100.0, 200.0, 300.0, 500.0, 800.0, 1000.0, 1500.0, 3000.0]


static func discovered_all(p) -> int:
	var n := Companions.discovered(p)   # Modified: 스킬 포함 — 도감 시스템 전부
	for cs in Codex.SYS:
		n += Codex.discovered(p, cs)
	# Removed: var n := Codex.discovered(p, 0) + Codex.discovered(p, 3) + Codex.discovered(p, 4) + Companions.discovered(p)   # Modified: 펫 도감   # Modified: 동료 포함 / Modified: 장비·유물 도감도 달성 보상에 포함
	for s in SYS:
		n += discovered(p, s)
	return n


static func codex_score(p) -> int:   # Added: P-9 — 도감 점수: 한 종에 1점, 별 하나에 1점
	var n := discovered_all(p)
	for it in Codex.items:
		n += Codex.lv(p, it["id"])
	for c in Companions.all:
		n += Companions.star(p, c["id"])
	return n


static func codex_goal(i: int) -> int:   # Added: P-9 — 표가 끝난 뒤에는 100점마다 끝없이
	return CODEX_GOALS[i] if i < CODEX_GOALS.size() else 100 * (i - CODEX_GOALS.size() + 2)


static func codex_gems(i: int) -> float:   # Added: P-9
	return CODEX_GEMS[mini(i, CODEX_GEMS.size() - 1)]


static func codex_ready(p) -> int:   # 받을 수 있는 다음 단계 번호, 없으면 -1
	# Removed: var d := discovered_all(p)
	# Removed: for i in range(CODEX_GOALS.size()):
	# Removed: 	if not p.codex_claimed.has(i) and d >= CODEX_GOALS[i]:
	# Removed: 		return i
	var d := codex_score(p)   # Modified: P-9 — 모은 종류 수 → 점수
	var i := 0
	while codex_goal(i) <= d:
		if not p.codex_claimed.has(i):
			return i
		i += 1
	return -1


static func codex_claim(p) -> float:   # 받을 수 있는 단계를 모두 받고 합계 다이아
	var got := 0.0
	var i := codex_ready(p)
	while i >= 0:
		p.codex_claimed.append(i)
		p.gems += codex_gems(i)   # Modified: P-9
		got += codex_gems(i)
		i = codex_ready(p)
	return got


# Added: 파티 시너지 — 동료 3칸을 서로 다른 직업(종류)으로 채우면 전투력 +5%
const SYNERGY_PCT := 0.05


static func synergy(p) -> bool:
	return false   # Modified: 파티 시너지는 동료(companions.gd)로 옮김 — 아래는 옛 코드
	# C-211 — 길·시련 없앰
	# Removed: if p.trial == "solo":
	# Removed: 	return false
	var vs := {}
	for kk in team(p, 2):
		var kv: PackedStringArray = str(kk).split("_")
		if count(p, 2, int(kv[0]), int(kv[1])) > 0:
			vs[kv[1]] = true
	return vs.size() >= SLOTS[2]


static func cp_mult(p) -> float:
	return _mult(p, 0) * codex_mult(p) * (1.0 + SYNERGY_PCT if synergy(p) else 1.0)   # Modified: 파티 시너지


static func gold_mult(p) -> float:
	return _mult(p, 1)


# Added: 등급 단계별 그림 (등급 3개마다 테두리·반짝임이 화려해짐 — tools/gen_icons.py tiericon)
static func icon(s: int, k: int, v: int) -> String:
	# Removed: return "res://assets/icons/item_%d_%d_t%d.png" % [s, v, mini(k / 3, 4)]
	return "res://assets/icons/item_%d_%d_g%d.png" % [s, v, clampi(k, 0, 14)]   # Modified: 등급마다 색이 다른 그림 (단계 테두리 + 색 변형)


static func name_of(s: int, k: int, v: int) -> String:
	var ns: Array = Roster.names(s, k)
	return ns[v] if v < ns.size() else "%s %d" % [PlayerGame.GRADE_NAMES[k], v + 1]
