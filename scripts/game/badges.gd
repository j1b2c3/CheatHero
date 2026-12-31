# 메뉴 빨간 점(받을 보상 알림) — 방치형 RPG 공통 UI. 받을 수 있는 보상·남은 무료 횟수가 있는 메뉴 이름을 돌려줌
class_name Badges
extends RefCounted


static func menus(p) -> Dictionary:   # 메뉴 이름 → true
	var out := {}
	var mt := mission_tabs(p)
	if not mt.is_empty():
		out["미션"] = true
		out.merge(mt)
	if Rift.picks(p) + Daily.roulette_left(p) + Daily.dice_left(p) + Daily.bingo_left(p) > 0 or Passes.shop_dot(p):   # 던전·레이드·리그처럼 오늘 남은 횟수가 있으면
		out["이벤트"] = true
	for i in range(Dungeons.OPEN.size()):
		if Dungeons.can_run(p, i):
			out["모험"] = true
			out["던전"] = true   # 안쪽 탭 점
	if Unlocks.raid_ready(p) or (p.tower_runs == 0 and Unlocks.tower_can(p)) or not Unlocks.idle_teams(p).is_empty() or HeroParty.tower_new(p):   # 무료 레이드·오를 수 있는 탑·쉬는 원정 팀. 두 탑은 하루 한 번만 (강화할 때마다 한 층씩 다시 켜지지 않게)
		out["모험"] = true
		out["도전"] = true
	for s in PlayerGame.SYS:
		if Ads.sys_open(p, s) and (Ads.free_pull_ready(p, s) or p.sumlv_ready(s) or p.tk[s] >= 10):
			out["소환"] = true
	if p.grade_tickets() > 0 or p.gems >= 100 * p.PULL_GEMS + float(p.daily.get("sum_seen", 0.0)):   # 안 쓴 등급 선택권, 100회 소환할 다이아 (소환 화면을 열면 끄고, 그 뒤로 100회 몫이 더 모이면 다시)
		out["소환"] = true
	if Ads.skip(p) and (Ads.gem_left(p) > 0 or Ads.left(p, "summon") > 0):   # 광고 제거를 샀으면 바로 받는 몫
		out["소환"] = true
	for es in PlayerGame.SYS:   # 강화 탭의 점과 같은 기준
		if Enhance.dot(p, es) or Options.dot(p, es):
			out[PlayerGame.SYSTEM_NAMES[es]] = true
	for id in PlayerGame.TRAIT_ORDER:
		if p.can_buy_trait(id):
			out["특성"] = true
	if p.repeat_available() or p.step_left() > 0:   # 남은 포인트·안 고른 단계
		out["특성"] = true
	if Items.codex_ready(p) >= 0:   # 도감 달성 보상을 받을 수 있으면 [기록]에 점
		out["도감"] = true
	var t0 := {}
	for s in Items.SYS:   # 편성 칸이 비어 있는데 넣을 아이템이 있으면 그 시스템 메뉴에 점
		if Items.team(p, s).size() < mini(Items.SLOTS[s], Items.discovered(p, s)):
			t0[PlayerGame.SYSTEM_NAMES[s]] = true
		elif p.item_tickets.any(func(t): return int(t[0]) == s):   # 안 쓴 종류 선택권·랜덤권
			t0[PlayerGame.SYSTEM_NAMES[s]] = true
		elif s != 2 and Items.auto_better(p, s):   # 더 좋은 편성이 있어도 점 (영웅은 파티 시너지 선택이 있어 빈 칸만)
			t0[PlayerGame.SYSTEM_NAMES[s]] = true
	for cs in Codex.SYS:   # 별 강화할 조각이 모인 도감 아이템이 있으면 그 메뉴에 점 (장르 공통 "강화 가능" 알림)
		if Codex.list(cs).any(func(it): return Codex.can_up(p, it["id"])):
			t0[PlayerGame.SYSTEM_NAMES[cs]] = true
	if comp_up(p) or hero_mats(p):
		t0[PlayerGame.SYSTEM_NAMES[Companions.SYS]] = true
	if Companions.party(p).size() < mini(Companions.slots(p), Companions.discovered(p)):   # 영웅 — 빈 편성 칸이나 별 강화 가능
		t0[PlayerGame.SYSTEM_NAMES[Companions.SYS]] = true
	else:
		for c in Companions.all:
			if Companions.owned(p, c["id"]) and Companions.shards(p, c["id"]) >= Companions.star_need(p, c["id"]):
				t0[PlayerGame.SYSTEM_NAMES[Companions.SYS]] = true
				break
	for nm in t0:
		out[nm] = true
		out[nm + "_0"] = true
	if p.vip_level() > p.vip_gift:   # 안 받은 VIP 선물
		out["상점"] = true
	if Packages.pay_ready(p):   # 누적 결제 보상
		out["상점"] = true
	if shop_ready(p) or Daily.deal_new(p):
		out["상점"] = true
	if grow_ready(p):
		out["성장"] = true
	return out


