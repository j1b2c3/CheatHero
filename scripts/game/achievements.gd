# Added: 업적과 반복 마일스톤 (13 문서 5장, data/achievements.csv · achievement_milestones.csv 중 지금 구현된 기능으로 판정 가능한 것만).
# 업적은 칭호 + 다이아 100, 전투력 효과 없음. 리그·VIP·이벤트 영웅·시즌 같은 미구현 기능의 업적은 해당 기능과 함께 추가.
class_name Achievements
extends RefCounted

# Removed: const REWARD := 100.0
const REWARD := 100.0   # 기본. 어려운 업적은 아래
# Added: C-211 — "마왕 처치"도 "승급 10단"도 똑같이 100이던 것 → 어려울수록 크게
const GEMS := {"stage_1": 200.0, "stage_2": 500.0, "stage_3": 2000.0, "stage_4": 10000.0,
	"world_3": 200.0, "world_4": 300.0, "world_5": 500.0, "world_6": 1000.0, "world_7": 1500.0, "world_8": 2000.0, "world_9": 3000.0, "world_10": 5000.0,
	"tier_30": 200.0, "tier_50": 500.0, "tier_70": 1000.0, "tier_99": 3000.0, "tier_100": 5000.0, "prestige_10": 300.0, "prestige_30": 1000.0,
	# Removed: "pull_1억": 3000.0, "pull_10억": 5000.0, "fast_ending": 10000.0   # C-484
	"tier_80": 1500.0, "tier_90": 2000.0, "prestige_50": 2000.0, "prestige_70": 3000.0, "pull_10만": 500.0, "pull_300만": 3000.0,   # Added: C-484
	"raid_50": 1500.0, "raid_80": 2000.0, "raid_110": 3000.0, "tower_500": 1500.0, "tower_1000": 2000.0, "tower_1200": 3000.0,
	"attend_30": 300.0, "attend_100": 1000.0, "attend_365": 3000.0, "attend_700": 5000.0,
	"pull_100만": 1000.0, "event_1000": 1000.0, "raid_20": 1000.0, "tower_200": 1000.0, "vip15": 3000.0,
	"ending": 10000.0}


# Added: C-506 — 600일차에 남은 업적이 네 칸뿐이던 것 → 흔한 네 갈래를 더함. 갈래 → [이름, 단계마다 [목표, 다이아]]
const MORE := {
	"hero": ["용사 Lv.%d", [[30, 100.0], [100, 200.0], [300, 300.0], [500, 500.0], [700, 1000.0], [850, 2000.0], [1000, 3000.0]]],
	"comp": ["동료 %d명", [[10, 100.0], [15, 100.0], [20, 200.0], [25, 300.0], [30, 500.0], [35, 1000.0], [40, 2000.0]]],
	"dun": ["스탯 던전 %d회", [[10, 100.0], [50, 100.0], [150, 200.0], [500, 300.0], [1000, 500.0], [2000, 1000.0], [3000, 2000.0], [4000, 3000.0]]],
	"quest": ["퀘스트 %d개", [[10, 100.0], [50, 100.0], [100, 200.0], [300, 300.0], [600, 500.0], [1000, 1000.0], [1500, 2000.0]]],
}


static func more_now(p, fam: String) -> int:   # Added: C-506
	match fam:
		"hero": return p.hero_level()[0]
		"comp": return Companions.discovered(p)
		"dun": return int(p.dg_stat)
	return int(p.quest_idx)


static func reward(id: String) -> float:
	var fam := id.get_slice("_", 0)   # Added: C-506
	if MORE.has(fam):
		return MORE[fam][1].filter(func(q): return str(q[0]) == id.get_slice("_", 1))[0][1]
	return GEMS.get(id, REWARD)



const EVENT_N := 300.0   # Added: C-187
# Removed: const FAST_SEC := 40.0 * 3600.0   # Added: C-187   # C-484 — 엔딩이 약 2년(365시간)이라 깰 수 없음


