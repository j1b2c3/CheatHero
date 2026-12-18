# Added: 정보 탭 글 — 확률 공개(10 문서), 가상 화폐 고지(18 문서), 저장·진행 안내. 한계(차기): 영어 번역, 이용약관·개인정보 화면
class_name Info
extends RefCounted


static func text(p) -> String:
	var w: int = p.pool_world()
	var rates := Formulas.grade_rates(w)
	var lines: Array = ["■ 소환 확률 (현재 월드 %d 풀, 장비·스킬·동료·펫·유물 5종 동일)" % w]
	for k in range(rates.size()):
		lines.append("  %s: %.4f%%" % [PlayerGame.GRADE_NAMES[k], rates[k] * 100.0])
	lines.append("  같은 종류 %s장이면 ★2, %s장 ★3, %s장 ★4, %s장 ★5" % [str(Formulas.STAR_COPIES[1]), str(Formulas.STAR_COPIES[2]), str(Formulas.STAR_COPIES[3]), str(Formulas.STAR_COPIES[4])])
	lines.append("  마일리지: 소환 1회당 1, 1,000마다 등급 선택권 1장 (사용 시점의 풀 최고 등급 바로 아래)")
	lines.append("")
	lines.append("■ 가상 화폐 안내")
	lines.append("  이 게임의 V₩는 게임 안에서만 쓰는 가상 화폐이며, 실제 결제는 일어나지 않습니다. 모든 상품·광고는 연출입니다.")
	lines.append("")
	lines.append("■ 저장")
	lines.append("  60초마다 자동 저장되고, 저장 파일은 이전 저장을 .bak 으로 보관합니다. 게임을 끄고 며칠 뒤에 켜면 지난 날짜만큼 하루가 지나고 오프라인 보상을 받습니다.")
	return "\n".join(lines)
