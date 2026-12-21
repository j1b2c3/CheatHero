# Added: 튜토리얼 가이드 한 줄 (17 문서 6장 단계 3·5·7·9·10 근사). 상태만 보고 다음 할 일을 알려 주는 무상태 함수. 한계(차기): 오프닝·봉인 테이프·손가락 안내·가이드 퀘스트 바는 없음
class_name Tutorial
extends RefCounted


static func next_step(p) -> String:
	if p.ended:
		return ""
	if p.total_pulls < 10.0:
		return "다음: [장비] 또는 [소환] 메뉴에서 장비를 10연 소환해 보세요."
	if int(p.stats[0]) + int(p.stats[1]) + int(p.stats[2]) + int(p.stats[3]) == 0:
		return "다음: 골드 능력치를 올려 보세요."
	if p.blocked and p.can_promote():
		return "다음: 승급 시험을 볼 수 있어요. 승급으로 전투력을 올리세요."
	if p.blocked and p.can_prestige():
		return "다음: 기록을 넘겼어요. 환생하면 증표로 더 강해집니다."
	if p.blocked and p.stones < p.stone_need():
		return "다음: 승급석이 모자라면 [모험]의 승급 던전이나 [성장]의 승급석 패키지로 채울 수 있어요."   # Modified: 치트 메뉴 안내 삭제
	return next_unlock(p)   # Modified: 할 일이 없을 땐 다음 해금 콘텐츠를 알려 줌


# Added: 다음 해금 콘텐츠 안내 (진행 공백 구간의 동기). 한 번도 못 가 본 가장 가까운 해금만 보여 줌
const UNLOCKS := [[300, "리그 입장"], [1000, "레이드 1"], [2000, "원정대 1팀"], [3000, "무한의 탑 1구간"], [5001, "채굴"], [7500, "무한의 탑 2구간"],
	[10001, "원정대 2팀"], [12001, "펫 둥지(던전)"], [16001, "유물 지하묘지(던전)"], [20001, "레이드 2"], [25001, "원정대 펫 팀"], [30001, "무한의 탑 3구간"], [35001, "원정대 3팀"], [37501, "레이드 3"]]   # Modified: 평가 점검 — 레이드 3 45001 → 37501


# Added: 가이드 퀘스트 (한국형 키우기 공통: 전투 화면 아래 퀘스트 1줄 + 보상 받기). 짝수 번째 = 최고 스테이지, 홀수 번째 = 누적 소환. 끝없이 이어짐
const QUEST_GEMS := 100.0   # 보상: 다이아 100 (소환 1회분, 경제 영향 미미)


static func quest(p) -> Array:   # [설명, 현재, 목표]
	var k: int = p.quest_idx
	if k % 2 == 0:
		var t := mini(Formulas.TOTAL, int(round(100.0 * pow(1.35, k / 2))))
		return ["%s 돌파" % Formulas.label(t), mini(p.best, t), t]
	var n := int(round(10.0 * pow(1.8, k / 2)))
	return ["소환 누적 %s회" % NumFmt.korean(n), int(minf(p.total_pulls, n)), n]


static func quest_ready(p) -> bool:
	var q := quest(p)
	return q[1] >= q[2]


static func claim_quest(p) -> bool:
	if not quest_ready(p):
		return false
	p.quest_idx += 1
	p.gems += QUEST_GEMS
	return true


static func next_unlock(p) -> String:
	for u in UNLOCKS:
		if p.max_g < u[0]:
			return "다음 해금: %s (%s, %s 스테이지 남음)" % [u[1], Formulas.label(u[0]), NumFmt.korean(u[0] - p.max_g)]
	return ""
