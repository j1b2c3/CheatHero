# Added: 재설계 — 치트 없는 과금 패키지 (D:\agent\CheatHero_재설계_무치트_패키지.md)
# 정가(₩)는 보여 주고 실제 결제 금액은 정가 x CHECKOUT_MULT (지금 0원).
# 결제 = 모자란 V₩를 채운 뒤 기존 구매 함수를 그대로 호출 → 입장권·골드 상자·패스·영구 상품 흐름을 고치지 않음.
# 0원이어도 무한 구매면 게임이 끝나므로 상품마다 기간 한도를 둔다 (게임 일차 기준).
class_name Packages
extends RefCounted

const CHECKOUT_MULT := 0.0   # 1.0 으로 바꾸면 정가 결제
const GEM_MULT := 1.0   # Added: 밸런스 손잡이 — 패키지 다이아 구성 배율 (2단계 측정으로 정함)
# Removed: const CATS := ["추천", "메뉴", "다이아", "정기", "성장", "영구"]   # Modified: 메뉴별 패키지 분류 추가
const CATS := ["추천", "한정", "일간", "주간", "월간", "시즌", "월드", "동료", "각성", "다이아", "영구"]   # Modified: BM — 파는 주기와 쓰임으로 나눔
# id → [분류, 한도, 기간]   기간: day·week·month(30일)·once·tier(승급 단마다)·world(월드마다)
const CATALOG := {
	"pkg_newbie": ["추천", 1, "once"],
	"today_deal": ["추천", 1, "day"],
	# Removed: "wall_support": ["추천", 1, "day"],
	"wall_support": ["한정", 1, "lim"],   # Modified: BM — 조건이 되면 열리고 시간이 지나면 닫힘
	# Removed: "pkg_tier": ["추천", 1, "tier"],
	"pkg_tier": ["한정", 1, "lim"],   # Modified: BM — 조건이 되면 열리고 시간이 지나면 닫힘
	# Removed: "pkg_world": ["추천", 1, "world"],
	"pkg_world": ["한정", 1, "lim"],   # Modified: BM — 조건이 되면 열리고 시간이 지나면 닫힘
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
	# Removed: "daily": ["정기", 1, "day"],
	"daily": ["일간", 1, "day"],   # Modified: BM — 분류
	# Removed: "daily_ticket": ["정기", 1, "day"],
	"daily_ticket": ["일간", 1, "day"],   # Modified: BM — 분류
	# Removed: "weekly": ["정기", 1, "week"],
	"pig": ["주간", 1, "week"],   # Added: C-634 — 저금통
	"weekly": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "weekly_ticket": ["정기", 1, "week"],
	"weekly_ticket": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "monthly": ["정기", 1, "month"],
	"monthly": ["월간", 1, "month"],   # Modified: BM — 분류
	# Removed: "monthly_premium": ["정기", 1, "month"],
	"monthly_premium": ["월간", 1, "month"],   # Modified: BM — 분류
	# Removed: "monthly_ticket": ["정기", 1, "month"],
	"monthly_ticket": ["월간", 1, "month"],   # Modified: BM — 분류
	# Removed: "daily_growth": ["성장", 1, "day"],
	"daily_growth": ["일간", 1, "day"],   # Modified: BM — 분류
	# Removed: "weekly_growth": ["성장", 1, "week"],
	"weekly_growth": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "weekly_box": ["성장", 1, "week"],
	"weekly_box": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "monthly_growth": ["성장", 1, "month"],
	"monthly_growth": ["월간", 1, "month"],   # Modified: BM — 분류
	# Removed: "event_hero": ["성장", 1, "month"],
	"event_hero": ["월간", 1, "month"],   # Modified: BM — 분류
	# Removed: "season_limited": ["성장", 1, "month"],
	"season_limited": ["시즌", 1, "season"],   # Modified: BM — 분류
	# Removed: "lucky_box": ["성장", 10, "day"],
	# Removed: "lucky_box": ["성장", 5, "day"],   # Modified: P-4 — 하루 11만 원어치 → 5,500원어치
	"lucky_box": ["일간", 5, "day"],   # Modified: BM — 분류
	# Removed: "sys_equip": ["메뉴", 1, "week"],   # Added: 메뉴별 패키지 (3단계)
	"sys_equip": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "sys_skill": ["메뉴", 1, "week"],
	"sys_skill": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "sys_comp": ["메뉴", 1, "week"],
	"sys_comp": ["동료", 1, "week"],   # Modified: BM — 분류
	# Removed: "sys_pet": ["메뉴", 1, "week"],
	"sys_pet": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "sys_relic": ["메뉴", 1, "week"],
	"sys_relic": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "summon_up": ["메뉴", 1, "week"],
	"summon_up": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "gold_boost": ["메뉴", 3, "day"],
	"gold_boost": ["일간", 3, "day"],   # Modified: BM — 분류
	# Removed: "gold_vault": ["메뉴", 1, "week"],
	"gold_vault": ["주간", 1, "week"],   # Modified: BM — 분류
	# Removed: "stone_pkg": ["메뉴", 1, "day"],
	"stone_pkg": ["일간", 1, "day"],   # Modified: BM — 분류
	# Removed: "adventure_pkg": ["메뉴", 1, "day"],
	"adventure_pkg": ["일간", 1, "day"],   # Modified: BM — 분류
	# Added: BM — 이름 끝이 _n 인 상품은 앞 단계를 사야 다음 단계가 열림 (prev)
	"day_step_1": ["일간", 1, "day"],
	"day_step_2": ["일간", 1, "day"],
	"day_step_3": ["일간", 1, "day"],
	"day_step_4": ["일간", 1, "day"],
	"day_step_5": ["일간", 1, "day"],
	"week_step_1": ["주간", 1, "week"],
	"week_step_2": ["주간", 1, "week"],
	"week_step_3": ["주간", 1, "week"],
	"week_step_4": ["주간", 1, "week"],
	"week_step_5": ["주간", 1, "week"],
	"week_step_6": ["주간", 1, "week"],
	"month_step_1": ["월간", 1, "month"],
	"month_step_2": ["월간", 1, "month"],
	"month_step_3": ["월간", 1, "month"],
	"month_step_4": ["월간", 1, "month"],
	"month_step_5": ["월간", 1, "month"],
	"month_step_6": ["월간", 1, "month"],
	"season_step_1": ["시즌", 1, "season"],
	"season_step_2": ["시즌", 1, "season"],
	"season_step_3": ["시즌", 1, "season"],
	"season_step_4": ["시즌", 1, "season"],
	"season_step_5": ["시즌", 1, "season"],
	"season_step_6": ["시즌", 1, "season"],
	"season_step_7": ["시즌", 1, "season"],
	"world_step_1": ["월드", 1, "world"],
	"world_step_2": ["월드", 1, "world"],
	"world_step_3": ["월드", 1, "world"],
	"world_step_4": ["월드", 1, "world"],
	"world_step_5": ["월드", 1, "world"],
	"world_step_6": ["월드", 1, "world"],
	"world_step_7": ["월드", 1, "world"],
	"world_step_8": ["월드", 1, "world"],
	"world_step_9": ["월드", 1, "world"],
	"world_step_10": ["월드", 1, "world"],
	"comp_new_1": ["동료", 1, "world"],
	"comp_new_2": ["동료", 1, "world"],
	"comp_new_3": ["동료", 1, "world"],
	"comp_new_4": ["동료", 1, "world"],
	"comp_new_5": ["동료", 1, "world"],
	"comp_star": ["동료", 10, "world"],
	"comp_call": ["동료", 1, "week"],
	"cos_week": ["동료", 1, "week"],   # Added: C-489 — 코스튬 40종이 있는데 상점 어디에도 없던 것
	"aw_equip": ["각성", 1, "week"],
	"aw_skill": ["각성", 1, "week"],
	"aw_comp": ["각성", 1, "week"],
	"aw_pet": ["각성", 1, "week"],
	"aw_relic": ["각성", 1, "week"],
	"tr_equip": ["각성", 1, "week"],
	"tr_skill": ["각성", 1, "week"],
	"tr_comp": ["각성", 1, "week"],
	"tr_pet": ["각성", 1, "week"],
	"tr_relic": ["각성", 1, "week"],
	# Removed: "br_raid": ["각성", 1, "week"],   # P-27 — 돌파 없앰 (초월과 같은 전투력을 올리고 재화만 다름)
	# Removed: "br_exp": ["각성", 1, "week"],   # P-27 — 돌파 없앰 (초월과 같은 전투력을 올리고 재화만 다름)
	"aw_all": ["각성", 1, "month"],
	"season_summon": ["시즌", 1, "season"],
	"season_comp": ["시즌", 1, "season"],
	"season_aw": ["시즌", 1, "season"],
	"world_aw": ["월드", 1, "world"],
	"world_tr": ["월드", 1, "world"],
	"pkg_stage": ["한정", 1, "lim"],   # Modified: BM — 조건이 되면 열리고 시간이 지나면 닫힘
	"lim_world": ["한정", 1, "lim"],
	"lim_hero": ["한정", 3, "lim"],
	"lim_gear": ["한정", 1, "lim"],
	"lim_rebirth": ["한정", 1, "lim"],
	"lim_empty": ["한정", 1, "lim"],
	"lim_season": ["한정", 1, "lim"],
	"lim_return": ["한정", 1, "lim"],
	"lucky_gold": ["일간", 3, "day"],
	"lucky_legend": ["주간", 2, "week"],
	"speed2x": ["영구", 1, "once"],
	"ad_remove": ["영구", 1, "once"],
	# Removed: "costume": ["영구", 1, "once"],
	# Removed: "wings": ["영구", 1, "once"],
	# Removed: "mount": ["영구", 1, "once"],
}
# Added: 다이아 말고 주는 것 — gold_h: 지금 사냥 속도로 N시간분 골드, stone_days: 승급석 N일치
# Removed: const EXTRA := {"gold_boost": {"gold_h": 2.0}, "gold_vault": {"gold_h": 8.0}, "stone_pkg": {"stone_days": 1}, "adventure_pkg": {"gold_h": 4.0, "stone_days": 1}}
# Modified: pick = 그 시스템 종류 선택권 N장 (사용자 방향: 픽업 소환 대신 패키지로 선택권)
# Modified: C-458 — 이름은 승급·성장·이벤트인데 다이아만 들어 있던 상품에 이름에 맞는 구성품 (값과 다이아는 그대로. 소환 패키지 둘만 다이아를 10% 올림)
const EXTRA := {"pkg_newbie": {"pick": [2, 1]}, "today_deal": {"gold_h": 2.0}, "wall_support": {"gold_h": 4.0, "stone_days": 2},
		"pkg_tier": {"stone_days": 3}, "pkg_world": {"pick": [2, 1], "gold_h": 8.0}, "pkg_stage": {"gold_h": 4.0}, "lim_return": {"gold_h": 12.0, "stone_days": 3},
		"daily_growth": {"stone_days": 2}, "weekly_growth": {"stone_days": 1, "enh": [[-1, 1, 1]]}, "monthly_growth": {"gold_h": 12.0, "enh": [[-1, 1, 2]]},
		"weekly_box": {"pick": [0, 1]}, "event_hero": {"gold_h": 12.0, "enh": [[2, 1, 3]]}, "season_limited": {"enh": [[-1, 2, 3]]},
		"month_step_1": {"gold_h": 4.0}, "season_step_1": {"gold_h": 4.0}, "season_step_2": {"gold_h": 8.0}, "world_step_1": {"gold_h": 1.0}, "world_step_2": {"gold_h": 2.0}, "world_step_3": {"gold_h": 4.0},
		"world_step_5": {"pick": [3, 1]}, "world_step_7": {"enh": [[-1, 2, 1]]},
		"gold_boost": {"gold_h": 2.0}, "gold_vault": {"gold_h": 8.0}, "stone_pkg": {"stone_days": 1}, "adventure_pkg": {"gold_h": 4.0, "stone_days": 1},
		# Removed: "sys_equip": {"pick": [0, 1]}, "sys_comp": {"pick": [2, 1]}, "sys_pet": {"pick": [3, 1]}, "sys_relic": {"pick": [4, 1]}}
		"sys_equip": {"pick": [0, 1]}, "sys_skill": {"pick": [1, 1]}, "sys_comp": {"pick": [2, 1]}, "sys_pet": {"pick": [3, 1]}, "sys_relic": {"pick": [4, 1]},   # Modified: C-333 — 같은 값인데 스킬만 확정 1장이 없던 것
		# Added: BM — enh: [[종류(-1 은 다섯 종 모두), 강화 트랙, n회분 재료]], hero: 이번 월드 신규 동료 n명
		"day_step_1": {"gold_h": 1.0}, "day_step_2": {"gold_h": 2.0}, "day_step_3": {"gold_h": 3.0}, "day_step_4": {"gold_h": 4.0, "stone_days": 1}, "day_step_5": {"gold_h": 6.0, "stone_days": 2},
		"week_step_1": {"gold_h": 2.0}, "week_step_2": {"gold_h": 4.0}, "week_step_3": {"gold_h": 6.0, "stone_days": 1}, "week_step_4": {"gold_h": 8.0, "stone_days": 2}, "week_step_5": {"gold_h": 12.0, "stone_days": 3}, "week_step_6": {"pick": [2, 1], "stone_days": 5},
		"month_step_2": {"gold_h": 8.0}, "month_step_3": {"pick": [1, 1]}, "month_step_4": {"pick": [0, 1]}, "month_step_5": {"pick": [2, 1]}, "month_step_6": {"pick": [2, 2]},
		"season_step_3": {"enh": [[-1, 1, 1]]}, "season_step_4": {"enh": [[-1, 2, 1]]}, "season_step_5": {"pick": [4, 1]}, "season_step_6": {"pick": [0, 2]}, "season_step_7": {"pick": [2, 2]},
		"season_comp": {"pick": [2, 2]}, "season_aw": {"enh": [[-1, 1, 3], [-1, 2, 3]]},
		"world_step_4": {"enh": [[-1, 1, 1]]}, "world_step_6": {"pick": [1, 1]}, "world_step_8": {"pick": [0, 1]}, "world_step_9": {"pick": [4, 1]}, "world_step_10": {"pick": [2, 2]},
		"world_aw": {"enh": [[-1, 1, 3]]}, "world_tr": {"enh": [[-1, 2, 3]]},
		"comp_new_1": {"enh": [[2, 1, 1]]}, "comp_new_2": {"enh": [[2, 2, 1]]}, "comp_new_3": {"enh": [[2, 2, 2]]}, "comp_new_4": {"enh": [[2, 2, 3]]}, "comp_new_5": {"hero": 1},
		"comp_star": {"hero": 1}, "comp_call": {"pick": [2, 2]}, "cos_week": {"costume": 1},
		"aw_equip": {"enh": [[0, 1, 3]]}, "aw_skill": {"enh": [[1, 1, 3]]}, "aw_comp": {"enh": [[2, 1, 3]]}, "aw_pet": {"enh": [[3, 1, 3]]}, "aw_relic": {"enh": [[4, 1, 3]]},
		"tr_equip": {"enh": [[0, 2, 3]]}, "tr_skill": {"enh": [[1, 2, 3]]}, "tr_comp": {"enh": [[2, 2, 3]]}, "tr_pet": {"enh": [[3, 2, 3]]}, "tr_relic": {"enh": [[4, 2, 3]]},
		# Removed: "br_raid": {"enh": [[0, 3, 2]]}, "br_exp": {"enh": [[2, 3, 2]]},   # P-27 — 돌파 없앰 (초월과 같은 전투력을 올리고 재화만 다름)
		"lim_world": {"pick": [2, 2]}, "lim_hero": {"hero": 1}, "lim_gear": {"pick": [-1, 1]}, "lim_rebirth": {"gold_h": 8.0}, "lim_season": {"enh": [[-1, 1, 2]]}, "aw_all": {"enh": [[-1, 1, 5], [-1, 2, 5]]}}
