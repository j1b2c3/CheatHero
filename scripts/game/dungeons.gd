# Added: 재화 던전 3종 (방치형 공통: 골드 던전·강화 던전·스탯 던전). 소탕 가능 최고 레벨 = 일반 진행 최고 스테이지 / 100.
# 하루 3회씩 소탕 (게임 날짜가 바뀌면 초기화). 치트 경로는 쓰지 않음(기준선 유지). 수동 소탕 버튼 + 하루 종료 때 자동 소탕.
class_name Dungeons
extends RefCounted

const NAMES := ["골드 던전", "강화 던전", "스탯 던전"]
const DESC := ["골드 대량 획득", "5종 조각·희귀 재화·룬 획득", "영구 전투력 +0.05%씩 (최대 +2%)"]
const DAILY := 3
const STAT_CAP := 40


static func max_level(p) -> int:
	return maxi(p.best, 0) / 100


static func left(p, i: int) -> int:
	return DAILY - int(p.dg_runs[i])


static func can_run(p, i: int) -> bool:
	return max_level(p) >= 1 and left(p, i) > 0 and (i != 2 or int(p.dg_stat) < STAT_CAP)


static func run(p, i: int) -> bool:
	if not can_run(p, i):
		return false
	var lv := max_level(p)
	p.dg_runs[i] = int(p.dg_runs[i]) + 1
	match i:
		0:
			p.gold += Training.income(lv * 100) * 4.0 * p.gold_mult()
		1:
			for s in range(Formulas.SYSTEM_COUNT):
				p.frag[s] = float(p.frag[s]) + lv * 1.0
				Options.add_mat(p, s, lv * 0.2)
			p.runes += lv * 0.1
		_:
			p.dg_stat = int(p.dg_stat) + 1
			p._cp = -1.0
	return true


static func cp_mult(p) -> float:
	return 1.0 + 0.0005 * int(p.dg_stat)


# 하루 종료/일괄 처리: 남은 횟수를 모두 소탕
static func sweep_all(p) -> int:
	var n := 0
	for i in range(3):
		while run(p, i):
			n += 1
	return n
