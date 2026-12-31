# 튜토리얼 가이드 한 줄 (17 문서 6장 단계 3·5·7·9·10 근사). 상태만 보고 다음 할 일을 알려 주는 무상태 함수. 한계(차기): 오프닝·봉인 테이프·손가락 안내·가이드 퀘스트 바는 없음
class_name Tutorial
extends RefCounted


static func next_step(p) -> String:
	if p.ended:
		return ""
	if p.total_pulls < 10.0:
		return "장비 10회 소환"
	if int(p.stats[0]) + int(p.stats[1]) + int(p.stats[2]) + int(p.stats[3]) == 0:
		return "능력치 강화"
	if PlayerGame.TRAIT_ORDER.any(func(id): return p.can_buy_trait(id)):   # 첫 환생에서 받은 점수를 어디에 쓰는지
		return "특성 배우기"
	if p.blocked and p.can_promote():
		return "승급 시험 도전"
	if p.blocked and p.can_prestige():
		return "환생 가능"
	if p.blocked and p.stones < p.stone_need():
		return "승급석 모으기"
	return next_unlock(p)


# 다음 해금 콘텐츠 안내 (진행 공백 구간의 동기). 한 번도 못 가 본 가장 가까운 해금만 보여 줌
const UNLOCKS := [[1000, "레이드 1", "도전"], [2000, "원정대 1팀", "도전"], [3000, "무한의 탑", "도전"], [HeroParty.TOWER_OPEN, "영웅의 탑", "도전"],
	[5001, "원정대 2팀", "도전"], [Companions.SLOT_OPEN[3], "영웅 4번 칸", "영웅"], [Dungeons.OPEN[3], "펫 둥지(던전)", "던전"], [Dungeons.OPEN[4], "유물 지하묘지(던전)", "던전"], [Companions.SLOT_OPEN[4], "영웅 5번 칸", "영웅"], [Dungeons.OPEN[5], "영웅 수련장(던전)", "던전"], [20001, "레이드 2", "도전"], [21001, "원정대 펫 팀", "도전"], [27501, "원정대 3팀", "도전"], [30001, "영웅 수련장 UR", "던전"], [37501, "레이드 3", "도전"], [40001, "영웅 수련장 EX", "던전"], [Dungeons.OPEN[6], "룬 제단(던전)", "던전"]]


# 가이드 퀘스트 (한국형 키우기 공통: 전투 화면 아래 퀘스트 1줄 + 보상 받기). 끝없이 이어짐
const QUEST_GEMS := 100.0   # 보상: 다이아 100 (소환 1회분, 경제 영향 미미)


#   → 다섯 가지를 돌아가며, 퀘스트를 받은 때부터 센다. [집계 키, 글, 처음 횟수, 한 바퀴마다 느는 횟수, 상한, 바로 갈 메뉴]
const QUESTS := [
	["upg", "골드 강화 %s회", 10, 0, 10, "성장"],
	["pulls", "소환 %s회", 10, 0, 10, "소환"],
	["stage", "%s 돌파", 0, 0, 0, "성장"],   # 받은 때 최고 기록의 바로 다음 보스까지
	["kill", "몬스터 %s마리 처치", 15, 10, 300, "성장"],
	["grow", "장비·영웅 강화 %s회", 1, 0, 1, "영웅"],   # 재료가 모자라 첫날 30분 넘게 1/3 에 머물지 않게
]


# 홀수 바퀴의 둘째 퀘스트는 던전 → 빠른 사냥 → 레이드 차례 (하루 무료 횟수가 있어 막히지 않는 것만). 짝수 바퀴는 소환 5회
const CONTENT := [
	["dungeon", "던전 소탕 %s회", 1, 0, 1, "던전", 100],   # 끝 칸: 열리는 최고 기록
	["qh", "빠른 사냥 %s회", 1, 0, 1, "빠른 사냥", 100],
	["raid", "레이드 %s회 도전", 1, 0, 1, "도전", 1000],
]


static func quest_def(p) -> Array:
	var lap: int = p.quest_idx / QUESTS.size()
	if p.quest_idx % QUESTS.size() == 1 and lap > 0:
		if lap % 2 == 0 or p.best < CONTENT[0][6]:
			return ["pulls", "소환 %s회", 5, 0, 5, "소환"]
		var c: Array = CONTENT[lap / 2 % CONTENT.size()]
		return c if p.best >= c[6] else CONTENT[0]
	return QUESTS[p.quest_idx % QUESTS.size()]