# Added: BM — 한정 패키지가 열려 있는 시간. 뜨는 창도 이 순서
const LIMITED := {"lim_hero": 6, "pkg_world": 24, "lim_world": 24, "lim_season": 72, "lim_return": 24, "lim_gear": 3, "lim_empty": 1, "lim_rebirth": 3, "pkg_tier": 12, "pkg_stage": 6, "wall_support": 3}
const LIM_DAILY := ["lim_empty", "lim_rebirth", "wall_support"]   # 하루 한 번만 열림
# Added: BM — 행운 상자: [대박 확률, 대박 배수, 보통 최소, 보통 최대]. 기대값은 모두 약 1배
const LUCKY := {"lucky_box": [0.1, 3.0, 0.5, 1.05], "lucky_gold": [0.05, 10.0, 0.4, 0.65], "lucky_legend": [0.02, 20.0, 0.4, 0.8]}
# Added: C-634 — 저금통: 소환에 쓴 다이아의 일부가 쌓이고(p.pig), 사면 쌓인 만큼 한꺼번에 받음. PIG_MIN 부터 살 수 있음
const PIG_RATE := 0.1
const PIG_CAP := 25000.0
const PIG_MIN := 5500.0
# Added: P-4 — 월정액: 산 날부터 30일 동안 매일 우편으로 오는 다이아 (mailbox.gd). 즉시 주는 몫은 products.csv
const SUB := {"monthly": 1500.0, "monthly_premium": 3000.0}
# Removed: const SUB_PERK := {"monthly": ["tab_일일", "한 번에"], "monthly_premium": ["tab_던전", "하루 +1"]}
const SUB_PERK := {"monthly": ["tab_일일", "일일 완료"], "monthly_premium": ["tab_던전", "하루 +1"]}   # Modified: C-643 — 무엇이 "한 번에"인지 알 수 없던 것 /   # Added: C-431 — 다이아 말고 월정액에만 있는 것 [그림, 글]
const SUB_DAYS := 30
# Added: 메뉴(페이지) → 그 메뉴 성장에 맞는 패키지 (페이지 머리의 [패키지] 버튼)
const MENU_PKG := {
	"장비": ["sys_equip", "aw_equip", "tr_equip", "summon_up"], "스킬": ["sys_skill", "aw_skill", "tr_skill", "summon_up"],
	"동료": ["sys_comp", "aw_comp", "tr_comp", "summon_up"], "펫": ["sys_pet", "aw_pet", "tr_pet", "summon_up"],
	"유물": ["sys_relic", "aw_relic", "tr_relic", "summon_up"], "소환": ["pig", "summon_up", "daily_ticket", "weekly_ticket", "lucky_box", "lucky_gold", "lucky_legend"],
	"성장": ["gold_boost", "gold_vault", "stone_pkg", "pkg_tier"], "특성": ["pkg_tier", "weekly_growth"],
	"모험": ["adventure_pkg", "stone_pkg", "weekly_box"], "미션": ["daily", "weekly", "monthly"],
	"기록": ["event_hero", "season_limited"], "일괄": ["speed2x", "ad_remove"], "설정": ["ad_remove", "speed2x"],
}
const PERIOD_NAME := {"day": "하루", "week": "주", "month": "30일", "once": "계정", "tier": "승급 단마다", "world": "월드마다",
		"season": "시즌", "lim": "한정"}   # Added: BM


