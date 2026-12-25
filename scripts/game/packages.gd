# Added: 재설계 — 치트 없는 과금 패키지 (D:\agent\CheatHero_재설계_무치트_패키지.md)
# 정가(₩)는 보여 주고 실제 결제 금액은 정가 x CHECKOUT_MULT (지금 0원).
# 결제 = 모자란 V₩를 채운 뒤 기존 구매 함수를 그대로 호출 → 입장권·골드 상자·패스·영구 상품 흐름을 고치지 않음.
# 0원이어도 무한 구매면 게임이 끝나므로 상품마다 기간 한도를 둔다 (게임 일차 기준).
class_name Packages
extends RefCounted

const CHECKOUT_MULT := 0.0   # 1.0 으로 바꾸면 정가 결제
const GEM_MULT := 1.0   # Added: 밸런스 손잡이 — 패키지 다이아 구성 배율 (2단계 측정으로 정함)
const CATS := ["추천", "메뉴", "다이아", "정기", "성장", "영구"]   # Modified: 메뉴별 패키지 분류 추가
# id → [분류, 한도, 기간]   기간: day·week·month(30일)·once·tier(승급 단마다)·world(월드마다)
const CATALOG := {
	"pkg_newbie": ["추천", 1, "once"],
	"today_deal": ["추천", 1, "day"],
	"wall_support": ["추천", 1, "day"],
	"pkg_tier": ["추천", 1, "tier"],
	"pkg_world": ["추천", 1, "world"],
	# Removed: "diamond_1": ["다이아", 1, "day"],
	"diamond_1": ["다이아", 1, "week"],   # Modified: P-4 — 하루 → 주
	# Removed: "diamond_10": ["다이아", 1, "day"],
	"diamond_10": ["다이아", 1, "week"],   # Modified: P-4 — 하루 → 주
	# Removed: "diamond_100": ["다이아", 1, "day"],
	"diamond_100": ["다이아", 1, "week"],   # Modified: P-4 — 하루 → 주
	# Removed: "diamond_1000": ["다이아", 1, "day"],
	"diamond_1000": ["다이아", 1, "week"],   # Modified: P-4 — 하루 → 주
	# Removed: "diamond_vault": ["다이아", 1, "month"],
	"diamond_vault": ["다이아", 1, "week"],   # Modified: P-4 — 1억 원 → 119,000원 (앱 마켓 상품 가격대)
	"daily": ["정기", 1, "day"],
	"daily_ticket": ["정기", 1, "day"],
	"weekly": ["정기", 1, "week"],
	"weekly_ticket": ["정기", 1, "week"],
	"monthly": ["정기", 1, "month"],
	"monthly_premium": ["정기", 1, "month"],
	"monthly_ticket": ["정기", 1, "month"],
	"daily_growth": ["성장", 1, "day"],
	"weekly_growth": ["성장", 1, "week"],
	"weekly_box": ["성장", 1, "week"],
	"monthly_growth": ["성장", 1, "month"],
	"event_hero": ["성장", 1, "month"],
	"season_limited": ["성장", 1, "month"],
	# Removed: "lucky_box": ["성장", 10, "day"],
	"lucky_box": ["성장", 5, "day"],   # Modified: P-4 — 하루 11만 원어치 → 5,500원어치
	"sys_equip": ["메뉴", 1, "week"],   # Added: 메뉴별 패키지 (3단계)
	"sys_skill": ["메뉴", 1, "week"],
	"sys_comp": ["메뉴", 1, "week"],
	"sys_pet": ["메뉴", 1, "week"],
	"sys_relic": ["메뉴", 1, "week"],
	"summon_up": ["메뉴", 1, "week"],
	"gold_boost": ["메뉴", 3, "day"],
	"gold_vault": ["메뉴", 1, "week"],
	"stone_pkg": ["메뉴", 1, "day"],
	"adventure_pkg": ["메뉴", 1, "day"],
	"speed2x": ["영구", 1, "once"],
	"ad_remove": ["영구", 1, "once"],
	# Removed: "costume": ["영구", 1, "once"],
	# Removed: "wings": ["영구", 1, "once"],
	# Removed: "mount": ["영구", 1, "once"],
}
# Added: 다이아 말고 주는 것 — gold_h: 지금 사냥 속도로 N시간분 골드, stone_days: 승급석 N일치
# Removed: const EXTRA := {"gold_boost": {"gold_h": 2.0}, "gold_vault": {"gold_h": 8.0}, "stone_pkg": {"stone_days": 1}, "adventure_pkg": {"gold_h": 4.0, "stone_days": 1}}
# Modified: pick = 그 시스템 종류 선택권 N장 (사용자 방향: 픽업 소환 대신 패키지로 선택권)
const EXTRA := {"gold_boost": {"gold_h": 2.0}, "gold_vault": {"gold_h": 8.0}, "stone_pkg": {"stone_days": 1}, "adventure_pkg": {"gold_h": 4.0, "stone_days": 1},
		# Removed: "sys_equip": {"pick": [0, 1]}, "sys_comp": {"pick": [2, 1]}, "sys_pet": {"pick": [3, 1]}, "sys_relic": {"pick": [4, 1]}}
		"sys_equip": {"pick": [0, 1]}, "sys_skill": {"pick": [1, 1]}, "sys_comp": {"pick": [2, 1]}, "sys_pet": {"pick": [3, 1]}, "sys_relic": {"pick": [4, 1]}}   # Modified: C-333 — 같은 값인데 스킬만 확정 1장이 없던 것
