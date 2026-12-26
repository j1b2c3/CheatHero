# Added: 진행도 점검 — 치트 없는 성실한 플레이로 콘텐츠 해금 날짜, 진행 곡선, 막힘 비율을 출력 (재미·동기·난이도 검증용)
# 실행: godot --headless --path . --script tests/progress_check.gd
extends SceneTree

const CHECKS := [   # [이름, 조건 Callable 대신 id]
	["승급 1단", "tier1"], ["승급 3단", "tier3"], ["승급 5단", "tier5"], ["리그 입장(1-300)", "league"], ["레이드 1", "raid0"], ["원정대 1팀(1-2000)", "t1"],
	["무한의 탑 1(1-3000)", "tw0"], ["채굴(2-1)", "mine"], ["레이드 2(5-1)", "raid1"], ["첫 환생", "loop1"], ["탑 2구간(2-2500)", "tw1"], ["원정대 2팀(3-1)", "t2"], ["펫 둥지 던전(3-2001)", "pdg"], ["유물 지하묘지 던전(4-1001)", "rdg"], ["펫 팀(6-1)", "pet"], ["탑 3구간(7-1)", "tw2"], ["원정대 3팀(8-1)", "t3"], ["레이드 3(8-2501)", "raid2"], ["월드 5 도달", "w5"], ["월드 7 도달", "w7"],
	["월드 10 도달", "w10"], ["엔딩", "end"],
]


func _initialize() -> void:
	var seeds := [21, 22]   # Modified: "seed=N" 으로 시드 하나만 (시드별로 나눠 동시에 돌리기)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seed="):
			seeds = [int(a.trim_prefix("seed="))]
	for seed_v in seeds:
		_run(seed_v)
	quit()


func _hit(p, id: String) -> bool:
	match id:
		"tier1": return p.tier >= 1
		"tier3": return p.tier >= 3
		"tier5": return p.tier >= 5
		"league": return p.league_tier >= 0
		"raid0": return Unlocks.raid_unlocked(p).has(0)
		"t1": return p.max_g >= 2000
		"tw0": return p.max_g >= 3000
		"tw1": return p.max_g >= 7500
		"t2": return p.max_g >= 5001   # Modified: C-442
		"pet": return p.max_g >= 25001
		"pdg": return p.max_g >= 10001   # Added: 루프 96회차 — 던전·탑 3구간 해금도 세기 (Tutorial.UNLOCKS 와 같은 값)
		"rdg": return p.max_g >= 16001
		"tw2": return p.max_g >= 30001
		"t3": return p.max_g >= 35001
		"raid2": return Unlocks.raid_unlocked(p).has(2)
		"mine": return p.max_g >= Unlocks.MINE_UNLOCK
		"raid1": return Unlocks.raid_unlocked(p).has(1)
		"loop1": return p.loops >= 1
		"w5": return Formulas.world_of(p.max_g) >= 5
		"w7": return Formulas.world_of(p.max_g) >= 7
		"w10": return Formulas.world_of(p.max_g) >= 10
		"end": return p.ended
	return false


func _run(seed_v: int) -> void:
	var p := PlayerGame.new(seed_v)
	p.trait_points_earned = 17
	for id in PlayerGame.TRAIT_ORDER:
		p.buy_trait(id)
	p.batch_cheat = false
	p.auto_cheat_days = false
	p.run_batch()
	var got := {}
	var steps := 0
	var day_t := 0.0
	var blocked_steps := 0
	var snap := {}
	while steps < 14 * 3600 * 4 and not p.ended:
		p.step(0.25)
		steps += 1
		day_t += 0.25
		if fmod(day_t, 60.0) < 0.25:   # Added: C-20 — 1분마다 가이드 퀘스트 보상 받기 (다이아 수입에 포함)
			while Tutorial.claim_quest(p):
				pass
		if p.blocked:
			blocked_steps += 1
		if day_t >= 60.0:
			day_t = 0.0
			for i in range(Daily.SLOTS.size()):
				var si := Daily.slot_info(p, i)
				Daily.add(p, si[1], maxi(0, si[2] - Daily.count(p, si[1])))
			for k in Ads.SURFACES:
				while Ads.left(p, k) > 0:
					Ads.watch(p, k, p.day % 5)
			for sy in range(5):
				Ads.free_pull(p, sy)
			Daily.claim_attend(p)
			for i in range(Daily.CHEST_POINTS.size()):
				Daily.claim_chest(p, i)
			Passes.claim_hero(p)
			p._day_pass(false)
			p.run_batch()
			for c in CHECKS:
				if not got.has(c[1]) and _hit(p, c[1]):
					got[c[1]] = p.day
			if [1, 7, 30, 100, 200, 400, 600, 800].has(p.day) and not snap.has(p.day):
				snap[p.day] = Formulas.label(p.max_g)
	print("== seed %d: 끝 %s, 일차 %d, 막힘 비율 %.0f%%" % [seed_v, Formulas.label(p.g), p.day, 100.0 * blocked_steps / maxf(steps, 1)])
	print("  강화 배수 x%s, 단계 %s, 재화 %s" % [NumFmt.korean(Enhance.total_mult(p)), p.enh, p.mats])   # Added
	print("  전용 %s, 옵션 전투력 +%d%% 골드 +%d%% 룬 %d" % [p.excl, int(Options._sum(p, 0) * 100.0), int(Options._sum(p, 1) * 100.0), int(p.runes)])   # Added
	print("  능력치 %s, 치명 확률 %s" % [p.stats, PlayerGame.crit_text(p.stats[2])])   # Added: C-23
	for c in CHECKS:
		print("  %-20s %s" % [c[0], ("%d일차" % got[c[1]]) if got.has(c[1]) else "못 감"])
	for d in snap:
		print("  %d일차 최고 %s" % [d, snap[d]])
