# 전체 UI 테마 (방치형 RPG풍 어두운 남색 + 금색 포인트). game_ui 루트에 theme 로 적용.
class_name UiTheme
extends RefCounted

const BG := Color("0f1220")
const PANEL := Color("1e2340")
const BORDER := Color("4a548f")
const BAR := Color("3f9fee")   # 차는 중인 막대
const BAR_FULL := Color("dd9420")   # 다 찬 막대. 금색은 받을 수 있다는 뜻으로만
const GOLD := Color("ffc83d")
const TEXT := Color("e8ecff")
const TEXT_DIM := Color("b3bce6")


const RAYS := preload("res://assets/ui/rays.png")


static func rays(ci: CanvasItem, at: Vector2, r: float, col: Color, t: float) -> void:   # 도는 빛살
	if r < 1.0:   # 길이 0 인 빛살은 그리기 오류가 남
		return
	for k in range(2):
		var q := Vector2.from_angle(t * (0.25 if k == 0 else -0.17) + k * 2.0 + PI / 4.0) * r * 1.25 * sqrt(2.0)
		var cc := Color(col, minf(col.a * (1.5 if k == 0 else 0.8), 1.0))
		ci.draw_colored_polygon(PackedVector2Array([at - q, at + q.orthogonal(), at + q, at - q.orthogonal()]), cc, PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2.ONE, Vector2(0, 1)]), RAYS)


static func ribbon(ci: CanvasItem, at: Vector2, w: float, h: float, col: Color, a := 1.0) -> void:   # 승리·보상·실패 제목 뒤의 리본
	var dk := Color(col.darkened(0.45), a)
	var line := Color(0.03, 0.03, 0.08, 0.9 * a)
	for sd: float in [-1.0, 1.0]:   # 접힌 꼬리
		var x := at.x + sd * w / 2.0
		var y := at.y + h * 0.22
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x - sd * 26, y - h / 2.0), Vector2(x + sd * 44, y - h / 2.0), Vector2(x + sd * 26, y), Vector2(x + sd * 44, y + h / 2.0), Vector2(x - sd * 26, y + h / 2.0)]), dk)
		ci.draw_polyline(PackedVector2Array([Vector2(x, y - h / 2.0), Vector2(x + sd * 44, y - h / 2.0), Vector2(x + sd * 26, y), Vector2(x + sd * 44, y + h / 2.0), Vector2(x - sd * 26, y + h / 2.0)]), line, 1.0, true)
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x, at.y + h / 2.0), Vector2(x - sd * 26, at.y + h / 2.0), Vector2(x - sd * 26, y + h / 2.0)]), Color(col.darkened(0.7), a))
	var l := at.x - w / 2.0
	var tp := at.y - h / 2.0
	var up := Color(col.lightened(0.16), a)
	var lo := Color(col.darkened(0.18), a)
	ci.draw_polygon(PackedVector2Array([Vector2(l, tp), Vector2(l + w, tp), Vector2(l + w, tp + h), Vector2(l, tp + h)]), PackedColorArray([up, up, lo, lo]))
	ci.draw_rect(Rect2(l, tp, w, h * 0.5), Color(1, 1, 1, 0.07 * a))
	ci.draw_rect(Rect2(l, tp, w, h), line, false, 1.0)
	for y: float in [tp + 4.0, tp + h - 6.0]:
		ci.draw_rect(Rect2(l, y, w, 2), Color(1.0, 0.88, 0.5, 0.85 * a))


static var _soft: GradientTexture2D


static func soft(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:   # 그림 뒤의 둥근 빛
	if _soft == null:
		_soft = GradientTexture2D.new()
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.gradient = Gradient.new()
		_soft.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	ci.draw_texture_rect(_soft, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, col)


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


static func dot_box() -> StyleBoxFlat:   # 알림 점 하나로 (흰 테두리 + 그림자)
	var s := box(Color(0.93, 0.16, 0.18), Color(1.0, 0.93, 0.86), 7, 2)
	s.shadow_color = Color(0, 0, 0, 0.5)
	s.shadow_size = 2
	return s


static func bar_tex(name: String, pad_x: int, pad_y: int) -> StyleBoxTexture:   # 6px 짜리 얇은 막대까지 쓰도록 위아래 여백 3
	var b := tex(name, pad_x, pad_y)
	b.texture_margin_left = 5
	b.texture_margin_right = 5
	b.texture_margin_top = 3
	b.texture_margin_bottom = 3
	return b


static func bar_fill(bg: Color, _radius: int) -> StyleBox:
	var b := bar_tex("bar_fill", 0, 3)
	b.modulate_color = bg.lightened(0.1) * 1.12   # 채움 그림의 몸통이 흰색보다 어두워 그만큼 밝힘. 윗선만 더 밝게 남음
	return b


# 픽셀아트 9-슬라이스 틀. 테두리 8px 은 늘지 않고 안쪽만 늘어남
static var _disp: FontVariation


static func disp() -> Font:   # 제목과 큰 숫자: 같은 글꼴을 굵게 기울여 본문과 다르게
	if _disp == null:
		_disp = FontVariation.new()
		_disp.base_font = load("res://assets/fonts/NotoSansKR-ExtraBold.ttf")
		_disp.variation_embolden = 0.5
		_disp.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.16, 1), Vector2.ZERO)
	return _disp