static func list(p) -> Array:   # [[id, 이름, 달성 여부], ...]
	var L: Array = []
	var stages := [[1000, "스테이지 1-1000 돌파", "stage_0"], [5000, "스테이지 1-5000 돌파", "stage_1"], [10000, "스테이지 2-5000 돌파", "stage_2"],
		# Removed: [25000, "스테이지 5-5000 돌파", "stage_3"], [50000, "스테이지 10-5000 돌파", "stage_4"]]
		[25000, "스테이지 5-5000 돌파", "stage_3"], [Formulas.TOTAL, "마왕 처치", "stage_4"]]   # Modified: C-258 — "10-5000 돌파"와 "마왕 처치"가 같은 순간에 이뤄지던 것 → 하나로
	for s in stages:
		L.append([s[2], s[1], p.best >= s[0]])
	for w in range(2, 11):
		# Removed: L.append(["world_%d" % w, "%d월드 진입" % w, p.max_g > (w - 1) * Formulas.STAGES])
		L.append(["world_%d" % w, "%s 진입" % WorldData.world_name(w), p.max_g > (w - 1) * Formulas.STAGES])   # Modified: C-267 — "5월드" → "심해 왕국"
	for t in [10, 30, 50, 70, 80, 90, 99, 100]:   # Modified: C-484 — 80 · 90 (120일차부터 엔딩까지 깰 업적이 한둘뿐이던 것)
		L.append(["tier_%d" % t, "승급 %d단" % t, p.tier >= t])
	for n in [1, 10, 30, 50, 70]:   # Modified: C-484
		L.append(["prestige_%d" % n, "환생 %d회" % n, p.loops >= n])
	for pl in [[1e4, "1만"], [1e5, "10만"], [1e6, "100만"], [3e6, "300만"]]:   # Modified: C-484 — 1억 · 10억은 엔딩까지 소환해도 400만 회라 깰 수 없음
		L.append(["pull_" + pl[1], "누적 소환 %s회" % pl[1], p.total_pulls >= pl[0]])
	# Removed: var cheated: bool = p.first_cheat_sec >= 0.0
	# Removed: L.append(["normal_hero", "평범한 용사: 첫 벽 도달", not cheated and p.blocked and p.best >= 300])   # Modified: 치트 문구 삭제
	# Removed: 이름이 "첫 벽 도달"   (C-217 — "벽"은 개발할 때 쓰던 말)
	L.append(["normal_hero", "보스에게 첫 패배", (p.blocked or p.farming) and p.best >= 300])   # Modified: C-187 — 한 번 놓치면 영영 못 얻는 조건을 뺌
	# Removed: L.append(["ending", "마왕 처치", p.ended])
	# L.append(["no_cheat_end", "치트 없이 엔딩", ...])   # Removed: 치트는 게임 밖 요소
	# Removed: L.append(["fast_ending", "최단 엔딩 (4시간 미만)", p.ended and p.play_sec < 4.0 * 3600.0])
	# Removed: if p.ach_done.has("fast_ending") or p.play_sec < FAST_SEC:   # Modified: C-187 — 4시간은 불가능(패키지 구매자도 약 32시간), 놓치면 목록에서 뺌   # C-484
	# Removed: 	L.append(["fast_ending", "40시간 안에 엔딩", p.ended and p.play_sec < FAST_SEC])
	# Removed: L.append(["event_1000", "돌발 이벤트 1,000회 처리", p.ev_done >= 1000])
	# Removed: L.append(["event_1000", "돌발 이벤트 %d회 처리" % int(EVENT_N), p.ev_done >= EVENT_N])   # C-257 글 줄임
	L.append(["event_1000", "돌발 이벤트 %d회" % int(EVENT_N), p.ev_done >= EVENT_N])   # Modified: C-187 — 1,000 → 300 (약 2분에 하나라 엔딩까지 하나도 안 놓쳐야 1,000)
	for n in [20, 50, 80, 110]:   # Modified: C-484 — 20단계 · 200층에서 끝나던 것
		L.append(["raid_%d" % n, "레이드 %d단계" % n, p.raid_best.max() >= n])
	for n in [200, 500, 1000, 1200]:
		L.append(["tower_%d" % n, "무한의 탑 %d층" % n, p.tower_floor >= n])
	# C-211 — 길·시련 없앰
	# Removed: L.append(["trial_all", "시련 4종 모두 완료", p.trials_done.size() >= 4])
	L.append(["vip15", "VIP 15", p.vip_level() >= 15])
	for n in [7, 30, 100, 365, 700]:   # Modified: C-484 — 7일에서 끝나던 것
		L.append(["attend_%d" % n, "출석 %d일" % n, p.attend_count >= n])
	for fam in MORE:   # Added: C-506
		var now := more_now(p, fam)
		for q in MORE[fam][1]:
			L.append(["%s_%d" % [fam, q[0]], MORE[fam][0] % q[0], now >= q[0]])
	return L


