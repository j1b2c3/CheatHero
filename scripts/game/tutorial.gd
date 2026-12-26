# Added: 튜토리얼 가이드 한 줄 (17 문서 6장 단계 3·5·7·9·10 근사). 상태만 보고 다음 할 일을 알려 주는 무상태 함수. 한계(차기): 오프닝·봉인 테이프·손가락 안내·가이드 퀘스트 바는 없음
class_name Tutorial
extends RefCounted


static func next_step(p) -> String:
	if p.ended:
		return ""
	if p.total_pulls < 10.0:
		# Removed: return "다음: [장비] 또는 [소환] 메뉴에서 장비를 10연 소환해 보세요."
		return "장비 10회 소환"   # Modified: C-24 — 글 줄임
	if int(p.stats[0]) + int(p.stats[1]) + int(p.stats[2]) + int(p.stats[3]) == 0:
		# Removed: return "다음: 골드 능력치를 올려 보세요."
		return "능력치 강화"   # Modified: C-24 — 글 줄임
	if PlayerGame.TRAIT_ORDER.any(func(id): return p.can_buy_trait(id)):   # Added: C-31 — 첫 환생에서 받은 점수를 어디에 쓰는지
		return "특성 배우기"
	if p.blocked and p.can_promote():
		# Removed: return "다음: 승급 시험을 볼 수 있어요. 승급으로 전투력을 올리세요."
		return "승급 시험 도전"   # Modified: C-24 — 글 줄임
	if p.blocked and p.can_prestige():
		# Removed: return "다음: 기록을 넘겼어요. 환생하면 증표로 더 강해집니다."
		return "환생 가능"   # Modified: C-24 — 글 줄임
	if p.blocked and p.stones < p.stone_need():
		# Removed: return "다음: 승급석이 모자라면 [모험]의 승급 던전이나 [성장]의 승급석 패키지로 채울 수 있어요."   # Modified: 치트 메뉴 안내 삭제
		return "승급석 모으기"   # Modified: 치트 메뉴 안내 삭제   # Modified: C-24 — 글 줄임
	return next_unlock(p)   # Modified: 할 일이 없을 땐 다음 해금 콘텐츠를 알려 줌


# Added: 다음 해금 콘텐츠 안내 (진행 공백 구간의 동기). 한 번도 못 가 본 가장 가까운 해금만 보여 줌
# Removed: const UNLOCKS := [[300, "리그 입장"], [1000, "레이드 1"], [2000, "원정대 1팀"], [3000, "무한의 탑 1구간"], [5001, "채굴"], [7500, "무한의 탑 2구간"],
# Removed: [10001, "원정대 2팀"], [12001, "펫 둥지(던전)"], [16001, "유물 지하묘지(던전)"], [20001, "레이드 2"], [25001, "원정대 펫 팀"], [30001, "무한의 탑 3구간"], [35001, "원정대 3팀"], [37501, "레이드 3"]]
const UNLOCKS := [[1000, "레이드 1"], [2000, "원정대 1팀"], [3000, "무한의 탑"],
	# Modified: C-442 — 2일차부터 18일차까지 새로 열리는 것이 없어서 앞당김 (10001, 12001)
	[5001, "원정대 2팀"], [10001, "펫 둥지(던전)"], [16001, "유물 지하묘지(던전)"], [20001, "레이드 2"], [25001, "원정대 펫 팀"], [35001, "원정대 3팀"], [37501, "레이드 3"]]   # Modified: 평가 점검 — 레이드 3 45001 → 37501


# Added: 가이드 퀘스트 (한국형 키우기 공통: 전투 화면 아래 퀘스트 1줄 + 보상 받기). 끝없이 이어짐   # Modified: C-20
const QUEST_GEMS := 100.0   # 보상: 다이아 100 (소환 1회분, 경제 영향 미미)


