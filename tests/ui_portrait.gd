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
		_check_page(_label(_pages[_i]))
		if _pages[_i] is String:   # Added: 메뉴 안 하위 탭(예: 미션의 일일/업적/패스)도 하나씩 — 처음 열 때 다음 순서로 끼워 넣음
			var at := _i + 1
			for tc in _s.page_area.find_children("*", "TabContainer", true, false):
				if tc == _s.tabs or not (tc as Control).is_visible_in_tree():
					continue
				for t in range(1, tc.get_tab_count()):
					_pages.insert(at, [_pages[_i], tc, t])
					at += 1
	_i += 1
	if _i >= _pages.size():
		print("ui_portrait: %d pages/tabs, %d fail" % [_pages.size(), fails])
		quit(1 if fails > 0 else 0)
		return false
	var e = _pages[_i]
	if e is Array:   # 하위 탭: 그 메뉴를 다시 열고 탭 전환
		_s._open_page(str(e[0]))
		e[1].current_tab = e[2]
	elif _s._find_page(str(e)) != null:
		_s._open_page(str(e))
	_wait = 3
	return false


func _label(e) -> String:
	return str(e) if e is String else "%s/%s" % [e[0], e[1].get_tab_title(e[2])]


func _check_page(nm: String) -> void:
	if not _s.page_area.visible or _s._find_page(nm.get_slice("/", 0)) == null:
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