static func subbed(p, id: String) -> bool:   # Added: C-431 — 월정액이 남아 있는지
	return int(p.subs.get(id, 0)) > 0


static func ids(cat: String) -> Array:
	return CATALOG.keys().filter(func(id): return CATALOG[id][0] == cat)


const PART_FROM := 5   # Added: C-504 — 5~8월드도 한 달 넘게 머물게 되어, 월드 상품이 구간마다 다시 채워지는 월드를 9 → 5 부터로


static func world_part(p) -> int:   # Added: C-488 — 월드 상품이 다시 채워지는 구간 (풍경이 바뀌는 구간과 같음, 9월드부터)
	return mini((mini(p.max_g, Formulas.TOTAL) - 1) % Formulas.STAGES / 1500, 2) if p.pool_world() >= PART_FROM else 0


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
			# Removed: return "W%d" % Formulas.world_of(clampi(p.g, 1, Formulas.TOTAL))   # Modified: 엔딩 뒤 "W11" 새 회차로 월드 진입 패키지가 다시 열리던 것
			# Removed: return "W%d" % p.pool_world()
			return "W%d%s" % [p.pool_world(), ["", "b", "c"][world_part(p)]]   # Modified: C-488 — 9 · 10월드는 월드마다 세 번 (300일 넘게 다시 안 채워지던 것)  # Modified: BM — 환생해 앞 월드로 돌아가면 이미 산 월드 상품이 다시 열리던 것
		"season":   # Added: BM
			return "s%d" % Passes.season_of(p)
		"lim":   # Added: BM — 열릴 때마다 새로 (lim_key)
			return ""
	return "o"


