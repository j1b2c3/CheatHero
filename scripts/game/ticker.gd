# Added: 가짜 서버 전체 공지·요정·라이벌 대사 (22 문서, data/ticker_lines.csv). 조건 키에 해당하는 대사를 무작위로 하나 꺼낸다.
class_name Ticker
extends RefCounted

static var _by_cond := {}


static func _ensure() -> void:
	if not _by_cond.is_empty():
		return
	var f := FileAccess.open("res://data/ticker_lines.csv", FileAccess.READ)
	if f == null:
		return
	f.get_csv_line()
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() >= 4 and r[0] != "":
			if not _by_cond.has(r[2]):
				_by_cond[r[2]] = []
			_by_cond[r[2]].append("[%s] %s" % [r[1], r[3]])


static func pick(cond: String, rng: RandomNumberGenerator) -> String:
	_ensure()
	var L: Array = _by_cond.get(cond, [])
	return "" if L.is_empty() else L[rng.randi() % L.size()]