# Modified: 비판 평가 C-20 — 두 가지(최고 스테이지 1.35배씩·누적 소환 1.8배씩)만 번갈아 나와서 첫 1분에 8개가 끝난 뒤 며칠씩 멈췄음
#   → 다섯 가지를 돌아가며, 퀘스트를 받은 때부터 센다. [집계 키, 글, 처음 횟수, 한 바퀴마다 느는 횟수, 상한, 바로 갈 메뉴]
const QUESTS := [
	["upg", "골드 강화 %s회", 10, 0, 10, "성장"],   # Modified: P-18 — 10, 2, 30 (막힌 자리에서는 골드가 모자라 30분도 걸리던 것)   # Modified: C-65 — 돌파와 자리 바꿈 (강화·소환 없이는 1-50 에서 막혀 첫 퀘스트를 못 끝냄)
	["pulls", "소환 %s회", 10, 0, 10, "소환"],
	["stage", "%s 돌파", 0, 0, 0, "성장"],   # 받은 때 최고 기록의 바로 다음 보스까지
	# Removed: ["kill", "몬스터 %s마리 처치", 100, 20, 500, "성장"],
	# Removed: ["kill", "몬스터 %s마리 처치", 40, 30, 500, "성장"],
	# Removed: ["kill", "몬스터 %s마리 처치", 15, 30, 500, "성장"],
	["kill", "몬스터 %s마리 처치", 15, 10, 300, "성장"],   # Modified: C-445 — 네 바퀴째에 벌써 2분 반씩 구경만 하던 것   # Modified: C-406 — 40, 30 (첫 10분 가운데 4분 넘게 구경만 하던 것)
	# Removed: ["grow", "장비·스킬·동료 강화 %s회", 3, 1, 5, "동료"],
	["grow", "장비·스킬·동료 강화 %s회", 3, 0, 3, "동료"],   # Modified: C-31 — 5회까지 늘면 환생 직후(수입은 줄고 비용은 최고 기록 기준) 한 시간 넘게 막힘
]
# Removed: C-20
# static func quest(p) -> Array:   # [설명, 현재, 목표]
# 	var k: int = p.quest_idx
# 	if k % 2 == 0:
# 		var t := mini(Formulas.TOTAL, int(round(100.0 * pow(1.35, k / 2))))
# 		return ["%s 돌파" % Formulas.label(t), mini(p.best, t), t]
# 	var n := int(round(10.0 * pow(1.8, k / 2)))
# 	return ["소환 누적 %s회" % NumFmt.korean(n), int(minf(p.total_pulls, n)), n]


# Added: C-114 — 둘째 바퀴의 "소환 10회"(다이아 1000)에서 첫날 10분~1시간 내내 멈춰 있었음 → 홀수 바퀴는 던전 소탕, 짝수 바퀴는 소환 5회
static func quest_def(p) -> Array:
	var lap: int = p.quest_idx / QUESTS.size()
	if p.quest_idx % QUESTS.size() == 1 and lap > 0:
		# Removed: return ["dungeon", "던전 소탕 %s회", 1, 0, 1, "던전"] if lap % 2 == 1 else ["pulls", "소환 %s회", 5, 0, 5, "소환"]
		return ["dungeon", "던전 소탕 %s회", 1, 0, 1, "던전"] if lap % 2 == 1 and p.best >= 100 else ["pulls", "소환 %s회", 5, 0, 5, "소환"]   # Modified: C-164 — 던전이 열리기 전에는 소환
	if p.quest_idx % QUESTS.size() == 4 and lap > 0:   # 재료가 모자라 첫날 30분 넘게 1/3 에 머물던 것
		return ["grow", "장비·스킬·동료 강화 %s회", 1, 0, 1, "동료"]
	return QUESTS[p.quest_idx % QUESTS.size()]


static func quest(p) -> Array:   # [설명, 현재, 목표]
	var q: Array = quest_def(p)   # Modified: C-114
	var lap: int = p.quest_idx / QUESTS.size()
	if q[0] == "stage":   # quest_got = 받은 때의 최고 기록
		# Removed: var t := mini(Formulas.TOTAL, maxi(100, (int(p.quest_got) / 50 + 1) * 50))
		var t := (int(p.quest_got) / 50 + 1) * 50   # Modified: P-24 — 엔딩 뒤에도 다음 보스   # Modified: C-164 — 최소 1-100 → 바로 다음 보스 (첫날 24초에 받아 4분 넘게 멈춰 있던 것)
		# Removed: return [q[1] % Formulas.label(t), mini(p.best, t), t]
		return [q[1] % Formulas.label(t), t if p.best >= t else clampi(p.g - 1, 0, t), t]   # Modified: C-407 — 환생 뒤 처음부터 오르는 동안에도 1649 / 1650 으로 멈춰 보이던 것
	var n := mini(int(q[4]), int(q[2]) + int(q[3]) * lap)
	var cur := maxi(int(p.quest_got), int(p.total_pulls)) if p.quest_idx == 1 else int(p.quest_got)   # 첫 소환 퀘스트는 미리 한 소환도 인정 (다이아를 다 쓴 새 플레이어가 막히지 않게)
	# Removed: if q[0] == "dungeon":   # Added: C-114 — 오늘 이미 다 소탕했으면 내일까지 못 끝내므로 오늘 한 것도 셈   # P-18
	# Removed: if q[0] in ["upg", "pulls", "dungeon"]:
	if q[0] in ["upg", "pulls", "dungeon", "grow"]:   # Modified: C-445 — 재료를 다 쓴 뒤 "강화 1회"를 받으면 새 재료가 생길 때까지 갇히던 것   # Modified: P-18 — 골드 강화와 소환도 오늘 한 것을 셈 (골드·다이아를 다 쓴 뒤에 받으면 기다려야 하던 것)
		cur = maxi(cur, Daily.count(p, q[0]))
	return [q[1] % NumFmt.korean(n), mini(cur, n), n]


