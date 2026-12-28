# 월드 콘텐츠 데이터 (03 문서 2.1, data/zone_bosses.csv · zone_boss_lines.csv · normal_boss_names.csv). 읽기 전용.
class_name WorldData
extends RefCounted

static var _zone := {}      # 전역 스테이지(500 단위) → {world, world_name, zone, name, kind, line}
static var _normal := {}    # world * 10 + slot → 이름
static var _world_names := {}


static func _rows(path: String) -> Array:
	var out: Array = []
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return out
	f.get_csv_line()
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() >= 3 and r[0] != "":
			out.append(r)
	return out


static func _ensure() -> void:
	if not _zone.is_empty():
		return
	var lines := {}
	for r in _rows("res://data/zone_boss_lines.csv"):
		lines[int(r[0]) * 100 + int(r[1])] = r[3]
	for r in _rows("res://data/zone_bosses.csv"):
		var w := int(r[0])
		_world_names[w] = r[1]
		_zone[int(r[4])] = {"world": w, "world_name": r[1], "zone": int(r[2]), "name": r[6], "kind": r[5], "line": lines.get(w * 100 + int(r[2]), "")}
	for r in _rows("res://data/normal_boss_names.csv"):
		_normal[int(r[0]) * 10 + int(r[1])] = r[2]


static func world_name(w: int) -> String:
	_ensure()
	return _world_names.get(w, "월드 %d" % w)


# 보스 스테이지의 이름. 구역·월드 보스는 고유 이름, 일반 보스는 월드마다 4종 순환
# 엔딩 뒤 스테이지는 마지막 월드의 보스가 다시 나옴
static func _fold(g: int) -> int:
	return g if g <= Formulas.TOTAL else Formulas.TOTAL - Formulas.STAGES + (g - 1) % Formulas.STAGES + 1


static func boss_no(g: int) -> int:   # 몇 번째 보스인지 (이름과 그림을 차례로 바꿈)
	return g / PlayerGame.gap_of(g)


static func boss_name(g: int) -> String:
	_ensure()
	g = _fold(g)
	if _zone.has(g):
		return _zone[g]["name"]
	var w := Formulas.world_of(g)
	return _normal.get(w * 10 + boss_no(g) % 4 + 1, "보스")


static func zone_info(g: int) -> Dictionary:
	_ensure()
	return _zone.get(_fold(g), {})


# 지금까지 처치한 구역·월드 보스 도감 (best 이하의 구역 보스)
static func codex(best: int) -> Array:
	_ensure()
	var out: Array = []
	var keys := _zone.keys()
	keys.sort()
	for k in keys:
		if k <= best:
			out.append(_zone[k])
	return out
