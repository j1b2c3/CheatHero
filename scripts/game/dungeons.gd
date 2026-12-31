# 재화 던전 3종 (방치형 공통: 골드 던전·강화 던전·스탯 던전). 소탕 가능 최고 레벨 = 일반 진행 최고 스테이지 / 100.
# 하루 3회씩 소탕 (게임 날짜가 바뀌면 초기화). 치트 경로는 쓰지 않음(기준선 유지). 수동 소탕 버튼 + 하루 종료 때 자동 소탕.
class_name Dungeons
extends RefCounted

const NAMES := ["골드 던전", "강화 던전", "스탯 던전", "펫 둥지", "유물 지하묘지", "영웅 수련장", "룬 제단"]
# 2일차부터 18일차까지 새로 열리는 것이 없어서 앞당김 (12001)
const OPEN := [0, 0, 0, 9001, 11001, 18501, 45001]   # 개방 전역 스테이지. 펫 둥지와 유물 지하묘지는 무과금의 4일째와 6일째. 영웅 수련장은 무과금이 한 달 반쯤 닿는 곳, 룬 제단(10-1)은 레이드 3 뒤로 새로 열리는 것이 없어서 넣음
const DAILY := 3
const STAT_MULT := 1.01   # 스탯 던전 1회마다 전투력 x1.01, 한도 없음


static func max_level(p) -> int:
	return maxi(p.best, 0) / 100


const LEVEL_GEMS := 20.0   # 던전마다 처음 깬 레벨 하나


static func fresh(p, i: int) -> int:   # 이 던전에서 아직 깨지 않은 레벨 수. 늦게 열리는 던전은 열린 레벨부터 셈
	return maxi(max_level(p) - maxi(int(p.dg_lv[i]), OPEN[i] / 100), 0)


static func daily(p) -> int:   # 프리미엄 월정액은 던전마다 하루 1회 더
	return DAILY + int(Packages.subbed(p, "monthly_premium")) + int(p.vip_sum("dungeon"))


static func left(p, i: int) -> int:
	return daily(p) - (int(p.dg_runs[i]) if p.dg_runs.size() > i else 0)


static func can_run(p, i: int) -> bool:
	return max_level(p) >= 1 and p.max_g >= OPEN[i] and left(p, i) > 0


# 광고 추가 소탕 대상 — 오늘 횟수를 다 쓴, 열려 있는 던전 (s 우선, 없으면 앞에서부터). 없으면 -1
static func ad_target(p, s: int) -> int:
	var order: Array = [s] + range(NAMES.size())
	for i in order:
		if i >= 0 and i < NAMES.size() and left(p, i) <= 0 and max_level(p) >= 1 and p.max_g >= OPEN[i]:
			return i
	return -1


static func hot(p, after := 0) -> int:   # 오늘 보상이 두 배인 던전. 열린 던전이 하루씩 돌아감. 스탯 던전은 전투력이 끝없이 곱해져서, 골드 던전은 3월드부터 골드가 남아서 뺌
	var open: Array = range(OPEN.size()).filter(func(i): return i != 2 and (i != 0 or p.max_g < OPEN[3]) and p.max_g >= OPEN[i])
	return open[(p.day + after) % open.size()]


static func hot_x(p, i: int) -> float:
	return 2.0 if i == hot(p) else 1.0


static func bonus(p) -> float:   # 특성의 던전 보상
	return 1.0 + p.step_bonus(1)


static func _up(x: float) -> float:
	return ceilf(x - 1e-6)


static func run(p, i: int) -> bool:
	if not can_run(p, i):
		return false
	var lv := max_level(p)
	while p.dg_runs.size() <= i:
		p.dg_runs.append(0)
	p.dg_runs[i] = int(p.dg_runs[i]) + 1
	Daily.add(p, "dungeon")
	if not p.batch_cheat:   # 새 레벨은 첫 판에 깨며 오름
		p.gems += fresh(p, i) * LEVEL_GEMS
	p.dg_lv[i] = maxi(int(p.dg_lv[i]), lv)
	var y := lv * bonus(p)
	var h := hot_x(p, i)
	match i:
		0:
			p.gold += gold_reward(p) * h
		1:
			for s in PlayerGame.SYS:
				p.frag[s] = float(p.frag[s]) + frag_run(p) * h
				Options.add_mat(p, s, _up(y * 0.2) * h)
			p.runes += h * _up(y * 0.1) * Codex.eff(p, 26)
		3:   # 펫 둥지 — 펫 조각 + 펫 먹이
			p.frag[3] = float(p.frag[3]) + 4.0 * frag_run(p) * h
			Options.add_mat(p, 3, _up(y * 0.6) * h)
		4:   # 유물 지하묘지 — 유물 조각 + 유물 재료 + 룬
			p.frag[4] = float(p.frag[4]) + 4.0 * frag_run(p) * h
			Options.add_mat(p, 4, _up(y * 0.4) * h)
			p.runes += h * _up(y * 0.1) * Codex.eff(p, 26)
		5:   # 영웅 수련장: 등급마다 영웅 한 명의 조각
			for s in hero_shards(p):
				Companions._add(p, s[0], 0, s[1] * int(h))
			p._cp = -1.0
		6:
			p.runes += h * _up(y * RUNE_X) * Codex.eff(p, 26)
		_:
			p.dg_stat = int(p.dg_stat) + 1
			p._cp = -1.0
	return true


