# 기획서 부록 수치표를 코드에서 뽑아 쓰고, 본문에 적힌 수치가 코드와 같은지 확인
# 실행: godot --headless --path . --script tools/plan_doc.gd [-- 폴더]
extends SceneTree

var dir := "D:/agent/CheatHero_기획서"
var out: PackedStringArray = []


func _table(title: String, head: Array, rows: Array) -> void:
	out.append("\n## %s\n" % title)
	out.append("| %s |" % " | ".join(head))
	out.append("|%s" % "---|".repeat(head.size()))
	for r in rows:
		out.append("| %s |" % " | ".join(r.map(func(x): return str(x))))


func _n(v: float) -> String:   # 1,234
	var s := str(int(v))
	var i := s.length() - 3
	while i > 0:
		s = s.insert(i, ",")
		i -= 3
	return s


func _e(v: float) -> String:   # 1.02 × 10^12
	var k := int(floor(log(v) / log(10.0) + 1e-9))
	return "%.2f × 10^%d" % [v / pow(10.0, k), k]


func _initialize() -> void:
	var ua := OS.get_cmdline_user_args()
	if not ua.is_empty():
		dir = ua[0]
	Codex._ensure()
	Companions._ensure()
	var p := PlayerGame.new(1)
	p.batch_cheat = false
	var R: Array = Codex.rarities.map(func(r): return r["name"])
	out.append("# 부록. 수치표\n\n`tools/plan_doc.gd`가 게임 코드에서 뽑은 표다. 직접 고치지 않는다.")

	_table("1. 월드별 요구 전투력", ["월드", "이름", "마지막 보스", "기본 곡선", "월드 벽", "실제 요구 전투력"], range(1, 11).map(func(w):
		var g: int = w * Formulas.STAGES
		# Removed: return [w, WorldData.world_name(w), WorldData.boss_name(g), _e(Formulas.req_cp(g)), "x%s" % _n(p.wall(g)) if p.wall(g) >= 1000 else "x%.1f" % p.wall(g), _e(Formulas.req_cp(g) * p.wall(g))]))
		return [w, WorldData.world_name(w), WorldData.boss_name(g), _e(Formulas.req_cp(g)), "x%s" % (_n(p.wall(g)) if p.wall(g) < 1e9 else _e(p.wall(g))) if p.wall(g) >= 1000 else "x%.1f" % p.wall(g), _e(Formulas.req_cp(g) * p.wall(g))]))   # Modified: C-644 — 정수로 담지 못하는 큰 배율
	_table("2. 월드별 소환 확률", ["월드"] + R, range(1, 11).map(func(w): return [w] + Info.rarity_rates(w).map(func(x): return "%.4f%%" % (x * 100.0) if x > 0.0 else "없음")))
	_table("3. 등급별 값", ["등급", "도감 기본 효과", "동료 전투 패시브 기본", "동료 보조 패시브 기본", "동료 강화 효율", "전용 장비 확률", "용사 스킬 위력", "여는 월드"], range(6).map(func(r):
		return [R[r], "%.1f%%" % (Codex.rarities[r]["base"] * 100.0), "%d%%" % roundi(Companions.POWER_BASE[r] * 100.0), "%d%%" % roundi(Companions.PASSIVE_BASE[r] * 100.0), "x%s" % Companions.GROW_R[r], "%d%%" % roundi(Companions.GEAR_RATE[r] * 100.0), "x%s" % PlayerGame.SKILL_GRADE[r], maxi(1, int(Codex.rarities[r]["min_grade"]) - 4)]))
	_table("4. 동료 명단", ["등급", "이름", "직업", "역할", "스킬", "스킬 효과", "패시브", "별 3 패시브"], Companions.all.map(func(c):
		return [R[c["rarity"]], c["name"], c["class"], c["role"], c["skill"], Companions.SKILL_NAMES[c["skill_type"]], Companions.PASSIVE_NAMES[c["passive_type"]], Companions.PASSIVE_NAMES[c["passive2_type"]]]))
	_table("5. 상품", ["분류", "상품", "정가", "다이아", "1,000원당 다이아", "한도"], Packages.CATALOG.keys().map(func(id):
		var c: Array = Packages.CATALOG[id]
		var pr: float = p.products[id]["price"]
		var gm: float = p.products[id]["diamonds"]
		return [c[0], p.products[id]["name"], _n(pr) + "원", _n(gm), roundi(gm / pr * 1000.0), "%s %d회" % [Packages.PERIOD_NAME[c[2]], c[1]]]))
	_table("6. VIP에 필요한 정가 합계", ["VIP", "금액"], range(1, 16).map(func(n): return [n, _n(PlayerGame.vip_threshold(n)) + "원"]))
	_table("7. 일일·주간 미션", ["구분", "미션", "점수"], Daily.SLOTS.map(func(s): return ["일일", s[0], 10]) + Daily.WSLOTS.map(func(s): return ["주간", s[0], 15]))
	_table("8. 업적", ["업적", "다이아"], Achievements.list(p).map(func(a): return [a[1], _n(Achievements.reward(a[0]))]))
	_table("9. 승급", ["단", "필요한 최고 기록", "승급석", "이 단까지 합계", "승급 던전 1회"], [1, 5, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100].map(func(t):
		return [t, Formulas.label(t * CheatModel.ZONE), _n(CheatModel.stone_per_tier(t - 1)), _n(range(t).reduce(func(a, k): return a + CheatModel.stone_per_tier(k), 0)), CheatModel.stone_per_day(t - 1)]))
	_table("10. 레이드 단계", ["단계", "다이아 (1번째 보스)"], [1, 3, 5, 8, 10, 13, 15, 18, 20, 25].map(func(l): return [l, _n(Unlocks.raid_tickets(l) * 100.0)]))
	_table("11. 별에 드는 조각 (EX 기준)", ["별", "조각"], [1, 2, 3, 5, 8, 10, 15, 20, 25, 30].map(func(l): return [l, _n(Codex.shard_need(l - 1, 5))]))
	_table("12. 동료 인연", ["인연", "동료", "한 단계"], range(Companions.BONDS.size()).map(func(i): return [Companions.BONDS[i][0], ", ".join(Companions.BONDS[i][1].map(func(id): return Companions.info(id)["name"])), "%.1f%%" % (Companions.bond_pct(i, 1) * 100.0)]))   # Added: C-438
	var f := FileAccess.open(dir + "/부록_수치표.md", FileAccess.WRITE)
	if f == null:
		push_error("쓸 수 없는 폴더: " + dir)
		quit(1)
		return
	f.store_string("\n".join(out) + "\n")
	f.close()
	quit(_check(p))


