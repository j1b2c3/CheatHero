# Added: 재화 던전 3종 (방치형 공통: 골드 던전·강화 던전·스탯 던전). 소탕 가능 최고 레벨 = 일반 진행 최고 스테이지 / 100.
# 하루 3회씩 소탕 (게임 날짜가 바뀌면 초기화). 치트 경로는 쓰지 않음(기준선 유지). 수동 소탕 버튼 + 하루 종료 때 자동 소탕.
class_name Dungeons
extends RefCounted

const NAMES := ["골드 던전", "강화 던전", "스탯 던전", "펫 둥지", "유물 지하묘지"]   # Modified: 공백 구간(80~200일)용 던전 2종 추가
const DESC := ["골드 대량 획득", "5종 조각·희귀 재화·룬 획득", "영구 전투력 +1%씩 ", "펫 조각·펫 먹이 대량 획득", "유물 조각·유물 재료·룬 대량 획득"]
# Modified: C-442 — 2일차부터 18일차까지 새로 열리는 것이 없어서 앞당김 (12001)
const OPEN := [0, 0, 0, 10001, 16001]   # Added: 개방 전역 스테이지 (4-2001 / 5-1001 부근, 약 100~180일차의 공백 구간)
const DAILY := 3
# Removed: const STAT_CAP := 40
const STAT_MULT := 1.01   # Added: P-11 — 스탯 던전 1회마다 전투력 x1.01, 한도 없음 (전에는 더하기 1%에 40번이면 끝)


static func max_level(p) -> int:
	return maxi(p.best, 0) / 100


static func daily(p) -> int:   # Added: C-431 — 프리미엄 월정액은 던전마다 하루 1회 더
	# Removed: return DAILY + int(Packages.subbed(p, "monthly_premium"))
	return DAILY + int(Packages.subbed(p, "monthly_premium")) + int(p.vip_sum("dungeon"))   # Modified: C-443


static func left(p, i: int) -> int:
	return daily(p) - (int(p.dg_runs[i]) if p.dg_runs.size() > i else 0)   # Modified: 옛 저장(3종) 대응


static func can_run(p, i: int) -> bool:
	return max_level(p) >= 1 and p.max_g >= OPEN[i] and left(p, i) > 0


# Added: 광고 추가 소탕 대상 — 오늘 횟수를 다 쓴, 열려 있는 던전 (s 우선, 없으면 앞에서부터). 없으면 -1
static func ad_target(p, s: int) -> int:
	var order: Array = [s] + range(NAMES.size())
	for i in order:
		if i >= 0 and i < NAMES.size() and left(p, i) <= 0 and max_level(p) >= 1 and p.max_g >= OPEN[i]:
			return i
	return -1


static func _up(x: float) -> float:   # Added: C-178 — 초반 보상이 "룬 0.1"처럼 소수로 나오던 것 → 적어도 1개
	return ceilf(x - 1e-6)