static func prev(id: String) -> String:   # Added: BM — 단계 상품의 앞 단계 (없으면 "")
	var i := id.rfind("_")
	var n := int(id.substr(i + 1))
	var q := "%s_%d" % [id.left(i), n - 1]
	return q if n > 1 and CATALOG.has(q) else ""


static func next(id: String) -> String:   # Added: BM
	var i := id.rfind("_")
	var q := "%s_%d" % [id.left(i), int(id.substr(i + 1)) + 1]
	return q if CATALOG.has(q) and prev(q) == id else ""


static func now() -> int:   # Added: BM — 한정 패키지는 실제 시각으로 닫힘 (게임을 꺼도 흐름)
	return int(Time.get_unix_time_from_system())


static func trigger(p, id: String, arg := "") -> void:   # Added: BM — 조건이 되면 한정 패키지를 엶. p.limits[id] = [닫히는 시각, 대상, 몇 번째]
	if p.batch_cheat:
		return
	var cur: Array = p.limits.get(id, [0, "", 0])
	if secs(p, id) > 0 and left(p, id) > 0 and not (id == "lim_hero" and Companions.info(arg)["rarity"] > Companions.info(cur[1])["rarity"]):   # 열려 있으면 그대로, 더 높은 등급 동료면 바꿈
		return
	if id in LIM_DAILY:
		if p.daily.has("lim_" + id):
			return
		p.daily["lim_" + id] = 1
	p.limits[id] = [now() + LIMITED[id] * 3600, arg, int(cur[2]) + 1]


