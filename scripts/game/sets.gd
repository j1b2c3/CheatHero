# Added: 수집 세트 효과 — 시스템마다 서로 다른 등급을 N종 모으면 세트 단계가 오름 (3·6·9·12·15종). 단계당 전투력 x1.02 (비중 W 적용).
# 뽑기 풀이 월드마다 넓어지므로(월드 n → 등급 4+n종) 새 월드에 갈 때마다 새 세트 단계 도전이 생김. 치트 일괄 경로는 쓰지 않음(기준선 유지).
class_name Sets
extends RefCounted

const STEP := 3
const TIER_MULT := 1.02


static func kinds(p, s: int) -> int:
	var n := 0
	for k in range(Formulas.GRADE_COUNT):
		if p.holdings[s][k] > 0:
			n += 1
	return n


static func tier(p, s: int) -> int:
	return kinds(p, s) / STEP


static func mult(p) -> float:
	if p.batch_cheat:
		return 1.0
	var m := 1.0
	for s in range(Formulas.SYSTEM_COUNT):
		m *= pow(pow(TIER_MULT, tier(p, s)), Enhance.W[s])
	return m


static func text(p) -> String:
	var out: Array = []
	for s in range(Formulas.SYSTEM_COUNT):
		var k := kinds(p, s)
		var nxt := (k / STEP + 1) * STEP
		out.append("%s 세트 %d단계 (%d종, %s)" % [PlayerGame.SYSTEM_NAMES[s], tier(p, s), k, "최대" if tier(p, s) >= Formulas.GRADE_COUNT / STEP else "%d종 → 다음 단계" % nxt])
	return "   ".join(out)