static func grow_ready(p) -> bool:   # 성장 화면의 승급 단추가 금색인 때 (승급 · 승급석 교환 · 모자란 승급석을 주는 던전)
	return p.can_promote() or p.stones_spare() > 0 or (p.dungeon_available() and p.stones < p.stone_need() and (p.tier > 0 or p.stones > 0 or p.best >= CheatModel.ZONE))


static func shop_ready(p) -> bool:   # 추천 탭의 새 상품. 무료 상자와 한정 상품은 상점 안 탭에만 점
	return Packages.is_new(p, "추천")


static func mission_tabs(p) -> Dictionary:   # 받을 것이 있는 미션 화면 이름 → true (안쪽 탭·왼쪽 아이콘 점)
	var d: bool = Daily.attend_ready(p)
	var busy: bool = Unlocks.raid_ready(p) or range(Dungeons.OPEN.size()).any(func(k): return Dungeons.can_run(p, k))   # 던전과 레이드를 도는 동안 상자가 하나 찰 때마다 불러오지 않음
	for i in range(Daily.CHEST_POINTS.size()):
		d = d or ((not busy or Daily.points(p) >= Daily.CHEST_POINTS[-1]) and not p.daily_chests.has(i) and Daily.points(p) >= Daily.CHEST_POINTS[i])
	for i in range(Daily.WCHEST_POINTS.size()):
		d = d or (not p.weekly_chests.has(i) and Daily.wpoints(p) >= Daily.WCHEST_POINTS[i])
	var e := false
	for i in range(Daily.RACE_KILLS.size() + Daily.RACE_PULLS.size()):
		e = e or Daily.race_can(p, i)
	for i in range(WorldOpen.GEMS.size()):   # 월드 미션
		e = e or (WorldOpen.active(p) and not p.wopen_claimed.has(i) and WorldOpen.done(p, i))
	e = e or Rift.ready(p)
	var out := {}
	if d:
		out["일일"] = true
	if e:
		out["이벤트"] = true
	if Passes.hero_ready(p) or Passes.ready(p, "시즌") or Passes.ready(p, "성장"):
		out["패스"] = true
	if not p.ach_due.is_empty():
		out["업적"] = true
	return out


# 매일 하는 일 가운데 고를 것이 없는 것 (월정액의 [한 번에 끝내기]). 소환과 룰렛·주사위·빙고는 직접 하는 재미라 뺌
static func chores_left(p) -> bool:
	return range(Dungeons.OPEN.size()).any(func(i): return Dungeons.can_run(p, i)) or p.dungeon_available() \
		or Unlocks.raid_ready(p) or (p.tower_runs == 0 and Unlocks.tower_can(p)) or HeroParty.tower_new(p) \
		or not Unlocks.idle_teams(p).is_empty() or Daily.qh_cost(p) == 0.0 or not Daily.shop_bought(p, 0) or (Ads.skip(p) and Ads.gem_left(p) > 0) or not p.inbox.is_empty() or Daily.gift_wait(p) == 0.0


