# Added: 정보 탭 글 — 확률 공개(10 문서), 가상 화폐 고지(18 문서), 저장·진행 안내. 한계(차기): 영어 번역, 이용약관·개인정보 화면
class_name Info
extends RefCounted


static func text(p) -> String:
	var w: int = p.pool_world()
	# var rates := Formulas.grade_rates(w)   # Removed: rarity_rates 로 대체
	# Removed (루프 19회차 — 옛 15등급·★·편성·선택권 안내, 지금 시스템과 다름):
	# var lines: Array = ["■ 소환 확률 (현재 월드 %d 풀, 장비·스킬·동료·펫·유물 5종 동일)" % w]
	# for k in range(rates.size()):
	# lines.append("  %s: %.4f%%" % [PlayerGame.GRADE_NAMES[k], rates[k] * 100.0])
	# lines.append("  같은 종류 %s장이면 ★2, %s장 ★3, %s장 ★4, %s장 ★5" % [str(Formulas.STAR_COPIES[1]), str(Formulas.STAR_COPIES[2]), str(Formulas.STAR_COPIES[3]), str(Formulas.STAR_COPIES[4])])
	# lines.append("  마일리지: 소환 1회당 1, 1,000마다 등급 선택권 1장 (사용 시점의 풀 최고 등급 바로 아래)")
	# # Added: 개별 아이템 안내 — 종류 나눔·선택권·세트
	# lines.append("  장비·동료·펫·유물은 등급마다 5종: 한 등급을 뽑으면 5종에 차례로 나뉘어 들어갑니다")
	# lines.append("  종류 선택권·랜덤권: 소환 레벨 %d단계마다 랜덤권, %d단계마다 선택권, 시스템 성장 패키지에 선택권 1장 (풀 최고 등급 바로 아래)" % [Items.TICKET_EVERY, Items.PICK_EVERY])
	# lines.append("  편성 효과: 전투력 · 골드 획득 · 오프라인 시간(자리 비움 보상 한도) · 보스 피해(보스전에서만 전투력)")   # Added: 효과 종류 안내
	# lines.append("  도감: 1종당 전투력 +%.1f%%, 등급 세트(같은 등급 5종) 1개당 +%.1f%%" % [Items.CODEX_PCT * 100.0, Items.SET_PCT * 100.0])
	# Modified: 루프 19회차 — 지금 시스템(N~EX 도감·조각 색 별·천장·소환 레벨 보상)에 맞춘 확률 공개
	# Removed: var lines: Array = ["■ 소환 확률 (현재 월드 %d, 장비·스킬·동료·펫·유물 모두 같음)" % w]
	var lines: Array = ["■ 소환 확률 (월드 %d)" % w]   # Modified: C-24 — 글 줄임
	var rr := rarity_rates(w)
	for r in range(rr.size()):
		if rr[r] > 0.0:
			# Removed: lines.append("  %s: %.4f%%  (그 등급 안에서는 모든 종류가 같은 확률)" % [Codex.rarities[r]["name"], rr[r] * 100.0])
			lines.append("  %s: %.4f%%" % [Codex.rarities[r]["name"], rr[r] * 100.0])   # Modified: 루프 53회차 — 같은 문구 반복 대신 아래 한 줄
	# Removed: lines.append("  (같은 등급 안에서는 모든 종류가 같은 확률)")   # Added: 루프 53회차
	lines.append("  같은 등급 안에서는 확률이 같습니다.")   # Added: 루프 53회차   # Modified: C-24 — 글 줄임
	# Removed: lines.append("  같은 것을 또 얻으면 그 아이템의 조각 → 색 별 강화 (무제한, 단계가 오를수록 필요 조각 증가)")
	pass   # Modified: C-24 — 글 줄임
	# Removed: lines.append("  천장: 시스템마다 고른 확정 등급을 정해진 횟수 안에 못 만나면 1장 확정 (소환 카드에 남은 횟수 표시)")
	# Removed: lines.append("  천장: 시스템마다 고른 확정 등급을 정해진 횟수 안에 못 만나면 1장 확정 (소환 카드에 남은 횟수 표시, 확정 등급을 바꿔도 쌓인 횟수는 유지)")   # Modified: 루프 82회차 — 62회차 규칙 안내
	lines.append("  SR 100회, SSR 1,000회 안에 1장 확정")   # Added: BM
	lines.append("  천장: 정해진 횟수 안에 고른 등급 1장 확정")   # Modified: 루프 82회차 — 62회차 규칙 안내   # Modified: C-24 — 글 줄임
	# Removed: lines.append("  소환 레벨: 조각으로 올리며, 레벨당 추가 소환 1.5%%, %d단계마다 다이아 보상" % Items.TICKET_EVERY)
	pass   # Modified: C-24 — 글 줄임
	# Removed: lines.append("  마일리지: 소환 1회당 1, 1,000마다 등급 선택권 1장")
	lines.append("  마일리지: 1,000마다 등급 선택권 1장")   # Modified: C-24 — 글 줄임
	lines.append("")
	lines.append("■ 가상 화폐 안내")
	# Removed: lines.append("  상품의 정가는 표시용이며 결제창에서는 0원으로 결제됩니다. 실제 결제는 일어나지 않습니다. 모든 광고는 연출입니다.")   # Modified: V₩(치트 화폐) 문구 삭제
	lines.append("  실제 결제는 일어나지 않습니다. 광고는 모두 연출입니다.")   # Modified: V₩(치트 화폐) 문구 삭제   # Modified: C-24 — 글 줄임
	lines.append("")
	# Removed: lines.append("■ 저장")
	pass   # C-29
	# Removed: lines.append("  60초마다 자동 저장되고, 저장 파일은 이전 저장을 .bak 으로 보관합니다. 게임을 끄고 며칠 뒤에 켜면 지난 날짜만큼 하루가 지나고 오프라인 보상을 받습니다.")
	# Removed: lines.append("  60초마다 자동 저장됩니다.")   # Modified: C-24 — 글 줄임
	pass
	return "\n".join(lines)


static func rate_txt(r: float) -> String:   # Added: C-505 — 확률 자릿수가 줄마다 다르고 EX 0.000124% 가 0.0001% 로 나오던 것 → 넷째 자리로 맞추고, 더 작으면 여섯째 자리까지
	return ("%.4f%%" if r >= 0.00001 else "%.6f%%") % (r * 100.0)


static func rarity_rates(w: int) -> Array:   # Added: 루프 19회차 — 15단계 확률을 도감 등급(N~EX)별로 합침
	Codex._ensure()
	var rates := Formulas.grade_rates(w)
	var out: Array = []
	out.resize(Codex.rarities.size())
	out.fill(0.0)
	for k in range(rates.size()):
		out[Codex.rarity_of_grade(k)] += rates[k]
	return out
