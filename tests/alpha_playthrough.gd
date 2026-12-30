# 진행 측정: 매일 정해진 시간만 켜고 할 일을 모두 하는 사람이 언제 어디까지 가는지. 검사가 아니라 난이도를 정할 때 쓰는 도구.
# 실행: godot --headless --path . --script tests/alpha_playthrough.gd -- pkg seed=21 days=120
#   (없음) 무과금 / sub 월정액 둘·일반 시즌 패스·성장 패스·영구 상품 / pkg 모든 상품을 한도까지
#   mpd=30 하루에 켜 두는 분, away=23.5 꺼 두는 시간(0 이면 방치 보상과 원정 없음), days=840 날수
#   save=폴더/이름 30·60·90·120일과 100일마다 저장, from=파일 그 저장에서 이어서
#   wall= wexp= wx=0,0,… 난이도 실험, nocodex nocomp 원인 분리
extends SceneTree

var opt := {"seed": "21", "mpd": "30", "away": "23.5", "days": "840"}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		opt[kv[0]] = kv[1] if kv.size() > 1 else ""
	Codex.sim_off = opt.has("nocodex")
	Companions.sim_off = opt.has("nocomp")
	if opt.has("wall"):
		PlayerGame.WALL_R = float(opt["wall"])
	if opt.has("wexp"):
		PlayerGame.WALL_EXP = float(opt["wexp"])
	if opt.has("wx"):
		PlayerGame.WORLD_X = Array(opt["wx"].split(",")).map(func(x): return float(x))
	_run()
	quit()


func _run() -> void:
	var p := PlayerGame.new(int(opt["seed"]))
	p.trait_points_earned = 17   # 자동 환생을 처음부터 배운 채 시작 (직접 누르는 첫 며칠을 대신함)
	for id in PlayerGame.TRAIT_ORDER:
		p.buy_trait(id)
	if opt.has("from"):
		p.from_dict(JSON.parse_string(FileAccess.get_file_as_string(opt["from"])))
	p.batch_cheat = false
	p.stat_auto = true   # 특성 일괄 처리를 배우면 게임에서도 켜짐 (안 켜면 환생 뒤 능력치가 0에 머묾)
	p.batch_on = true   # 다이아가 생기면 바로 소환하는 사람
	p.auto_cheat_days = false
	p.run_batch()
	var world := Formulas.world_of(p.max_g)
	var last := p.day + int(opt["days"])
	while p.day < last and not p.ended:
		for i in range(int(float(opt["mpd"]) * 60.0 * 4.0)):
			p.step(0.25)
			if i % 240 == 0:
				while Tutorial.claim_quest(p):
					pass
			if p.ended:
				break
		_chores(p)
		_buy(p)
		p.run_batch()
		Companions.auto_form(p)   # 게임은 직접 세운 편성을 바꾸지 않으므로 봇이 [자동 편성]을 누름
		_team_up(p)
		if Formulas.world_of(p.max_g) > world:
			world = Formulas.world_of(p.max_g)
			print("월드 %d: %d일" % [world, p.day])
		if p.day in [1, 7, 14, 30, 60, 90, 120] or p.day % 100 == 0:
			print("%d일 %s 승급 %d 환생 %d 소환 %d" % [p.day, Formulas.label(p.max_g), p.tier, p.loops, p.total_pulls])
			if opt.has("save"):
				p.save_to("%s%d.json" % [opt["save"], p.day])
		Rift.advance(p, float(opt["away"]) * 3600.0, true)
		p._day_pass(false)
		if float(opt["away"]) > 0.0:
			p.offline_reward(float(opt["away"]) * 3600.0)
			p.double_offline()
	print("%s 시드 %s: %s %d일 %s" % [" ".join(["pkg", "sub"].filter(func(k): return opt.has(k))), opt["seed"], "엔딩" if p.ended else "진행 중", p.day, Formulas.label(p.max_g)])


# 하루 할 일을 모두 함. 미션은 실제로 하는 대신 집계만 채움
func _chores(p: PlayerGame) -> void:
	for i in range(Daily.SLOTS.size()):
		var si := Daily.slot_info(p, i)
		Daily.add(p, si[1], maxi(0, si[2] - Daily.count(p, si[1])))
	for i in range(Daily.WSLOTS.size()):
		var wi := Daily.wslot_info(p, i)
		p.weekly[wi[1]] = maxi(int(p.weekly.get(wi[1], 0)), wi[2])
	for k in Ads.SURFACES:
		while Ads.left(p, k) > 0 and Ads.watch(p, k, p.day % 5):
			pass
	for s in range(Formulas.SYSTEM_COUNT):
		Ads.free_pull(p, s)
	while Daily.roulette_left(p) > 0 and Daily.spin_roulette(p) >= 0:
		pass
	while Daily.dice_left(p) > 0 and Daily.roll_dice(p) > 0:
		pass
	for i in range(25):
		if Daily.bingo_left(p) > 0:
			Daily.open_bingo(p, i)
	if float(opt["away"]) > 0.0:
		Badges.chores(p)
	else:
		Mailbox.claim_all(p)
		Badges.claim_all(p)
	while Rift.pick(p, 0):
		pass
	Packages.pay_claim(p)
	for id in Passes.SHOP:
		while Passes.shop_buy(p, id):
			pass
	while p.pick_step((p.step_pick[0] + p.step_pick[1] + p.step_pick[2]) % 3):   # 골고루
		pass
	while p.buy_repeat():
		pass
	p.swap_stones()
	if Enhance.swap_gain(p) >= 1.0:
		Enhance.swap(p)
	if Enhance.rune_gain(p) >= 1.0:
		Enhance.swap_rune(p)


func _team_up(p: PlayerGame) -> void:   # 더 좋은 영웅을 얻으면 물러나는 영웅을 초기화해 키우고, 레이드의 영웅들도 키움
	var best := Companions.best_team(p, true)
	var out := Companions.party(p).filter(func(x): return not best.has(x))
	if not out.is_empty() and p.gems >= Companions.RESET_GEMS * out.size():
		for id in out:
			Companions.reset(p, id)
		p.comp_party = best
		p._cp = -1.0
		Companions.grow_all(p)
	Companions.grow_all(p, HeroParty.team(p, "raid"))
	HeroParty.climb(p)


func _buy(p: PlayerGame) -> void:
	if not (opt.has("pkg") or opt.has("sub")):
		return
	for id in (Packages.CATALOG.keys() if opt.has("pkg") else ["monthly", "monthly_premium", "ad_remove", "speed2x"]):
		while Packages.purchase(p, id) >= 0.0:
			pass
	Packages.cover(p, Passes.SEASON_NORMAL_WON + Passes.SEASON_SUPER_WON + Passes.GROWTH_WON * 20)
	Passes.buy_season(p, false)
	if opt.has("pkg"):
		Passes.buy_season(p, true)
	for lv in range(1, 21):
		if Passes.growth_level_open(p, lv):
			Passes.buy_growth(p, lv)
	if opt.has("pkg"):
		Packages.cover(p, PlayerGame.STONE_TICKET_WON * PlayerGame.TICKETS_PER_DAY + PlayerGame.GOLD_BOX_WON)
		p.buy_gold_box()
