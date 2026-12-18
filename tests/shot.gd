# Added: UI 캡처 점검 — 실제 창에서 탭마다 화면을 PNG 로 저장. 실행: godot --path . --script tests/shot.gd (헤드리스 아님)
extends SceneTree

var _frames := 0
var _scene: Node
var _tab := 0
var _tabs: TabContainer


func _initialize() -> void:
	_scene = load("res://scenes/game.tscn").instantiate()
	root.add_child(_scene)
	root.size = Vector2i(1280, 800)


func _process(_dt: float) -> bool:
	_frames += 1
	if _tabs == null:
		_tabs = _find(_scene)
	if _frames % 40 == 0 and _tabs != null:
		root.get_texture().get_image().save_png("C:/Users/j1b2c3/AppData/Local/Temp/claude/s/778316687254/scratchpad/tab_%02d.png" % _tab)
		if _tab == 5:
			var sc: ScrollContainer = _tabs.get_child(5)
			var vb: Control = sc.get_child(0)
			print("daily sc=", sc.size, " vb=", vb.size, " min=", vb.get_combined_minimum_size(), " pos=", vb.position, " vis=", vb.visible, " children=", vb.get_child_count(), " scroll=", sc.scroll_vertical)
		_tab += 1
		if _tab >= _tabs.get_tab_count():
			quit()
		else:
			var ui := _find_ui(_scene)   # Modified: 탭 바가 없어져 페이지 열기 함수로 전환
			if ui != null:
				ui._open_page(_tabs.get_tab_title(_tab))
			_tabs.current_tab = _tab
	return false


func _find_ui(n: Node) -> Node:   # Added
	if n.has_method("_open_page"):
		return n
	for c in n.get_children():
		var r := _find_ui(c)
		if r != null:
			return r
	return null


func _find(n: Node) -> TabContainer:
	if n is TabContainer:
		return n
	for c in n.get_children():
		var r := _find(c)
		if r != null:
			return r
	return null
