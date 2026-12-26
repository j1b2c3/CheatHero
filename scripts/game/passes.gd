# Added: 시즌 패스(28일, 30단계)와 성장 패스(승급 5단마다 20구간) (25 문서 2장, data/pass_rewards.csv).
# 시즌 포인트 = 일일·주간 미션 포인트를 하루/주가 끝날 때 쌓은 값 + 오늘/이번 주 진행분. 한계(차기): 시즌 외형 아이템, 결제 포인트 환급.
class_name Passes
extends RefCounted

# Removed: const SEASON_NORMAL_WON := 33000.0
const SEASON_NORMAL_WON := 9900.0   # Modified: P-4 — 실제 방치형 패스 가격대
# Removed: const SEASON_SUPER_WON := 66000.0
const SEASON_SUPER_WON := 19000.0     # 일반 위에 더하는 가격
# Removed: const GROWTH_WON := 16500.0
const GROWTH_WON := 5500.0           # 구간마다
const SEASON_DAYS := 28
# Added: 시즌 테마 12종 순환 (22 문서 2.1). 이름 표시와 시즌 전환 토스트만. 한계(차기): 이벤트 화폐·상점, 한정 픽업, 이벤트 영웅, 시즌 도감
const THEMES := ["벚꽃", "우주 소풍", "해변", "장마 개구리", "여름 축제", "한가위", "할로윈", "단풍 등산", "크리스마스", "설날", "유령 저택", "졸업식"]
static var _rows := {"시즌": [], "성장": []}


static func _ensure() -> void:
	if not _rows["시즌"].is_empty():
		return
	var f := FileAccess.open("res://data/pass_rewards.csv", FileAccess.READ)
	if f == null:
		return
	f.get_csv_line()
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() >= 6 and r[0] != "":
			var req := int("".join(r[2].split("승급 ")).replace("단", ""))   # 시즌: 숫자, 성장: "승급 5단"
			_rows[r[0]].append({"level": int(r[1]), "req": req, "free": _gems(r[3]), "normal": float(r[4]), "super": float(r[5]) if r[5] != "" else 0.0})


# "다이아 100" → 100, "소환권 5 + 시즌 외형" → 500 (소환권 1장 = 다이아 100)
static func _gems(t: String) -> float:
	var n := 0.0
	for part in t.split("+"):
		var w := part.strip_edges().split(" ")
		if w.size() >= 2 and w[1].is_valid_int():
			n += float(w[1]) * (100.0 if w[0] == "소환권" else 1.0)
	return n


static func rows(kind: String) -> Array:
	_ensure()
	return _rows[kind]


# Added: 시즌 이벤트 영웅 (25 문서 7.2, 수확형 근사). 시즌 포인트 500 이상이면 시즌마다 1명 무료 획득, 받은 수 x0.02 (최대 5명 = x1.10)로 전투력(증표 효과 자리)에 곱함.
# 한계(차기): 질풍형(질주 x1.15)·패키지 ★5·픽업 소환·고유 외형은 없음. 치트 플레이는 자동 수령하지 않음(받기 버튼)
const HERO_POINTS := 500
const HERO_MULT := 1.5   # Added: P-10 — 시즌마다 전투력 x1.5, 한도 없음


static func hero_mult(p) -> float:
	# Removed: return 1.0 + 0.02 * mini(p.hero_count, 5)
	return pow(HERO_MULT, p.hero_count)   # Modified: P-10 — 28일에 한 번 받는데 +2%에 다섯 번뿐이던 것


static func hero_ready(p) -> bool:
	# Removed: return p.hero_season != p.season_idx and season_points(p) >= HERO_POINTS
	return p.hero_season != p.season_idx and season_points(p) >= HERO_POINTS   # Modified: C-332 — 5번이면 더 오르지 않는데 [받기]가 계속 나오던 것


static func claim_hero(p) -> bool:
	if not hero_ready(p):
		return false
	p.hero_season = p.season_idx
	p.hero_count += 1
	p._cp = -1.0
	return true


static func theme(idx: int) -> String:
	return THEMES[idx % THEMES.size()]


static func season_of(p) -> int:
	return (p.day - 1) / SEASON_DAYS


static func season_points(p) -> int:
	return p.season_banked + Daily.points(p) + Daily.wpoints(p)


static func season_step(p) -> Array:   # Added: C-237 — [도달한 단계, 다음 단계까지 모은 점수, 다음 단계에 드는 점수], 다 채우면 [30, 1, 1]
	var last := 0.0
	var sp := float(season_points(p))
	for rw in rows("시즌"):
		if sp < rw["req"]:
			return [int(rw["level"]) - 1, sp - last, float(rw["req"]) - last]
		last = rw["req"]
	return [rows("시즌").size(), 1.0, 1.0]


