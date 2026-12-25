# Removed: P-28 — 숨은 수집 세트와 시너지 없앰 (화면에 안 보이고 도감, 파티 시너지와 겹침). 아무 데서도 쓰지 않음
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


# Added: 동료 시너지 — 3성(4장) 이상으로 키운 동료 등급 수 2종마다 1단계(최대 7단계), 단계당 x1.03 (동료 비중 W 적용). 폭(세트)이 아닌 깊이를 보상
const SYN_COPIES := 4
const SYN_STEP := 2
const SYN_MULT := 1.03


static func synergy_tier(p) -> int:
	var n := 0
	for k in range(Formulas.GRADE_COUNT):
		if p.holdings[2][k] >= SYN_COPIES:
			n += 1
	return n / SYN_STEP


static func mult(p) -> float:
	if p.batch_cheat:
		return 1.0
	var m := pow(pow(SYN_MULT, synergy_tier(p)), Enhance.W[2])
	for s in range(Formulas.SYSTEM_COUNT):
		m *= pow(pow(TIER_MULT, tier(p, s)), Enhance.W[s])
	return m


static func text(p) -> String:
	var out: Array = []
	for s in range(Formulas.SYSTEM_COUNT):
		var k := kinds(p, s)
		var nxt := (k / STEP + 1) * STEP
		# Removed: out.append("%s 세트 %d단계 (%d종, %s)" % [PlayerGame.SYSTEM_NAMES[s], tier(p, s), k, "최대" if tier(p, s) >= Formulas.GRADE_COUNT / STEP else "%d종 → 다음 단계" % nxt])
		out.append("%s 세트 %d단계  %s" % [PlayerGame.SYSTEM_NAMES[s], tier(p, s), "최대" if tier(p, s) >= Formulas.GRADE_COUNT / STEP else "%d/%d" % [k, nxt]])   # Modified: C-24 — 글 줄임
	# Removed: out.append("동료 시너지 %d단계 (3성 이상 동료 등급 %d종마다 +1)" % [synergy_tier(p), SYN_STEP])
	out.append("동료 시너지 %d단계" % synergy_tier(p))   # Modified: C-24 — 글 줄임
	# return "   ".join(out)   # Removed
	return "\n".join(out)   # Modified: 시스템별 한 줄씩 (세로 화면에서 한 문단으로 아무 데서나 끊기던 것)
