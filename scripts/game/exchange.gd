# Removed: P-27 — 레이드 코인·원정 코인 없앰. 아무 데서도 쓰지 않음
# Added: 콘텐츠 코인과 교환 상점 (26 문서 3.2·5장, data/exchange_shops.csv). 주 단위 한도는 게임 날짜 7일마다 초기화.
# 한계(차기): 레이드 스킨·시즌 상점·보석 교환(채굴 보석 통화 없음)은 없음.
class_name Exchange
extends RefCounted

# Removed: P-25 — 교환소 없앰. 코인은 강화 재료로만
# const ITEMS := {   # id → [상점, 이름, 가격, 주 한도]
# 	"raid_tickets": ["raid", "소환권 3", 300.0, 40],
# 	"raid_gold": ["raid", "골드 주머니 (1시간분)", 200.0, 10],
# 	# Removed: "exp_tickets": ["exp", "소환권 2", 200.0, 20],
# 	"exp_tickets": ["exp", "소환권 2", 200.0, 28],   # Modified: C-207 — 20 → 28 (아래 것과 합침)
# 	# Removed: "exp_petrelic": ["exp", "펫·유물 소환권 5", 500.0, 3],
# }
const EXP_COIN := 20.0   # 8시간 파견 1회


static func raid_coins(level: int, boss: int) -> float:
	var c: float
	if level <= 5:
		c = level * 5.0
	elif level <= 10:
		c = 30.0 + (level - 5) * 6.0
	elif level <= 15:
		c = 60.0 + (level - 10) * 8.0
	elif level <= 20:
		c = 100.0 + (level - 15) * 10.0
	else:
		c = 150.0 + (level - 20) * 4.0
	return c * pow(1.5, boss)


# Removed: P-25 — 교환소 없앰
# static func week_of(p) -> int:
# 	return (p.day - 1) / 7


# Removed: P-25 — 교환소 없앰
# static func _sync(p) -> void:
# 	if p.shop_week != week_of(p):
# 		p.shop_week = week_of(p)
# 		p.shop_bought = {}


# Removed: P-25 — 교환소 없앰
# static func coins(p, shop: String) -> float:
# 	return p.raid_coins if shop == "raid" else p.exp_coins


# Removed: P-25 — 교환소 없앰
# static func left(p, id: String) -> int:
# 	_sync(p)
# 	return ITEMS[id][3] - int(p.shop_bought.get(id, 0))


# Removed: P-25 — 교환소 없앰
# static func buy(p, id: String, qty: int = 1) -> int:
# 	_sync(p)
# 	var it: Array = ITEMS[id]
# 	var n := mini(qty, left(p, id))
# 	n = mini(n, int(coins(p, it[0]) / it[2]))
# 	if n <= 0:
# 		return 0
# 	if it[0] == "raid":
# 		p.raid_coins -= n * it[2]
# 	else:
# 		p.exp_coins -= n * it[2]
# 	p.shop_bought[id] = int(p.shop_bought.get(id, 0)) + n
# 	match id:
# 		"raid_tickets":
# 			p.gems += 3.0 * n * Unlocks.TICKET_GEMS
# 		"exp_tickets":
# 			p.gems += 2.0 * n * Unlocks.TICKET_GEMS
# 		"exp_petrelic":
# 			p.gems += 5.0 * n * Unlocks.TICKET_GEMS
# 		"raid_gold":
# 			# Removed: var per ... / p.gold += n * 3600.0 / per * Training.income(...)   (골드 배수 빠짐)
# 			p.gold += Daily.gold_hours(p, float(n))   # Modified: 루프 50회차 — 상점 골드 주머니와 같은 식 (골드 배수 포함)
# 	return n


# Removed: P-25 — 교환소 없앰
# static func buy_all(p) -> void:
# 	for id in ITEMS:
# 		buy(p, id, 100000)


