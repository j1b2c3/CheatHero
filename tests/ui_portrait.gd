# Added: 세로 화면(720x1280) 메뉴 폭 검사 — 메뉴를 하나씩 실제로 열고, 보이는 칸 중 페이지 폭보다 넓은 것이 있으면 실패
# 실행: godot --headless --path . --script tests/ui_portrait.gd   (저장은 game_ui 가 점검 스크립트 실행 때 거부함)
extends SceneTree

var _s: Node
var _f := 0
var _pages: Array = []
var _i := -1
var _wait := 0
var fails := 0


func _initialize() -> void:
	_s = load("res://scenes/game.tscn").instantiate()
	root.add_child(_s)
	root.size = Vector2i(720, 1280)


func _process(_dt: float) -> bool:
	_f += 1
	for w in root.find_children("*", "Window", true, false):   # 출석·오프라인 팝업은 이 검사와 무관
		if w.visible:
			w.hide()
	if _f < 30:
		return false
	if _pages.is_empty():
		for nm in _s.MENU_ORDER:
			_pages.append(nm)
			for sub in _s.GROUPS.get(nm, []):
				if not _pages.has(sub):
					_pages.append(sub)
	if _wait > 0:
		_wait -= 1
		return false
	if _i >= 0:
		_check_page(str(_pages[_i]))
	_i += 1
	if _i >= _pages.size():
		print("ui_portrait: %d pages, %d fail" % [_pages.size(), fails])
		quit(1 if fails > 0 else 0)
		return false
	if _s._find_page(str(_pages[_i])) != null:
		_s._open_page(str(_pages[_i]))
	_wait = 3
	return false


func _check_page(nm: String) -> void:
	if not _s.page_area.visible or _s._find_page(nm) == null:
		return
	var limit: float = _s.page_area.size.x
	for c in _s.page_area.find_children("*", "Control", true, false):
		var ctl := c as Control
		if not ctl.is_visible_in_tree() or ctl is ScrollContainer:
			continue
		var w := ctl.get_combined_minimum_size().x
		if w > limit:
			fails += 1
			print("WIDE [%s] %d > %d  %s %s" % [nm, int(w), int(limit), ctl.get_class(), (str(ctl.text).left(30) if "text" in ctl else ctl.name)])
