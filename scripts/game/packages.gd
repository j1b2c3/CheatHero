# Added: 재설계 — 치트 없는 과금 패키지 (D:\agent\CheatHero_재설계_무치트_패키지.md)
# 정가(₩)는 보여 주고 실제 결제 금액은 정가 x CHECKOUT_MULT (지금 0원).
# 결제 = 모자란 V₩를 채운 뒤 기존 구매 함수를 그대로 호출 → 입장권·골드 상자·패스·영구 상품 흐름을 고치지 않음.
# 0원이어도 무한 구매면 게임이 끝나므로 상품마다 기간 한도를 둔다 (게임 일차 기준).
class_name Packages
extends RefCounted

const CHECKOUT_MULT := 0.0   # 1.0 으로 바꾸면 정가 결제
const CATS := ["추천", "다이아", "정기", "성장", "영구"]
# id → [분류, 한도, 기간]   기간: day·week·month(30일)·once·tier(승급 단마다)·world(월드마다)
const CATALOG := {
	"pkg_newbie": ["추천", 1, "once"],
	"today_deal": ["추천", 1, "day"],
	"wall_support": ["추천", 1, "day"],
	"pkg_tier": ["추천", 1, "tier"],
	"pkg_world": ["추천", 1, "world"],
	"diamond_1": ["다이아", 1, "day"],
	"diamond_10": ["다이아", 1, "day"],
	"diamond_100": ["다이아", 1, "day"],
	"diamond_1000": ["다이아", 1, "day"],
	"diamond_vault": ["다이아", 1, "month"],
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
	"lucky_box": ["성장", 10, "day"],
	"speed2x": ["영구", 1, "once"],
	"ad_remove": ["영구", 1, "once"],
	"costume": ["영구", 1, "once"],
	"wings": ["영구", 1, "once"],
	"mount": ["영구", 1, "once"],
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
			return "W%d" % Formulas.world_of(maxi(p.g, 1))
	return "o"


static func bought(p, id: String) -> int:
	var r: Array = p.pkg_buys.get(id, ["", 0])
	return int(r[1]) if r[0] == period_key(p, CATALOG[id][2]) else 0


static func left(p, id: String) -> int:
	return int(CATALOG[id][1]) - bought(p, id)


# 지금 살 수 있는 상품인지 (조건부 상품은 조건이 맞을 때만 목록에 보임)
static func shown(p, id: String) -> bool:
	match id:
		"pkg_newbie":
			return p.day <= 7
		"wall_support":
			return p.blocked
		"pkg_tier":
			return p.tier >= 1
	return true


static func can_buy(p, id: String) -> bool:
	if not CATALOG.has(id) or not p.products.has(id) or not shown(p, id) or left(p, id) <= 0:
		return false
	return not (id in PlayerGame.ONE_TIME and p.owned[id])


static func price(p, id: String) -> float:
	return float(p.products[id]["price"])


static func pay_amount(list_price: float) -> float:
	return list_price * CHECKOUT_MULT


static func contents(p, id: String) -> String:
	if id in PlayerGame.ONE_TIME:
		return {"speed2x": "2배속 영구", "ad_remove": "광고 제거 영구", "costume": "코스튬 (전투력 x1.5)", "wings": "날개 (전투력 x1.5)", "mount": "탈것 (전투력 x1.5)"}[id]
	if id == "lucky_box":
		return "다이아 %s ~ %s (10%% 확률 3배 대박)" % [NumFmt.korean(p.products[id]["diamonds"] * 0.5), NumFmt.korean(p.products[id]["diamonds"] * 3.0)]
	return "다이아 %s" % NumFmt.korean(p.products[id]["diamonds"])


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
	cover(p, pr)
	var got := 0.0
	if id in PlayerGame.ONE_TIME or p.is_diamond_product(id):
		var g0: float = p.gems
		if not p.buy(id, 1):
			return -1.0
		got = p.gems - g0
	else:
		p.won -= pr
		p.spent_total += pr
		got = float(p.products[id]["diamonds"])
		if id == "lucky_box":   # 10% 확률 3배 대박, 나머지 0.5~1.05배 → 평균 약 1배
			got *= 3.0 if p._rng.randf() < 0.1 else p._rng.randf_range(0.5, 1.05)
		p.gems += got
	p.pkg_buys[id] = [period_key(p, CATALOG[id][2]), bought(p, id) + 1]
	return got