static func run(p, i: int) -> bool:
	if not can_run(p, i):
		return false
	var lv := max_level(p)
	while p.dg_runs.size() <= i:
		p.dg_runs.append(0)
	p.dg_runs[i] = int(p.dg_runs[i]) + 1
	Daily.add(p, "dungeon")   # Added: C-114 — 승급 던전만 세서, "던전 소탕" 미션의 [이동] 으로 와서 소탕해도 안 끝나던 것
	match i:
		0:
			# Removed: p.gold += Training.income(lv * 100) * 4.0 * p.gold_mult()   (스테이지 4번치 = 사냥 몇 초 — 빠른 사냥 2시간과 비교해 의미 없음)
			p.gold += gold_reward(p)   # Modified: 루프 4회차 — 30분 사냥치
		1:
			for s in range(Formulas.SYSTEM_COUNT):
				p.frag[s] = float(p.frag[s]) + frag_run(p)   # Modified: C-455
				# Removed: Options.add_mat(p, s, lv * 0.2)
				Options.add_mat(p, s, _up(lv * 0.2))   # Modified: C-178
			# Removed: p.runes += lv * 0.1
			p.runes += _up(lv * 0.1) * Codex.eff(p, 26)   # Modified: C-178
		3:   # Added: 펫 둥지 — 펫 조각 + 펫 먹이
			p.frag[3] = float(p.frag[3]) + 4.0 * frag_run(p)   # Modified: C-455
			# Removed: Options.add_mat(p, 3, lv * 0.6)
			Options.add_mat(p, 3, _up(lv * 0.6))   # Modified: C-178
		4:   # Added: 유물 지하묘지 — 유물 조각 + 유물 재료 + 룬
			p.frag[4] = float(p.frag[4]) + 4.0 * frag_run(p)   # Modified: C-455
			# Removed: Options.add_mat(p, 4, lv * 0.4)
			Options.add_mat(p, 4, _up(lv * 0.4))   # Modified: C-178
			# Removed: p.runes += lv * 0.1
			p.runes += _up(lv * 0.1) * Codex.eff(p, 26)   # Modified: C-178
		_:
			p.dg_stat = int(p.dg_stat) + 1
			p._cp = -1.0
	return true


const GOLD_STAGES := 1200.0   # Added: 골드 던전 1회 = 소탕 레벨 스테이지 1200번치 (약 30분 사냥)


static func gold_reward(p) -> float:
	# Removed: return Training.income(max_level(p) * 100) * GOLD_STAGES * p.gold_mult()   (빠른 사냥 속도에선 실제 2~3분치뿐)
	return maxf(Training.income(max_level(p) * 100) * GOLD_STAGES * p.gold_mult(), p.gold_per_min() * 30.0) * Codex.eff(p, 20) * minf(1.0, p.best / 1000.0)   # Modified: C-570 — 시작 1분 뒤에 두 시간치를 받아 그 뒤로 분당 한 번도 강화를 못 하던 것 → 1000스테이지까지는 진행한 만큼   # Modified: 루프 42회차 — 지금 사냥 30분치 보장


static func reward_text(p, i: int) -> String:   # Added: 카드에 보여 줄 1회 보상
	var lv := max_level(p)
	match i:
		# Removed: 0: return "1회: 골드 %s" % NumFmt.korean(gold_reward(p))
		0: return "골드 %s" % NumFmt.korean(gold_reward(p))   # Modified: C-24 — 글 줄임
		# Removed: 1: return "1회: 5종 조각 각 %s · 희귀 재화 각 %s · 룬 %s" % [NumFmt.korean(lv * 1.0), NumFmt.korean(lv * 0.2), NumFmt.korean(lv * 0.1)]
		# Removed: 1: return "5종 조각 각 %s · 희귀 재화 각 %s · 룬 %s" % [NumFmt.korean(lv * 1.0), NumFmt.korean(lv * 0.2), NumFmt.korean(lv * 0.1)]   # Modified: C-24 — 글 줄임
		1: return "5종 조각 각 %s · 희귀 재화 각 %s · 룬 %s" % [NumFmt.korean(frag_run(p)), NumFmt.korean(_up(lv * 0.2)), NumFmt.korean(_up(lv * 0.1) * Codex.eff(p, 26))]   # Modified: C-24 — 글 줄임 / C-178
		# Removed: 2: return "1회: 영구 전투력 +0.05%% ..."
		# Removed: 2: return "1회: 영구 전투력 +1%% (누적 +%d%% / %d%%)" % [int(p.dg_stat), STAT_CAP]   # Modified: 루프 31회차
		2: return "영구 전투력 +1%% (누적 +%d%%)" % roundi((cp_mult(p) - 1.0) * 100.0)   # Modified: 루프 31회차   # Modified: C-24 — 글 줄임
		# Removed: 3: return "1회: 펫 조각 %s · 펫 먹이 %s" % [NumFmt.korean(lv * 4.0), NumFmt.korean(lv * 0.6)]
		# Removed: 3: return "펫 조각 %s · 펫 먹이 %s" % [NumFmt.korean(lv * 4.0), NumFmt.korean(lv * 0.6)]   # Modified: C-24 — 글 줄임
		3: return "펫 조각 %s · 펫 먹이 %s" % [NumFmt.korean(4.0 * frag_run(p)), NumFmt.korean(_up(lv * 0.6))]   # Modified: C-24 — 글 줄임 / C-178
		# Removed: 4: return "1회: 유물 조각 %s · 보석 %s · 룬 %s" % [NumFmt.korean(lv * 4.0), NumFmt.korean(lv * 0.4), NumFmt.korean(lv * 0.1)]
		# Removed: 4: return "유물 조각 %s · 보석 %s · 룬 %s" % [NumFmt.korean(lv * 4.0), NumFmt.korean(lv * 0.4), NumFmt.korean(lv * 0.1)]   # Modified: C-24 — 글 줄임
		4: return "유물 조각 %s · 보석 %s · 룬 %s" % [NumFmt.korean(4.0 * frag_run(p)), NumFmt.korean(_up(lv * 0.4)), NumFmt.korean(_up(lv * 0.1) * Codex.eff(p, 26))]   # Modified: C-24 — 글 줄임 / C-178
	return ""


