# Added: 메뉴 빨간 점(받을 보상 알림) — 방치형 RPG 공통 UI. 받을 수 있는 보상·남은 무료 횟수가 있는 메뉴 이름을 돌려줌
class_name Badges
extends RefCounted


static func menus(p) -> Dictionary:   # 메뉴 이름 → true
	var out := {}
	var mt := mission_tabs(p)   # Added: C-480 — 같은 판정을 두 번 하던 것
	if not mt.is_empty():   # Modified: C-480 (mission(p)) / C-29 — [모두 받기] 버튼과 같은 판정을 씀
		out["미션"] = true
		out.merge(mt)   # Added: C-57
	if Daily.roulette_left(p) + Daily.dice_left(p) + Daily.bingo_left(p) > 0:   # Added: C-321 — 던전·레이드·리그처럼 오늘 남은 횟수가 있으면
		out["이벤트"] = true
	for i in range(Dungeons.OPEN.size()):
		if Dungeons.can_run(p, i):
			out["모험"] = true
			out["던전"] = true   # Added: C-57 — 안쪽 탭 점
	if Unlocks.raid_ready(p) or (p.tower_runs < Unlocks.TOWER_RUNS and Unlocks.tower_can(p)) or not Unlocks.idle_teams(p).is_empty():   # Added: C-27 — 무료 레이드·오를 수 있는 탑·쉬는 원정 팀
		out["모험"] = true
		out["도전"] = true   # Added: C-57
	# Removed: if League.duel_left(p) > 0:   # Added: C-110
	# Removed: if League.duel_left(p) > 0 or not p.league_result.is_empty():   # Modified: C-213 — 안 본 정산 / C-110   # P-26
		# out["모험"] = true
		# out["리그"] = true
	for s in range(Formulas.SYSTEM_COUNT):
		# Removed: if Ads.free_pull_ready(p, s):
		if Ads.free_pull_ready(p, s) or p.sumlv_ready(s):   # Modified: C-328 — 소환 레벨
			# Removed: out[PlayerGame.SYSTEM_NAMES[s]] = true
			out["소환"] = true   # Modified: C-19 — 무료 1연 버튼이 [소환] 화면으로 모임
	if p.grade_tickets() > 0:   # Added: C-328 — 안 쓴 등급 선택권
		out["소환"] = true
	for es in range(Formulas.SYSTEM_COUNT):   # Added: C-241 — 강화 탭의 점과 같은 기준
		if Enhance.mat_ready(p, es):
			out[PlayerGame.SYSTEM_NAMES[es]] = true
	for id in PlayerGame.TRAIT_ORDER:
		if p.can_buy_trait(id):
			out["특성"] = true
	# Removed: if p.repeat_available() or (p.traits.has("path") and p.path == ""):   # Added: C-71 — 남은 포인트·안 고른 길
	if p.repeat_available():   # Added: C-71 — 남은 포인트·안 고른 길   # Modified: C-211
		out["특성"] = true
	if Items.codex_ready(p) >= 0:   # Added: 도감 달성 보상을 받을 수 있으면 [기록]에 점
		# Removed: out["기록"] = true   # P-25
		out["도감"] = true   # Added: C-57
	var t0 := {}   # Added: C-537 — 첫 탭(도감·편성)에서 할 일이 있는 시스템. 메뉴에는 점이 있는데 안쪽 탭에는 없던 것
	for s in Items.SYS:   # Added: 편성 칸이 비어 있는데 넣을 아이템이 있으면 그 시스템 메뉴에 점
		if Items.team(p, s).size() < mini(Items.SLOTS[s], Items.discovered(p, s)):
			t0[PlayerGame.SYSTEM_NAMES[s]] = true
		elif p.item_tickets.any(func(t): return int(t[0]) == s):   # Added: 안 쓴 종류 선택권·랜덤권
			t0[PlayerGame.SYSTEM_NAMES[s]] = true
		elif s != 2 and Items.auto_better(p, s):   # Added: 더 좋은 편성이 있어도 점 (동료는 파티 시너지 선택이 있어 빈 칸만)
			t0[PlayerGame.SYSTEM_NAMES[s]] = true
	for cs in Codex.SYS:   # Added: 루프 56회차 — 별 강화할 조각이 모인 도감 아이템이 있으면 그 메뉴에 점 (장르 공통 "강화 가능" 알림)
		if Codex.list(cs).any(func(it): return Codex.can_up(p, it["id"])):
			t0[PlayerGame.SYSTEM_NAMES[cs]] = true
	# Removed: if Companions.all.any(func(c): return Companions.owned(p, c["id"]) and Companions.shards(p, c["id"]) >= Companions.star_need(p, c["id"])):   # Added: 루프 56회차 — 동료 별 강화
	# Removed: if comp_up(p) or bond_ready(p):   # Modified: C-438 — 인연   # Modified: C-25 — 스킬·패시브·전용 장비 강화도
	if bond_ready(p):   # Modified: C-438 / C-537 — 인연 탭에 점이 따로 있음
		out[PlayerGame.SYSTEM_NAMES[Companions.SYS]] = true
	if comp_up(p):   # Modified: C-25 — 스킬·패시브·전용 장비 강화도
		t0[PlayerGame.SYSTEM_NAMES[Companions.SYS]] = true
	if not p.skill_best().is_empty():   # Added: C-373 — [자동 장착] 단추와 같은 기준
		t0[PlayerGame.SYSTEM_NAMES[1]] = true
	# Removed: if Guild.left(p) > 0:   # Added: 길드 — 오늘 할 일(출석·기부·보스)이 남음   # P-25
		# out["길드"] = true
	if Companions.party(p).size() < mini(Companions.SLOTS, Companions.discovered(p)):   # Added: 동료 — 빈 편성 칸이나 별 강화 가능
		t0[PlayerGame.SYSTEM_NAMES[Companions.SYS]] = true
	else:
		for c in Companions.all:
			if Companions.owned(p, c["id"]) and Companions.shards(p, c["id"]) >= Companions.star_need(p, c["id"]):
				t0[PlayerGame.SYSTEM_NAMES[Companions.SYS]] = true
				break
	# Removed: for s in Codex.SYS:   # Added: 장비·유물 도감 — 조각이 모여 강화할 수 있는 아이템이 있으면 점   # C-480 — 위(루프 56회차)와 같은 판정이라 뺌
	# Removed: 	for it in Codex.list(s):
	# Removed: 		if Codex.can_up(p, it["id"]):
	# Removed: 			out[PlayerGame.SYSTEM_NAMES[s]] = true
	# Removed: 			break
	for nm in t0:   # Added: C-537
		out[nm] = true
		out[nm + "_0"] = true
	if p.vip_level() > p.vip_gift:   # Added: C-189 — 안 받은 VIP 선물
		out["상점"] = true
	if Packages.pay_ready(p):   # Added: C-529 — 누적 결제 보상
		out["상점"] = true
	if shop_ready(p):   # Modified: C-322 — 추천 탭의 점과 같은 판정을 씀
		out["상점"] = true
	if grow_ready(p):   # Added: C-494 — 16단을 한 번에 승급할 수 있어도 성장 화면을 열기 전에는 알 수 없던 것
		out["성장"] = true
	# Removed: for id in Packages.ids("추천"):   # Added: 재설계 — 한정(추천) 패키지를 살 수 있으면 상점에 빨간 점
		# Removed: if Packages.can_buy(p, id):
			# Removed: out["상점"] = true
	return out


