# UI 객관 평가 — 메뉴·하위 탭을 하나씩 열고, 보이는 칸을 세 기준으로 잰다 (ui_portrait.gd 와 같은 순회)
#   1) 작은 버튼: 짧은 변 < MIN_TAP px (720 폭 기준. 폰 360dp 에선 1px = 0.5dp → 48px = 24dp, 방치형 RPG 버튼은 보통 28dp 이상)
#   2) 작은 글자: 글자 크기 < MIN_FONT px (장르 본문 약 18~22px @720)
#   3) 잘린 글자: clip_text 버튼에서 글 폭 + 아이콘이 버튼 폭보다 넓음
# 실행: godot --headless --path . --script tests/ui_audit.gd   (실패로 끝내지 않음 — 점수표만 출력)
extends SceneTree

const MIN_TAP := 48.0
const MIN_FONT := 16

var _s: Node
var _f := 0
var _pages: Array = []
var _i := -1
var _wait := 0
var _seen := {}   # 같은 칸(경로)은 한 번만 셈
var n_btn := 0
var n_lbl := 0
var small: Array = []
var tiny: Array = []
var clipped: Array = []
var walls: Array = []   # UI-6 — 글 덩어리 (장르 UI 는 긴 문단 대신 아이콘·숫자·짧은 줄)
const WALL := 120   # 보이는 글 120자 넘는 한 칸


func _initialize() -> void:
	_s = load("res://scenes/game.tscn").instantiate()
	root.add_child(_s)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.size = Vector2i(720, 1280)


func _process(_dt: float) -> bool:
	_f += 1
	for w in root.find_children("*", "Window", true, false):
		if w.visible:
			w.hide()
	if _f < 30:
		return false
	if _pages.is_empty():
		_pages.append("")   # 메뉴 바깥(전투 화면·상단·하단) 먼저
		for nm in _s.MENU_ORDER + ["미션", "설정"]:
			_pages.append(nm)
			for sub in _s.GROUPS.get(nm, []):
				if not _pages.has(sub):
					_pages.append(sub)
	if _wait > 0:
		_wait -= 1
		return false
	if _i >= 0:
		_audit(_label(_pages[_i]))
		if _pages[_i] is String and _pages[_i] != "":
			var at := _i + 1
			for tc in _s.page_area.find_children("*", "TabContainer", true, false):
				if tc == _s.tabs or not (tc as Control).is_visible_in_tree():
					continue
				for t in range(1, tc.get_tab_count()):
					_pages.insert(at, [_pages[_i], tc, t])
					at += 1
	_i += 1
	if _i >= _pages.size():
		_report()
		quit(0)
		return false
	var e = _pages[_i]
	if e is Array:
		_s._open_page(str(e[0]))
		e[1].current_tab = e[2]
	elif str(e) != "" and _s._find_page(str(e)) != null:
		_s._open_page(str(e))
	_wait = 3
	return false


func _label(e) -> String:
	if e is String:
		return "전투 화면" if e == "" else e
	return "%s/%s" % [e[0], e[1].get_tab_title(e[2])]


func _txt(c: Control) -> String:
	return str(c.text).replace("\n", " ").left(24) if "text" in c else str(c.name)


func _audit(nm: String) -> void:
	var scope: Node = _s if nm == "전투 화면" else _s.page_area
	for c in scope.find_children("*", "Control", true, false):
		var ctl := c as Control
		if not ctl.is_visible_in_tree() or (nm == "전투 화면" and _s.page_area.is_ancestor_of(ctl)):
			continue
		var key := str(ctl.get_path()) + ("" if "text" in ctl and str(ctl.text).strip_edges() != "" else "빈 칸")   # 글이 나중에 채워지면 다시 봄
		if _seen.has(key):
			continue
		if not (ctl is Button or ctl is Label):
			continue
		_seen[key] = true
		var fs := ctl.get_theme_font_size("font_size")
		var t := str(ctl.text) if "text" in ctl else ""
		if ctl is Button:
			n_btn += 1
			if minf(ctl.size.x, ctl.size.y) < MIN_TAP and not (ctl is CheckBox):
				small.append("[%s] %dx%d %s  (%s)" % [nm, int(ctl.size.x), int(ctl.size.y), _txt(ctl), ctl.get_parent().get_parent().name])
			if (ctl as Button).clip_text and t != "":
				var font := ctl.get_theme_font("font")
				var tw := 0.0
				for ln in t.split("\n"):
					tw = maxf(tw, font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
				var iw: float = float((ctl as Button).icon.get_width()) + 4.0 if (ctl as Button).icon != null else 0.0
				if (ctl as Button).vertical_icon_alignment == VERTICAL_ALIGNMENT_TOP:   # 그림이 글 위에 있는 카드는 옆으로 자리를 나누지 않음
					iw = 0.0
				var pad := ctl.get_theme_stylebox("normal").get_minimum_size().x
				if tw + iw + pad > ctl.size.x + 0.5:
					clipped.append("[%s] 글 %d + 아이콘 %d > 버튼 %d  %s" % [nm, int(tw), int(iw), int(ctl.size.x), _txt(ctl)])
		else:
			if t.strip_edges() == "":
				continue
			n_lbl += 1
			if t.length() > WALL:
				walls.append("[%s] %d자 %s" % [nm, t.length(), _txt(ctl)])
		if t.strip_edges() != "" and fs < MIN_FONT:
			tiny.append("[%s] %dpx %s" % [nm, fs, _txt(ctl)])


func _report() -> void:
	print("ui_audit: %d 화면 · 버튼 %d · 글 %d" % [_pages.size(), n_btn, n_lbl])
	print("  작은 버튼(<%dpx) %d  (%.0f%%)" % [MIN_TAP, small.size(), 100.0 * small.size() / maxf(n_btn, 1)])
	print("  작은 글자(<%dpx) %d" % [MIN_FONT, tiny.size()])
	print("  잘린 글자 %d" % clipped.size())
	print("  글 덩어리(>%d자) %d" % [WALL, walls.size()])
	for x in small.slice(0, 40):
		print("SMALL " + x)
	for x in tiny.slice(0, 40):
		print("TINY " + x)
	for x in walls.slice(0, 60):
		print("WALL " + x)
	for x in clipped.slice(0, 40):
		print("CLIP " + x)