static func frag_run(p) -> float:   # Added: C-474 — 강화 던전 한 번에 나오는 조각 한 종류의 양
	return max_level(p) * Codex.eff(p, 14) * Enhance.run_x(p, 1, max_level(p))


static func mat_run(p) -> float:   # Added: C-440 — 강화 던전 한 번에 나오는 재료 한 종류의 양 (상점·미션·선물의 재료가 첫날 양 그대로라 뒤로 갈수록 쓸모없던 것의 기준)
	return _up(max_level(p) * 0.2) * Options.mat_gain(p)


static func rewards(p, i: int) -> Array:   # Added: C-27 — 카드에 그림으로 보여 줄 1회 보상 [[그림들], 양 또는 글]
	var lv := float(max_level(p))
	var mg := Options.mat_gain(p)
	match i:
		0: return [[["cur_gold"], gold_reward(p)]]
		# Removed: 1: return [[["frag"], lv], [["rune"], lv * 0.1], [["mat_0", "mat_1", "mat_2", "mat_3", "mat_4"], lv * 0.2 * mg]]
		1: return [[["frag"], frag_run(p)], [["rune"], _up(lv * 0.1) * Codex.eff(p, 26)], [["mat_0", "mat_1", "mat_2", "mat_3", "mat_4"], _up(lv * 0.2) * mg]]   # Modified: C-178
		2: return [[["stat_0"], "+1%"]]
		# Removed: 3: return [[["sys_3"], lv * 4.0], [["mat_3"], lv * 0.6 * mg]]
		3: return [[["sys_3"], 4.0 * frag_run(p)], [["mat_3"], _up(lv * 0.6) * mg]]   # Modified: C-178
	# Removed: return [[["sys_4"], lv * 4.0], [["mat_4"], lv * 0.4 * mg], [["rune"], lv * 0.1]]
	return [[["sys_4"], 4.0 * frag_run(p)], [["mat_4"], _up(lv * 0.4) * mg], [["rune"], _up(lv * 0.1) * Codex.eff(p, 26)]]   # Modified: C-178


static func cp_mult(p) -> float:
	# Removed: return 1.0 + 0.0005 * int(p.dg_stat)   (최대 +2% — 체감 없음)
	# Removed: return 1.0 + 0.01 * int(p.dg_stat)
	return pow(STAT_MULT, int(p.dg_stat))   # Modified: P-11 / Modified: 루프 31회차 — 1회 +1%, 최대 +40% (장르 스탯 던전처럼 체감되게)


# 하루 종료/일괄 처리: 남은 횟수를 모두 소탕
static func sweep_all(p) -> int:
	var n := 0
	for i in range(NAMES.size()):   # Modified: 3 → 전체 던전
		while run(p, i):
			n += 1
	return n
