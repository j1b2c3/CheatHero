# Added: 전체 UI 테마 (방치형 RPG풍 어두운 남색 + 금색 포인트). game_ui 루트에 theme 로 적용.
class_name UiTheme
extends RefCounted

const BG := Color("14172a")
const PANEL := Color("1e2340")
const PANEL_LIGHT := Color("2a3160")
const BORDER := Color("4a548f")
const BAR := Color("dd9420")   # Added: C-358 — 흰 글자가 얹히는 막대의 금색
const GOLD := Color("ffc83d")
const TEXT := Color("e8ecff")
const TEXT_DIM := Color("9aa3d0")


const RAYS := preload("res://assets/ui/rays.png")   # Added: C-583 — tools/gen_circle.py


static func rays(ci: CanvasItem, at: Vector2, r: float, col: Color, t: float) -> void:   # Added: C-150 — 도는 빛살
	if r < 1.0:   # Added: C-235 — 길이 0 인 빛살은 그리기 오류가 남
		return
	# Removed: for i in range(14):
	# Removed: 	var a := t * 0.25 + i * TAU / 14.0
	# Removed: 	ci.draw_polygon(PackedVector2Array([at, at + Vector2.from_angle(a) * r, at + Vector2.from_angle(a + 0.22) * r]), PackedColorArray([col, Color(col, 0.0), Color(col, 0.0)]))
	for k in range(2):   # Modified: C-583 — 폭이 똑같은 딱딱한 부채꼴 → 굵기가 제각각인 부드러운 빛살 두 겹이 엇갈려 돎
		var q := Vector2.from_angle(t * (0.25 if k == 0 else -0.17) + k * 2.0 + PI / 4.0) * r * 1.25 * sqrt(2.0)
		var cc := Color(col, minf(col.a * (1.5 if k == 0 else 0.8), 1.0))
		ci.draw_colored_polygon(PackedVector2Array([at - q, at + q.orthogonal(), at + q, at - q.orthogonal()]), cc, PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2.ONE, Vector2(0, 1)]), RAYS)


static func ribbon(ci: CanvasItem, at: Vector2, w: float, h: float, col: Color, a := 1.0) -> void:   # Added: C-150 — 승리·보상·실패 제목 뒤의 리본
	var dk := Color(col.darkened(0.45), a)
	for sd: float in [-1.0, 1.0]:   # 접힌 꼬리
		var x := at.x + sd * w / 2.0
		var y := at.y + h * 0.22
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x - sd * 26, y - h / 2.0), Vector2(x + sd * 44, y - h / 2.0), Vector2(x + sd * 26, y), Vector2(x + sd * 44, y + h / 2.0), Vector2(x - sd * 26, y + h / 2.0)]), dk)
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x, at.y + h / 2.0), Vector2(x - sd * 26, at.y + h / 2.0), Vector2(x - sd * 26, y + h / 2.0)]), Color(col.darkened(0.7), a))
	var l := at.x - w / 2.0
	var tp := at.y - h / 2.0
	var up := Color(col.lightened(0.16), a)
	var lo := Color(col.darkened(0.18), a)
	ci.draw_polygon(PackedVector2Array([Vector2(l, tp), Vector2(l + w, tp), Vector2(l + w, tp + h), Vector2(l, tp + h)]), PackedColorArray([up, up, lo, lo]))
	for y: float in [tp + 4.0, tp + h - 6.0]:
		ci.draw_rect(Rect2(l, y, w, 2), Color(1.0, 0.88, 0.5, 0.85 * a))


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


static func dot_box() -> StyleBoxFlat:   # Added: C-427 — 알림 점 하나로 (흰 테두리 + 그림자)
	var s := box(Color(0.93, 0.16, 0.18), Color(1.0, 0.93, 0.86), 7, 2)
	s.shadow_color = Color(0, 0, 0, 0.5)
	s.shadow_size = 2
	return s


static func bar_fill(bg: Color, _radius: int) -> StyleBox:   # Modified: C-427 — 납작한 한 색 → 위가 밝은 입체 막대 (assets/ui/bar_fill.png)
	var b := StyleBoxTexture.new()
	b.texture = load("res://assets/ui/bar_fill.png")
	b.modulate_color = bg.lightened(0.1)
	b.texture_margin_left = 5
	b.texture_margin_right = 5
	b.texture_margin_top = 3
	b.texture_margin_bottom = 3
	b.content_margin_left = 0
	b.content_margin_right = 0
	return b


# Removed: static func bar_fill(bg: Color, radius: int) -> StyleBoxFlat:   # Added: C-326 — 좌우 여백이 있으면 37/1000 도 3분의 1쯤 차 보임
	# Removed: var s := box(bg, Color(0, 0, 0, 0), radius); 좌우 여백 0; return s