static func tex(name: String, pad_x: int = 10, pad_y: int = 6) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/ui/%s.png" % name)
	s.set_texture_margin_all(16)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	return s


const FILTER := CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


static func sprite(name: String, battle := false) -> Texture2D:
	var path := "res://assets/art/%s.png" % name
	if not ResourceLoader.exists(path):
		return load("res://assets/pixel/%s.png" % name)
	if not battle and _icons.has(name):
		return _icons[name]
	var img: Image = (load(path) as Texture2D).get_image()
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	if not battle:
		_icons[name] = t
		return t
	t.set_size_override(Vector2i(roundi(img.get_width() / 10.0), roundi(img.get_height() / 10.0)))
	return t


static func hud_box() -> StyleBoxFlat:   # 전투 화면 위의 판 (퀘스트, 보스 막대)
	if _hud == null:
		_hud = box(Color(0.07, 0.09, 0.19, 0.82), Color(0.42, 0.47, 0.68, 0.9), 14, 2)
		_hud.set_content_margin_all(10)
	return _hud


static var _hud: StyleBoxFlat


static func overlay(b: Button, icon_only: bool) -> void:
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb: StyleBox = StyleBoxEmpty.new() if icon_only else box(Color(0.03, 0.04, 0.1, 0.8 if st == "pressed" else 0.62), Color(0.89, 0.7, 0.36, 0.6), 12, 1)
		sb.set_content_margin_all(2 if icon_only else 6)
		b.add_theme_stylebox_override(st, sb)
	if icon_only:
		b.add_theme_constant_override("outline_size", 9)
		b.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.12))


static var _icons := {}


static func icon(path: String, height := 0) -> Texture2D:
	var key := "%s@%d" % [path, height]
	if not _icons.has(key):
		var art := "res://assets/art/" + path.get_file()
		var t: Texture2D = load(art if ResourceLoader.exists(art) else path)
		var h := height if height > 0 else roundi((load(path) as Texture2D).get_height() * (1.4 if ResourceLoader.exists(art) else 1.0))   # 새 그림은 1.4배 (도트보다 여백이 많고 가늘어 작아 보임)
		if h != t.get_height():
			var img := t.get_image()
			while img.get_height() >= h * 3:
				img.shrink_x2()
			img.generate_mipmaps()
			var it := ImageTexture.create_from_image(img)
			it.set_size_override(Vector2i(roundi(float(h) * img.get_width() / img.get_height()), h))
			t = it
		_icons[key] = t
	return _icons[key]


static func backdrop(world: int, mood := "") -> Texture2D:   # mood "b" · "c" 는 색과 시간대가 다른 같은 풍경 (tools/make_bg_moods.py) / 월드 배경 그림 (없으면 옛 하늘)
	var path := "res://assets/art/bg_%d%s.jpg" % [world, mood]
	return load(path if ResourceLoader.exists(path) else "res://assets/pixel/sky_%d.png" % world)


static var _art: Theme


static func on_art() -> Theme:   # 그림 위에 놓인 글: 외곽선
	if _art == null:
		_art = Theme.new()
		_art.set_constant("outline_size", "Label", 5)
		_art.set_color("font_outline_color", "Label", Color(0.03, 0.03, 0.08))
		_art.set_color("font_shadow_color", "Label", Color.TRANSPARENT)
	return _art


static func blur(world: int) -> Texture2D:   # 메뉴 뒤에 까는 흐린 월드 배경
	var key := "blur%d" % world
	if not _icons.has(key):
		var img := backdrop(world).get_image()
		img.resize(24, 14, Image.INTERPOLATE_LANCZOS)
		img.resize(192, 112, Image.INTERPOLATE_CUBIC)
		_icons[key] = ImageTexture.create_from_image(img)
	return _icons[key]