static func secs(p, id: String) -> int:   # Added: BM — 닫힐 때까지 남은 초
	# Removed: return maxi(int(p.limits[id][0]) - now(), 0) if p.limits.has(id) else 0
	return clampi(int(p.limits[id][0]) - now(), 0, int(LIMITED.get(id, 24)) * 3600) if p.limits.has(id) else 0   # Modified: C-600 — 시계가 미래일 때 열린 상품은 시계를 되돌리면 며칠씩 남던 것


static func lim_open(p) -> Array:   # Added: BM — 지금 살 수 있는 한정 패키지, 먼저 닫히는 것부터
	var out: Array = LIMITED.keys().filter(func(id): return can_buy(p, id))
	out.sort_custom(func(a, b): return secs(p, a) < secs(p, b))
	return out


static func offers(p, cat: String) -> Array:   # Added: C-421 — 지금 파는 상품을 기간까지 붙여서 (날이 바뀌면 새 상품)
	return ids(cat).filter(func(id): return can_buy(p, id)).map(func(id): return "%s@%s" % [id, key_of(p, id)])


static func is_new(p, cat: String) -> bool:   # Added: C-421 — 아직 안 본 상품이 있는지
	return offers(p, cat).any(func(o): return not p.shop_seen.get(cat, []).has(o))