static func duels(p) -> int:   # 레이드, 무한의 탑, 영웅의 탑 가운데 지금 할 수 있는 것
	return int(Unlocks.raid_ready(p)) + int(Unlocks.tower_can(p)) + int(HeroParty.tower_can(p))


static func duel_all(p) -> void:   # 도전 화면의 [모두 도전]
	while Unlocks.raid_ready(p):
		Unlocks.run_raid(p)
	if Unlocks.tower_can(p):
		Unlocks.run_tower(p)
	HeroParty.climb(p)


static func chores(p) -> void:
	Dungeons.sweep_all(p)
	while p.run_dungeon():
		pass
	p.swap_stones()   # 100단까지 쓰고도 남는 승급석
	while Unlocks.raid_ready(p):   # 낸 다이아보다 많이 받는 입장까지
		Unlocks.run_raid(p)
	if p.tower_runs == 0 and Unlocks.tower_can(p):   # 하루 한 번만. 강화할 때마다 [한 번에 끝내기]가 다시 나오지 않게
		Unlocks.run_tower(p)
	HeroParty.climb(p)
	for id in Unlocks.idle_teams(p):
		Unlocks.dispatch(p, id, Unlocks.HOUR_OPTIONS[-1])
	while Daily.qh_cost(p) == 0.0:
		Daily.quick_hunt(p)
	while Ads.skip(p) and Ads.gem_left(p) > 0 and Ads.watch(p, "gem_box"):
		pass
	claim_all(p)


# 모두 받기 — 출석·일일/주간 상자·처치 레이스·시즌/성장 패스·이벤트 영웅을 한 번에. 받은 항목 수를 돌려줌
static func claim_all(p) -> int:
	var n := 0
	Mailbox.claim_all(p)
	while Daily.claim_gift(p) > 0.0:
		pass
	if Daily.claim_attend(p):
		n += 1
	Daily.shop_buy(p, 0)   # 상점 무료 상자
	for i in range(Daily.CHEST_POINTS.size()):
		if Daily.claim_chest(p, i):
			n += 1
	for i in range(Daily.WCHEST_POINTS.size()):
		if Daily.claim_wchest(p, i):
			n += 1
	for lv in range(1, Passes.rows("시즌").size() + 1):
		if Passes.claim_season(p, lv) > 0.0:
			n += 1
	for lv in range(1, Passes.rows("성장").size() + 1):
		if Passes.claim_growth(p, lv) > 0.0:
			n += 1
	if Passes.claim_hero(p):
		n += 1
	if Achievements.claim(p):
		n += 1
	if Items.codex_claim(p) > 0.0:
		n += 1
	return n + claim_events(p)


static func claim_events(p) -> int:   # 레이스, 월드 미션, 균열
	var n := 0
	for i in range(Daily.RACE_KILLS.size() + Daily.RACE_PULLS.size()):
		if Daily.claim_race(p, i):
			n += 1
	for i in range(WorldOpen.GEMS.size()):   # 마지막 줄(모두 완료)까지 차례로
		if WorldOpen.claim(p, i):
			n += 1
	return n + Rift.claim_all(p)


static func bond_ready(p) -> bool:
	return range(Companions.BONDS.size()).any(func(i): return Companions.bond_ready(p, i))


static func hero_mats(p) -> bool:   # 편성 탭의 [모두 강화]가 함께 올리는 각성과 초월
	return p.best >= 100 and Companions.discovered(p) > 1 and Enhance.any(p, Companions.SYS)


static func comp_up(p) -> bool:   # 지금 키울 수 있는 영웅이 있음 (별은 전체, 재료 강화는 편성 영웅)
	if Companions.all.any(func(c): return Companions.owned(p, c["id"]) and Companions.shards(p, c["id"]) >= Companions.star_need(p, c["id"])):
		return true
	return Companions.party(p).any(func(id): return Companions.can_up(p, id))