# Added: C-490 — 시즌 교환소: 시즌 점수 1점 = 주화 10개. 쓴 만큼만 season_buys 에 남고, 시즌이 바뀌면 함께 사라짐
const COIN_PER_POINT := 10
const SHOP := {"cos": [12000, 1], "ticket": [6000, 1], "gem": [1500, 5], "stone": [1500, 3], "gold": [1500, 3], "mat": [1500, 3], "rune": [1500, 3]}   # [값, 시즌 한도]


static func coins(p) -> int:
	var n := season_points(p) * COIN_PER_POINT
	for id in p.season_buys:
		n -= int(SHOP[id][0]) * int(p.season_buys[id]) if SHOP.has(id) else 0
	return n


static func shop_left(p, id: String) -> int:
	return int(SHOP[id][1]) - int(p.season_buys.get(id, 0))


static func shop_item(p, id: String) -> Array:   # [[그림들], 양]
	match id:
		"ticket": return [["tab_패스"], 1.0]
		"gem": return [["cur_gem"], 1000.0]
		"stone": return [["cur_stone"], float(CheatModel.stone_per_day(p.tier))]
		"gold": return [["cur_gold"], Daily.gold_hours(p, 8.0)]
		"mat", "rune":   # 강화 던전 9회분
			var rw: Array = Dungeons.rewards(p, 1)[2 if id == "mat" else 1]
			return [rw[0], ceilf(rw[1] * 9.0)]
	return [[], 1.0]


static func shop_can(p, id: String) -> bool:
	return shop_left(p, id) > 0 and coins(p) >= int(SHOP[id][0]) and (id != "cos" or Packages.costume_of(p) != "")


static func shop_buy(p, id: String) -> bool:
	if not shop_can(p, id):
		return false
	var it := shop_item(p, id)
	match id:
		"cos": Companions.wear_new(p, Packages.costume_of(p))
		"mat":
			for k in range(p.mats.size()):
				p.mats[k] = float(p.mats[k]) + it[1]
		"rune": p.runes += it[1]
		_: _give(p, [it[0][0], it[1]])
	p.season_buys[id] = int(p.season_buys.get(id, 0)) + 1
	return true


# 하루가 끝날 때(미션 초기화 직전) 포인트 적립, 주가 끝날 때 주간 포인트 적립
static func bank(p, week_ends: bool) -> void:
	p.season_banked += Daily.points(p)
	if week_ends:
		p.season_banked += Daily.wpoints(p)


# 시즌이 바뀌면 (치트면) 못 받은 무료·구매 보상을 자동 수령하고 새 시즌으로
static func new_season_check(p, auto: bool) -> void:
	if season_of(p) != p.season_idx:
		p.season_msg = "%s 시즌 종료 → %s 시즌 시작" % [theme(p.season_idx), theme(season_of(p))]   # Added: 시즌 전환 토스트
		if auto:
			for lv in range(1, 31):
				claim_season(p, lv)
		elif not p.batch_cheat:   # Added: C-531 — 못 받은 칸이 시즌이 끝나면 (산 패스까지) 사라지던 것 → 우편
			claim_hero(p)
			Mailbox.keep(p, "시즌 패스 보상", func():
				for lv in range(1, rows("시즌").size() + 1):
					claim_season(p, lv))
		p.season_idx = season_of(p)
		Packages.trigger(p, "lim_season")   # Added: BM
		p.season_banked = 0
		p.season_buys = {}   # Added: C-490
		p.season_claimed = {}
		p.season_owned = 0
		if not p.batch_cheat:   # Added: C-536
			WorldOpen.start_season(p)


# Added: C-209 — 90칸이 모두 같은 다이아이던 시즌 패스 → 칸마다 다이아·골드·재료·등급 선택권 [그림 이름, 양]
static func base(p) -> Array:   # [골드 1시간, 강화 던전 1회 재료]
	return [Daily.gold_hours(p, 1.0), maxf(Dungeons.rewards(p, 1)[2][1], 15.0)]


static func item(p, level: int, key: String, bs := []) -> Array:
	if key != "f" and level % 10 == 0:
		return ["tab_패스", 1.0]
	var n := float({"f": 1, "n": 2, "s": 4}[key])
	if level % 5 == {"f": 3, "n": 2, "s": 4}[key]:
		return ["mat_%d" % ((level / 5 + level) % 5), n * float((base(p) if bs.is_empty() else bs)[1])]
	if level % 5 == {"f": 4, "n": 4, "s": 2}[key]:
		return ["cur_gold", n * float((base(p) if bs.is_empty() else bs)[0])]
	return ["cur_gem", float(rows("시즌")[level - 1][{"f": "free", "n": "normal", "s": "super"}[key]])]