static func quest(p) -> Array:   # [설명, 현재, 목표]
	var q: Array = quest_def(p)
	var lap: int = p.quest_idx / QUESTS.size()
	if q[0] == "stage":   # quest_got = 받은 때의 최고 기록
		var gap: int = p.boss_gap(int(p.quest_got) + 1)
		var t := (int(p.quest_got) / gap + 1) * gap   # 엔딩 뒤에도 다음 보스
		return [q[1] % Formulas.label(t), t if p.best >= t else clampi(p.g - 1, 0, t), t]
	var n := mini(int(q[4]), int(q[2]) + int(q[3]) * lap)
	var cur := maxi(int(p.quest_got), int(p.total_pulls)) if p.quest_idx == 1 else int(p.quest_got)   # 첫 소환 퀘스트는 미리 한 소환도 인정 (다이아를 다 쓴 새 플레이어가 막히지 않게)
	# 오늘 이미 한 것도 셈. 강화와 던전, 소환은 할 것이 남아 있으면 새로 해야 함
	var todo: bool = cur < n and (q[0] == "grow" and not grow_at(p).is_empty() or q[0] == "dungeon" and range(Dungeons.OPEN.size()).any(func(i): return Dungeons.can_run(p, i)) or q[0] == "pulls" and p.quest_idx > 1 and p.gems >= n * p.PULL_GEMS)
	if q[0] in ["upg", "pulls", "dungeon", "qh", "raid", "grow"] and not todo:
		cur = maxi(cur, Daily.count(p, q[0]))
	return [q[1] % NumFmt.korean(n), mini(cur, n), n]


static func grow_at(p) -> Array:   # 지금 강화할 수 있는 곳 [시스템, 안쪽 탭 (0 첫 탭, 1 강화)], 없으면 빈 배열
	if Badges.comp_up(p):
		return [Companions.SYS, 0]
	if Codex.list(0).any(func(it): return Codex.can_up(p, it["id"])):
		return [0, 0]
	for s in [Companions.SYS, 0]:
		if p.best >= 100 and Enhance.any(p, s):
			return [s, 1]
	return []


static func quest_page(p) -> String:   # 아직 못 끝낸 퀘스트의 [바로 가기]
	if quest_def(p)[0] == "grow" and Companions.discovered(p) > 1:
		var at := grow_at(p)
		return "소환" if at.is_empty() else str(p.SYSTEM_NAMES[at[0]])
	return quest_def(p)[5]


static func count(p, key: String, n: int = 1) -> void:   # 지금 퀘스트와 같은 일이면 센다 (Daily.add 와 강화·반복 사냥에서 부름)
	if key == "grow":   # 강화는 Daily.add 를 거치지 않아 여기서 오늘 몫을 셈
		p.daily["grow"] = Daily.count(p, "grow") + n
	if key != "stage" and quest_def(p)[0] == key:
		p.quest_got += n


static func quest_ready(p) -> bool:
	var q := quest(p)
	return q[1] >= q[2]


const QUEST_LAP := 10   # 열 번째마다 큰 보상
const QUEST_LAP_GEMS := 1000.0


static func quest_gems(p) -> float:   # 지금 퀘스트의 보상
	return QUEST_LAP_GEMS if (p.quest_idx + 1) % QUEST_LAP == 0 else QUEST_GEMS


static func claim_quest(p) -> bool:
	if not quest_ready(p):
		return false
	p.gems += quest_gems(p)
	p.quest_idx += 1
	p.quest_got = p.best if QUESTS[p.quest_idx % QUESTS.size()][0] == "stage" else 0
	return true


static func keep_done(p) -> void:   # 다 하고 안 받은 퀘스트가 날이 바뀌어도 풀리지 않게 (오늘 한 횟수로 센 몫)
	if quest_def(p)[0] != "stage" and quest_ready(p):
		p.quest_got = quest(p)[2]


static func skip_stuck(p) -> void:
	if quest_def(p)[0] == "stage" and not quest_ready(p):
		p.quest_idx += 1
		p.quest_got = 0