# Added: C-533 — 칭호 (장르 공통): 업적을 달성하면 얻고, 가진 칭호의 전투력이 모두 더해짐. 업적 → [이름, 전투력, 등급 색]
const TITLES := {
	"stage_0": ["견습 용사", 0.005, 1], "prestige_1": ["돌아온 용사", 0.005, 1], "attend_7": ["성실한 용사", 0.005, 1], "comp_15": ["용병대장", 0.005, 1],
	"stage_1": ["초원의 수호자", 0.01, 2], "tier_30": ["기사단장", 0.01, 2], "pull_10만": ["소환사", 0.01, 2], "raid_50": ["토벌대장", 0.01, 2],
	"tower_500": ["탑의 도전자", 0.01, 2], "attend_100": ["노련한 모험가", 0.01, 2],
	"stage_3": ["대륙의 영웅", 0.015, 3], "comp_30": ["군단장", 0.015, 3], "tier_70": ["왕의 검", 0.015, 3], "pull_100만": ["대소환사", 0.015, 3], "raid_80": ["거수 사냥꾼", 0.015, 3],
	"world_10": ["마왕의 숙적", 0.02, 4], "tier_100": ["영웅왕", 0.02, 4], "raid_110": ["재앙을 벤 자", 0.02, 4], "tower_1200": ["탑의 지배자", 0.02, 4],
	"vip15": ["황금의 주인", 0.02, 4], "attend_365": ["전설의 용사", 0.02, 4],
	"stage_4": ["마왕을 쓰러뜨린 자", 0.03, 5],
}


static func title_mult(p) -> float:   # Added: C-533
	var m := 1.0
	if not p.batch_cheat:   # 시뮬레이션 기준선 유지
		for id in TITLES:
			if p.ach_done.has(id):
				m += TITLES[id][1]
	return m


static func title(p) -> String:   # Added: C-533 — 단 칭호의 업적 이름. 고르지 않았으면 가진 것 가운데 가장 높은 것, "-" 면 숨김
	if p.title == "-" or p.ach_done.has(p.title):
		return "" if p.title == "-" else p.title
	var best := ""
	for id in TITLES:   # 낮은 것부터 적혀 있음
		if p.ach_done.has(id):
			best = id
	return best


static func got(p) -> int:   # Added: C-258 — 달성 수 (옛 저장에 남은, 지금은 없는 업적은 빼고)
	return list(p).filter(func(a): return p.ach_done.has(a[0])).size()


# 반복 마일스톤: [이름, 단위당 다이아, 현재 단위 수]
static func milestones(p) -> Array:
	return [
		["출석 1일마다", 30.0, float(p.attend_count)],
		["최고 기록 100스테이지마다", 20.0, floor(p.best / 100.0)],
		["승급 1단마다", 250.0, float(p.tier)],
		["누적 소환 1,000회마다", 100.0, floor(p.total_pulls / 1000.0)],
	]