static func grow_ready(p) -> bool:   # Added: C-494 — 성장 화면의 승급 단추가 금색인 때 (승급 · 승급석 교환 · 모자란 승급석을 주는 던전)
	return p.can_promote() or p.stones_spare() > 0 or (p.dungeon_available() and p.stones < p.stone_need() and (p.tier > 0 or p.stones > 0 or p.best >= CheatModel.ZONE))


static func shop_ready(p) -> bool:   # Added: C-322 — 추천 탭에 안 받은 무료 상자나 살 수 있는 한정 상품이 있음
	# Removed: return not Daily.shop_bought(p, 0) or Packages.ids("추천").any(func(id): return Packages.can_buy(p, id)) or not Packages.lim_open(p).is_empty()   # Modified: BM — 한정
	return not Daily.shop_bought(p, 0) or Packages.is_new(p, "추천") or Packages.is_new(p, "한정")   # Modified: C-421 — 사지 않으면 늘 켜져 있던 것 → 새로 열린 상품만


# Removed: static func mission(p) -> bool:   # Added: C-29 — claim_all 로 받을 것이 있는지
# Removed: 	var m: bool = Daily.attend_ready(p) or Passes.hero_ready(p)   # Modified: F51 룰렛 걷어 냄 (옛: ... or Daily.wheel_ready(p))
# Removed: 	for i in range(Daily.CHEST_POINTS.size()):
# Removed: 		m = m or (not p.daily_chests.has(i) and Daily.points(p) >= Daily.CHEST_POINTS[i])
# Removed: 	for i in range(Daily.WCHEST_POINTS.size()):
# Removed: 		m = m or (not p.weekly_chests.has(i) and Daily.wpoints(p) >= Daily.WCHEST_POINTS[i])
# Removed: 	for i in range(Daily.RACE_KILLS.size()):
# Removed: 		m = m or (not p.race_claimed.has(i) and Daily.wcount(p, "kill") >= Daily.RACE_KILLS[i])
# Removed: 	for i in range(WorldOpen.MISSIONS.size()):   # Added: C-42 — 월드 미션은 다 해도 점이 안 뜨고 [모두 받기]에서도 빠지던 것
# Removed: 		m = m or (WorldOpen.active(p) and not p.wopen_claimed.has(i) and WorldOpen.done(p, i))
# Removed: 	m = m or Passes.ready(p, "시즌") or Passes.ready(p, "성장")   # Added: C-29 — 받을 패스 보상이 있어도 점이 안 뜨던 것
# Removed: 	return m
static func mission(p) -> bool:   # Added: C-29 — claim_all 로 받을 것이 있는지
	return not mission_tabs(p).is_empty()   # Modified: C-57 — 화면별 판정을 합침


