# Added: 메뉴 빨간 점(받을 보상 알림) — 방치형 RPG 공통 UI. 받을 수 있는 보상·남은 무료 횟수가 있는 메뉴 이름을 돌려줌
class_name Badges
extends RefCounted


static func menus(p) -> Dictionary:   # 메뉴 이름 → true
	var out := {}
	var mission: bool = Daily.attend_ready(p) or Passes.hero_ready(p)
	for i in range(Daily.CHEST_POINTS.size()):
		mission = mission or (not p.daily_chests.has(i) and Daily.points(p) >= Daily.CHEST_POINTS[i])
	for i in range(Daily.WCHEST_POINTS.size()):
		mission = mission or (not p.weekly_chests.has(i) and Daily.wpoints(p) >= Daily.WCHEST_POINTS[i])
	for i in range(Daily.RACE_KILLS.size()):
		mission = mission or (not p.race_claimed.has(i) and Daily.wcount(p, "kill") >= Daily.RACE_KILLS[i])
	if mission:
		out["미션"] = true
	for i in range(Dungeons.OPEN.size()):
		if Dungeons.can_run(p, i):
			out["모험"] = true
	for s in range(Formulas.SYSTEM_COUNT):
		if Ads.free_pull_ready(p, s):
			out[PlayerGame.SYSTEM_NAMES[s]] = true
	for id in PlayerGame.TRAIT_ORDER:
		if p.can_buy_trait(id):
			out["특성"] = true
	return out