# 새로 달성한 업적·마일스톤의 다이아를 지급하고 새 업적 이름 목록을 돌려준다
static func check(p) -> Array:
	var fresh: Array = []
	for a in list(p):
		if a[2] and not p.ach_done.has(a[0]):
			p.ach_done[a[0]] = true
			# Removed: p.gems += REWARD
			p.gems += reward(a[0])   # Modified: C-211
			if TITLES.has(a[0]) and not p.batch_cheat:   # Added: C-533
				p._cp = -1.0
			fresh.append(a[1])
	for m in milestones(p):
		var paid := float(p.ms_paid.get(m[0], 0.0))
		if m[2] > paid:
			p.gems += (m[2] - paid) * m[1]
			p.ms_paid[m[0]] = m[2]
	return fresh


# Added: 루프 40회차 — 숫자로 잴 수 있는 업적의 지금 진행 (장르 업적 목록은 진행도를 함께 보여 줌). 없으면 ""
static func progress(p, id: String) -> String:
	if MORE.has(id.get_slice("_", 0)):   # Added: C-506
		return "지금 %d" % more_now(p, id.get_slice("_", 0))
	if id.begins_with("stage_") or id.begins_with("world_"):
		return "지금 " + Formulas.label(maxi(p.best, 1))
	if id.begins_with("tier_"):
		return "지금 %d단" % p.tier
	if id.begins_with("prestige_"):
		return "지금 %d회" % p.loops
	if id.begins_with("pull_"):
		return "지금 " + NumFmt.korean(p.total_pulls)
	if id == "event_1000":
		return "지금 %d" % p.ev_done
	if id == "normal_hero":   # Added: C-394 — 이 칸만 진행 막대가 비어 있던 것
		return "지금 0회"
	if id.begins_with("raid_"):   # Added: C-29
		return "지금 %d단계" % p.raid_best.max()
	# C-211 — 길·시련 없앰
	# Removed: if id == "trial_all":
	# Removed: 	return "지금 %d/4" % p.trials_done.size()
	if id == "vip15":
		return "지금 VIP %d" % p.vip_level()
	if id.begins_with("tower_"):
		return "지금 %d층" % p.tower_floor
	if id.begins_with("attend_"):
		return "지금 %d일" % p.attend_count
	# Removed: if id == "fast_ending":   # Added: C-380 — 몇 시간이 남았는지 알 수 없던 것 (다 지나면 목록에서 빠짐)
	# Removed: 	return "지금 %d시간 남음" % ceili((FAST_SEC - p.play_sec) / 3600.0)
	return ""


# Added: C-29 — 업적 진행 막대 (0~1, 잴 수 없으면 -1)
static func ratio(p, id: String) -> float:
	var n := float(id.get_slice("_", 1))
	if MORE.has(id.get_slice("_", 0)):   # Added: C-506
		return minf(more_now(p, id.get_slice("_", 0)) / n, 1.0)
	match id.get_slice("_", 0):
		"stage": return minf(p.best / [1000.0, 5000.0, 10000.0, 25000.0, 50000.0][int(n)], 1.0)
		"world": return minf(p.max_g / ((n - 1.0) * Formulas.STAGES + 1.0), 1.0)
		"tier": return minf(p.tier / n, 1.0)
		"prestige": return minf(p.loops / n, 1.0)
		"pull": return minf(p.total_pulls / {"1만": 1e4, "10만": 1e5, "100만": 1e6, "300만": 3e6}[id.get_slice("_", 1)], 1.0)
		# Removed: "event": return minf(p.ev_done / 1000.0, 1.0)
		"normal": return 0.0   # Added: C-394
		"event": return minf(p.ev_done / EVENT_N, 1.0)   # Modified: C-187
		"raid": return minf(p.raid_best.max() / n, 1.0)
		"tower": return minf(p.tower_floor / n, 1.0)
		# C-211 — 길·시련 없앰
		# Removed: "trial": return minf(p.trials_done.size() / 4.0, 1.0)
		"vip15": return minf(p.vip_level() / 15.0, 1.0)
		"attend": return minf(p.attend_count / n, 1.0)
	return -1.0