# [문서 앞 번호, 문서에 있어야 하는 글]
func _facts(p) -> Array:
	var a: Array = [
		["02", "다이아 %s을 가지고 시작" % _n(PlayerGame.START_GEMS)], ["02", "다이아 %s을 받음" % _n(PlayerGame.FIRST_REBIRTH_GEMS)], ["02", "끝내면 다이아 %d을" % Tutorial.QUEST_GEMS],
		["03", "`7천만 × %s^스테이지 × %s^(스테이지÷%d)`" % [Formulas.R, Formulas.STEP_MULT, Formulas.STEP_EVERY]], ["03", "제한 시간 %d초" % Formulas.T_BOSS], ["03", "`%d^((스테이지−1)÷5000)^%s`" % [PlayerGame.WALL_R, PlayerGame.WALL_EXP]],
		["03", "비율이 %d배를 넘으면 질주한다. 1초에 %d스테이지" % [CheatModel.DASH_RATIO, CheatModel.DASH_PER_SEC]], ["03", "1-1은 요구 전투력 %d에서 시작해 1-%d" % [PlayerGame.EARLY_REQ, PlayerGame.EARLY_END]],
		["03", "%d초마다 하나씩" % CheatModel.EVENT_EVERY], ["03", "하루 %d번까지 나온다" % PlayerGame.WALL_EVENTS], ["03", "시간당 %d" % PlayerGame.OFFLINE_GEMS_H], ["03", "기본 %d시간까지" % (PlayerGame.OFFLINE_MAX_SEC / 3600.0)],
		["04", "전투력 = %s" % PlayerGame.BASE_CP], ["04", "약 %.3f배" % Formulas.TIER_MULT], ["04", "하나마다 %s배" % Formulas.MARK_MULT], ["04", "스테이지 ÷ %d만큼" % Formulas.MARK_PER], ["04", "%d × (승급 단 + 1)" % Formulas.MARK_CAP_PER_TIER],
		["04", "모두 배우는 데 %d포인트" % PlayerGame.trait_total()], ["04", "%d골드에서 시작해 레벨마다 %s배" % [PlayerGame.GOLD_COST_BASE, PlayerGame.GOLD_COST_R]], ["04", "1회 %d + 현재 단 × %d개" % [CheatModel.stone_per_day(0), CheatModel.stone_per_day(1) - CheatModel.stone_per_day(0)]],
		["05", "1회 다이아 %d" % PlayerGame.PULL_GEMS], ["05", "확률이 %s배" % Formulas.GRADE_RATE], ["05", "유물 %d종" % Codex.items.size()], ["05", "기본 효과의 %d%%가" % (Codex.LV_STEP * 100)], ["05", "%d번째에 %d개" % [Codex.SHARD_STEPS.size(), Codex.SHARD_STEPS[-1]]],
		["06", "%d명이 있고" % Companions.all.size()], ["06", "전투력 +%d%%" % roundi(Companions.SYNERGY_PCT * 100)], ["06", "다이아 %s × 등급 순서" % _n(Companions.COSTUME_GEMS)], ["06", "재사용 시간이 %s배" % Companions.SET_CD], ["06", "시간 %d초 감소" % Companions.HEAL_CD_CUT],
		["07", "+%d%%, %d레벨마다 %s배" % [Enhance.LV_PCT * 100, Enhance.MILE_EVERY, Enhance.MILE_MULT]], ["07", "룬 %d개" % Options.REROLL_RUNES], ["07", "같은 등급 %d장" % Enhance.SYNTH_N],
		["08", "종류마다 하루 %d회" % Dungeons.DAILY], ["08", "하루 무료 %d회, 다이아 %d으로 %d회 더" % [Unlocks.RAID_FREE, Unlocks.RAID_PAID_GEMS, Unlocks.RAID_PAID]], ["08", "하루 %d회. 한 번 도전하면" % Unlocks.TOWER_RUNS], ["08", "정가 %s원" % _n(PlayerGame.STONE_TICKET_WON)],
		["09", "합계 다이아 %s" % _n(Daily.CHEST_GEMS.reduce(func(x, y): return x + y))], ["09", "합계 %s" % _n(Daily.RACE_GEMS.reduce(func(x, y): return x + y))], ["09", "한 줄에 %d" % Daily.BINGO_LINE_GEMS], ["09", "정가 %s원) 다이아 %s" % [_n(Passes.GROWTH_WON), _n(Passes.rows("성장")[0]["normal"])]], ["09", "무료 다이아 %s" % _n(Passes.rows("성장")[0]["free"])], ["09", "시즌 점수 %d을" % Passes.HERO_POINTS],
		# Removed: ["10", "봇 %d명" % League.BOTS], ["10", "하루 %d번. 위" % League.DUEL_N], ["10", "이기면 다이아 %d, %d, %d, 지면 %d" % [League.FOE_GEMS[0], League.FOE_GEMS[1], League.FOE_GEMS[2], League.DUEL_GEMS[0]]], ["10", "| 1위 | %s |" % _n(League.reward_for(1, 0)[0] * 100.0 + League.reward_for(1, 0)[1])],   # P-26
		# Removed: ["10", "길드 레벨은 %d까지. 레벨마다 전투력 +%d%%" % [Guild.MAX_LV, Guild.BUFF_STEP * 100]], ["10", "매일 경험치 %d을" % Guild.BOT_EXP],   # P-25
		["11", "하루 %d회까지. 광고 제거" % Ads.DAILY_TOTAL], ["11", "하루 무료 %d회, 모두 %d회까지" % [Daily.QH_FREE, Daily.QH_MAX]], ["11", "| 골드 2배 1시간 | %d |" % Ads.SURFACES["gold"][1]], ["11", "| 다이아 100 | %d |" % Ads.SURFACES["gem_box"][1]], ["11", "10%%로 3배 | 하루 %d회 |" % Packages.CATALOG["lucky_box"][1]],
	]
	a.append(["05", "SR은 %d회, SSR은 %s회 안에" % [PlayerGame.PITY[0][1], _n(PlayerGame.PITY[1][1])]])   # Added: BM
	a.append_array([["04", "1포인트마다 전투력 %s배 |" % PlayerGame.REPEAT_MULT], ["04", "시즌마다 %s배, 한도 없음" % Passes.HERO_MULT], ["04", "전투가 %d배 빠르다" % PlayerGame.CLIMB_SPEED], ["08", "전투력 %s배, 한도 없음" % Dungeons.STAT_MULT]])   # Added: P-10·P-11·P-8·P-19
	a.append_array([["09", "| 다이아 | %s |" % " | ".join(Daily.WCHEST_GEMS.map(_n))], ["09", "다이아 %s. 선물마다" % ", ".join(Daily.GIFT_GEMS.map(_n))]])   # Added: P-26·P-28
	# Removed: ["07", "| %s배 | 20 + 월드마다 3 |" % Enhance.AW_MULT], ["07", "| %s배 | 20 + 월드마다 3 |" % Enhance.TR_MULT], ["07", "| 일반 | %d%% | %d%% |" % [roundi(Options.RANK_UP[0] * 100), roundi(Options.VALUE[0][0] * 100)]]
	for m in [Enhance.AW_MULT, Enhance.TR_MULT]:   # Modified: C-644 — 6월드부터 다른 한도(C-514), 옵션 여덟 등급(C-538)
		a.append(["07", "| %s배 | 20 + 월드마다 3, %d월드부터 %d스테이지마다 1. 최대 %d |" % [m, Enhance.LATE_W + 1, Enhance.LATE_STEP, Enhance.CAP[1] + 3 * Enhance.LATE_W + (Formulas.TOTAL - Enhance.LATE_W * Formulas.STAGES) / Enhance.LATE_STEP]])
	a.append(["07", "월드마다 2, 최대 %d" % Enhance.LV_CAP_MAX])
	for i in range(Options.TIER_NAMES.size()):
		var up: String = "%s%% | %s회" % [str(snappedf(Options.RANK_UP[i] * 100.0, 0.001)).trim_suffix(".0"), _n(ceili(2.0 / Options.RANK_UP[i]))] if i < Options.RANK_UP.size() else " | "
		a.append(["07", "| %s | %s | %d%% | %d%% | %s시간 |" % [Options.TIER_NAMES[i], up, roundi(Options.VALUE[0][i] * 100), roundi(Options.VALUE[1][i] * 100), str(Options.VALUE[3][i]).trim_suffix(".0")]])
	for n in range(1, 16):
		var pk: Array = PlayerGame.VIP_PERKS[n]
		a.append(["11", "| %d | %s | %s |" % [n, {"idle": "방치 시간 +%d시간", "gold": "골드 획득 +%d%%", "summon": "추가 소환 +%d%%", "hunt": "무료 빠른 사냥 +%d회", "dungeon": "던전마다 +%d회"}[pk[0]] % (pk[1] if pk[1] >= 1 else roundi(pk[1] * 100.0)), _n(PlayerGame.VIP_GIFT[n - 1])]])
	a.append(["12", "`WALL_EXP` %s" % PlayerGame.WALL_EXP])
	a.append(["12", "`WORLD_X` %s" % ", ".join(PlayerGame.WORLD_X.map(func(x): return str(x).trim_suffix(".0")))])
	a.append(["08", "단계 × 0.2"])
	a.append(["09", "업적은 %d개" % Achievements.list(p).size()])
	a.append(["09", "칭호 %d개" % Achievements.TITLES.size()])
	for r in Codex.list(4):
		a.append(["05", "%s(%s)" % [r["name"], Codex.EFFECT_NAMES[r["effect"]]]])
	a.append(["11", "상품은 %d개다" % Packages.CATALOG.size()])
	a.append(["05", "| 다이아 | %s | %s |" % [" | ".join(Items.CODEX_GEMS.map(func(x): return _n(x))), _n(Items.codex_gems(Items.CODEX_GOALS.size()))]])   # Added: P-9
	for id in Packages.LIMITED:
		a.append(["11", "| %s | %s원 |" % [p.products[id]["name"], _n(Packages.price(p, id))]])
	for id in Packages.LUCKY:
		a.append(["11", "| %s원 | %d%%로 %d배 |" % [_n(Packages.price(p, id)), roundi(Packages.LUCKY[id][0] * 100.0), Packages.LUCKY[id][1]]])
	for s in PlayerGame.SKILLS:
		a.append(["03", "%s | %s배 | %d초 | %d초" % [s[0], str(s[1]).trim_suffix(".0"), s[2], s[3]]])
	for r in range(6):
		a.append(["05", "| %s | %s%% |" % [Codex.rarities[r]["name"], str(Codex.rarities[r]["base"] * 100.0).trim_suffix(".0")]])
		a.append(["06", "| %s | %d | %d%% | %d%% | %s배 |" % [Codex.rarities[r]["name"], Companions.all.filter(func(c): return c["rarity"] == r).size(), roundi(Companions.POWER_BASE[r] * 100.0), roundi(Companions.PASSIVE_BASE[r] * 100.0), str(Companions.GROW_R[r]).trim_suffix(".0")]])
	a.append(["06", "%d%% × 등급 순서" % roundi(Companions.OWN_PCT * 100.0)])
	for s in Codex.SYS:
		a.append(["05", "| %s | %d |" % [PlayerGame.SYSTEM_NAMES[s], Codex.list(s).size()]])
	for id in PlayerGame.TRAIT_ORDER:
		a.append(["04", "| %s | %d |" % [PlayerGame.TRAITS[id]["name"], PlayerGame.TRAITS[id]["cost"]]])
	for id in ["goblin", "intruder", "merchant"]:
		a.append(["03", "다이아 %d, " % PlayerGame.EVENTS[id]["gems"]])
	for u in Tutorial.UNLOCKS:
		a.append(["02", "| %s |" % Formulas.label(u[0])])
	# Removed: for c in Daily.COUPONS:   # P-25
		# a.append(["09", "`%s` %s" % [c, _n(Daily.COUPONS[c])]])
	for m in Achievements.milestones(p):
		a.append(["09", " | %d |" % m[1]])
	return a


func _check(p) -> int:
	var docs := {}
	for f in DirAccess.get_files_at(dir):
		docs[f.left(2)] = FileAccess.get_file_as_string(dir + "/" + f)
	var facts := _facts(p)
	var bad := 0
	for x in facts:
		if not str(docs.get(x[0], "")).contains(x[1]):
			bad += 1
			print("다름 %s: %s" % x)
	print("문서 수치 %d개 가운데 %d개가 코드와 다름" % [facts.size(), bad])
	return mini(bad, 1)