static func next_goals(p) -> Array:   # 다음에 열리는 것, 다음 월드(새 등급)나 마왕, 거의 다 모은 칭호
	var out := []
	if tier_tomorrow(p):   # 내일 다시 올 까닭
		out.append(["승급 %d단   내일" % (p.tier + 1), "cur_stone", float(p.stones) / p.stone_need()])
	var g := next_goal(p)
	if not g.is_empty():
		out.append(g)
	var hero := Companions.goal(p)   # 노리는 영웅의 조각
	if hero != "":
		var need := Companions.star_need(p, hero)
		var have := Companions.shards(p, hero)
		if have < need:
			out.append(["%s   %d/%d" % [Companions.info(hero)["name"], have, need], Companions.face(p, hero).get_file().get_basename(), float(have) / need])
	if p.max_g < 1000 or p.max_g >= Formulas.TOTAL:
		return out
	var w := Formulas.world_of(p.max_g)
	var from: int = (w - 1) * Formulas.STAGES
	if w == Formulas.WORLDS:
		out.append(["마왕   " + Formulas.label(Formulas.TOTAL), "boss_%d" % w, float(p.max_g - from) / Formulas.STAGES])
	else:
		var rar := Codex.rarity_of_grade(Formulas.max_grade(w + 1))
		var nm := "%s 등장" % Codex.rarities[rar]["name"] if rar > Codex.rarity_of_grade(Formulas.max_grade(w)) else WorldData.world_name(w + 1)
		out.append(["%s   %s" % [nm, Formulas.label(from + Formulas.STAGES + 1)], "boss_%d" % (w + 1), float(p.max_g - from) / Formulas.STAGES])
	var best := 0.9
	var near := ""
	for id: String in Achievements.TITLES:   # 스테이지 칭호는 위에 있고, VIP 는 권하지 않음
		var r := 0.0 if p.ach_done.has(id) or id.get_slice("_", 0) in ["stage", "world", "vip15", "paid"] else Achievements.ratio(p, id)
		if r >= best and r < 1.0:
			best = r
			near = id
	if near != "":
		out.append(["%s   %d%%" % [Achievements.TITLES[near][0], int(best * 100.0)], "tab_업적", best])
	return out


static func tier_tomorrow(p) -> bool:   # 오늘 몫은 다 썼고 내일 몫이면 승급
	return p.tier < CheatModel.MAX_TIER and not p.dungeon_available() and p.best >= (p.tier + 1) * CheatModel.ZONE and p.stones < p.stone_need() and p.stones + CheatModel.stone_per_day(p.tier) >= p.stone_need()


static func next_unlock(p) -> String:
	var ng := next_goal(p)
	return "" if ng.is_empty() else ng[0]


static func next_goal(p) -> Array:   # [글, 그림, 채운 만큼], 없으면 빈 것. 첫날 열리는 메뉴부터. 5월드부터는 새 콘텐츠가 드물어 각성·초월 한도도
	var late := Enhance.cap_stage(p) if Formulas.world_of(p.max_g) >= Enhance.LATE_W - 1 else 0
	var from := 0   # 바로 앞에 열린 곳
	for u in [[100, "던전", "던전"], [Ads.SYS_OPEN[3], "펫", "펫"], [Ads.SYS_OPEN[4], "유물", "유물"]] + UNLOCKS:
		if p.max_g < u[0]:
			if late > 0 and u[0] > late:
				break
			return ["%s   %s" % [u[1], Formulas.label(u[0])], {"던전": "tab_던전", "펫": "sys_3", "유물": "sys_4", "영웅": "sys_2"}.get(u[2], "tab_콘텐츠"), float(p.max_g - from) / (u[0] - from)]
		from = u[0]
	if late == 0:
		return []
	return ["강화 한도 +1   " + Formulas.label(late), "tab_강화", clampf(1.0 - float(late - p.max_g) / (Enhance.LATE_STEP if late > Enhance.LATE_W * Formulas.STAGES else Enhance.MID_STEP) * 2.0, 0.0, 1.0)]


const UNLOCK_GEMS := 300.0   # 새 콘텐츠가 열릴 때마다 한 번


static func unlock_ready(p) -> bool:
	return p.unlock_got < UNLOCKS.size() and p.best >= UNLOCKS[p.unlock_got][0]


static func claim_unlock(p) -> bool:
	if not unlock_ready(p):
		return false
	p.gems += UNLOCK_GEMS
	p.unlock_got += 1
	return true
