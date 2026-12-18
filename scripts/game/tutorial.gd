# Added: 튜토리얼 가이드 한 줄 (17 문서 6장 단계 3·5·7·9·10 근사). 상태만 보고 다음 할 일을 알려 주는 무상태 함수. 한계(차기): 오프닝·봉인 테이프·손가락 안내·가이드 퀘스트 바는 없음
class_name Tutorial
extends RefCounted


static func next_step(p) -> String:
	if p.ended:
		return ""
	if p.total_pulls < 10.0:
		return "다음: 소환 탭에서 장비를 10연 소환해 보세요."
	if int(p.stats[0]) + int(p.stats[1]) + int(p.stats[2]) + int(p.stats[3]) == 0:
		return "다음: 골드 능력치를 올려 보세요."
	if p.blocked and p.can_promote():
		return "다음: 승급 시험을 볼 수 있어요. 승급으로 전투력을 올리세요."
	if p.blocked and p.can_prestige():
		return "다음: 기록을 넘겼어요. 환생하면 증표로 더 강해집니다."
	if p.blocked and p.stones < p.stone_need():
		return "다음: 승급석이 모자라면 치트 탭의 [하루 종료]로 채울 수 있어요."
	return ""