# Added: P-4 — 월정액: 산 날부터 30일 동안 매일 우편으로 오는 다이아 (mailbox.gd). 즉시 주는 몫은 products.csv
const SUB := {"monthly": 1500.0, "monthly_premium": 3000.0}
const SUB_DAYS := 30
# Added: 메뉴(페이지) → 그 메뉴 성장에 맞는 패키지 (페이지 머리의 [패키지] 버튼)
const MENU_PKG := {
	"장비": ["sys_equip", "summon_up", "daily_growth"], "스킬": ["sys_skill", "summon_up", "daily_growth"],
	"동료": ["sys_comp", "summon_up", "daily_growth"], "펫": ["sys_pet", "summon_up", "daily_growth"],
	"유물": ["sys_relic", "summon_up", "daily_growth"], "소환": ["summon_up", "daily_ticket", "weekly_ticket", "monthly_ticket", "lucky_box"],
	"성장": ["gold_boost", "gold_vault", "stone_pkg", "pkg_tier"], "특성": ["pkg_tier", "weekly_growth"],
	"모험": ["adventure_pkg", "stone_pkg", "weekly_box"], "미션": ["daily", "weekly", "monthly"],
	"기록": ["event_hero", "season_limited"], "일괄": ["speed2x", "ad_remove"], "설정": ["ad_remove", "speed2x"],
}
const PERIOD_NAME := {"day": "하루", "week": "주", "month": "30일", "once": "계정", "tier": "승급 단마다", "world": "월드마다"}


static func ids(cat: String) -> Array:
	return CATALOG.keys().filter(func(id): return CATALOG[id][0] == cat)


static func period_key(p, per: String) -> String:
	match per:
		"day":
			return "d%d" % p.day
		"week":
			return "w%d" % Daily.week_of(p, p.day)
		"month":
			return "m%d" % ((p.day - 1) / 30)
		"tier":
			return "t%d" % p.tier
		"world":
			# Removed: return "W%d" % Formulas.world_of(maxi(p.g, 1))
			return "W%d" % Formulas.world_of(clampi(p.g, 1, Formulas.TOTAL))   # Modified: 엔딩 뒤 "W11" 새 회차로 월드 진입 패키지가 다시 열리던 것
	return "o"


