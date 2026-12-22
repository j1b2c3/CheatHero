# Added: 장비·스킬·동료·펫·유물 이름 목록 (data/roster_*.csv, 시스템별 15등급 x 5종). 보유 수는 등급 단위(holdings)라, 같은 등급은 대표 5종을 함께 보여 줌
class_name Roster
extends RefCounted

const FILES := ["equip", "skill", "companion", "pet", "relic"]   # SYSTEM_NAMES 순서와 같음
static var _names := {}   # "s_k" → [이름 5개]


static func _ensure() -> void:
	if not _names.is_empty():
		return
	for s in range(FILES.size()):
		var f := FileAccess.open("res://data/roster_%s.csv" % FILES[s], FileAccess.READ)
		if f == null:
			continue
		f.get_csv_line()
		while not f.eof_reached():
			var r := f.get_csv_line()
			if r.size() >= 6 and r[0] != "":
				var key := "%d_%d" % [s, int(r[2])]
				if not _names.has(key):
					_names[key] = []
				_names[key].append(r[5])


static func names(s: int, k: int) -> Array:
	_ensure()
	return _names.get("%d_%d" % [s, k], [])


# 보유 탭 글: 시스템별로 가진 등급(높은 순)과 장수·별
static func owned_text(p) -> String:
	var out: Array = []
	for s in range(PlayerGame.SYSTEM_NAMES.size()):
		out.append("■ %s (전체 x%s)" % [PlayerGame.SYSTEM_NAMES[s], NumFmt.korean(p.system_mult(s) * p.complete_mult(s))])
		var any := false
		for k in range(Formulas.GRADE_COUNT - 1, -1, -1):
			var n: int = p.holdings[s][k]
			if n > 0:
				any = true
				# Removed: out.append("  %s %s ★%d (%d장): %s" % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[s], 1 + mini(4, int(floor(log(float(n)) / log(2.0) + 1e-12))), n, ", ".join(names(s, k))])
				out.append("  %s %s ★%d (%s장): %s" % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[s], 1 + mini(4, int(floor(log(float(n)) / log(2.0) + 1e-12))), NumFmt.korean(float(n)), ", ".join(names(s, k))])   # Modified: 루프 84회차 — 큰 장수를 만·억·조로
		if not any:
			out.append("  (없음)")
		var lk: int = p.pool_top() + 1   # Added: 도감 — 아직 안 열린 다음 등급은 ??? 칸 (월드 개방 시 공개)
		if lk < Formulas.GRADE_COUNT:
			var lw: int = p.pool_world() + 1
			while Formulas.max_grade(lw) < lk:
				lw += 1
			# Removed: out.append("  🔒 %s %s: ??? · ??? · ???  (월드 %d 개방 시 공개)" % [PlayerGame.GRADE_NAMES[lk], PlayerGame.SYSTEM_NAMES[s], lw])
			out.append("  %s %s: ???  (월드 %d)" % [PlayerGame.GRADE_NAMES[lk], PlayerGame.SYSTEM_NAMES[s], lw])   # Modified: C-24 — 글 줄임
	return "\n".join(out)