static func hero_of(p, id: String) -> String:   # Added: BM — 확정으로 주는 동료
	return str(p.limits[id][1]) if id == "lim_hero" and p.limits.has(id) else featured(p)


static func pick_sys(p, id: String) -> int:   # Added: BM — 확정 카드의 종류 (-1 은 방금 얻은 종류)
	var s := int(EXTRA[id]["pick"][0])
	return s if s >= 0 else int(p.limits[id][1]) if p.limits.has(id) else 0


# Added: C-529 — 월간 누적 결제 (장르 공통). [정가 합계, 보상, 개수] — 30일마다 처음부터. 첫 칸은 무엇이든 하나 사면 되는 첫 결제 보상
const PAY := [[1e3, "tab_패스", 1.0], [3e4, "cur_gem", 1e4], [1e5, "cur_gem", 2e4], [3e5, "tab_패스", 2.0], [1e6, "cur_gem", 1e5], [3e6, "cur_gem", 2e5], [6e6, "hero", 1.0]]
static var pay_hero := ""   # 방금 받은 확정 동료 (등장 장면용)


static func paid_month(p) -> float:   # 이번 30일 동안 산 정가 합계. p.pay_mon = [기간, 시작 때의 누적, 받은 칸 수]
	var k := period_key(p, "month")
	if p.pay_mon.is_empty():
		p.pay_mon = [k, 0.0 if p.day <= 30 else p.spent_total, 0]
	elif str(p.pay_mon[0]) != k:
		_pay_give(p)   # 안 받은 칸은 넘어갈 때 자동으로
		p.pay_mon = [k, p.spent_total, 0]
	return p.spent_total - float(p.pay_mon[1])


