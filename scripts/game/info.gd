# 정보 탭 글 — 확률 공개(10 문서), 가상 화폐 고지(18 문서), 저장·진행 안내. 한계(차기): 영어 번역, 이용약관·개인정보 화면
class_name Info
extends RefCounted


static func text(p) -> String:
	var w: int = p.pool_world()
	# 개별 아이템 안내 — 종류 나눔·선택권·세트
	# 지금 시스템(N~EX 도감·조각 색 별·천장·소환 레벨 보상)에 맞춘 확률 공개
	var lines: Array = ["■ 소환 확률 (월드 %d, 소환 Lv 0)" % w]   # 글 줄임
	var rr := rarity_rates(w)
	for r in range(rr.size()):
		if rr[r] > 0.0:
			lines.append("  %s: %.4f%%" % [Codex.rarities[r]["name"], rr[r] * 100.0])
	lines.append("  같은 등급 안에서는 확률이 같습니다.")
	lines.append("  찜한 영웅은 그 등급이 나올 때 %d%%, 나머지는 같은 확률입니다." % roundi(Companions.WISH_RATE * 100.0))
	pass
	lines.append("  SR 100회, SSR 1,000회 안에 1장 확정")
	lines.append("  영웅은 조각 %d개로 나오고, 1/%s 확률(N~EX)로 바로 합류합니다." % [Companions.PULL_SHARDS, "·".join(Companions.UNLOCK.map(func(x): return str(x)))])
	lines.append("  확정으로 나온 영웅은 바로 합류합니다.")
	lines.append("  천장: 정해진 횟수 안에 고른 등급 1장 확정")
	pass
	lines.append("  마일리지: 1,000마다 등급 선택권 1장")
	lines.append("")
	lines.append("■ 가상 화폐 안내")
	lines.append("  실제 결제는 일어나지 않습니다. 광고는 모두 연출입니다.")
	lines.append("")
	pass
	pass
	return "\n".join(lines)


static func rate_txt(r: float) -> String:
	return ("%.4f%%" if r >= 0.00001 else "%.6f%%") % (r * 100.0)


static func rarity_rates(w: int, lv := 0) -> Array:   # 15단계 확률을 도감 등급(N~EX)별로 합침. lv: 소환 레벨
	Codex._ensure()
	var rates := Formulas.grade_rates(w)
	var out: Array = []
	out.resize(Codex.rarities.size())
	out.fill(0.0)
	for k in range(rates.size()):
		out[Codex.rarity_of_grade(k)] += rates[k]
	var up := PlayerGame.sum_lift(lv)
	for r in range(2):
		var m: float = out[r] * up[r]
		out[r] -= m
		out[r + 1] += m
	return out