static func mission_tabs(p) -> Dictionary:   # Added: C-57 — 받을 것이 있는 미션 화면 이름 → true (안쪽 탭·왼쪽 아이콘 점)
	var d: bool = Daily.attend_ready(p)
	for i in range(Daily.CHEST_POINTS.size()):
		d = d or (not p.daily_chests.has(i) and Daily.points(p) >= Daily.CHEST_POINTS[i])
	for i in range(Daily.WCHEST_POINTS.size()):
		d = d or (not p.weekly_chests.has(i) and Daily.wpoints(p) >= Daily.WCHEST_POINTS[i])
	var e := false
	for i in range(Daily.RACE_KILLS.size() + Daily.RACE_PULLS.size()):   # Modified: C-530 — 소환 레이스도
		# Removed: e = e or (not p.race_claimed.has(i) and Daily.wcount(p, "kill") >= Daily.RACE_KILLS[i])
		e = e or Daily.race_can(p, i)
	for i in range(WorldOpen.MISSIONS.size()):   # C-42 — 월드 미션
		e = e or (WorldOpen.active(p) and not p.wopen_claimed.has(i) and WorldOpen.done(p, i))
	var out := {}
	if d:
		out["일일"] = true
	if e:
		out["이벤트"] = true
	if Passes.hero_ready(p) or Passes.ready(p, "시즌") or Passes.ready(p, "성장"):
		out["패스"] = true
	return out


# Added: C-431 — 매일 하는 일 가운데 고를 것이 없는 것 (월정액의 [한 번에 끝내기]). 소환과 룰렛·주사위·빙고는 직접 하는 재미라 뺌
static func chores_left(p) -> bool:
	return range(Dungeons.OPEN.size()).any(func(i): return Dungeons.can_run(p, i)) or p.dungeon_available() \
		or (Unlocks.raid_cost(p) == 0.0 and Unlocks.raid_ready(p)) or (p.tower_runs < Unlocks.TOWER_RUNS and Unlocks.tower_can(p)) \
		or not Unlocks.idle_teams(p).is_empty() or Daily.qh_cost(p) == 0.0 or not Daily.shop_bought(p, 0) or not p.inbox.is_empty() or Daily.gift_wait(p) == 0.0


static func chores(p) -> void:
	Dungeons.sweep_all(p)
	while p.run_dungeon():
		pass
	while Unlocks.raid_cost(p) == 0.0 and Unlocks.raid_ready(p):
		Unlocks.run_raid(p)
	if p.tower_runs < Unlocks.TOWER_RUNS and Unlocks.tower_can(p):
		Unlocks.run_tower(p)
	for id in Unlocks.idle_teams(p):
		Unlocks.dispatch(p, id, 12)
	while Daily.qh_cost(p) == 0.0:
		Daily.quick_hunt(p)
	Daily.shop_buy(p, 0)
	Mailbox.claim_all(p)
	while Daily.claim_gift(p) > 0.0:
		pass
	claim_all(p)


# Added: 모두 받기 — 출석·일일/주간 상자·처치 레이스·시즌/성장 패스·이벤트 영웅을 한 번에. 받은 항목 수를 돌려줌
static func claim_all(p) -> int:
	var n := 0
	if Daily.claim_attend(p):
		n += 1
	# if Daily.spin(p) >= 0:   # Removed: F51 룰렛 걷어 냄
	# 	n += 1
	for i in range(Daily.CHEST_POINTS.size()):
		if Daily.claim_chest(p, i):
			n += 1
	for i in range(Daily.WCHEST_POINTS.size()):
		if Daily.claim_wchest(p, i):
			n += 1
	for i in range(Daily.RACE_KILLS.size() + Daily.RACE_PULLS.size()):   # Modified: C-530
		if Daily.claim_race(p, i):
			n += 1
	for lv in range(1, Passes.rows("시즌").size() + 1):
		if Passes.claim_season(p, lv) > 0.0:
			n += 1
	for lv in range(1, Passes.rows("성장").size() + 1):
		if Passes.claim_growth(p, lv) > 0.0:
			n += 1
	for i in range(WorldOpen.MISSIONS.size()):   # Added: C-42 — 마지막 줄(모두 완료)까지 차례로
		if WorldOpen.claim(p, i):
			n += 1
	if Passes.claim_hero(p):
		n += 1
	return n


static func bond_ready(p) -> bool:   # Added: C-438
	return range(Companions.BONDS.size()).any(func(i): return Companions.bond_ready(p, i))


static func comp_up(p) -> bool:   # Added: C-25 — 지금 키울 수 있는 동료가 있음 (별은 전체, 재료 강화는 편성 동료)
	if Companions.all.any(func(c): return Companions.owned(p, c["id"]) and Companions.shards(p, c["id"]) >= Companions.star_need(p, c["id"])):
		return true
	# Removed: return Companions.party(p).any(func(id): return Companions.MAT.keys().any(func(k): return Companions.can_up(p, id, k)))
	return Companions.party(p).any(func(id): return Companions.MAT.keys().any(func(k): return Companions.can_grow(p, id, k)))   # Modified: C-327 — 눌러도 꺼지지 않던 점
