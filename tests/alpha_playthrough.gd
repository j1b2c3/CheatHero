# Added: 알파 점검 — 치트 없이(충전·일괄 치트·치트 하루 종료 없음) 자동 환생·승급만으로 엔딩까지 가는지 확인.
# 실행: godot --headless --path . --script tests/alpha_playthrough.gd
extends SceneTree


var sec_per_day := 60.0   # Added
var nonew := false   # Added: 장르 보완 콘텐츠(빠른 사냥·상점·우편·길드)를 안 쓰는 실험
var pkg := false   # Added: 재설계 — "-- pkg" 로 실행하면 매일 패키지를 한도만큼 0원 결제로 사는 플레이어


func _initialize() -> void:
	pkg = OS.get_cmdline_user_args().has("pkg")
	for a in OS.get_cmdline_user_args():   # Added: "mpd=60" → 게임 하루에 플레이 60분 (기본 1분 = 압축 측정)
		if a.begins_with("mpd="):
			sec_per_day = float(a.trim_prefix("mpd=")) * 60.0
	var ua := OS.get_cmdline_user_args()   # Added: 원인 분리 실험 — nocodex / nocomp / nonew (새 콘텐츠 안 씀) / seed=N (시드 하나)
	Codex.sim_off = ua.has("nocodex")
	Companions.sim_off = ua.has("nocomp")
	nonew = ua.has("nonew")
	for a in ua:   # Added: "wall=2.5" → 월드 벽 세기 실험
		if a.begins_with("wall="):
			PlayerGame.WALL_R = float(a.trim_prefix("wall="))
		if a.begins_with("wexp="):   # Added: P-24
			PlayerGame.WALL_EXP = float(a.trim_prefix("wexp="))
	var seeds := [21, 22, 23]
	for a in ua:
		if a.begins_with("seed="):
			seeds = [int(a.trim_prefix("seed="))]
	var tot := 0
	for seed_v in seeds:   # 난수 편차가 커서 시드 3개 평균
		tot += _run(seed_v)
	print("alpha no-cheat 평균 도달 스테이지 번호: %d (%s)" % [tot / seeds.size(), Formulas.label(tot / seeds.size())])
	quit()


func _run(seed_v: int) -> int:
	var p := PlayerGame.new(seed_v)
	p.trait_points_earned = 17
	for id in PlayerGame.TRAIT_ORDER:
		p.buy_trait(id)
	p.batch_cheat = false
	p.auto_cheat_days = false
	p.run_batch()   # 시작 소환·강화
	var steps := 0
	var day_t := 0.0
	while steps < 14 * 3600 * 4 * int(sec_per_day / 60.0) and not p.ended:   # 최대 840일 (Modified: 하루 길이 반영)
		p.step(0.25)
		steps += 1
		day_t += 0.25
		if fmod(day_t, 60.0) < 0.25:   # Added: C-20 — 1분마다 가이드 퀘스트 보상 받기 (다이아 수입에 포함)
			while Tutorial.claim_quest(p):
				pass
		if day_t >= sec_per_day:   # Modified: 하루 길이 매개변수   # 실제 1분 = 게임 하루 종료 한 번 (치트 아님: 자연 경과 근사)
			day_t = 0.0
			for i in range(Daily.SLOTS.size()):   # 성실한 플레이어: 일일·주간 미션을 모두 채움 (소탕·소환·강화는 실제 수행 대신 카운터만)
				var si := Daily.slot_info(p, i)
				Daily.add(p, si[1], maxi(0, si[2] - Daily.count(p, si[1])))
			for i in range(Daily.WSLOTS.size()):
				var wi := Daily.wslot_info(p, i)
				p.weekly[wi[1]] = maxi(int(p.weekly.get(wi[1], 0)), wi[2])
			for k in Ads.SURFACES:   # 광고 지면과 무료 1연을 전부 사용
				while Ads.left(p, k) > 0:
					Ads.watch(p, k, p.day % 5)
			for sy in range(5):
				Ads.free_pull(p, sy)
			p.grow_collections()   # Added: 하루 한 번 도감·동료 일괄 강화 (성실한 플레이어)
			# Added: 장르 보완 콘텐츠 — 무료 빠른 사냥·일일 상점 무료 상자·우편 모두 받기·길드 출석/기부/보스, 코인은 다이아로
			while not nonew and Daily.qh_cost(p) == 0.0:
				Daily.quick_hunt(p)
			if not nonew:
				Daily.shop_buy(p, 0)
				Mailbox.claim_all(p)
				# Removed: Guild.check_in(p)   # P-25
				# while Guild.donate(p):
					# pass
				# while Guild.boss(p) > 0:
					# pass
				# while Guild.buy(p, 0):
					# pass
				# while Guild.skill_up(p):   # Added: P-10
					# pass
			Daily.claim_attend(p)   # 성실한 플레이어: 출석·일일 상자를 받고 하루를 보냄
			for i in range(Daily.CHEST_POINTS.size()):
				Daily.claim_chest(p, i)
			for i in range(Daily.WCHEST_POINTS.size()):   # 주간 상자·시즌/성장 패스 무료 줄 수령
				Daily.claim_wchest(p, i)
			for i in range(Daily.RACE_KILLS.size()):
				Daily.claim_race(p, i)
			Passes.claim_hero(p)   # 이벤트 영웅 (시즌 포인트 500 이상)
			for lv in range(1, 31):
				Passes.claim_season(p, lv)
			for lv in range(1, 21):
				Passes.claim_growth(p, lv)
			if pkg:   # Added: 패키지 전부 한도만큼 구매 + 패스·입장권도 결제창 경유
				for id in Packages.CATALOG:
					while Packages.purchase(p, id) >= 0.0:
						pass
				Packages.cover(p, Passes.SEASON_NORMAL_WON + Passes.SEASON_SUPER_WON + Passes.GROWTH_WON * 20)   # Modified: P-4
				Passes.buy_season(p, false)
				Passes.buy_season(p, true)
				for lv in range(1, 21):
					if Passes.growth_level_open(p, lv):
						Passes.buy_growth(p, lv)
				Packages.cover(p, PlayerGame.STONE_TICKET_WON * PlayerGame.TICKETS_PER_DAY + PlayerGame.GOLD_BOX_WON)
				p.buy_gold_box()
			if OS.get_cmdline_user_args().has("sub"):   # Added: P-4 — "sub": 월정액 2종·일반 패스·성장 패스·영구 상품만 사는 소과금
				for id in ["monthly", "monthly_premium", "ad_remove", "speed2x"]:
					Packages.purchase(p, id)
				Packages.cover(p, Passes.SEASON_NORMAL_WON + Passes.GROWTH_WON * 20)
				Passes.buy_season(p, false)
				for lv in range(1, 21):
					if Passes.growth_level_open(p, lv):
						Passes.buy_growth(p, lv)
			while p.buy_repeat():   # Added: C-432 — 특성 강화를 안 써서 실제보다 느리게 재던 것
				pass
			p._day_pass(false)
			p.run_batch()
	print(("[pkg] " if pkg else "") + "seed %d alpha no-cheat: %s after %.0f min, loops %d, tier %d, day %d, stage %s" % [seed_v, ("ENDED" if p.ended else "NOT ENDED"), steps * 0.25 / 60.0, p.loops, p.tier, p.day, Formulas.label(p.g)])
	print("  능력치 %s, 치명 확률 %s" % [p.stats, PlayerGame.crit_text(p.stats[2])])   # Added: C-23
	return p.g