static func pay_ready(p) -> bool:
	var won := paid_month(p)
	return int(p.pay_mon[2]) < PAY.size() and won >= PAY[int(p.pay_mon[2])][0]


static func pay_claim(p) -> int:   # 찬 칸을 모두 받음. 돌려주는 값은 받은 칸 수
	paid_month(p)
	return _pay_give(p)


static func _pay_give(p) -> int:
	var n := 0
	while int(p.pay_mon[2]) < PAY.size() and p.spent_total - float(p.pay_mon[1]) >= PAY[int(p.pay_mon[2])][0]:
		var r: Array = PAY[int(p.pay_mon[2])]
		match r[1]:
			"cur_gem": p.gems += r[2]
			"tab_패스": p.bonus_tickets += int(r[2])
			"hero":
				pay_hero = featured(p)
				Companions.grant(p, pay_hero, int(r[2]))
		p.pay_mon[2] = int(p.pay_mon[2]) + 1
		n += 1
	return n


static func key_of(p, id: String) -> String:   # Added: BM
	return "L%d" % int(p.limits.get(id, [0, "", 0])[2]) if LIMITED.has(id) else period_key(p, CATALOG[id][2])


static func bought(p, id: String) -> int:
	var r: Array = p.pkg_buys.get(id, ["", 0])
	# Removed: return int(r[1]) if r[0] == period_key(p, CATALOG[id][2]) else 0
	return int(r[1]) if r[0] == key_of(p, id) else 0   # Modified: BM


static func again(p, id: String) -> String:   # Added: C-183 — 다 산 상품을 다시 살 수 있는 때
	match CATALOG[id][2]:
		"day":
			return "내일"
		"week":
			return "%d일 뒤" % Daily.week_days_left(p)
		"month":
			return "%d일 뒤" % (30 - (p.day - 1) % 30)
		"season":   # Added: BM
			return "%d일 뒤" % (Passes.SEASON_DAYS - (p.day - 1) % Passes.SEASON_DAYS)
		"lim":   # Added: BM
			return "구매 완료"
		"tier":
			return "다음 승급"
		"world":
			if p.pool_world() >= PART_FROM and world_part(p) < 2:   # Added: C-488
				return Formulas.label((p.pool_world() - 1) * Formulas.STAGES + (world_part(p) + 1) * 1500) + " 돌파"
			return "다음 월드"
	return "구매 완료"


static func left(p, id: String) -> int:
	return int(CATALOG[id][1]) - bought(p, id)


# 지금 살 수 있는 상품인지 (조건부 상품은 조건이 맞을 때만 목록에 보임)
static func shown(p, id: String) -> bool:
	match id:
		"pkg_newbie":
			return p.day <= 7
		# Removed: "wall_support":
			# Removed: return p.blocked
		# Removed: return p.blocked or p.farming   # Modified: C-22 — 스킬이 켜질 때마다 상점에서 사라지던 것 → 보스를 넘을 때까지
		# Removed: "pkg_tier":
		# Removed: return p.tier >= 1
	if id == "cos_week" and left(p, id) > 0 and costume_of(p) == "":   # Added: C-489 — 모두 가졌으면 숨김
		return false
	if LIMITED.has(id):   # Modified: BM — 열려 있는 동안만
		return secs(p, id) > 0
	if prev(id) != "" and left(p, prev(id)) > 0:   # Added: BM — 단계 상품은 지금 살 단계 하나만 보임
		return false
	return next(id) == "" or left(p, id) > 0


static func can_buy(p, id: String) -> bool:
	if not CATALOG.has(id) or not p.products.has(id) or not shown(p, id) or left(p, id) <= 0:
		return false
	if id == "pig" and p.pig < PIG_MIN:   # Added: C-634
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
	# Removed: if id == "lucky_box":
		# Removed: return "다이아 %s ~ %s (10%% 확률 3배 대박)" % [NumFmt.korean(p.products[id]["diamonds"] * GEM_MULT * 0.5), NumFmt.korean(p.products[id]["diamonds"] * GEM_MULT * 3.0)]
	if LUCKY.has(id):   # Modified: BM — 상자 셋
		return "다이아 %s ~ %s" % [NumFmt.korean(p.products[id]["diamonds"] * GEM_MULT * LUCKY[id][2]), NumFmt.korean(p.products[id]["diamonds"] * GEM_MULT * LUCKY[id][1])]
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
		parts.append(("%s 종류 선택권 %d장" if Items.SYS.has(pick_sys(p, id)) else "%s 상위 등급 확정 %d장") % [PlayerGame.SYSTEM_NAMES[pick_sys(p, id)], ex["pick"][1]])   # Modified: 장비·유물은 도감
	for e in ex.get("enh", []):   # Added: BM
		parts.append("%s %s %d회분" % ["5종" if e[0] < 0 else PlayerGame.SYSTEM_NAMES[e[0]], Enhance.TRACKS[e[1]], e[2]])
	if ex.has("hero"):
		parts.append("%s %d명" % [Companions.info(hero_of(p, id))["name"], ex["hero"]])
	return " + ".join(parts)