static func grow_at(p) -> Array:   # Added: C-407 — 지금 강화할 수 있는 곳 [시스템, 안쪽 탭 (0 첫 탭, 1 강화)], 없으면 빈 배열
	if Badges.comp_up(p):
		return [Companions.SYS, 0]
	for s in [0, 1]:
		if Codex.list(s).any(func(it): return Codex.can_up(p, it["id"])):
			return [s, 0]
	for s in [Companions.SYS, 0, 1]:
		if p.best >= 100 and Enhance.any(p, s):
			return [s, 1]
	return []


static func quest_page(p) -> String:   # 아직 못 끝낸 퀘스트의 [바로 가기]
	if quest_def(p)[0] == "grow" and Companions.discovered(p) > 0:   # Added: C-407 — 강화할 것이 없는 동료 화면으로 보내 20분씩 0/1 이던 것 → 할 수 있는 화면, 없으면 재료를 얻는 소환
		var at := grow_at(p)
		return "소환" if at.is_empty() else str(p.SYSTEM_NAMES[at[0]])
	return quest_def(p)[5]   # Modified: C-114


static func count(p, key: String, n: int = 1) -> void:   # 지금 퀘스트와 같은 일이면 센다 (Daily.add 와 강화·반복 사냥에서 부름)
	if key == "grow":   # Added: C-445 — 강화는 Daily.add 를 거치지 않아 여기서 오늘 몫을 셈
		p.daily["grow"] = Daily.count(p, "grow") + n
	if key != "stage" and quest_def(p)[0] == key:   # Modified: C-114
		p.quest_got += n


static func quest_ready(p) -> bool:
	var q := quest(p)
	return q[1] >= q[2]


const QUEST_LAP := 10          # Added: C-439 — 열 번째마다 큰 보상 (100개를 똑같이 100씩 받아 끝내는 맛이 없던 것)
const QUEST_LAP_GEMS := 1000.0


static func quest_gems(p) -> float:   # 지금 퀘스트의 보상
	return QUEST_LAP_GEMS if (p.quest_idx + 1) % QUEST_LAP == 0 else QUEST_GEMS


static func claim_quest(p) -> bool:
	if not quest_ready(p):
		return false
	p.gems += quest_gems(p)   # Modified: C-439 — 번호를 올리기 전에
	p.quest_idx += 1
	p.quest_got = p.best if QUESTS[p.quest_idx % QUESTS.size()][0] == "stage" else 0   # Added: C-20
	# Removed: p.gems += QUEST_GEMS   # C-439
	return true


static func skip_stuck(p) -> void:   # Added: C-557 — 벽에 막히면 "돌파" 퀘스트 하나에 8일 넘게 묶이던 것 → 날이 바뀌면 다음 퀘스트로 (보상 없음, 열 번째 큰 보상 자리는 돌파가 아님)
	if quest_def(p)[0] == "stage" and not quest_ready(p):
		p.quest_idx += 1
		p.quest_got = 0


static func next_unlock(p) -> String:
	for u in UNLOCKS:
		if p.max_g < u[0]:
			# Removed: return "다음 해금: %s (%s, %s 스테이지 남음)" % [u[1], Formulas.label(u[0]), NumFmt.korean(u[0] - p.max_g)]
			return "%s   %s" % [u[1], Formulas.label(u[0])]   # Modified: C-24 — 글 줄임
	return ""