static func bought(p, id: String) -> int:
	var r: Array = p.pkg_buys.get(id, ["", 0])
	return int(r[1]) if r[0] == period_key(p, CATALOG[id][2]) else 0


static func again(p, id: String) -> String:   # Added: C-183 — 다 산 상품을 다시 살 수 있는 때
	match CATALOG[id][2]:
		"day":
			return "내일"
		"week":
			return "%d일 뒤" % Daily.week_days_left(p)
		"month":
			return "%d일 뒤" % (30 - (p.day - 1) % 30)
		"tier":
			return "다음 승급"
		"world":
			return "다음 월드"
	return "구매 완료"


static func left(p, id: String) -> int:
	return int(CATALOG[id][1]) - bought(p, id)


# 지금 살 수 있는 상품인지 (조건부 상품은 조건이 맞을 때만 목록에 보임)
static func shown(p, id: String) -> bool:
	match id:
		"pkg_newbie":
			return p.day <= 7
		"wall_support":
			# Removed: return p.blocked
			return p.blocked or p.farming   # Modified: C-22 — 스킬이 켜질 때마다 상점에서 사라지던 것 → 보스를 넘을 때까지
		"pkg_tier":
			return p.tier >= 1
	return true


static func can_buy(p, id: String) -> bool:
	if not CATALOG.has(id) or not p.products.has(id) or not shown(p, id) or left(p, id) <= 0:
		return false
	return not (id in PlayerGame.ONE_TIME and p.owned[id])


static func price(p, id: String) -> float:
	return float(p.products[id]["price"])


static func value(p, id: String) -> int:   # Added: C-70 — 가장 싼 다이아 상품 대비 다이아 효율 % (10 단위)
	var pr := price(p, id)
	var base: float = p.products["diamond_1"]["diamonds"] / price(p, "diamond_1")
	# Removed: return roundi(p.products[id]["diamonds"] * GEM_MULT / pr / base * 10.0) * 10 if pr > 0.0 else 0
	return roundi((p.products[id]["diamonds"] + SUB.get(id, 0.0) * SUB_DAYS) * GEM_MULT / pr / base * 10.0) * 10 if pr > 0.0 else 0   # Modified: P-4 — 월정액은 매일 오는 몫까지


static func pay_amount(list_price: float) -> float:
	return list_price * CHECKOUT_MULT


static func contents(p, id: String) -> String:
	if id in PlayerGame.ONE_TIME:
		# Removed: return {"speed2x": "2배속 영구", "ad_remove": "광고 제거 영구", "costume": "코스튬 (전투력 x1.5)", "wings": "날개 (전투력 x1.5)", "mount": "탈것 (전투력 x1.5)"}[id]
		# Removed: return {"speed2x": "2배속 영구", "ad_remove": "광고 제거 영구", "costume": "코스튬 (전투력 x1.8)", "wings": "날개 (전투력 x1.8)"}[id]   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
		# Removed: return {"speed2x": "2배속 영구", "ad_remove": "광고 제거 영구", "costume": "왕관 (전투력 x1.8)", "wings": "날개 (전투력 x1.8)"}[id]   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음) / C-345 — 이름은 코스튬인데 왕관만 주던 것
		return {"speed2x": "2배속 영구", "ad_remove": "광고 제거 영구"}[id]   # Modified: C-346 — 왕관·날개 없앰
	if id == "lucky_box":
		return "다이아 %s ~ %s (10%% 확률 3배 대박)" % [NumFmt.korean(p.products[id]["diamonds"] * GEM_MULT * 0.5), NumFmt.korean(p.products[id]["diamonds"] * GEM_MULT * 3.0)]
	var parts := []
	if p.is_diamond_product(id) and not p.pkg_buys.has(id):   # Added: 첫 구매 2배 표시
		return "다이아 %s (첫 구매 2배!)" % NumFmt.korean(p.products[id]["diamonds"] * GEM_MULT * 2.0)
	if p.products[id]["diamonds"] > 0.0:
		parts.append("다이아 %s" % NumFmt.korean(p.products[id]["diamonds"] * GEM_MULT))
	var ex: Dictionary = EXTRA.get(id, {})
	if SUB.has(id):   # Added: P-4
		parts.append("%d일 동안 매일 %s" % [SUB_DAYS, NumFmt.korean(SUB[id])])
	if ex.has("gold_h"):
		parts.append("골드 %d시간분" % int(ex["gold_h"]))
	if ex.has("stone_days"):
		parts.append("승급석 %d일치" % int(ex["stone_days"]))
	if ex.has("pick"):   # Added
		# Removed: parts.append("%s 종류 선택권 %d장" % [PlayerGame.SYSTEM_NAMES[ex["pick"][0]], ex["pick"][1]])
		parts.append(("%s 종류 선택권 %d장" if Items.SYS.has(int(ex["pick"][0])) else "%s 상위 등급 확정 %d장") % [PlayerGame.SYSTEM_NAMES[ex["pick"][0]], ex["pick"][1]])   # Modified: 장비·유물은 도감
	return " + ".join(parts)