static var last_cos := ""   # 방금 산 코스튬의 동료 (구매 완료 창)


static func costume_of(p) -> String:   # Added: C-489 — 코스튬 패키지에 나올 동료: 코스튬이 없는 가진 동료 가운데 편성 중인 쪽, 높은 등급부터
	Companions._ensure()
	var pt: Array = Companions.party(p)
	var best := ""
	var top := -1
	for c in Companions.all:
		if Companions.owned(p, c["id"]) and not Companions.has_costume(p, c["id"]):
			var v: int = int(c["rarity"]) + (10 if pt.has(c["id"]) else 0)
			if v > top:
				top = v
				best = c["id"]
	return best


static func featured(p) -> String:   # Added: BM — 이번 월드의 신규 동료: 지금 뽑을 수 있는 가장 높은 등급에서 월드마다 다른 한 명
	Companions._ensure()
	var r := Codex.rarity_of_grade(p.pool_top())
	var pool: Array = Companions.all.filter(func(c): return c["rarity"] == r)
	return str(pool[p.pool_world() % pool.size()]["id"])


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
		# Removed: if id == "lucky_box":   # 10% 확률 3배 대박, 나머지 0.5~1.05배 → 평균 약 1배
			# Removed: got *= 3.0 if p._rng.randf() < 0.1 else p._rng.randf_range(0.5, 1.05)
		if LUCKY.has(id):   # Modified: BM
			got *= LUCKY[id][1] if p._rng.randf() < LUCKY[id][0] else p._rng.randf_range(LUCKY[id][2], LUCKY[id][3])
		if id == "pig":   # Added: C-634
			got = floorf(p.pig)
			p.pig = 0.0
		p.gems += got
		if SUB.has(id):   # Added: P-4 — 남은 날에 이어 붙음
			p.subs[id] = int(p.subs.get(id, 0)) + SUB_DAYS
		var ex: Dictionary = EXTRA.get(id, {})   # Added: 골드·승급석 지급
		if ex.has("gold_h"):
			p._farm_gold(ex["gold_h"] * 3600.0)
		if ex.has("stone_days"):
			p.stones += CheatModel.stone_per_day(p.tier) * int(ex["stone_days"])
		for e in ex.get("enh", []):   # Added: BM — 강화 재료
			for s in (range(Formulas.SYSTEM_COUNT) if e[0] < 0 else [e[0]]):
				Enhance.give(p, s, e[1], Enhance.next_cost(p, s, e[1], e[2]))
		if ex.has("costume"):   # Added: C-489
			last_cos = costume_of(p)
			Companions.wear_new(p, last_cos)
		if ex.has("hero"):   # Added: BM
			Companions.grant(p, hero_of(p, id), int(ex["hero"]))
		if ex.has("pick"):   # Added: 종류 선택권 (풀 최고 등급 바로 아래)
			for _i in range(int(ex["pick"][1])):
				if Items.SYS.has(pick_sys(p, id)):   # Modified: 펫은 종류 선택권 (동료·장비·유물은 상위 등급 확정 → 도감·동료)
					p.item_tickets.append([pick_sys(p, id), maxi(p.pool_top() - 1, 0), true])
				else:   # Added: 장비·유물은 상위 등급 1장 → 도감 아이템 (codex.gd sync)
					p.holdings[pick_sys(p, id)][maxi(p.pool_top() - 1, 0)] += 1
					p._cp = -1.0
	p.pkg_buys[id] = [key_of(p, id), bought(p, id) + 1]   # Modified: BM
	return got