# 영웅 수련장 1회에 나오는 조각 (N → EX). 무과금의 SSR 조각은 소환에서 하루 1개쯤이라 처음에는 하루 3개만
const HERO_SHARDS := {4: [0, 0, 3, 1, 0, 0], 7: [0, 0, 5, 3, 1, 0], 9: [0, 0, 10, 5, 3, 2]}   # 월드부터


static func hero_shards(p) -> Array:   # [[영웅, 조각]] 등급마다 찜한 영웅, 없으면 가장 센 영웅. 가진 영웅만
	var out: Array = []
	var row: Array = HERO_SHARDS[4]
	for w in HERO_SHARDS:
		if Formulas.world_of(p.max_g) >= w:
			row = HERO_SHARDS[w]
	for r in range(row.size() - 1, Companions.WISH_MIN - 1, -1):
		if row[r] == 0:
			continue
		var id := Companions.wished(p, r)
		if id == "" or not Companions.owned(p, id):
			id = ""
			for c in Companions.all:
				if c["rarity"] == r and Companions.owned(p, c["id"]) and (id == "" or HeroParty.power(p, c["id"]) > HeroParty.power(p, id)):
					id = c["id"]
		if id != "":
			out.append([id, roundi(row[r] * bonus(p))])
	return out


const RUNE_X := 0.5   # 룬 제단 1회 = 레벨 x 0.5 (강화 던전의 5배)
const GOLD_STAGES := 1200.0   # 골드 던전 1회 = 소탕 레벨 스테이지 1200번치 (약 30분 사냥)


static func gold_reward(p) -> float:
	return maxf(Training.income(max_level(p) * 100) * GOLD_STAGES * p.gold_mult(true), p.gold_per_min() * 30.0) * Codex.eff(p, 20) * minf(1.0, p.best / 1000.0) * bonus(p)


static func reward_text(p, i: int) -> String:   # 카드에 보여 줄 1회 보상
	var lv := max_level(p)
	match i:
		0: return "골드 %s" % NumFmt.korean(gold_reward(p))
		1: return "조각 각 %s · 희귀 재화 각 %s · 룬 %s" % [NumFmt.korean(frag_run(p)), NumFmt.korean(_up(lv * 0.2)), NumFmt.korean(_up(lv * 0.1) * Codex.eff(p, 26))]
		2: return "영구 전투력 +1%% (누적 +%d%%)" % roundi((cp_mult(p) - 1.0) * 100.0)
		3: return "펫 조각 %s · 펫 먹이 %s" % [NumFmt.korean(4.0 * frag_run(p)), NumFmt.korean(_up(lv * 0.6))]
		4: return "유물 조각 %s · 보석 %s · 룬 %s" % [NumFmt.korean(4.0 * frag_run(p)), NumFmt.korean(_up(lv * 0.4)), NumFmt.korean(_up(lv * 0.1) * Codex.eff(p, 26))]
	return ""


static func frag_run(p) -> float:   # 강화 던전 한 번에 나오는 조각 한 종류의 양
	return max_level(p) * bonus(p) * Options.frag_gain(p) * Codex.eff(p, 14) * Enhance.run_x(p, 1, max_level(p))


static func mat_run(p) -> float:   # 강화 던전 한 번에 나오는 재료 한 종류의 양
	return _up(max_level(p) * bonus(p) * 0.2) * Options.mat_gain(p)


static func rewards(p, i: int) -> Array:   # 1회 보상 [[그림들], 양 또는 글]. 오늘의 두 배(hot_x)는 넣지 않음: 상점·패스가 양의 기준으로 씀
	var lv := max_level(p) * bonus(p)
	var mg := Options.mat_gain(p)
	match i:
		0: return [[["cur_gold"], gold_reward(p)]]
		1: return [[["frag"], frag_run(p)], [["rune"], _up(lv * 0.1) * Codex.eff(p, 26)], [["mat_0", "mat_2", "mat_3", "mat_4"], _up(lv * 0.2) * mg]]
		2: return [[["stat_0"], "+1%"]]
		3: return [[["sys_3"], 4.0 * frag_run(p)], [["mat_3"], _up(lv * 0.6) * mg]]
		5: return hero_shards(p).map(func(h): return [[Companions.face(p, h[0]).get_file().get_basename()], float(h[1])])
		6: return [[["rune"], _up(lv * RUNE_X) * Codex.eff(p, 26)]]
	return [[["sys_4"], 4.0 * frag_run(p)], [["mat_4"], _up(lv * 0.4) * mg], [["rune"], _up(lv * 0.1) * Codex.eff(p, 26)]]


static func cp_mult(p) -> float:
	return pow(STAT_MULT, int(p.dg_stat))


# 하루 종료/일괄 처리: 남은 횟수를 모두 소탕
static func sweep_all(p) -> int:
	var n := 0
	for i in range(NAMES.size()):
		while run(p, i):
			n += 1
	return n