static func make() -> Theme:
	var t := Theme.new()
	t.default_font_size = 18
	var f := SystemFont.new()   # 기본 글꼴에 없는 글자(기호 등)를 받는 예비 글꼴
	f.font_names = PackedStringArray(["Malgun Gothic", "Noto Sans CJK KR", "sans-serif"])
	f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	f.hinting = TextServer.HINTING_NORMAL
	f.font_weight = 700   # 굵게 + 검은 외곽선 (픽셀 게임 글자 느낌)
	var nf: FontFile = load("res://assets/fonts/NotoSansKR-ExtraBold.ttf")
	nf.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY   # 예비 글꼴도 매끈하게
	nf.fallbacks = [f]
	t.default_font = nf
	for ty in ["Label", "Button", "CheckButton", "CheckBox", "TabContainer"]:
		t.set_constant("outline_size", ty, 4)
		t.set_color("font_outline_color", ty, Color(0.03, 0.03, 0.08))
	t.set_constant("outline_size", "Label", 0)   # 판 위의 글은 외곽선이 획을 메우지 않게 그림자만. 그림 위의 글은 on_art
	t.set_color("font_shadow_color", "Label", Color(0.02, 0.03, 0.08, 0.7))
	t.set_constant("shadow_offset_x", "Label", 0)
	t.set_constant("shadow_offset_y", "Label", 2)
	# 버튼
	t.set_stylebox("normal", "Button", tex("btn"))
	t.set_stylebox("hover", "Button", tex("btn_hover"))
	t.set_stylebox("pressed", "Button", tex("btn_pressed"))
	t.set_stylebox("disabled", "Button", tex("btn_disabled"))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_constant("line_spacing", "Button", -4)   # 두 줄 단추가 너무 높아지지 않게
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color("aab3dc"))
	t.set_type_variation("SubButton", "Button")   # 보조 단추 (패키지, 이동, 확률, 기록처럼 주 행동이 아닌 것)
	for st in ["normal", "hover", "pressed", "disabled"]:
		t.set_stylebox(st, "SubButton", tex({"pressed": "btn_pressed", "disabled": "btn_disabled"}.get(st, "btn_sub")))
	(t.get_stylebox("hover", "SubButton") as StyleBoxTexture).modulate_color = Color(1.2, 1.2, 1.2)
	t.set_type_variation("PayButton", "Button")   # 원화 결제
	for st in ["normal", "hover"]:
		t.set_stylebox(st, "PayButton", tex("btn_pay"))
	t.set_color("font_color", "PayButton", Color.WHITE)
	t.set_color("font_outline_color", "PayButton", Color("0c3a1c"))
	for st in ["normal", "hover"]:   # 켜고 끄는 스위치도 보조 단추 색
		t.set_stylebox(st, "CheckButton", t.get_stylebox(st, "SubButton"))
		t.set_stylebox({"normal": "pressed", "hover": "hover_pressed"}[st], "CheckButton", t.get_stylebox(st, "SubButton"))   # 켜 두어도 금색이 되지 않게
	# 탭 (아래쪽 메뉴)
	t.set_stylebox("tab_selected", "TabContainer", tex("tab_on", 22, 10))
	t.set_stylebox("tab_unselected", "TabContainer", tex("tab_off", 22, 10))
	t.set_stylebox("tab_hovered", "TabContainer", tex("btn_hover", 22, 10))
	t.set_font_size("font_size", "TabContainer", 18)
	t.set_stylebox("panel", "TabContainer", tex("panel", 12, 10))
	t.set_color("font_selected_color", "TabContainer", GOLD)
	t.set_color("font_unselected_color", "TabContainer", TEXT_DIM)
	t.set_color("font_hovered_color", "TabContainer", Color.WHITE)
	# 글자·막대·체크박스
	t.set_color("font_color", "Label", TEXT)
	t.set_stylebox("background", "ProgressBar", bar_tex("bar_bg", 10, 5))
	t.set_stylebox("fill", "ProgressBar", bar_fill(BAR, 4))
	t.set_color("font_color", "CheckBox", TEXT)
	t.set_icon("unchecked", "CheckBox", icon("res://assets/art/check_off.png", 28))
	t.set_icon("checked", "CheckBox", icon("res://assets/art/check_on.png", 28))
	t.set_icon("checked", "CheckButton", icon("res://assets/art/switch_on.png", 24))   # 엔진 기본 회색 스위치·막대 → 초록 스위치, 금색 막대와 둥근 손잡이
	t.set_icon("unchecked", "CheckButton", icon("res://assets/art/switch_off.png", 24))
	var sl := box(Color("0e1122"), BORDER, 7, 1)
	sl.content_margin_top = 7
	sl.content_margin_bottom = 7
	t.set_stylebox("slider", "HSlider", sl)
	for ga in ["grabber_area", "grabber_area_highlight"]:
		var gs := bar_fill(BAR, 7)
		gs.content_margin_top = 7
		gs.content_margin_bottom = 7
		t.set_stylebox(ga, "HSlider", gs)
	for gi in ["grabber", "grabber_highlight", "grabber_disabled"]:
		t.set_icon(gi, "HSlider", icon("res://assets/art/knob.png", 34))
	for cs in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		t.set_stylebox(cs, "CheckBox", box(Color(0.05, 0.06, 0.14, 0.55), Color(1, 1, 1, 0.1), 10, 1))
	for le in ["normal", "focus"]:   # 기본 모양 그대로이던 입력 칸
		var lb := box(Color("0e1122"), BORDER if le == "normal" else GOLD, 8, 2)
		lb.set_content_margin_all(12)
		t.set_stylebox(le, "LineEdit", lb)
	t.set_font_size("font_size", "LineEdit", 22)
	t.set_stylebox("panel", "PanelContainer", tex("panel", 12, 10))
	var tb := box(Color("0e1122"), BORDER, 8, 2)   # 말풍선
	tb.set_content_margin_all(10)
	t.set_stylebox("panel", "TooltipPanel", tb)
	t.set_font_size("font_size", "TooltipLabel", 19)
	var wb := tex("panel", 14, 10)   # 팝업 창(오프라인 보상·소환 결과·전투력 상세) 픽셀 틀 — 제목 줄까지 감싸도록 위로 확장
	wb.expand_margin_top = 48
	wb.expand_margin_left = 6
	wb.expand_margin_right = 6
	wb.expand_margin_bottom = 6
	t.set_stylebox("embedded_border", "Window", wb)
	t.set_stylebox("embedded_unfocused_border", "Window", wb)
	t.set_color("title_color", "Window", GOLD)
	t.set_constant("title_outline_size", "Window", 4)
	t.set_constant("title_height", "Window", 48)
	for wt in ["Window", "AcceptDialog", "ConfirmationDialog"]:
		t.set_font_size("title_font_size", wt, 26)
		t.set_font("title_font", wt, disp())
	var xi := Image.new()
	xi.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40"><path d="M11 11L29 29M29 11L11 29" stroke="#080a18" stroke-width="9" stroke-linecap="round"/><path d="M11 11L29 29M29 11L11 29" stroke="#ffffff" stroke-width="4.5" stroke-linecap="round"/></svg>', 2.0)
	xi.generate_mipmaps()
	var xt := ImageTexture.create_from_image(xi)
	xt.set_size_override(Vector2i(40, 40))
	for k in ["close", "close_pressed"]:
		t.set_icon(k, "Window", xt)
	t.set_constant("close_h_offset", "Window", 46)
	t.set_constant("close_v_offset", "Window", 44)
	t.set_color("title_outline_modulate", "Window", Color(0.03, 0.03, 0.08))
	var ab := box(Color("12152e"), Color(0, 0, 0, 0), 0)   # 바깥 틀은 embedded_border 하나만. 비치거나 둥글면 창의 회색 바탕이 보임
	ab.set_content_margin_all(12)
	ab.content_margin_top = 10
	ab.content_margin_bottom = 10
	t.set_stylebox("panel", "AcceptDialog", ab)
	t.set_constant("buttons_min_height", "AcceptDialog", 60)   # 출시 폴리싱 — 팝업 창 버튼(접속 보상 [받기] 등) 34 → 48px, 모든 창 한곳에서
	t.set_constant("buttons_min_width", "AcceptDialog", 190)
	# 세로 스크롤 막대와 내용 사이를 띄움. 왼쪽을 6px 줄여 그림
	for st in [["scroll", Color(0, 0, 0, 0.3)], ["grabber", BORDER], ["grabber_highlight", BORDER.lightened(0.2)], ["grabber_pressed", BORDER.lightened(0.4)]]:
		var bx := box(st[1], Color(0, 0, 0, 0), 4)
		bx.expand_margin_left = -6
		bx.content_margin_left = 7
		bx.content_margin_right = 7
		t.set_stylebox(st[0], "VScrollBar", bx)
	return t


# 상단 재화 칩: 아이콘 + 값 (PanelContainer 안 HBox). 값 Label 을 돌려준다.
static func chip(parent: Node, icon_path: String) -> Label:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", tex("chip", 8, 4))
	parent.add_child(pc)
	var h := HBoxContainer.new()
	pc.add_child(h)
	if icon_path != "":
		var ic := TextureRect.new()
		ic.texture = icon(icon_path)
		ic.texture_filter = FILTER
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		h.add_child(ic)
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 18)
	h.add_child(l)
	return l