static func _give(p, it: Array) -> void:   # Added: C-209
	match it[0]:
		"cur_gem": p.gems += it[1]
		"cur_gold": p.gold += it[1]
		"cur_stone": p.stones += int(it[1])   # Added: C-460
		"rune": p.runes += it[1]   # Added: C-531 — 우편
		"tab_패스": p.bonus_tickets += int(it[1])
		_:
			var k := int(str(it[0]).trim_prefix("mat_"))
			p.mats[k] = float(p.mats[k]) + it[1]


static func claim_season(p, level: int) -> float:
	var row: Dictionary = rows("시즌")[level - 1]
	if season_points(p) < row["req"]:
		return 0.0
	var got := 0.0
	if not p.season_claimed.has("f%d" % level):
		p.season_claimed["f%d" % level] = true
		got += row["free"]
		_give(p, item(p, level, "f"))   # Added: C-209
	if p.season_owned >= 1 and not p.season_claimed.has("n%d" % level):
		p.season_claimed["n%d" % level] = true
		got += row["normal"]
		_give(p, item(p, level, "n"))   # Added: C-209
	if p.season_owned >= 2 and not p.season_claimed.has("s%d" % level):
		p.season_claimed["s%d" % level] = true
		got += row["super"]
		_give(p, item(p, level, "s"))   # Added: C-209
	# Removed: p.gems += got
	# Modified: C-209 — 받는 것은 _give 가 넣고, 돌려주는 값은 다이아로 친 값
	return got


static func buy_season(p, super_: bool) -> bool:
	var price := SEASON_SUPER_WON if super_ else SEASON_NORMAL_WON
	if (super_ and p.season_owned != 1) or (not super_ and p.season_owned != 0) or p.won < price:
		return false
	p.won -= price
	p.spent_total += price
	p.season_owned = 2 if super_ else 1
	return true


static func growth_level_open(p, level: int) -> bool:
	return p.tier >= rows("성장")[level - 1]["req"]


static func claim_growth(p, level: int) -> float:
	var row: Dictionary = rows("성장")[level - 1]
	if not growth_level_open(p, level):
		return 0.0
	var got := 0.0
	if not p.growth_claimed.has("f%d" % level):
		p.growth_claimed["f%d" % level] = true
		got += row["free"]
	if p.growth_bought.has("%d" % level) and not p.growth_claimed.has("n%d" % level):
		p.growth_claimed["n%d" % level] = true
		got += row["normal"]
	p.gems += got
	return got


static func buy_growth(p, level: int) -> bool:
	if level < 1 or level > 20 or p.growth_bought.has("%d" % level) or p.won < GROWTH_WON:
		return false
	p.won -= GROWTH_WON
	p.spent_total += GROWTH_WON
	p.growth_bought["%d" % level] = true
	return true


# Added: C-29 — 패스 보상표 한 칸의 상태: 0 잠김, 1 받을 수 있음, 2 받음 (key: f 무료, n 일반, s 슈퍼)
static func cell(p, kind: String, level: int, key: String) -> int:
	var season := kind == "시즌"
	if (p.season_claimed if season else p.growth_claimed).has("%s%d" % [key, level]):
		return 2
	var own: bool = key == "f" or (p.season_owned >= (1 if key == "n" else 2) if season else p.growth_bought.has("%d" % level))
	return 1 if own and reached(p, kind, level) else 0


static func reached(p, kind: String, level: int) -> bool:
	return season_points(p) >= rows("시즌")[level - 1]["req"] if kind == "시즌" else growth_level_open(p, level)


static func ready(p, kind: String) -> bool:
	# Removed: return range(1, rows(kind).size() + 1).any(func(lv): return (["f", "n", "s"] if kind == "시즌" else ["f", "n"]).any(func(k): return cell(p, kind, lv, k) == 1))
	var pts: int = season_points(p) if kind == "시즌" else p.tier   # Modified: C-480 — 칸마다 점수를 다시 셈하던 것 → 한 번만 셈하고, 닿지 못한 단계에서 멈춤
	return range(1, rows(kind).size() + 1).filter(func(lv): return pts >= rows(kind)[lv - 1]["req"]).any(func(lv): return (["f", "n", "s"] if kind == "시즌" else ["f", "n"]).any(func(k): return cell(p, kind, lv, k) == 1))