# Added: 픽셀아트 9-슬라이스 틀 (tools/gen_ui.py → assets/ui). 테두리 8px 은 늘지 않고 안쪽만 늘어남
static func tex(name: String, pad_x: int = 10, pad_y: int = 6) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/ui/%s.png" % name)
	# Removed: s.set_texture_margin_all(8)
	s.set_texture_margin_all(16)   # Modified: 매끈한 48px 틀 (tools/gen_ui.py smooth)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	return s


# Added: 그래픽 개편 — 새 그림(assets/art, tools/gen_art.py)이 있으면 그것, 없으면 옛 도트. battle = 전투 화면용(크기를 옛 도트 단위로: 10px = 1칸 → 배치 코드 그대로)
const FILTER := CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


static func sprite(name: String, battle := false) -> Texture2D:
	var path := "res://assets/art/%s.png" % name
	if not ResourceLoader.exists(path):
		return load("res://assets/pixel/%s.png" % name)
	# Removed: if not battle: return load(path)
	if not battle and _icons.has(name):   # Modified: 메뉴에서 작게 줄여 그릴 때 자글거리지 않게 밉맵을 만들어 보관
		return _icons[name]
	var img: Image = (load(path) as Texture2D).get_image()
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	if not battle:
		_icons[name] = t
		return t
	t.set_size_override(Vector2i(roundi(img.get_width() / 10.0), roundi(img.get_height() / 10.0)))
	return t


# Added: 비판 평가 C-5 — 전투 화면 위 버튼: icon_only = 상자 없이 그림+글자, 아니면 반투명 칩
static func overlay(b: Button, icon_only: bool) -> void:
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb: StyleBox = StyleBoxEmpty.new() if icon_only else box(Color(0.03, 0.04, 0.1, 0.8 if st == "pressed" else 0.62), Color(0.89, 0.7, 0.36, 0.6), 12, 1)   # Modified: C-427 — 흰 실선 → 금속 테
		sb.set_content_margin_all(2 if icon_only else 6)
		b.add_theme_stylebox_override(st, sb)
	if icon_only:   # Added: C-415 — 상자 없는 글자가 밝은 구름 위에서 안 읽히던 것
		b.add_theme_constant_override("outline_size", 9)
		b.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.12))


static var _icons := {}


# Added: 그래픽 개편 — 아이콘·동료 그림. 같은 이름의 새 그림(assets/art)이 있으면 크게 저장된 그것을, 화면에서는 height(없으면 옛 그림 높이) 크기로
static func icon(path: String, height := 0) -> Texture2D:
	var key := "%s@%d" % [path, height]
	if not _icons.has(key):
		var art := "res://assets/art/" + path.get_file()
		var t: Texture2D = load(art if ResourceLoader.exists(art) else path)
		# Removed: var h := height if height > 0 else (load(path) as Texture2D).get_height()
		var h := height if height > 0 else roundi((load(path) as Texture2D).get_height() * (1.4 if ResourceLoader.exists(art) else 1.0))   # Modified: 새 그림은 1.4배 (도트보다 여백이 많고 가늘어 작아 보임)
		if h != t.get_height():
			var img := t.get_image()
			# Removed: if img.get_height() > h * 2:   # Added: C-501 — 작은 아이콘도 크기마다 원본을 통째로 복사해 메모리를 쓰던 것 → 보일 크기의 두 배까지만 (큰 화면에서도 선명)
			# Removed: img.resize(maxi(1, roundi(h * 2.0 * img.get_width() / img.get_height())), h * 2, Image.INTERPOLATE_LANCZOS)
			while img.get_height() >= h * 3:   # Modified: C-508 — Lanczos 축소가 켤 때 0.2초를 쓰던 것 → 반씩 줄이기 (보일 크기의 1.5~3배로 남음)
				img.shrink_x2()
			img.generate_mipmaps()
			var it := ImageTexture.create_from_image(img)
			it.set_size_override(Vector2i(roundi(float(h) * img.get_width() / img.get_height()), h))
			t = it
		_icons[key] = t
	return _icons[key]


static func backdrop(world: int, mood := "") -> Texture2D:   # Modified: C-485 — mood "b" · "c" 는 색과 시간대가 다른 같은 풍경 (tools/make_bg_moods.py)  # 월드 배경 그림 (없으면 옛 하늘)
	var path := "res://assets/art/bg_%d%s.jpg" % [world, mood]
	return load(path if ResourceLoader.exists(path) else "res://assets/pixel/sky_%d.png" % world)


