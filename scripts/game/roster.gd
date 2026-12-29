# 장비·스킬·영웅·펫·유물 이름 목록 (data/roster_*.csv, 시스템별 15등급 x 5종). 보유 수는 등급 단위(holdings)라, 같은 등급은 대표 5종을 함께 보여 줌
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

