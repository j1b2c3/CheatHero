# Added: 전체 UI 테마 (방치형 RPG풍 어두운 남색 + 금색 포인트). game_ui 루트에 theme 로 적용.
class_name UiTheme
extends RefCounted

const BG := Color("14172a")
const PANEL := Color("1e2340")
const PANEL_LIGHT := Color("2a3160")
const BORDER := Color("4a548f")
const GOLD := Color("ffc83d")
const TEXT := Color("e8ecff")
const TEXT_DIM := Color("9aa3d0")


static func box(bg: Color, border: Color = Color(0, 0, 0, 0), radius: int = 6, bw: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s


static func make() -> Theme:
	var t := Theme.new()
	t.default_font_size = 16
	# 버튼
	t.set_stylebox("normal", "Button", box(PANEL_LIGHT, BORDER, 6, 1))
	t.set_stylebox("hover", "Button", box(Color("3a4380"), GOLD, 6, 1))
	t.set_stylebox("pressed", "Button", box(Color("8a6a14"), GOLD, 6, 2))
	t.set_stylebox("disabled", "Button", box(Color("1a1e38"), Color("2c3260"), 6, 1))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color("5c648c"))
	# 탭 (아래쪽 메뉴)
	t.set_stylebox("tab_selected", "TabContainer", box(Color("39438a"), GOLD, 6, 2))
	t.set_stylebox("tab_unselected", "TabContainer", box(Color("232a52"), BORDER, 6, 1))
	t.set_stylebox("tab_hovered", "TabContainer", box(Color("2f386f"), BORDER, 6, 1))
	t.set_stylebox("panel", "TabContainer", box(PANEL, BORDER, 8, 1))
	t.set_color("font_selected_color", "TabContainer", GOLD)
	t.set_color("font_unselected_color", "TabContainer", TEXT_DIM)
	t.set_color("font_hovered_color", "TabContainer", Color.WHITE)
	# 글자·막대·체크박스
	t.set_color("font_color", "Label", TEXT)
	t.set_stylebox("background", "ProgressBar", box(Color("0e1122"), BORDER, 4, 1))
	t.set_stylebox("fill", "ProgressBar", box(GOLD, Color(0, 0, 0, 0), 4, 0))
	t.set_color("font_color", "CheckBox", TEXT)
	t.set_stylebox("panel", "PanelContainer", box(PANEL, BORDER, 8, 1))
	return t


# 상단 재화 칩: 아이콘 + 값 (PanelContainer 안 HBox). 값 Label 을 돌려준다.
static func chip(parent: Node, icon_path: String) -> Label:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", box(Color("0e1122"), BORDER, 14, 1))
	parent.add_child(pc)
	var h := HBoxContainer.new()
	pc.add_child(h)
	if icon_path != "":
		var ic := TextureRect.new()
		ic.texture = load(icon_path)
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		h.add_child(ic)
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 18)
	h.add_child(l)
	return l