static func make() -> Theme:
	var t := Theme.new()
	t.default_font_size = 16
	var f := SystemFont.new()   # Modified: 이제 Galmuri 에 없는 글자(기호 등)를 받는 예비 글꼴
	f.font_names = PackedStringArray(["Malgun Gothic", "Noto Sans CJK KR", "sans-serif"])
	f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	f.hinting = TextServer.HINTING_NORMAL
	f.font_weight = 700   # Added: 굵게 + 검은 외곽선 (픽셀 게임 글자 느낌)
	# t.default_font = f   # Removed: 시스템 글꼴 대신 픽셀 글꼴 사용
	var px: FontFile = load("res://assets/fonts/Galmuri11-Bold.ttf")   # Added: 한글 픽셀 글꼴 Galmuri (SIL OFL 1.1, assets/fonts/Galmuri_LICENSE.txt)
	px.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	px.hinting = TextServer.HINTING_NONE
	px.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	px.fallbacks = [f]
	# Removed: t.default_font = px
	var nf: FontFile = load("res://assets/fonts/NotoSansKR-ExtraBold.ttf")   # Modified: 도트 글꼴 Galmuri → 매끈한 굵은 글꼴 Noto Sans KR (SIL OFL 1.1, NotoSansKR_LICENSE.txt)
	nf.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY   # 예비 글꼴도 매끈하게
	nf.fallbacks = [f]
	t.default_font = nf
	for ty in ["Label", "Button", "CheckButton", "CheckBox", "TabContainer"]:
		t.set_constant("outline_size", ty, 4)
		t.set_color("font_outline_color", ty, Color(0.03, 0.03, 0.08))
	# 버튼
	# Modified: 둥근 사각형 → 픽셀 틀 (옛 box 값은 git 기록)
	t.set_stylebox("normal", "Button", tex("btn"))
	t.set_stylebox("hover", "Button", tex("btn_hover"))
	t.set_stylebox("pressed", "Button", tex("btn_pressed"))
	t.set_stylebox("disabled", "Button", tex("btn_disabled"))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	# Removed: t.set_color("font_disabled_color", "Button", Color("5c648c"))
	t.set_color("font_disabled_color", "Button", Color("8f98c0"))   # Modified: C-29 — 어두운 칸 위에서 안 읽히던 비활성 글자
	# 탭 (아래쪽 메뉴)
	# Removed: t.set_stylebox("tab_selected", "TabContainer", tex("tab_on")) / tab_off / btn_hover (여백 10, 6)
	t.set_stylebox("tab_selected", "TabContainer", tex("tab_on", 22, 10))   # Modified: 비판 평가 C-7 — 하위 탭이 작아 눈에 안 띄던 것 → 크게
	t.set_stylebox("tab_unselected", "TabContainer", tex("tab_off", 22, 10))
	t.set_stylebox("tab_hovered", "TabContainer", tex("btn_hover", 22, 10))
	t.set_font_size("font_size", "TabContainer", 18)
	t.set_stylebox("panel", "TabContainer", tex("panel", 12, 10))
	t.set_color("font_selected_color", "TabContainer", GOLD)
	t.set_color("font_unselected_color", "TabContainer", TEXT_DIM)
	t.set_color("font_hovered_color", "TabContainer", Color.WHITE)
	# 글자·막대·체크박스
	t.set_color("font_color", "Label", TEXT)
	t.set_stylebox("background", "ProgressBar", box(Color("0e1122"), BORDER, 4, 1))
	# Removed: t.set_stylebox("fill", "ProgressBar", box(GOLD, Color(0, 0, 0, 0), 4, 0))
	# Removed: t.set_stylebox("fill", "ProgressBar", bar_fill(GOLD, 4))   # Modified: C-326
	t.set_stylebox("fill", "ProgressBar", bar_fill(BAR, 4))   # Modified: C-358 — 밝은 노랑 위의 흰 글자가 흐리던 것 → 금색 단추와 비슷한 진한 색 / C-326
	t.set_color("font_color", "CheckBox", TEXT)
	t.set_icon("unchecked", "CheckBox", icon("res://assets/art/check_off.png", 28))   # Added: 꺼진 칸이 어두운 배경에 묻혀 안 보이던 것
	t.set_icon("checked", "CheckBox", icon("res://assets/art/check_on.png", 28))
	t.set_icon("checked", "CheckButton", icon("res://assets/art/switch_on.png", 24))   # Added: C-153 — 엔진 기본 회색 스위치·막대 → 초록 스위치, 금색 막대와 둥근 손잡이
	t.set_icon("unchecked", "CheckButton", icon("res://assets/art/switch_off.png", 24))
	var sl := box(Color("0e1122"), BORDER, 7, 1)
	sl.content_margin_top = 7
	sl.content_margin_bottom = 7
	t.set_stylebox("slider", "HSlider", sl)
	for ga in ["grabber_area", "grabber_area_highlight"]:
		# Removed: var gs := box(GOLD, Color(0, 0, 0, 0), 7, 0)
		var gs := bar_fill(BAR, 7)   # Modified: C-427
		gs.content_margin_top = 7
		gs.content_margin_bottom = 7
		t.set_stylebox(ga, "HSlider", gs)
	for gi in ["grabber", "grabber_highlight", "grabber_disabled"]:
		t.set_icon(gi, "HSlider", icon("res://assets/art/knob.png", 34))
	for cs in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:   # Added: 설정의 체크 항목이 납작한 파란 버튼처럼 보이던 것 → 짙은 칸
		t.set_stylebox(cs, "CheckBox", box(Color(0.05, 0.06, 0.14, 0.55), Color(1, 1, 1, 0.1), 10, 1))
	for le in ["normal", "focus"]:   # Added: C-239 — 기본 모양 그대로이던 입력 칸
		var lb := box(Color("0e1122"), BORDER if le == "normal" else GOLD, 8, 2)
		lb.set_content_margin_all(12)
		t.set_stylebox(le, "LineEdit", lb)
	t.set_font_size("font_size", "LineEdit", 22)
	t.set_stylebox("panel", "PanelContainer", tex("panel", 12, 10))   # Modified: 픽셀 틀
	var wb := tex("panel", 14, 10)   # Added: 팝업 창(오프라인 보상·소환 결과·전투력 상세) 픽셀 틀 — 제목 줄까지 감싸도록 위로 확장
	# Removed: wb.expand_margin_top = 34
	wb.expand_margin_top = 48   # Modified: C-212 — 제목 줄 높이에 맞춤
	wb.expand_margin_left = 6
	wb.expand_margin_right = 6
	wb.expand_margin_bottom = 6
	t.set_stylebox("embedded_border", "Window", wb)
	t.set_stylebox("embedded_unfocused_border", "Window", wb)
	t.set_color("title_color", "Window", GOLD)
	t.set_constant("title_outline_size", "Window", 4)
	t.set_constant("title_height", "Window", 48)   # Added: C-212 — 창 닫기 X 가 손가락으로 누르기에 너무 작던 것
	for wt in ["Window", "AcceptDialog", "ConfirmationDialog"]:   # Modified: C-554 — "Window" 에만 넣어 실제 창은 기본값 16 으로 나오던 것 (엔진은 창 종류 이름에 값이 없으면 기본 크기를 씀)
		t.set_font_size("title_font_size", wt, 24)   # Modified: C-554 (22)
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
	t.set_stylebox("panel", "AcceptDialog", tex("panel", 12, 10))
	# Modified: C-418 — [받기]·[환생하기]처럼 창에서 가장 중요한 단추가 작던 것 (120x48 → 190x60)
	t.set_constant("buttons_min_height", "AcceptDialog", 60)   # Added: 출시 폴리싱 — 팝업 창 버튼(접속 보상 [받기] 등) 34 → 48px, 모든 창 한곳에서
	t.set_constant("buttons_min_width", "AcceptDialog", 190)
	# Added: C-94 — 세로 스크롤 막대와 내용 사이를 띄움 (칸의 오른쪽 테두리가 막대에 붙던 것). 투명한 왼쪽 테두리로 막대를 좁혀 그림
	for st in [["scroll", Color(0, 0, 0, 0.3)], ["grabber", Color("8f97b3")], ["grabber_highlight", Color("b4bbd2")], ["grabber_pressed", Color("d5daea")]]:
		var bx := StyleBoxFlat.new()
		bx.bg_color = st[1]
		bx.border_color = Color(st[1], 0.0)
		bx.border_width_left = 6
		bx.content_margin_left = 7
		bx.content_margin_right = 7
		t.set_stylebox(st[0], "VScrollBar", bx)
	return t


# 상단 재화 칩: 아이콘 + 값 (PanelContainer 안 HBox). 값 Label 을 돌려준다.
static func chip(parent: Node, icon_path: String) -> Label:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", tex("chip", 8, 4))   # Modified: 픽셀 틀
	parent.add_child(pc)
	var h := HBoxContainer.new()
	pc.add_child(h)
	if icon_path != "":
		var ic := TextureRect.new()
		# Removed: ic.texture = load(icon_path) / NEAREST
		ic.texture = icon(icon_path)   # Modified: 그래픽 개편
		ic.texture_filter = FILTER
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		h.add_child(ic)
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 18)
	h.add_child(l)
	return l