# 결제창 공통: 모자란 V₩를 채움 (치트 충전 아님 — 치트 기록·엔딩 연출에 안 잡힘)
static func cover(p, list_price: float) -> void:
	if p.won < list_price:
		p.paid_total += pay_amount(list_price - p.won)
		p.won = list_price


# 패키지 구매. 성공하면 얻은 다이아 수(영구 상품은 0)를, 실패하면 -1을 돌려줌
static func purchase(p, id: String) -> float:
	if not can_buy(p, id):
		return -1.0
	var pr := price(p, id)
	var first: bool = p.is_diamond_product(id) and not p.pkg_buys.has(id)   # Added: 다이아 상품 첫 구매 2배 (장르 공통)
	cover(p, pr)
	var got := 0.0
	if id in PlayerGame.ONE_TIME or p.is_diamond_product(id):
		var g0: float = p.gems
		if not p.buy(id, 1):
			return -1.0
		got = p.gems - g0
		if first:
			p.gems += got   # Added: 첫 구매 2배
			got *= 2.0
		p.gems += got * (GEM_MULT - 1.0)   # Added: 구성 배율
		got *= GEM_MULT
	else:
		p.won -= pr
		p.spent_total += pr
		got = float(p.products[id]["diamonds"]) * GEM_MULT   # Modified: 구성 배율
		if id == "lucky_box":   # 10% 확률 3배 대박, 나머지 0.5~1.05배 → 평균 약 1배
			got *= 3.0 if p._rng.randf() < 0.1 else p._rng.randf_range(0.5, 1.05)
		p.gems += got
		if SUB.has(id):   # Added: P-4 — 남은 날에 이어 붙음
			p.subs[id] = int(p.subs.get(id, 0)) + SUB_DAYS
		var ex: Dictionary = EXTRA.get(id, {})   # Added: 골드·승급석 지급
		if ex.has("gold_h"):
			p._farm_gold(ex["gold_h"] * 3600.0)
		if ex.has("stone_days"):
			p.stones += CheatModel.stone_per_day(p.tier) * int(ex["stone_days"])
		if ex.has("pick"):   # Added: 종류 선택권 (풀 최고 등급 바로 아래)
			for _i in range(int(ex["pick"][1])):
				if Items.SYS.has(int(ex["pick"][0])):   # Modified: 펫은 종류 선택권 (동료·장비·유물은 상위 등급 확정 → 도감·동료)
					p.item_tickets.append([int(ex["pick"][0]), maxi(p.pool_top() - 1, 0), true])
				else:   # Added: 장비·유물은 상위 등급 1장 → 도감 아이템 (codex.gd sync)
					p.holdings[int(ex["pick"][0])][maxi(p.pool_top() - 1, 0)] += 1
					p._cp = -1.0
	p.pkg_buys[id] = [period_key(p, CATALOG[id][2]), bought(p, id) + 1]
	return got
