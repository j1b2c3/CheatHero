# 플레이어용 임시 화면 (수직 슬라이스 1차). 도형·글자만 쓰는 기능 확인용이며, 그림이 들어오면 보기 좋게 다시 꾸민다.
extends Control

var game := PlayerGame.new()
var time_scale := 1.0
var top: Label
var profile_name: Label   # 프로필 이름·VIP 줄
var profile_face: TextureRect
var exp_bar: ProgressBar   # 용사 경험치 막대
var _seen_level := -1
var gold_rate: Label
var _rate_hid := false
var sleep_layer: ColorRect   # 절전 모드 검은 화면 (누르면 해제)
var sleep_label: Label
var _utc_day := -1   # 지금 세션의 UTC 날짜 (자정 넘김 감지)
var _sleep_start := [0.0, 0.0, 0]   # [시작 시각(초), 가진 것, 스테이지, 환생, 승급, 전투력]
var sleep_gain: HBoxContainer
var sleep_clock: Label
var grow_btn: Button   # 성장 가이드 버튼
var promo_row: HBoxContainer   # G-8 — 승급·환생·돌발 이벤트 줄 (빈 줄이면 숨김)
var grow_mult := 1   # G-10 — 성장 배수 (x1/x10/x100/최대=1000000)
var grow_mult_btns: Array = []
var grow_all_btn: Button   # [일괄 강화]
const EQ_SLOTS := [["무기", ["sword", "axe", "bow", "spear", "staff"]], ["투구", ["helmet"]], ["갑옷", ["armor"]], ["장갑", ["gloves"]], ["신발", ["boots"]], ["방패", ["shield"]]]   # G-14 — 장비 착용 칸 (칸마다 가진 것 중 가장 좋은 것)
var eq_slots: Array = []   # G-14 — [아이콘, 글]
var side_btns := {}   # G-6 — 왼쪽 빠른 아이콘 (탭이 숨겨지면 같이 숨김)
var boss_btn: Button   # G-3 — [보스 도전] (막혔을 때)
var boss_auto_btn: CheckButton   # G-3 — 자동 도전
var _open_n := -1   # 지난번에 열려 있던 콘텐츠 수 (개방 알림용)
var _last_ach_seen: Array = []   # 알림 띠용 이전 상태
var _mission_ready := true   # 스킬 발동 상태 (연출 감지용)
var msg_box: PanelContainer   # 안내·공지 글을 담는 시스템 메시지 상자
var battle: Label
var bar: ProgressBar
var battle_view: BattleView
var hint: Label
var quest_label: Label   # 가이드 퀘스트 줄
var quest_btn: Button
var quest_pips: Control
var dshop_names: Array = []
var stat_brks: Array = []   # 공격력·체력 줄의 돌파 막대 [상자, 막대, 글]
var quest_num: Label
var quest_gem: HBoxContainer
var quest_prog: ProgressBar   # 퀘스트 진행 막대
var skill_auto_btn: CheckButton
var comp_sk_btns: Array = []   # 편성 영웅 스킬 버튼 5칸 (전투 화면 왼쪽 아래)
var qh_dot: Panel
var side_dots: Dictionary = {}   # 전투 화면 왼쪽 빠른 아이콘의 빨간 점
var speed_btn: Button
var btn_prestige: Button
var btn_promote: Button
var tabs: TabContainer
var summon_rows := {}
var ad_free_buttons := {}   # 무료 1연·광고 버튼
var ad_buttons := {}
var raid_form_btn: Button   # 레이드 카드의 [편성]
var gift_btn: Button   # 접속 선물 칩
var side_extra: Array = []   # 전투 화면 칩 [절전, 골드 버프, 공격 버프]
var _ev_chips: Array[Button] = []   # [각성, 질풍]
var buff_btns := {}   # 전투 화면 버프 칩 (골드·공격, 남은 시간 / 꺼지면 광고로 켜기)
var mile_bar: Array = []   # 등급 선택권 마일리지 막대
var ad_system := 2   # 고르기 칸 대신 위에서 보고 있는 종류를 따라감
var ticket_btn: Button
var summon_result: Label
var stat_rows: Array = []
var stat_lvs: Array = []   # 능력치 레벨 (이름보다 크게)
var stat_btns: Array = []   # 능력치 강화 버튼 (비용 표시)
var growth_info: Label
var stat_tags: Array = []   # 능력치 줄의 "추천" 딱지
var stat_gains: Array = []   # 능력치 줄 둘째 줄 (오르는 양, 초록)
var stone_bar: Array = []   # 다음 승급까지 승급석
var grow_dg_btn: Button
var shop_info: Label
var shop_buttons: Dictionary = {}
var pkg_rows: Dictionary = {}   # 패키지 id → [카드, 글, 구매 버튼]
var pkg_heads: Dictionary = {}   # 분류 제목
var shop_tab := "추천"
var shop_tab_btns: Array = []
var lim_btn: Button   # 전투 화면 오른쪽 한정 패키지
var _feat := ""   # 상점에 그려 둔 신규 영웅
var pkg_cat: Dictionary = {}   # G-18 — 패키지 id → 분류
var chk_batch: CheckButton
var _vip_seen := -1   # 마지막으로 알린 VIP 단계
var pkg_head_btn: Button   # 페이지 머리 [패키지] 버튼
var set_btn: Button
var _offered := {}   # 이미 띄운 안내
var cheat_info: Label
var custom_won: LineEdit
var custom_days: LineEdit
var _tick := 0.0
const SAVE_PATH := "user://save.json"   # 저장 위치와 자동 저장 간격(실제 60초, 19 문서 2장)
var _autosave := 0.0
var trait_info: Label
var trait_ban: Control
var trait_go: Button
var growth_ban: Control   # 성장 패스 머리 배너
var trait_buttons: Dictionary = {}
var btn_repeat: Button
var step_cards: Array = []   # 특성 강화 단계 보상 [[칸, 지금 값, 다음 단계]]
var repeat_bar: Array = []   # [막대, 글, 이름]
var btn_respec: Button
var step_reset: Button   # 고른 단계 되돌리기
var chk_auto: CheckButton
var chk_batch_cheat: CheckBox
var save_label: Label
var buff_label: Label
var report_label: Label
var report_head: Label   # G-24 — 결과 큰 글
var report_pic: Control
var report_grid: GridContainer   # G-24 — 항목 | 값 표
var event_box: HBoxContainer
var event_card: Control
var quest_card: Control
var _event_sig := ""
var pass_label: Label
var pass_head: Label   # G-22 — 시즌 이름·남은 날 큰 글
var pass_pic: Control
var pass_bar: ProgressBar   # G-22 — 시즌 포인트 막대
var claim_ev_btn: Button
var _gem_hold := false   # 룰렛·주사위가 도는 동안 위쪽 다이아 수를 멈춤
var hero_row: HBoxContainer
var hero_bar: Array = []   # [막대, 글, 이름]
var hero_btn: Button
var btn_demon: Button
var gold_box_btn: Button
var ticker_label: Label
var ach_label: Label
var ach_all_btn: Button
var ach_bar: ProgressBar
var ach_box: GridContainer   # UI-6 — 업적을 한 줄씩 카드로 (장르 업적 목록)
var ach_sig := ""
var ach_got: GridContainer   # 달성한 업적 메달
var weekly_label: Label
var wchest_buttons: Array = []
var race_label: Label   # 주간 처치 레이스
var race_buttons: Array = []
var srace_label: Label   # 주간 소환 레이스 (단추는 race_buttons 뒤에 이어짐)
var sx_pic: Control   # 시즌 교환소 배너와 상품 칸 {id: [칸, 그림들, 남은 수, 버튼]}
var sx_cells := {}
var roulette_btn: Button   # 주간 행운 룰렛
var dice_btn: Button   # 주간 주사위 보드
var rift_pic: Control   # 균열 토벌
var rift_bar: Array
var rift_btn: Button
var rift_bless: Array = []
var wopen_label: Label   # 월드 오픈 이벤트
var wopen_buttons: Array = []
var wopen_box: VBoxContainer
var wopen_bars: Array = []   # [막대, 글]
var bingo_btn: Button
var daily_label: Label
var mission_rows: Array = []   # 일일 미션 줄 [글, 이동 버튼]
const MISSION_GO := {"upg": "성장", "pulls": "소환", "dungeon": "던전", "exp": "도전", "raid": "도전", "tower": "도전", "dshop": "상점", "qh": "@qh", "promo": "성장", "boss": "@battle", "events": "@battle", "kill": "@battle", "mon": "@battle", "record": "성장", "wev": "이벤트", "world": "@battle", "team": "영웅"}   # 새 일일 미션 (@qh = 빠른 사냥 창) / 미션 카운터 → 바로 갈 화면
var wmission_rows: Array = []   # 주간 미션 줄 [글, 이동 버튼]
var claim_all_btn: Button
var chore_btn: Button
var day_pic: Control
var attend_tiles: Array = []   # 출석 7칸
var pass_ui := {}   # 종류(시즌·성장) → 보상표
var trait_rows := {}   # 특성이 있어야 보이는 줄
var chest_buttons: Array = []
var pt_bars: Array = []   # G-17 — 일일·주간 포인트 막대 (상자 줄 위)
var card_msg: Label
var btn_raid: Button
var btn_tower: Button
var team_labels: Dictionary = {}
var next_world_label: Label   # 소환 화면 다음 월드 예고
var next_world_mons: HBoxContainer   # 다음 월드 예고 — 그 월드 몬스터 그림 3개
var next_world_mons_w := 0   # 그림을 그린 월드 (바뀔 때만 다시 만듦)
var finale_box: Control
var finale_bar: ProgressBar
var finale_btn: Button
var _finale_hit := 0   # 맞은 횟수가 늘면 알림
var finale_label: Label
var mail_box: HFlowContainer   # 세로 화면 — 답장 버튼이 다음 줄로 내려가게
var mail_label: Label
var btn_block: Button
var cut_box: HFlowContainer   # 세로 화면 — 건너뛰기 버튼이 다음 줄로
var cut_label: Label
var ending_layer: Control
var world_label: Label
var line_label: Label
var codex_label: Label
var chips: GridContainer   # 전투 화면 왼쪽 위의 접속 선물·버프 칩
var world_cells: Array = []   # 월드 지도 그림 칸 (도감)
var _codex_best := -1
var _codex_world := 0   # 월드 지도 갱신용
var main_area: VBoxContainer   # 메인 화면 (전투 + 메뉴 버튼)
var page_icon: TextureRect   # 메뉴 제목 아이콘
var page_close_btn: Button
var _seen := {}   # 이번에 켠 뒤 열어 본 미션·우편과 그때의 퀘스트 번호 (손은 퀘스트 40개마다 다시 가리킴)
var miss_all_btn: Button
var _closes := 0   # 메뉴를 닫아 본 횟수 (손이 닫기 단추를 가리키는 것은 세 번까지)
var page_big_btn: Button   # [크게]: 전투 화면을 접고 목록을 화면 가득
var page_big := false
const HOME_PAGE := "성장"   # 세로 화면 장르 표준 — 아래 패널은 비지 않고 기본으로 성장 탭
var page_area: VBoxContainer   # 페이지 화면 (뒤로 + 탭 내용)
var page_title: Label
var head_tabs: HBoxContainer
var page_toast: Label
var dim: ColorRect   # 창 뒤 어두운 막
var menu_btns: Dictionary = {}   # 탭 이름 → 메뉴 버튼
var menu_free: Dictionary = {}   # 메뉴 이름 → FREE 딱지 (무료 소환 가능)
var menu_hot: PanelContainer   # 모험 메뉴의 오늘 두 배 던전 [x2 그림]
var menu_dots: Dictionary = {}   # 메뉴 이름 → 빨간 점 (받을 보상 알림)
var mail_btn: Button   # 전투 화면 오른쪽 — 우편함
var mail_dot: Panel
var qh_btn: Button   # 전투 화면 오른쪽 — 빠른 사냥
var dshop_box: GridContainer
var pay_card: Control   # 월간 누적 결제
var pay_label: Label
var pay_btns: Array = []
var pkg_soon := {}   # 분류 → 다 산 상품이 다시 나오는 날 한 줄
var dshop_btns: Array = []   # 일일 상점 버튼
const DEAL_NAMES := {"tk_0": "장비 의뢰서", "tk_2": "동료 모집권", "tk_4": "유물 소환권", "mat_0": "단조석", "mat_2": "영혼석", "mat_3": "펫 먹이", "mat_4": "보석", "cur_gold": "골드", "rune": "룬"}
var deal_box: VBoxContainer   # 오늘의 할인
var deal_btns: Array = []
var dshop_all: Button
var dshop_lbl: Label   # 일일 상점 초기화까지 남은 시간
var chip_gold: Label   # 상단 재화 칩
var chip_gem: Label
var chip_stone: Label
var chip_won: Label


# 세로 화면 창 — 모니터 사용 영역 높이의 90%, 9:16, 가운데 (tests/ui_portrait.gd 가 계산을 확인)
static func window_rect(ur: Rect2i, k := 0.9) -> Rect2i:
	var wh := int(ur.size.y * k)
	var sz := Vector2i(wh * 9 / 16, wh)
	return Rect2i(ur.position + (ur.size - sz) / 2, sz)


static func rect_ok(r: Rect2i, screens: Array) -> bool:   # 기억한 창이 지금 모니터에서 잡아 옮길 수 있는 자리인지 (모니터를 뺐을 때)
	return r.size.x >= 200 and screens.any(func(s: Rect2i): return s.has_point(r.position + Vector2i(r.size.x / 2, 8)) and r.size.y <= s.size.y)


var _win_was := Rect2i()   # 마지막으로 저장한 창 자리


func _win_open() -> void:   # 지난번에 둔 자리와 크기로
	var c := ConfigFile.new()
	c.load(SETTINGS_PATH)
	_win_was = c.get_value("video", "rect", Rect2i())
	var ok := rect_ok(_win_was, range(DisplayServer.get_screen_count()).map(func(i): return DisplayServer.screen_get_usable_rect(i)))
	var wr := _win_was if ok else window_rect(DisplayServer.screen_get_usable_rect())
	DisplayServer.window_set_size(wr.size)
	DisplayServer.window_set_position(wr.position)


func _win_save() -> void:
	var r := Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size())
	if r != _win_was and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED and not OS.has_feature("mobile"):
		_win_was = r
		_cfg_save("video", "rect", r)
		_win_boot(r).save("user://window.cfg")


static func _win_boot(r: Rect2i) -> ConfigFile:   # 엔진이 창을 만들기 전에 읽는 값 (project.godot 의 project_settings_override). 없으면 메인 모니터에 떴다가 옮겨 감
	var c := ConfigFile.new()
	c.set_value("display", "window/size/initial_position_type", 0)
	c.set_value("display", "window/size/initial_position", r.position)
	c.set_value("display", "window/size/window_width_override", r.size.x)
	c.set_value("display", "window/size/window_height_override", r.size.y)
	return c


func _win_size(k: float) -> void:   # 지금 있는 모니터 높이의 k 만큼. 창은 화면 안에
	_set_full(false)
	var ur := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var sz := window_rect(ur, k).size
	DisplayServer.window_set_size(sz)
	DisplayServer.window_set_position(DisplayServer.window_get_position().clamp(ur.position + Vector2i(0, 32), ur.end - sz))


var win_btns := {}   # 창 크기 단추 → 모니터 높이의 몇 배


func _win_mark() -> void:   # 지금 창과 같은 크기의 단추를 켬
	var ur := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	for b in win_btns:
		_set_tab_on(b, absi(window_rect(ur, win_btns[b]).size.y - get_window().size.y) <= 4)


var back_bg: TextureRect
var side_bg: TextureRect   # 가로로 넓은 창·전체 화면의 양옆


var safe_root: Control   # 상단 줄·화면·하단 메뉴가 담긴 상자


func _safe_fit() -> void:   # 휴대폰 카메라 구멍(노치)과 아래 제스처 막대에 이름·재화 줄, 메뉴가 가리지 않게
	if OS.has_feature("mobile"):
		_safe_pad(DisplayServer.get_display_safe_area(), DisplayServer.screen_get_size())


func _safe_pad(sa: Rect2i, scr: Vector2i) -> void:
	var k := size.y / maxf(scr.y, 1.0)
	safe_root.offset_top = 12.0 + maxf(sa.position.y, 0.0) * k
	safe_root.offset_bottom = -12.0 - maxf(scr.y - sa.end.y, 0.0) * k


func _wide_fit() -> void:
	var win := get_window()
	var base := Vector2(win.content_scale_size)
	var wide: bool = win.size.x * base.y > win.size.y * base.x * 1.02
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if wide else Window.CONTENT_SCALE_ASPECT_KEEP_WIDTH
	anchor_left = 0.5 if wide else 0.0
	anchor_right = 0.5 if wide else 1.0
	offset_left = -base.x / 2.0 if wide else 0.0
	offset_right = base.x / 2.0 if wide else 0.0
	if side_bg == null:
		var cl := CanvasLayer.new()
		cl.layer = -1
		add_child(cl)
		side_bg = TextureRect.new()
		side_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		side_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		side_bg.modulate = Color(0.4, 0.4, 0.5)
		side_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		side_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		cl.add_child(side_bg)
	side_bg.visible = wide


func _ready() -> void:
	var lcfg := ConfigFile.new()
	lcfg.load(SETTINGS_PATH)
	Lang.use(str(lcfg.get_value("game", "lang", Lang.first())) if get_tree().get_script() == null else "en" if "en" in OS.get_cmdline_user_args() else "ko")   # 점검은 내 설정과 상관없이 한국어, `-- en` 이면 영어
	if get_tree().get_script() == null and not Engine.is_embedded_in_editor():
		_own()
		_win_open()
	get_tree().node_added.connect(func(n: Node):
		if n.has_meta("hooked"):
			return
		if n is AcceptDialog:
			_gold_ok.call_deferred(n)
			if n is ConfirmationDialog:
				n.get_cancel_button().theme_type_variation = "SubButton"
			n.visibility_changed.connect(func():
				if not n.visible:
					n.queue_free()
					return
				for c in n.get_children(true):   # 창 내용이 떠오르며 열림 (바탕 판은 그대로)
					if c is Control and not c is Panel:
						_slide_in(c))
		if n is Window:
			n.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			n.msaa_2d = get_viewport().msaa_2d   # 창 안의 빛살·룰렛 같은 도형도 본 화면처럼 가장자리를 매끈하게
			if n is AcceptDialog and n.ok_button_text == "닫기":   # 닫기는 어느 창이나 오른쪽 위 X 하나로
				n.get_ok_button().hide()
			if n is AcceptDialog and n.dialog_text != "":
				var tl: Label = n.get_label()
				tl.custom_minimum_size = Vector2(440, 120)
				tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				tl.add_theme_font_size_override("font_size", 24)
			n.set_meta("hooked", true)
			n.size_changed.connect(_crisp.bind(n), CONNECT_DEFERRED)
			n.visibility_changed.connect(_crisp.bind(n), CONNECT_DEFERRED)
		elif n.get_class() == "Button":
			n.set_meta("hooked", true)
			var bar := n.get_parent() as HBoxContainer   # 창 아래 단추 글자
			if bar != null and bar.get_parent() is AcceptDialog and bar == (bar.get_parent() as AcceptDialog).get_ok_button().get_parent() and not n.has_theme_font_size_override("font_size"):
				n.add_theme_font_size_override("font_size", 20)
			n.draw.connect(_hug.bind(n))
			n.button_down.connect(_ease_in.bind(n, Vector2(0.92, 0.92), Vector2.ZERO, 0.18))   # 눌리는 느낌
		elif n is BaseButton:
			n.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if n is BaseButton and n.get_window() == get_window():
			n.focus_mode = Control.FOCUS_NONE   # 누른 단추가 골라진 채 남아 Enter 에 다시 눌리지 않게 (창 안은 Enter 로 확인)
		if n is ScrollContainer:
			n.scroll_deadzone = 12   # 누르다 손이 조금 흔들린 것은 끌기로 보지 않음
		elif n is Control and n.mouse_filter == Control.MOUSE_FILTER_STOP and not (n is Range or n is LineEdit or n is TextEdit):
			var up := n.get_parent()   # 목록 안의 칸과 단추를 잡고 끌어도 목록이 움직이게 (단추 속 단추는 겉 단추까지 눌리므로 그대로)
			while up != null and not (up is BaseButton or up is ScrollContainer or up is Window):
				up = up.get_parent()
			if up is ScrollContainer:
				n.mouse_filter = Control.MOUSE_FILTER_PASS)
	if not OS.has_feature("mobile"):
		Input.emulate_touch_from_mouse = true   # 엔진의 목록은 손가락으로만 끌림. PC 마우스로도 끌리게
	get_window().size_changed.connect(func():
		for w in get_window().find_children("*", "Window", true, false):
			_crisp(w), CONNECT_DEFERRED)
	get_tree().quit_on_go_back = false   # 출시 폴리싱 — 뒤로 가기는 _notification 에서 처리 (기본값은 곧바로 종료)
	_mute()
	if AudioServer.get_bus_effect_count(0) == 0:   # 전투 전체 -24 → -20 LUFS (휴대용 기기 권장 -18±2). 겹친 소리가 깨지지 않게 리미터 안에서 키움
		var lim := AudioEffectHardLimiter.new()
		lim.pre_gain_db = 2.5
		AudioServer.add_bus_effect(0, lim)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	add_child(root)
	safe_root = root
	resized.connect(_safe_fit)
	resized.connect(func():
		if battle_view != null:
			battle_view.custom_minimum_size.y = battle_h(size.y))
	_safe_fit()
	theme = UiTheme.make()   # 전체 테마 (남색 + 금색)
	get_window().size_changed.connect(_wide_fit)
	_wide_fit()
	get_window().title = "돈무한 모험단 키우기"
	var bgp := TextureRect.new()   # 지금 월드 배경을 흐리고 어둡게
	bgp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bgp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bgp.modulate = Color(0.3, 0.3, 0.38)
	back_bg = bgp
	bgp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bgp)
	move_child(bgp, 0)
	var dim_layer := CanvasLayer.new()
	dim_layer.layer = 100
	add_child(dim_layer)
	dim = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.visible = false
	dim_layer.add_child(dim)
	var topbar := HBoxContainer.new()   # 상단 재화 칩
	topbar.add_theme_constant_override("separation", 8)
	root.add_child(topbar)
	# 프로필 (장르 공통 왼쪽 위 — 초상화 틀 + 이름·VIP + 일차·환생)
	var face := PanelContainer.new()
	face.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 4, 4))
	topbar.add_child(face)
	var ft := TextureRect.new()
	profile_face = ft
	ft.texture_filter = UiTheme.FILTER
	ft.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ft.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ft.custom_minimum_size = Vector2(48, 36)
	face.add_child(ft)
	ft.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.mouse_filter = Control.MOUSE_FILTER_STOP
	face.gui_input.connect(func(ev: InputEvent):   # 초상화를 누르면 캐릭터 정보 (장르 공통)
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_show_cp_detail())
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 0)
	topbar.add_child(pv)
	profile_name = Label.new()
	profile_name.add_theme_font_size_override("font_size", 18)
	profile_name.add_theme_color_override("font_color", UiTheme.GOLD)
	profile_name.mouse_filter = Control.MOUSE_FILTER_STOP   # 이름 눌러 닉네임 바꾸기
	profile_name.tooltip_text = "눌러서 이름 바꾸기"
	profile_name.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_rename())
	pv.add_child(profile_name)
	exp_bar = _pbar()   # 경험치 막대 (이름 아래 얇게)
	exp_bar.custom_minimum_size = Vector2(170, 6)
	exp_bar.show_percentage = false
	exp_bar.max_value = 1.0
	var eb_fill := UiTheme.bar_fill(Color("6cd96c"), 4)
	exp_bar.add_theme_stylebox_override("fill", eb_fill)
	pv.add_child(exp_bar)
	top = Label.new()
	top.add_theme_font_size_override("font_size", 16)
	top.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	pv.add_child(top)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(sp)
	chip_gold = UiTheme.chip(topbar, "res://assets/icons/cur_gold.png")
	gold_rate = Label.new()   # 분당 골드 (방치 효율)
	gold_rate.add_theme_font_size_override("font_size", 16)
	gold_rate.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
	chip_gold.get_parent().add_child(gold_rate)
	chip_gem = UiTheme.chip(topbar, "res://assets/icons/cur_gem.png")
	var gp: Control = chip_gem.get_parent().get_parent()   # 다이아 칸을 누르면 다이아 상점
	gp.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	gp.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_open_page("상점")
			_shop_go("다이아"))
	var gpl := Label.new()
	gpl.text = "+"
	gpl.add_theme_font_size_override("font_size", 24)
	gpl.add_theme_constant_override("outline_size", 8)
	gpl.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.12))
	gpl.position = Vector2(12, 4)   # 그림 위에 겹쳐 폭을 쓰지 않음
	gpl.add_theme_color_override("font_color", UiTheme.GOLD)
	chip_gem.get_parent().get_child(0).add_child(gpl)
	chip_stone = UiTheme.chip(topbar, "res://assets/icons/cur_stone.png")
	chip_won = UiTheme.chip(topbar, "res://assets/icons/cur_won.png")
	chip_won.get_parent().get_parent().visible = false   # 재설계 — V₩(치트 충전 화폐) 칩 숨김
	main_area = VBoxContainer.new()
	main_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(main_area)
	_build_battle(main_area)
	page_area = VBoxContainer.new()
	page_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_area.visible = false
	root.add_child(page_area)
	var head := HBoxContainer.new()
	page_area.add_child(head)
	page_icon = TextureRect.new()   # 전체 화면 메뉴 제목 옆에 그 메뉴 아이콘
	page_icon.custom_minimum_size = Vector2(46, 46)
	page_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	page_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(page_icon)
	page_title = Label.new()
	page_title.add_theme_font_size_override("font_size", 24)
	page_title.add_theme_font_override("font", UiTheme.disp())
	page_title.add_theme_color_override("font_color", UiTheme.GOLD)
	head.add_child(page_title)
	head_tabs = HBoxContainer.new()
	head.add_child(head_tabs)
	get_window().window_input.connect(func(ev):
		_touch_ms = Time.get_ticks_msec()   # 자동 절전
		_mouse_back(ev))
	page_toast = Label.new()   # 강화 성공 같은 알림 (전투 화면이 가려져 있을 때)
	page_toast.add_theme_color_override("font_color", UiTheme.GOLD)
	page_toast.add_theme_font_size_override("font_size", 18)
	head.add_child(page_toast)
	page_toast.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_toast.clip_text = true
	page_toast.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var ptm := StyleBoxEmpty.new()
	ptm.content_margin_left = 22
	ptm.content_margin_right = 14
	page_toast.add_theme_stylebox_override("normal", ptm)
	page_toast.custom_minimum_size.y = 36   # 글칸 밖은 잘리므로 테두리 높이만큼
	page_toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var ptb := Panel.new()
	var pts := StyleBoxFlat.new()
	pts.bg_color = Color(0.1, 0.12, 0.25)
	pts.border_color = Color(1.0, 0.8, 0.3)
	pts.set_border_width_all(2)
	pts.set_corner_radius_all(18)
	ptb.add_theme_stylebox_override("panel", pts)
	ptb.show_behind_parent = true
	ptb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_toast.add_child(ptb)
	page_toast.draw.connect(func():
		ptb.visible = page_toast.text != ""
		var ptw := page_toast.get_theme_font("font").get_string_size(Lang.s(page_toast.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		ptb.position = Vector2(8, page_toast.size.y / 2.0 - 18.0)
		ptb.size = Vector2(minf(ptw + 28.0, page_toast.size.x - 8.0), 36))
	pkg_head_btn = _btn(head, "패키지", func(): _vip_popup() if page_title.text == "상점" else _menu_packages())

	for hb in [btn_promote, btn_prestige]:
		hb.reparent(head)
		head.move_child(hb, pkg_head_btn.get_index())
	set_btn = _btn(head, "", func(): _open_page("설정"))   # 첫 화면에서 바로 여는 설정
	set_btn.icon = UiTheme.icon("res://assets/icons/tab_설정.png", 30)
	page_big_btn = _btn(head, "크게", func():
		page_big = not page_big
		_cfg_save("view", "page_big", page_big)   # 다음에 켤 때도 고른 크기로
		_layout_page(true))
	page_close_btn = _btn(head, "", func(): _close_page())
	for hb2 in [pkg_head_btn, set_btn, page_big_btn, page_close_btn]:
		hb2.theme_type_variation = "SubButton"
	for hb2 in [set_btn, page_big_btn, page_close_btn]:
		hb2.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hb2.custom_minimum_size = Vector2(64, 56)
	tabs = TabContainer.new()
	tabs.tabs_visible = false
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_summon()
	_build_growth()
	_build_dungeons()   # 던전 탭 (재화 던전 3종)
	_build_enhance()   # 강화 탭 (종류 × 레벨·각성·초월)
	_build_options()   # 옵션 탭 (전용 장비·옵션 3칸)
	_build_shop()
	_build_traits()
	_build_cheat()
	_build_daily()
	_build_ach()
	_build_pass()
	_build_contents()
	_build_codex()
	_build_info()   # 정보 탭 (확률 공개)
	_build_report()
	_build_settings()
	_build_system_pages()   # 장비·스킬·영웅·펫·유물 전용 페이지
	_wrap_tabs_scroll()   # 긴 탭은 스크롤
	var smp: Control = tabs.get_node("소환")
	smp.resized.connect(func(): if smp.is_visible_in_tree(): _fit_summon())
	_build_groups()   # 비슷한 페이지를 한 메뉴로 묶음 (모험·미션·기록·일괄)
	page_area.add_child(tabs)
	var rim := UiTheme.tex("panel_rim")
	var coin := UiTheme.icon("res://assets/icons/cur_gold.png", 26)
	tabs.draw.connect(func():
		rim.draw(tabs.get_canvas_item(), Rect2(Vector2.ZERO, tabs.size))
		var c := Vector2(tabs.size.x / 2.0, 3.0)   # 위쪽 가운데 금화 장식
		for sd: float in [-1.0, 1.0]:
			for w: Array in [[70.0, 5.0, Color("5a3a10")], [66.0, 3.0, Color("ffd98a")]]:
				tabs.draw_colored_polygon(PackedVector2Array([c + Vector2(sd * 8.0, -w[1]), c + Vector2(sd * w[0], 0), c + Vector2(sd * 8.0, w[1])]), w[2])
		tabs.draw_circle(c, 15.0, Color("5a3a10"))
		tabs.draw_texture_rect(coin, Rect2(c - Vector2(13, 13), Vector2(26, 26)), false))
	_fit_portrait(tabs)   # 세로 화면(720) — 가로 1280 기준으로 만든 긴 글을 줄바꿈
	_build_menu()   # 메인 화면 메뉴 버튼 격자
	if _reopen != "":
		_open_page.call_deferred(_reopen)
	else:   # 시작하면 전투가 화면 전체
		_close_page.call_deferred()
	_reopen = ""
	var was := []
	if game.load_from(SAVE_PATH, func(): was.append_array(_purse())):   # 시작할 때 이어하기
		if game.loops > 0:   # 환생한 뒤엔 1레벨이 +0.01% 라 하나씩 누를 일이 없음 → [최대]로 시작
			grow_mult_btns[-1].pressed.emit()
		var sw := _swept(was)
		if game.offline_msg != "" and not (sw.is_empty() and _offline_brief()):   # 오프라인 보상 팝업 (장르 공통 '자리 비운 동안' 카드)
			_offline_popup(sw)
			if Daily.attend_ready(game):   # 접속 보상 창을 닫으면 출석판이 이어서 뜸
				_attend_wait = true
		elif Daily.attend_ready(game):
			if game.quest_idx > 1 or game.loops > 0:
				_attend_popup()
			else:
				_attend_wait = true
	elif FileAccess.file_exists(SAVE_PATH + ".bad") and FileAccess.file_exists(SAVE_PATH):   # 백업까지 상함: 말없이 새 게임이 되지 않게
		var bad := AcceptDialog.new()
		bad.title = "기록 손상"
		bad.dialog_text = "저장된 기록을 읽지 못했습니다.\n이전 코드가 있으면 설정에서 되살릴 수 있습니다."
		bad.ok_button_text = "확인"
		add_child(bad)
		bad.popup_centered.call_deferred()
	game.batch_cheat = false
	game.auto_cheat_days = false
	_start_bgm()   # 배경 음악
	_ready_done = true   # 불러오기까지 끝나야 자동 저장 허용
	_refresh()


func _swept(was: Array) -> Array:   # 지난 날 소탕으로 늘어난 것 (방치 보상 몫은 뺌)
	var out := []
	var now := _purse()
	for i in range(mini(was.size(), now.size())):
		var k: String = now[i][0][0]
		var d: float = now[i][1] - was[i][1] - (game.offline_gold if k == "cur_gold" else game.offline_gems + game.exp_news if k == "cur_gem" else game.offline_items[2] + game.exp_mats[5] if k == "rune" else 0.0)
		if d >= 1.0 and k in ["cur_stone", "cur_gem", "cur_gold", "rune"]:   # 재료 열 가지까지 다 적지 않음
			out.append([now[i][0], d])
	return out


func _offline_brief() -> bool:   # 메신저 답장만 하고 온 사이에는 창 대신 알림 한 줄
	if game.offline_span[0] >= SLEEP_SHOW:
		return false
	game.idle_news += game.offline_gems * (2.0 if Ads.skip(game) else 1.0)
	if Ads.skip(game):
		game.double_offline()
	game.offline_gold = 0.0
	game.offline_gems = 0.0
	game.offline_items = [0.0, 0.0, 0.0]
	return true


func _offline_popup(swept := [], slept := []) -> ConfirmationDialog:
		var dlg := ConfirmationDialog.new()   # [받기] / [2배 받기] (상용 접속 보상 창)
		dlg.title = "방치 보상"
		var sp: Array = game.offline_span.duplicate()   # 방치 한도 막대 (상용 공통 "최대 ○시간 중")
		var fill := int(round(10.0 * float(sp[0]) / maxf(float(sp[1]), 1.0)))
		var gauge := "%s / %d시간" % [PlayerGame.fmt_time(float(sp[0])), int(float(sp[1]) / 3600.0)]
		if fill >= 10:
			gauge = PlayerGame.fmt_time(float(sp[0]))
		if fill >= 10:
			gauge += "   방치 한도 도달"
		var ovb := VBoxContainer.new()   # 받은 골드를 아이콘 카드로 크게 + 아래에 요약·한도 막대 (구매 완료 창과 같은 모양)
		dlg.add_child(ovb)
		var opic := Control.new()
		opic.custom_minimum_size = Vector2(600, 240)
		opic.clip_contents = true
		opic.draw.connect(func(): _team_draw(opic, opic.size))
		var subs := Mailbox.take_subs(game)
		opic.visible = [slept.is_empty(), swept.is_empty(), game.exp_news < 1.0, subs.is_empty()].count(false) < 3   # 세 칸이 다 있으면 창이 화면보다 커짐
		ovb.add_child(opic)
		if not subs.is_empty():   # 산 월정액의 오늘 몫
			var sbl := Label.new()
			var sleft: int = subs.map(func(q): return q[2]).min()
			sbl.text = "월정액   " + ("%d일 남음" % sleft if sleft > 0 else "오늘 끝")
			sbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sbl.add_theme_color_override("font_color", UiTheme.GOLD)
			ovb.add_child(sbl)
			_gain_cards(ovb, subs.map(func(q): return [["cur_gem"], q[1]]), 56)
		var own := Ads.skip(game)
		var om := 2.0 if own else 1.0
		var oit := [[["cur_gold"], game.offline_gold * om]]   # 보상 칸 공용
		if game.offline_gems > 0.0:
			oit.append([["cur_gem"], game.offline_gems * om])
		oit.append_array(game.idle_cards(game.offline_items, om))
		if own:
			game.double_offline()
		_gain_cards(ovb, oit, 84)
		var obar := _pbar()   # 네모 글자 게이지 → 막대
		obar.max_value = 1.0
		obar.step = 0.001
		obar.value = float(sp[0]) / maxf(float(sp[1]), 1.0)
		obar.show_percentage = false
		obar.custom_minimum_size = Vector2(0, 18)
		ovb.add_child(obar)
		var otl := Label.new()
		otl.text = gauge
		otl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		otl.custom_minimum_size = Vector2(560, 0)
		otl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ovb.add_child(otl)
		for part in [["절전", slept], ["소탕", swept]]:   # 비우기 전 절전 화면에서 번 것, 말없이 들어오던 지난 날 소탕 보상
			if part[1].is_empty():
				continue
			var swl := Label.new()
			swl.text = part[0]
			swl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			swl.add_theme_color_override("font_color", UiTheme.GOLD)
			ovb.add_child(swl)
			_gain_cards(ovb, part[1], 40)
		if game.exp_news >= 1.0:   # 비운 동안 돌아온 원정대
			var exl := Label.new()
			exl.text = "원정"
			exl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			exl.add_theme_color_override("font_color", UiTheme.GOLD)
			ovb.add_child(exl)
			_gain_cards(ovb, game.exp_cards(), 40)
		dlg.cancel_button_text = "받기"
		dlg.ok_button_text = "받기" if own else "광고 보고 2배 ▶"
		dlg.get_cancel_button().visible = not own
		var seen := [game.offline_gold, game.offline_gems, game.offline_items]
		dlg.canceled.connect(func():   # 1배로 받음: 이 창에 보인 만큼만 비움. 그사이 더 쌓인 몫은 다음 창에
			if game.offline_gold > 0.0:
				game.offline_gold -= seen[0]
				game.offline_gems -= seen[1]
				game.offline_items = range(3).map(func(i): return game.offline_items[i] - seen[2][i])
				game.offline_span = [maxf(game.offline_span[0] - sp[0], 0.0), sp[1]])
		dlg.confirmed.connect(func():
			if own:   # 이미 2배로 들어옴
				_sfx("reward")
				return
			_ad.call_deferred(func():
				var o2: Array = [[["cur_gold"], game.offline_gold * 2.0], [["cur_gem"], game.offline_gems * 2.0]].filter(func(x): return x[1] > 0.0)
				o2.append_array(game.idle_cards(game.offline_items, 2.0))
				game.double_offline()
				_gain_popup.call_deferred("2배 보상", o2)
				_refresh()))
		dlg.visibility_changed.connect(func():   # 받은 재료로 바로 강해지게
			if not dlg.visible:
				_enh_wait = true)
		add_child(dlg)
		dlg.popup_centered()
		return dlg


func _open_enhance() -> void:   # 목록이 아니라 [모두 강화]가 있는 탭
	_open_page("장비")
	enh_titles[0].pressed.emit()


# 강화 반응 — 실제로 오른 만큼(n>0)만 그 줄을 초록으로 번쩍 후 원래 색 (상용 공통)
func _flash_if(c: CanvasItem, n: int) -> void:
	if n <= 0:
		return
	c.modulate = Color(0.5, 1.6, 0.5)
	create_tween().tween_property(c, "modulate", Color.WHITE, 0.35)


# 꾹 누르기 연속 실행 — 0.4초 누르고 있으면 0.08초마다 다시 누름 (상용 공통 "꾹 눌러 연속 강화")
# 지금 누를 만한 버튼은 금색 버튼으로
func _gold_ok(d: AcceptDialog) -> void:   # [닫기]·[확인]뿐인 창은 그대로, 덧붙인 버튼(다시 소환·모두 받기 …)이 있으면 그 버튼
	if d.has_meta("warn"):   # 되돌릴 수 없는 일은 금색으로 권하지 않음
		return
	var pick := d.get_ok_button()
	if pick.theme_type_variation == "SubButton":   # 다른 단추를 이미 권함
		return
	if d.ok_button_text in ["닫기", "확인", "나중에"]:
		var more := pick.get_parent().get_children().filter(func(x): return x is Button and x != pick and x.visible and not x.disabled and not x.has_meta("plain") and not (d is ConfirmationDialog and x == d.get_cancel_button()))   # plain: 권하지 않는 버튼
		if more.is_empty() and d.ok_button_text != "확인":
			return
		if not more.is_empty():
			pick.theme_type_variation = "SubButton"   # 닫기만 하는 단추
			pick = more[-1]
	_hl(pick, true)


# 안에 띄운 창은 720 기준 크기로 그린 뒤 화면 비율로 늘이거나 줄여 흐려짐 → 처음부터 실제 화면 크기로 그림 (입력 좌표는 그대로)
func _crisp(w) -> void:   # 창이 이미 닫혀 없어졌을 수 있어 형을 적지 않음
	if not is_instance_valid(w) or not w.visible or not w.is_embedded():
		return
	var k := get_window().get_final_transform().get_scale() * 2.0   # 두 배로 그려 줄임 (창 자리가 화면 점과 어긋나면 작은 글자가 번짐)
	if k.x > 2.5:
		k /= 2.0   # 화면이 크면 한 배로 충분
	w.oversampling_override = k.x
	var px := Vector2i((Vector2(w.size) * k).ceil())
	RenderingServer.viewport_set_size(w.get_viewport_rid(), px.x, px.y)
	RenderingServer.viewport_set_global_canvas_transform(w.get_viewport_rid(), Transform2D().scaled(Vector2(px) / Vector2(w.size)))


const HUG := ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color", "icon_focus_color", "icon_disabled_color"]


func _ease_in(c: Control, from_scale: Vector2, from_at: Vector2, sec: float) -> void:   # 자리는 그대로 두고 모양만 움직여 제자리로
	c.offset_transform_enabled = true
	c.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	var tw := c.create_tween().set_parallel().set_trans(Tween.TRANS_BACK if from_at == Vector2.ZERO else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "offset_transform_scale", Vector2.ONE, sec).from(from_scale)
	tw.tween_property(c, "offset_transform_position", Vector2.ZERO, sec).from(from_at)


func _slide_in(c: Control) -> void:   # 새로 연 화면은 살짝 아래에서 떠오름
	_ease_in(c, Vector2.ONE, Vector2(0, 18), 0.16)
	c.create_tween().tween_property(c, "modulate:a", 1.0, 0.16).from(0.0)


func _hug(b: Button) -> void:
	b.mouse_default_cursor_shape = Control.CURSOR_ARROW if b.disabled else Control.CURSOR_POINTING_HAND
	var on := b.icon != null and b.text != "" and b.alignment == HORIZONTAL_ALIGNMENT_CENTER and b.icon_alignment == HORIZONTAL_ALIGNMENT_LEFT and not b.expand_icon and b.autowrap_mode == TextServer.AUTOWRAP_OFF
	if on != b.has_meta("hug"):   # 엔진이 그리는 그림은 투명하게 (자리는 그대로 차지)
		if on:
			b.set_meta("hug", HUG.map(func(k): return b.get_theme_color(k) if b.has_theme_color_override(k) else null))
			for k in HUG:
				b.add_theme_color_override(k, Color.TRANSPARENT)
		else:
			var old: Array = b.get_meta("hug")
			b.remove_meta("hug")
			for i in range(HUG.size()):
				if old[i] == null:
					b.remove_theme_color_override(HUG[i])
				else:
					b.add_theme_color_override(HUG[i], old[i])
		b.queue_redraw.call_deferred()   # 그리는 도중 바꾼 색은 다음 그리기부터 (바로 부르면 무시됨)
		return
	if not on:
		return
	var sb := b.get_theme_stylebox("disabled" if b.disabled else "normal")
	var isz := b.icon.get_size()
	var mx := b.get_theme_constant("icon_max_width")
	if mx > 0 and isz.x > mx:
		isz *= mx / isz.x
	var tw := b.get_theme_font("font").get_multiline_string_size(Lang.s(b.text), HORIZONTAL_ALIGNMENT_CENTER, -1, b.get_theme_font_size("font_size")).x
	var x := sb.get_margin(SIDE_LEFT) + maxf(0.0, (b.size.x - sb.get_minimum_size().x - isz.x - b.get_theme_constant("h_separation") - tw) / 2.0)
	var y := sb.get_margin(SIDE_TOP) + (b.size.y - sb.get_minimum_size().y - isz.y) / 2.0
	b.draw_texture_rect(b.icon, Rect2(Vector2(x, y), isz), false, Color(1, 1, 1, 0.45) if b.disabled and not b.get_meta("poor", false) else Color.WHITE)


func _hl(b: Button, on: bool) -> void:
	if b.get_meta("hl", false) == on:
		return
	b.set_meta("hl", on)
	if b.has_node("gain"):   # 금색 위의 초록 글은 안 읽힘
		(b.get_node("gain") as Label).add_theme_color_override("font_color", Color.WHITE if on else Color("7dff8a"))
	if b.theme_type_variation == "PayButton":
		return
	if on:   # 금색 위의 금색 글자는 안 읽힘
		b.add_theme_color_override("font_color", Color.WHITE)
		b.add_theme_color_override("font_outline_color", Color("6b3208"))
		b.add_theme_constant_override("outline_size", 5)
	else:
		b.remove_theme_color_override("font_color")
		b.remove_theme_color_override("font_outline_color")
		b.remove_theme_constant_override("outline_size")
	for st in ["normal", "hover"]:
		if on:
			b.add_theme_stylebox_override(st, UiTheme.tex("btn_gold"))
		else:
			b.remove_theme_stylebox_override(st)


func _maxed(b: Button, on: bool) -> void:   # 끝까지 올린 칸은 금테 (재료가 모자란 회색 칸과 구별)
	if b.get_meta("mx", false) == on:
		return
	b.set_meta("mx", on)
	if on:
		b.add_theme_stylebox_override("disabled", UiTheme.box(Color("2a3058"), Color("a8843e"), 10, 1))
		b.add_theme_color_override("font_disabled_color", Color("ffe2a0"))
		b.add_theme_color_override("icon_disabled_color", Color.WHITE)
	else:
		for q in ["font_disabled_color", "icon_disabled_color"]:
			b.remove_theme_color_override(q)
		b.remove_theme_stylebox_override("disabled")


func _hold_repeat(b: Button) -> void:
	var t := Timer.new()
	b.add_child(t)
	b.button_down.connect(func(): t.start(0.4))
	b.button_up.connect(func(): t.stop())
	t.timeout.connect(func():
		if b.disabled or not b.is_pressed() or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):   # 골드가 떨어져 꺼지거나, 목록을 끌거나, 누르는 도중 창이 떠서 그 위에서 떼면 button_up 이 안 옴
			t.stop()
			return
		if t.wait_time > 0.1:
			t.start(0.08)
		b.pressed.emit())


# 멈춘 그림 한 장이던 엔딩: 지나온 열 월드와 보스가 스쳐 가고(누르면 건너뜀), 일행이 하나씩 나타나며 꽃잎이 날림
func _ending_show(row: Control, head: Control, info: Control) -> void:
	head.modulate.a = 0.0   # 월드 이름과 겹치지 않게 지나온 월드가 사라진 뒤에
	var gt := GradientTexture2D.new()   # 꽃잎 한 장
	gt.gradient = Gradient.new()
	gt.gradient.colors = PackedColorArray([Color("ffe3ee"), Color("ff9fc4"), Color("ff9fc400")])
	gt.gradient.offsets = PackedFloat32Array([0.0, 0.85, 1.0])
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 18
	gt.height = 11
	var pt := CPUParticles2D.new()
	pt.texture = gt
	pt.amount = 46
	pt.lifetime = 11.0
	pt.preprocess = 11.0
	pt.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pt.emission_rect_extents = Vector2(size.x * 0.7, 10)
	pt.position = Vector2(size.x * 0.35, -20)
	pt.direction = Vector2(0.35, 1.0)
	pt.spread = 18.0
	pt.gravity = Vector2(4, 6)
	pt.initial_velocity_min = 70.0
	pt.initial_velocity_max = 130.0
	pt.angular_velocity_min = -110.0
	pt.angular_velocity_max = 110.0
	pt.angle_max = 360.0
	pt.scale_amount_min = 0.6
	pt.scale_amount_max = 1.3
	ending_layer.add_child(pt)
	var past := TextureRect.new()
	past.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	past.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	past.set_anchors_preset(Control.PRESET_FULL_RECT)
	past.texture = UiTheme.backdrop(1)
	ending_layer.add_child(past)
	var foe := TextureRect.new()
	foe.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foe.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foe.set_anchors_preset(Control.PRESET_FULL_RECT)
	foe.anchor_left = 0.12
	foe.anchor_right = 0.88
	foe.anchor_top = 0.36
	foe.anchor_bottom = 0.72
	past.add_child(foe)
	var nm := Label.new()
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.anchor_right = 1.0
	nm.anchor_top = 0.2
	nm.add_theme_font_size_override("font_size", 44)
	nm.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.12))
	nm.add_theme_constant_override("outline_size", 12)
	past.add_child(nm)
	var tw := create_tween()
	for w in range(1, Formulas.WORLDS + 1):
		tw.tween_callback(func():
			past.texture = UiTheme.backdrop(w)
			foe.texture = UiTheme.sprite("boss_%d" % w)
			nm.text = WorldData.world_name(w))
		tw.tween_property(past, "self_modulate", Color.WHITE, 0.18).from(Color(0.1, 0.1, 0.2))
		tw.parallel().tween_property(foe, "modulate:a", 1.0, 0.18).from(0.0)
		tw.tween_interval(0.62)
	tw.tween_callback(_sfx.bind("tier"))
	tw.tween_property(past, "modulate:a", 0.0, 0.9)
	tw.tween_callback(past.queue_free)
	tw.tween_property(head, "modulate:a", 1.0, 0.4)
	for c in row.get_children():
		c.modulate.a = 0.0
		tw.tween_property(c, "modulate:a", 1.0, 0.35)
	info.modulate.a = 0.0
	tw.tween_property(info, "modulate:a", 1.0, 0.5)
	past.gui_input.connect(func(e: InputEvent): if e is InputEventMouseButton and e.pressed: tw.custom_step(60.0))


func _ending_on() -> void:   # 엔딩: 평화를 되찾은 초원에 함께 싸운 영웅, 기록 셋
	ending_layer = TextureRect.new()
	ending_layer.texture = UiTheme.backdrop(1)
	ending_layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ending_layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ending_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	ending_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	ending_layer.z_index = 100   # 솟은 메뉴 탭과 손 안내보다 위
	add_child(ending_layer)
	var gt := GradientTexture2D.new()   # 위아래를 어둡게 (글이 읽히게)
	gt.gradient = Gradient.new()
	gt.gradient.colors = PackedColorArray([Color(0.04, 0.05, 0.14, 0.75), Color(0.04, 0.05, 0.14, 0.0), Color(0.04, 0.05, 0.14, 0.0), Color(0.04, 0.05, 0.14, 0.9)])
	gt.gradient.offsets = PackedFloat32Array([0.0, 0.35, 0.6, 0.85])
	gt.fill_to = Vector2(0, 1)
	var sh := TextureRect.new()
	sh.texture = gt
	sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sh.set_anchors_preset(Control.PRESET_FULL_RECT)
	ending_layer.add_child(sh)
	var cast: Array = Companions.party(game).map(func(id): return load(Companions.illust(game, id)))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.anchor_right = 1.0
	row.anchor_top = 0.46
	row.anchor_bottom = 0.68
	ending_layer.add_child(row)
	for t in cast:
		var p := TextureRect.new()
		p.texture = t
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p.custom_minimum_size.x = minf(165.0, 700.0 / cast.size() - 4.0)
		row.add_child(p)
	var v := VBoxContainer.new()
	v.anchor_right = 1.0
	v.anchor_top = 0.14
	ending_layer.add_child(v)
	var b := VBoxContainer.new()
	b.anchor_right = 1.0
	b.anchor_top = 0.74
	b.add_theme_constant_override("separation", 28)
	ending_layer.add_child(b)
	for t in [[v, "마왕 처치", 64, UiTheme.GOLD], [v, "루멘 대륙에 평화가 찾아왔습니다", 24, Color.WHITE],
			[b, "%d일   환생 %d회   플레이 %s" % [game.day, game.loops, PlayerGame.fmt_time(game.play_sec)], 24, Color.WHITE]]:
		var l := Label.new()
		l.text = t[1]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", t[2])
		l.add_theme_color_override("font_color", t[3])
		l.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.12))
		l.add_theme_constant_override("outline_size", 10)
		t[0].add_child(l)
	var ok := _btn(b, "모험 계속하기", func():
		game.cutscene_seen = true
		ending_layer.queue_free()
		ending_layer = null
		_open_page("리포트"))
	ok.custom_minimum_size = Vector2(320, 72)
	ok.add_theme_font_size_override("font_size", 26)
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hl(ok, true)
	_ending_show(row, v, b)
	ending_layer.modulate.a = 0.0
	create_tween().tween_property(ending_layer, "modulate:a", 1.0, 1.0)
	_sfx("world")


# 절전(방치) 모드 — 검은 화면에 경과 시간·획득 골드·스테이지. 아무 데나 누르면 해제 (상용 공통)
func _sleep_on() -> void:
	if sleep_layer == null:
		sleep_layer = ColorRect.new()
		sleep_layer.color = Color(0, 0, 0, 1.0)
		sleep_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		sleep_label = Label.new()
		sleep_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		sleep_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sleep_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sleep_label.add_theme_font_size_override("font_size", 22)
		sleep_label.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
		sleep_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sbox := VBoxContainer.new()   # 글자만 있던 화면에 용사 그림과 얻은 것 그림
		sbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		sbox.alignment = BoxContainer.ALIGNMENT_CENTER
		sbox.add_theme_constant_override("separation", 14)
		sbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sleep_layer.add_child(sbox)
		var shero := _hero_pic(Vector2(0, 300), 2.0)   # 산 외형 그대로
		shero.modulate = Color(0.55, 0.55, 0.65)
		shero.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sbox.add_child(shero)
		sleep_clock = sleep_label.duplicate()   # 큰 시계
		var shint: Label = sleep_label.duplicate()
		shint.text = "밀어서 해제"
		shint.offset_top = 1000.0
		shint.modulate.a = 0.6
		sleep_layer.add_child(shint)
		var from := [Vector2.INF]
		sleep_layer.gui_input.connect(func(ev):
			if ev is InputEventMouseButton:
				from[0] = ev.position if ev.pressed else Vector2.INF
				shint.position.x = 0.0
			elif ev is InputEventMouseMotion and from[0] != Vector2.INF:
				shint.position.x = ev.position.x - from[0].x
				if from[0].distance_to(ev.position) >= SLIDE:
					from[0] = Vector2.INF
					shint.position.x = 0.0
					sleep_layer.visible = false
					_refresh())
		sleep_clock.add_theme_font_size_override("font_size", 84)
		sbox.add_child(sleep_clock)
		sbox.add_child(sleep_label)
		sleep_gain = HBoxContainer.new()
		sleep_gain.alignment = BoxContainer.ALIGNMENT_CENTER
		sleep_gain.add_theme_constant_override("separation", 24)
		sleep_gain.custom_minimum_size.y = 40
		sleep_gain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sbox.add_child(sleep_gain)
		sleep_layer.visible = false
		sleep_layer.visibility_changed.connect(func():
			if not _sleeping():
				for nw in _nap.filter(func(q): return is_instance_valid(q[0]) and q[0].visible):
					nw[0].position = nw[1]
					nw[0].exclusive = nw[2]
				_nap = []
			safe_root.visible = not _sleeping()   # 메뉴까지 통째로 끔. 안쪽은 그대로라 깨면 보던 화면
			side_bg.self_modulate = Color.BLACK if _sleeping() else Color.WHITE   # 양옆도 끔
			_sleep_got()
			_bgm_sleep()
			_fps())
		add_child(sleep_layer)
	_sleep_start = [Time.get_ticks_msec() / 1000.0, _purse(), game.g, game.loops, game.tier, game.cp()]
	_nap = []
	for w in find_children("*", "Window", true, false):   # 창은 늘 맨 위에 그려져서 화면 밖으로 치워 두고, 깨면 제자리로
		if w.visible:
			_nap.append([w, w.position, w.exclusive])
			w.exclusive = false
			w.position = Vector2i(-9999, 0)
	sleep_layer.visible = true
	move_child(sleep_layer, -1)
	_sleep_text()


const SLIDE := 180.0   # 이만큼 밀면 절전이 풀림
const AUTO_SLEEP := 300.0   # 이만큼(초) 아무것도 누르지 않으면 절전
var _touch_ms := 0
var _nap: Array = []   # 절전 동안 치워 둔 창 [창, 자리, 다른 곳을 막는지]


func _sleep_tick() -> void:   # 저절로 뜬 창이 떠 있어도 잠듦. 소환·광고 장면만 기다림
	if _sleeping() or ending_layer != null or get_children().any(func(w): return w.has_meta("cut")):
		_touch_ms = Time.get_ticks_msec()
	elif view_opt["sleep"] and Time.get_ticks_msec() - _touch_ms >= AUTO_SLEEP * 1000.0:
		_sleep_on()


func _sleeping() -> bool:
	return sleep_layer != null and sleep_layer.visible


func _sleep_text() -> void:
	var sec := Time.get_ticks_msec() / 1000.0 - float(_sleep_start[0])
	sleep_clock.text = Time.get_time_string_from_system().left(5)
	(sleep_clock.get_parent() as Control).position = Vector2(cos(floorf(sec / 60.0) * 2.4) * 60.0, sin(floorf(sec / 60.0) * 2.4) * 140.0 - 40.0)   # 밤새 같은 자리에 떠 있어 화면에 자국이 남지 않게 1분마다 옮김
	var s0: int = _sleep_start[2]
	sleep_label.text = "%s\n%d:%02d:%02d" % ["   ".join(_sleep_did()) if game.loops > _sleep_start[3] else Formulas.label(game.g) if game.g <= s0 else "%s ▶ %s" % [Formulas.label(s0), Formulas.label(game.g)], int(sec / 3600.0), int(sec / 60.0) % 60, int(sec) % 60]
	_chips(sleep_gain, _slept().slice(0, 5), 34)


func _sleep_did() -> PackedStringArray:   # 환생한 밤에는 스테이지와 재화가 줄어 보여서 한 일을 대신 적음
	var out: PackedStringArray = ["환생 +%d" % (game.loops - _sleep_start[3])]
	if game.tier > _sleep_start[4]:
		out.append("승급 +%d단" % (game.tier - _sleep_start[4]))
	if game.cp() > _sleep_start[5] * 1.05:
		out.append("전투력 x%s" % NumFmt.korean(game.cp() / _sleep_start[5]))
	return out


func _slept() -> Array:   # _sleep_text 에서 떼어 냄
	var now := _purse()
	var got: Array = []
	for i in range(now.size()):
		if now[i][0][0] != "stat_0" and now[i].size() < 3 and now[i][1] - _sleep_start[1][i][1] >= 1.0:
			got.append([now[i][0], now[i][1] - _sleep_start[1][i][1]])
	for k in ["mat", "book", "sys"]:   # 네 가지가 함께 늘었으면 방치 보상처럼 한 칸에. 더 받은 것만 따로
		var four := got.filter(func(q): return q[0][0].begins_with(k + "_"))
		var amt := four.map(func(q): return q[1])
		if four.size() == 4:
			var more := four.filter(func(q): return q[1] > amt.min() * 1.05).map(func(q): return [q[0], q[1] - amt.min()])
			var at := got.find(four[0])
			got = got.slice(0, at) + [[["frag"] if k == "sys" else four.map(func(q): return q[0][0]), amt.min()]] + more + got.slice(at).filter(func(q): return not four.has(q))
	return got


const SLEEP_SHOW := 600.0   # 이만큼(초) 넘게 절전했으면 풀 때 보상 창


func _sleep_got() -> void:
	if _sleeping() or not _sleep_start[1] is Array:
		return
	if Time.get_ticks_msec() / 1000.0 - float(_sleep_start[0]) >= SLEEP_SHOW:
		var got := _slept()
		game.idle_news = 0.0   # 이 창에 들어 있음
		game.exp_cards()
		if not got.is_empty():
			_gain_popup("   ".join(_sleep_did()) if game.loops > _sleep_start[3] else "절전 보상", got)
	_sleep_start = [0.0, 0.0, 0]


func _left_text(fmt: String, left: int) -> String:   # 하루 횟수를 다 쓰면 언제 다시 되는지
	return fmt % left if left > 0 else "내일 다시" if Daily.ev_bonus(game) else "미션 60점에 +1"


func _again(dlg: Window, go: Button) -> void:   # 룰렛·주사위는 한 번 누르면 오늘 남은 횟수를 이어서
	dlg.create_tween().tween_callback(func():
		if dlg.visible and not go.disabled:
			go.pressed.emit()).set_delay(0.7)


func _wheel() -> void:   # 행운 룰렛 — 보상은 먼저 지급, 칸 강조가 돌다가 당첨 칸에 멈춤
	var dlg := AcceptDialog.new()
	dlg.title = "룰렛   %d일 남음" % Daily.week_days_left(game)
	dlg.add_to_group("week_ev")
	dlg.ok_button_text = "닫기"
	dlg.get_ok_button().hide()   # 닫기는 오른쪽 위 X 하나로
	# 4+3 칸짜리 표 → 돌아가는 돌림판
	var n := Daily.ROULETTE.size()
	var gifts: Array = Daily.ROULETTE.map(func(it): return Daily.gift(game, it))
	var pal := [Color("2f5fc4"), Color("6a3fc0"), Color("1f8f80"), Color("c9562a"), Color("c98f1a"), Color("c03f7c"), Color("3c8f3f"), Color("b8323c")]   # 여덟 칸이 모두 다른 색
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	dlg.add_child(vb)
	var wh := Control.new()
	wh.custom_minimum_size = Vector2(420, 430)
	vb.add_child(wh)
	var rrow := HBoxContainer.new()   # 받은 것: 그림과 양
	rrow.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(rrow)
	var ric := _pic(rrow, null, 40)
	var res := Label.new()
	res.add_theme_font_size_override("font_size", 30)
	res.add_theme_color_override("font_color", UiTheme.GOLD)
	rrow.add_child(res)
	var hot := [-1, 0, 0.0]   # 멈춘 칸, 마지막 똑딱 소리, 큰 칸에 멈춘 뒤 전구가 깜빡이는 진행
	var arc := TAU / n
	var rot := [-arc / 2.0]   # 바늘이 칸 경계가 아니라 칸 가운데를 가리키며 시작
	wh.draw.connect(func():
		var m := Vector2(wh.size.x / 2.0, 222.0)
		wh.draw_circle(m, 200.0, Color("6b4312"))
		wh.draw_circle(m, 194.0, UiTheme.GOLD)
		for k in range(n):
			var a0: float = rot[0] - PI / 2.0 + arc * k
			var pts := PackedVector2Array([m])
			for q in range(13):
				pts.append(m + Vector2.from_angle(a0 + arc * q / 12.0) * 180.0)
			var v: float = gifts[k][1]
			var pc: Color = pal[k % pal.size()].darkened(0.6 if hot[0] >= 0 and k != hot[0] else 0.0).lightened(0.18 if k == hot[0] else 0.0)   # 멈춘 칸만 밝게
			var pcs := PackedColorArray([pc.darkened(0.6)])
			for q in range(13):
				pcs.append(pc.lightened(0.22 * sin(PI * q / 12.0)).darkened(0.18 * absf(q - 6.0) / 6.0))
			wh.draw_polygon(pts, pcs)
			wh.draw_line(m, pts[1], Color(1, 0.93, 0.7), 3.0, true)
			wh.draw_set_transform(m + Vector2.from_angle(a0 + arc / 2.0) * 124.0)
			wh.draw_texture_rect(UiTheme.icon("res://assets/icons/%s.png" % gifts[k][0], 52) if gifts[k][0] != "cur_gem" else _rw_icon(v, 52), Rect2(-29, -40, 58, 58), false)
			var fnt := wh.get_theme_default_font()
			wh.draw_string_outline(fnt, Vector2(-50, 32), Lang.s(_amt(v)), HORIZONTAL_ALIGNMENT_CENTER, 100, 22 if gifts[k][0] == "cur_gold" else 26, 8, Color(0.05, 0.05, 0.15))
			wh.draw_string(fnt, Vector2(-50, 32), Lang.s(_amt(v)), HORIZONTAL_ALIGNMENT_CENTER, 100, 22 if gifts[k][0] == "cur_gold" else 26, Color.WHITE)
			wh.draw_set_transform(Vector2.ZERO)
		for k in range(n * 3):   # 테두리 전구
			wh.draw_circle(m + Vector2.from_angle(TAU * k / (n * 3)) * 187.0, 4.0, Color(1, 1, 0.9) if hot[2] <= 0.0 or (k + int(hot[2] * 10.0)) % 2 == 0 else Color("ff5648"))
		wh.draw_circle(m, 34.0, Color("6b4312"))
		wh.draw_circle(m, 29.0, UiTheme.GOLD)
		wh.draw_circle(m, 22.0, UiTheme.GOLD.darkened(0.25))   # 볼록한 축
		wh.draw_circle(m + Vector2(-2, -3), 19.0, UiTheme.GOLD.lightened(0.25))
		wh.draw_colored_polygon(PackedVector2Array([m + Vector2(-24, -218), m + Vector2(24, -218), m + Vector2(0, -166)]), Color("6b4312"))
		wh.draw_colored_polygon(PackedVector2Array([m + Vector2(-17, -214), m + Vector2(17, -214), m + Vector2(0, -175)]), Color("ff5648")))
	var top := HBoxContainer.new()   # 한 주에 열 번 돌리면 받는 상자 (빙고 창과 같은 모양)
	top.add_theme_constant_override("separation", 10)
	vb.add_child(top)
	vb.move_child(top, 0)
	var goal := _bar(top)
	goal[0].custom_minimum_size.y = 26
	goal[0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	goal[0].size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var chest := _pic(top, null, 56)
	chest.draw.connect(func(): if Daily.wcount(game, "spin") < Daily.ROULETTE_GOAL: _corner_text(chest, Rect2(Vector2.ZERO, chest.size), NumFmt.korean(Daily.ROULETTE_BOX)))
	var go := _btn(vb, "", func(): pass)   # 누르면 할 일은 아래 go.pressed 에서
	go.custom_minimum_size = Vector2(220, 64)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var paint := func():
		var left := Daily.roulette_left(game)
		var n10 := mini(Daily.wcount(game, "spin"), Daily.ROULETTE_GOAL)
		goal[0].value = float(n10) / Daily.ROULETTE_GOAL
		goal[1].text = "%d / %d" % [n10, Daily.ROULETTE_GOAL]
		chest.texture = UiTheme.icon("res://assets/art/%s.png" % ("chest_open" if n10 >= Daily.ROULETTE_GOAL else "chest"), 56)
		go.text = _left_text("돌리기\n%d회 남음", left)
		go.disabled = left <= 0
		_hl(go, left > 0)
	paint.call()
	go.pressed.connect(func():
		var got := Daily.spin_roulette(game)   # 보상은 먼저 지급 (창을 닫아도 잃지 않음)
		if got < 0:
			return
		var box: float = Daily.ROULETTE_BOX if Daily.wcount(game, "spin") == Daily.ROULETTE_GOAL else 0.0
		var to: float = -arc * (got + 0.5)
		go.disabled = true
		_gem_hold = true
		res.text = ""
		ric.texture = null
		hot[0] = -1
		var tw := dlg.create_tween()
		tw.tween_method(func(x: float):
			if floori(x / arc) != floori(rot[0] / arc) and Time.get_ticks_msec() - hot[1] > 60:   # 바늘이 칸을 넘을 때마다
				hot[1] = Time.get_ticks_msec()
				_sfx("click")
			rot[0] = x
			wh.queue_redraw(), rot[0], rot[0] + TAU * 5.0 + fposmod(to - rot[0], TAU), 2.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tw.tween_callback(func():
			_gem_hold = false
			hot[0] = got
			wh.queue_redraw()
			paint.call()
			_refresh()
			if box > 0.0 or Daily.ROULETTE[got] == ["cur_gem", 3000.0]:   # 완주 상자와 가장 큰 칸만 창으로
				_sfx("promote")
				var bt := dlg.create_tween()   # 멈춘 칸을 볼 틈을 두고
				bt.tween_method(func(x: float): hot[2] = x; wh.queue_redraw(), 0.01, 1.0, 1.0)
				bt.tween_callback(func():
					hot[2] = 0.0
					_box_popup("룰렛", gifts[got][1] + box, box, gifts[got][0]))
			else:
				res.text = "+" + _amt(gifts[got][1])
				ric.texture = UiTheme.icon("res://assets/icons/%s.png" % gifts[got][0], 40)
				_sfx("reward")
				_again(dlg, go)))
	dlg.visibility_changed.connect(func(): if not dlg.visible: _gem_hold = false; dlg.queue_free(); _refresh())
	add_child(dlg)
	dlg.popup_centered()


func _dice() -> void:   # 주간 주사위 말판: 21칸(출발 + 20)을 지그재그로, 끝 칸은 완주 상자
	var dlg := AcceptDialog.new()
	dlg.title = "주사위   %d일 남음" % Daily.week_days_left(game)
	dlg.add_to_group("week_ev")
	dlg.ok_button_text = "닫기"
	dlg.get_ok_button().hide()   # 닫기는 오른쪽 위 X 하나로
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)
	var bd := Control.new()
	bd.custom_minimum_size = Vector2(588, 262)
	vb.add_child(bd)
	var face := UiTheme.icon("res://assets/icons/face_hero.png", 72)
	var chest := UiTheme.icon("res://assets/art/chest.png", 64)
	var at := [float(Daily.wcount(game, "dicepos"))]   # 이번 주에 간 칸 수 (칸 사이는 소수)
	var gem := UiTheme.icon("res://assets/icons/cur_gem.png", 44)
	var gifts: Array = [[]] + range(1, Daily.DICE_TILES + 1).map(func(t): return Daily.dice_gift(game, t))
	var eye := [6]
	var cell := func(i: int) -> Vector2:
		var row := i / 7
		return Vector2((i % 7 if row % 2 == 0 else 6 - i % 7) * 84.0 + 42.0, row * 88.0 + 43.0)
	bd.draw.connect(func():
		var bg := UiTheme.backdrop(game.pool_world())   # 맨바닥이던 말판에 지금 월드 그림
		var gh := bg.get_width() * bd.size.y / bd.size.x
		bd.draw_texture_rect_region(bg, Rect2(Vector2.ZERO, bd.size), Rect2(0, (bg.get_height() - gh) * 0.7, bg.get_width(), gh), Color(0.62, 0.62, 0.75))
		bd.draw_rect(Rect2(Vector2.ONE, bd.size - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)
		for i in range(Daily.DICE_TILES):
			bd.draw_line(cell.call(i), cell.call(i + 1), Color(0.05, 0.05, 0.15, 0.8), 16.0)   # 그림 위에서도 길이 보이게
			bd.draw_line(cell.call(i), cell.call(i + 1), Color("e0a91f"), 10.0)
		var now := Daily.dice_tile(int(at[0]))
		var lap := int(at[0]) / Daily.DICE_TILES   # 상자는 세 바퀴까지, 그 뒤에는 다이아 칸
		var boxed: bool = lap >= Daily.DICE_BOX.size()
		for i in range(Daily.DICE_TILES + 1):
			var r := Rect2(cell.call(i) - Vector2(35, 35), Vector2(70, 70))
			var sb := StyleBoxFlat.new()
			sb.set_corner_radius_all(12)
			sb.set_border_width_all(3)
			var rich: bool = i > 0 and (Daily.DICE_GIFT.has(i) or Daily.DICE_GEMS[i - 1] >= 600.0)
			sb.bg_color = Color("c98a1b") if i == Daily.DICE_TILES else Color("6a3fb0") if rich else (Color("4a63c8") if i <= now else Color("28305f"))
			sb.border_color = UiTheme.GOLD if i <= now or i == Daily.DICE_TILES else Color("5a6bb5")
			bd.draw_style_box(sb, r)
			if i == now and fmod(at[0], 1.0) == 0.0:
				continue
			if i == 0:
				bd.draw_string(bd.get_theme_default_font(), r.position + Vector2(0, 45), Lang.s("출발"), HORIZONTAL_ALIGNMENT_CENTER, 70, 24, Color(1, 1, 1, 0.85))
			else:
				var last: bool = i == Daily.DICE_TILES and not boxed
				bd.draw_texture_rect(chest if last else gem if gifts[i][0] == "cur_gem" else UiTheme.icon("res://assets/icons/%s.png" % gifts[i][0], 44), Rect2(r.position + (Vector2(5, 3) if last else Vector2(12, 5)), Vector2(60, 60) if last else Vector2(46, 46)), false)
				_corner_text(bd, r, NumFmt.korean(Daily.DICE_BOX[lap] if last else gifts[i][1]))
		var lo := int(floor(at[0]))
		var fr: float = at[0] - lo
		var p: Vector2 = cell.call(Daily.dice_tile(lo)).lerp(cell.call(Daily.dice_tile(lo + 1)), fr) - Vector2(0, 26.0 * sin(PI * fr))
		bd.draw_circle(p, 34.0, UiTheme.GOLD)
		bd.draw_circle(p, 30.0, Color("1b2350"))
		bd.draw_texture_rect(face, Rect2(p - Vector2(29, 29), Vector2(58, 58)), false))
	var low := HBoxContainer.new()
	low.alignment = BoxContainer.ALIGNMENT_CENTER
	low.add_theme_constant_override("separation", 18)
	vb.add_child(low)
	var die := Control.new()
	die.custom_minimum_size = Vector2(84, 84)
	low.add_child(die)
	die.draw.connect(func():
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("fff8ea")
		sb.border_color = Color("6b4312")
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(16)
		die.draw_style_box(sb, Rect2(2, 2, 80, 80))
		var n: int = eye[0]
		for q in [[n % 2 == 1, 0, 0], [n > 1, -1, -1], [n > 1, 1, 1], [n > 3, 1, -1], [n > 3, -1, 1], [n == 6, -1, 0], [n == 6, 1, 0]]:
			if q[0]:
				die.draw_circle(Vector2(42 + q[1] * 21, 42 + q[2] * 21), 8.0, Color("d8372c") if n == 1 else Color("2a2a3a")))
	var go := _btn(low, "", func(): pass)   # 누르면 할 일은 아래 go.pressed 에서
	go.custom_minimum_size = Vector2(190, 70)
	var ric := _pic(low, null, 40)
	var res := Label.new()   # 받은 양
	res.custom_minimum_size = Vector2(110, 0)
	res.add_theme_font_size_override("font_size", 30)
	res.add_theme_color_override("font_color", UiTheme.GOLD)
	res.visible = false   # 처음 굴릴 때까지 주사위와 단추가 가운데 오게
	ric.visible = false
	low.add_child(res)
	var paint := func():
		var left := Daily.dice_left(game)
		go.text = _left_text("굴리기\n%d회 남음", left)
		go.disabled = left <= 0
		_hl(go, left > 0)
	paint.call()
	go.pressed.connect(func():
		var w0 := Daily.wcount(game, "dicepos")
		res.text = ""
		ric.texture = null
		var n := Daily.roll_dice(game)   # 보상은 먼저 지급 (창을 닫아도 잃지 않음)
		if n <= 0:
			return
		var to := float(Daily.wcount(game, "dicepos"))
		var got: Array = gifts[Daily.dice_pos(game)]
		var box := Daily.dice_box(w0, int(to))
		go.disabled = true
		_gem_hold = true
		_sfx("click")
		var tw := dlg.create_tween()
		for k in range(9):
			tw.tween_callback(func():
				eye[0] = n if k == 8 else (eye[0] + randi() % 5) % 6 + 1
				die.queue_redraw()).set_delay(0.07)
		tw.tween_method(func(x: float):
			at[0] = x
			bd.queue_redraw(), at[0], to, 0.01 + 0.16 * (to - at[0]))
		tw.tween_callback(func():
			_gem_hold = false
			if box > 0.0:   # 완주 상자만 창으로
				_box_popup("주사위", got[1] + box, box, got[0])
			else:
				res.visible = true
				ric.visible = true
				res.text = "+" + _amt(got[1])
				ric.texture = UiTheme.icon("res://assets/icons/%s.png" % got[0], 40)
				_sfx("reward")
				_again(dlg, go)
			paint.call()
			_refresh()))
	dlg.visibility_changed.connect(func(): if not dlg.visible: _gem_hold = false; dlg.queue_free(); _refresh())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _box_popup(title: String, got: float, box: float, icon := "cur_gem") -> void:   # 다이아 말고도 / 룰렛·주사위·빙고: 완주 상자는 상자 그림으로 따로
	var items: Array = [[[icon], got - box]]
	if box > 0.0:
		items.append([["chest_open"], box])
	_gain_popup("완주" if box > 0.0 else title, items)


func _corner_text(ci: CanvasItem, r: Rect2, t: String) -> void:   # 칸 오른쪽 아래 작은 수량 (_draw 에서)
	var f := (ci as Control).get_theme_default_font()
	var at := Vector2(r.position.x, r.end.y - 6.0)
	ci.draw_string_outline(f, at, Lang.s(t), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 5.0, 17, 6, Color(0.08, 0.06, 0.14))
	ci.draw_string(f, at, Lang.s(t), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 5.0, 17, Color.WHITE)


func _bingo() -> void:   # 주간 빙고 판: 상자를 누르면 열리고, 줄이 완성되면 선을 그음
	var dlg := AcceptDialog.new()
	dlg.title = "빙고   %d일 남음" % Daily.week_days_left(game)
	dlg.add_to_group("week_ev")
	dlg.ok_button_text = "닫기"
	dlg.get_ok_button().hide()   # 닫기는 오른쪽 위 X 하나로
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)
	var top := HBoxContainer.new()   # 완성한 줄 5개까지의 막대와 상자
	top.add_theme_constant_override("separation", 10)
	vb.add_child(top)
	var bar5 := _pbar()
	bar5.max_value = 5
	bar5.show_percentage = false
	bar5.custom_minimum_size = Vector2(0, 26)
	bar5.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar5.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(bar5)
	var cnt := Label.new()
	cnt.set_anchors_preset(Control.PRESET_FULL_RECT)
	cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cnt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cnt.add_theme_font_size_override("font_size", 18)
	bar5.add_child(cnt)
	var box := TextureRect.new()
	box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.custom_minimum_size = Vector2(56, 56)
	top.add_child(box)
	box.draw.connect(func(): if Daily.bingo_lines(Daily.bingo_cells(game)) < 5: _corner_text(box, Rect2(Vector2.ZERO, box.size), NumFmt.korean(Daily.BINGO_BOX)))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	vb.add_child(grid)
	var res := Label.new()
	res.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	res.add_theme_font_size_override("font_size", 26)
	res.add_theme_color_override("font_color", UiTheme.GOLD)
	var brow := HBoxContainer.new()
	vb.add_child(brow)
	brow.add_child(res)
	res.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var bl := Label.new()
	bl.text = "1줄"
	bl.add_theme_font_size_override("font_size", 22)
	brow.add_child(bl)
	var bg := HBoxContainer.new()   # _chips 는 받은 상자를 비우고 채움
	brow.add_child(bg)
	_chips(bg, [[["tk_3"], Daily.BINGO_LINE_TK]], 34)
	var nums := range(25)   # 번호 자리는 주마다 섞임
	var wk := Daily.week_of(game, game.day)
	nums.sort_custom(func(x, y): return hash([wk, x]) < hash([wk, y]))
	var cells: Array = []
	var stars := Companions.all.filter(func(x): return int(x["rarity"]) >= 3)   # 숫자 단추만 깔려 있던 판 뒤에 이번 주 영웅 그림. 연 칸만큼 드러남
	var who: Dictionary = stars[wk % stars.size()]
	grid.clip_contents = true
	grid.draw.connect(func():   # 칸보다 먼저 그려져 뒤에 깔림
		var bd := UiTheme.backdrop(wk % 10 + 1)
		var bs := bd.get_size() * maxf(grid.size.x / bd.get_width(), grid.size.y / bd.get_height())
		grid.draw_texture_rect(bd, Rect2((grid.size - bs) / 2.0, bs), false, Color(0.8, 0.8, 0.9))
		var ih := grid.size.y * 1.45
		var it := UiTheme.icon(Companions.illust(game, who["id"]), int(ih))
		grid.set_meta("kept", it)
		var iw := ih * it.get_width() / it.get_height()
		grid.draw_texture_rect(it, Rect2((grid.size.x - iw) / 2.0, 10.0, iw, ih), false))
	var over := Control.new()   # 완성한 줄 위에 긋는 선
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.set_anchors_preset(Control.PRESET_FULL_RECT)
	over.draw.connect(func():
		for l in Daily.bingo_done(Daily.bingo_cells(game)):
			var a: Vector2 = cells[l[0]].position + cells[l[0]].size / 2.0
			var b: Vector2 = cells[l[4]].position + cells[l[4]].size / 2.0
			var ext := (b - a).normalized() * 30.0
			over.draw_line(a - ext, b + ext, Color("7a3a00", 0.85), 16.0, true)
			over.draw_line(a - ext, b + ext, Color("fff3b0"), 9.0, true)
		for i in Daily.bingo_cells(game):   # 연 칸의 얇은 금색 테두리
			over.draw_rect(Rect2(cells[i].position, cells[i].size), Color(UiTheme.GOLD, 0.55), false, 2.0)
		var hv := Daily.bingo_cells(game)   # 누르면 줄이 완성되는 칸: 숫자 색만으로는 안 보여 금색 테두리
		if Daily.bingo_left(game) > 0:
			for i in range(25):
				if not hv.has(i) and Daily.bingo_lines(hv + [i]) > Daily.bingo_lines(hv):
					over.draw_style_box(UiTheme.box(Color(0, 0, 0, 0), UiTheme.GOLD, 10, 4), Rect2(cells[i].position, cells[i].size)))
	var paint := func():
		var have := Daily.bingo_cells(game)
		var left := Daily.bingo_left(game)
		var n := Daily.bingo_lines(have)
		bar5.value = n
		cnt.text = "%d / 5줄" % mini(n, 5)
		box.texture = UiTheme.icon("res://assets/art/%s.png" % ("chest_open" if n >= 5 else "chest"), 64)
		for i in range(25):
			cells[i].self_modulate.a = 0.0 if have.has(i) else 1.0
			cells[i].text = "" if have.has(i) else str(nums.find(i) + 1)
			cells[i].add_theme_font_size_override("font_size", 28)
			var near: bool = not have.has(i) and Daily.bingo_lines(have + [i]) > n   # 누르면 줄이 완성되는 칸
			for fc in ["font_color", "font_hover_color", "font_pressed_color"]:
				cells[i].add_theme_color_override(fc, UiTheme.GOLD if near else Color.WHITE)
			cells[i].disabled = left <= 0 and not have.has(i)
			cells[i].mouse_filter = Control.MOUSE_FILTER_IGNORE if have.has(i) else Control.MOUSE_FILTER_STOP
		over.queue_redraw()
	for i in range(25):
		var cb := _btn(grid, "", func():
			var was := Daily.bingo_lines(Daily.bingo_cells(game))
			if not Daily.open_bingo(game, i):
				return
			var made := Daily.bingo_lines(Daily.bingo_cells(game)) - was
			_sfx("enhance" if made > 0 else "click")
			res.text = _left_text("%d회 남음", Daily.bingo_left(game))
			paint.call()
			cells[i].pivot_offset = cells[i].size / 2.0
			cells[i].scale = Vector2(0.6, 0.6)
			cells[i].create_tween().tween_property(cells[i], "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_refresh()
			if made > 0:
				var full: bool = was < 5 and was + made >= 5
				var pop := 0
				for ln in Daily.bingo_done(Daily.bingo_cells(game)):   # 완성한 줄의 칸을 차례로 빛나게
					for q in ln:
						if ln.has(i) and q != i:
							pop += 1
							cells[q].create_tween().tween_callback(_boost.bind(cells[q], "")).set_delay(0.06 * pop)
				_boost(cells[i], "+%d" % (made * Daily.BINGO_LINE_TK))
				if not full:   # 창은 다섯 줄 상자에만
					return
				create_tween().tween_callback(_box_popup.bind("빙고", made * Daily.BINGO_LINE_TK + (Daily.BINGO_BOX if full else 0.0), Daily.BINGO_BOX if full else 0.0, "tk_3")).set_delay(0.6))   # 줄이 그어지는 것을 본 뒤에
		cb.custom_minimum_size = Vector2(92, 92)
		cb.expand_icon = true
		cb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cells.append(cb)
	var hold := Control.new()   # 격자 위에 겹치는 자리 (컨테이너가 칸으로 세지 않게)
	hold.top_level = false
	grid.add_sibling(hold)
	hold.add_child(over)
	grid.resized.connect(func(): over.position = Vector2(0, -grid.size.y - vb.get_theme_constant("separation")); over.queue_redraw())
	paint.call()
	res.text = _left_text("%d회 남음", Daily.bingo_left(game))
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free(); _refresh())
	_top_win().add_child(dlg)
	dlg.popup_centered()


# 닉네임 바꾸기 (최대 8자, 비우면 "후원자")
func _rename() -> void:
	var dlg := ConfirmationDialog.new()
	dlg.title = "이름 변경"
	dlg.ok_button_text = "변경"
	dlg.cancel_button_text = "취소"
	var le := LineEdit.new()
	le.context_menu_enabled = false   # 오른쪽 단추에 엔진의 영어 메뉴가 뜸
	le.max_length = 8
	le.text = Lang.s(Lang.own(game.nick)) if game.nick == "후원자" else game.nick
	le.placeholder_text = "최대 8자"
	le.custom_minimum_size = Vector2(440, 56)
	le.alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlg.add_child(le)
	dlg.register_text_enter(le)
	dlg.confirmed.connect(func():
		var nn := le.text.strip_edges()
		game.nick = nn if nn not in ["", Lang.s("후원자")] else "후원자"
		_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()
	le.grab_focus()
	le.select_all()


# 지금 보스를 못 넘고 있는지: 한 번 진 뒤부터 이길 때까지. blocked 는 싸우기도 전에 켜져 첫 도전의 결과를 미리 알려 준다
func _at_wall() -> bool:
	return game.farming


# 환생 창: 얻는 것 / 그대로인 것 / 처음으로 돌아가는 것 (장르 공통)
func _pop_scene(parent: Node, sz: Vector2, draw: Callable) -> void:   # 확인 창 위쪽의 움직이는 장면
	var ci := Control.new()
	ci.custom_minimum_size = sz
	ci.clip_contents = true
	ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ci.draw.connect(func(): draw.call(ci, ci.size))
	parent.add_child(ci)
	ci.create_tween().set_loops().tween_callback(ci.queue_redraw).set_delay(0.04)


func _mid_text(ci: CanvasItem, y: float, w: float, t: String, fs: int, col: Color) -> void:
	_pic_text(ci, Vector2((w - get_theme_default_font().get_string_size(Lang.s(t), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) / 2.0, y), t, fs, col)


func _rebirth_got() -> String:   # 얻는 증표가 없으면 "증표 +0" 대신
	var n := game.marks_preview()
	if n > 0:
		return "증표 +%d" % n
	return "증표 최대" if game.marks >= Formulas.mark_cap(game.tier) else "특성 포인트 +%d" % game.rebirth_points()


func _rebirth_draw(ci: CanvasItem, sz: Vector2, got: String) -> void:   # 별하늘 아래 빛기둥 속 용사와 얻는 증표
	var bg: Texture2D = load("res://assets/art/season_1.jpg")
	ci.set_meta("bg", bg)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.7), bs), false, Color(0.75, 0.75, 0.9))
	var t := Time.get_ticks_msec() / 1000.0
	var at := Vector2(sz.x / 2.0, sz.y * 0.46)
	UiTheme.rays(ci, at, sz.x * 0.8, Color(1.0, 0.85, 0.4, 0.4), t)
	var lit := Color(1.0, 0.92, 0.6, 0.42 + 0.06 * sin(t * 3.0))   # 빛기둥: 가운데가 밝고 양옆으로 옅어짐
	var off := Color(lit, 0.0)
	for sd: float in [-84.0, 84.0]:
		ci.draw_polygon(PackedVector2Array([Vector2(at.x, 0), Vector2(at.x + sd, 0), Vector2(at.x + sd, sz.y), Vector2(at.x, sz.y)]), PackedColorArray([lit, off, off, lit]))
	var foot := Vector2(at.x, sz.y - 62.0)
	battle_view.draw_hero(ci, foot, 1.2, game.owned)
	for i in range(16):   # 솟는 빛 알갱이
		var q := fmod(t * 0.35 + i * 0.618, 1.0)
		ci.draw_circle(Vector2(at.x + sin(i * 2.4) * 95.0, sz.y * (1.0 - q)), 3.0 * (1.0 - q) + 1.0, Color(1.0, 0.95, 0.7, 0.9 * (1.0 - q)))
	_mid_text(ci, sz.y - 16.0, sz.x, got, 40, UiTheme.GOLD)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _qh_draw(ci: CanvasItem, sz: Vector2, gold: float, n := 1) -> void:   # n: 이어서 하는 횟수 / 지금 월드의 용사, 쏟아지는 골드와 양
	_stage_draw(ci, sz, 112.0, 1.15)
	var ic := UiTheme.icon("res://assets/icons/cur_gold.png", 84)
	var sm := UiTheme.icon("res://assets/icons/cur_gold.png", 24)
	ci.set_meta("kept", [ic, sm])
	var t := Time.get_ticks_msec() / 1000.0
	var x := sz.x * 0.7
	for i in range(14):
		var q := fmod(t * 0.45 + i * 0.618, 1.0)
		ci.draw_texture(sm, Vector2(x - 12.0 + sin(i * 2.4) * 118.0, q * (sz.y + 24.0) - 24.0), Color(1, 1, 1, 0.75))
	ci.draw_texture(ic, Vector2(x, sz.y * 0.36) - ic.get_size() / 2.0)
	var tx := "+" + NumFmt.korean(gold)   # 골드는 다른 화면처럼 "4.04만" (k 는 대미지에만)
	_pic_text(ci, Vector2(x - get_theme_default_font().get_string_size(Lang.s(tx), HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x / 2.0, sz.y * 0.76), tx, 34, UiTheme.GOLD)
	_pic_text(ci, Vector2(x - 28.0, sz.y - 14.0), "%d시간" % (2 * n), 20, Color.WHITE)


func _rebirth_x(n := game.marks_preview()) -> String:   # 환생하면 전투력이 몇 배인지 (버튼·환생 창·강해지기 창이 같은 수를 보이게)
	var m := pow(Formulas.MARK_MULT, n)
	return "x%s" % NumFmt.korean(roundf(m)) if m >= 100.0 else "x%.1f" % m if m >= 2.0 else "x%.2f" % m


func _prestige_popup() -> void:
	if not game.can_prestige():
		return
	var gain := game.marks_preview()
	var got := _rebirth_got()
	var rs := game.record_start   # 환생 뒤 시작 스테이지 (출발 지점 특성 반영)
	game.record_start = game.best
	var st := game.start_stage()
	game.record_start = rs
	var dlg := ConfirmationDialog.new()
	dlg.title = "환생"
	dlg.ok_button_text = "환생하기"
	dlg.cancel_button_text = "나중에"
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(480, 0)
	vb.add_theme_constant_override("separation", 6)
	dlg.add_child(vb)
	_pop_scene(vb, Vector2(480, 280), func(ci, sz): _rebirth_draw(ci, sz, got))
	var ptr := []   # 쓸 곳이 없으면 빼는 줄
	if game.rebirth_points() > 0:
		ptr.append([UiTheme.icon("res://assets/icons/tab_특성.png", 36), "특성 포인트", "+%d" % game.rebirth_points(), UiTheme.GOLD])
	if gain > 0:   # "x1.00" 줄은 뺌
		ptr.append([UiTheme.icon("res://assets/icons/stat_0.png", 36), "영구 전투력", _rebirth_x(), UiTheme.TEXT])
	if game.loops == 0:   # 처음에는 잃는 것도
		ptr.append([UiTheme.icon("res://assets/icons/cur_gold.png", 36), "골드·능력치", "초기화", UiTheme.TEXT_DIM])
	_rows(vb, ptr + [
		[UiTheme.icon("res://assets/icons/tab_콘텐츠.png", 36), "다시 시작", Formulas.label(st), UiTheme.TEXT],
		[UiTheme.icon("res://assets/art/perk_speed.png", 36), "%s까지 전투 속도" % Formulas.label(game.best), _climb_x(), UiTheme.GOLD]] + (
			[[UiTheme.icon("res://assets/icons/cur_gem.png", 36), "첫 환생 선물", "+%s" % NumFmt.korean(PlayerGame.FIRST_REBIRTH_GEMS), UiTheme.GOLD]] if game.loops == 0 else []))
	var px := "영구 전투력 " + _rebirth_x() if gain > 0 else ""
	dlg.confirmed.connect(func():
		if game.prestige():
			_sfx("rebirth")
			battle_view.rebirth(got, px)
			if game.loops == 1:   # 첫 환생 뒤에는 받은 포인트를 쓸 곳으로
				_refresh()   # 특성 메뉴가 먼저 열려야 함
				_open_page("특성")
		_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


# 첫 환생 안내: 소환할 다이아를 다 썼거나 환생이 더 이로운데 1분 넘게 막혀 있으면 환생 창을 한 번 띄움 (환생을 해 본 적 없는 플레이어만)
var _wall_t := 0.0

func _climb_x() -> String:   # 지난 기록까지 다시 달리는 속도 (유물 효과까지)
	return ("x%.1f" % (PlayerGame.CLIMB_SPEED * Codex.eff(game, 28))).trim_suffix(".0")


func _rebirth_worth() -> bool:   # 증표가 한도에 차면 특성 1점을 받자고 처음으로 돌아가게 하지 않음. 포인트는 다음 환생에 함께 들어옴
	return game.can_prestige() and (game.marks_preview() > 0 or game.tier >= CheatModel.MAX_TIER)


var _climbing := false   # 환생 뒤 지난 기록까지 다시 오르는 중

func _rebirth_first() -> bool:   # 소환보다 환생이 먼저인지 (강해지는 방법 창의 추천·손·첫 환생 안내가 같은 기준)
	return game.marks_preview() >= 3 and pow(Formulas.MARK_MULT, game.marks_preview()) >= 1.15


var _cooled := false   # 돌파가 한 번 식었는지 (보스마다 오르내려 단추가 깜빡이지 않게 기억)

func _rebirth_due() -> bool:   # 첫 환생: 지지는 않아도 돌파가 식었고 100회 소환할 다이아도 없음
	var can: bool = game.loops == 0 and game.gems < 100 * PlayerGame.PULL_GEMS and _rebirth_first()
	_cooled = can and (_cooled or game.ratio() < 1.2)
	return _cooled


func _first_prestige_tick(dt: float) -> void:
	if game.loops > 0 or _wall_t < 0.0 or not _at_wall() or game.marks_preview() < 3 or (game.gems >= 1000.0 and not _rebirth_first()):
		return
	_wall_t += dt
	if _wall_t >= 60.0 and not _modal_open() and not _sleeping():
		_wall_t = -1.0   # 이번 실행에서는 다시 띄우지 않음
		_prestige_popup()


# 성장 가이드 — 지금 할 수 있는 성장을 먼저(★), 누르면 그 메뉴로 바로 감
func _weak_system() -> int:   # 공짜 소환이 남은 종류, 없으면 가장 적게 뽑은 종류
	if Companions.discovered(game) <= 1:   # 용사뿐이면 영웅부터
		return Companions.SYS
	var o := PlayerGame.SYS.filter(func(s): return Ads.sys_open(game, s))
	for s in o:
		if Ads.free_pull_ready(game, s):
			return s
	if game.gems < 1000.0:
		for s in o:
			if game.sumlv_ready(s):
				return s
	var sum := func(s): return game.holdings[s].reduce(func(a, b): return a + b, 0.0)
	o.sort_custom(func(a, b): return sum.call(a) < sum.call(b))
	return o[0]


func _grow_guide() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "강해지는 방법"
	dlg.ok_button_text = "닫기"
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(460, 0)
	dlg.add_child(vb)
	if game.is_boss() and battle_view._b_pic != null:   # 못 이긴 보스와 지난 도전에서 남은 체력
		_pop_scene(vb, Vector2(474, 190), _wall_draw)
	var mb := Badges.menus(game)
	var rrow := [game.marks_preview() >= 3, "환생   전투력 " + _rebirth_x(), "환생"]
	var gx := Enhance.gear_x(game)
	var pdg: bool = not game.can_promote() and game.dungeon_available() and game.best >= (game.tier + 1) * CheatModel.ZONE   # 승급석만 모자랄 때
	var pnow: bool = game.stones + CheatModel.stone_per_day(game.tier) >= game.stone_need()   # 한 번 돌면 바로 승급
	var team_up: bool = Companions.auto_better(game, 1.1) or Companions.rising(game) != ""   # 편성을 바꾸거나 새 영웅을 키우면 10% 넘게 세짐
	var rows := [
		[game.can_promote(), "승급", "성장"],
		[gx >= 1.1, "장비 강화   전투력 x%.2f" % gx, "강화"],
		[pdg and pnow, "승급 던전", "성장"],
		[mb.has("특성"), "특성", "특성"],
		[game.gems < 1000.0 and mb.has("도감"), "도감 보상", "도감"],   # 소환할 다이아가 모자랄 때 받을 수 있는 다이아
		[_rebirth_first(), rrow[1], rrow[2]],
		[game.gems >= 1000.0 or mb.has("소환"), "소환", "소환"],
		[team_up, "영웅 편성", "영웅"],
		[mb.has("던전"), "던전", "던전"],   # 오늘 남은 던전
		[mb.has("도전"), "도전", "도전"],   # 무료 레이드·오를 수 있는 탑·쉬는 원정 팀
		[pdg and not pnow, "승급 던전", "성장"],
		[rrow[0] and not _rebirth_first(), rrow[1], rrow[2]],
		[gx < 1.1 and mb.has("장비"), "장비", "장비"],
		[mb.has("영웅") and not team_up, "영웅 강화", "영웅"],
		[game.best_stat() >= 0, "능력치 강화", "성장"],
		[Daily.qh_cost(game) == 0.0, "빠른 사냥", "빠른 사냥"],   # 공짜 골드
		[true, "패키지", "상점"],
	]
	rows = rows.filter(func(a): return a[0])
	if rows.size() == 1:   # 할 것이 없으면 골드가 모이는 대로 할 능력치 강화
		rows.push_front([true, "능력치 강화", "성장"])
	var bp := Items.boss_pet(game)   # 보스 피해 펫 바로 편성 (맨 위)
	if bp != "":
		var bv := bp.split("_")
		var bb := _btn(vb, "★ 보스 피해 펫 편성   %s +%.1f%%" % [Items.name_of(3, int(bv[0]), int(bv[1])), Items.value(game, 3, int(bv[0]), int(bv[1])) * 100.0], func():   # 글 줄임
			if not Items.toggle(game, 3, int(bv[0]), int(bv[1])):
				Items.replace_weakest(game, 3, int(bv[0]), int(bv[1]))
			battle_view.flash("보스 피해 펫 편성!")
			dlg.hide()
			_refresh())
		bb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bb.add_theme_color_override("font_color", Color(1.0, 0.5, 0.45))
	rows = rows.slice(0, 6)
	if rows.size() == 5:   # 한 자리가 비지 않게 (패키지는 화면 머리에도 있음)
		rows.pop_back()
	var gg := GridContainer.new()   # 긴 버튼 여섯 줄 → 그림 칸, 금색은 먼저 할 것 하나만
	gg.columns = rows.size() if rows.size() < 4 else (2 if rows.size() == 4 else 3)
	gg.add_theme_constant_override("h_separation", 6)
	gg.add_theme_constant_override("v_separation", 6)
	vb.add_child(gg)
	for r in rows:
		var page: String = r[2]
		var b := _btn(gg, str(r[1]).replace("   ", "\n"), func():   # 글 줄임
			dlg.hide()
			if page == "빠른 사냥":
				_qh_popup.call_deferred()
			elif page == "환생":
				_prestige_popup()
			elif page == "소환":
				_open_summon(_weak_system())
			elif page == "강화":
				_open_enhance()
			else:
				_open_page(page))
		_tile(b, Vector2((474.0 - 6.0 * (gg.columns - 1)) / gg.columns, 126), 60)
		b.add_theme_font_size_override("font_size", 18)
		_hl(b, r[0] and b.get_index() == 0)
		_tile_state(b, "추천" if b.get_index() == 0 else "", false, -1.0)
		if not r[0] and page != "상점":   # 지금 할 수 없는 칸은 어둡게
			b.modulate = Color(0.55, 0.55, 0.62)
		var gic := "res://assets/icons/%s.png" % {"환생": "face_hero", "장비": "sys_0", "강화": "sys_0", "영웅": "sys_2", "빠른 사냥": "tab_사냥", "도전": "tab_콘텐츠"}.get(page, "tab_" + page)
		if ResourceLoader.exists(gic) or ResourceLoader.exists(gic.replace("/icons/", "/art/")):
			b.icon = UiTheme.icon("res://assets/icons/cur_stone.png" if str(r[1]).begins_with("승급") else gic, 60)
		b.expand_icon = false
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	add_child(dlg)
	dlg.popup_centered()


func _wall_draw(ci: CanvasItem, sz: Vector2) -> void:   # 막힌 보스 앞의 용사, 위에 지난 도전에서 남은 체력
	_stage_draw(ci, sz, 110.0, 1.0, Formulas.world_of(game.g))   # 그 보스의 월드
	var t: Texture2D = battle_view._b_pic
	ci.set_meta("kept", [t])
	var bs := t.get_size() * minf(220.0 / t.get_width(), 132.0 / t.get_height()) * Vector2(1.0, 1.0 + 0.012 * sin(Time.get_ticks_msec() * 0.003))
	ci.draw_texture_rect(t, Rect2(sz.x - 130.0 - bs.x / 2.0, sz.y - 12.0 - bs.y, -bs.x, bs.y), false, battle_view._b_tint)
	if game.boss_last[0] == game.g:
		var r := Rect2(12, 12, sz.x - 24.0, 28)
		ci.draw_rect(r, Color(0.05, 0.05, 0.12, 0.9))
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x * game.boss_last[1], r.size.y)), Color("d8342e"))
		_mid_text(ci, 33.0, sz.x, "남은 체력 %d%%" % ceili(game.boss_last[1] * 100.0), 20, Color.WHITE)
	else:
		ci.draw_rect(Rect2(12, 12, sz.x - 24.0, 28), Color(0.05, 0.05, 0.12, 0.8))
		_mid_text(ci, 33.0, sz.x, "전투력 x%s 필요" % NumFmt.korean(maxf(ceilf(10.0 / game.ratio()) / 10.0, 1.1)), 20, Color.WHITE)


func _attend_popup() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "출석 보상" + ("   누적 %d일" % game.attend_count if game.attend_count > 0 else "")
	var x2: bool = Ads.skip(game) and Ads.left(game, "attend") > 0   # 광고 제거를 사면 2배가 기본
	dlg.ok_button_text = "출석 받기"
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	var n := Daily.ATTEND_CYCLE.size()
	var today := game.attend_count % n
	var avb := VBoxContainer.new()
	avb.add_theme_constant_override("separation", 8)
	dlg.add_child(avb)
	var amt0 := Daily.attend_item(game, today)
	_pop_scene(avb, Vector2(624, 236), func(ci, sz): _attend_draw(ci, sz, today + 1, amt0))
	avb.add_child(hb)
	for i in range(n):
		var r := Daily.attend_item(game, i)
		var pc := PanelContainer.new()
		var st := UiTheme.tex("card_white", 8, 6)
		st.modulate_color = Color("ffb02e") if i == today else (Color("3a4a6a") if i < today else Color("2a3350"))
		pc.add_theme_stylebox_override("panel", st)
		pc.custom_minimum_size = Vector2(84, 96)
		var l := Label.new()
		l.text = _amt(r[1])
		l.add_theme_font_size_override("font_size", 22 if i < n - 1 else 26)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", Color.WHITE)
		var av := VBoxContainer.new()   # 날짜 / 그림 / 보상
		av.alignment = BoxContainer.ALIGNMENT_CENTER
		pc.add_child(av)
		var dl := l.duplicate() as Label
		dl.text = "✔" if i < today else "%d일" % (i + 1)
		av.add_child(dl)
		var aic := TextureRect.new()
		aic.texture = _it_icon(r, 44)
		aic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		var ahid := Daily.attend_hero(game, game.attend_count - today + i + 1) if i >= today else ""
		if ahid != "":
			aic.texture = _comp_face(game, ahid)
			aic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			aic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			aic.custom_minimum_size = Vector2(56, 44)
			l.text = dl.text
			dl.text = " "
			_rar_mark(pc, int(Companions.info(ahid)["rarity"]))
		av.add_child(aic)
		av.add_child(l)
		pc.modulate.a = 0.55 if i < today else 1.0
		hb.add_child(pc)
	dlg.confirmed.connect(func():
		_claim("출석 보상", func(): Daily.claim_attend(game)))
	if Ads.left(game, "attend") > 0 and not x2:   # [광고 보고 2배] — 출석 전에만
		var ax := dlg.add_button("광고 보고 2배 ▶", true, "x2")
		if game.attend_count > 0:   # 방치 보상 창과 같은 색. 게임이 처음 띄우는 창에서는 광고를 권하지 않음
			dlg.get_ok_button().theme_type_variation = "SubButton"
			_hl(ax, true)
		dlg.custom_action.connect(func(_a):
			dlg.hide()
			dlg.queue_free()
			_ad.call_deferred(func(): _claim("출석 보상", func(): Ads.watch(game, "attend"))))
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	add_child(dlg)
	dlg.popup_centered()


func _attend_draw(ci: CanvasItem, sz: Vector2, day: int, it: Array) -> void:
	_stage_draw(ci, sz, 150.0, 1.25)
	var box := UiTheme.sprite("chest_open")
	var gem := _it_icon(it, 84)
	ci.set_meta("kept", [box, gem])
	var c := Vector2(sz.x * 0.7, sz.y * 0.56)
	var t := Time.get_ticks_msec() / 1000.0
	for k in range(6, 0, -1):
		ci.draw_circle(c, 18.0 * k + 4.0 * sin(t * 2.0), Color(1.0, 0.85, 0.45, 0.07))
	var bw := 150.0
	ci.draw_texture_rect(box, Rect2(c - Vector2(bw / 2.0, 20.0), Vector2(bw, bw * box.get_height() / box.get_width())), false)
	ci.draw_texture(gem, c - gem.get_size() / 2.0 - Vector2(0, 40.0 + 5.0 * sin(t * 2.4)))
	var tx := "+" + _amt(it[1])
	_pic_text(ci, Vector2(c.x - get_theme_default_font().get_string_size(Lang.s(tx), HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x / 2.0, sz.y - 16.0), tx, 38, UiTheme.GOLD)
	_pic_text(ci, Vector2(16, 36), "%d일째" % day, 26, UiTheme.GOLD)
	var tk := UiTheme.icon("res://assets/icons/tab_패스.png", 34)   # 28번째마다 등급 선택권
	ci.get_meta("kept").append(tk)
	ci.draw_style_box(UiTheme.box(Color(0.05, 0.06, 0.14, 0.85), UiTheme.GOLD, 10, 2), Rect2(sz.x - 136, 10, 126, 42))
	ci.draw_texture(tk, Vector2(sz.x - 130, 14))
	_pic_text(ci, Vector2(sz.x - 90, 38), "%d / 28" % (game.attend_count % 28), 20, UiTheme.TEXT)


const GROUPS := {"성장·특성": ["성장", "특성"], "영웅·펫": ["영웅", "펫", "도감"], "장비·유물": ["장비", "유물"], "모험": ["던전", "도전"], "미션": ["일일", "이벤트", "업적", "패스"],   # G-4 — 이벤트 탭
	 "일괄": ["강화", "옵션", "정보"]}
const PAGE_TINT := {"성장·특성": Color(0.6, 1.5, 1.0), "장비·유물": Color(0.7, 1.4, 1.35), "영웅·펫": Color(1.0, 1.0, 1.2), "소환": Color(1.7, 0.85, 1.4), "모험": Color(2.0, 0.9, 0.95), "상점": Color(2.2, 1.2, 0.6), "미션": Color(1.7, 1.25, 0.75)}
const GROUP_ICON := {"성장·특성": "성장", "장비·유물": "장비", "영웅·펫": "영웅", "모험": "던전", "미션": "일일", "일괄": "강화"}


func _head_tabs(badge: Dictionary) -> void:   # 묶음 화면은 제목 자리에 탭 (목록 위 탭 줄과 겹친 테두리를 없앰)
	var gc := tabs.get_current_tab_control() as TabContainer
	var shown := 0
	for b: Button in head_tabs.get_children():
		var c: Control = b.get_meta("page")
		b.visible = c.get_parent() == gc and not gc.is_tab_hidden(gc.get_tab_idx_from_control(c))
		if b.visible:
			shown += 1
			_set_tab_on(b, gc.get_current_tab_control() == c)
			_dot_on(b, badge.has(String(c.name)) and gc.get_current_tab_control() != c)   # 이미 보고 있는 탭에는 점을 달지 않음
	head_tabs.visible = shown > 1
	page_title.visible = shown < 2
	page_icon.visible = shown < 4


func _build_groups() -> void:
	for g in GROUPS:
		var sub := TabContainer.new()
		sub.name = g
		sub.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sub.tabs_visible = false
		sub.deselect_enabled = true   # 안의 화면이 다 잠기면 고른 것이 없는 상태가 됨
		sub.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		tabs.add_child(sub)
		for nm in GROUPS[g]:
			var c := tabs.get_node_or_null(nm)
			if c == null:
				continue
			tabs.remove_child(c)
			sub.add_child(c)
			var hb := _btn(head_tabs, nm, _open_page.bind(nm))
			hb.set_meta("page", c)
			hb.custom_minimum_size.x = 104 if GROUPS[g].size() < 4 else 78


# 현재 보이는 가장 안쪽 페이지 (묶음 안의 탭까지)
func _cur() -> Control:
	var c := tabs.get_current_tab_control()
	while c is TabContainer:
		c = (c as TabContainer).get_current_tab_control()
	return c


var _pages := {}


func _find_page(nm: String) -> Node:
	if not _ready_done:   # 만드는 중에는 페이지가 스크롤·묶음 안으로 옮겨짐
		return tabs.find_child(nm, true, false)
	if not _pages.has(nm):
		_pages[nm] = tabs.find_child(nm, true, false)
	return _pages[nm]


# 효과음 (tools/gen_sfx.py 로 생성). 설정의 음소거로 끔
var sfx_mute := false
var _sfx_players := {}


func _battle_sfx(nm: String) -> void:   # 전투 효과음 — 절전 중과 소환·엔딩 장면 뒤에서는 끔
	if (sleep_layer == null or not sleep_layer.visible) and ending_layer == null and not get_children().any(func(c): return c.has_meta("cut")):
		_sfx(nm)


func _buzz(ms: int) -> int:   # 휴대폰 진동. 드물고 큰 순간에만 (SSR 이상 등장, 새 월드). 울린 길이를 돌려줌
	if not view_opt["buzz"] or ms <= 0:
		return 0
	Input.vibrate_handheld(ms)   # PC 에서는 아무 일도 없음. Android 로 내보낼 때 VIBRATE 권한이 필요
	return ms


const SFX_DB := {"boss_kill": -7.0, "s_fire": -4.0}   # 다른 소리보다 10 LU 넘게 튀던 것
const KILL_GAP := 5000   # 빠른 배속에서 보스 처치음은 이만큼(ms)에 한 번
var _kill_ms := -KILL_GAP


func _sfx(nm: String, pitch := 1.0) -> void:   # pitch: 소환 등급이 오를수록 높은 음
	if sfx_mute:
		return
	if nm == "boss_kill" and time_scale >= 10.0:
		if Time.get_ticks_msec() - _kill_ms < KILL_GAP:
			return
		_kill_ms = Time.get_ticks_msec()
	if not _sfx_players.has(nm):
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/sfx/%s.wav" % nm)
		if nm == "hit":   # 1분에 108번 나는 소리. 세 가지를 섞고 높이·크기도 조금씩 다르게
			var rz := AudioStreamRandomizer.new()
			for hs in [p.stream, load("res://assets/sfx/hit_2.wav"), load("res://assets/sfx/hit_3.wav")]:
				rz.add_stream(-1, hs)
			rz.random_pitch = 1.1
			rz.random_volume_offset_db = 2.0
			p.stream = rz
		add_child(p)
		_sfx_players[nm] = p
	_sfx_players[nm].volume_db = SFX_DB.get(nm, 0.0) + linear_to_db(maxf(float(vol["sfx"]), 0.0001))   # 효과음 음량
	_sfx_players[nm].pitch_scale = pitch
	_sfx_players[nm].play()


# 배경 음악 (tools/gen_bgm.py). 설정에서 끔
const BGM_DB := -5.0
var bgm: AudioStreamPlayer
var _bgm_tw: Tween


# 음량 설정 (0~1, 0이면 끔) — 세이브와 별도 파일(user://settings.cfg)에 저장해 다음 실행에도 유지
const SETTINGS_PATH := "user://settings.cfg"
var vol := {"bgm": 1.0, "sfx": 1.0}


func _load_vol() -> void:
	var c := ConfigFile.new()
	if c.load(SETTINGS_PATH) == OK:
		for k in vol:
			vol[k] = clampf(float(c.get_value("sound", k, 1.0)), 0.0, 1.0)
		time_scale = clampf(float(c.get_value("game", "time_scale", 1.0)), 1.0, 100.0)   # 고른 시간 배율 유지
		if bool(c.get_value("video", "fullscreen", false)) and DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:   # 저장된 전체 화면 적용
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, bool(c.get_value("video", "top", false)))
		for k in view_opt:
			view_opt[k] = bool(c.get_value("view", k, view_opt[k]))
	sfx_mute = float(vol["sfx"]) <= 0.0
	_fps()


var view_opt := {"dmg": true, "shake": true, "fx": true, "fps30": false, "sleep": OS.has_feature("mobile"), "buzz": OS.has_feature("mobile"), "bgmute": true}   # 이펙트 끄기, 자동 절전 (휴대폰만 처음부터 켜짐) / 피해 숫자·화면 흔들림·30프레임


func _fps() -> void:
	Engine.max_fps = 10 if _sleeping() or _away and OS.has_feature("mobile") else 30 if view_opt["fps30"] or _away else 60   # 수직 동기화를 무시하는 PC 가 있어 늘 묶어 둠


func _bgm_sleep() -> void:   # 절전에 들어가면 배경 음악을 줄여서 끄고, 풀면 이어서
	if bgm == null:
		return
	if _bgm_tw != null:
		_bgm_tw.kill()
	_bgm_tw = create_tween()
	if _sleeping():
		_bgm_tw.tween_property(bgm, "volume_db", -50.0, 1.0)
		_bgm_tw.tween_callback(func(): bgm.stream_paused = true)
	else:
		bgm.stream_paused = float(vol["bgm"]) <= 0.0
		_bgm_tw.tween_property(bgm, "volume_db", BGM_DB + linear_to_db(maxf(float(vol["bgm"]), 0.0001)), 1.0)


func _set_vol(k: String, v: float) -> void:
	vol[k] = v
	sfx_mute = float(vol["sfx"]) <= 0.0
	if bgm != null:
		bgm.stream_paused = float(vol["bgm"]) <= 0.0
		bgm.volume_db = BGM_DB + linear_to_db(maxf(float(vol["bgm"]), 0.0001))
	_cfg_save("sound", k, v)


func _cfg_save(sec: String, k: String, v: Variant) -> void:   # 설정 파일 한 값만 바꿔 저장
	if get_tree().get_script() != null:   # 점검·캡처에서는 설정도 쓰지 않음 (_save 와 같은 이유)
		return
	var c := ConfigFile.new()
	c.load(SETTINGS_PATH)
	c.set_value(sec, k, v)
	c.save(SETTINGS_PATH)


# 전체 화면 (F11 · Alt+Enter · 설정 체크박스), 설정 파일에 저장
var full_cb: BaseButton


func _set_full(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
	if full_cb != null:
		full_cb.set_pressed_no_signal(on)
	_cfg_save("video", "fullscreen", on)


func _start_bgm() -> void:
	_load_vol()
	bgm = AudioStreamPlayer.new()
	bgm.stream = load(bgm_path(1))
	bgm.stream.loop = true
	bgm.volume_db = -40.0
	add_child(bgm)
	bgm.play()
	bgm.stream_paused = float(vol["bgm"]) <= 0.0   # 저장된 음량 0이면 꺼진 채 시작
	create_tween().tween_property(bgm, "volume_db", BGM_DB + linear_to_db(maxf(float(vol["bgm"]), 0.0001)), 2.0)


# 월드마다 다른 배경 음악 . 환생 뒤 월드를 빠르게 지나갈 때 곡이 자꾸 바뀌지 않게 8초 머문 뒤에
var _bgm_w := 1
var _bgm_at := 0


static func bgm_path(w: int) -> String:
	return "res://assets/sfx/bgm_%d.ogg" % maxi(w, 1)


func _bgm_world(w: int) -> void:
	if bgm == null or w == _bgm_w or _sleeping():
		_bgm_at = 0
		return
	if _bgm_at == 0:
		_bgm_at = Time.get_ticks_msec()
	if Time.get_ticks_msec() - _bgm_at < 8000:
		return
	_bgm_at = Time.get_ticks_msec()   # 바뀌는 동안 다시 부르지 않게
	if _bgm_tw != null:
		_bgm_tw.kill()
	var tw := create_tween()
	_bgm_tw = tw
	tw.tween_property(bgm, "volume_db", -50.0, 1.2)
	tw.tween_callback(func():   # 바꾸기 전에 절전하면 깬 뒤 다시 바꿈
		_bgm_w = w
		bgm.stream = load(bgm_path(w))
		bgm.stream.loop = true
		bgm.play()
		bgm.stream_paused = float(vol["bgm"]) <= 0.0)
	tw.tween_method(func(k: float): bgm.volume_db = BGM_DB + linear_to_db(maxf(float(vol["bgm"]) * k, 0.0001)), 0.0, 1.0, 1.5)


const BTN_MIN_H := 48.0   # UI 평가 (tests/ui_audit.gd 기준)


func _btn(parent: Node, text: String, fn: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(fn)
	b.pressed.connect(_sfx.bind("click"))   # 클릭음
	b.custom_minimum_size.y = BTN_MIN_H   # UI 평가 — 기본 버튼 높이 34px(폰에서 약 17dp)이라 누르기 작음 → 48px. 따로 크기를 정한 버튼은 그 값이 덮어씀
	parent.add_child(b)
	return b


func _skill_slot(b: Button) -> void:   # 네모 스킬 칸 (장르 공통: 그림 + 위에서 걷히는 가림막 + 남은 초)
	b.custom_minimum_size = Vector2(66, 66)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_color_override("icon_disabled_color", Color.WHITE)
	b.add_theme_stylebox_override("disabled", UiTheme.tex("tab_off", 12, 6))
	b.clip_contents = true
	var sh := ColorRect.new()
	sh.name = "cd"
	sh.color = Color(0.02, 0.03, 0.08, 0.68)
	sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 4)
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sh)
	var on := ColorRect.new()   # 효과가 도는 동안 아래에 켜지는 줄
	on.name = "on"
	on.visible = false
	on.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.color = Color("ffe08a")
	on.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	on.offset_left = 6.0
	on.offset_right = -6.0
	on.offset_top = -9.0
	on.offset_bottom = -5.0
	b.add_child(on)
	var l := Label.new()
	l.name = "sec"
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08))
	b.add_child(l)


func _skill_slot_col(b: Button, col: Color) -> void:   # 등급 색 바탕
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb := UiTheme.tex("tile", 5, 5)   # 여덟 칸이 한꺼번에 번쩍이지 않게 장식 틀 없이 옅은 색
		sb.modulate_color = Color.from_hsv(col.h, col.s * 0.6, col.v).lightened(0.15 if st == "hover" else 0.0)
		b.add_theme_stylebox_override(st, sb)


func _tint(c: Control, nm: String, col: Color) -> void:   # 같은 색을 0.1초마다 다시 넣으면 엔진이 글자를 매번 새로 계산함 → 바뀔 때만
	if not c.has_theme_color_override(nm) or c.get_theme_color(nm) != col:
		c.add_theme_color_override(nm, col)


func _skill_slot_set(b: Button, left: float, cd: float, cd_max: float) -> void:   # left: 효과가 남은 초
	var sh: ColorRect = b.get_node("cd")
	sh.visible = cd > 0.0 and left <= 0.0
	sh.anchor_top = 1.0 - clampf(cd / maxf(cd_max, 0.1), 0.0, 1.0)
	var l: Label = b.get_node("sec")
	l.text = "%.0f" % ceilf(cd) if cd > 0.0 and left <= 0.0 else ""   # 효과가 도는 동안은 아래 줄만
	b.disabled = cd > 0.0
	(b.get_node("on") as ColorRect).visible = left > 0.0


var battle_box: MarginContainer
var wide_row: HBoxContainer
var auto_round: Button   # 전투가 화면 전체일 때의 둥근 자동 전투 단추


func _build_auto_round() -> void:
	auto_round = _btn(battle_view, "", func():
		game.skill_auto = not game.skill_auto
		_refresh())
	auto_round.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	auto_round.offset_left = -130.0
	auto_round.offset_right = -12.0
	auto_round.offset_top = -130.0
	auto_round.offset_bottom = -12.0
	for st in ["normal", "hover", "pressed"]:
		auto_round.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	auto_round.draw.connect(func():
		var on: bool = game.skill_auto
		var c := auto_round.size * 0.5
		if on:   # 켜져 있으면 금빛 테가 숨쉼
			var a := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.003)
			for i in range(4):
				auto_round.draw_arc(c, 57.0 + i * 2.0, 0.0, TAU, 64, Color(1.0, 0.75, 0.25, (0.4 - i * 0.09) * (0.5 + 0.5 * a)), 3.0, true)
		auto_round.draw_circle(c, 56.0, Color(0.05, 0.05, 0.12), true, -1.0, true)
		auto_round.draw_circle(c, 54.0, Color("ffd66b") if on else Color("6b7299"), true, -1.0, true)
		auto_round.draw_circle(c, 48.0, Color("a85a14") if on else Color("262d52"), true, -1.0, true)
		auto_round.draw_circle(c - Vector2(0, 3), 44.0, Color("d98a24") if on else Color("343d6b"), true, -1.0, true)
		var t := UiTheme.icon("res://assets/icons/stat_0.png", 60)
		var col := Color.WHITE if on else Color(0.65, 0.68, 0.8)
		for f: float in [-1.0, 1.0]:   # 엇갈린 두 칼
			auto_round.draw_set_transform(c - Vector2(0, 10), 0.0, Vector2(f, 1.0))
			auto_round.draw_texture_rect(t, Rect2(-30, -30, 60, 60), false, col)
		auto_round.draw_set_transform(Vector2.ZERO)
		var font := get_theme_default_font()
		var tx := Lang.s("자동 전투")
		auto_round.draw_string_outline(font, Vector2(0, c.y + 40), tx, HORIZONTAL_ALIGNMENT_CENTER, auto_round.size.x, 20, 9, Color(0.05, 0.04, 0.1))
		auto_round.draw_string(font, Vector2(0, c.y + 40), tx, HORIZONTAL_ALIGNMENT_CENTER, auto_round.size.x, 20, Color.WHITE if on else Color("c3cbf0")))


func _quest_look(plate: bool) -> void:   # 퀘스트 칸을 왼쪽 위 판으로, 메뉴를 열면 한 줄로
	quest_top.vertical = plate
	quest_side.vertical = plate
	quest_top.add_theme_constant_override("separation", 0 if plate else 14)
	quest_card.add_theme_stylebox_override("panel", UiTheme.hud_box() if plate else quest_box)
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if plate else TextServer.AUTOWRAP_OFF
	if not get_tree().process_frame.is_connected(quest_top.queue_sort):
		get_tree().process_frame.connect(quest_top.queue_sort, CONNECT_ONE_SHOT)   # 같은 순간에 닫고 열면 옛 글 폭으로 놓여 숫자와 겹침
	if plate:
		quest_card.position = Vector2(12, 8)
		quest_card.size = Vector2(306, 108)
		event_card.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		event_card.offset_left = 12.0
		event_card.offset_right = 490.0
		event_card.offset_top = -196.0
		event_card.offset_bottom = -116.0


var quest_top: BoxContainer
var quest_side: BoxContainer
var quest_box: StyleBox
var _side_cols: Array[Control] = []   # 전투 화면 양옆 버튼 열
var _ct_page := false   # 싸움이 끝나면 보던 메뉴로 돌아갈지


func _contest_open() -> void:
	for c in _side_cols:   # 싸움과 상관없는 버튼은 접음
		c.visible = false
	_ct_page = _ct_page or page_area.visible
	page_area.visible = false
	_layout_page(false)


func _contest_close() -> void:
	for c in _side_cols:
		c.visible = true
	page_area.visible = page_area.visible or _ct_page
	_ct_page = false
	_layout_page(page_area.visible)


func _build_battle(root: Node) -> void:
	battle = Label.new()
	battle.add_theme_font_size_override("font_size", 26)
	battle.visible = false
	root.add_child(battle)
	battle_view = BattleView.new()   # 임시 도형 전투 화면
	battle_view.theme = UiTheme.on_art()
	battle_view.contest_start.connect(_contest_open)
	battle_view.contest_done.connect(_contest_close)
	battle_view.on_hidden_flash = func(txt: String):
		if txt.begins_with("LEVEL UP"):
			return
		_page_note(txt)
	battle_view.on_fail = func():   # 초반에 다이아를 쥔 채 막히면 보스마다 한 번 강해지는 방법을 띄움
		if battle_view._fail_new:   # 막힌 보스에 거듭 도전할 때마다 울리지 않게 보스마다 한 번
			_battle_sfx("fail")
		var gk := "guide%d" % game.g
		if game.best < 1000 and game.gems >= 1000.0 and not _offered.has(gk) and not _modal_open() and (not page_area.visible or page_title.text == HOME_PAGE):
			_offered[gk] = true
			while battle_view._fail_t > 0.0:
				await get_tree().process_frame
			if _at_wall() and not _modal_open() and (not page_area.visible or page_title.text == HOME_PAGE):
				_grow_guide()
	battle_view.on_stage = func(): _open_page("도감")   # 스테이지 글 → 월드 지도(도감)
	battle_view.on_toast = func(txt: String): if not txt.ends_with("개방"): _open_page("이벤트" if txt.ends_with(" 시작") else "도전" if txt.begins_with("원정") else "특성" if txt.begins_with("자동 소환") else HOME_PAGE if txt.begins_with("승급") else txt.get_slice("[", 1).get_slice("]", 0) if txt.begins_with("도감 [") else ("업적" if txt.begins_with("업적") else "일일"))   # 알림 띠 누르면 해당 화면
	battle_view.on_goblin = func(): _event_press(0)
	battle_view.on_tap = func() -> bool:   # 탭 공격
		if battle_view.tap_hint:
			battle_view.tap_hint = false
			_cfg_save("tip", "tap", true)
		return game.tap()
	var tcfg := ConfigFile.new()   # 탭 안내는 한 번도 안 눌러 본 사람에게만
	tcfg.load(SETTINGS_PATH)
	battle_view.tap_hint = not bool(tcfg.get_value("tip", "tap", false))
	page_big = bool(tcfg.get_value("view", "page_big", false)) and get_tree().get_script() == null
	battle_view.opt = view_opt
	battle_view.sfx = _battle_sfx   # 타격음·보스 처치음 연결
	battle_box = MarginContainer.new()   # 양옆 여백 12를 되돌려 전투만 화면 끝까지
	battle_box.add_theme_constant_override("margin_left", -12)
	battle_box.add_theme_constant_override("margin_right", -12)
	root.add_child(battle_box)
	battle_box.add_child(battle_view)
	battle_box.size_flags_vertical = Control.SIZE_EXPAND_FILL   # 메인 화면에서 남는 세로 공간을 전투 화면이 차지
	var side := VBoxContainer.new()   # 전투 화면 왼쪽 빠른 아이콘 열 (보편적인 방치형의 이벤트 사이드바)
	side.position = Vector2(14, 72)
	side.add_theme_constant_override("separation", 3)
	battle_view.add_child(side)
	for it in [["일일", "미션"], ["이벤트", "이벤트"], ["패스", "패스"]]:
		var qb := _btn(side, it[1], func(): _close_page() if page_area.visible and page_title.text == it[0] else _open_page(it[0]))
		qb.add_theme_font_size_override("font_size", 18)
		qb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		qb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		qb.expand_icon = true
		qb.custom_minimum_size = Vector2(64, 66)
		qb.add_theme_constant_override("icon_max_width", 40)
		UiTheme.overlay(qb, true)
		var ip := "res://assets/icons/tab_%s.png" % it[0]
		if ResourceLoader.exists(ip):
			qb.icon = UiTheme.icon(ip)
		var dt := Panel.new()
		var dsb := UiTheme.dot_box()
		dt.add_theme_stylebox_override("panel", dsb)
		dt.size = Vector2(14, 14)
		dt.position = Vector2(46, 0)
		dt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		qb.add_child(dt)
		side_dots[it[0]] = dt
		side_btns[it[0]] = qb
	var rside := BoxContainer.new()   # 전투 화면 오른쪽 — 우편함·빠른 사냥 (방치형 공통). 메뉴가 열리면 보스를 가리지 않게 아래 AUTO 옆 가로줄
	rside.vertical = true
	_side_cols = [side, rside]
	rside.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	rside.offset_left = -84
	rside.offset_right = -12
	rside.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	rside.offset_top = 70
	rside.add_theme_constant_override("separation", 4)
	battle_view.add_child(rside)
	mail_btn = _btn(rside, "우편", _mail_popup)
	qh_btn = _btn(rside, "사냥", _qh_popup)
	lim_btn = _btn(rside, "", func():   # 한정 패키지: 먼저 닫히는 것의 남은 시간
		_open_page("상점")
		_shop_go("한정"))
	lim_btn.custom_minimum_size = Vector2(66, 60)
	lim_btn.add_theme_font_size_override("font_size", 18)
	lim_btn.icon = UiTheme.icon("res://assets/art/chest.png")
	lim_btn.expand_icon = true
	lim_btn.add_theme_constant_override("icon_max_width", 40)
	lim_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	lim_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.overlay(lim_btn, true)
	for rb in [mail_btn, qh_btn]:
		rb.custom_minimum_size = Vector2(66, 48)
		rb.add_theme_font_size_override("font_size", 18)
		var rart := "tab_우편" if rb == mail_btn else "tab_사냥"   # 왼쪽 열과 같은 그림 버튼
		if ResourceLoader.exists("res://assets/art/%s.png" % rart):
			rb.icon = UiTheme.icon("res://assets/art/%s.png" % rart)
			rb.expand_icon = true
			rb.custom_minimum_size = Vector2(66, 66)
			rb.add_theme_constant_override("icon_max_width", 40)
			rb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			rb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UiTheme.overlay(rb, true)
	mail_dot = Panel.new()
	var mdsb := UiTheme.dot_box()
	mail_dot.add_theme_stylebox_override("panel", mdsb)
	mail_dot.size = Vector2(14, 14)
	mail_dot.position = Vector2(48, 0)
	mail_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mail_btn.add_child(mail_dot)
	qh_dot = mail_dot.duplicate()   # 무료가 남으면 글 대신 빨간 점
	qh_btn.add_child(qh_dot)
	wide_row = HBoxContainer.new()   # 전투가 화면 전체일 때 자동 전투 단추 위의 설정·절전·배속
	wide_row.add_theme_constant_override("separation", 12)
	battle_view.add_child(wide_row)
	var gear_btn := _btn(wide_row, "", func(): _open_page("설정"))
	speed_btn = _btn(wide_row, "", func():   # 배속 버튼 (2배속 구매 시 켜고 끄기, 미구매면 상점으로)
		if game.owned["speed2x"]:
			game.speed_on = not game.speed_on
		else:
			_open_page("상점")
			_shop_go("다이아")
		_refresh())
	speed_btn.custom_minimum_size = Vector2(84, 60)
	speed_btn.add_theme_font_size_override("font_size", 18)
	var sleep_btn := _btn(wide_row, "", func(): _sleep_on())   # 절전(방치) 모드 버튼
	wide_row.move_child(sleep_btn, 1)
	sleep_btn.tooltip_text = "절전"
	gear_btn.tooltip_text = "설정"
	side_extra.append(sleep_btn)
	UiTheme.overlay(speed_btn, false)
	UiTheme.overlay(sleep_btn, false)
	UiTheme.overlay(gear_btn, false)
	for si in [[speed_btn, "fast"], [sleep_btn, "moon"], [gear_btn, "tab_설정"]]:
		si[0].icon = UiTheme.icon("res://assets/icons/%s.png" % si[1] if si[1] == "tab_설정" else "res://assets/art/%s.png" % si[1], 24)
		si[0].icon_alignment = HORIZONTAL_ALIGNMENT_LEFT if si[0] == speed_btn else HORIZONTAL_ALIGNMENT_CENTER
	for wb: Button in [gear_btn, sleep_btn]:
		wb.custom_minimum_size = Vector2(64, 60)
	wide_row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	wide_row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	wide_row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	wide_row.position += Vector2(-12, -138)
	for ec in [["cp", "stat_3"], ["dash", "tab_특성"]]:   # 돌발 이벤트 버프(각성·질풍) 남은 시간
		var eb := _btn(battle_view, "", func(): pass)
		eb.custom_minimum_size = Vector2(74, 48)
		eb.add_theme_font_size_override("font_size", 18)
		eb.icon = UiTheme.icon("res://assets/art/%s.png" % ec[1], 20)
		eb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		eb.visible = false
		_chip_lit(eb, true)
		_ev_chips.append(eb)
	chips = GridContainer.new()   # 접속 선물·버프 칩: 아래로 이으면 뒷줄 영웅을 가려서 아이콘 열 옆 하늘에 둠
	chips.position = Vector2(84, 76)
	chips.add_theme_constant_override("h_separation", 6)
	chips.add_theme_constant_override("v_separation", 6)
	battle_view.add_child(chips)
	for eb in _ev_chips:
		eb.reparent(chips)
	gift_btn = _btn(chips, "", func():   # 접속 선물 칩 — 남은 시간 / 받기
		_claim("접속 선물", func():
			while Daily.claim_gift(game) > 0.0:
				pass))
	gift_btn.custom_minimum_size = Vector2(64, 48)
	gift_btn.add_theme_font_size_override("font_size", 18)
	UiTheme.overlay(gift_btn, false)
	gift_btn.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 20)   # 무엇의 시간인지 그림으로
	for bk in ["gold", "atk"]:   # 버프 칩 — 켜져 있으면 남은 시간, 꺼져 있으면 누르면 광고 보고 켜기 (상용 공통)
		var key: String = bk
		var bb := _btn(chips, "", func():   # 꽉 찼을 때 눌러 광고 횟수를 버리지 않게
			if Ads.full(game, key):
				battle_view.flash("적용 중" if key == "atk" and Ads.skip(game) else "최대 2시간")
			else:
				_ad(func(): Ads.watch(game, key); _refresh()))
		bb.custom_minimum_size = Vector2(74, 48)
		bb.add_theme_font_size_override("font_size", 18)
		buff_btns[key] = bb
		bb.icon = UiTheme.icon("res://assets/icons/cur_gold.png" if key == "gold" else "res://assets/art/role_1.png", 20)
		UiTheme.overlay(bb, false)
		side_extra.append(bb)
	var cpb := _btn(battle_view, "캐릭터 정보", func(): _show_cp_detail())
	UiTheme.overlay(cpb, false)
	cpb.visible = false   # 초상화·전투력을 누르면 되므로 버튼은 뺌
	battle_view.on_cp = _show_cp_detail
	cpb.custom_minimum_size = Vector2(0, 36)
	cpb.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	cpb.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	cpb.position += Vector2(-12, 46)
	cpb.add_theme_font_size_override("font_size", 18)
	grow_btn = _btn(battle_view, "강해지기", func(): _grow_guide())   # 보스에 막혔을 때만 보이는 성장 가이드 (상용 공통)
	grow_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	grow_btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	grow_btn.position += Vector2(-12, 86)
	grow_btn.add_theme_font_size_override("font_size", 18)
	_hl(grow_btn, true)
	grow_btn.visible = false
	var bbox := HBoxContainer.new()   # G-3 — 장르 공통: 보스에 지면 [보스 도전] 버튼 + 자동 도전 토글
	bbox.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	bbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	battle_view.add_child(bbox)
	boss_btn = _btn(bbox, "보스 도전", func():
		game.challenge_boss()
		_refresh())
	boss_btn.add_theme_font_size_override("font_size", 18)
	boss_btn.add_theme_color_override("font_color", Color(1, 0.5, 0.4))
	boss_auto_btn = CheckButton.new()
	boss_auto_btn.text = "자동 도전"
	boss_auto_btn.custom_minimum_size.y = BTN_MIN_H
	_toggle_chip(boss_auto_btn)
	boss_auto_btn.toggled.connect(func(on: bool): game.boss_auto = on)
	bbox.add_child(boss_auto_btn)
	grow_btn.get_parent().remove_child(grow_btn)   # G-6 — [⚡ 강해지기]를 오른쪽 위(우편 버튼과 겹침) → 보스 도전 줄로
	grow_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	grow_btn.position = Vector2.ZERO
	bbox.add_child(grow_btn)
	bbox.visible = false
	skill_auto_btn = CheckButton.new()
	skill_auto_btn.text = "AUTO"
	skill_auto_btn.custom_minimum_size.y = BTN_MIN_H
	skill_auto_btn.toggled.connect(func(on): game.skill_auto = on)
	battle_view.add_child(skill_auto_btn)
	skill_auto_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	skill_auto_btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	skill_auto_btn.grow_vertical = Control.GROW_DIRECTION_BEGIN
	skill_auto_btn.position += Vector2(-14, -10)
	_toggle_chip(skill_auto_btn)
	_build_auto_round()
	var csk := HBoxContainer.new()   # 편성 영웅 스킬 (왼쪽 아래) — 영웅마다 자기 스킬 버튼, AUTO 가 꺼져 있으면 직접 눌러 발동
	csk.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	csk.grow_vertical = Control.GROW_DIRECTION_BEGIN
	csk.position += Vector2(14, -10)
	csk.add_theme_constant_override("separation", 4)
	battle_view.add_child(csk)
	for ci in range(Companions.SLOTS):
		var cb := _btn(csk, "", func():
			var pid: Array = Companions.party(game)
			if ci < pid.size():
				Companions.cast(game, pid[ci])
			_refresh())
		_skill_slot(cb)
		cb.clip_text = true
		cb.expand_icon = false
		cb.add_theme_font_size_override("font_size", 18)
		cb.visible = false
		comp_sk_btns.append(cb)
	bar = _pbar()
	bar.custom_minimum_size = Vector2(0, 22)
	bar.visible = false
	root.add_child(bar)
	world_label = Label.new()
	world_label.visible = false
	root.add_child(world_label)
	var qbox := _card(root)   # 가이드 퀘스트 카드 (전투 화면 바로 아래)
	var qrow := HBoxContainer.new()
	qbox.add_child(qrow)
	quest_card = qbox.get_parent()
	quest_box = quest_card.get_theme_stylebox("panel")
	quest_card.gui_input.connect(func(ev: InputEvent):   # 작은 [이동]·[받기]만이 아니라 줄 전체가 눌림
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and quest_btn.visible:
			quest_btn.pressed.emit())
	event_box = HBoxContainer.new()   # 돌발 이벤트는 퀘스트 줄 자리에
	event_card = _card(root).get_parent()
	event_card.get_child(0).add_child(event_box)
	var esb := UiTheme.box(Color("4a2f6e"), UiTheme.GOLD, 10, 2)
	esb.content_margin_left = 12
	esb.content_margin_right = 12
	esb.content_margin_top = 8
	esb.content_margin_bottom = 8
	event_card.add_theme_stylebox_override("panel", esb)
	event_card.visible = false
	quest_label = Label.new()
	quest_label.add_theme_font_size_override("font_size", 18)
	var qcol := VBoxContainer.new()   # 퀘스트 글 아래 얇은 진행 막대 (장르 표준)
	qcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	qcol.add_theme_constant_override("separation", 2)
	qrow.add_child(qcol)
	var qtop := BoxContainer.new()
	quest_top = qtop   # 글 오른쪽에 열 칸 표시 (다 차면 큰 보상)
	qcol.add_child(qtop)
	qtop.add_child(quest_label)
	quest_pips = Control.new()
	quest_pips.custom_minimum_size = Vector2(150, 18)
	quest_pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	quest_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quest_pips.draw.connect(func():
		var done: int = game.quest_idx % Tutorial.QUEST_LAP
		for k in range(Tutorial.QUEST_LAP - 1):
			var at := Vector2(6 + k * 14, 9)
			quest_pips.draw_circle(at, 5.0, Color(0.03, 0.03, 0.09))
			quest_pips.draw_circle(at, 3.6, UiTheme.GOLD if k < done else Color("4a5488"))
		var gt := UiTheme.icon("res://assets/icons/cur_gem.png", 24)
		quest_pips.draw_texture_rect(gt, Rect2(127, -2, 22, 22), false, Color.WHITE if done == Tutorial.QUEST_LAP - 1 else Color(0.75, 0.75, 0.85)))
	qtop.add_child(quest_pips)
	quest_prog = _pbar()
	quest_prog.show_percentage = false
	quest_prog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quest_prog.custom_minimum_size.y = 8
	qcol.alignment = BoxContainer.ALIGNMENT_CENTER
	qcol.add_child(quest_prog)
	quest_num = Label.new()
	quest_num.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	quest_num.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	qtop.add_theme_constant_override("separation", 14)
	qtop.add_child(quest_num)
	qtop.move_child(quest_num, 1)
	quest_gem = HBoxContainer.new()   # 끝내기 전에도 보상이 보이게
	quest_gem.add_theme_constant_override("separation", 3)
	quest_side = BoxContainer.new()
	quest_side.alignment = BoxContainer.ALIGNMENT_CENTER
	qrow.add_child(quest_side)
	quest_side.add_child(quest_gem)
	quest_gem.alignment = BoxContainer.ALIGNMENT_CENTER
	_pic(quest_gem, UiTheme.icon("res://assets/icons/cur_gem.png", 24), 24)
	var qgl := Label.new()
	qgl.text = str(int(Tutorial.QUEST_GEMS))
	qgl.add_theme_font_size_override("font_size", 18)
	quest_gem.add_child(qgl)
	quest_gem.set_meta("n", qgl)
	quest_btn = _btn(quest_side, "보상 받기", func():
		if Tutorial.claim_unlock(game):   # 새로 열린 콘텐츠: 받고 바로 그 화면으로
			_sfx("enhance")
			_open_page(Tutorial.UNLOCKS[game.unlock_got - 1][2])
			_refresh()
			return
		if not Tutorial.quest_ready(game):   # 아직이면 바로 가기
			var qk: String = Tutorial.quest_def(game)[0]
			if _at_wall() and (qk in ["stage", "kill"] or (qk == "upg" and game.best_stat() < 0)):
				_grow_guide()
			elif qk == "qh":
				_qh_popup()
			else:
				_open_page(Tutorial.quest_page(game))
				var qat: Array = Tutorial.grow_at(game) if qk == "grow" else []   # 골드·재료 강화는 안쪽 [강화] 탭에 있음
				if not qat.is_empty() and qat[1] == 1:
					enh_titles[qat[0]].pressed.emit()
				if Tutorial.quest_page(game) == "성장":
					var qtw := create_tween().set_loops(3)
					qtw.tween_property(grow_all_btn, "modulate", Color(1.25, 1.25, 1.25), 0.2)
					qtw.tween_property(grow_all_btn, "modulate", Color.WHITE, 0.2)
			return
		var qg := int(Tutorial.quest_gems(game))
		if Tutorial.claim_quest(game):
			_sfx("click" if qg <= int(Tutorial.QUEST_GEMS) else "enhance")
			battle_view.flash("퀘스트 완료!  다이아 +%d" % qg)
		_refresh())
	quest_btn.custom_minimum_size.x = 64   # 영어 "Go" 도 누르기 쉽게
	qrow.custom_minimum_size.y = quest_btn.get_combined_minimum_size().y   # [이동]이 숨어도 줄 높이는 그대로
	msg_box = PanelContainer.new()   # 맨 글자로 떠 있던 안내·공지를 어두운 시스템 메시지 상자에 담음
	msg_box.add_theme_stylebox_override("panel", UiTheme.tex("chip", 12, 6))
	root.add_child(msg_box)
	msg_box.size_flags_vertical = Control.SIZE_EXPAND_FILL   # 세로 화면 — 메뉴가 닫혀 있으면 전투 화면 아래 남는 공간을 소식 칸이 채움
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 2)
	msg_box.add_child(mv)
	hint = Label.new()
	hint.add_theme_font_size_override("font_size", 18)
	mv.add_child(hint)
	ticker_label = Label.new()   # 가짜 서버 공지
	ticker_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ticker_label.add_theme_font_size_override("font_size", 18)
	mv.add_child(ticker_label)
	line_label = Label.new()
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.add_theme_font_size_override("font_size", 18)
	mv.add_child(line_label)
	# 엔딩 연출 패널 (피날레 / 운영팀 메일 / 컷신). 필요할 때만 보임
	finale_box = PanelContainer.new()
	finale_box.add_theme_stylebox_override("panel", UiTheme.box(Color(0.3, 0.05, 0.1), Color(0.95, 0.3, 0.25), 12))
	var frow := HBoxContainer.new()
	frow.add_theme_constant_override("separation", 12)
	finale_box.add_child(frow)
	var fpic := TextureRect.new()
	fpic.texture = UiTheme.sprite("boss_10")
	fpic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fpic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fpic.custom_minimum_size = Vector2(76, 76)
	frow.add_child(fpic)
	var fcol := VBoxContainer.new()
	fcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fcol.alignment = BoxContainer.ALIGNMENT_CENTER
	frow.add_child(fcol)
	finale_label = Label.new()
	finale_label.add_theme_font_size_override("font_size", 22)
	finale_label.add_theme_color_override("font_color", UiTheme.GOLD)
	fcol.add_child(finale_label)
	finale_bar = _bar(fcol)[0]
	finale_btn = _btn(frow, "막기", func():
		if game.cancel_payment():
			battle_view.flash("막았다!")
			_sfx("hit")
		_refresh())
	finale_btn.custom_minimum_size = Vector2(150, 68)
	finale_btn.add_theme_font_size_override("font_size", 24)
	_hl(finale_btn, true)
	root.add_child(finale_box)
	mail_box = HFlowContainer.new()
	mail_label = Label.new()
	mail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 긴 메일 글은 줄바꿈
	mail_label.custom_minimum_size = Vector2(620, 0)
	mail_box.add_child(mail_label)
	for i in range(PlayerGame.MAIL_ANSWERS.size()):
		_btn(mail_box, PlayerGame.MAIL_ANSWERS[i], func(): game.answer_mail(i); _refresh())
	btn_block = _btn(mail_box, "메일 차단", func(): game.block_mail(); _refresh())
	root.add_child(mail_box)
	cut_box = HFlowContainer.new()
	cut_label = Label.new()
	cut_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cut_label.custom_minimum_size = Vector2(620, 0)
	cut_box.add_child(cut_label)
	_btn(cut_box, "건너뛰기 (원정 기록 보기)", func(): game.cutscene_seen = true; _open_page("리포트"))
	root.add_child(cut_box)
	var row := HBoxContainer.new()
	root.add_child(row)
	promo_row = row
	btn_promote = _btn(row, "승급", func():
		var pn := 0
		while game.promote():
			pn += 1
		if pn > 0:
			_promo_band(pn)
			if grow_dg_btn.is_visible_in_tree():
				_boost(grow_dg_btn.get_parent(), "+%d" % pn)
		_refresh())
	btn_prestige = _btn(row, "환생", func(): _prestige_popup())
	# 돌발 이벤트 카드 (24 문서). 미니게임은 차기, 지금은 [처리] 한 번 클릭
	buff_label = Label.new()
	row.add_child(buff_label)


func _promo_band(n: int) -> void:   # 승급 띠. 10단을 넘으면 새 모험단 이름으로
	var t := game.tier
	var x := "   전투력 +%s%%" % _short_pct((pow(Formulas.TIER_MULT, n) - 1.0) * 100.0)
	battle_view.banner((("%s 모험단 승급!" % BattleView.RANKS[mini(t / 10, BattleView.RANKS.size()) - 1][0]) if t / 10 > (t - n) / 10 else "승급 %d단" % t if n == 1 else "승급 %d ▶ %d단" % [t - n, t]) + x)
	battle_view.power_up()
	_sfx("promote")


# ── 시스템 페이지 (장비·스킬·영웅·펫·유물): 소환 · 강화 · 전용 장비·옵션을 한곳에 ──
var sys_info := {}
var sys_hold := {}
var enh_titles := {}
var opt_titles := {}


# 카드 — 둥근 패널 안에 세로 상자. 반환값에 자식을 붙인다
func _pbar() -> ProgressBar:   # 다 차면 금색이 되는 막대
	var b := ProgressBar.new()
	var tint := func(_v = 0.0):
		var full: bool = b.max_value > 0.0 and b.value >= b.max_value
		if b.get_meta("full", false) != full:
			b.set_meta("full", full)
			if full:
				b.add_theme_stylebox_override("fill", UiTheme.bar_fill(UiTheme.BAR_FULL, 4))
			else:
				b.remove_theme_stylebox_override("fill")
	b.value_changed.connect(tint)
	b.changed.connect(tint)
	return b


func _bar_text(b: ProgressBar) -> Label:   # 막대 가운데 글
	var l := Label.new()
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.08))
	l.grow_vertical = Control.GROW_DIRECTION_BOTH
	b.add_child(l)
	return l


func _card(parent: Node) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 12, 8))
	parent.add_child(pc)
	var cv := VBoxContainer.new()
	pc.add_child(cv)
	return cv


func _card_head(cv: VBoxContainer, deco := true) -> VBoxContainer:   # 화면마다 하나뿐인 머리 카드: 더 밝고 양 끝에 마름모 무늬 (안에 칸이 많으면 무늬는 뺌)
	var pc: PanelContainer = cv.get_parent()
	pc.add_theme_stylebox_override("panel", UiTheme.tex("panel_head", 12, 8))
	if not deco:
		return cv
	pc.draw.connect(func():
		for i in range(5):
			var r := 34.0 - i * 5.0
			for sd: float in [0.0, 1.0]:
				var c := Vector2(lerpf(24.0 + i * 38.0, pc.size.x - 24.0 - i * 38.0, sd), pc.size.y / 2.0)
				r = minf(r, pc.size.y / 2.0 - 5.0)
				pc.draw_colored_polygon(PackedVector2Array([c - Vector2(r * 0.6, 0), c - Vector2(0, r), c + Vector2(r * 0.6, 0), c + Vector2(0, r)]), Color(1, 1, 1, 0.16 - i * 0.025)))
	return cv


func _card_tint(pc: Control, col: Color, a := 0.42) -> void:   # 카드 왼쪽에 종류 색 띠와 옅은 색 (모두 같은 파란 상자로 보이지 않게)
	pc.draw.connect(func():
		var s := pc.size
		pc.draw_polygon(PackedVector2Array([Vector2(4, 4), Vector2(s.x * 0.55, 4), Vector2(s.x * 0.55, s.y - 5), Vector2(4, s.y - 5)]), PackedColorArray([Color(col, a), Color(col, 0.0), Color(col, 0.0), Color(col, a)]))
		pc.draw_rect(Rect2(3, 7, 5, s.y - 17), Color(col, 0.95)))


func _segments(parent: VBoxContainer, names: Array) -> Array:   # 화면 안 나누기 [[버튼들], [상자들]]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	var bs: Array = []
	var vs: Array = []
	for i in range(names.size()):
		var bx := VBoxContainer.new()
		bx.visible = i == 0
		vs.append(bx)
		var b := _btn(row, names[i], func():
			if not vs[i].visible:
				_slide_in(vs[i])
			for k in range(vs.size()):
				vs[k].visible = k == i
				bs[k].set_meta("on_seg", k == i)
				_set_tab_on(bs[k], k == i)
			var up: Node = row
			while up != null and not up is ScrollContainer:
				up = up.get_parent()
			if up != null:
				(up as ScrollContainer).scroll_vertical = 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = BTN_MIN_H
		b.set_meta("line", true)
		bs.append(b)
	for bx in vs:
		parent.add_child(bx)
	for k in range(bs.size()):
		_set_tab_on(bs[k], k == 0)
	return [bs, vs]


var sys_stage := {}   # [배너 자리, 첫 상자, 강화 상자] 종류별
var grow_segs := {}   # [강화 상자, 옵션 상자]
var opt_top := {}   # 맨 위에 놓인 옵션 종류 (룬 수와 [100회]를 거기에만)


func _refresh_stage() -> void:
	for si: int in sys_stage:
		var box: HBoxContainer = sys_stage[si][0]
		var low: bool = not page_big
		if _ticking and not (box.get_parent() as Control).is_visible_in_tree():
			continue
		var on: bool = (_spare_h() >= 200.0 and not page_big or si == Companions.SYS and (page_big or not sys_stage[si][2].visible or not enh_spare[si].any(func(sb): return sb.visible))) and not sys_stage[si][1].visible and not (si == Companions.SYS and bond_ui["box"].visible)
		enh_all[si].custom_minimum_size.y = 72 if page_big else 56
		enh_all[si].add_theme_font_size_override("font_size", 24)
		for es in ([si] if si == Companions.SYS else [0, 3, 4]):
			_grow_size(es)
		box.visible = on
		if not box.is_visible_in_tree():
			continue
		var is_c := si == Companions.SYS
		var pt := Companions.party(game)
		var own: Array = (Companions.all if is_c else Codex.list(si)).filter(func(x): return Companions.owned(game, x["id"]) if is_c else Codex.copies(game, x["id"]) > 0)
		var key := func(x) -> Array: return [int(is_c and pt.has(x["id"])), x["rarity"], Companions.star(game, x["id"]) if is_c else Codex.lv(game, x["id"])]
		own.sort_custom(func(a, b): return key.call(a) > key.call(b))
		own = own.slice(0, 5)
		box.modulate = Color(0.42, 0.42, 0.55) if own.is_empty() else Color.WHITE
		if own.is_empty():
			own = (Companions.all if is_c else Codex.list(si)).filter(func(x): return x["rarity"] == 2).slice(0, 5)
		box.visible = not own.is_empty()
		var sig := str(own.map(func(x): return x["id"]), game.pool_world(), low, int(_spare_h()))
		if own.is_empty() or box.get_meta("sig", "") == sig:
			continue
		box.set_meta("sig", sig)
		box.set_meta("low", low)
		for ch in box.get_children():
			ch.queue_free()
		_summon_banner(box, si, own)


func _grow_size(si: int) -> void:   # 강화 칸과 옵션 줄의 크기. 장비·펫·유물은 한 화면에 셋이라 한 줄에 세 칸
	var hero := si == Companions.SYS
	var big := page_big and hero
	for tb in enh_btns[si]:
		var sprow := 32 if enh_spare[si].any(func(sb): return sb.visible) else 0
		tb.custom_minimum_size.y = ((206 - sprow) * 2 - 80) / 3 if big else 166 if hero else 180 if page_big else 92
		var esl: Label = tb.get_node("sub")
		esl.offset_left = 90.0 if big else 110.0 if hero else 60.0
		esl.add_theme_font_size_override("font_size", 20 if big else 18)
		(tb.get_parent() as GridContainer).columns = 1 if big else 2 if hero else 3
		if not tb.has_meta("wide") or tb.get_meta("wide") != big:
			tb.set_meta("wide", big)
			var ipx := 72 if big else 96 if hero else 44
			tb.icon = UiTheme.icon("res://assets/icons/%s.png" % _enh_icon(si, enh_btns[si].find(tb)), ipx)
			tb.add_theme_constant_override("icon_max_width", ipx)
			tb.add_theme_font_size_override("font_size", 24 if big else 22 if hero else 19)
			(tb.get_node("gain") as Label).add_theme_font_size_override("font_size", 22 if big else 18)
	opt_rows[si][0].custom_minimum_size.y = 84 if big else 0
	for sl in opt_slots[si]:
		sl[3].custom_minimum_size.y = 112 if big else 60 if page_big else 40
		if sl[3].get_meta("wide", false) != page_big:
			sl[3].set_meta("wide", page_big)
			sl[3].add_theme_font_size_override("font_size", 21 if page_big else 18)
			sl[4].custom_minimum_size.x = 60 if page_big else 40
			sl[0].custom_minimum_size.x = 150 if page_big else 210
			for wb in [sl[0], sl[1]]:
				wb.custom_minimum_size.y = 64 if page_big else 0
				wb.size_flags_vertical = Control.SIZE_SHRINK_CENTER if page_big else Control.SIZE_FILL


func _build_system_pages() -> void:
	for si: int in PlayerGame.SYS:
		var pg := VBoxContainer.new()
		pg.name = PlayerGame.SYSTEM_NAMES[si]
		tabs.add_child(pg)
		var own := si == 0 or si == Companions.SYS   # 펫과 유물의 강화·옵션은 장비 화면에 모음
		var seg := _segments(pg, ["편성" if si == Companions.SYS else "목록"] + (["강화", "옵션"] if own else []) + (["인연"] if si == Companions.SYS else []))   # 긴 목록 맨 아래에 묻혀 있던 강화·옵션을 위 버튼으로
		var stg := HBoxContainer.new()
		pg.add_child(stg)
		pg.move_child(stg, 1)
		stg.visible = false
		if own:
			sys_stage[si] = [stg, seg[1][0], seg[1][1]]
		for sb in seg[0]:
			sb.pressed.connect(_refresh_stage)
		var v: VBoxContainer = seg[1][0]
		var head := HBoxContainer.new()
		v.add_child(head)
		var ic := TextureRect.new()
		ic.texture = UiTheme.icon("res://assets/icons/sys_%d.png" % si)
		ic.texture_filter = UiTheme.FILTER
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		head.add_child(ic)
		var il := Label.new()
		il.add_theme_font_size_override("font_size", 18)
		head.add_child(il)
		sys_info[si] = il
		head.visible = false
		var hl := Label.new()   # 등급별 보유 장수 (비어 있는 초반에도 페이지에 내용이 있게)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		v.add_child(hl)
		sys_hold[si] = hl
		hl.visible = false
		if si == 0:   # G-14 — 장르 공통: 장비 화면 맨 위에 착용 칸 6개
			var eqr := Control.new()   # 크게 볼 때는 가운데 용사, 양옆에 세 칸씩 (장르 공통 착용 화면)
			eqr.custom_minimum_size.y = 156
			eqr.set_meta("big", 486)
			eqr.set_meta("small", 156)
			banner_pics.append(eqr)
			eqr.clip_contents = true
			eqr.draw.connect(func(): _doll_draw(eqr, eqr.size))
			eqr.resized.connect(func(): _doll_place(eqr))
			v.add_child(eqr)
			for k in range(EQ_SLOTS.size()):
				var eb := _btn(eqr, "", func(): if _eq_id(0, k) != "": _codex_detail(_eq_id(0, k)) else: _open_summon(0))   # 빈 칸을 누르면 장비 소환으로
				_tile(eb, Vector2(0, 112), 74)
				eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				eq_slots.append(eb)
		if Items.SYS.has(si):
			_build_items(v, si)
		elif Codex.SYS.has(si):   # 장비·유물 — 등급 도감 (codex.gd)
			_build_codex_grid(v, si)
		elif si == Companions.SYS:   # 영웅 — 핵심 뽑기 (companions.gd)
			_build_comp(v)
			_build_bonds(seg[1][3])
		if own:
			enh_titles[si] = seg[0][1]
			opt_titles[si] = seg[0][2]
			grow_segs[si] = [seg[1][1], seg[1][2]]
			enh_all[si].get_parent().remove_child(enh_all[si])
			seg[1][1].add_child(enh_all[si])   # 화면에 하나, 맨 위
			opt_titles[si].pressed.connect(_opt_order.bind(si))
		else:
			enh_all[si].visible = false
			seg[0][0].get_parent().visible = false
		var at: Array = grow_segs[si if own else 0]
		var card: Control = enh_cards[si]
		card.get_parent().remove_child(card)
		card.size_flags_horizontal = Control.SIZE_FILL
		at[0].add_child(card)
		for r in opt_rows[si]:
			r.get_parent().remove_child(r)
			at[1].add_child(r)


func _opt_order(si: int) -> void:   # 열 때 할 일이 있는 종류를 위로. 돌리는 동안에는 자리를 바꾸지 않음
	var on: Array = [si] if si == Companions.SYS else [0, 3, 4]
	on.sort_custom(func(a, b): return int(not _opt_todo(a)) * 10 + a < int(not _opt_todo(b)) * 10 + b)
	for k in range(on.size()):
		for q in range(2):
			opt_rows[on[k]][q].get_parent().move_child(opt_rows[on[k]][q], k * 2 + q)
	opt_top[si] = on[0]
	_refresh_options()


func _opt_todo(s: int) -> bool:
	return Options.empty(game, s) or Options.spare(game, s) >= 0


# 개별 아이템 UI (items.gd) — item_ui[시스템] = {"head": Label, "slots": HBox, "grid": [[버튼, 등급, 종류]]}
var item_ui := {}
var _seen_items := {}   # 시스템별 이미 본 아이템 (새 발견 알림용)
var codex_btn: Button   # 도감 달성 보상 버튼
var codex_tiles := {}   # 시스템 → 도감 요약 칸
var mon_label: Label   # 몬스터 도감 합계
var item_codex_label: Label   # 도감 탭 아이템 도감 요약


func _build_items(v: VBoxContainer, si: int) -> void:
	var hb := HBoxContainer.new()
	v.add_child(hb)
	var hl := Label.new()
	hl.add_theme_color_override("font_color", UiTheme.GOLD)
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(hl)
	var own_only := CheckButton.new()   # 보유만 보기 (안 가진 ??? 숨김)
	own_only.text = "보유만"
	own_only.toggled.connect(func(_on): _refresh())
	hb.add_child(own_only)
	var tkb := _btn(hb, "", func(): _use_item_ticket(si))   # 종류 선택권·랜덤권 사용 (있을 때만 보임)
	tkb.modulate = Color(1.0, 0.85, 0.3)
	var ab := _btn(hb, "자동 편성", func(): Items.auto_form(game, si); _refresh())   # 더 좋은 편성이 있으면 금색 ▲
	_btn(hb, "일괄 강화", func():   # 편성한 아이템을 조각이 될 때까지 싼 것부터
		var un := Items.upgrade_all(game, si)
		battle_view.flash("편성 아이템 %d회 강화" % un if un > 0 else "강화할 조각이 부족합니다")
		if un > 0:
			_sfx("enhance")
		_refresh())
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 6)
	v.add_child(slots)
	var flow := HFlowContainer.new()
	v.add_child(flow)
	var grid: Array = []
	for k in range(Formulas.GRADE_COUNT):
		for iv in range(Items.VARIANTS):
			var kk := k
			var vv := iv
			var b := _btn(flow, "", func(): _item_detail(si, kk, vv))
			b.icon = UiTheme.icon(Items.icon(si, k, iv))
			b.custom_minimum_size = Vector2(150, 52)
			b.add_theme_font_size_override("font_size", 18)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			grid.append([b, k, iv])
	item_ui[si] = {"head": hl, "slots": slots, "grid": grid, "own": own_only, "auto": ab, "tk": tkb}


func _refresh_items(si: int) -> void:
	var ui: Dictionary = item_ui[si]
	var team := Items.team(game, si)
	ui["head"].text = "편성 %d/%d · 도감 %d/%d" % [team.size(), Items.SLOTS[si], Items.discovered(game, si), Formulas.GRADE_COUNT * Items.VARIANTS]
	ui["head"].text += " · 등급 세트 %d/%d" % [Items.sets(game, si), Formulas.GRADE_COUNT]
	if si == 2:   # 파티 시너지 안내
		ui["head"].text += "\n%s 직업 시너지 +%d%%" % ["✔" if Items.synergy(game) else "✘", int(Items.SYNERGY_PCT * 100.0)]
	var tks: Array = game.item_tickets.filter(func(t): return int(t[0]) == si)   # 이 시스템의 선택권·랜덤권
	ui["tk"].visible = not tks.is_empty()
	ui["tk"].text = "%s 사용 (%d장)" % ["종류 선택권" if tks.any(func(t): return t[2]) else "종류 랜덤권", tks.size()]
	var better := Items.auto_better(game, si)   # 더 좋은 편성 추천
	ui["auto"].text = "자동 편성 ▲" if better else "자동 편성"
	ui["auto"].modulate = Color(1.0, 0.85, 0.3) if better else Color.WHITE
	var slots: HBoxContainer = ui["slots"]
	var ssig := "%s|%s" % [team, team.map(func(x): return Items.lv(game, si, int(str(x).split("_")[0]), int(str(x).split("_")[1])))]   # 편성·레벨이 그대로면 칸을 다시 만들지 않음 (0.1초마다 재생성이 무거움)
	var rebuild: bool = ui.get("ssig", "") != ssig
	ui["ssig"] = ssig
	if rebuild:
		for c in slots.get_children():
			c.queue_free()
	for i in range(Items.SLOTS[si] if rebuild else 0):
		if i < team.size():
			var kv: PackedStringArray = str(team[i]).split("_")
			var k := int(kv[0])
			var iv := int(kv[1])
			var b := _btn(slots, "%s\n%s +%.1f%%" % [Items.name_of(si, k, iv), Items.EFFECT_NAMES[Items.EFFECT[si][iv]], Items.value(game, si, k, iv) * 100.0], func(): _item_detail(si, k, iv))
			b.icon = UiTheme.icon(Items.icon(si, k, iv))
			b.add_theme_color_override("font_color", GRADE_COLORS[k].lightened(0.3))
			b.add_theme_font_size_override("font_size", 18)
		else:
			var e := _btn(slots, "빈 칸\n(아래 목록에서 선택)", func(): pass)
			e.disabled = true
			e.add_theme_font_size_override("font_size", 18)
	for it in ui["grid"]:
		var b: Button = it[0]
		var k: int = it[1]
		var iv: int = it[2]
		b.visible = k <= game.pool_top()   # 아직 안 열린 월드의 등급은 숨김 (보유 화면에 🔒 안내)
		var n := Items.count(game, si, k, iv)
		if ui["own"].button_pressed and n == 0:   # 보유만 보기
			b.visible = false
		var bsig := "%s|%d|%s|%s" % [n > 0, Items.lv(game, si, k, iv), team.has(Items.key(k, iv)), Items.is_upgrade(game, si, k, iv) if n > 0 else false]   # 바뀐 칸만 다시 그림
		bsig += "|%s|%s" % [Items.grade_set(game, si, k), n]
		if b.get_meta("sig", "") == bsig:
			continue
		b.set_meta("sig", bsig)
		if n > 0:
			b.text = "%s%s\n%s Lv%d" % ["★" if team.has(Items.key(k, iv)) else ("▲" if Items.is_upgrade(game, si, k, iv) else ""), Items.name_of(si, k, iv), PlayerGame.GRADE_NAMES[k], Items.lv(game, si, k, iv)]
			if Items.grade_set(game, si, k):   # 등급 세트 완성 표시
				b.text += " 세트✔"
			b.tooltip_text = "%s · 보유 %s장 · Lv %d\n편성 효과: %s +%.1f%%%s" % [Items.name_of(si, k, iv), NumFmt.count(n), Items.lv(game, si, k, iv), Items.EFFECT_NAMES[Items.EFFECT[si][iv]], Items.value(game, si, k, iv) * 100.0, "  (편성 중)" if team.has(Items.key(k, iv)) else ""]   # 마우스 올리면 효과
			b.modulate = Color.WHITE
			b.add_theme_color_override("font_color", GRADE_COLORS[k].lightened(0.35))   # 등급 색 글자
			b.add_theme_color_override("icon_normal_color", Color.WHITE)
			_set_icon(b, Items.icon(si, k, iv))
		else:
			b.text = "???\n%s" % PlayerGame.GRADE_NAMES[k]
			b.tooltip_text = "미보유 [%s]" % PlayerGame.GRADE_NAMES[k]
			b.modulate = Color(0.55, 0.55, 0.6)
			b.remove_theme_color_override("font_color")
			b.add_theme_color_override("icon_normal_color", Color(0, 0, 0, 0.85))   # 실루엣
			_set_icon(b, Items.icon(si, 0, iv))


# 장비·유물 소환 결과 — 도감 등급별 장수 + 새로 발견한 아이템 그림
func _stage_dlg(dlg: AcceptDialog, v: VBoxContainer, title: String, col: Color) -> void:   # 소환 결과: 화면 전체, 가장 높은 등급 색 빛살, 큰 제목
	dlg.min_size = Vector2i(size)
	dlg.borderless = true
	dlg.transparent = true
	dlg.transparent_bg = true
	var sb := StyleBoxTexture.new()
	sb.texture = UiTheme.backdrop(game.pool_world())
	var bw := sb.texture.get_height() * float(dlg.min_size.x) / dlg.min_size.y
	sb.region_rect = Rect2((sb.texture.get_width() - bw) / 2.0, 0, bw, sb.texture.get_height())
	sb.modulate_color = Color(0.2, 0.18, 0.36)
	sb.set_content_margin_all(14)
	sb.content_margin_bottom = 64
	sb.content_margin_top = 56
	dlg.add_theme_stylebox_override("panel", sb)
	var gem_ic := UiTheme.icon("res://assets/icons/cur_gem.png", 38)
	var rays := Control.new()
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.draw.connect(func():
		var m := rays.size * Vector2(0.5, 0.48)
		var t := Time.get_ticks_msec() * 0.00012
		UiTheme.rays(rays, m, 900.0, Color(col.lightened(0.2), 0.3), t * 8.0)
		for k in range(8):
			rays.draw_circle(m, 380.0 - k * 44.0, Color(col, 0.025))
		var gt := NumFmt.korean(floorf(game.gems))
		var gx := rays.size.x - 18.0 - get_theme_default_font().get_string_size(Lang.s(gt), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		rays.draw_texture_rect(gem_ic, Rect2(gx - 46.0, -30, 38, 38), false)
		_pic_text(rays, Vector2(gx, -1), gt, 26, Color.WHITE))
	rays.ready.connect(func(): rays.create_tween().set_loops().tween_callback(rays.queue_redraw).set_delay(0.03))
	dlg.add_child(rays)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	dlg.add_child(v)
	var hd := Control.new()
	hd.custom_minimum_size.y = 84
	hd.draw.connect(func():
		UiTheme.ribbon(hd, Vector2(hd.size.x / 2.0, 36.0), 380.0, 58.0, col.darkened(0.35) if col.s > 0.1 else Color("4a5fa8"))
		_mid_text(hd, 47.0, hd.size.x, title, 32, Color(1.0, 0.95, 0.75)))
	v.add_child(hd)
	dlg.add_theme_constant_override("buttons_min_width", 270)
	dlg.add_theme_constant_override("buttons_min_height", 72)
	dlg.get_ok_button().add_theme_font_size_override("font_size", 23)


func _use_ticket(si: int) -> void:   # 소환 화면 단추와 결과 창의 [다시 사용]이 같이 씀
	if game.use_grade_ticket(si):
		_sfx("summon")
		_summon_popup(game.last_ticket)
	_refresh()


var _chain := false   # 연속 소환 중


func _codex_summon_popup(r: Dictionary) -> void:
	Codex._ensure()
	var si := int(r["system"])
	var by_r := {}
	var top := 0
	for k in range(r["got"].size()):
		if r["got"][k] > 0:
			var cr := Codex.rarity_of_grade(k)
			by_r[cr] = float(by_r.get(cr, 0.0)) + float(r["got"][k])
			top = maxi(top, cr)
	var goal := mini(3, Codex.rarity_of_grade(game.pool_top()))   # 연속 소환이 멈추는 등급: SSR (아직 안 나오는 월드면 SR)
	_chain = _chain and not r.has("ticket") and top < goal and game.pull_n(int(r["system"]), 1) > 0
	if summon_cut and not r.has("ticket") and _top_win() == self and not _chain:
		await _summon_burst(Codex.rarities[top]["color"], top)
	await _new_cuts([r])
	var dlg := AcceptDialog.new()
	dlg.title = "%s 소환 %s회" % [PlayerGame.SYSTEM_NAMES[si], _cnt(r["n"])]
	var plus: float = r["got"].reduce(func(a, x): return a + float(x), 0.0) - float(r["n"])   # 소환 레벨 덤
	if plus > 0.0:
		dlg.title += " +%s" % _cnt(plus)
	if r.has("ticket"):   # 등급 선택권 결과는 제목도 선택권으로
		dlg.title = "%s 등급 선택권" % PlayerGame.SYSTEM_NAMES[si]
	dlg.ok_button_text = "확인"
	var vb := VBoxContainer.new()
	_stage_dlg(dlg, vb, dlg.title, Codex.rarities[top]["color"])
	var flow := HFlowContainer.new()
	flow.custom_minimum_size = Vector2(560, 0)
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	vb.add_child(flow)
	for cr in range(Codex.rarities.size() - 1, -1, -1):
		if not by_r.has(cr):
			continue
		var pc := PanelContainer.new()
		var gst := UiTheme.tex("card_white", 8, 6)
		gst.modulate_color = Codex.rarities[cr]["color"].darkened(0.25)
		pc.add_theme_stylebox_override("panel", gst)
		pc.custom_minimum_size = Vector2(130 if cr == top else 96, 70 if cr == top else 56)
		var l := Label.new()
		l.text = "%s\n%s장" % [Codex.rarities[cr]["name"], _cnt(by_r[cr])]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 20 if cr == top else 15)
		l.add_theme_color_override("font_color", Color.WHITE)
		pc.add_child(l)
		flow.add_child(pc)
	var reveal: Array = []
	var cells: Array = []
	var gain: Dictionary = r.get("gain", {})   # 뽑은 아이템을 그림 카드로 (장르 공통: 결과 창에 실제 아이템), 높은 등급부터 최대 20종
	if not gain.is_empty():
		var ids: Array = gain.keys()
		var is_cg: bool = si == Companions.SYS   # 영웅은 얼굴 그림 · 영웅 상세
		var rar := func(id): return int(Companions.info(id)["rarity"]) if is_cg else int(Codex.item(id)["rarity"])
		var rank := func(id): return [rar.call(id), int(r.get("new_items", []).has(id)), int(r.get("full", {}).get(id, 0)), gain[id]]   # 등급, 새로 얻음, 통째로 나옴, 장수
		ids.sort_custom(func(a, b): return rank.call(a) > rank.call(b))
		var grow := HFlowContainer.new()
		grow.alignment = FlowContainer.ALIGNMENT_CENTER
		grow.custom_minimum_size = Vector2(690, 0)
		vb.add_child(grow)
		flow.visible = ids.size() > 10   # 몇 종 안 되면 아래 카드와 같은 말
		var cap := 20 if r.get("gear", []).is_empty() else 15
		var shown: Array = ids.slice(0, cap)
		var single := float(r["n"]) <= 10.0   # 10회까지는 "x4" 로 묶지 않고 뽑은 만큼 한 장씩
		if single:
			shown = []
			for id in ids:
				for _k in range(int(gain[id])):
					shown.append(id)
		var seen := {}
		var rest := shown.filter(func(id): return rar.call(id) < top).size()
		var geared: bool = not r.get("gear", []).is_empty()
		var hero := 0
		if not single and top >= 2 and shown.size() - rest <= 4 and rest >= 5:
			hero = 150 if rest <= 10 and not geared and shown.size() - rest <= 3 else 110 if rest <= 15 or not geared else 0
		if hero > 0:   # 큰 카드 아래로 세 줄, 전용 장비 줄도 있으면 두 줄까지 (넘으면 창이 화면보다 길어짐)
			shown = shown.slice(0, shown.size() - rest + (10 if geared else 15))
		var trow := HBoxContainer.new()
		trow.alignment = BoxContainer.ALIGNMENT_CENTER
		trow.add_theme_constant_override("separation", 12)
		trow.visible = hero > 0
		vb.add_child(trow)
		vb.move_child(trow, grow.get_index())
		for id in shown:
			var gb := _btn(trow if hero > 0 and rar.call(id) == top else grow, "x%s" % _cnt(gain[id]), func(): _comp_detail(id) if is_cg else _codex_detail(id))
			if is_cg:
				gb.icon = _comp_face(game, id)
				gb.expand_icon = true
				gb.custom_minimum_size = Vector2(96, 96)
			else:
				gb.icon = UiTheme.icon(Codex.icon(id))
			gb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			gb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			if not is_cg:
				gb.custom_minimum_size = Vector2(96, 64)
			gb.add_theme_color_override("font_color", Color.WHITE)
			gb.add_theme_color_override("icon_normal_color", Color.WHITE)
			gb.tooltip_text = Companions.describe(game, id) if is_cg else Codex.describe(game, id)
			var gnm: String = Companions.info(id)["name"] if is_cg else Codex.item(id)["name"]   # 소환 결과도 등급 색 카드 + 이름
			gb.text = gnm.get_slice(" ", gnm.count(" ")) if is_cg else _two_line(Codex.EFFECT_NAMES[Codex.item(id)["effect"]] if int(Codex.item(id)["system"]) == 4 else gnm)   # 유물은 이름보다 효과
			if not is_cg:
				gb.icon = UiTheme.icon(Codex.icon(id), 60)
			var big := 220 if shown.size() == 1 else 128 if is_cg and single and not geared and shown.size() in [11, 12] else 112 if shown.size() <= (10 if geared else 15) else 84   # 11·12장은 한 줄에 넷씩 크게
			if hero > 0:
				big = hero if rar.call(id) == top else 112 if rest <= 10 else 84
			var bw: int = {220: 260, 150: 190, 128: 154, 110: 160}.get(big, 134)
			_tile(gb, Vector2(134, 142) if big < 100 else Vector2(bw, big + 62), big)
			if rar.call(id) == 0 and top > 0:   # 흔한 카드는 한 걸음 물러나 보이게
				gb.self_modulate = Color(0.72, 0.72, 0.78)
			if big >= 100:
				gb.icon = _comp_face(game, id) if is_cg else UiTheme.icon(Codex.icon(id), big)
				gb.add_theme_font_size_override("font_size", 18)
				if is_cg:   # 얼굴 대신 전신이 보이는 긴 카드
					var tk := 1.72 if big == 112 and single and not geared else 1.5   # 10회 소환은 카드를 길게
					gb.icon = UiTheme.icon(Companions.illust(game, id), int(big * tk) - 24)   # 위 꼬리표가 얼굴을 덮지 않게 그만큼 내림
					gb.add_theme_constant_override("icon_max_width", bw - 8)
					var gap := maxf(gb.icon.get_width() / (bw - 8.0), 1.0) * big * tk - gb.icon.get_height()
					var at := AtlasTexture.new()
					at.atlas = gb.icon
					at.region = Rect2(Vector2.ZERO, gb.icon.get_size())
					at.margin = Rect2(0, gap, 0, gap)
					gb.icon = at
					gb.custom_minimum_size.y = big * tk + 56.0
			var gr: int = rar.call(id)
			if gr >= 1 and (gr == top or gr >= 2) and big >= 100:   # 좋은 것 뒤에 빛 (R 은 좁고 SR 부터 넓게)
				var glow := Control.new()
				glow.show_behind_parent = true
				glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
				glow.set_anchors_preset(Control.PRESET_FULL_RECT)
				glow.draw.connect(func():
					var gt := 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.005)
					for g in range(1, 8):
						glow.draw_style_box(UiTheme.box(Color(Codex.rarities[gr]["color"].lightened(0.3), 0.13 * gt), Color(0, 0, 0, 0), 10 + g * 3), Rect2(Vector2.ZERO, glow.size).grow(g * (3.0 if gr >= 2 else 1.3))))
				glow.ready.connect(func(): glow.create_tween().set_loops().tween_callback(glow.queue_redraw).set_delay(0.03))
				gb.add_child(glow)
				gb.z_index = 1
			_tile_look(gb, Codex.rarities[rar.call(id)]["color"], true)
			_rar_mark(gb, rar.call(id))
			var nw: bool = r.get("new_items", []).has(id) and not seen.has(id)
			seen[id] = int(seen.get(id, 0)) + 1
			var tag := _n_tag(1.0 if single else float(gain[id]), nw, id)
			var hero_tag := "영웅" if Lang.now == "ko" else "Hero"   # 사전의 "영웅" 은 메뉴 이름 (Heroes)
			if is_cg:   # 영웅: 완성된 영웅이 먼저, 나머지는 조각. 조각을 채워 합류했으면 마지막 카드에 NEW
				var fulls := int(r["full"].get(id, 0))
				var part: bool = seen[id] > fulls if single else not Companions.owned(game, id)
				nw = r["new_items"].has(id) and (not single or seen[id] == (1 if fulls > 0 else int(gain[id])))
				tag = "NEW" if nw else ("조각 %d" % Companions.PULL_SHARDS if part else hero_tag) if single else hero_tag if rar.call(id) >= 2 and fulls > 0 else "조각 %s" % _cnt(r["shard"][id])
				if part and not nw:   # 조각은 한 걸음 어둡게, 좋은 것일수록 밝게
					gb.add_theme_color_override("icon_normal_color", [Color(0.5, 0.52, 0.64), Color(0.62, 0.65, 0.8)][gr] if gr < 2 else Color(0.82, 0.84, 0.94))
			var later: float = (float(gain[id]) - seen[id]) * (Companions.PULL_SHARDS if is_cg else 1) if single else 0.0
			_got_state(gb, is_cg, id, tag, later)
			if gr == 0:   # 흔한 N 에는 ▲를 달지 않음 ([별 강화 n]에 들어 있음)
				gb.get_node("up").visible = false
			if is_cg and r["new_items"].has(id):   # 이번에 합류한 영웅은 다 찬 막대
				(gb.get_node("bar") as ProgressBar).value = 1.0
			reveal.append([gb, rar.call(id)])
			cells.append([gb, is_cg, id])
		if not single and shown.size() < ids.size():
			var more := Label.new()
			more.text = "외 %d종" % (ids.size() - shown.size())
			more.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
			grow.add_child(more)
	if not r.get("gear", []).is_empty():   # 함께 나온 영웅 전용 장비 (높은 등급 주인부터 최대 5개)
		var gears: Array = r["gear"].duplicate()
		gears.sort_custom(func(a, b): return [Companions.info(a[0])["rarity"], a[0], a[1]] > [Companions.info(b[0])["rarity"], b[0], b[1]])
		var grw := HBoxContainer.new()
		grw.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_child(grw)
		for ge in gears.slice(0, 5):
			var b := _btn(grw, _two_line(Companions.info(ge[0])["weapon" if ge[1] == 0 else "acc"]), func(): _comp_detail(ge[0]))
			b.icon = UiTheme.icon(Companions.gear_icon(ge[0], ge[1]), 60)
			_tile(b, Vector2(104, 132), 60)
			_tile_look(b, Companions.color(ge[0]), true)
			_rar_mark(b, int(Companions.info(ge[0])["rarity"]))
			b.add_theme_color_override("icon_normal_color", Color.WHITE)
			_tile_state(b, "전용" + (" x%s" % _cnt(ge[2]) if ge[2] > 1 else ""), false, -1.0)
	var fresh: Array = r.get("new_items", [])
	var nl := Label.new()
	nl.text = ("NEW 영웅 %d명" if si == Companions.SYS else "NEW %d종") % fresh.size() if not fresh.is_empty() else ""
	nl.visible = not fresh.is_empty() and (gain.is_empty() or gain.size() > 20)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.4) if not fresh.is_empty() else UiTheme.TEXT_DIM)
	vb.add_child(nl)
	var srow := HBoxContainer.new()   # 확정 횟수와 [별 강화]를 한 줄에 (따로 두면 카드가 많을 때 창이 화면보다 길어짐)
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 10)
	vb.add_child(srow)
	var wear: Array = Codex.new_worn(game, fresh) if si == 0 else []
	var wrow := HBoxContainer.new()   # 셋이면 [별 강화]와 한 줄에 안 들어감
	wrow.alignment = BoxContainer.ALIGNMENT_CENTER
	wrow.visible = wear.size() > 2
	vb.add_child(wrow)
	vb.move_child(wrow, srow.get_index())
	for w: Array in wear.slice(0, 3):
		_worn_chip(srow if wear.size() < 3 else wrow, w)
	if not r.has("ticket") and wear.is_empty():   # 확정까지 남은 횟수
		for i in range(PlayerGame.PITY.size()):
			var pl := game.pity_left(si, i)
			if pl >= 0:
				var pb: Array = _bar(srow)
				pb[0].custom_minimum_size = Vector2(200, 28)
				pb[0].size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				pb[0].add_theme_stylebox_override("fill", UiTheme.bar_fill(UiTheme.BAR_FULL, 4))
				pb[1].add_theme_color_override("font_outline_color", Color("1a1230"))
				pb[0].value = 1.0 - float(pl) / game.pity_need(si, i)
				pb[1].text = "%s 확정까지 %d회" % [Codex.rarities[PlayerGame.PITY[i][0]]["name"], pl]
	_star_btn(srow, [si], cells)
	var join := []   # 새로 합류한 영웅 가운데 지금 넣으면 가장 세지는 [비율, id, 재료를 옮겨 키워야 하는지]
	if si == Companions.SYS:
		var jp := Companions.party(game)
		for id in fresh:
			if jp.has(id) or jp.size() < Companions.slots(game) or Companions.info(id)["rarity"] < 2:
				continue
			var sw: float = range(jp.size()).map(func(i): return Companions.swap_gain(game, i, id)).max()
			var mv: float = range(jp.size()).map(func(i): return Companions.moved_gain(game, i, id)).max()
			var jn := [sw, id, false] if sw > 0.0005 else [mv, id, true]
			if jn[0] > 0.03 or not jn[2]:
				join = jn if join.is_empty() or jn[0] > join[0] else join
	if not join.is_empty():
		srow.hide()   # 이 순간에는 새 영웅이 먼저
		var jb := _btn(vb, ("%s 교체  키우면 +%d%%" if join[2] else "%s 교체  보스전 +%d%%") % [_comp_short(join[1]), maxi(roundi(join[0] * 100.0), 1)], func(): _comp_swap(join[1], func(): dlg.hide()))
		jb.custom_minimum_size = Vector2(420, 64)
		jb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		jb.add_theme_font_size_override("font_size", 23)
		_hl(jb, true)
		dlg.get_ok_button().theme_type_variation = "SubButton"
	var irow := HFlowContainer.new()
	irow.alignment = FlowContainer.ALIGNMENT_CENTER
	irow.custom_minimum_size = Vector2(560, 0)
	vb.add_child(irow)
	irow.visible = gain.is_empty()
	for id in ([] if not gain.is_empty() else fresh):
		var is_c: bool = si == Companions.SYS   # 영웅은 일러스트 얼굴
		var b := _btn(irow, "", func(): _comp_detail(id) if is_c else _codex_detail(id))
		if is_c:
			b.icon = _comp_face(game, id)
			b.expand_icon = true
			b.custom_minimum_size = Vector2(72, 64)
			b.tooltip_text = Companions.describe(game, id)
		else:
			b.icon = UiTheme.icon(Codex.icon(id))
			b.tooltip_text = Codex.describe(game, id)
		b.add_theme_color_override("icon_normal_color", Color.WHITE)
	_top_win().add_child(dlg)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	if _chain:
		dlg.ok_button_text = "멈춤"
		for sg in [dlg.confirmed, dlg.canceled]:
			sg.connect(func(): _chain = false)
	elif game.pull_n(si, 1) > 0 and not r.has("ticket"):   # 다시 소환 (같은 횟수)
		if int(r["n"]) < 1000 and game.pull_n(si, int(r["n"]) * 2) >= int(r["n"]) * 2:
			dlg.add_button("%s까지 연속" % Codex.rarities[goal]["name"], true, "chain").set_meta("plain", true)
			dlg.add_theme_constant_override("buttons_min_width", 190)   # 단추 셋이 화면 폭 안에
		var an := game.pull_n(si, int(r["n"]))
		var again := dlg.add_button("", true, "again")
		_pull_face(again, si, an, "다시 소환  " if an >= int(r["n"]) else "%s회 소환  " % _cnt(an))
		_mid_icon(again)
		if game.loops == 0 or an < 100 or not join.is_empty():   # 10회씩 이어 누르지 않게. 첫 환생 전에는 금색이 [확인]. 첫 다이아를 영웅에 다 쓰고 벽에 서지 않게, 다음 소환은 손이 가리킴
			again.set_meta("plain", true)
		again.add_theme_font_size_override("font_size", 23)
		dlg.custom_action.connect(func(a):
			_chain = a == "chain"
			dlg.hide()
			_show_summon(game.summon(si, an)))
	if r.has("ticket") and game.grade_tickets() > 0:
		dlg.add_button("다시 사용  %d" % game.grade_tickets(), true, "again").custom_minimum_size = Vector2(240, 60)
		dlg.custom_action.connect(func(_a):
			dlg.hide()
			_use_ticket(si))
	dlg.popup(Rect2i(Vector2i(global_position), dlg.min_size))
	if not _chain:   # 연속 소환은 창이 곧 넘어가서 한 번에 펼침
		_reveal(reveal)
	if top >= 3:
		_sfx("enhance")
	if _chain:
		await get_tree().create_timer(1.2 if top >= 2 else 0.5).timeout   # 볼 것이 없는 결과는 빨리 넘김
		if _chain and is_instance_valid(dlg) and dlg.visible:
			dlg.hide()
			_show_summon(game.summon(si, int(r["n"])))


func _refresh_extras(gm) -> void:
	mail_btn.text = "우편"
	mail_dot.visible = not gm.inbox.is_empty()
	var qc := Daily.qh_cost(gm)
	qh_dot.visible = qc == 0.0
	if dshop_lbl:   # 미션 화면과 같은 UTC 날짜 경계
		var dsl_left := PlayerGame.day_left()   # 자정까지
		dshop_lbl.text = "일일 상점   %s 뒤 초기화" % PlayerGame.fmt_time(maxf(dsl_left, 60.0))
	if dshop_all:
		var dc := Daily.shop_cost(gm)
		dshop_all.visible = gm.gems >= dc and range(Daily.SHOP.size()).filter(func(k): return not Daily.shop_bought(gm, k)).size() >= 2
		dshop_all.text = "모두 구매   %d" % int(dc)
		dshop_all.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26)
		_mid_icon(dshop_all)
	deal_box.visible = Daily.deal_open(gm) and shop_tab == "추천"
	if deal_box.is_visible_in_tree():
		gm.daily["deal_seen"] = 1
		var ds := Daily.deals(gm)
		for di in range(deal_btns.size()):
			var b: Button = deal_btns[di]
			b.get_meta("card").visible = di < ds.size()
			if di >= ds.size():
				continue
			var pic: TextureRect = b.get_meta("pic")
			if pic.get_meta("k", "") != ds[di][0]:
				pic.set_meta("k", ds[di][0])
				pic.texture = UiTheme.icon("res://assets/icons/%s.png" % ds[di][0], 110)
			var nl: Label = b.get_meta("nl")
			nl.text = DEAL_NAMES[ds[di][0]]
			(nl.get_meta("q") as Label).text = _amt(ds[di][1])
			var had: bool = gm.daily.has("deal")
			var mine: bool = had and int(gm.daily["deal"]) == di
			b.text = "구매 완료" if mine else "내일 다시" if had else str(int(ds[di][2]))
			b.icon = null if had else UiTheme.icon("res://assets/icons/cur_gem.png", 26)
			b.disabled = had or gm.gems < ds[di][2]
			_poor(b, b.disabled and not had)
			(b.get_meta("card") as Control).modulate = Color(0.5, 0.5, 0.55) if had and not mine else Color.WHITE
	for di in range(dshop_btns.size()):
		var it: Array = Daily.shop_item(gm, di)   # 다 쓴 재료는 골드 주머니로
		var b: Button = dshop_btns[di]
		var bought := Daily.shop_bought(gm, di)
		if it[2] is int:   # 늘어난 양
			_dshop_name(dshop_names[di], it[0])
		b.text = "내일 다시" if bought else "무료" if float(it[1]) == 0.0 else str(int(it[1]))
		(b.get_meta("pic") as Control).modulate = Color(0.5, 0.5, 0.55) if bought else Color.WHITE
		b.disabled = bought or gm.gems < float(it[1])
		_poor(b, b.disabled and not bought)
		_hl(b, float(it[1]) == 0.0 and not bought)
		b.icon = null if bought or float(it[1]) == 0.0 else UiTheme.icon("res://assets/icons/cur_gem.png", 26)


func _mail_gains(mails: Array) -> Array:   # 우편들에 든 것을 종류별로 더해 보상 창 모양으로
	var sum := {}
	for m in mails:
		for it in Mailbox.items(m):
			sum[it[0][0]] = sum.get(it[0][0], 0.0) + it[1]
	return sum.keys().map(func(k): return [[k], "등급 선택권 %d" % int(sum[k]) if k == "tab_패스" else sum[k]])


func _mail_popup() -> void:
	_seen["우편"] = game.quest_idx
	var dlg := AcceptDialog.new()
	dlg.title = "우편"
	dlg.ok_button_text = "닫기"
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(560, clampi(game.inbox.size() * 80, 80, 480))
	dlg.add_child(sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(vb)
	if game.inbox.is_empty():
		var el := Label.new()
		el.text = "받은 우편이 없습니다"
		el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		el.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		el.custom_minimum_size.y = 40
		sc.custom_minimum_size.y = 190
		var ep := _pic(vb, UiTheme.icon("res://assets/icons/tab_우편.png", 110), 120)
		ep.modulate = Color(0.75, 0.75, 0.9)
		vb.add_child(el)
	for i in range(game.inbox.size() - 1, -1, -1):   # 최근 우편 먼저
		var m: Array = game.inbox[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		_card(vb).add_child(row)
		var mit := []   # 인사말 대신 보상 그림
		mit = Mailbox.items(m)
		var mart: String = "tab_우편" if mit.is_empty() else _gem_art(mit[0][1]) if mit[0][0][0] == "cur_gem" else mit[0][0][0]   # 줄마다 같은 봉투 → 받을 보상 그림 (공지는 봉투)
		_pic(row, UiTheme.icon("res://assets/icons/%s.png" % mart, 60), 60)
		var mcol := VBoxContainer.new()
		mcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mcol.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(mcol)
		var mch := HBoxContainer.new()   # 다이아와 골드를 한 줄에 (두 줄이면 목록 끝이 잘림)
		mch.add_theme_constant_override("separation", 14)
		var l := Label.new()
		l.text = str(m[0] if not mit.is_empty() else m[1]).replace("치트용사", "용사")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mcol.add_child(l)
		mcol.add_child(mch)
		if mit.size() == 1:
			var ma := Label.new()
			ma.text = "+" + _amt(mit[0][1])
			ma.add_theme_font_size_override("font_size", 22)
			ma.add_theme_color_override("font_color", UiTheme.GOLD)
			mch.add_child(ma)
		else:
			_chips(mch, mit.slice(0, 3), 28)
			if mit.size() > 3:
				var mm := Label.new()
				mm.text = "+%d" % (mit.size() - 3)
				mch.add_child(mm)
		var ix := i
		var gbt := _btn(row, "받기", func():
			var mg := _mail_gains([m])
			var mt: String = m[0]
			Mailbox.claim(game, ix)
			_sfx("click")
			dlg.hide()
			_refresh()
			if not game.inbox.is_empty():
				_mail_popup.call_deferred()
			if not mg.is_empty():
				_gain_popup.call_deferred(mt, mg))
		gbt.custom_minimum_size = Vector2(96, 48)
		_hl(gbt, game.inbox.size() == 1)
		gbt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not game.inbox.is_empty():
		var allb := dlg.add_button("모두 받기", true, "all")
		allb.visible = game.inbox.size() > 1
		dlg.add_theme_constant_override("buttons_min_width", 240)   # 창이 단추 크기를 이 값으로 정함
		dlg.add_theme_constant_override("buttons_min_height", 60)
		_hl(allb, true)
		dlg.custom_action.connect(func(a):
			if a == "all":
				var mga := _mail_gains(game.inbox)
				var n := Mailbox.claim_all(game)
				_gain_popup.call_deferred("우편 %d통" % n, mga)
				_sfx("click")
				dlg.hide()
				_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _qh_popup() -> void:
	var qc := Daily.qh_cost(game)
	if qc < 0.0:
		battle_view.flash("오늘은 모두 사용했습니다")
		return
	var dlg := AcceptDialog.new()   # 오른쪽 위 X 와 겹치는 [취소] 뺌
	dlg.title = "빠른 사냥"
	var qv := VBoxContainer.new()
	dlg.add_child(qv)
	var qn := maxi(Daily.qh_free(game) - Daily.qh_used(game), 1)   # 무료는 한 번에
	var qg := game.farm_preview(Daily.QH_SEC * qn) * Codex.eff(game, 21)
	_pop_scene(qv, Vector2(460, 210), func(ci, sz): _qh_draw(ci, sz, qg, qn))
	_gain_cards(qv, game.idle_cards(game.idle_items(Daily.QH_SEC / 3600.0), qn), 40)
	var ql := Label.new()
	ql.text = "오늘 %d / %d" % [Daily.QH_MAX - Daily.qh_used(game), Daily.QH_MAX]
	ql.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ql.custom_minimum_size.x = 340
	qv.add_child(ql)
	dlg.ok_button_text = ("무료 사냥" if qn < 2 else "무료 사냥 %d회" % qn) if qc == 0.0 else "사냥   %d" % int(qc)
	dlg.get_ok_button().icon = null if qc == 0.0 else UiTheme.icon("res://assets/icons/cur_gem.png", 26)
	_mid_icon(dlg.get_ok_button())
	if game.gems < qc:
		dlg.ok_button_text = "다이아 부족"
		dlg.get_ok_button().icon = null
		dlg.get_ok_button().disabled = true
	dlg.confirmed.connect(func():
		var qi := game.idle_cards(game.idle_items(Daily.QH_SEC / 3600.0), qn)
		var got := range(qn).reduce(func(a, _k): return a + Daily.quick_hunt(game), 0.0) as float
		if got < 0.0:
			battle_view.flash("다이아가 부족합니다")
		else:
			_gain_popup.call_deferred("빠른 사냥", [[["cur_gold"], got]] + qi)
			_sfx("click")
		_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


# 영웅 UI (companions.gd) — 편성 3칸(일러스트 얼굴) + 등급별 영웅 목록 + 상세 창(일러스트·스킬·강화·전용 장비·코스튬)
var comp_ui := {}


func _comp_face(p, id: String) -> Texture2D:
	if Companions.face(p, id).begins_with("res://assets/art/"):
		return UiTheme.icon(Companions.face(p, id), 150)
	var at := AtlasTexture.new()
	at.atlas = load(Companions.illust(p, id))
	at.region = Rect2(104, 30, 176, 150)
	return at


static var _heads := {}   # 일러스트마다 얼굴 자리 [x, y, 한 변] (tools/find_heads.py)


func _bust(b: Button, id: String, own: bool, txt: String, sub := "") -> void:   # 칸을 가득 채우는 그림(영웅은 상반신, 나머지는 아이콘) + 아래에 이름, 흐린 둘째 줄. id 가 비면 숨김
	var a: Control = b.get_node_or_null("art")
	if a == null:
		a = Control.new()
		a.name = "art"
		a.mouse_filter = Control.MOUSE_FILTER_IGNORE
		a.clip_contents = true
		b.add_child(a)
		b.move_child(a, 0)
		a.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
		a.draw.connect(func(): _bust_draw(a))
	a.visible = id != ""
	if id == "":
		return
	b.icon = null
	b.text = ""
	a.set_meta("v", [load(Companions.illust(game, id)) if id.begins_with("c") else UiTheme.icon(Codex.icon(id), 128), own, txt, sub, id])
	a.queue_redraw()


func _bust_draw(a: Control) -> void:
	var v: Array = a.get_meta("v")
	var lines: Array = Array(str(v[2]).split("\n", false)) + ([v[3]] if v[3] != "" else [])
	var tint := Color.WHITE if v[1] else Color(0.55, 0.55, 0.66)
	if str(v[4]).begins_with("c"):
		_bust_comp(a, v[0], tint)
	else:
		_bust_icon(a, v[0], v[4], a.size.y - 20.0 * lines.size() - 8.0, tint)
	var dark := Color(0.03, 0.03, 0.1)   # 이름이 읽히게 아래를 어둡게
	var y0 := maxf(0.0, a.size.y - 54.0 - 20.0 * lines.size())
	a.draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(a.size.x, y0), a.size, Vector2(0, a.size.y)]), PackedColorArray([Color(dark, 0.0), Color(dark, 0.0), Color(dark, 0.95), Color(dark, 0.95)]))
	var f := a.get_theme_default_font()
	var y := a.size.y - (15.0 if (a.get_parent().get_node("bar") as Control).visible else 7.0) - 20.0 * (lines.size() - 1)
	for i in range(lines.size()):
		var low: bool = v[3] != "" and i == lines.size() - 1
		var s := Lang.s(lines[i])
		var fs := 16 if low else 18
		while fs > 11 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > a.size.x - 6.0:
			fs -= 1
		var at := Vector2(0, y + 20.0 * i)
		a.draw_string_outline(f, at, s, HORIZONTAL_ALIGNMENT_CENTER, a.size.x, fs, 6, dark)
		a.draw_string(f, at, s, HORIZONTAL_ALIGNMENT_CENTER, a.size.x, fs, UiTheme.TEXT_DIM if not v[1] else a.get_meta("sub", Color("c3cbf0")) if low else Color.WHITE)


func _bust_comp(a: Control, t: Texture2D, tint: Color) -> void:
	if _heads.is_empty():
		_heads = JSON.parse_string(FileAccess.get_file_as_string("res://data/heads.json"))
	var h: Array = _heads.get(t.resource_path.get_file().get_basename().trim_prefix("comp_"), [t.get_width() * 0.3, 0.0, t.get_width() * 0.4])
	var rw := float(h[2]) * 1.2
	var rh := rw * a.size.y / a.size.x
	if rh < float(h[2]) * 1.15:   # 납작한 칸은 높이에 맞춤
		rh = float(h[2]) * 1.15
		rw = rh * a.size.x / a.size.y
	var src := Rect2(float(h[0]) + float(h[2]) / 2.0 - rw / 2.0, float(h[1]) - float(h[2]) * 0.02, rw, rh)
	var cut := src.intersection(Rect2(Vector2.ZERO, t.get_size()))
	var z := a.size.x / rw
	a.draw_texture_rect_region(t, Rect2((cut.position - src.position) * z, cut.size * z), cut, tint)


static var _used := {}   # 아이콘마다 여백을 뺀 그림 자리


func _bust_icon(a: Control, t: Texture2D, id: String, h: float, tint: Color) -> void:   # 위쪽 h 높이 안에 여백을 뺀 그림을 꽉 차게
	if not _used.has(id):
		var img := t.get_image()
		var u := Rect2(img.get_used_rect())
		var k := t.get_size() / Vector2(img.get_size())
		_used[id] = Rect2(u.position * k, u.size * k)
	var r: Rect2 = _used[id]
	var box := Vector2(a.size.x - 6.0, h)
	var z := minf(minf(box.x / r.size.x, box.y / r.size.y), 1.1)
	a.draw_texture_rect_region(t, Rect2(Vector2(a.size.x, h + 4.0) / 2.0 - r.size * z / 2.0, r.size * z), r, tint)


func _tile(b: Button, size: Vector2, icon_w: int) -> void:
	b.custom_minimum_size = size
	b.expand_icon = false
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.add_theme_constant_override("icon_max_width", icon_w)
	b.add_theme_font_size_override("font_size", 18)
	var bar := _pbar()
	bar.name = "bar"
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.step = 0.001
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(bar)
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = 12
	bar.offset_right = -12
	bar.offset_top = -16
	bar.offset_bottom = -9
	for t in [["tag", Control.PRESET_TOP_LEFT, UiTheme.GOLD], ["up", Control.PRESET_TOP_RIGHT, Color("6fe06f")]]:
		var tl := Label.new()
		tl.name = t[0]
		tl.add_theme_font_size_override("font_size", 18)
		tl.add_theme_color_override("font_color", Color(0.1, 0.07, 0.02))
		tl.add_theme_constant_override("outline_size", 0)
		tl.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)   # 어두운 글자에 그림자가 겹치면 획이 메워짐
		var sb := UiTheme.box(t[2], Color(0, 0, 0, 0), 5, 0)
		sb.set_content_margin_all(1)
		sb.content_margin_left = 5
		sb.content_margin_right = 5
		tl.add_theme_stylebox_override("normal", sb)
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tl)
		tl.set_anchors_preset(t[1])
		tl.grow_horizontal = Control.GROW_DIRECTION_BEGIN if t[0] == "up" else Control.GROW_DIRECTION_END
		tl.offset_left = -4.0 if t[0] == "up" else 4.0
		tl.offset_right = tl.offset_left
		tl.offset_top = 4.0
		tl.offset_bottom = 4.0


# "노랑★2" 글자 대신 색 별을 그림 위에 겹쳐 보여 줌
func _star_str(n: int) -> String:
	var c: int = Codex.star_parts(n)[1]
	return "★".repeat(c) if c <= 5 else "★%d" % c


func _stars(b: Button, n: int, r: Rect2) -> void:
	var l: Label = b.get_node_or_null("stars")
	if l == null:
		l = Label.new()
		l.name = "stars"
		l.position = r.position
		l.size = r.size
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 18)
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.1))
		l.add_theme_constant_override("outline_size", 7)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
	l.text = _star_str(n)
	var sw := r.size.x if r.size.x > 40.0 else b.size.x if b.size.x > 40.0 else 120.0   # 좁은 칸에서 테두리를 넘지 않게
	l.add_theme_font_size_override("font_size", clampi(int((sw - 8.0) / maxf(l.text.length(), 1.0)), 11, 18))
	l.add_theme_color_override("font_color", Codex.STAR_COLS[Codex.star_parts(n)[0]])


# 처음 만난 SR 이상 영웅의 등장 장면 (빛줄기 + 전신 그림). 누르거나 2.5초 뒤 다음
func _toggle_chip(b: Button) -> void:   # 전투 화면 위의 켜고 끄는 단추 (AUTO, 자동 도전)
	UiTheme.overlay(b, false)
	for st in ["pressed", "hover_pressed"]:
		var sb := UiTheme.box(Color(0.07, 0.09, 0.2, 0.85), UiTheme.GOLD, 12, 2)
		sb.set_content_margin_all(6)
		b.add_theme_stylebox_override(st, sb)
	for cn in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(cn, UiTheme.GOLD)


func _boost(c: Control, txt: String) -> void:   # 강화한 칸: 금빛이 훑고 지나가고 불티와 글이 떠오름
	battle_view.power_up()
	var ov: Control = c.get_meta("boost") if c.has_meta("boost") and is_instance_valid(c.get_meta("boost")) else null
	if ov == null:
		ov = Control.new()
		ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ov.z_index = 20
		var host: Window = c.get_window()   # 팝업 안의 칸이면 그 창에 붙임
		if host == get_window():
			add_child(ov)
		else:
			ov.top_level = true   # 창이 자식 크기를 맞춰 버리지 않게
			host.add_child(ov)
		c.set_meta("boost", ov)
		var o := ov
		o.draw.connect(func():
			var t: float = (Time.get_ticks_msec() - int(o.get_meta("t0"))) / 800.0
			if t >= 1.0 or not is_instance_valid(c) or not c.is_visible_in_tree() or (tabs.is_ancestor_of(c) and not tabs.get_global_rect().has_point(c.get_global_rect().get_center())):   # 밀려서 가려진 칸은 아래 메뉴 위에 그리지 않게
				return
			var sz := o.size
			var fade := 1.0 - t * t
			o.draw_style_box(UiTheme.box(Color(1.0, 0.85, 0.4, 0.28 * fade), Color(1.0, 0.86, 0.4, fade), 10, 3), Rect2(Vector2.ZERO, sz))
			for k in range(6):   # 훑는 빛
				var x := lerpf(-30.0, sz.x + 30.0, minf(t * 1.6, 1.0)) - k * 9.0
				if x > 4.0 and x < sz.x - 12.0:
					o.draw_rect(Rect2(x, 3, 9, sz.y - 6.0), Color(1, 1, 0.85, (0.5 - k * 0.08) * fade))
			for k in range(12):   # 불티
				var q := clampf(t * 1.3 - (k % 4) * 0.08, 0.0, 1.0)
				o.draw_circle(Vector2(sz.x * fposmod(k * 0.381 + 0.1, 1.0), sz.y * (0.9 - 1.1 * q)), 4.0 * (1.0 - q), Color(1.0, 0.9, 0.5, 1.0 - q))
			var fs := 26
			var tx: String = o.get_meta("txt")
			var w := get_theme_default_font().get_string_size(Lang.s(tx), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var tile := sz.x < 240.0 and sz.y > 80.0   # 작은 강화 칸은 글이 없는 오른쪽 위에
			_pic_text(o, Vector2(sz.x * (0.8 if tile or enh_all.values().has(c) else 0.65) - w / 2.0, (sz.y * 0.5 + 14.0 if sz.y < 120.0 and not tile else sz.y * 0.26 + 9.0) - (8.0 if tile else 22.0) * t), tx, fs, Color(0.55, 1.0, 0.55, minf(5.0 - 5.0 * t, 1.0))))
		o.create_tween().set_loops().tween_callback(func():
			if Time.get_ticks_msec() - int(o.get_meta("t0")) > 800:
				o.queue_free()
			else:
				if is_instance_valid(c):   # 창이 자리 잡거나 목록이 밀려도 칸을 따라감
					o.size = c.size
					o.global_position = c.global_position
				o.queue_redraw()).set_delay(0.016)
	ov.set_meta("t0", Time.get_ticks_msec())   # 꾹 누르는 동안은 같은 칸을 처음부터 다시
	ov.set_meta("txt", txt)
	ov.size = c.size
	ov.global_position = c.global_position


func _boost_diff(cards: Array, before: Array, after: Array) -> void:   # 오른 칸만
	var brk := cards == grow_cards and mini(after[0], after[1]) / 100 > mini(before[0], before[1]) / 100   # 골드 능력치 돌파
	for i in range(cards.size()):
		if after[i] > before[i]:
			_boost(cards[i], "+%d%s" % [after[i] - before[i], "  돌파!" if brk and i < 2 else ""])


var summon_cut := true


const CIRCLE := [preload("res://assets/ui/circle_out.png"), preload("res://assets/ui/circle_in.png")]


func _summon_burst(col: Color, top := 1, named := true) -> void:   # 등급이 한 단계씩 올라가는 연출. 셋에 하나는 파란빛에서 곧바로 터짐 (누르면 건너뜀)
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.z_index = 100
	c.set_meta("cut", true)
	add_child(c)
	var t0 := Time.get_ticks_msec()
	var steps := maxi(top - 1, 0)
	var total := 0.7 + 0.32 * steps
	var sneak := top >= 3 and randf() < 0.33
	c.set_meta("at", mini(top, 1))
	c.draw.connect(func():
		var s := (Time.get_ticks_msec() - t0) / 1000.0
		var up := s - 0.4   # 첫 승급까지
		var at := clampi(1 + ceili(up / 0.32), mini(top, 1), top) if steps > 0 and up > 0.0 else mini(top, 1)
		if sneak and s < total - 0.3:
			at = 1
		if at != int(c.get_meta("at")):   # 승급
			c.set_meta("at", at)
			c.set_meta("hit", s)
			_sfx("tier", pow(2.0, [0, 0, 0, 4, 7, 12][clampi(at, 0, 5)] / 12.0))
			_buzz([0, 0, 0, 40, 80, 140][clampi(at, 0, 5)])   # SSR · UR · EX 로 오를수록 길게
		var hit := clampf(1.0 - (s - float(c.get_meta("hit", -9.0))) / 0.25, 0.0, 1.0)
		var t := s / total
		var m := c.size * Vector2(0.5, 0.44) + Vector2(sin(s * 90.0), cos(s * 77.0)) * 9.0 * hit
		var q: Color = Color("6fb4ff") if at <= 1 and top > 1 else (Codex.rarities[at]["color"] as Color).lightened(0.2)
		if top <= 1:
			q = Color("6fb4ff").lerp(col.lightened(0.25), smoothstep(0.35, 0.6, t))
		var r := 190.0 * smoothstep(0.0, 0.25, s) * (1.0 + 0.09 * maxi(at - 1, 0) + 0.18 * hit)
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.02, 0.02, 0.07, 0.94 * minf(s * 9.0, 1.0)))
		if at >= 3:
			UiTheme.rays(c, m, 620.0, Color(q, 0.35 + 0.4 * hit), s * 2.0)
		for k in range(10):   # 번지는 빛
			c.draw_circle(m, r * (1.5 - k * 0.13), Color(q, 0.05))
		for g in range(2):
			var cr := r * 1.25 / 0.86
			c.draw_set_transform(m, (s * (0.8 + 0.5 * at)) * (-1.0 if g == 0 else 1.6))
			c.draw_texture_rect(CIRCLE[g], Rect2(-cr, -cr, cr * 2.0, cr * 2.0), false, q.lightened(0.5 * hit))
		c.draw_set_transform(Vector2.ZERO)
		for k in range(24):   # 가운데로 모이는 빛알
			var far := fposmod(k * 0.37 - s * 2.3, 1.0)
			c.draw_circle(m + Vector2.from_angle(k * 2.4 + s) * (r * 0.3 + 330.0 * far), 2.0 + 4.0 * (1.0 - far), Color(q.lightened(0.5), 1.0 - far))
		for k in range(12):
			c.draw_circle(m, r * 0.5 * (1.0 + 0.12 * sin(s * 31.0)) * (1.0 - k / 13.0), Color(q.lightened(0.06 * k), 0.04 + 0.016 * k))
		if hit > 0.0:   # 승급할 때 퍼지는 고리
			c.draw_arc(m, r * 1.25 + 420.0 * (1.0 - hit), 0.0, TAU, 72, Color(q.lightened(0.4), hit), 10.0, true)
		if named and at >= 2:
			var nm := str(Codex.rarities[at]["name"])
			var fs := int(76 + 26 * hit)
			_pic_text(c, m + Vector2(-get_theme_default_font().get_string_size(Lang.s(nm), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0, r * 1.25 + 105.0), nm, fs, q.lightened(0.3))
		var bang := smoothstep(total - 0.2, total, s)
		c.draw_circle(m, bang * c.size.y, Color(col.lightened(0.6), bang)))
	c.create_tween().set_loops().tween_callback(c.queue_redraw).set_delay(0.016)
	c.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed and Time.get_ticks_msec() - t0 > 250: c.queue_free())   # 소환 단추를 두 번 두드려도 남게
	c.create_tween().tween_callback(c.queue_free).set_delay(total)
	await c.tree_exited

func _new_cuts(rs: Array) -> void:   # 새로 얻은 SR 이상 영웅과 SSR 이상 장비·스킬·펫·유물의 등장 장면 (높은 등급 셋까지, 같은 등급이면 영웅 먼저)
	if not summon_cut:
		return
	var news: Array = []   # [등급, 영웅인지, id]
	for r in rs:
		if r.has("ticket"):
			continue
		var cs: bool = int(r["system"]) == Companions.SYS
		for id in r.get("new_items", []):
			var rar := int((Companions.info(id) if cs else Codex.item(id)).get("rarity", 0))
			if rar >= (2 if cs else 3):
				news.append([rar, cs, id])
	news.sort_custom(func(a, b): return a[0] > b[0] if a[0] != b[0] else a[1] and not b[1])
	for n in news.slice(0, 3):
		await _comp_cut(n[2])


func _comp_cut(id: String) -> void:   # 영웅 말고 도감 아이템도
	var it := Codex.item(id)
	var col := Companions.color(id) if it.is_empty() else Codex.color(id)
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.z_index = 100
	c.set_meta("cut", true)
	add_child(c)
	var t0 := Time.get_ticks_msec()
	c.draw.connect(func():
		var t := (Time.get_ticks_msec() - t0) / 1000.0
		var a := clampf(t / 0.25, 0.0, 1.0)
		var m := c.size * Vector2(0.5, 0.44)
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.02, 0.02, 0.07))   # 소환 화면이 비치지 않게
		UiTheme.rays(c, m, 900.0 * a, Color(col.lightened(0.25), 0.75 * a), t * 1.4)
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, clampf(1.0 - t / 0.45, 0.0, 1.0) * 0.9)))
	var pic := TextureRect.new()
	pic.texture = load(Companions.illust(game, id)) if it.is_empty() else UiTheme.icon(Codex.icon(id), 320)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = UiTheme.FILTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.size = Vector2(540, 660) if it.is_empty() else Vector2(320, 320)
	pic.position = size * Vector2(0.5, 0.44) - pic.size / 2.0
	pic.pivot_offset = pic.size / 2.0
	c.add_child(pic)
	var inf := Companions.info(id) if it.is_empty() else {"rarity": it["rarity"], "name": it["name"], "role": "%s %s" % [Codex.EFFECT_NAMES[it["effect"]], Codex.eff_text(game, id)]}
	for t in [["NEW", 0.08, 40, UiTheme.GOLD], [Codex.rarities[inf["rarity"]]["name"], 0.72, 64, col.lightened(0.2)], [inf["name"], 0.79, 40, Color.WHITE], [inf["role"], 0.84, 24, col.lightened(0.45)]]:
		var l := Label.new()
		l.text = t[0]
		l.position = Vector2(0, size.y * t[1])
		l.size = Vector2(size.x, 0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", t[2])
		l.add_theme_color_override("font_color", t[3])
		l.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.1))
		l.add_theme_constant_override("outline_size", 12)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(l)
	pic.scale = Vector2(1.35, 1.35)
	var rare := int(inf["rarity"]) >= 3
	if int(inf["rarity"]) >= 4:   # UR·EX 는 그림자부터
		var tx: Array = c.get_children().slice(2)   # 등급, 이름, 역할
		tx.append(pic)
		for x in tx:
			x.modulate = Color.BLACK if x == pic else Color.TRANSPARENT
			var tb := c.create_tween()
			tb.tween_property(x, "modulate", Color(3, 3, 3), 0.08).set_delay(0.7)
			tb.tween_property(x, "modulate", Color.WHITE, 0.3)
	var tw := c.create_tween()
	tw.tween_property(pic, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tk := c.create_tween().set_loops()
	tk.tween_callback(c.queue_redraw).set_delay(0.016)
	c.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed and Time.get_ticks_msec() - t0 > (1000 if rare else 250): c.queue_free())   # [다시 소환] 연타에 새 SSR 이 묻히지 않게
	c.create_tween().tween_callback(c.queue_free).set_delay(2.5)
	_sfx("rare" if rare else "tier", RARE_PITCH[int(inf["rarity"])])
	await c.tree_exited


const RARE_PITCH := [1.0, 1.0, 1.0, 1.0, 1.12, 1.26]   # UR·EX 는 더 높은 소리


func _reveal(cards: Array) -> void:   # 낮은 등급부터 한 장씩, SSR 이상은 멈칫한 뒤 번쩍. [카드, 등급]
	for cd in cards:
		cd[0].modulate.a = 0.0
	if cards.is_empty():
		return
	var tw: Tween = cards[0][0].get_parent().create_tween()   # 창이 닫히면 같이 끝남
	for i in range(cards.size() - 1, -1, -1):
		var b: Control = cards[i][0]
		tw.tween_callback(func(): if is_instance_valid(b): b.pivot_offset = b.size / 2.0)
		if cards[i][1] >= clampi(cards[0][1], 2, 3):
			tw.tween_interval(0.18)
			tw.tween_callback(func():
				if is_instance_valid(b):
					b.modulate = Color(3, 3, 3)
					b.scale = Vector2(1.3, 1.3)
					var t2 := b.create_tween().set_parallel()
					t2.tween_property(b, "modulate", Color.WHITE, 0.4)
					t2.tween_property(b, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					_sfx("rare" if cards[i][1] >= 3 else "tier", RARE_PITCH[cards[i][1]]))
		else:
			var k := cards.size() - 1 - i
			tw.tween_callback(func():
				if is_instance_valid(b):
					b.create_tween().tween_property(b, "modulate:a", 1.0, 0.12)
					if k % 2 == 0:   # 카드 놓는 소리는 두 장에 한 번
						_sfx("click", 1.0 + 0.03 * k))
			tw.tween_interval(0.05)


func _two_line(nm: String) -> String:   # 카드 폭(102)에 안 들어가는 긴 이름은 마지막 낱말을 다음 줄로
	if not nm.contains(" ") or nm.length() <= 6 and (Lang.now == "ko" or Lang.t(nm).length() <= 11):
		return nm
	var cut := nm.rfind(" ")
	for i in range(cut):
		if nm[i] == " " and maxi(i, nm.length() - i - 1) < maxi(cut, nm.length() - cut - 1):
			cut = i
	return nm.substr(0, cut) + "\n" + nm.substr(cut + 1)


static func _grade_box(col: Color, margin := 5, lift := 0.0) -> StyleBoxTexture:   # 등급 칸 공통: 어두운 바탕 가운데만 등급 색으로 빛남. SSR부터는 장식 틀. 금색(SSR)은 어두워지면 올리브색이라 주황 쪽으로
	var hi := Codex.rarities.slice(3).any(func(q): return Color(q["color"]) == col)
	var sb := UiTheme.tex("tile_hi" if hi else "tile", margin, margin)
	col = col.lightened(lift)
	sb.modulate_color = Color.from_hsv(0.085, col.s, col.v) if col.s > 0.5 and col.h > 0.09 and col.h < 0.17 else col
	return sb


func _tile_look(b: Button, col: Color, own: bool) -> void:   # 등급 색 바탕 + 테두리 (없으면 어두운 회색)
	b.remove_theme_color_override("icon_hover_color")   # 빈 칸 실루엣(_ghost) 색 되돌림
	b.remove_theme_color_override("icon_pressed_color")
	var rar: bool = own or Codex.rarities.any(func(q): return Color(q["color"]) == col)
	for st in ["normal", "hover", "pressed"]:
		var sb := _grade_box(col if own else (col.darkened(0.5) if rar else Color("4a5488")), 5, 0.15 if st == "hover" else 0.0)
		sb.set_meta("tile", true)
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		sb.content_margin_top = 8
		sb.content_margin_bottom = 16 if b.has_node("bar") else 6
		b.add_theme_stylebox_override(st, sb)


func _rar_mark(host: Control, r: int) -> void:   # 등급 색 바탕과 굵은 테두리, 등급 딱지 (사용자 요청: 뽑거나 받는 영웅·장비·유물). r < 0 이면 뗌
	if host.get_meta("rar", -1) == r:
		return
	host.set_meta("rar", r)
	var chip := host.get_node_or_null("rarc") as Label
	var edge := host.get_node_or_null("rarf") as Panel
	if r < 0:
		chip.visible = false
		edge.visible = false
		return
	var col: Color = Codex.rarities[r]["color"]
	if host is PanelContainer:
		host.add_theme_stylebox_override("panel", _grade_box(col, 9))
	elif not host.get_theme_stylebox("normal").has_meta("tile"):   # _tile_look 칸은 이미 등급 색. 그림 틀을 쓰는 보상 칸은 상태마다 바탕이 바뀌므로 테두리만 덧씌움
		if edge == null:
			edge = Panel.new()
			edge.name = "rarf"
			edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			host.add_child(edge)
			edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		edge.visible = true
		edge.add_theme_stylebox_override("panel", UiTheme.box(Color(col, 0.0), col, 10, 4))
	if chip == null:
		chip = Label.new()
		chip.name = "rarc"
		chip.add_theme_font_size_override("font_size", 18)
		chip.add_theme_color_override("font_color", Color(0.06, 0.05, 0.1))
		chip.add_theme_constant_override("outline_size", 0)
		chip.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(chip)
		if host is Container:
			chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			var lift := func(): chip.position = Vector2(-4, -7)
			host.sort_children.connect(lift)
		else:
			chip.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			chip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			chip.offset_left = -4.0
			chip.offset_right = -4.0
			chip.offset_top = 4.0
			if edge != null:   # 작은 보상 칸은 딱지가 얼굴을 가려 왼쪽 위 모서리로
				chip.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
				chip.grow_horizontal = Control.GROW_DIRECTION_END
				chip.position = Vector2(-3, -5)
			if host.has_node("up"):   # ▲ 는 딱지 아래로
				(host.get_node("up") as Label).offset_top = 30.0
	var cs := UiTheme.box(col, Color(0, 0, 0, 0), 5, 0)
	cs.set_content_margin_all(1)
	cs.content_margin_left = 6
	cs.content_margin_right = 6
	chip.add_theme_stylebox_override("normal", cs)
	chip.text = Codex.rarities[r]["name"]
	chip.visible = true


func _n_tag(n: float, fresh: bool, id := "") -> String:   # 소환 결과 딱지: 한 장이면 "x1" 은 뺌. 바로 끼운 새 장비는 "장착"
	return " ".join((["장착" if _eq_ids(0).has(id) else "NEW"] if fresh else []) + (["x%s" % _cnt(n)] if n > 1.0 else []))


func _tile_state(b: Button, tag: String, up: bool, frac: float) -> void:   # frac < 0 이면 막대 숨김
	(b.get_node("tag") as Label).text = tag
	(b.get_node("tag") as Label).visible = tag != ""
	(b.get_node("up") as Label).text = "▲"
	(b.get_node("up") as Label).visible = up
	(b.get_node("bar") as ProgressBar).visible = frac >= 0.0
	(b.get_node("bar") as ProgressBar).value = clampf(frac, 0.0, 1.0)


# ── 영웅 화면 ──
const GROW := [["lv", "tab_성장"], ["star", "role_3"], ["w", ""], ["a", ""]]   # [종류, 그림]
var comp_own := false   # 가진 영웅만 보기
var comp_filter := -1   # -1 전체, 0~3 역할


func _role_icon(role: int, h: int) -> Texture2D:
	return UiTheme.icon("res://assets/art/%s.png" % ("role_buff" if role == 3 else "role_%d" % role), h)


func _pic(parent: Node, tex: Texture2D, sz: float) -> TextureRect:   # 누르기를 막지 않는 작은 그림
	var t := TextureRect.new()
	t.texture = tex
	t.texture_filter = UiTheme.FILTER
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(sz, sz)
	t.size = Vector2(sz, sz)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t


func _comp_short(id: String) -> String:   # 별명 없이 이름만
	var nm: String = Companions.info(id)["name"]
	return nm.get_slice(" ", nm.count(" "))


func _build_comp(v: VBoxContainer) -> void:
	Companions._ensure()
	var pc := _card(v)
	var hb := HBoxContainer.new()
	pc.add_child(hb)
	var hl := Label.new()
	hl.add_theme_color_override("font_color", UiTheme.GOLD)
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(hl)
	var syn := Label.new()
	hb.add_child(syn)
	var party := HBoxContainer.new()
	party.alignment = BoxContainer.ALIGNMENT_CENTER
	party.add_theme_constant_override("separation", 8)
	var stage := PanelContainer.new()   # 빨간 칸 셋 → 월드 배경 위에 나란히 선 다섯 명
	stage.add_theme_stylebox_override("panel", UiTheme.box(Color("141a3c"), UiTheme.GOLD, 10, 2))
	stage.clip_contents = true
	pc.add_child(stage)
	var bg := TextureRect.new()
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.6, 0.6, 0.72)
	stage.add_child(bg)
	stage.add_child(party)
	var slots: Array = []
	for i in range(Companions.SLOTS):
		var b := _btn(party, "", func():
			var pt := Companions.party(game)
			if i >= Companions.slots(game):
				_say_locked("영웅 %d번 칸" % (i + 1), Formulas.label(Companions.SLOT_OPEN[i]))
			elif i < pt.size():
				_comp_detail(pt[i])
			else:
				var rest: Array = comp_ui["cells"].map(func(x): return x[1]).filter(func(x): return Companions.owned(game, x) and not pt.has(x))   # 쉬는 영웅이 있으면 소환 대신 그 영웅 창 ([편성])
				if not rest.is_empty():
					_comp_detail(rest[0])
					return
				_open_summon(Companions.SYS))
		_tile(b, Vector2(118, 172), 128)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 18)
		(b.get_node("bar") as ProgressBar).visible = false
		slots.append([b, _pic(b, null, 34)])
		slots[-1][1].position = Vector2(6, 34)
		var plus := Label.new()
		plus.text = "+"
		plus.set_anchors_preset(Control.PRESET_FULL_RECT)
		plus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plus.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		plus.add_theme_font_size_override("font_size", 72)
		plus.add_theme_constant_override("outline_size", 10)
		plus.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.1))
		b.add_child(plus)
		slots[-1].append(plus)
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 8)
	# 역할 고르기 줄 오른쪽에 붙임)
	var go := _btn(acts, "소환", func(): _open_summon(Companions.SYS))   # 영웅 소환 탭으로
	go.add_theme_color_override("font_color", UiTheme.GOLD)
	var cafb := _btn(acts, "자동 편성", func():
		if not comp_ui["better"]:   # [추천 영웅]
			_comp_detail(comp_ui["rise"])
			return
		var was := [Companions.cp_mult(game), Companions.team_value(game, Companions.party(game)), Companions.party(game).duplicate()]
		Companions.auto_form(game)
		for i in range(Companions.party(game).size()):   # 새로 들어온 영웅
			if not was[2].has(Companions.party(game)[i]):
				_boost(comp_ui["slots"][i][0], "")
		if Companions.cp_mult(game) < was[0]:   # 화면의 전투력은 떨어져도 보스전에서 세지는 편성
			battle_view.flash("보스전 +%d%%" % roundi((Companions.team_value(game, Companions.party(game)) / was[1] - 1.0) * 100.0))
		_refresh())
	var cupb := _btn(acts, "모두 강화", func():
		var lvs := func() -> Array: return Companions.party(game).map(func(x): return Companions.lv(game, x) + Companions.star(game, x))
		var was: Array = lvs.call()
		var st := {}
		for cell in comp_ui["cells"]:
			st[cell[1]] = Companions.star(game, cell[1])
		var n := Companions.grow_all(game)
		var ex0 := Enhance.total_mult(game)
		if Badges.hero_mats(game) and Enhance.all(game, Companions.SYS) > 0:   # 각성과 초월도 함께
			n += 1
			battle_view.flash("전투력 " + _mult_text(Enhance.total_mult(game) / ex0))
		if n > 0:
			_sfx("enhance")
			_boost_diff(comp_ui["slots"].slice(0, was.size()).map(func(x): return x[0]), was, lvs.call())
			var pt := Companions.party(game)
			var rest: Array = comp_ui["cells"].map(func(x): return x[1]).filter(func(x): return not pt.has(x) and Companions.star(game, x) > st[x])
			if not rest.is_empty():   # 목록 아래에 있어 안 보이는 영웅은 이름으로
				battle_view.toast("%s %s" % [_comp_short(rest[0]), Codex.star_text(Companions.star(game, rest[0]))] + (Lang.s("  외 %d명") % (rest.size() - 1) if rest.size() > 1 else ""))
			for cell in comp_ui["cells"]:   # 별이 오른 영웅은 레벨과 따로
				if Companions.star(game, cell[1]) > st[cell[1]]:
					_sfx("promote")
					_boost(comp_ui["slots"][pt.find(cell[1])][0] if pt.has(cell[1]) else cell[0], Codex.star_text(Companions.star(game, cell[1])))
		else:
			var no := Companions.lack(game)
			battle_view.flash("%s가 부족합니다" % no if no != "" else "재료가 부족합니다")
		_refresh())
	for b in acts.get_children():
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var frow := HBoxContainer.new()   # 역할 고르기
	frow.add_theme_constant_override("separation", 4)
	v.add_child(frow)
	var fb: Array = []
	for r in range(-1, Companions.ROLES.size()):
		var b := _btn(frow, "전체" if r < 0 else Companions.ROLES[r], func(): comp_filter = r; _refresh())
		if r >= 0:
			b.icon = _role_icon(r, 24)
			b.add_theme_color_override("icon_normal_color", Color.WHITE)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if r >= 0:   # 그림만
			b.text = ""
			b.tooltip_text = Companions.ROLES[r]
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fb.append(b)
	var ob := _btn(frow, "보유", func(): comp_own = not comp_own; _refresh())   # 가진 영웅만 보기
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	acts.add_theme_constant_override("separation", 4)
	acts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	acts.size_flags_stretch_ratio = 6.5
	frow.add_child(acts)
	var mine := HFlowContainer.new()   # [보유]를 켜면 등급으로 나누지 않고 쓰는 영웅부터 한 줄로
	mine.add_theme_constant_override("h_separation", 4)
	mine.add_theme_constant_override("v_separation", 4)
	v.add_child(mine)
	mine.resized.connect(_fit_flow.bind(mine, 0))
	var rows: Array = []
	var cells: Array = []
	for r in range(Codex.rarities.size() - 1, -1, -1):   # 높은 등급부터
		var box := VBoxContainer.new()
		v.add_child(box)
		var rl := Label.new()
		rl.add_theme_color_override("font_color", Codex.rarities[r]["color"])
		box.add_child(rl)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 4)
		flow.add_theme_constant_override("v_separation", 4)
		box.add_child(flow)
		rows.append([rl, r, box])
		flow.resized.connect(_fit_flow.bind(flow, 0))
		for c in Companions.all:
			if c["rarity"] != r:
				continue
			var id: String = c["id"]
			var b := _btn(flow, "", func(): _comp_detail(id))
			_tile(b, Vector2(120, 160), 84)
			_pic(b, _role_icon(Companions.ROLES.find(c["role"]), 26), 26).position = Vector2(5, 32)
			cells.append([b, id, flow])
	var nobox := VBoxContainer.new()   # 못 얻은 영웅은 가진 영웅 뒤에 모음
	v.add_child(nobox)
	var nol := Label.new()
	nol.text = "미보유"
	nol.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	nobox.add_child(nol)
	var noflow := HFlowContainer.new()
	noflow.add_theme_constant_override("h_separation", 4)
	noflow.add_theme_constant_override("v_separation", 4)
	nobox.add_child(noflow)
	noflow.resized.connect(_fit_flow.bind(noflow, 0))
	comp_ui = {"none": noflow, "mine": mine, "auto": cafb, "go": go, "bg": bg, "head": hl, "syn": syn, "slots": slots, "rows": rows, "cells": cells, "up": cupb, "filter": fb, "own": ob, "at": frow.get_index() + 1}


# ── 인연 ──
var bond_ui := {}


func _build_bonds(v: VBoxContainer) -> void:
	Companions._ensure()
	var top := HBoxContainer.new()
	_card(v).add_child(top)
	var sum := Label.new()
	sum.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sum.add_theme_color_override("font_color", UiTheme.GOLD)
	sum.add_theme_font_size_override("font_size", 20)
	top.add_child(sum)
	var rows: Array = []
	for i in range(Companions.BONDS.size()):
		var c := _card(v)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		c.add_child(hb)
		var faces: Array = []
		for id in Companions.BONDS[i][1]:
			var b := _btn(hb, "", func(): _comp_detail(id))
			_tile(b, Vector2(92, 104), 76)
			faces.append([b, id])
		var tx := VBoxContainer.new()
		tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tx.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_child(tx)
		var nm := Label.new()
		nm.text = Companions.BONDS[i][0]
		nm.add_theme_font_size_override("font_size", 20)
		tx.add_child(nm)
		var ef := Label.new()
		tx.add_child(ef)
		var lv := Label.new()
		lv.add_theme_font_size_override("font_size", 22)
		lv.custom_minimum_size.x = 84
		lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		hb.add_child(lv)
		rows.append({"card": c.get_parent(), "faces": faces, "name": nm, "eff": ef, "lv": lv})
	bond_ui = {"box": v, "sum": sum, "rows": rows}


func _refresh_bonds() -> void:
	if not bond_ui["box"].is_visible_in_tree():
		return
	bond_ui["sum"].text = "전투력 +%.1f%%" % ((Companions.bond_mult(game) - 1.0) * 100.0)
	var order: Array = []
	for i in range(bond_ui["rows"].size()):
		var r: Dictionary = bond_ui["rows"][i]
		var can := Companions.bond_can(game, i)
		var cur := Companions.bond_lv(game, i)
		var n: int = r["faces"].filter(func(f): return Companions.owned(game, f[1])).size()
		order.append([0 if can > cur else 1 if n == 2 else 2 if cur > 0 else 3, -n if cur == 0 else 0, i, r["card"]])
		r["lv"].text = "%d/3" % n if can == 0 else "Lv%d" % maxi(can, cur)
		r["lv"].add_theme_color_override("font_color", UiTheme.GOLD if can > cur else Color.WHITE if cur > 0 else UiTheme.TEXT_DIM)
		r["name"].add_theme_color_override("font_color", Color.WHITE if can > 0 else UiTheme.TEXT_DIM)
		r["eff"].text = "전투력 +%.1f%%" % (Companions.bond_pct(i, maxi(1, maxi(can, cur))) * 100.0)
		r["eff"].add_theme_color_override("font_color", Color("6fe06f") if can > 0 else UiTheme.TEXT_DIM)
		for f in r["faces"]:
			var b: Button = f[0]
			var own := Companions.owned(game, f[1])
			var sig := "%s|%d|%s" % [own, Companions.star(game, f[1]), Companions.wearing(game, f[1])]
			if b.get_meta("sig", "") == sig:
				continue
			b.set_meta("sig", sig)
			_tile_look(b, Companions.color(f[1]), own)
			_tile_state(b, "", false, -1.0)
			_bust(b, f[1], own, "")
			_stars(b, Companions.star(game, f[1]) if own else 0, Rect2(0, 76, 92, 24))
	order.sort()
	for k in range(order.size()):
		if order[k][3].get_index() != k + 1:
			order[k][3].get_parent().move_child(order[k][3], k + 1)


func _refresh_comp() -> void:
	_refresh_bonds()
	var pt := Companions.party(game)
	comp_ui["head"].text = "영웅 %d/%d" % [Companions.discovered(game), Companions.all.size()]
	if Companions.own_mult(game) > 1.0:
		comp_ui["head"].text += "   보유 효과 +%.1f%%" % ((Companions.own_mult(game) - 1.0) * 100.0)
	comp_ui["syn"].visible = not pt.is_empty()
	var sn := maxi(Companions._roles(pt), 3)
	comp_ui["syn"].text = "역할 %d종 +%d%%" % [sn, roundi(Companions.SYNERGY[sn] * 100.0)]
	comp_ui["syn"].add_theme_color_override("font_color", Color("6fe06f") if Companions.synergy(pt) > 0.0 else UiTheme.TEXT_DIM)
	var asig := hash([game.comp, game.comp_shard, Companions.party(game), game.holdings[Companions.SYS], game.blocked])
	if comp_ui.get("seen", 0) != asig:
		comp_ui["seen"] = asig
		comp_ui["seen_ms"] = Time.get_ticks_msec()
	if comp_ui.get("asig", 0) != asig and (comp_ui.get("bpt", null) != pt or Time.get_ticks_msec() - int(comp_ui["seen_ms"]) >= 300):
		comp_ui["asig"] = asig
		comp_ui["bpt"] = pt.duplicate()
		comp_ui["better"] = Companions.auto_better(game)
		comp_ui["shows"] = comp_ui["better"] and Companions.auto_shows(game)
		var plus := Companions.team_value(game, Companions.best_team(game)) / maxf(Companions.team_value(game, pt), 1e-9) if comp_ui["better"] else 1.0
		comp_ui["plus"] = "" if plus < 1.01 else "\n보스전 x%d" % int(plus) if plus >= 10.0 else "\n보스전 +%d%%" % roundi((plus - 1.0) * 100.0)
		comp_ui["rise"] = "" if comp_ui["better"] else Companions.rising(game)
	comp_ui["auto"].text = "자동 편성" + comp_ui["plus"] if comp_ui["better"] else "추천 영웅" if comp_ui["rise"] != "" else "최적 편성"   # 재료를 옮기면 더 세지는 영웅이 쉬고 있음
	comp_ui["auto"].add_theme_font_size_override("font_size", 16 if comp_ui["plus"] != "" else 20)
	comp_ui["auto"].disabled = not comp_ui["better"] and comp_ui["rise"] == ""
	_hl(comp_ui["auto"], comp_ui["shows"])   # 보이는 전투력이 떨어지는 편성은 누를 수만 있고 권하지 않음
	_hl(comp_ui["up"], (Badges.comp_up(game) or Badges.hero_mats(game)) and not comp_ui["shows"])
	comp_ui["up"].visible = Companions.discovered(game) > 1   # 용사뿐이면 [소환] 하나만
	comp_ui["auto"].visible = comp_ui["up"].visible
	_hl(comp_ui["go"], true)
	comp_ui["go"].visible = not comp_ui["up"].visible
	_set_tab_on(comp_ui["own"], comp_own)
	for i in range(comp_ui["filter"].size()):
		_set_tab_on(comp_ui["filter"][i], comp_filter == i - 1)
	comp_ui["bg"].texture = UiTheme.backdrop(game.pool_world())
	var sh := 262 if page_big else 136
	var ih := 206 if page_big else 72
	comp_ui["head"].get_parent().visible = page_big   # 모은 수와 보유 효과는 크게 볼 때만
	for i in range(Companions.SLOTS):
		var b: Button = comp_ui["slots"][i][0]
		var rp: TextureRect = comp_ui["slots"][i][1]
		var id: String = pt[i] if i < pt.size() else ""
		var shut: bool = i >= Companions.slots(game) and id == ""   # 아직 안 열린 칸
		var sig := str(shut) + "%s|%d|%d|%s|%s" % [id, Companions.star(game, id), Companions.lv(game, id), Companions.passive(game, id) if id != "" else 0.0, Companions.wearing(game, id)] + str(page_big)
		if b.get_meta("sig", "") == sig:
			continue
		b.set_meta("sig", sig)
		rp.visible = id != ""
		comp_ui["slots"][i][2].visible = id == ""
		comp_ui["slots"][i][2].text = Formulas.label(Companions.SLOT_OPEN[i]) if shut else "+"
		comp_ui["slots"][i][2].add_theme_font_size_override("font_size", 22 if shut else 72)
		comp_ui["slots"][i][2].add_theme_color_override("font_color", UiTheme.TEXT_DIM if shut else Color.WHITE)
		var rowl := b.get_node("tag") as Label   # 그 자리에서 패시브가 커지는 영웅이면 금색
		rowl.text = "앞줄" if i < Companions.FRONT else "뒷줄"
		rowl.visible = id != ""
		rowl.modulate = Color.WHITE if id != "" and Companions.row_fit(id, i) else Color(0.6, 0.62, 0.72)
		(b.get_node("up") as Label).visible = false
		_tile_look(b, Companions.color(id) if id != "" else Color.WHITE, id != "")
		b.custom_minimum_size.y = sh
		b.add_theme_constant_override("icon_max_width", 104)   # 다섯 명이 화면 폭에 들어가게
		for st in ["normal", "hover", "pressed"]:
			var ss := StyleBoxFlat.new()
			ss.bg_color = Color(Companions.color(id) if id != "" else Color.WHITE, 0.08 if st == "normal" else 0.2)
			ss.border_color = Companions.color(id) if id != "" else Color("5a6490")
			ss.border_width_bottom = 4
			ss.content_margin_top = 6
			ss.content_margin_bottom = 8
			b.add_theme_stylebox_override(st, ss)
		b.add_theme_color_override("icon_normal_color", Color.WHITE)
		_stars(b, Companions.star(game, id) if id != "" else 0, Rect2())
		var sl: Label = b.get_node("stars")   # 이름 바로 위 가운데
		sl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		sl.offset_top = -64 if page_big else -54
		sl.offset_bottom = -40 if page_big else -30
		if id == "" or page_big:
			_bust(b, "", false, "")
		if id == "":
			_ghost(b, Companions.illust(game, ["c05", "c01", "c03", "c02", "c04"][i]), ih)
			if not page_big:
				_bust(b, ["c05", "c01", "c03", "c02", "c04"][i], false, "")
				b.get_node("art").modulate = Color(0.12, 0.15, 0.28, 0.9)
			b.text = " "
			b.add_theme_font_size_override("font_size", 18)
			b.remove_theme_color_override("font_color")
			continue
		var full := UiTheme.icon(Companions.illust(game, id), ih)
		var part := AtlasTexture.new()   # 날개처럼 넓은 그림도 키가 같게 옆만 자름
		part.atlas = full
		part.region = Rect2(maxf(0.0, (full.get_width() - 104.0) / 2.0), 0, minf(full.get_width(), 104.0), full.get_height())
		b.icon = part
		rp.texture = _role_icon(Companions.ROLES.find(Companions.role_name(id)), 34)
		b.text = _comp_short(id) + ("  Lv%d" % Companions.lv(game, id) if Companions.lv(game, id) > 0 else "")
		b.add_theme_font_size_override("font_size", 15)
		b.add_theme_color_override("font_color", Color.WHITE)
		if not page_big:
			_bust(b, id, true, b.text)
			b.get_node("art").modulate = Color.WHITE
	var order: Array = []   # 가진 등급이 위로
	for row in comp_ui["rows"]:
		var n := 0
		var tot := 0
		for c in Companions.all:
			if c["rarity"] == row[1]:
				tot += 1
				n += 1 if Companions.owned(game, c["id"]) else 0
		row[0].text = "%s  %d/%d  %s" % [Codex.rarities[row[1]]["name"], n, tot, Codex.rarity_lock(game, row[1])]
		var wid := Companions.wished(game, row[1])
		if wid != "":
			row[0].text += "   찜 %s %d/%d" % [_comp_short(wid), Companions.shards(game, wid), Companions.star_need(game, wid)]
		row[2].visible = not comp_own
		order.append([0 if n > 0 else 1 if Codex.rarity_open(game, row[1]) else 2, row[2]])
	var none: Control = comp_ui["none"]
	none.get_parent().visible = not comp_own and none.get_child_count() > 0
	order.push_front([1, none.get_parent()])
	comp_ui["mine"].visible = comp_own
	order.push_front([0, comp_ui["mine"]])
	var at: int = comp_ui["at"]
	var far: Array = order.filter(func(o): return o[0] == 2)   # 잠긴 등급은 먼저 열리는 것부터
	far.reverse()
	order = order.filter(func(o): return o[0] < 2) + far
	for want in [0, 1, 2]:
		for o in order:
			if o[0] == want:
				if o[1].get_index() != at:
					o[1].get_parent().move_child(o[1], at)
				at += 1
	var ups := Companions.all.map(func(c): return c["id"]).filter(func(x): return Companions.owned(game, x) and Companions.shards(game, x) >= Companions.star_need(game, x))   # 별을 올릴 수 있음
	var osig := str([game.wish_hero, comp_own, ups if comp_own else [], pt, Companions.all.map(func(c): return [Companions.owned(game, c["id"]), Companions.lv(game, c["id"]), Companions.star(game, c["id"])])])   # 같은 등급 안에서 편성·레벨·별 순
	if comp_ui.get("osig", "") != osig:
		comp_ui["osig"] = osig
		var okey := func(id: String) -> Array: return [int(comp_own and pt.has(id)), int(comp_own and ups.has(id)), int(game.wish_hero.has(id) and not Companions.owned(game, id)), 0 if comp_own else Companions.info(id)["rarity"], int(pt.has(id)), Companions.lv(game, id), Companions.star(game, id), int(Companions.owned(game, id)), -Companions.all.find(Companions.info(id))]
		comp_ui["cells"].sort_custom(func(x, y): return okey.call(x[1]) > okey.call(y[1]))
		for cell in comp_ui["cells"]:
			var open: bool = Companions.owned(game, cell[1]) or not Companions.all.any(func(c): return c["rarity"] == Companions.info(cell[1])["rarity"] and Companions.owned(game, c["id"]))
			var to: Node = comp_ui["mine"] if comp_own and Companions.owned(game, cell[1]) else cell[2] if open else comp_ui["none"]   # 하나도 없는 등급은 그 등급 자리에 그대로
			if cell[0].get_parent() != to:
				cell[0].reparent(to, false)
			to.move_child(cell[0], -1)
		none.get_parent().visible = not comp_own and none.get_child_count() > 0
		for q in [none, comp_ui["mine"]] + comp_ui["rows"].map(func(x): return x[2].get_child(1)):
			_fit_flow(q, 0)
	for cell in comp_ui["cells"]:
		var b: Button = cell[0]
		var id: String = cell[1]
		var own := Companions.owned(game, id)
		b.visible = (comp_filter < 0 or Companions.role_name(id) == Companions.ROLES[comp_filter]) and (own or not comp_own)
		var sig := "%s|%d|%d|%d|%s|%s" % [own, Companions.star(game, id), Companions.lv(game, id), Companions.shards(game, id), pt.has(id), Companions.wearing(game, id)] + str(game.wish_hero.has(id))
		if b.get_meta("sig", "") == sig:
			continue
		b.set_meta("sig", sig)
		_tile_look(b, Companions.color(id), own)
		_bust(b, id, own, _comp_short(id) + ("  Lv%d" % Companions.lv(game, id) if Companions.lv(game, id) > 0 else ""))
		if own:
			_stars(b, Companions.star(game, id), Rect2(0, 97, 120, 24))
			_tile_state(b, "편성" if pt.has(id) else "찜" if game.wish_hero.has(id) else "", Companions.shards(game, id) >= Companions.star_need(game, id), float(Companions.shards(game, id)) / maxf(float(Companions.star_need(game, id)), 1.0))
		else:
			_stars(b, 0, Rect2(0, 97, 120, 24))
			var have := Companions.shards(game, id)   # 해방까지 모은 조각
			_tile_state(b, ("찜 " if game.wish_hero.has(id) else "") + ("%d/%d" % [have, Companions.unlock(id)] if have > 0 else ""), false, float(have) / Companions.unlock(id) if have > 0 else -1.0)


func _stat_row(parent: Node) -> Array:   # 능력치 한 줄: 이름은 흐리게, 값은 크게
	var pc := PanelContainer.new()
	var sb := UiTheme.box(Color(0.35, 0.42, 0.78, 0.28), Color(0, 0, 0, 0), 6)
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var h := HBoxContainer.new()
	pc.add_child(h)
	var a := Label.new()
	a.add_theme_color_override("font_color", Color("c9d1f5"))
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(a)
	var res: Array = [a]
	for i in range(2):   # 지금 값, 올린 뒤의 값
		var b := Label.new()
		b.add_theme_font_size_override("font_size", 22 if i == 0 else 20)
		b.add_theme_font_override("font", UiTheme.disp())
		h.add_child(b)
		res.append(b)
	res[2].add_theme_color_override("font_color", Color("7cf08a"))
	return res


func _stat_put(s: Array, t: String) -> void:   # "체력 +39만%  ▶  +40만%" → 이름, 값, 다음 값
	var cut := t.find(" +")
	s[0].text = t.left(cut) if cut > 0 else t
	var v := t.substr(cut + 1).split("  ▶  ") if cut > 0 else PackedStringArray([""])
	s[1].text = v[0]
	s[2].text = "▶ " + v[1] if v.size() > 1 else ""
	s[2].visible = v.size() > 1


func _stat_diff(s: Array, was: String, now: String) -> void:   # 강화한 직후: 전 값 ▶ 새 값
	var cut := now.find(" +")
	if was != now and cut > 0 and was.left(cut) == now.left(cut):
		_stat_put(s, was + "  ▶  " + now.substr(cut + 1))


func _comp_detail(first: String, after := Callable()) -> void:   # after: 닫을 때
	var cur := [first]   # 좌우 화살표로 넘겨 봄
	var dlg := AcceptDialog.new()
	dlg.ok_button_text = "닫기"
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)
	_pop_scene(vb, Vector2(636, 520), func(ci, sz): _comp_draw(ci, sz, cur[0]))
	var top: Control = vb.get_child(0)
	top.mouse_filter = Control.MOUSE_FILTER_PASS   # 안의 화살표가 눌리게
	var info := VBoxContainer.new()
	info.position = Vector2(306, 12)
	info.size = Vector2(318, 496)
	info.add_theme_constant_override("separation", 6)
	top.add_child(info)
	var line := func(fs: int) -> Label:
		var l := Label.new()
		l.custom_minimum_size.x = 318
		l.add_theme_constant_override("outline_size", 5)
		l.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.1))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", fs)
		info.add_child(l)
		return l
	var l_name: Label = line.call(28)
	l_name.add_theme_font_override("font", UiTheme.disp())
	var rr := HBoxContainer.new()
	info.add_child(rr)
	rr.add_theme_constant_override("separation", 8)
	var l_rar := Label.new()   # 등급 딱지
	l_rar.add_theme_font_size_override("font_size", 20)
	l_rar.add_theme_font_override("font", UiTheme.disp())
	l_rar.add_theme_color_override("font_color", Color.WHITE)
	rr.add_child(l_rar)
	var r_ic := _pic(rr, null, 30)
	var l_role := Label.new()
	rr.add_child(l_role)
	var l_star: Label = line.call(20)
	var l_lv: Label = line.call(26)
	l_lv.add_theme_font_override("font", UiTheme.disp())
	var s_p1 := _stat_row(info)
	var s_p2 := _stat_row(info)
	var s_own := _stat_row(info)
	var skc := PanelContainer.new()   # 스킬은 한 칸에
	skc.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 10, 6))
	info.add_child(skc)
	var skv := VBoxContainer.new()
	skv.add_theme_constant_override("separation", 0)
	skc.add_child(skv)
	var l_sn: Label = line.call(20)   # 스킬 이름은 역할 색으로
	var l_sk: Label = line.call(18)
	for l in [l_sn, l_sk]:
		l.custom_minimum_size.x = 290
		l.reparent(skv)
	var foe_x := Label.new()   # 특성이 지금 레이드 보스에 통하면 그 배수
	foe_x.add_theme_font_size_override("font_size", 18)
	foe_x.add_theme_color_override("font_color", UiTheme.GOLD)
	foe_x.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	foe_x.position = Vector2(170, 1)
	foe_x.size.x = 122
	l_sn.add_child(foe_x)
	var bonds := HBoxContainer.new()   # 이 영웅이 들어 있는 인연 (둘이면 나란히)
	bonds.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	info.add_child(bonds)
	var grid := GridContainer.new()   # 강화 네 가지 2열
	grid.columns = 2
	vb.add_child(grid)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)
	var go := _btn(vb, "소환", func():   # 못 얻은 영웅
		dlg.hide()
		_open_summon(Companions.SYS))
	_hl(go, true)
	go.custom_minimum_size.y = 60
	var wb := _btn(top, "찜", func():   # 소환에서 노릴 영웅
		Companions.wish_toggle(game, cur[0])
		dlg.get_meta("upd").call()
		_refresh())
	wb.position = Vector2(8, 8)
	wb.custom_minimum_size = Vector2(64, 44)
	var texts := func(id: String) -> Array: return [Companions.passive_text(game, id), Companions.passive_text(game, id, true) if Companions.second_open(game, id) else "", "보유 효과 +%.1f%%" % (Companions.own_pct(game, id) * 100.0)]
	var was := {}   # 강화하기 전의 값. 손을 떼고 2초 동안 새 값과 나란히
	var acts := {}
	for g in GROW:
		var key: String = g[0]
		var b := _btn(grid, "", func():
			if was.get("id", "") != cur[0]:
				was.merge({"id": cur[0], "t": texts.call(cur[0])}, true)
			was["ms"] = Time.get_ticks_msec()
			get_tree().create_timer(2.0).timeout.connect(func():
				if is_instance_valid(dlg) and not was.is_empty() and Time.get_ticks_msec() - int(was["ms"]) >= 1900:
					was.clear()
					dlg.get_meta("upd").call())
			if Companions.star_up(game, cur[0]) if key == "star" else Companions.up(game, cur[0]):
				_sfx("promote" if key == "star" else "enhance")
				_boost(acts[key], "" if key == "star" else "+1")
				if key == "star":   # 별은 레벨보다 크게: 별 줄까지 빛남
					_boost(l_star, Codex.star_text(Companions.star(game, cur[0])))
					if Companions.MILESTONE.has(Companions.star(game, cur[0])):
						battle_view.flash(Companions.MILESTONE[Companions.star(game, cur[0])])
				top.set_meta("t0", Time.get_ticks_msec())
			dlg.get_meta("upd").call()
			_refresh())
		_tile(b, Vector2(312, 92), 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 18)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		if g[1] != "":
			b.icon = UiTheme.icon("res://assets/%s/%s.png" % ["icons" if key == "lv" else "art", g[1]], 48)
		b.add_theme_color_override("icon_normal_color", Color.WHITE)
		b.add_theme_color_override("icon_disabled_color", Color(0.75, 0.75, 0.8))
		b.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)
		_tile_state(b, "", false, -1.0)
		var gl: Label = enh_btns[0][0].get_node("gain").duplicate()   # 올리면 얼마나 세지는지 (강화 탭과 같은 표시)
		gl.name = "gain"
		gl.anchor_top = 0.0
		gl.vertical_alignment = VERTICAL_ALIGNMENT_TOP if key == "lv" else VERTICAL_ALIGNMENT_BOTTOM   # 레벨은 아랫줄이 길어 위로
		gl.offset_top = 12.0 if key == "lv" else 0.0
		gl.offset_bottom = -18.0
		b.add_child(gl)
		if key == "lv":   # 드는 재료: 그림과 가진 것/드는 것
			var ch := HBoxContainer.new()
			ch.name = "cost"
			ch.position = Vector2(58, 48)
			ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ch.add_theme_constant_override("separation", 5)
			b.add_child(ch)
			for q in range(2):
				_pic(ch, null, 24)
				var cl := Label.new()
				cl.add_theme_font_size_override("font_size", 18)
				cl.add_theme_constant_override("outline_size", 5)
				cl.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.1))
				cl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ch.add_child(cl)
		_hold_repeat(b)   # 꾹 누르면 연속 강화
		acts[key] = b
	acts["form"] = _btn(foot, "", func():
		if not Companions.toggle(game, cur[0]) and Companions.owned(game, cur[0]):
			_comp_swap(cur[0], dlg.get_meta("upd"))
			return
		dlg.get_meta("upd").call()
		_refresh())
	acts["move"] = _btn(foot, "자리", func(): _comp_swap(cur[0], dlg.get_meta("upd")))
	acts["cos"] = _btn(foot, "", func():
		if Companions.has_costume(game, cur[0]):
			Companions.toggle_wear(game, cur[0])
		else:
			_ask_costume(cur[0], dlg.get_meta("upd"))
			return
		dlg.get_meta("upd").call()
		_refresh())
	acts["reset"] = _btn(foot, "초기화", func(): _ask_reset(cur[0], dlg.get_meta("upd")))
	for b in foot.get_children():
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.theme_type_variation = "SubButton"
	for d in [-1, 1]:
		var b := _btn(top, "◀" if d < 0 else "▶", func():   # 그림 양옆
			var own: bool = Companions.owned(game, cur[0])
			var ids: Array = comp_ui["cells"].map(func(x): return x[1]).filter(func(x): return Companions.owned(game, x) == own)   # 목록에 보이는 순서대로
			cur[0] = ids[posmod(ids.find(cur[0]) + d, ids.size())]
			dlg.get_meta("upd").call())
		UiTheme.overlay(b, false)
		b.custom_minimum_size = Vector2(44, 72)
		b.size = Vector2(44, 72)
		b.position = Vector2(8 if d < 0 else 250, 224)
	var upd := func():
		var id: String = cur[0]
		var c := Companions.info(id)
		var col := Companions.color(id)
		var own := Companions.owned(game, id)
		dlg.title = "영웅 정보"
		grid.visible = own
		foot.visible = own
		go.visible = not own
		var lk := Codex.rarity_lock(game, int(c["rarity"]))
		go.text = "소환" if lk == "" else lk
		go.disabled = lk != ""
		_hl(go, lk == "")
		l_name.text = c["name"]
		var lw := l_name.get_theme_font("font").get_string_size(Lang.s(c["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x   # 긴 이름이 두 줄이 되어 아래 인연을 밀지 않게
		l_name.add_theme_font_size_override("font_size", mini(28, int(28.0 * 306.0 / lw)))
		l_name.add_theme_color_override("font_color", col.lightened(0.4))
		r_ic.texture = _role_icon(Companions.ROLES.find(c["role"]), 30)
		l_role.text = c["role"]
		l_rar.text = Companions.rarity_name(id)
		var rsb := UiTheme.box(Color.from_hsv(col.h, col.s, col.v * 0.72), col, 6, 1)
		rsb.content_margin_top = 0
		rsb.content_margin_bottom = 0
		l_rar.add_theme_stylebox_override("normal", rsb)
		l_star.text = _star_str(Companions.star(game, id)) if own else "조각 %d/%d" % [Companions.shards(game, id), Companions.unlock(id)]
		l_star.visible = l_star.text != ""
		l_lv.text = "Lv %d / %d" % [Companions.lv(game, id), Companions.lv_cap(game, id)]
		l_lv.visible = own
		l_star.add_theme_color_override("font_color", Codex.STAR_COLS[Codex.star_parts(Companions.star(game, id))[0]] if own else UiTheme.TEXT_DIM)
		_stat_put(s_p1, Companions.passive_text(game, id))
		var op := Companions.second_open(game, id)
		_stat_put(s_p2, Companions.passive_text(game, id, true) if op else "%s  ★%d 개방" % [Companions.PASSIVE_NAMES[c["passive2_type"]], Companions.SECOND_STAR])
		s_p2[0].add_theme_color_override("font_color", UiTheme.TEXT if op else UiTheme.TEXT_DIM)
		l_sn.text = c["skill"] + (" · " + Companions.trait_name(game, id) if c["trait"] != "" else "")
		foe_x.text = "레이드 x%s" % str(HeroParty.TRAIT_X[Companions.trait_lv(game, id)]) if HeroParty.fits(game, id) and not Unlocks.raid_unlocked(game).is_empty() else ""
		l_sn.add_theme_color_override("font_color", BattleView.ROLE_COLORS[c["role"]].lightened(0.25))
		var scd := Companions.skill_cd(game, id)
		var sdu := Companions.skill_dur(game, id)
		l_sk.text = "%s\n%s%s" % [Companions.skill_text(game, id, false), Companions.trait_text(game, id) + ("\n" if Companions.trait_text(game, id) != "" else ""), "항상 유지" if roundf(scd) <= sdu else "%.0f초마다 %.0f초 동안" % [scd, sdu]]
		_stat_put(s_own, "보유 효과 +%.1f%%" % (Companions.own_pct(game, id) * 100.0))
		if was.get("id", "") == id:
			var nt: Array = texts.call(id)
			for q in range(3):
				_stat_diff([s_p1, s_p2, s_own][q], was["t"][q], nt[q])
		wb.visible = int(c["rarity"]) >= Companions.WISH_MIN and Codex.rarity_open(game, int(c["rarity"]))
		_set_tab_on(wb, game.wish_hero.has(id))
		if bonds.get_meta("id", "") != id:
			bonds.set_meta("id", id)
			for ch in bonds.get_children():
				ch.queue_free()
			var mine := range(Companions.BONDS.size()).filter(func(q): return Companions.BONDS[q][1].has(id))
			var fw := 68.0 if mine.size() < 2 else 48.0
			bonds.add_theme_constant_override("separation", 6)
			for bi in mine:
				var mates: Array = Companions.BONDS[bi][1]
				var bc := VBoxContainer.new()
				bonds.add_child(bc)
				var bl := Label.new()
				bl.text = Companions.BONDS[bi][0]
				bl.add_theme_color_override("font_color", UiTheme.GOLD if Companions.bond_lv(game, bi) > 0 else UiTheme.TEXT_DIM)
				if mine.size() > 1:
					bl.clip_text = true
					bl.add_theme_font_size_override("font_size", 16)
				bc.add_child(bl)
				var br := HBoxContainer.new()
				bc.add_child(br)
				br.add_theme_constant_override("separation", 4 if mine.size() < 2 else 2)
				for m in mates:
					var mb := _btn(br, "", func():
						cur[0] = m
						dlg.get_meta("upd").call())
					mb.custom_minimum_size = Vector2(fw, fw)
					mb.icon = UiTheme.icon(Companions.face(game, m), int(fw) - 12)
					if mine.size() > 1:   # 단추 여백 때문에 넓어지지 않게
						for st in ["normal", "hover", "pressed", "focus"]:
							var ms := UiTheme.box(Color("2f4fae"), Color("5f86ea"), 8, 2)
							ms.set_content_margin_all(4)
							mb.add_theme_stylebox_override(st, ms)
					mb.modulate = Color.WHITE if Companions.owned(game, m) else Color(0.4, 0.4, 0.5)
		if not own:
			return
		for g in GROW:
			var key: String = g[0]
			var b: Button = acts[key]
			var can := false
			match key:
				"lv":
					can = Companions.can_up(game, id)
					var ri := Companions.role_i(id)
					var full := Companions.lv(game, id) >= Companions.lv_cap(game, id)
					b.text = "레벨 %d\n%s" % [Companions.lv(game, id), "돌파하면 +%d" % Companions.LV_STAR if full else " "]
					var ch := b.get_node("cost")
					ch.visible = not full
					for q in [["mat_%d" % Companions.MAT, game.mats[Companions.MAT], Companions.up_cost(game, id)], ["book_%d" % ri, game.books[ri], Companions.book_cost(id, Companions.lv(game, id))]]:
						var at := 0 if q[0].begins_with("mat") else 2
						(ch.get_child(at) as TextureRect).texture = UiTheme.icon("res://assets/icons/%s.png" % q[0], 24)
						var cl: Label = ch.get_child(at + 1)
						cl.text = "%s/%s" % [NumFmt.korean(floorf(q[1])), NumFmt.korean(q[2])]
						cl.add_theme_color_override("font_color", Color.WHITE if q[1] >= q[2] else Color("ff8f8f"))
				"star":
					var have := Companions.shards(game, id)
					var need := Companions.star_need(game, id)
					can = have >= need
					b.text = "돌파   %s\n조각 %s/%s" % [Companions.MILESTONE.get(Companions.star(game, id) + 1, "최대 레벨 +%d" % Companions.LV_STAR if Companions.lv(game, id) >= Companions.lv_cap(game, id) - Companions.LV_STAR else "패시브 강화"), NumFmt.korean(float(have)), NumFmt.korean(float(need))]
					_tile_state(b, "", false, float(have) / maxf(float(need), 1.0))
				_:
					b.visible = Companions.has_gear(id)   # SSR 부터
					if not b.visible:
						continue
					var slot := 0 if key == "w" else 1
					var tier := Companions.gear_tier(game, id, slot)
					var nx := Companions.gear_next(game, id, slot)
					b.icon = UiTheme.icon(Companions.gear_icon(id, slot), 48)
					var nm: String = c["weapon" if slot == 0 else "acc"]
					var up := " · 특성 강화" if slot == 0 and Companions.TRAIT_TIER.has(tier + 1) else ""   # 다음 등급에 열리는 것
					if tier == 0:
						b.text = "%s\n미보유" % nm + up
					else:
						b.text = "%s %d등급\n조각 %d/%d" % [nm, tier, nx[0], nx[1]] + up
					b.add_theme_color_override("font_disabled_color", UiTheme.TEXT if tier > 0 else UiTheme.TEXT_DIM)
					(b.get_node("gain") as Label).text = "+%s%%" % _short_pct((Companions.gear_x(game, id, slot) - 1.0) * 100.0) if tier > 0 else ""
					_tile_state(b, "", false, float(nx[0]) / float(nx[1]))
			b.disabled = not can
			var rest: bool = not Companions.party(game).has(id)   # 쉬는 영웅은 레벨을 올려도 전투력이 그대로 (탑과 레이드에서만 셈)
			_hl(b, can and not (rest and key == "lv"))
			if key in ["w", "a"]:   # 전용 장비는 모으면 저절로 오름
				continue
			var capped: bool = key == "lv" and Companions.lv(game, id) >= Companions.lv_cap(game, id)
			(b.get_node("gain") as Label).text = "" if capped or rest else "+%s%%" % _short_pct(Companions.gain(game, id, key) * 100.0)
		acts["cos"].text = ("평상복" if Companions.wearing(game, id) else c["costume"]) if Companions.has_costume(game, id) else "%s  %s" % [c["costume"], NumFmt.korean(Companions.costume_cost(id))]
		acts["cos"].icon = null if Companions.has_costume(game, id) else UiTheme.icon("res://assets/icons/cur_gem.png", 26)
		_mid_icon(acts["cos"])
		acts["cos"].visible = c["costume"] != ""
		acts["reset"].disabled = Companions.reset_gain(game, id).is_empty()
		var pt := Companions.party(game)
		acts["move"].visible = pt.has(id) and pt.size() > 1
		acts["form"].disabled = pt == [id]
		acts["form"].text = "편성 해제" if pt.has(id) else "편성" if Lang.now == "ko" else "Add"
		var best := 0.0   # 가득 찼으면 가장 나은 자리와 바꿀 때의 변화. 키울수록 가까워지는 것이 보이게
		if not pt.has(id) and pt.size() >= Companions.slots(game):
			best = range(pt.size()).map(func(i): return Companions.swap_gain(game, i, id)).max()
			var moved: float = range(pt.size()).map(func(i): return Companions.moved_gain(game, i, id)).max() if Companions.owned(game, id) else 0.0
			acts["form"].text = "교체  키우면 +%d%%" % roundi(moved * 100.0) if best <= 0.0005 and moved > 0.03 else "보스전 %+.1f%%" % (best * 100.0)
			if best <= 0.0005 and moved <= 0.03 and Companions.owned(game, id):   # 지금은 지는 영웅: 언제부터 쓸 만한지
				var jsig := str([id, Companions.star(game, id), pt.map(func(x): return [x, Companions.lv(game, x), Companions.star(game, x)])])
				if dlg.get_meta("jsig", "") != jsig:
					dlg.set_meta("jsig", jsig)
					dlg.set_meta("join", Companions.join_star(game, id))
				if int(dlg.get_meta("join")) > Companions.star(game, id):
					acts["form"].text = "편성  %s부터" % Codex.star_text(dlg.get_meta("join"))   # 별은 다섯마다 색이 바뀌어 색까지 적음
		_hl(acts["form"], best > 0.0005)
	dlg.set_meta("upd", upd)
	upd.call()
	if after.is_valid():
		dlg.visibility_changed.connect(func(): if not dlg.visible: after.call())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _comp_draw(ci: CanvasItem, sz: Vector2, id: String) -> void:
	_show_draw(ci, sz, load(Companions.illust(game, id)), Companions.color(id), Companions.owned(game, id), 152.0, 306.0)


func _item_draw(ci: CanvasItem, sz: Vector2, id: String, x: float, tx: float) -> void:   # 장비·스킬·펫·유물
	_show_draw(ci, sz, UiTheme.icon(Codex.icon(id), 220), Codex.color(id), Codex.copies(game, id) > 0, x, tx, true)


# 영웅 창의 무대를 함께 씀. 월드 배경, 등급 색 빛살, 숨 쉬는 그림. ci 의 메타 "t0" 부터 0.7초는 강화 빛기둥 ("txt" 가 있으면 떠오름)
# x = 그림 가운데, tx = 글이 시작하는 곳 (0 = 글 없음), item = 떠 있는 물건
func _show_draw(ci: CanvasItem, sz: Vector2, tex: Texture2D, col: Color, own: bool, x: float, tx: float, item := false) -> void:
	var bg := UiTheme.backdrop(game.pool_world())
	ci.set_meta("kept", [bg, tex])
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.42, 0.42, 0.58))
	var t := Time.get_ticks_msec() / 1000.0
	var at := Vector2(x, sz.y * 0.5)
	var rr := 80.0 if item else 112.0   # 발판
	if own:
		UiTheme.rays(ci, at, 330.0, Color(col, 0.55), t)
	var dark := Color(0.04, 0.05, 0.14, 0.86)   # 글 뒤는 어둡게
	if tx > 0.0:
		ci.draw_polygon(PackedVector2Array([Vector2(tx - 76, 0), Vector2(tx + 24, 0), Vector2(tx + 24, sz.y), Vector2(tx - 76, sz.y)]), PackedColorArray([Color(dark, 0.0), dark, dark, Color(dark, 0.0)]))
		ci.draw_rect(Rect2(tx + 24, 0, sz.x - tx - 24.0, sz.y), dark)
	var foot := Vector2(at.x, sz.y - 26.0)
	_disc(ci, foot, Vector2(rr, rr * 0.22), Color(col, 0.28), Color(col.lightened(0.3), 0.9))
	var pw := 1.0 - (Time.get_ticks_msec() - int(ci.get_meta("t0"))) / 700.0 if ci.has_meta("t0") else 0.0
	if pw > 0.0:   # 강화한 순간
		var lit := Color(1.0, 0.92, 0.6, 0.8 * pw)
		for sd: float in [-120.0, 120.0]:
			ci.draw_polygon(PackedVector2Array([Vector2(at.x, 0), Vector2(at.x + sd, 0), Vector2(at.x + sd, foot.y), Vector2(at.x, foot.y)]), PackedColorArray([lit, Color(lit, 0.0), Color(lit, 0.0), lit]))
	var k := minf((200.0 if item else 286.0) / tex.get_width(), (sz.y - (62.0 if item else 40.0)) / tex.get_height())
	var ts := tex.get_size() * Vector2(k, k * (1.0 + 0.008 * sin(t * 2.2)))
	if item:   # 떠서 오르내림
		foot.y -= 16.0 + 5.0 * sin(t * 2.0)
	ci.draw_texture_rect(tex, Rect2(foot + Vector2(-ts.x / 2.0, 8.0 - ts.y), ts), false, Color.WHITE.lerp(Color(1.5, 1.4, 1.1), maxf(pw, 0.0)) if own else Color(0.5, 0.5, 0.62))
	if pw > 0.0:
		for i in range(18):
			var q := clampf((1.0 - pw) * 1.3 - (i % 5) * 0.06, 0.0, 1.0)
			ci.draw_circle(Vector2(at.x + sin(i * 2.4) * 120.0, foot.y - 320.0 * q), 5.0 * (1.0 - q), Color(1.0, 0.93, 0.6, 1.0 - q))
		if ci.has_meta("txt"):
			_pic_text(ci, Vector2(at.x + 40.0, sz.y * 0.4 - 30.0 * (1.0 - pw)), ci.get_meta("txt"), 34, Color(0.55, 1.0, 0.55, minf(pw * 4.0, 1.0)))
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), col, false, 3.0)


func _ask_costume(id: String, done: Callable) -> void:   # 입은 모습과 오르는 수치를 보고 구매
	var c := Companions.info(id)
	var dlg := ConfirmationDialog.new()
	dlg.title = c["costume"]
	dlg.ok_button_text = "구매  %s" % NumFmt.korean(Companions.costume_cost(id))
	dlg.get_ok_button().icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26)
	_mid_icon(dlg.get_ok_button())
	dlg.cancel_button_text = "취소"
	var vb := VBoxContainer.new()
	dlg.add_child(vb)
	var tex: Texture2D = load("res://assets/art/comp_%s_cos.png" % id)
	_pop_scene(vb, Vector2(420, 384), func(ci, sz): _show_draw(ci, sz, tex, Companions.color(id), true, sz.x / 2.0, 0.0))
	var l := Label.new()
	l.text = "%s  ▶  %s" % [Companions.passive_text(game, id), Companions.passive_num(c["passive_type"], Companions.passive(game, id) * Companions.COSTUME_MULT)]
	dlg.get_ok_button().disabled = game.gems < Companions.costume_cost(id)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(l)
	dlg.confirmed.connect(func():
		if Companions.buy_costume(game, id):
			_sfx("enhance")
		done.call()
		_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _ask_reset(id: String, done: Callable) -> void:   # 돌려받을 것을 보고 초기화
	var dlg := ConfirmationDialog.new()
	dlg.title = "%s 초기화" % _comp_short(id)
	dlg.ok_button_text = "초기화  %s" % NumFmt.korean(Companions.RESET_GEMS)
	dlg.get_ok_button().icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26)
	_mid_icon(dlg.get_ok_button())
	dlg.get_ok_button().disabled = game.gems < Companions.RESET_GEMS
	dlg.cancel_button_text = "취소"
	var items := Companions.reset_gain(game, id).map(func(x): return [[x[0]], x[1]])
	var vb := VBoxContainer.new()
	vb.custom_minimum_size.x = 420
	dlg.add_child(vb)
	_gain_cards(vb, items)
	dlg.confirmed.connect(func():
		if Companions.reset(game, id):
			_sfx("enhance")
		done.call()
		_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _comp_swap(id: String, done: Callable) -> void:   # 교체할 영웅 고르기
	var dlg := AcceptDialog.new()
	dlg.title = "%s 자리" % _comp_short(id) if Companions.party(game).has(id) else "%s 편성" % _comp_short(id)
	dlg.ok_button_text = "닫기"
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 8)
	dlg.add_child(sv)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	sv.add_child(row)
	var pt := Companions.party(game)
	var moved: Array = range(pt.size()).map(func(i): return 0.0 if pt.has(id) else Companions.moved_gain(game, i, id))
	var swaps: Array = range(pt.size()).map(func(i): return Companions.swap_gain(game, i, id))
	var rst := CheckButton.new()   # 물러나는 영웅의 재료를 바로 돌려받음 ([초기화]와 같음)
	rst.text = "물러나는 영웅 초기화  %d" % int(Companions.RESET_GEMS)
	rst.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26)
	rst.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rst.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rst.visible = game.gems >= Companions.RESET_GEMS and moved.max() > maxf(swaps.max(), 0.0) + 0.01
	rst.button_pressed = rst.visible and swaps.max() <= 0.0005   # [키우면]을 보고 연 창
	sv.add_child(rst)
	var subs: Array = []
	for i in range(pt.size()):
		var old: String = pt[i]
		var gain: float = swaps[i]
		var b := _btn(row, "", func():
			game.comp_party = Companions.put(Companions.party(game), i, id)
			game._cp = -1.0   # 전투력 다시 계산
			if rst.visible and rst.button_pressed:
				Companions.reset(game, old)
			_sfx("click")
			dlg.hide()
			done.call()
			_refresh())
		var tw := 190 if pt.size() < 4 else 126
		_tile(b, Vector2(tw, 190), 118)
		subs.append(func():
			var x: float = moved[i] if rst.visible and rst.button_pressed else gain
			var xt := "%+.1f%%" % (x * 100.0)
			_bust(b, old, true, "%s  Lv%d" % [_comp_short(old), Companions.lv(game, old)], "변화 없음" if xt in ["+0.0%", "-0.0%"] else xt)   # 바꾸면 얼마나 달라지는지
			b.get_node("art").set_meta("sub", Color("8dff9a") if x > 0.0005 else Color("ff9a8a") if x < -0.0005 else Color.WHITE))
		subs[-1].call()
		(b.get_node("bar") as ProgressBar).visible = false
		_tile_look(b, Companions.color(old), true)
		_tile_state(b, "", false, -1.0)
		_pic(b, _role_icon(Companions.ROLES.find(Companions.role_name(old)), 32), 32).position = Vector2(6, 30)   # 바꾸면 역할 효과가 남는지
		b.disabled = old == id
		var np2 := Companions.put(pt, i, id)
		_tile_state(b, "앞줄" if i < Companions.FRONT else "뒷줄", false, -1.0)
		_stars(b, Companions.star(game, old), Rect2(0, 108, tw, 24))
	rst.toggled.connect(func(_on): for f in subs: f.call())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


var codex_ui := {}   # 시스템 → {"head": Label, "own": CheckButton, "rows": [[등급 Label, 등급 번호]], "cells": [[버튼, id]]}


func _eq_id(si: int, k: int) -> String:   # k번째 칸에 장착된 도감 아이템 (가진 것 중 등급·별이 가장 높은 것)
	return Codex.worn(game, k)


func _eq_ids(si: int) -> Array:   # 장착 중인 것 모두 (유물·펫은 칸이 없음)
	if si == 3:
		return [Codex.pet(game)]
	return range(EQ_SLOTS.size() if si == 0 else 0).map(func(k): return _eq_id(si, k))


func _ghost(b: Button, path: String, h: int) -> void:   # 빈 칸의 어두운 실루엣
	b.icon = UiTheme.icon(path, h)
	b.add_theme_color_override("icon_normal_color", Color(0.1, 0.12, 0.24, 0.85))
	for st in ["hover", "pressed"]:
		b.add_theme_color_override("icon_%s_color" % st, Color(0.16, 0.19, 0.36, 0.9))


func _eq_tile(b: Button, id: String, t: String) -> void:
	var sig := "%s|%s|%d" % [id, t, Codex.lv(game, id) if id != "" else 0]
	if b.get_meta("sig", "") == sig:
		return
	b.set_meta("sig", sig)
	b.text = t
	b.icon = null
	_bust(b, id, true, t.get_slice("\n", 0), t.get_slice("\n", 1) if t.contains("\n") else "")
	_tile_look(b, Codex.color(id) if id != "" else UiTheme.BORDER, id != "")
	for st in ["normal", "hover", "pressed"]:   # 막대를 안 쓰는 칸이라 막대 자리를 비우지 않음
		b.get_theme_stylebox(st).content_margin_bottom = 6
	_tile_state(b, "", false, -1.0)
	_stars(b, Codex.lv(game, id) if id != "" else 0, Rect2(0, 0, 0, 22))
	var sl: Label = b.get_node("stars")   # 칸 폭이 화면에 맞춰 늘어나므로 폭을 칸에 묶음
	sl.anchor_right = 1.0
	sl.offset_left = 0.0
	sl.offset_right = 0.0
	sl.anchor_top = 1.0
	sl.anchor_bottom = 1.0
	sl.offset_bottom = -51.0 if t.contains("\n") else -31.0
	sl.offset_top = sl.offset_bottom - 22.0
	b.add_theme_color_override("font_color", Color.WHITE if id != "" else UiTheme.TEXT_DIM)


var pet_pn: Button

func _pet_banner(v: VBoxContainer) -> void:   # 용사와 함께 다니는 펫 (누르면 상세, 없으면 펫 소환)
	pet_pn = _btn(v, "", func(): _codex_detail(Codex.pet(game)) if Codex.pet(game) != "" else _open_summon(3))
	pet_pn.custom_minimum_size.y = 128
	pet_pn.set_meta("big", 250)
	pet_pn.set_meta("small", 128)
	banner_pics.append(pet_pn)
	pet_pn.clip_contents = true
	var cv := Control.new()
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pet_pn.add_child(cv)
	cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cv.clip_contents = true
	cv.draw.connect(func():
		var id := Codex.pet(game)
		var bg := UiTheme.backdrop(game.pool_world())
		var bh := cv.size.x * bg.get_height() / bg.get_width()
		cv.draw_texture_rect(bg, Rect2(0, (cv.size.y - bh) * 0.8, cv.size.x, bh), false, Color(0.62, 0.62, 0.75))
		var u := cv.size.y / 166.0   # 칸 높이에 맞춰 커짐
		var y := cv.size.y - 16.0 * u
		for px in [0.2, 0.44]:
			_disc(cv, Vector2(cv.size.x * px, y), Vector2(44.0, 11.0) * u, Color(0, 0, 0, 0.35), Color(0, 0, 0, 0.18))
		cv.draw_rect(Rect2(Vector2.ONE, cv.size - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)
		battle_view.draw_hero(cv, Vector2(cv.size.x * 0.2, y), 0.88 * u, game.owned)
		var pt := UiTheme.icon(Codex.icon(id if id != "" else Codex.list(3)[0]["id"]), roundi(116.0 * u))
		cv.draw_texture_rect(pt, Rect2(cv.size.x * 0.44 - 58.0 * u, y - 116.0 * u, 116.0 * u, 116.0 * u), false, Color.WHITE if id != "" else Color(0.1, 0.12, 0.24, 0.85))
		var ft := get_theme_default_font()
		var x := cv.size.x * 0.61
		var lines := [["+", 40, UiTheme.TEXT, 104.0]] if id == "" else [[Codex.rarity_name(id), 26, Codex.color(id).lightened(0.3), 58.0], [str(Codex.item(id)["name"]), 24, UiTheme.TEXT, 92.0], [_star_str(Codex.lv(game, id)), 24, Codex.STAR_COLS[Codex.star_parts(Codex.lv(game, id))[0]], 126.0]]
		for l in lines:
			cv.draw_string_outline(ft, Vector2(x, l[3] * u), Lang.s(l[0]), HORIZONTAL_ALIGNMENT_LEFT, cv.size.x - x - 8.0, l[1], 8, Color(0.03, 0.03, 0.1))
			cv.draw_string(ft, Vector2(x, l[3] * u), Lang.s(l[0]), HORIZONTAL_ALIGNMENT_LEFT, cv.size.x - x - 8.0, l[1], l[2]))
	pet_pn.set_meta("cv", cv)


func _build_codex_grid(v: VBoxContainer, si: int) -> void:
	Codex._ensure()   # 등급 표를 먼저 읽음 (없으면 줄이 0개)
	if si == 3:
		_pet_banner(v)
	if si == 4:   # 크게 볼 때 맨 위: 용사 둘레에 가진 유물 중 가장 좋은 여섯 개
		var rp := Control.new()
		rp.set_meta("big", 270)
		rp.set_meta("small", 0)   # 낮은 화면에서는 목록을 먼저 보여 줌
		banner_pics.append(rp)
		rp.clip_contents = true
		rp.draw.connect(func(): if rp.size.y > 0.0: _relic_draw(rp, rp.size))
		rp.visibility_changed.connect(rp.queue_redraw)
		v.add_child(rp)
	var hb := HBoxContainer.new()
	v.add_child(hb)
	var hl := Label.new()
	hl.add_theme_color_override("font_color", UiTheme.GOLD)
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(hl)
	var gob := _btn(hb, "소환", func(): _open_summon(si))   # 그 종류의 소환으로
	var own_only := CheckButton.new()
	own_only.text = "보유만"
	own_only.toggled.connect(func(_on): _refresh())
	hb.add_child(own_only)
	var upb := _btn(hb, "별 강화", func():   # 강화 가능한 종 수 표시용으로 버튼 보관
		var near: Array = codex_ui[si]["cells"].filter(func(x): return x[0].is_visible_in_tree() and tabs.get_global_rect().encloses(x[0].get_global_rect()))   # 화면에 보이는 칸
		var lvs := func() -> Array: return near.map(func(x): return Codex.lv(game, x[1]))
		var was: Array = lvs.call()
		var un := Codex.upgrade_all(game, si)
		if un > 0:
			_boost_diff(near.map(func(x): return x[0]), was, lvs.call())
			_sfx("enhance")
		_refresh())
	var rows: Array = []
	var cells: Array = []
	var most := 0   # 한 등급에 가장 많은 종 수
	for r in range(Codex.rarities.size()):
		most = maxi(most, Codex.list(si).filter(func(x): return x["rarity"] == r).size())
	var cw := 100.0   # 폭은 아래 _fit_flow 가 줄 폭에 맞춤
	for r in range(Codex.rarities.size() - 1, -1, -1):
		var rl := Label.new()
		rl.add_theme_color_override("font_color", Codex.rarities[r]["color"])
		v.add_child(rl)
		rows.append([rl, r])
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 4)
		flow.add_theme_constant_override("v_separation", 4)
		v.add_child(flow)
		flow.resized.connect(_fit_flow.bind(flow))
		rows[-1].append(flow)
		for it in Codex.list(si):
			if it["rarity"] != r:
				continue
			var id: String = it["id"]
			var b := _btn(flow, "", func(): _codex_detail(id))
			_tile(b, Vector2(cw, 160), 86)
			cells.append([b, id])
	codex_ui[si] = {"head": hl, "own": own_only, "rows": rows, "cells": cells, "up": upb, "go": gob}


func _fit_flow(flow: HFlowContainer, most := 6) -> void:   # most 0: 늘 한 줄에 다섯
	var n := flow.get_child_count()
	n = 5 if most == 0 else ceili(n / 2.0) if n > most else maxi(n, 5)
	var cw := floorf((flow.size.x - 4.0 * (n - 1)) / n)
	for b in flow.get_children():
		b.custom_minimum_size.x = cw
		if b.has_node("stars"):
			b.get_node("stars").size.x = cw - b.get_node("stars").position.x


func _pack(ws: Array) -> void:   # 한 부모 안의 노드들을 주어진 순서로 붙여 놓음
	var at: int = ws.map(func(w): return w.get_index()).min()
	for w in ws:
		if w.get_index() != at:
			w.get_parent().move_child(w, at)
		at += 1


func _refresh_codex(si: int) -> void:
	var ui: Dictionary = codex_ui[si]
	if si == 3:
		var psig := "%s|%d|%d|%s" % [Codex.pet(game), Codex.lv(game, Codex.pet(game)), game.pool_world(), game.owned]
		if pet_pn.get_meta("sig", "") != psig:
			pet_pn.set_meta("sig", psig)
			(pet_pn.get_meta("cv") as Control).queue_redraw()
	var found := Codex.discovered(game, si)
	var ups := 0   # 지금 별 강화 가능한 종 수
	for it in Codex.list(si):
		if Codex.can_up(game, it["id"]):
			ups += 1
	ui["up"].text = "별 강화 %d" % ups if ups > 0 else "별 강화"
	ui["up"].visible = found > 0   # 아직 하나도 없으면 숨김
	_hl(ui["up"], ups > 0)
	ui["up"].disabled = ups == 0
	_hl(ui["go"], found == 0)   # 영웅 화면처럼 하나도 없으면 [소환]을 금색으로
	ui["go"].custom_minimum_size = Vector2(420, 48) if found == 0 else Vector2.ZERO
	# "(무제\n한)" 처럼 끊기던 첫 줄을 한 줄에 맞게 줄임
	# "중복은 조각이 되어 강화 (무제한)" 설명 제거 (카드의 막대와 ▲ 가 보여 줌)
	ui["head"].text = "보유 %d/%d" % [found, Codex.list(si).size()]
	ui["own"].visible = found > 0 and found < Codex.list(si).size()   # 하나도 없으면 누를 때 목록이 텅 비고, 다 있으면 할 일이 없음
	var order: Array = []   # [가진 게 없으면 1, 줄]
	for row in ui["rows"]:
		var r: int = row[1]
		var n := 0
		var tot := 0
		for it in Codex.list(si):
			if it["rarity"] == r:
				tot += 1
				n += 1 if Codex.copies(game, it["id"]) > 0 else 0
		row[0].text = "%s  %d/%d  %s" % [Codex.rarities[r]["name"], n, tot, Codex.rarity_lock(game, r)]
		row[0].visible = not ui["own"].button_pressed or n > 0
		row[2].visible = row[0].visible
		order.append([0 if n > 0 else 1 if Codex.rarity_open(game, r) else 2, row])
	var ws: Array = []   # 상점과 같은 정렬 함수로
	var far: Array = order.filter(func(o): return o[0] == 2)   # 잠긴 등급은 먼저 열리는 것부터
	far.reverse()
	order = order.filter(func(o): return o[0] < 2) + far
	for want in [0, 1, 2]:
		for o in order:
			if o[0] == want:
				ws.append_array([o[1][0], o[1][2]])
	_pack(ws)
	var eqs := _eq_ids(si)
	for c in ui["cells"]:
		var b: Button = c[0]
		var id: String = c[1]
		var own := Codex.copies(game, id) > 0
		b.visible = own or not ui["own"].button_pressed
		var sig := "%s|%d|%d|%s" % [own, Codex.lv(game, id), Codex.shards(game, id), eqs.has(id)]
		if b.get_meta("sig", "") == sig:
			continue
		b.set_meta("sig", sig)
		_tile_look(b, Codex.color(id), own)
		var nm: String = Codex.item(id)["name"]
		if si == 0 or Lang.now != "ko":   # 옮긴 뒤에 나눔 (나눈 글은 옮기지 못함). 펫과 유물은 아랫줄에 효과가 있어 한국어는 한 줄로
			nm = _two_line(Lang.t(nm))
		_bust(b, id, own, nm, Codex.EFFECT_NAMES[Codex.item(id)["effect"]] if si != 0 else "")
		_stars(b, Codex.lv(game, id) if own else 0, Rect2(0, 97 - 20 * (int(si != 0) + nm.count("\n")), b.custom_minimum_size.x, 24))
		if own:
			_tile_state(b, ("동행" if id == eqs[0] and Codex.item(id)["system"] == 3 else "장착 중") if eqs.has(id) else "", Codex.can_up(game, id), float(Codex.shards(game, id)) / maxf(float(Codex.need(game, id)), 1.0))
		else:
			_tile_state(b, "", false, -1.0)


func _top_win() -> Node:   # 지금 맨 위에 열린 창 (없으면 이 화면). 창 위에 창을 열 때 부모로 씀
	var r: Node = self
	for w in find_children("*", "AcceptDialog", true, false):
		if w.visible and not w.is_queued_for_deletion():
			r = w
	return r


func _codex_detail(id: String) -> void:
	var it := Codex.item(id)
	var dlg := AcceptDialog.new()
	dlg.title = it["name"]
	dlg.ok_button_text = "닫기"
	# 글 뭉치 한 덩어리를 등급 색 그림 틀 + 별 + 효과 + 조각 막대로
	var hold := VBoxContainer.new()   # 영웅 창과 같은 무대
	dlg.add_child(hold)
	_pop_scene(hold, Vector2(600, 270), func(ci, sz): _item_draw(ci, sz, id, 136.0, 270.0))
	var stage: Control = hold.get_child(0)
	stage.mouse_filter = Control.MOUSE_FILTER_PASS
	var vb := VBoxContainer.new()
	vb.position = Vector2(270, 8)
	vb.size = Vector2(318, 254)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	stage.add_child(vb)
	var ls: Array = []   # 등급 · 별 · 효과
	var rr := HBoxContainer.new()
	rr.add_theme_constant_override("separation", 10)
	vb.add_child(rr)
	var l_rar := Label.new()   # 등급 딱지 (영웅 창과 같게)
	l_rar.text = Codex.rarity_name(id)
	l_rar.add_theme_font_size_override("font_size", 20)
	l_rar.add_theme_font_override("font", UiTheme.disp())
	var rcol := Codex.color(id)
	var rsb := UiTheme.box(Color.from_hsv(rcol.h, rcol.s, rcol.v * 0.72), rcol, 6, 1)
	rsb.content_margin_top = 0
	rsb.content_margin_bottom = 0
	l_rar.add_theme_stylebox_override("normal", rsb)
	rr.add_child(l_rar)
	for z in [18, 24]:
		var l := Label.new()
		l.add_theme_font_size_override("font_size", z)
		(rr if z == 18 else vb).add_child(l)
		ls.append(l)
	ls[0].text = ("동행 중" if it["system"] == 3 and Codex.pet(game) == id else "장착 중" if _eq_ids(it["system"]).has(id) or (it["system"] == 3 and Codex.pet(game) == id) else "" if Codex.copies(game, id) > 0 else "미보유")
	var s_eq := _stat_row(vb)
	s_eq[0].get_parent().get_parent().visible = it["system"] == 0
	var s_eff := _stat_row(vb)
	ls[0].add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	var bar := _pbar()
	bar.custom_minimum_size.y = 28
	bar.show_percentage = false
	bar.max_value = 1.0
	vb.add_child(bar)
	var bl := Label.new()
	bl.set_anchors_preset(Control.PRESET_FULL_RECT)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bl.add_theme_font_size_override("font_size", 18)
	bl.add_theme_constant_override("outline_size", 6)
	bl.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.1))
	bar.add_child(bl)
	var upm := dlg.add_button("별 강화", false, "max")
	var cgo := dlg.add_button("소환", false, "go")   # 영웅 창과 같은 말
	var clk := Codex.rarity_lock(game, int(it["rarity"])) if Codex.copies(game, id) <= 0 else ""
	if clk != "":
		cgo.text = clk
		cgo.disabled = true
	if Codex.copies(game, id) > 0 and it["system"] == 3 and Codex.pet(game) != id:
		dlg.add_button("동행", false, "pet").set_meta("plain", true)
	var upd := func():
		var own := Codex.copies(game, id) > 0
		var sl := Codex.lv(game, id)
		ls[1].text = _star_str(sl)
		ls[1].visible = sl > 0
		ls[1].add_theme_color_override("font_color", Codex.STAR_COLS[Codex.star_parts(sl)[0]])
		var eft := "%s %s" % [Codex.EFFECT_NAMES[it["effect"]], Codex.eff_text(game, id)]
		if own:   # 다음 강화 효과
			eft += "  ▶  %s" % Codex.eff_text(game, id, sl + 1)
		if it["system"] == 0:   # 보유 효과와 장착 효과를 나란히
			eft = "보유 " + eft
			var eqt := "장착 공격력 +%.1f%%" % (Codex.equip_value(game, id) * 100.0)
			if own:
				eqt += "  ▶  +%.1f%%" % (Codex.equip_value(game, id, sl + 1) * 100.0)
			_stat_put(s_eq, eqt)
		_stat_put(s_eff, eft)
		bar.visible = own
		bar.value = float(Codex.shards(game, id)) / maxf(float(Codex.need(game, id)), 1.0)
		bl.text = "%s / %s" % [NumFmt.korean(float(Codex.shards(game, id))), NumFmt.korean(float(Codex.need(game, id)))]
		upm.disabled = not Codex.can_up(game, id)
		upm.visible = own
		var upg := Codex.up_gain(game, id) * 100.0 if own and not upm.disabled else 0.0
		upm.text = "별 강화  +%.1f%%" % upg if upg >= 0.05 else "별 강화"
		cgo.visible = not own
		_hl(upm, own and not upm.disabled)
		_hl(cgo, not own)
	dlg.custom_action.connect(func(a):
		if a == "go":
			dlg.hide()
			_open_summon(it["system"])
			return
		if a == "pet":
			game.pet_pick = id
			_sfx("click")
			dlg.hide()
			_refresh()
			return
		var n := 0
		while Codex.upgrade(game, id):
			n += 1
		if n > 0:
			_sfx("enhance")
			battle_view.power_up()
			stage.set_meta("txt", "+%d" % n)
			stage.set_meta("t0", Time.get_ticks_msec())
		upd.call()
		_refresh())
	upd.call()
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	var own0 := Codex.copies(game, id) > 0
	var sibs: Array = codex_ui[it["system"]]["cells"].map(func(x): return x[1]).filter(func(q): return (Codex.copies(game, q) > 0) == own0)   # 목록에 보이는 순서대로
	for d in [-1, 1]:
		var nb := _btn(stage, "◀" if d < 0 else "▶", func():
			dlg.hide()
			_codex_detail(sibs[posmod(sibs.find(id) + d, sibs.size())]))
		UiTheme.overlay(nb, false)   # 영웅 창처럼 그림 양옆
		nb.custom_minimum_size = Vector2(44, 72)
		nb.size = Vector2(44, 72)
		nb.position = Vector2(8 if d < 0 else 212, 99)
		nb.visible = sibs.size() > 1
	_top_win().add_child(dlg)
	dlg.popup_centered()


# 종류 선택권(먼저)·랜덤권 사용 — 선택권은 5종 그림 중 고름, 랜덤권은 바로 받음
func _use_item_ticket(si: int) -> void:
	var idx := -1
	for i in range(game.item_tickets.size()):
		if int(game.item_tickets[i][0]) == si and (idx < 0 or (game.item_tickets[i][2] and not game.item_tickets[idx][2])):
			idx = i
	if idx < 0:
		return
	var t: Array = game.item_tickets[idx]
	var k := int(t[1])
	if not t[2]:
		var got := []   # 이 시스템 랜덤권을 모두 한 번에 사용
		for i in range(game.item_tickets.size() - 1, -1, -1):
			var ti: Array = game.item_tickets[i]
			if int(ti[0]) == si and not ti[2]:
				got.append(Items.name_of(si, int(ti[1]), Items.use_ticket(game, i)))
		battle_view.flash("랜덤권 %d장: %s" % [got.size(), ", ".join(got.slice(0, 3)) + (" 외" if got.size() > 3 else "")])
		_refresh()
		return
	var dlg := AcceptDialog.new()
	dlg.title = "종류 선택권 [%s] %s" % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[si]]
	dlg.ok_button_text = "나중에"
	var row := HBoxContainer.new()
	dlg.add_child(row)
	for v in range(Items.VARIANTS):
		var vv := v
		var b := _btn(row, "%s\n보유 %d" % [Items.name_of(si, k, v), Items.count(game, si, k, v)], func():
			Items.use_ticket(game, idx, vv)
			battle_view.flash("선택권: %s!" % Items.name_of(si, k, vv))
			dlg.hide()
			_refresh())
		b.icon = UiTheme.icon(Items.icon(si, k, v))
		b.expand_icon = false
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(120, 90)
		b.add_theme_font_size_override("font_size", 18)
		if Items.count(game, si, k, v) == 0:   # 미보유 종류 — 도감이 늘어나는 선택
			b.text = "%s\nNEW · 도감+" % Items.name_of(si, k, v)
			b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _mid_icon(b: Button) -> void:   # "[그림] 동작  값" → "동작 [그림] 값" (그림이 값과 떨어져 있던 단추들). 글과 그림을 정한 뒤에 부름
	var cut := b.text.rfind("  ")
	if b.icon == null or cut < 0:
		return
	var ic := b.icon
	var head := b.text.left(cut).strip_edges()
	var fnt := b.get_theme_font("font")
	var fs := b.get_theme_font_size("font_size")
	var gap := "   "
	while fnt.get_string_size(Lang.s(gap), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x < ic.get_width() + 10.0:
		gap += " "
	b.icon = null
	b.text = head + gap + b.text.substr(cut).strip_edges()
	if not b.has_meta("mid"):
		b.draw.connect(func():
			var m: Array = b.get_meta("mid")
			if not b.text.begins_with(m[1]):   # 값이 없는 글로 바뀜 ("내일 다시" 등)
				return
			var bf := b.get_theme_font("font")
			var bs := b.get_theme_font_size("font_size")
			var x := (b.size.x - bf.get_string_size(Lang.s(b.text), HORIZONTAL_ALIGNMENT_LEFT, -1, bs).x) / 2.0 + bf.get_string_size(Lang.s(m[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, bs).x
			b.draw_texture(m[0], Vector2(x - m[0].get_width() - 3.0, (b.size.y - m[0].get_height()) / 2.0), Color(1, 1, 1, 0.45 if b.disabled else 1.0)))
	b.set_meta("mid", [ic, head + gap])


func _set_icon(b: Button, path: String) -> void:   # 같은 그림이면 다시 불러오지 않음
	if b.get_meta("ip", "") != path:
		b.icon = UiTheme.icon(path)
		b.set_meta("ip", path)


func _item_detail(si: int, k: int, iv: int) -> void:   # 아이템 상세 — 보유·효과·강화·편성
	var dlg := AcceptDialog.new()
	dlg.title = "%s %s" % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[si]]
	dlg.ok_button_text = "닫기"
	var hb := HBoxContainer.new()
	dlg.add_child(hb)
	var ic := TextureRect.new()
	ic.texture = UiTheme.icon(Items.icon(si, k if Items.count(game, si, k, iv) > 0 else 0, iv))
	ic.texture_filter = UiTheme.FILTER
	ic.custom_minimum_size = Vector2(72, 72)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.modulate = Color.WHITE if Items.count(game, si, k, iv) > 0 else Color(0, 0, 0, 0.85)
	hb.add_child(ic)
	var l := Label.new()
	hb.add_child(l)
	var up := dlg.add_button("강화", false, "up")
	var fm := dlg.add_button("편성", false, "form")
	var upd := func():
		var n := Items.count(game, si, k, iv)
		var lv := Items.lv(game, si, k, iv)
		var en: String = Items.EFFECT_NAMES[Items.EFFECT[si][iv]]
		if n == 0:
			l.text = "???\n[%s] %s" % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[si]]
			pass   # 획득처 안내
		else:
			l.text = "%s\n보유 %s장 · Lv %d/%d\n효과: 편성 시 %s +%.1f%%%s\n강화 비용: %s 조각 %s (보유 %s)" % [Items.name_of(si, k, iv), NumFmt.count(n), lv, Items.MAX_LV, en, Items.value(game, si, k, iv) * 100.0, "" if lv >= Items.MAX_LV else "  → 다음 +%.1f%%" % (0.01 * (k + 1) * (1.0 + Items.LV_STEP * (lv + 1)) * 100.0), PlayerGame.SYSTEM_NAMES[si], NumFmt.korean(Items.cost(game, si, k, iv)), NumFmt.korean(float(game.frag[si]))]
		up.disabled = not Items.can_up(game, si, k, iv)
		var on := Items.team(game, si).has(Items.key(k, iv))
		var full: bool = not on and Items.team(game, si).size() >= Items.SLOTS[si]   # 꽉 찼으면 가장 약한 것과 교체
		var wk := Items.weakest(game, si)
		var wkv: PackedStringArray = wk.split("_") if full and wk != "" else PackedStringArray()
		fm.text = "편성 해제" if on else ("교체 (↔ %s)%s" % [Items.name_of(si, int(wkv[0]), int(wkv[1])), " ▲" if Items.is_upgrade(game, si, k, iv) else " ▼"] if wkv.size() == 2 else "편성 (%d/%d칸)" % [Items.team(game, si).size(), Items.SLOTS[si]])
		fm.disabled = n == 0 or (full and wkv.size() != 2)
	dlg.custom_action.connect(func(a):
		if a == "up" and Items.upgrade(game, si, k, iv):
			_sfx("enhance")
			battle_view.flash("%s Lv %d!" % [Items.name_of(si, k, iv), Items.lv(game, si, k, iv)])   # 강화 성공 연출
		elif a == "form":
			if not Items.toggle(game, si, k, iv):
				Items.replace_weakest(game, si, k, iv)
		upd.call()
		_refresh())
	upd.call()
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


# ── 소환 탭 ──
var wish_btns := {}
var pick_btns := {}   # [찜]
var sumlv_btns := {}
var sumlv_ex := {}   # 소환 레벨 아래 추가 소환 글
var pull_btns: Array = []   # [버튼, 횟수]
# 광고 칸 [이름, 그림]
const AD_LOOK := {"gold": ["골드 x2 · 2시간", "cur_gold"], "atk": ["공격 x1.5 · 2시간", "stat_0"], "gem_box": ["다이아 250", "cur_gem"], "summon": ["30회 소환", "tab_소환"], "shop": ["다이아 50", "cur_gem"], "box": ["다이아 50", "cur_gem"], "attend": ["출석 보상 2배", "tab_일일"], "dungeon": ["던전 1회 더", "tab_던전"], "tower": ["탑 1회 더", "ct_tower"], "exp": ["원정 즉시 완료", "ct_expe"]}


var summon_faces := {}   # 종류마다 대표 그림 띠
var tk_lbls := {}   # 종류마다 가진 티켓
var summon_bars := {}   # [소환 레벨 막대, 글, 확정 막대, 글, 레벨 글, 확정 글, 빨간 점]
var summon_tabs: Array = []   # 위쪽 종류 버튼 (SUMMON_ORDER 순)
const SUMMON_ORDER := [2, 0, 3, 4]   # 핵심 뽑기인 영웅 먼저


func _open_summon(s: int) -> void:   # 그 종류가 골라진 소환 화면
	_open_page("소환")
	summon_tabs[SUMMON_ORDER.find(s)].pressed.emit()


func _bar(parent: Node) -> Array:   # 가운데 글이 있는 막대 [막대, 글]
	var bar := _pbar()
	bar.custom_minimum_size.y = 30
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.max_value = 1.0
	parent.add_child(bar)
	var l := Label.new()
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 6)
	bar.add_child(l)
	return [bar, l]


func _spare_h() -> float:   # 720x1280 보다 긴 휴대폰(20:9 는 320)에서 남는 높이. 그림을 이만큼 키움
	return clampf(safe_root.size.y - 1256.0, 0.0, 400.0)


func _refresh_summon_faces(s: int) -> void:
	var top := Codex.rarity_of_grade(game.pool_top())
	var box: HBoxContainer = summon_faces[s]
	var bh: float = box.get_meta("bh", 352.0 + _spare_h() * 0.8)
	if box.is_visible_in_tree():
		_fit_summon()
	var is_c := s == Companions.SYS
	var want: Array = range(top, Companions.WISH_MIN - 1, -1).map(func(r): return Companions.wished(game, r, s)).filter(func(x): return x != "") if Companions.WISH_SYS.has(s) else []
	var sig := str([top, want, Companions.shards(game, want[0]) if is_c and not want.is_empty() else 0])
	if box.get_meta("top", "") == sig and box.get_child_count() > 0 and (box.get_child(0) as Control).custom_minimum_size.y == bh:
		return
	box.set_meta("top", sig)
	box.set_meta("bh", bh)
	for ch in box.get_children():
		box.remove_child(ch)   # 남는 높이를 잴 때 옛 그림이 섞이지 않게 바로 뺌
		ch.queue_free()
	var picks: Array = (Companions.all if is_c else Codex.list(s)).filter(func(x): return x["rarity"] <= top and x["id"] != Companions.HERO)   # 처음부터 가진 용사는 뺌
	picks.sort_custom(func(a, b): return [b["rarity"], a["id"]] < [a["rarity"], b["id"]])
	for q in picks.filter(func(x): return want.slice(0, 1).has(x["id"])):   # 찜한 가장 높은 등급을 가운데로
		picks.erase(q)
		picks.push_front(q)
	_summon_banner(box, s, picks.slice(0, 5))


var _fitting := false


func _fit_summon() -> void:   # 소환 화면에 남는 높이만큼 그림을 키움 (광고 단추·확정 줄·화면 비율에 따라 다름)
	if _fitting:
		return
	_fitting = true
	await get_tree().process_frame   # 화면 크기가 정해진 뒤에 한 번만 잼
	_fitting = false
	var pg: Control = tabs.get_node("소환")   # 스크롤 상자
	for s in summon_faces:
		var box: HBoxContainer = summon_faces[s]
		if not box.is_visible_in_tree() or box.get_child_count() == 0:
			continue
		var bh: float = box.get_meta("bh")
		var to := clampf(bh + pg.size.y - pg.get_child(0).get_combined_minimum_size().y - 8.0, 300.0, 1000.0)
		if absf(to - bh) >= 6.0:
			box.set_meta("bh", to)
			_refresh_summon_faces(s)


func _next_goal(gm) -> Array:   # 여러 목표를 6초씩 돌아가며
	var gs := Tutorial.next_goals(gm)
	return [] if gs.is_empty() else gs[Time.get_ticks_msec() / 6000 % gs.size()]


func _summon_banner(box: Node, s: int, picks: Array) -> void:   # 작은 칸 다섯 → 월드 배경 위의 큰 그림 (누르면 상세)
	var is_c := s == Companions.SYS
	var pn := Panel.new()
	pn.add_theme_stylebox_override("panel", UiTheme.box(Color("141a3c"), UiTheme.GOLD, 10, 2))
	var bh: float = box.get_meta("bh", (140.0 if box.get_meta("low", false) else 344.0) + _spare_h() * 0.7)
	var low: bool = bh < 200.0   # 낮은 그림 줄: 이름 없이 그림만
	pn.custom_minimum_size = Vector2(0, bh)
	pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pn.clip_contents = true
	box.add_child(pn)
	var bg := TextureRect.new()
	bg.texture = UiTheme.backdrop(game.pool_world())
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.62, 0.62, 0.75)
	var grad := Gradient.new()   # 아래쪽을 어둡게 (이름이 읽히게)
	grad.colors = PackedColorArray([Color(0.04, 0.05, 0.16, 0.0), Color(0.04, 0.05, 0.16, 0.92)])
	grad.offsets = PackedFloat32Array([0.45, 0.9])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_to = Vector2(0, 1)
	var shade := TextureRect.new()
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	for t in [bg, shade]:
		pn.add_child(t)
		t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top: bool = box.has_meta("top") and not low   # 소환 화면: 가운데 한 명이 주인공
	if top:
		var lit: Color = Codex.rarities[picks[0]["rarity"]]["color"]
		var fxl := Control.new()
		fxl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pn.add_child(fxl)
		fxl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fxl.draw.connect(func():
			UiTheme.rays(fxl, Vector2(fxl.size.x / 2.0, fxl.size.y * 0.46), fxl.size.y * 0.55, Color(lit, 0.5), Time.get_ticks_msec() / 1000.0))
		var ftm := Timer.new()
		ftm.wait_time = 0.05
		ftm.autostart = true
		ftm.timeout.connect(func(): if fxl.is_visible_in_tree(): fxl.queue_redraw())
		fxl.add_child(ftm)
	var pt := Label.new()   # 짧은 천장까지 남은 횟수
	pt.add_to_group("pity")
	pt.text = _pity_text(s, "\n")
	pt.set_meta("s", s)
	pt.z_index = 2
	pt.position = Vector2(0, 8)
	pt.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	pt.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pt.add_theme_font_size_override("font_size", 18)
	pt.add_theme_color_override("font_color", UiTheme.GOLD)
	var psb := UiTheme.box(Color(0.03, 0.04, 0.12, 0.72), Color.TRANSPARENT, 8)   # 그림 위에서도 읽히게
	psb.set_content_margin_all(6)
	pt.add_theme_stylebox_override("normal", psb)
	pt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pn.add_child(pt)
	pt.visible = box.has_meta("top")   # 확정까지 남은 횟수는 소환 화면에서만
	for k in range(picks.size() - 1, -1, -1):   # 가장 좋은 것이 가운데 맨 앞
		var x: Dictionary = picks[k]
		var id: String = x["id"]
		var at: int = [2, 1, 3, 0, 4][k]
		var h: float = (318.0 if k == 0 else 270.0) if is_c else (190.0 if k == 0 else 145.0)   # 낮아진 배너에 맞춤
		h *= minf(bh / 344.0, 1.15 if is_c and not top else 1.5 if is_c else 1.4)   # 다섯이 나란히 설 때는 폭에 맞춰 겹치지 않게
		if low:
			h = minf(bh - 8.0, 130.0) * (1.0 if k == 0 else 0.87)
		elif top:
			h = minf(h * (1.32 if k == 0 else 0.92), bh - 50.0)
		var col: Color = Codex.rarities[x["rarity"]]["color"]
		var glow := TextureRect.new()
		var gg := Gradient.new()
		gg.colors = PackedColorArray([Color(col, 0.6), Color(col, 0.0)])
		var gr := GradientTexture2D.new()
		gr.gradient = gg
		gr.fill = GradientTexture2D.FILL_RADIAL
		gr.fill_from = Vector2(0.5, 0.5)
		gr.fill_to = Vector2(1.0, 0.5)
		glow.texture = gr
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tb := TextureButton.new()
		tb.texture_normal = _comp_face(game, id) if is_c and low else UiTheme.icon(Companions.illust(game, id) if is_c else Codex.icon(id), int(h))
		tb.ignore_texture_size = true
		tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tb.pressed.connect(func(): _comp_detail(id) if is_c else _codex_detail(id))
		var nm := Label.new()
		var part := is_c and top and k == 0 and not Companions.owned(game, id)   # 기다리는 영웅: 모은 조각
		nm.text = _comp_short(id) + ("  %d/%d" % [Companions.shards(game, id), Companions.star_need(game, id)] if part else "") if is_c else x["name"] if k == 0 else _two_line(x["name"])   # 리본에는 한 줄로
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.add_theme_font_size_override("font_size", 26 if top else 18)
		nm.add_theme_constant_override("outline_size", 8 if top else 6)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nm.visible = not top or k == 0
		if top:
			nm.add_theme_font_override("font", UiTheme.disp())
			var rib := Control.new()   # 결과 화면 제목과 같은 리본
			rib.show_behind_parent = true
			rib.mouse_filter = Control.MOUSE_FILTER_IGNORE
			nm.add_child(rib)
			rib.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			rib.draw.connect(func(): UiTheme.ribbon(rib, rib.size / 2.0, rib.size.x, 42.0, Color.from_hsv(col.h, minf(col.s, 0.75), 0.62)))
		if top and k > 0:
			tb.modulate = Color(0.62, 0.62, 0.74)
		var bottom := (334.0 if k == 0 else 322.0) if is_c else (272.0 if k == 0 else 249.0)
		if low:
			bottom = 344.0 - (bh - h) / 2.0
			nm.visible = false
		for q in [[glow, bottom - h * 0.5 - 130.0, bottom - h * 0.5 + 130.0, 50.0], [tb, bottom - h, bottom, 150.0 if top and k == 0 else 40.0], [nm, 310.0 if is_c else 288.0, 336.0, 55.0 if part else 0.0]]:   # [그림, 위, 아래, 옆으로 넘치는 폭]
			pn.add_child(q[0])
			q[0].anchor_left = 0.03 + at * 0.188
			q[0].anchor_right = 0.03 + (at + 1) * 0.188
			q[0].offset_left = -q[3]
			q[0].offset_right = q[3]
			q[0].offset_top = q[1] + bh - 344.0
			q[0].offset_bottom = q[2] + bh - 344.0
			if top and k > 0:   # 뒤의 넷은 바깥으로 벌리고 안쪽 둘은 한 걸음 뒤로
				q[0].offset_left += [0.0, -26.0, 0.0, 26.0, 0.0][at]
				q[0].offset_right += [0.0, -26.0, 0.0, 26.0, 0.0][at]
				q[0].offset_top -= 40.0 if at == 1 or at == 3 else 0.0
				q[0].offset_bottom -= 40.0 if at == 1 or at == 3 else 0.0
			elif top and q[0] == nm:
				nm.offset_top -= 26.0
				nm.offset_bottom -= 14.0
				nm.offset_left = -60.0 if is_c else -84.0
				nm.offset_right = -nm.offset_left
		if at == 0 or at == 4:
			# ponytail: 액자 폭 640 고정 (화면 폭 720 고정이라), 폭이 바뀌면 resized 때 다시 계산
			var over := maxf(0.0, h * tb.texture_normal.get_width() / tb.texture_normal.get_height() / 2.0 + 6.0 - 640.0 * 0.124)
			tb.offset_left += over if at == 0 else -over
			tb.offset_right += over if at == 0 else -over
	if low:
		shade.visible = false
	if is_c:   # 전신 그림은 발치까지 어둡게 해야 이름이 읽힘
		grad.offsets = PackedFloat32Array([0.62, 0.9])
		pn.move_child(shade, -1)
	for l in pn.get_children().filter(func(n): return n is Label):   # 이름은 그림에 가리지 않게 맨 위
		pn.move_child(l, -1)
	var rk := Label.new()
	rk.text = Codex.rarities[picks[0]["rarity"]]["name"]
	rk.position = Vector2(14, 4)
	rk.add_theme_font_size_override("font_size", 20 if low else 30)
	rk.add_theme_color_override("font_color", Codex.rarities[picks[0]["rarity"]]["color"].lightened(0.35))
	rk.add_theme_constant_override("outline_size", 10)
	pn.add_child(rk)


func _face_tile(box: Node, s: int, x: Dictionary) -> void:   # 등급 색 그림 칸 하나 (누르면 상세)
	var is_c := s == Companions.SYS
	var id: String = x["id"]
	var b := _btn(box, _comp_short(id) if is_c else _two_line(x["name"]), func(): _comp_detail(id) if is_c else _codex_detail(id))
	b.icon = _comp_face(game, id) if is_c else UiTheme.icon(Codex.icon(id), 84)
	_tile(b, Vector2(124, 150), 92 if is_c else 78)
	_tile_look(b, Codex.rarities[x["rarity"]]["color"], true)
	b.add_theme_color_override("icon_normal_color", Color.WHITE)
	_tile_state(b, "", false, -1.0)
	_rar_mark(b, int(x["rarity"]))
	if is_c:
		_pic(b, _role_icon(Companions.ROLES.find(x["role"]), 26), 26).position = Vector2(5, 32)


func _build_summon() -> void:
	var v := VBoxContainer.new()
	v.name = "소환"
	tabs.add_child(v)
	next_world_label = Label.new()   # 다음 월드 예고 (성공 방치형 공통 — 자물쇠 + 조건 + 열리는 것)
	next_world_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	next_world_label.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	var nwc := _card(v)   # 같은 카드에 몬스터 그림 줄도 넣으려고 변수로
	var nwr := HBoxContainer.new()   # 글과 몬스터 그림을 한 줄로
	nwc.add_child(nwr)
	next_world_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nwr.add_child(next_world_label)
	next_world_mons = HBoxContainer.new()
	next_world_mons.add_theme_constant_override("separation", 6)
	nwr.add_child(next_world_mons)
	var cards := VBoxContainer.new()   # G-7 — 장르 공통 소환 화면: 시스템마다 가로로 꽉 찬 배너 한 줄 (왼쪽 정보, 오른쪽 소환 버튼)
	cards.add_theme_constant_override("separation", 6)
	v.add_child(cards)
	Codex._ensure()
	Companions._ensure()
	var seg := _segments(cards, SUMMON_ORDER.map(func(k): return PlayerGame.SYSTEM_NAMES[k]))
	summon_tabs = seg[0]
	for s: int in PlayerGame.SYS:
		var tb: Button = summon_tabs[SUMMON_ORDER.find(s)]
		tb.icon = UiTheme.icon("res://assets/icons/sys_%d.png" % s, 28)
		tb.pressed.connect(func(): ad_system = s)
		tb.custom_minimum_size.y = 52
		var dot := Panel.new()
		dot.add_theme_stylebox_override("panel", UiTheme.dot_box())
		dot.size = Vector2(14, 14)
		dot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		dot.position = Vector2(-18, 4)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tb.add_child(dot)
		var cv := _card(seg[1][SUMMON_ORDER.find(s)])
		cv.add_theme_constant_override("separation", 10)
		var fb := HBoxContainer.new()
		fb.alignment = BoxContainer.ALIGNMENT_CENTER
		fb.add_theme_constant_override("separation", 6)
		cv.add_child(fb)
		summon_faces[s] = fb
		fb.visibility_changed.connect(func(): if fb.is_visible_in_tree(): _fit_summon())
		var l := Label.new()
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(l)
		summon_rows[s] = l
		l.visible = false
		var parts: Array = []
		for k in range(2):   # 소환 레벨 줄, 확정 줄
			var hb := HBoxContainer.new()
			hb.add_theme_constant_override("separation", 10)
			cv.add_child(hb)
			var t := Label.new()
			t.custom_minimum_size.x = 116
			t.add_theme_color_override("font_color", UiTheme.GOLD)
			var tv := VBoxContainer.new()
			tv.alignment = BoxContainer.ALIGNMENT_CENTER
			tv.add_theme_constant_override("separation", -4)
			hb.add_child(tv)
			tv.add_child(t)
			if k == 0:
				var ex := Label.new()
				ex.add_theme_font_size_override("font_size", 18)
				ex.add_theme_color_override("font_color", Color("7dff8a"))
				tv.add_child(ex)
				sumlv_ex[s] = ex
			parts.append_array(_bar(hb) + [t])
			if k == 0:   # 다음 다이아 보상이 몇 레벨인지 막대 오른쪽 끝에
				var nr := HBoxContainer.new()
				nr.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 6)
				nr.grow_horizontal = Control.GROW_DIRECTION_BEGIN
				nr.grow_vertical = Control.GROW_DIRECTION_BOTH
				nr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				nr.add_theme_constant_override("separation", 2)
				hb.add_child(nr)
				nr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				for q in range(3):   # Lv 5, 다이아, 500
					var nx: Control = TextureRect.new() if q == 1 else Label.new()
					if q == 1:
						nx.texture = UiTheme.icon("res://assets/icons/cur_gem.png", 18)
						nx.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
					else:
						nx.add_theme_font_size_override("font_size", 18)
						nx.add_theme_constant_override("outline_size", 5)
					nx.mouse_filter = Control.MOUSE_FILTER_IGNORE
					nr.add_child(nx)
				parts[0].set_meta("next", nr)
			var b := _btn(hb, "레벨 업" if k == 0 else "등급 변경", (func():
				var n0: int = game.item_tickets.size()
				var lv0: int = int(game.sumlv[s])
				if game.sumlv_up(s):
					_sfx("enhance")
					_boost(sumlv_btns[s].get_parent(), "+1")
				if int(game.sumlv[s]) > lv0 and int(game.sumlv[s]) % Items.TICKET_EVERY == 0 and not Items.SYS.has(s):
					_gain_popup("소환 Lv%d" % int(game.sumlv[s]), [[["cur_gem"], Items.sumlv_gems(int(game.sumlv[s]))]])
				if game.item_tickets.size() > n0:
					_gain_popup("소환 Lv%d" % int(game.sumlv[s]), [[["sys_%d" % s], "선택권" if game.item_tickets[-1][2] else "랜덤권", Codex.rarity_of_grade(int(game.item_tickets[-1][1]))]])
				_refresh()) if k == 0 else (func(): game.wish_cycle(s); _refresh()))
			b.custom_minimum_size = Vector2(120, 48)
			(sumlv_btns if k == 0 else wish_btns)[s] = b
		summon_bars[s] = parts + [dot]
		var tkh := HBoxContainer.new()   # 가진 티켓
		tkh.add_theme_constant_override("separation", 8)
		cv.add_child(tkh)
		_pic(tkh, UiTheme.icon("res://assets/icons/tk_%d.png" % s, 34), 34)
		var tkn := Label.new()
		tkn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tkh.add_child(tkn)
		tk_lbls[s] = tkn
		for sm in ([["찜", _wish_popup.bind(s)]] if Companions.WISH_SYS.has(s) else []) + [["확률", _odds_popup], ["기록", _pull_log_popup]]:
			var smb := _btn(tkh, sm[0], sm[1])
			smb.custom_minimum_size = Vector2(100, 48)
			smb.theme_type_variation = "SubButton"
			if sm[0] == "찜":
				pick_btns[s] = smb
		var pr := HBoxContainer.new()
		pr.add_theme_constant_override("separation", 8)
		cv.add_child(pr)
		ad_free_buttons[s] = _btn(pr, "", func():   # 무료가 있으면 무료 1회, 다 쓰면 다이아 1회
			var fs := PlayerGame.SYS.filter(func(k): return Ads.free_pull_ready(game, k))   # 매일 탭마다 돌며 하나씩 받던 무료 소환 → 한 번에
			if fs.size() > 1 and fs.has(s):
				_show_summon_all(SUMMON_ORDER.filter(func(k): return fs.has(k)).map(func(k): return Ads.free_pull(game, k)))
				return
			_show_summon(Ads.free_pull(game, s) if fs.has(s) else game.summon(s, 1)))
		for n in [10, 100]:
			var pe := [null, n, s]
			pe[0] = _btn(pr, "", func():
				if pe[1] < 1000:
					_show_summon(game.summon(s, pe[1]))
					return
				var tn := game.pull_tk(s, pe[1])
				_ask_spend("%s 소환" % PlayerGame.SYSTEM_NAMES[s], pe[1], func(): _show_summon(game.summon(s, pe[1])), [[["cur_gem"], (pe[1] - tn) * PlayerGame.PULL_GEMS], [["tk_%d" % s], tn]]))
			pull_btns.append(pe)
		pull_btns.append([_btn(pr, "최대", func(): _show_summon_all_one(s)), 1, s])
		pull_btns[-1][0].set_meta("all", "최대\n")
		for b in pr.get_children():
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.y = 68
	v.move_child(nwc.get_parent(), cards.get_index())
	var adt := Label.new()
	adt.text = "광고 보상"
	adt.add_theme_color_override("font_color", UiTheme.GOLD)
	adt.add_theme_font_size_override("font_size", 18)
	v.add_child(adt)
	ad_buttons["head"] = adt
	var adrow2 := GridContainer.new()
	adrow2.columns = 2
	v.add_child(adrow2)
	for k in ["gold", "atk", "gem", "summon"]:
		ad_buttons[k] = _btn(adrow2, "", func():
			_ad(func():
				if k == "summon":
					if Ads.watch(game, k, ad_system):
						_show_summon(Ads.last_pull)
				else:
					_claim("무료 보상" if Ads.skip(game) else "광고 보상", func(): Ads.watch(game, Ads.gem_key(game) if k == "gem" else k, ad_system))))
		var ab: Button = ad_buttons[k]
		ab.icon = UiTheme.icon("res://assets/icons/%s.png" % AD_LOOK["gem_box" if k == "gem" else k][1], 36)
		ab.custom_minimum_size.y = 60
		ab.theme_type_variation = "SubButton"   # 소환 단추보다 낮게
		ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab.add_theme_font_size_override("font_size", 18)
		ab.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))
	var tkrow := HBoxContainer.new()   # 시스템 고르기는 그것을 쓰는 선택권 옆에
	v.add_child(tkrow)
	tkrow.add_theme_constant_override("separation", 10)
	var tkl := Label.new()
	tkl.text = "등급 선택권"
	tkl.custom_minimum_size.x = 116
	tkl.add_theme_color_override("font_color", UiTheme.GOLD)
	tkrow.add_child(tkl)
	mile_bar = _bar(tkrow)
	ticket_btn = _btn(tkrow, "", func():
		_use_ticket(ad_system))   # 등급 선택권 (위 드롭다운의 시스템)
	ticket_btn.custom_minimum_size = Vector2(120, 48)
	summon_result = Label.new()
	summon_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(summon_result)
	summon_result.visible = false   # 맨 아래에 찍혀 안 보이던 결과 글 → 알림·창
	v.move_child(tkrow, cards.get_index() + 1)


func _show_summon_all_one(s: int) -> void:   # 카드의 최대 버튼
	var n := game.pull_max(s)
	if n < SUMMON_CONFIRM_N:   # 장르 공통: 큰 소비는 확인 창 (실수로 다이아 전부 소모 방지)
		_show_summon(game.summon_max(s))
		return
	_ask_spend("%s 소환" % PlayerGame.SYSTEM_NAMES[s], n, func(): _show_summon(game.summon_max(s)), [[["cur_gem"], (n - int(game.tk[s])) * PlayerGame.PULL_GEMS], [["tk_%d" % s], game.tk[s]]])


func _pull_face(b: Button, s: int, n: int, t: String) -> void:   # 소환 단추에 값: 티켓으로 할 수 있으면 티켓, 아니면 다이아
	var own := game.pull_tk(s, n) >= n
	b.text = t + (_cnt(n) if own else NumFmt.korean(n * PlayerGame.PULL_GEMS))
	b.icon = UiTheme.icon("res://assets/icons/%s.png" % ("tk_%d" % s if own else "cur_gem"), 30 if own else 26)


func _ask_spend(what: String, n: int, go: Callable, cost: Array) -> void:   # 다이아나 티켓을 모두 쓰기 전에 확인. cost: [[그림], 양] 목록
	var dlg := ConfirmationDialog.new()
	dlg.title = what
	var l := Label.new()
	l.text = "%s회" % NumFmt.korean(n)
	l.custom_minimum_size = Vector2(380, 96)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 40)
	var bx := VBoxContainer.new()
	dlg.add_child(bx)
	bx.add_child(l)
	var ch := HFlowContainer.new()
	ch.alignment = FlowContainer.ALIGNMENT_CENTER
	ch.add_theme_constant_override("h_separation", 18)
	bx.add_child(ch)
	_chips(ch, cost.filter(func(c): return c[1] > 0), 34)
	dlg.ok_button_text = "소환"
	dlg.cancel_button_text = "취소"
	dlg.confirmed.connect(go)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


const SUMMON_CONFIRM_N := 100   # 이 횟수 이상이면 최대 소환 전에 확인


func _got_state(b: Button, is_c: bool, id: String, tag: String, later := 0.0) -> void:   # 소환 결과 칸: 겹친 카드가 다음 강화를 얼마나 채웠는지 (later = 이 칸 뒤에 나온 같은 카드 수)
	var have := maxf((Companions.shards(game, id) if is_c else Codex.shards(game, id)) - later, 0.0)
	var need := maxf(Companions.star_need(game, id) if is_c else Codex.need(game, id), 1.0)
	if is_c and not Companions.owned(game, id):   # 아직 없는 영웅은 합류까지
		tag = "%d/%d" % [int(have), Companions.unlock(id)]
	_tile_state(b, tag, have >= need, have / need)
	if is_c and not Companions.owned(game, id) and have / need >= 0.8:   # 곧 합류
		(b.get_node("bar") as ProgressBar).add_theme_stylebox_override("fill", UiTheme.bar_fill(UiTheme.BAR_FULL, 4))
	if is_c and not tag in ["NEW", "영웅"]:   # 금색 딱지는 완성된 영웅만
		var tl: Label = b.get_node("tag")
		var tsb: StyleBoxFlat = tl.get_theme_stylebox("normal").duplicate()
		tsb.bg_color = Color("b9c4e0")
		tl.add_theme_stylebox_override("normal", tsb)


func _worn_chip(v: Control, w: Array) -> void:   # 새 장비가 끼워진 순간: 벗은 것 ▶ 끼운 것 +n%
	var b := _btn(v, "", func(): _codex_detail(w[0]))
	b.theme_type_variation = "SubButton"
	b.custom_minimum_size = Vector2(212, 72)
	var pics: Array = [w[1], w[0]].map(func(id): return UiTheme.icon(Codex.icon(id), 56) if id != "" else null)
	var t0 := Time.get_ticks_msec()
	b.draw.connect(func():
		var t := clampf((Time.get_ticks_msec() - t0) / 500.0 - 0.8, 0.0, 1.0)
		var x := 10.0
		if pics[0] != null:
			b.draw_texture_rect(pics[0], Rect2(x, 16, 40, 40), false, Color(0.6, 0.6, 0.7))
			_pic_text(b, Vector2(x + 42.0, 44), "▶", 18, UiTheme.GOLD)
			x += 62.0
		var pop := 56.0 * (1.0 + 0.5 * sin(t * PI))
		b.draw_circle(Vector2(x + 28.0, 36), 30.0, Color(Codex.color(w[0]), 0.35))
		b.draw_texture_rect(pics[1], Rect2(Vector2(x + 28.0, 36) - Vector2.ONE * pop / 2.0, Vector2.ONE * pop), false)
		_pic_text(b, Vector2(x + 62.0, 44), "+%s%%" % _short_pct(w[2] * 100.0), 22, Color("7dff9a")))
	b.create_tween().set_loops(40).tween_callback(b.queue_redraw).set_delay(0.03)


func _star_btn(v: Control, sys: Array, cells: Array) -> void:   # 소환 결과에서 바로 별 강화. cells = [칸, 영웅인지, id]
	var n := 0
	for s in sys:
		n += (Companions.all if s == Companions.SYS else Codex.list(s)).filter(func(x): return Companions.owned(game, x["id"]) and Companions.shards(game, x["id"]) >= Companions.star_need(game, x["id"]) if s == Companions.SYS else Codex.can_up(game, x["id"])).size()
	if n == 0:
		return
	var b := _btn(v, "별 강화 %d" % n, func(): pass)
	b.custom_minimum_size = Vector2(220, 56)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 23)
	_cp_btn(b, func():
		var star := func(c) -> int: return Companions.star(game, c[2]) if c[1] else Codex.lv(game, c[2])
		var was: Array = cells.map(star)
		for s in sys:
			if s != Companions.SYS:
				Codex.upgrade_all(game, s)
				continue
			for c in Companions.all:
				while Companions.star_up(game, c["id"]):
					pass
		for c in cells:
			_got_state(c[0], c[1], c[2], (c[0].get_node("tag") as Label).text)
		for i in range(cells.size()):   # 오른 카드만 빛남
			if star.call(cells[i]) > was[i]:
				_boost(cells[i][0], Codex.star_text(star.call(cells[i]))))


func _cp_btn(b: Button, go: Callable) -> void:   # 누르면 go 를 하고 단추 자리에 오른 전투력
	b.pressed.connect(func():
		game._cp = -1.0
		var was := game.cp()
		go.call()
		game._cp = -1.0
		_sfx("enhance")
		b.disabled = true
		var pct := (game.cp() / was - 1.0) * 100.0
		b.text = "전투력 +%.1f%%" % pct if pct >= 0.05 else "강화 완료"
		b.add_theme_color_override("font_disabled_color", Color("7dff9a"))
		_refresh())


func _show_summon(r: Dictionary) -> void:
	if r.is_empty():
		battle_view.flash("다이아가 부족합니다")
	if not r.is_empty():
		_save_soon()
		_sfx("summon")
		_summon_popup(r)   # 소환 결과 창
	_refresh()


# 소환 결과 창 — 등급별 장수를 등급 색 카드로, 이번 최고 등급은 크게 + 테두리 강조 (보편적인 가챠 결과 화면)
const GRADE_COLORS := [Color("9aa0a6"), Color("6ccf6c"), Color("4aa3ff"), Color("b36bff"), Color("ffb02e"), Color("ff5c5c"), Color("ff7ad9"), Color("ff3fb0"),
		Color("5ef0ff"), Color("00d0ff"), Color("ffe14d"), Color("fff07a"), Color("ffffff"), Color("e0e0ff"), Color("c8a2ff")]


# 월드 개방 신규 캐릭터 공개 — 이번 월드에서 새로 열린 등급의 종류별 이름을 카드로, [소환하러 가기]
func _world_view(world: int) -> void:   # 도감에서 누른 월드
	var dlg := AcceptDialog.new()
	dlg.title = "월드 %d  %s" % [world, WorldData.world_name(world)]
	dlg.ok_button_text = "닫기"
	var vb := VBoxContainer.new()
	dlg.add_child(vb)
	var bg := UiTheme.backdrop(world)
	var pics: Array = BattleView.world_mons(world).map(func(m): return [UiTheme.sprite("mon_%s_%d" % [m, world]), BattleView.mon_name(m, world)])
	var boss := [UiTheme.sprite("boss_%d" % world), WorldData.boss_name(world * Formulas.STAGES)]
	var met := game.best >= world * Formulas.STAGES   # 아직 못 잡은 보스는 그림자로
	if not met:
		boss = [boss[0], "???", Color(0.02, 0.02, 0.06)]
	var lv := range(4).reduce(func(a, i): return a + Codex.mon_lv(game, world * 4 - 4 + i), 0) as int
	_pop_scene(vb, Vector2(620, 700), func(ci: Control, sz: Vector2):
		var t := Time.get_ticks_msec() / 1000.0
		var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
		ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.85), bs), false)
		_world_mon(ci, boss, Vector2(sz.x * 0.5, 280), Vector2(330, 260), t, 26, UiTheme.GOLD, world * 4 - 1)
		for i in range(3):
			_world_mon(ci, pics[i], Vector2(sz.x * (0.18 + 0.32 * i), 514), Vector2(150, 120), t + i + 1.0, 20, Color.WHITE, world * 4 - 4 + i)
		_pic_text(ci, Vector2(18, 38), "전투력 +%.1f%%" % (lv * Codex.MON_CP * 100.0), 24, UiTheme.GOLD)
		ci.draw_rect(Rect2(0, 600, sz.x, 100), Color(0.5, 0.56, 0.74, 0.8))
		for zi in range(9):   # 구역 보스 아홉
			var zt := UiTheme.sprite("zone_boss_%d" % zi)
			var zd := zt.get_size() * minf(60.0 / zt.get_width(), 80.0 / zt.get_height())
			var got: bool = game.best >= (world - 1) * Formulas.STAGES + (zi + 1) * CheatModel.ZONE
			ci.draw_texture_rect(zt, Rect2(Vector2(sz.x * (zi + 0.5) / 9.0 - zd.x / 2.0, 690.0 - zd.y), Vector2(-zd.x, zd.y)), false, BattleView.ZONE_TINT[world - 1] if got else Color(0.0, 0.0, 0.02))
		ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0))
	add_child(dlg)
	dlg.popup_centered()
	dlg.visibility_changed.connect(func():
		if not dlg.visible:
			dlg.queue_free())


func _world_mon(ci: CanvasItem, m: Array, foot: Vector2, box: Vector2, t: float, fs: int, col: Color, mi: int) -> void:   # 발밑에 이름 / mi 도감 번호
	var tx: Texture2D = m[0]
	var d := tx.get_size() * minf(box.x / tx.get_width(), box.y / tx.get_height())
	d.y *= 1.0 + 0.02 * sin(t * 2.4)
	ci.draw_texture_rect(tx, Rect2(foot - Vector2(d.x / 2.0, d.y), Vector2(-d.x, d.y)), false, m[2] if m.size() > 2 else Color.WHITE)
	var w := get_theme_default_font().get_string_size(Lang.s(m[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_pic_text(ci, foot + Vector2(-w / 2.0, fs + 6.0), m[1], fs, col)
	var ml := Codex.mon_lv(game, mi)
	var mn := Codex.mon_need(mi, ml)
	var mt := "Lv %d   %s" % [ml, "최대" if mn == 0 else "%d / %d" % [game.mon_kills[mi], mn]]
	var bar := Rect2(foot + Vector2(-84, fs + 14.0), Vector2(168, 26))
	ci.draw_rect(bar, Color(0.05, 0.06, 0.14, 0.9))
	ci.draw_rect(Rect2(bar.position, Vector2(bar.size.x * (1.0 if mn == 0 else clampf(float(game.mon_kills[mi]) / mn, 0.0, 1.0)), bar.size.y)), Color("c98a1e"))
	ci.draw_rect(bar, UiTheme.GOLD, false, 1.0)
	_pic_text(ci, bar.position + Vector2((bar.size.x - get_theme_default_font().get_string_size(Lang.s(mt), HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x) / 2.0, 19), mt, 17, Color.WHITE)


func _world_reveal(world: int) -> AcceptDialog:
	var k := Formulas.max_grade(world)
	var cr := Codex.rarity_of_grade(k)
	var fresh := world < 2 or Codex.rarity_of_grade(Formulas.max_grade(world - 1)) != cr   # 앞 월드와 같은 등급이면 새 카드가 아님
	var dlg := AcceptDialog.new()
	dlg.title = "월드 %d 개방!  %s 등급 등장" % [world, _gname(k)]
	dlg.ok_button_text = "소환"
	if not fresh:
		dlg.title = "월드 %d 개방!" % world
		dlg.ok_button_text = "확인"
	var rvb := VBoxContainer.new()   # 위에 월드 그림 띠(하늘 + 보스 + 이름), 아래에 등급 카드 줄
	dlg.add_child(rvb)
	var sky := TextureRect.new()
	sky.texture = UiTheme.backdrop(world)
	sky.texture_filter = UiTheme.FILTER
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sky.clip_contents = true
	sky.custom_minimum_size = Vector2(660, 170 if fresh else 270)
	rvb.add_child(sky)
	var bimg := TextureRect.new()
	bimg.texture = UiTheme.sprite("boss_%d" % world)
	bimg.texture_filter = UiTheme.FILTER
	bimg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bimg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bimg.flip_h = true   # 전투 화면처럼 왼쪽(이름 쪽)을 봄
	bimg.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	bimg.offset_left = -190 if fresh else -290
	bimg.offset_top = 8
	bimg.offset_bottom = -4
	bimg.offset_right = -20
	sky.add_child(bimg)
	var wl := Label.new()
	wl.text = WorldData.world_name(world)
	wl.position = Vector2(20, 16)
	wl.add_theme_font_size_override("font_size", 30)
	wl.add_theme_color_override("font_color", Color.WHITE)
	wl.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.08))
	wl.add_theme_constant_override("outline_size", 8)
	sky.add_child(wl)
	var rmr := HBoxContainer.new()   # 이 월드에서 만날 몬스터 3종 (이름 아래)
	rmr.position = Vector2(20, 84 if fresh else 164)
	rmr.add_theme_constant_override("separation", 6)
	sky.add_child(rmr)
	for mn in BattleView.world_mons(world):
		var rmt := TextureRect.new()
		rmt.texture = UiTheme.sprite("mon_%s_%d" % [mn, world])
		rmt.texture_filter = UiTheme.FILTER
		rmt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rmt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rmt.flip_h = true
		rmt.custom_minimum_size = Vector2(76, 76) if fresh else Vector2(96, 96)
		rmt.tooltip_text = BattleView.mon_name(mn, world)   # 마우스를 올리면 몬스터 이름
		rmt.mouse_filter = Control.MOUSE_FILTER_PASS   # 툴팁이 뜨게
		rmr.add_child(rmt)
	var row := HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.custom_minimum_size.x = 660   # 흐름 줄은 최소 폭이 없어 창이 카드 한 장 폭으로 쪼그라듦 — 세로 화면 폭에 맞춰 고정 (3+2장)
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 6)
	rvb.add_child(row)
	for x in Companions.all.filter(func(q): return q["rarity"] == cr).slice(0, 5):
		_face_tile(row, Companions.SYS, x)
	for s in Codex.SYS:
		var xs: Array = Codex.list(s).filter(func(q): return q["rarity"] == cr)
		if not xs.is_empty():
			_face_tile(row, s, xs[0])
	for b in row.get_children():   # 창 위에 상세 창이 겹치지 않게 보기만
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.visible = fresh
	dlg.confirmed.connect(func():
		if fresh and game.pity_left(0, 1) in range(1, 11):   # 처음 열린 SSR 은 장비 10회에 확정
			_open_summon(0)
		elif fresh:
			_open_page("소환"))
	if WorldOpen.active(game) and game.wopen_world == world:   # 같이 시작한 7일 월드 오픈 이벤트로 바로 가기 ([일일] 맨 아래라 잘 안 보임)
		dlg.add_button("월드 미션", true, "wopen")
		dlg.custom_action.connect(func(_a):
			dlg.hide()
			_open_page("이벤트")
			)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()
	return dlg


func _summon_popup(r: Dictionary) -> void:
	if Codex.SYS.has(int(r["system"])) or int(r["system"]) == Companions.SYS:   # 장비·유물·영웅은 도감 등급(N~EX)으로 보여 줌
		_codex_summon_popup(r)
		return
	var got: Array = r["got"]
	var top := -1
	for k in range(got.size()):
		if got[k] > 0:
			top = k
	var dlg := AcceptDialog.new()
	dlg.title = "%s 소환 %s회" % [PlayerGame.SYSTEM_NAMES[r["system"]], _cnt(r["n"])]
	if r.has("ticket"):   # 등급 선택권 결과는 제목도 선택권으로
		dlg.title = "%s 등급 선택권" % PlayerGame.SYSTEM_NAMES[r["system"]]
	dlg.ok_button_text = "확인"
	var flow := HFlowContainer.new()
	flow.custom_minimum_size = Vector2(560, 0)
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	dlg.add_child(flow)
	var cards: Array = []   # 카드 차례 등장 연출용 [카드, 등급]
	for k in range(got.size() - 1, -1, -1):
		if got[k] <= 0:
			continue
		var big := k == top
		var pc := PanelContainer.new()
		var gst := UiTheme.tex("card_white", 8, 6)   # 무채색 픽셀 카드에 등급 색을 곱함
		gst.modulate_color = GRADE_COLORS[k].darkened(0.15)
		pc.add_theme_stylebox_override("panel", gst)
		pc.custom_minimum_size = Vector2(150 if big else 104, 84 if big else 64)
		var l := Label.new()
		l.text = "%s\n%s장" % [PlayerGame.GRADE_NAMES[k], _cnt(got[k])]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 20 if big else 15)
		l.add_theme_color_override("font_color", Color.WHITE)
		if float(game.holdings[r["system"]][k]) <= float(got[k]):   # 이 시스템에서 처음 얻은 등급이면 NEW! (상용 공통)
			l.text = "NEW!\n" + l.text
			l.add_theme_color_override("font_color", Color(1.0, 0.95, 0.4))
		if big and Items.SLOTS.has(int(r["system"])):   # 최고 등급 카드에 그 등급 5종 그림 (가진 것 밝게, 없는 것 그림자)
			var si2 := int(r["system"])
			var cv := VBoxContainer.new()
			cv.alignment = BoxContainer.ALIGNMENT_CENTER
			pc.add_child(cv)
			cv.add_child(l)
			var irow := HBoxContainer.new()
			irow.alignment = BoxContainer.ALIGNMENT_CENTER
			irow.add_theme_constant_override("separation", 1)
			cv.add_child(irow)
			for v in range(Items.VARIANTS):
				var own := Items.count(game, si2, k, v) > 0
				var it := TextureRect.new()
				it.texture = UiTheme.icon(Items.icon(si2, k if own else 0, v))
				it.texture_filter = UiTheme.FILTER
				it.modulate = Color.WHITE if own else Color(0, 0, 0, 0.7)
				it.tooltip_text = Items.name_of(si2, k, v) if own else "???"
				irow.add_child(it)
			pc.custom_minimum_size.y = 120
		else:
			pc.add_child(l)
		flow.add_child(pc)
		pc.modulate.a = 0.0   # 처음엔 숨김
		cards.push_front([pc, k])
	add_child(dlg)
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	if game.pull_n(int(r["system"]), 1) > 0 and not r.has("ticket"):   # [다시 소환] — 같은 시스템·같은 횟수로 바로 한 번 더 (다이아가 모자라면 되는 만큼, 상용 공통)
		dlg.add_button("다시 소환 (%s회)" % _cnt(r["n"]), true, "again")
		dlg.custom_action.connect(func(_a):
			dlg.queue_free()
			_show_summon(game.summon(int(r["system"]), int(r["n"]))))
	dlg.popup_centered()
	# 낮은 등급부터 한 장씩 나타나고, 최고 등급은 마지막에 하얗게 번쩍이며 등장 (상용 가챠 연출)
	var tw := create_tween()
	for c in cards:
		var pc2: Control = c[0]
		if c[1] == top and top >= 3:
			tw.tween_interval(0.25)
			tw.tween_callback(func(): pc2.modulate = Color(3, 3, 3, 1); _sfx("enhance"))
			tw.tween_property(pc2, "modulate", Color.WHITE, 0.45)
		else:
			tw.tween_property(pc2, "modulate:a", 1.0, 0.12)
	if top >= 4:   # 전설 이상이면 전투 화면에도 번쩍임
		battle_view.flash("%s 획득!" % PlayerGame.GRADE_NAMES[top])


func _gname(k: int) -> String:   # 옛 15단계 등급 번호 → 도감 등급 이름(N~EX)
	return str(Codex.rarities[Codex.rarity_of_grade(k)]["name"])


func _cnt(x: float) -> String:   # 개수 표시 — NumFmt.count 와 같음 (중복이라 위임)
	return NumFmt.count(x)


func _show_summon_all(rs: Array) -> void:
	var lines: Array = []
	for r in rs:
		if not r.is_empty():
			lines.append(r)
	if lines.is_empty():
		battle_view.flash("다이아가 부족합니다")
	else:
		_save_soon()
		_sfx("summon")
		_all_popup(lines)
	_refresh()


func _pity_text(s: int, sep := "      ") -> String:   # "SR 확정까지 37회"
	if game.first_ten(s):   # 아래에 [첫 10회 SR 1명 확정]이 있음
		return ""
	var out := []
	for i in range(PlayerGame.PITY.size()):
		if game.pity_left(s, i) >= 0:
			out.append("%s 확정까지 %d회" % [Codex.rarities[PlayerGame.PITY[i][0]]["name"], game.pity_left(s, i)])
	return sep.join(out)


func _all_popup(rs: Array) -> void:   # 무료 소환 결과: 종류마다 한 줄, 높은 등급부터 그림 다섯
	Codex._ensure()
	var best := 0
	for r in rs:
		for k in range(r["got"].size()):
			if r["got"][k] > 0:
				best = maxi(best, Codex.rarity_of_grade(k))
	if summon_cut and _top_win() == self:   # 한 번에 뽑아도 등급이 올라가는 연출
		await _summon_burst(Codex.rarities[best]["color"], best)
		await _new_cuts(rs)
	var dlg := AcceptDialog.new()
	dlg.title = "소환 %s회" % _cnt(rs.reduce(func(a, r): return a + float(r["n"]), 0.0))
	dlg.ok_button_text = "확인"
	var v := VBoxContainer.new()
	_stage_dlg(dlg, v, dlg.title, Codex.rarities[best]["color"])
	var cells: Array = []
	var reveal: Array = []
	var one: HFlowContainer = null
	if rs.reduce(func(a, q): return a + q.get("gain", {}).size(), 0) <= 15:
		one = HFlowContainer.new()
		one.alignment = FlowContainer.ALIGNMENT_CENTER
		one.custom_minimum_size.x = 690
		v.add_child(one)
	for r in rs:
		var si := int(r["system"])
		var is_c := si == Companions.SYS
		var gain: Dictionary = r.get("gain", {})
		var rar := func(id): return int(Companions.info(id)["rarity"]) if is_c else int(Codex.item(id)["rarity"])
		var ids: Array = gain.keys()
		ids.sort_custom(func(a, b): return [rar.call(a), gain[a]] > [rar.call(b), gain[b]])
		var hb: Container = one if one != null else HBoxContainer.new()
		if one == null:
			_card(v).add_child(hb)
		var im := TextureRect.new()
		im.texture = UiTheme.icon("res://assets/icons/sys_%d.png" % si, 44)
		im.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		im.custom_minimum_size.x = 56
		im.visible = one == null
		hb.add_child(im)
		if one == null and ids.size() > 5:   # 다 못 보인 종류 수
			var more := Label.new()
			more.text = "+%d" % (ids.size() - 5)
			more.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			more.add_theme_font_size_override("font_size", 18)
			im.add_child(more)
			more.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		for id in ids.slice(0, 5 if one == null else 15):
			var b := _btn(hb, "", func(): _comp_detail(id) if is_c else _codex_detail(id))
			b.icon = _comp_face(game, id) if is_c else UiTheme.icon(Codex.icon(id), 60 if one == null else 96)
			_tile(b, Vector2(116, 92) if one == null else Vector2(130, 160), 60 if one == null else 96)
			_tile_look(b, Codex.rarities[rar.call(id)]["color"], true)
			_rar_mark(b, rar.call(id))
			_got_state(b, is_c, id, "조각 %s" % _cnt(r["shard"][id]) if is_c and not r["new_items"].has(id) else _n_tag(float(gain[id]), r.get("new_items", []).has(id), id))
			cells.append([b, is_c, id])
			reveal.append([b, rar.call(id)])
			b.text = _comp_short(id) if is_c else Codex.item(id)["name"] if Lang.now == "ko" else _two_line(Lang.t(Codex.item(id)["name"]))
			b.add_theme_color_override("font_color", Color.WHITE)
	_star_btn(v, rs.map(func(q): return int(q["system"])), cells)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup(Rect2i(Vector2i(global_position), dlg.min_size))
	reveal.sort_custom(func(a, b): return a[1] > b[1])
	_reveal(reveal)


func _pull_log_popup() -> void:   # 최근 소환에서 얻은 것 (장르 공통)
	var dlg := AcceptDialog.new()
	dlg.title = "%s 소환 기록" % PlayerGame.SYSTEM_NAMES[ad_system]
	dlg.ok_button_text = "닫기"
	var lg: Array = game.pull_log[ad_system]
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(600, clampi(lg.size() * 84, 120, 760))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dlg.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(v)
	if lg.is_empty():
		var el := Label.new()
		el.text = "기록이 없습니다"
		el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		el.custom_minimum_size.y = 110
		el.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		v.add_child(el)
	var comp := ad_system == Companions.SYS
	for e in lg:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		_card(v).add_child(hb)
		var l := Label.new()
		l.text = "%d일차\n%s회" % [int(e[0]), _cnt(e[1])]
		l.custom_minimum_size.x = 96
		hb.add_child(l)
		for it in e[2]:
			var c := VBoxContainer.new()
			c.add_theme_constant_override("separation", 0)
			c.custom_minimum_size.x = 72
			var rbx := PanelContainer.new()   # 등급 상자
			var rcl: Color = Codex.rarities[int(it[1])]["color"]
			rbx.add_theme_stylebox_override("panel", _grade_box(rcl))
			hb.add_child(rbx)
			rbx.add_child(c)
			_pic(c, _comp_face(game, it[0]) if comp else UiTheme.icon(Codex.icon(it[0]), 44), 44).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			var gl := Label.new()
			gl.text = Codex.rarities[int(it[1])]["name"] + (" x%s" % _cnt(it[2]) if int(it[2]) > 1 else "")
			gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			gl.add_theme_font_size_override("font_size", 18)
			gl.add_theme_color_override("font_color", Codex.rarities[int(it[1])]["color"])
			c.add_child(gl)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _wish_popup(s := Companions.SYS) -> void:   # 등급마다 원하는 영웅, 장비, 유물 하나
	var dlg := AcceptDialog.new()
	dlg.title = "찜"
	game.shop_seen["wish_%d" % s] = game.pool_top()   # 새 등급이 열릴 때까지 다시 권하지 않음
	dlg.ok_button_text = "닫기"
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 600
	v.add_theme_constant_override("separation", 6)
	dlg.add_child(v)
	var hl := Label.new()
	var comp := s == Companions.SYS
	hl.text = "그 등급이 나올 때 %d%%" % roundi(Companions.WISH_RATE * 100.0)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(hl)
	var cells: Array = []
	var show := func():
		for c in cells:
			var on: bool = game.wish_hero.has(c[1])
			_tile_look(c[0], Companions.color(c[1]) if comp else Codex.color(c[1]), on)
			_tile_state(c[0], "찜" if on else "", false, clampf(float(Companions.shards(game, c[1])) / Companions.star_need(game, c[1]), 0.0, 1.0) if comp else -1.0)
			var mine: bool = Companions.owned(game, c[1]) if comp else Codex.copies(game, c[1]) > 0   # 가진 것은 밝게
			c[0].add_theme_color_override("icon_normal_color", Color.WHITE if mine else Color(0.45, 0.45, 0.55))
			_stars(c[0], (Companions.star(game, c[1]) if comp else Codex.lv(game, c[1])) if mine else 0, Rect2(0, 94, 115, 20))
	for r in range(Codex.rarities.size() - 1, Companions.WISH_MIN - 1, -1):
		if not Codex.rarity_open(game, r):
			continue
		var gl := Label.new()
		gl.text = Codex.rarities[r]["name"]
		gl.add_theme_font_size_override("font_size", 22)
		gl.add_theme_color_override("font_color", Codex.rarities[r]["color"])
		v.add_child(gl)
		var g := GridContainer.new()
		g.columns = 5
		g.add_theme_constant_override("h_separation", 6)
		g.add_theme_constant_override("v_separation", 6)
		v.add_child(g)
		for x in (Companions.all if comp else Codex.list(s)).filter(func(q): return int(q["rarity"]) == r):
			var id: String = x["id"]
			var b := _btn(g, _comp_short(id) if comp else Codex.EFFECT_NAMES[x["effect"]] if s == 4 else str(x["name"]).get_slice(" ", str(x["name"]).count(" ")), func():   # 유물은 효과를, 장비는 부위를 보고 고름
				Companions.wish_toggle(game, id)
				show.call()
				_refresh())
			_tile(b, Vector2(115, 96), 60)
			b.icon = UiTheme.icon(Companions.face(game, id) if comp else Codex.icon(id), 60)
			b.add_theme_font_size_override("font_size", 18 if comp or Lang.now == "ko" else 14)
			cells.append([b, id])
	show.call()
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _odds_popup(world := 0) -> void:
	var at := [world if world > 0 else game.pool_world(), int(game.sumlv[ad_system])]   # 월드, 소환 레벨
	var dlg := AcceptDialog.new()
	dlg.title = "%s 소환 확률" % PlayerGame.SYSTEM_NAMES[ad_system]
	dlg.ok_button_text = "닫기"
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 600
	v.add_theme_constant_override("separation", 6)
	dlg.add_child(v)
	var rows: Array = []   # 등급마다 [줄, 확률 글]
	var hl: Array = []   # 월드·소환 레벨 글
	var ar: Array = []   # 그 양옆 화살표
	var show := func():
		var rr := Info.rarity_rates(at[0], at[1])
		hl[0].text = "월드 %d" % at[0]
		hl[1].text = "소환 Lv %d" % at[1]
		for i in range(2):
			hl[i].add_theme_color_override("font_color", UiTheme.GOLD if at[i] == [game.pool_world(), int(game.sumlv[ad_system])][i] else Color.WHITE)
		for q in rows:
			var on: bool = rr[q[2]] > 0.0
			q[0].modulate = Color.WHITE if on else Color(0.5, 0.5, 0.58)
			q[1].text = Info.rate_txt(rr[q[2]]) if on else "월드 %d 개방" % q[3]
		ar[0].disabled = at[0] <= 1
		ar[1].disabled = at[0] >= Formulas.WORLDS
		ar[2].disabled = at[1] <= 0
		ar[3].disabled = at[1] >= 60
	for i in range(2):
		var head := HBoxContainer.new()
		v.add_child(head)
		ar.append(_btn(head, "◀", func(): at[i] -= 1; show.call()))
		var wl := Label.new()
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wl.add_theme_font_size_override("font_size", 24)
		head.add_child(wl)
		hl.append(wl)
		ar.append(_btn(head, "▶", func(): at[i] += 1; show.call()))
	for b in ar:
		b.custom_minimum_size = Vector2(72, 48)
	var comp := ad_system == Companions.SYS
	Companions._ensure()
	var pool: Array = Companions.all if comp else Codex.list(ad_system)
	for ri in range(Codex.rarities.size() - 1, -1, -1):
		var from := range(1, Formulas.WORLDS + 1).filter(func(w): return Info.rarity_rates(w)[ri] > 0.0)
		if from.is_empty():
			continue
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 4)
		_card(v).add_child(hb)
		var gl := Label.new()
		gl.text = Codex.rarities[ri]["name"]
		gl.custom_minimum_size.x = 56
		gl.add_theme_font_size_override("font_size", 22)
		gl.add_theme_color_override("font_color", Codex.rarities[ri]["color"])
		hb.add_child(gl)
		for it in pool.filter(func(x): return int(x["rarity"]) == ri):
			_pic(hb, _comp_face(game, it["id"]) if comp else UiTheme.icon(Codex.icon(it["id"]), 44), 44)
		var rl := Label.new()
		rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		hb.add_child(rl)
		rows.append([hb, rl, ri, from[0]])
	var fl := Label.new()   # 어디에도 없던 확률: 같은 등급끼리, 영웅을 뽑을 때 함께 나오는 전용 장비
	fl.text = "같은 등급은 같은 확률"
	if Companions.WISH_SYS.has(ad_system):
		fl.text += "\n찜   그 등급의 %d%%" % roundi(Companions.WISH_RATE * 100.0)
	if comp:
		fl.text += "\n바로 합류   " + "   ".join(range(Companions.UNLOCK.size()).map(func(r): return "%s %s%%" % [Codex.rarities[r]["name"], str(snappedf(100.0 / Companions.UNLOCK[r], 0.1)).trim_suffix(".0")]))
		fl.text += "\n해방 조각   " + "   ".join(range(Companions.UNLOCK.size()).map(func(r): return "%s %d" % [Codex.rarities[r]["name"], Companions.UNLOCK[r]]))
		fl.text += "\n전용 장비   " + "   ".join(range(Companions.GEAR_RATE.size()).filter(func(r): return Companions.GEAR_RATE[r] > 0.0).map(func(r): return "%s %d%%" % [Codex.rarities[r]["name"], roundi(Companions.GEAR_RATE[r] * 100.0)]))
	fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(fl)
	show.call()
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _rows(v: VBoxContainer, rows: Array) -> void:   # 창 안의 표 줄 (환생 창도 같이 씀)
	for r in rows:
		var hb := HBoxContainer.new()
		_card(v).add_child(hb)
		if r[0] != null:
			var im := TextureRect.new()
			im.texture = r[0]
			im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			hb.add_child(im)
		for k in [1, 2]:
			var l := Label.new()
			l.text = r[k]
			l.add_theme_color_override("font_color", r[3] if k == 1 else Color.WHITE)
			if k == 1:
				l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hb.add_child(l)


# ── 성장 탭 ──
func _grow_n(gm, i: int) -> Array:   # [비용, 횟수]. 묶음을 다 살 골드가 없으면 실제로 살 만큼만
	var r: Array = gm.stat_cost_n(i, grow_mult)
	return r if r[0] <= gm.gold else gm.stat_cost_n(i, 1000000)


# G-11 — 줄 비용을 위쪽 배수(x10·x100·최대)만큼
func _grow_cost_text(gm, i: int) -> String:
	if grow_mult == 1:
		return NumFmt.korean(ceilf(gm.stat_cost(i)))
	var r := _grow_n(gm, i)
	if int(r[1]) == 0:
		return NumFmt.korean(ceilf(gm.stat_cost(i)))
	return "%s (%d회)" % [NumFmt.korean(ceilf(r[0])), int(r[1])]


var grow_cards: Array = []
var grow_grid: GridContainer   # 능력치 카드. 자동 강화 중에는 두 칸씩
var rank_win: Control   # 승급 카드의 영웅 그림
var rank_way: Control   # 다음 모험단 이름까지 열 칸


func _charge(b: Button, frac: float) -> void:   # 골드가 모자란 단추 아래에 모이는 막대
	if not b.has_meta("chg"):
		b.draw.connect(func():
			var w: float = (b.size.x - 16.0) * float(b.get_meta("chg"))
			if b.disabled and w >= 1.0:   # 맨 아래 어두운 홈 위에
				b.draw_rect(Rect2(8, b.size.y - 8, b.size.x - 16.0, 4), Color("14172e"))
				b.draw_rect(Rect2(8, b.size.y - 8, w, 4), UiTheme.GOLD))
	elif absf(float(b.get_meta("chg")) - frac) < 0.002:
		return
	b.set_meta("chg", frac)
	b.queue_redraw()


func _poor(b: Button, on: bool) -> void:   # 재화가 모자란 단추: 납작한 바탕에 값(둘째 줄)만 빨갛게
	if b.get_meta("poor", false) == on:
		return
	if not b.has_meta("poor"):
		b.draw.connect(func():
			if not b.get_meta("poor") or not b.disabled:
				return
			var f := b.get_theme_font("font")
			var fs := b.get_theme_font_size("font_size")
			var ls := Lang.s(b.text).split("\n")
			var tw := 0.0
			for l in ls:
				tw = maxf(tw, f.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			var iw := b.icon.get_width() + 4.0 if b.icon else 0.0
			var lh := f.get_height(fs) - 4.0
			var x := (b.size.x - tw - iw) / 2.0 + iw
			var y := (b.size.y - lh * ls.size() - (12.0 if b.has_meta("chg") else 4.0)) / 2.0 + f.get_ascent(fs)
			for i in range(ls.size()):
				b.draw_string(f, Vector2(x, y + lh * i), ls[i], HORIZONTAL_ALIGNMENT_CENTER, tw, fs, Color("c9d1f5") if i == 0 and ls.size() > 1 else Color("ff8f8f")))
	b.set_meta("poor", on)
	if on:
		b.add_theme_stylebox_override("disabled", UiTheme.tex("btn_poor"))
		b.add_theme_color_override("font_disabled_color", Color.TRANSPARENT)
		b.add_theme_constant_override("outline_size", 0)
	else:
		b.remove_theme_stylebox_override("disabled")
		b.remove_theme_color_override("font_disabled_color")
		b.remove_theme_constant_override("outline_size")
	b.queue_redraw()


func _fit_stats() -> void:   # 긴 휴대폰: 능력치 줄이 높아지는 만큼 그림·글·단추도 키움
	var k := _spare_h() / 400.0
	for i in range(stat_btns.size()):
		var b: Button = stat_btns[i]
		b.custom_minimum_size = Vector2(160, 54) + Vector2(14, 32) * k
		b.add_theme_font_size_override("font_size", roundi(16 + 4 * k))
		(b.get_parent().get_child(0).get_child(0) as Control).custom_minimum_size = Vector2(46, 44) * (1.0 + 0.6 * k)
		stat_rows[i].add_theme_font_size_override("font_size", roundi(18 + 3 * k))
		stat_lvs[i].add_theme_font_size_override("font_size", roundi(24 + 4 * k))
		stat_gains[i].add_theme_font_size_override("font_size", roundi(17 + 4 * k))
		if i < 2:
			stat_brks[i][1].custom_minimum_size.y = 16 + 8 * k


func _build_growth() -> void:
	var v := VBoxContainer.new()
	v.name = "성장"
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_child(v)
	v.resized.connect(_fit_stats)
	var mrow := HBoxContainer.new()   # G-10 — 장르 공통: 위쪽 배수 토글 하나 + 줄마다 강화 버튼 하나
	mrow.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(mrow)
	for m in [1, 10, 100, 1000000]:
		var mb := _btn(mrow, "최대" if m == 1000000 else "x%d" % m, func():
			grow_mult = m
			for b in grow_mult_btns:
				b.button_pressed = b.get_meta("m") == m)
		mb.toggle_mode = true
		_flat(mb)
		mb.button_pressed = m == 1
		mb.set_meta("m", m)
		mb.custom_minimum_size.x = 76
		grow_mult_btns.append(mb)
	grow_grid = GridContainer.new()
	grow_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(grow_grid)
	for i in range(4):
		var row := HBoxContainer.new()
		var gc := _card(grow_grid)   # 능력치 줄을 카드로
		gc.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_card_tint(gc.get_parent(), [Color("d9643a"), Color("d8445f"), Color("d9a53a"), Color("b45be0")][i])
		gc.add_child(row)
		gc.get_parent().size_flags_vertical = Control.SIZE_EXPAND_FILL   # 승급 줄이 없는 초반에 아래가 비지 않게 나눠 채움
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var sip := "res://assets/icons/stat_%d.png" % i   # 능력치 아이콘
		if ResourceLoader.exists(sip):
			var sic := TextureRect.new()
			sic.texture = UiTheme.icon(sip)
			sic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sic.custom_minimum_size = Vector2(46, 44)
			sic.texture_filter = UiTheme.FILTER
			var swell := PanelContainer.new()   # 아이콘을 금속 테 칸에
			swell.add_theme_stylebox_override("panel", UiTheme.tex("slot", 5, 4))
			swell.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			swell.add_child(sic)
			row.add_child(swell)
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 18)
		var lv := VBoxContainer.new()   # 이름·레벨 / 오르는 양을 두 글로
		lv.custom_minimum_size = Vector2(300, 0)
		lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lv.alignment = BoxContainer.ALIGNMENT_CENTER
		lv.add_theme_constant_override("separation", 0)

		row.add_child(lv)
		var lh := HBoxContainer.new()
		lh.add_theme_constant_override("separation", 6)
		lv.add_child(lh)
		lh.add_child(l)
		l.add_theme_color_override("font_color", Color("c9d1f5"))
		var ll := Label.new()
		lh.add_child(ll)
		stat_lvs.append(ll)
		ll.add_theme_font_override("font", UiTheme.disp())
		var lt := Label.new()
		lt.text = "추천"
		lt.visible = false
		lt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lt.add_theme_font_size_override("font_size", 18)
		lt.add_theme_color_override("font_color", Color(0.1, 0.07, 0.02))
		lt.add_theme_constant_override("outline_size", 0)
		lt.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		var lsb := UiTheme.box(UiTheme.GOLD, Color(0, 0, 0, 0), 5, 0)
		lsb.set_content_margin_all(1)
		lsb.content_margin_left = 5
		lsb.content_margin_right = 5
		lt.add_theme_stylebox_override("normal", lsb)
		lh.add_child(lt)
		stat_tags.append(lt)
		var lg := Label.new()
		lg.add_theme_font_size_override("font_size", 18)
		lg.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
		var lgr := HBoxContainer.new()
		lgr.add_theme_constant_override("separation", 10)
		lv.add_child(lgr)
		lgr.add_child(lg)
		if i < 2:
			var bb := HBoxContainer.new()
			bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lgr.add_child(bb)
			var bp := _pbar()
			bp.show_percentage = false
			bp.custom_minimum_size.y = 16
			bp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bb.add_child(bp)
			var bl := Label.new()
			bl.text = "+%d%%" % roundi((Formulas.STAT_BREAK - 1.0) * 100.0)
			bl.add_theme_font_size_override("font_size", 18)
			bl.add_theme_color_override("font_color", UiTheme.GOLD)
			bb.add_child(bl)
			stat_brks.append([bb, bp, _bar_text(bp)])
		stat_gains.append(lg)
		stat_rows.append(l)
		grow_cards.append(gc.get_parent())
		stat_btns.append(_btn(row, "⬆ 강화", func():
			var st0: Array = Array(game.stats).duplicate()
			_flash_if(l, game.upgrade_stat(i, grow_mult))
			_boost_diff(grow_cards, st0, Array(game.stats))
			_refresh()))
		_hold_repeat(stat_btns[i])   # G-10 — 위쪽 배수만큼, 꾹 누르면 연속
		for gb in row.get_children():   # 강화 버튼을 넓고 크게 (누르기 쉽게)
			if gb is Button:
				gb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				gb.custom_minimum_size = Vector2(160, 54)
	var uah := HBoxContainer.new()   # 일괄 강화 + 자동 강화 토글
	v.add_child(uah)
	var uab := _btn(uah, "일괄 강화", func():
		var st0: Array = Array(game.stats).duplicate()
		game.upgrade_all()
		_boost_diff(grow_cards, st0, Array(game.stats))
		_refresh())
	uab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	uab.custom_minimum_size.y = 50
	grow_all_btn = uab
	var uat := CheckButton.new()
	stat_auto_chk = uat
	uat.text = "자동 강화"
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		uat.add_theme_stylebox_override(st, UiTheme.tex("tab_off"))
	uat.button_pressed = game.stat_auto
	uat.toggled.connect(func(on):
		game.stat_auto = on
		uat.set_meta("used", true))   # 스스로 끈 사람에게 손이 다시 권하지 않게
	mrow.add_child(uat)
	mrow.move_child(uat, 0)
	var msp := Control.new()
	msp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mrow.add_child(msp)
	mrow.move_child(msp, 1)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
	var pcv := _card(v)
	_card_head(pcv).add_child(row2)
	var spic := TextureRect.new()
	spic.texture = UiTheme.icon("res://assets/icons/cur_stone.png")
	spic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	spic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	spic.custom_minimum_size = Vector2(52, 48)
	row2.add_child(spic)
	var gcol := VBoxContainer.new()
	gcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gcol.add_theme_constant_override("separation", 2)
	row2.add_child(gcol)
	growth_info = Label.new()
	growth_info.add_theme_font_size_override("font_size", 18)
	gcol.add_child(growth_info)
	stone_bar = _bar(gcol)
	stone_bar[0].custom_minimum_size.y = 24
	rank_way = Control.new()
	rank_way.custom_minimum_size.y = 40
	rank_way.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rank_way.draw.connect(func():
		var t := game.tier
		var nx := mini(t / 10, BattleView.RANKS.size() - 1)
		var col: Color = BattleView.RANKS[nx][1]
		var w := rank_way.size.x - 62.0
		for i in range(10):
			var c := Vector2(9.0 + (w - 18.0) * i / 9.0, 20)
			var on := i < t - nx * 10
			for q in [[8.0, Color(0.03, 0.04, 0.12)], [5.5, col if on else Color(0.25, 0.29, 0.5)]]:
				rank_way.draw_colored_polygon(PackedVector2Array([c - Vector2(q[0], 0), c - Vector2(0, q[0]), c + Vector2(q[0], 0), c + Vector2(0, q[0])]), q[1])
		_pic_text(rank_way, Vector2(w + 8.0, 28), BattleView.RANKS[nx][0], 22, col))
	gcol.add_child(rank_way)
	grow_dg_btn = _btn(row2, "", func():   # 오늘 횟수가 남으면 승급 던전, 없으면 입장권
		if game.stones_spare() > 0 and not game.can_promote():
			_claim("승급석 교환", func(): game.swap_stones())
			return
		if game.can_promote():
			btn_promote.pressed.emit()
		elif game.dungeon_available():
			_claim("승급 던전", func(): game.run_dungeon(), func(): battle_view.contest(8, ["boss_%d" % game.pool_world()], "승급 던전", 0, 1, "", "클리어!"))
		else:
			_checkout("승급 던전 입장권", PlayerGame.STONE_TICKET_WON, "", func(): game.buy_ticket(); _gain_popup("승급 던전 입장권", [[["tab_던전"], "입장권 1"]]), "", [["tab_던전", "입장권 1"]]))
	grow_dg_btn.custom_minimum_size = Vector2(160, 54)
	grow_dg_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sky: Texture2D = load("res://assets/art/season_1.jpg")   # 그리는 함수 안에서 불러오면 바로 해제되어 흰색으로 나옴
	var win := Control.new()   # 막대와 단추 사이의 창: 우주를 배경으로 선 용사
	rank_win = win
	win.custom_minimum_size = Vector2(150, 62)
	win.clip_contents = true
	win.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win.draw.connect(func():
		var rs := Vector2(win.size.x, win.size.y) * 2.6
		for q: Array in [[0.0, 0.4, 0.0, 1.0], [0.4, 0.75, 1.0, 1.0], [0.75, 1.0, 1.0, 0.0]]:   # 양옆은 카드 색으로 스며듦
			var pts := PackedVector2Array([Vector2(q[0], 0), Vector2(q[1], 0), Vector2(q[1], 1), Vector2(q[0], 1)])
			var uvs := PackedVector2Array(Array(pts).map(func(p): return (Vector2(560, 20) + p * rs) / sky.get_size()))
			var ca := Color(1.15, 1.15, 1.15, q[2])
			var cb := Color(1.15, 1.15, 1.15, q[3])
			win.draw_polygon(PackedVector2Array(Array(pts).map(func(p): return p * win.size)), PackedColorArray([ca, cb, cb, ca]), uvs, sky)
		if win.size.y < 120.0:
			battle_view.draw_hero(win, Vector2(win.size.x * 0.5, win.size.y * 2.35), 1.35)
			return
		var ft := Vector2(win.size.x * 0.5, win.size.y - 14.0)
		if game.tier >= 10:   # 전투의 발밑 빛과 같은 색
			var rc: Color = BattleView.RANKS[mini(game.tier / 10, BattleView.RANKS.size()) - 1][1]
			for k in range(6):
				win.draw_set_transform(ft, 0.0, Vector2(1.0, 0.26))
				win.draw_circle(Vector2.ZERO, 70.0 - k * 10.0, Color(rc, 0.16))
			win.draw_arc(Vector2.ZERO, 58.0, 0.0, TAU, 40, rc, 4.0, true)
			win.draw_set_transform(Vector2.ZERO)
		battle_view.draw_hero(win, ft, (win.size.y - 24.0) / 105.0))
	row2.add_child(win)
	row2.move_child(win, grow_dg_btn.get_index())
	v.move_child(pcv.get_parent(), 0)   # 능력치는 저절로 오르므로 누를 것이 있는 승급을 위에


# ── 상점 탭 ──
# 닫힌 한정 패키지의 단추 글 (여는 조건)
const LIM_WHEN := {"lim_world": "월드 개방", "lim_hero": "SSR 영웅 획득", "lim_gear": "SSR 획득", "pkg_tier": "승급", "pkg_stage": "스테이지 돌파", "lim_rebirth": "환생"}
# 상품이 다섯, 셋뿐이라 화면이 비던 시즌 · 월드 탭을 하나로
const SHOP_TABS := {"추천": ["일일", "한정", "시즌", "영구", "추천"], "한정": ["한정"], "일간": ["일간"], "주간": ["주간"], "월간": ["월간"], "시즌·월드": ["시즌", "월드"], "영웅": ["영웅"], "각성": ["각성"], "다이아": ["다이아", "영구"]}   # 파는 주기와 쓰임으로 나눔
const BIG_WON := 63000.0   # 이 값부터 금테와 구매 연출
const SHOP_NAME := {"메뉴": "재화"}   # "메뉴" 로는 무엇을 파는지 알 수 없어서


func _soon_day(t: String) -> int:   # "내일"·"3일 뒤" → 날 수, 승급·월드처럼 날이 없으면 맨 뒤
	return 1 if t == "내일" else int(t) if t.contains("일 뒤") else 999


var shop_ban: Control
var shop_all: Button   # 이 탭의 상품을 결제창 하나로


func _shop_draw(ci: CanvasItem, sz: Vector2) -> void:
	if sz.y < 40.0:
		return
	var bg := UiTheme.backdrop(1)
	var npc := UiTheme.sprite("npc_shop")
	ci.set_meta("tex", [bg, npc])
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.75, 0.7, 0.85))
	for i in range(int(sz.x / 40.0) + 1):   # 가게 차양
		var col := Color("d9483b") if i % 2 == 0 else Color("fff1dc")
		ci.draw_rect(Rect2(i * 40.0, 0, 40, 18), col)
		ci.draw_circle(Vector2(i * 40.0 + 20.0, 18.0), 20.0, col)
	var nh := sz.y - 14.0
	var nw := nh * npc.get_width() / npc.get_height()
	ci.draw_texture_rect(npc, Rect2(26.0, sz.y - nh, nw, nh), false)
	var lv := game.vip_level()
	if sz.y < 130.0:   # 낮은 띠: 차양 아래 한 줄로 (상품이 더 보이게)
		var lr := Rect2(sz.x * 0.3, sz.y - 46.0, sz.x * 0.68, 38)
		ci.draw_style_box(UiTheme.box(Color(0.07, 0.07, 0.18, 0.85), UiTheme.GOLD, 10, 1), lr)
		_pic_text(ci, lr.position + Vector2(14, 28), "VIP %d" % lv, 24, UiTheme.GOLD)
		var lb := Rect2(lr.position + Vector2(100, 8), Vector2(lr.size.x - 112, 22))
		var lt := "골드 +%d%%   소환 +%d%%" % [roundi(game.vip_sum("gold") * 100.0), roundi(game.vip_sum("summon") * 100.0)]
		if lv < 15:
			var la := PlayerGame.vip_threshold(lv) if lv > 0 else 0.0
			var lz := PlayerGame.vip_threshold(lv + 1)
			_draw_bar_box(ci, lb, (game.spent_total - la) / (lz - la))
			lt = "VIP %d까지 ₩%s" % [lv + 1, NumFmt.korean(lz - game.spent_total)]
		else:
			lt = "후원 ₩%s" % NumFmt.korean(game.spent_total)
		_pic_text(ci, Vector2(lb.get_center().x - get_theme_default_font().get_string_size(Lang.s(lt), HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x / 2.0, lr.position.y + 25), lt, 17, Color.WHITE)
		ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)
		return
	var r := Rect2(sz.x * 0.42, sz.y - 98.0, sz.x * 0.55, 84)
	if sz.y >= 170.0:   # VIP 창: 지금까지 쓴 돈
		var st := "후원 ₩%s" % NumFmt.korean(game.spent_total)
		_pic_text(ci, Vector2(r.end.x - get_theme_default_font().get_string_size(Lang.s(st), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x, r.position.y - 10), st, 26, Color.WHITE)
	ci.draw_style_box(UiTheme.box(Color(0.07, 0.07, 0.18, 0.85), UiTheme.GOLD, 12, 2), r)
	_pic_text(ci, r.position + Vector2(16, 36 if lv < 15 else 54), "VIP %d" % lv, 28 if lv < 15 else 34, UiTheme.GOLD)
	if lv < 15:
		var a := PlayerGame.vip_threshold(lv) if lv > 0 else 0.0
		var b := PlayerGame.vip_threshold(lv + 1)
		var bar := Rect2(r.position + Vector2(16, 50), Vector2(r.size.x - 32, 18))
		_draw_bar_box(ci, bar, (game.spent_total - a) / (b - a))
		var t := "VIP %d까지 ₩%s" % [lv + 1, NumFmt.korean(b - game.spent_total)]
		_pic_text(ci, Vector2(r.end.x - 16 - get_theme_default_font().get_string_size(Lang.s(t), HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x, r.position.y + 34), t, 17, Color.WHITE)
	else:
		var vx := r.position.x + 142.0
		var vw := (r.end.x - vx - 8.0) / 3.0
		for q in [["cur_gold", "+%d%%" % roundi(game.vip_sum("gold") * 100.0)], ["tab_소환", "+%d%%" % roundi(game.vip_sum("summon") * 100.0)], ["../art/chest", "+%d시간" % int(game.vip_sum("idle"))]]:
			ci.draw_texture_rect(UiTheme.icon("res://assets/icons/%s.png" % q[0]), Rect2(vx + vw / 2.0 - 20.0, r.position.y + 9.0, 40, 40), false)
			_pic_text(ci, Vector2(vx + (vw - get_theme_default_font().get_string_size(Lang.s(q[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x) / 2.0, r.position.y + 70.0), q[1], 17, Color.WHITE)
			vx += vw
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _dshop_name(l: Label, t: String) -> void:   # "단조석 20" → 이름과 수량
	var cut := t.rfind(" ")
	l.text = t.left(cut) if cut > 0 else t
	(l.get_meta("q") as Label).text = t.substr(cut + 1) if cut > 0 else ""


func _dshop_card(grid: Node, col: Color, fn: Callable) -> Button:   # 상점 한 칸: 그림, 이름과 수량, 값 단추
	var cv := _card(grid)
	var pc: Control = cv.get_parent()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.draw.connect(func(): UiTheme.soft(pc, Vector2(pc.size.x / 2.0, 50.0), 74.0, Color(col, 0.55)))
	cv.add_theme_constant_override("separation", 0)
	var ic := TextureRect.new()
	ic.custom_minimum_size.y = 78
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.set_meta("small", 70)
	ic.set_meta("big", 68)
	banner_pics.append(ic)
	cv.add_child(ic)
	var nq := HBoxContainer.new()
	nq.alignment = BoxContainer.ALIGNMENT_CENTER
	nq.add_theme_constant_override("separation", 8)
	cv.add_child(nq)
	var nl := Label.new()
	nl.add_theme_font_size_override("font_size", 18)
	nl.add_theme_color_override("font_color", Color("c9d1f5"))
	nq.add_child(nl)
	var ql := Label.new()   # 수량은 크게
	ql.add_theme_font_size_override("font_size", 24)
	ql.add_theme_font_override("font", UiTheme.disp())
	nq.add_child(ql)
	nl.set_meta("q", ql)
	var b := _btn(cv, "", fn)
	b.custom_minimum_size.y = 48
	b.set_meta("pic", ic)
	b.set_meta("nl", nl)
	b.set_meta("card", pc)
	return b


func _build_shop() -> void:
	var v := VBoxContainer.new()
	v.name = "상점"
	tabs.add_child(v)
	var sban := Control.new()   # 상점 주인과 VIP 진행도
	sban.name = "ShopBanner"
	sban.clip_contents = true
	sban.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sban.set_meta("small", 88)
	sban.set_meta("big", 140)
	sban.draw.connect(func(): _shop_draw(sban, sban.size))
	banner_pics.append(sban)
	v.add_child(sban)
	shop_ban = sban
	shop_all = _btn(v, "", _buy_all)
	shop_all.theme_type_variation = "PayButton"
	shop_all.custom_minimum_size.y = 56
	var stb := HBoxContainer.new()   # G-18 — 장르 공통: 상점 맨 위 분류 탭 (누르면 그 분류만)
	stb.add_theme_constant_override("separation", 2)
	page_area.add_child(stb)
	page_area.move_child(stb, tabs.get_index())
	stb.visible = false
	for tn in SHOP_TABS:
		var tbn := _btn(stb, tn, func(): _shop_go(tn))
		tbn.toggle_mode = true
		_flat(tbn)
		tbn.button_pressed = tn == shop_tab
		tbn.set_meta("k", tn)
		tbn.custom_minimum_size.y = 60
		tbn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbn.add_theme_font_size_override("font_size", 18 if Lang.now == "ko" else 15)   # 아홉 칸이 한 줄에
		shop_tab_btns.append(tbn)
	deal_box = VBoxContainer.new()
	v.add_child(deal_box)
	var dlh := HBoxContainer.new()
	deal_box.add_child(dlh)
	for q in [["오늘의 할인 -40%", UiTheme.GOLD], ["세 개 중 하나", UiTheme.TEXT_DIM]]:
		var dll := Label.new()
		dll.text = q[0]
		dll.add_theme_color_override("font_color", q[1])
		dll.add_theme_font_size_override("font_size", 18)
		if deal_box.get_child(0).get_child_count() == 0:
			dll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dlh.add_child(dll)
	var dlg3 := _grid3(deal_box)
	for di in range(3):
		deal_btns.append(_dshop_card(dlg3, UiTheme.GOLD, func():
			_sfx("click")
			var cost: float = Daily.deals(game)[di][2]
			_claim("오늘의 할인", func(): Daily.deal_buy(game, di), Callable(), cost)))
	var dsl := Label.new()   # 일일 상점 (매일 초기화 — 무료 상자 + 다이아 특가)
	dsl.text = "일일 상점"
	dsl.add_theme_color_override("font_color", UiTheme.GOLD)
	dsl.add_theme_font_size_override("font_size", 18)
	var dsh := HBoxContainer.new()   # 제목 오른쪽에 [모두 구매] (길드 상점과 같게)
	v.add_child(dsh)
	dsl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dsh.add_child(dsl)
	dshop_all = _btn(dsh, "", func():
		_sfx("click")
		_claim("일일 상점", func():
			for k in range(Daily.SHOP.size()):
				Daily.shop_buy(game, k), Callable(), Daily.shop_cost(game)))
	dshop_all.custom_minimum_size = Vector2(196, 48)
	dshop_lbl = dsl
	var dsf := _grid3(v)
	for di in range(Daily.SHOP.size()):
		var it: Array = Daily.SHOP[di]
		var free: bool = float(it[1]) == 0.0
		var gold: bool = str(it[2]) == "gold"
		var gcol: Color = Color("4aa8e8") if free else Color("e8b84a") if gold else [Color("e0803a"), Color("8a5be0"), Color("b45be0"), Color("d9c08a"), Color("e0487a")][int(it[2]) % 5]
		var db := _dshop_card(dsf, gcol, func():
			_sfx("click")
			_claim("일일 상점", func(): Daily.shop_buy(game, di)))
		(db.get_meta("pic") as TextureRect).texture = UiTheme.icon("res://assets/icons/%s.png" % (_gem_art(float(it[3])) if free else "cur_gold" if gold else "mat_%d" % it[2]), 110)
		db.icon = null if free else UiTheme.icon("res://assets/icons/cur_gem.png", 26)
		dshop_names.append(db.get_meta("nl"))
		_dshop_name(db.get_meta("nl"), "다이아 %d" % int(it[3]) if free else str(it[0]))
		dshop_btns.append(db)
	dshop_box = dsf
	var pyc := _card(v)   # 월간 누적 결제: 이번 30일 동안 산 만큼 차는 보상 칸
	pay_card = pyc.get_parent()
	pay_label = Label.new()
	pay_label.add_theme_color_override("font_color", UiTheme.GOLD)
	pyc.add_child(pay_label)
	var pyr := HBoxContainer.new()
	pyc.add_child(pyr)
	for pi in range(Packages.PAY.size()):
		var pyb := _btn(pyr, "", func(): _claim("누적 결제 보상", func(): Packages.pay_claim(game)))
		_reward_tile(pyb, 112)
		pay_btns.append(pyb)
	# 재설계 — 분류별 패키지 목록 (구매는 결제창, 결제 0원, 기간 한도)
	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 6)
	v.add_child(sub_row)
	for cat in Packages.CATS:
		var hl := Label.new()
		hl.text = SHOP_NAME.get(cat, cat)
		hl.add_theme_color_override("font_color", UiTheme.GOLD)
		hl.add_theme_font_size_override("font_size", 18)
		v.add_child(hl)
		pkg_heads[cat] = hl
		if cat == "다이아":   # 똑같은 줄 넷 → 그림이 큰 카드 넷
			var gids := Packages.ids(cat)   # 셋, 둘로 나눠 빈칸이 없게
			for part in [gids.slice(0, 3), gids.slice(3)]:
				var gh := HBoxContainer.new()
				gh.add_theme_constant_override("separation", 6)
				v.add_child(gh)
				for gid in part:
					_gem_card(gh, gid)
			continue
		if cat != "추천":   # 똑같은 줄 → 그림이 큰 두 칸 카드
			var g2: Container = _grid3(v)
			if g2 is GridContainer:
				g2.columns = 2
				g2.sort_children.connect(func():   # 홀수로 끝나면 마지막 카드를 넓게
					var vis := g2.get_children().filter(func(x): return x.visible)
					var half: float = (g2.size.x - 6.0) / 2.0
					var duo: Array = vis.slice(0, vis.size() - vis.size() % 2)
					if g2.columns == 2 and duo.all(func(x): return x.get_combined_minimum_size().x <= half):
						for qi in range(duo.size()):
							g2.fit_child_in_rect(duo[qi], Rect2((half + 6.0) * (qi % 2), duo[qi].position.y, half, duo[qi].size.y))
					if g2.columns == 2 and vis.size() % 2 == 1:
						g2.fit_child_in_rect(vis[-1], Rect2(0, vis[-1].position.y, g2.size.x, vis[-1].size.y)))
			else:
				g2.add_theme_constant_override("h_separation", 6)
				g2.add_theme_constant_override("v_separation", 6)
				v.add_child(g2)
			for id in Packages.ids(cat):
				var gp: Control = g2
				if id == "cos_week":   # 입은 모습이 보이게 늘 맨 위 넓은 칸
					gp = VBoxContainer.new()
					g2.get_parent().add_child(gp)
					g2.get_parent().move_child(gp, g2.get_index())
				elif Packages.SUB.has(id):   # 추천 탭과 월간 탭에 함께 보이는 줄
					gp = sub_row
				pkg_rows[id] = _pkg_tile(gp, id, Packages.EXTRA.get(id, {}).size() < 2 and not Packages.SUB.has(id), func(): _buy_package(id))
				pkg_cat[id] = cat
			var svb := _card(g2)   # 상품이 홀수면 빈칸에 다음 입고
			svb.alignment = BoxContainer.ALIGNMENT_CENTER
			var sci := TextureRect.new()   # 글자뿐이라 비어 보이던 칸
			sci.texture = UiTheme.icon("res://assets/art/chest.png", 84)
			sci.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			sci.modulate = Color(0.5, 0.52, 0.75, 0.8)
			svb.add_child(sci)
			var scl := Label.new()
			scl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			scl.add_theme_color_override("font_color", Color("9aa3cc"))
			svb.add_child(scl)
			var sl := Label.new()
			sl.set_meta("cell", scl)
			sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sl.add_theme_color_override("font_color", Color("9aa3cc"))
			v.add_child(sl)
			pkg_soon[cat] = sl
			continue
		for id in Packages.ids(cat):
			var prow := HBoxContainer.new()
			var pc := _card(v)
			pc.add_child(prow)
			if cat == "추천":   # 추천 상품은 금색 틀로 눈에 띄게
				var psb := UiTheme.box(Color("3a2a5c"), UiTheme.GOLD, 12, 2)
				for sd in 4:
					psb.set_content_margin(sd, 12 if sd % 2 == 0 else 8)
				pc.get_parent().add_theme_stylebox_override("panel", psb)
				var rc: Control = pc.get_parent()   # 추천 상품 뒤에 월드 그림
				rc.draw.connect(func():
					var bg := UiTheme.backdrop({"today_deal": 4, "pkg_tier": 2, "pkg_world": game.pool_world()}.get(id, 8))
					rc.set_meta("bg", bg)
					if bg != null:
						var ts := bg.get_size()
						var hh := ts.x * (rc.size.y - 6.0) / (rc.size.x - 6.0)
						rc.draw_texture_rect_region(bg, Rect2(Vector2(3, 3), rc.size - Vector2(6, 6)), Rect2(0, ts.y * 0.42, ts.x, hh), Color(0.6, 0.5, 0.75, 0.75)))
			_pkg_slots(prow, id, cat == "추천")
			var pl := Label.new()
			pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 세로 화면 — 상품 설명이 길면 줄바꿈 (글은 갱신 때 채워져 _fit_portrait 가 못 잡음)
			prow.add_child(pl)
			var bdg := _pkg_value(prow, id)
			prow.add_theme_constant_override("separation", 12)
			var pb := _btn(prow, "₩" + _won(Packages.price(game, id)), func(): _buy_package(id))
			pb.theme_type_variation = "PayButton"
			pb.custom_minimum_size = Vector2(150, 48)
			if cat == "추천":
				pb.custom_minimum_size = Vector2(160, 64)
				pb.add_theme_font_size_override("font_size", 20)
				pl.add_theme_font_size_override("font_size", 19)
				pl.add_theme_constant_override("outline_size", 6)
			pb.set_meta("badge", bdg)
			pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			prow.size_flags_vertical = Control.SIZE_EXPAND_FILL
			pkg_rows[id] = [pc.get_parent(), pl, pb]   # 카드 바깥 틀까지 숨김
			pkg_cat[id] = cat
	var top: Array = [pkg_heads["추천"]] + Packages.ids("추천").map(func(id): return pkg_rows[id][0]) + [sub_row]   # 상점을 열면 추천 상품부터
	for ti in range(top.size()):
		v.move_child(top[ti], sban.get_index() + 1 + ti)
	v.move_child(shop_all, sban.get_index() + 1)
	for id in []:
		var row := HBoxContainer.new()
		_card(v).add_child(row)
		var p: Dictionary = game.products.get(id, {"name": id, "price": 0.0, "diamonds": 0.0})
		var l := Label.new()
		l.text = "%s  V₩%s → 다이아 %s" % [p["name"], NumFmt.korean(p["price"]), NumFmt.korean(p["diamonds"])]
		l.custom_minimum_size = Vector2(520, 0)
		row.add_child(l)
		_btn(row, "구매", func(): game.buy(id, 1); _refresh())
		_btn(row, "최대", func(): game.buy(id, game.max_affordable(id)); _refresh())
	for id in []:
		var p2: Dictionary = game.products.get(id, {"name": id, "price": 0.0})
		var b := _btn(v, "%s  V₩%s" % [p2["name"], NumFmt.korean(p2["price"])], func(): game.buy(id); _refresh())
		shop_buttons[id] = b
	btn_demon = _btn(v, "마왕의 상점 패키지 ₩99,000", func(): _checkout("마왕의 상점 패키지", PlayerGame.DEMON_WON, "아무 효과 없음", func(): game.buy_demon(); _gain_popup("마왕의 상점 패키지", [[["cur_gem"], "0"]]), "", [["cur_gem", "0"]]))
	var gbr := HBoxContainer.new()
	_card(v).add_child(gbr)
	_pic(gbr, UiTheme.icon("res://assets/icons/cur_gold.png", 48), 56)
	var gbl := Label.new()
	gbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gbr.add_child(gbl)
	gold_box_btn = _btn(gbr, "₩" + _won(PlayerGame.GOLD_BOX_WON), _buy_gold_box)
	gold_box_btn.custom_minimum_size = Vector2(150, 48)
	gold_box_btn.set_meta("l", gbl)
	# 그림은 카드 왼쪽에)
	shop_info = Label.new()
	v.add_child(shop_info)
	shop_info.visible = false


# 재설계 — 공통 결제창. 정가를 보여 주고 결제 금액은 Packages.CHECKOUT_MULT 배(0원)
func _checkout(title: String, list_price: float, what: String, on_paid: Callable, id := "", pics := []) -> void:   # pics: 패스처럼 패키지가 아닌 상품의 구성 그림
	var dlg := ConfirmationDialog.new()
	dlg.title = "결제"
	var pay := Packages.pay_amount(list_price)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 10)
	dlg.add_child(cv)
	_pop_scene(cv, Vector2(460, 230), func(ci, sz): _pay_draw(ci, sz, title, _pkg_items(id, true) if id != "" else pics, id))
	if what != "":
		var tl := Label.new()
		tl.text = what
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(tl)
	for t in [["정가", "₩" + _won(list_price), 18, UiTheme.TEXT_DIM], ["결제 금액", _won(pay) + "원", 28, UiTheme.GOLD]]:
		var th := HBoxContainer.new()
		cv.add_child(th)
		for q in range(2):
			var tl := Label.new()
			tl.text = t[q]
			tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL if q == 0 else Control.SIZE_SHRINK_END
			tl.add_theme_font_size_override("font_size", t[2])
			tl.add_theme_color_override("font_color", t[3])
			th.add_child(tl)
			if q == 1 and t[0] == "정가" and pay < list_price:
				tl.draw.connect(func(): tl.draw_line(Vector2(-3, tl.size.y * 0.55), Vector2(tl.size.x + 3, tl.size.y * 0.55), Color("ff6a5a"), 3.0))
	dlg.ok_button_text = "%s원 결제하기" % _won(pay)
	dlg.cancel_button_text = "취소"
	add_child(dlg)
	dlg.confirmed.connect(func():
		dlg.hide()   # 결제창을 먼저 닫아야 보상 창을 띄울 수 있음 (단독 창 하나만)
		Packages.cover(game, list_price)
		on_paid.call()
		_save_soon()
		_sfx("click")
		_refresh()
		dlg.queue_free())
	dlg.canceled.connect(dlg.queue_free)
	dlg.popup_centered()


func _struck(parent: Node, txt: String, fs: int) -> Label:   # 줄을 그어 지운 정가
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	l.draw.connect(func(): l.draw_line(Vector2(-3, l.size.y * 0.55), Vector2(l.size.x + 3, l.size.y * 0.55), Color("ff6a5a"), 3.0))
	parent.add_child(l)
	return l


static func _won(x: float) -> String:   # 결제 금액 표기 — 천 단위 쉼표 (33,000), 0 이면 "0"
	var t := str(int(roundf(x)))
	var out := ""
	while t.length() > 3:
		out = "," + t.right(3) + out
		t = t.left(t.length() - 3)
	return t + out


# 장르 공통 — 상황에 맞는 한정 패키지 팝업 (승급 직후·새 월드·같은 보스에 막힘)
const OFFERS := ["comp_new_1", "season_step_1"]   # 한정 패키지(Packages.LIMITED) 다음에 띄우는 것
var _offers := 0   # 이번에 켠 뒤 저절로 뜬 한정 창 수 (둘째부터는 5분 간격)
var _offer_ms := -999999   # 자동으로 뜨는 패키지 창 사이 45초


# 지금 열려 있는 창이 있는지 (자동 팝업은 다른 창이 없을 때만)
var _pending_reveal := 0   # 띄우지 못한 월드 개방 공개 창


func _modal_open(cuts := true) -> bool:   # cuts: 등장 장면도 셈
	for w in get_children():
		if cuts and w.has_meta("cut"):
			return true
		if w is Window and w.visible:
			return true
	return false


var _back_shown := false   # 복귀 선물이 든 우편을 띄웠는지
var _attend_wait := true
var _enh_led := false   # 저절로 연 강화 화면 (손이 [모두 강화]를 가리킴)
var _enh_wait := false   # 방치 보상을 받음 → 이어지는 창이 끝나면 강화 화면
var _modal_ms := -999999   # 창이 떠 있던 마지막 때
var _hold_t := 0.0   # 창을 보고 있는 시간
var _press_ms := -999999   # 마지막으로 누른 때


func _check_offers(gm) -> void:
	if not _ready_done or (gm.ended and not gm.cutscene_seen):
		return
	if _modal_open():
		_modal_ms = Time.get_ticks_msec()
		return
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Time.get_ticks_msec() - _press_ms < 1500:   # 단추를 연달아 누르는 중에 끼어들지 않게
		return
	if battle_view.in_contest() or battle_view._world_t > 0.0:   # 레이드·탑 전투와 환생·새 월드 연출이 끝난 뒤에
		return
	if Time.get_ticks_msec() - _modal_ms < 300:   # 닫힌 창에 이어 뜨는 보상 창 뒤에 깔리지 않게
		return
	if page_area.visible and page_title.text != HOME_PAGE:
		_enh_wait = false   # 스스로 메뉴를 열었으면 강화 화면으로 데려가지 않음
		return
	if _attend_wait and (gm.quest_idx >= 5 or gm.loops > 0):   # 첫 팀이 싸우는 것을 본 뒤
		_attend_wait = false
		if Daily.attend_ready(gm):
			_attend_popup()
			return
	if not _back_shown and gm.inbox.any(func(m): return m[0] == "복귀 선물"):
		_back_shown = true
		_mail_popup()
		return
	if _enh_wait:
		_enh_wait = false
		if not _tab_hidden.get("장비", false) and gm.quest_idx >= 5 and Enhance.gear_x(gm) >= 1.1:
			_open_enhance()
			_enh_led = true
			return
	var first: bool = gm.day == 1 and gm.quest_idx > 1 and gm.best >= 100 and not gm.daily.has("offer_pkg_newbie") and Packages.can_buy(gm, "pkg_newbie")   # 1-100 뒤 한 번: 값이 0원인 것을 처음 앎
	if not first and (gm.quest_idx < 5 or gm.best < 100) and gm.loops == 0:
		return
	if not first and gm.day == 1 and (gm.max_g < 1500 or int(gm.daily.get("offer_n", 0)) >= 2):   # 첫날은 한창 오르는 때를 지나서, 두 번까지
		return
	if Time.get_ticks_msec() - _offer_ms < (45000 if _offers == 0 else 300000) or gm.daily.has("offer_off"):
		return
	if Time.get_ticks_msec() - _press_ms > 10000:   # 켜 두고 보는 사람의 전투를 덮지 않게, 무언가 누른 뒤에만
		return
	for id: String in ["pkg_newbie"] if first else Packages.LIMITED.keys() + OFFERS:
		var key: String = "offer_" + id + ("" if first else Packages.key_of(gm, id))
		if gm.daily.has(key) or not Packages.can_buy(gm, id):   # 껐다 켜도 같은 날에는 한 번만
			continue
		gm.daily[key] = 1
		if (id == "comp_new_1" and gm.max_g <= Formulas.STAGES) or (id == "season_step_1" and gm.day <= Passes.SEASON_DAYS):
			continue
		var dlg := ConfirmationDialog.new()
		dlg.title = "한정 패키지"
		_offer_ms = Time.get_ticks_msec()
		_offers += 1
		if not first:
			gm.daily["offer_n"] = int(gm.daily.get("offer_n", 0)) + 1
		dlg.title = "한정 패키지" if first or Packages.LIMITED.has(id) else "신규 영웅" if id == "comp_new_1" else "새 시즌"
		var ov := VBoxContainer.new()
		ov.custom_minimum_size.x = 380
		ov.add_theme_constant_override("separation", 10)
		dlg.add_child(ov)
		var ol := Label.new()
		ol.text = gm.products[id]["name"]
		ol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ol.add_theme_font_size_override("font_size", 22)
		ol.add_theme_color_override("font_color", UiTheme.GOLD)
		ol.free()
		_pop_scene(ov, Vector2(540, 250), func(ci, sz): _offer_draw(ci, sz, _pkg_name(id), id))
		_pkg_pics(ov, id)
		var pr := HBoxContainer.new()   # 지운 정가와 실제 값
		pr.alignment = BoxContainer.ALIGNMENT_CENTER
		pr.add_theme_constant_override("separation", 16)
		ov.add_child(pr)
		var won0 := Packages.price(gm, id)
		_struck(pr, "₩" + _won(won0), 22)
		var p0 := Label.new()
		p0.text = _won(Packages.pay_amount(won0)) + "원"
		p0.add_theme_font_size_override("font_size", 34)
		p0.add_theme_color_override("font_color", UiTheme.GOLD)
		pr.add_child(p0)
		var off := CheckBox.new()
		off.text = "오늘 그만 보기"
		off.custom_minimum_size.y = BTN_MIN_H
		off.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		off.toggled.connect(func(on: bool):
			if on:
				gm.daily["offer_off"] = 1
			else:
				gm.daily.erase("offer_off"))
		ov.add_child(off)
		dlg.ok_button_text = "구매"
		dlg.cancel_button_text = "다음에"
		add_child(dlg)
		dlg.confirmed.connect(func(): dlg.queue_free(); _buy_package(id))
		dlg.canceled.connect(dlg.queue_free)
		dlg.popup_centered()
		dlg.get_cancel_button().grab_focus()   # 저절로 뜬 창이라 Space·Enter 가 구매로 이어지지 않게
		return   # 한 번에 하나만


func _perk_draw(ci: CanvasItem, id: String, foot: Vector2, k: float) -> void:   # 영구 상품 그림: 용사가 입은 모습, 배속 화살표, 지운 광고판
	var m := foot - Vector2(0, 72.0 * k)
	var tex := UiTheme.icon("res://assets/art/%s.png" % ("perk_speed" if id == "speed2x" else "perk_ad"), roundi(150 * k))
	ci.set_meta("perk", tex)
	ci.draw_texture_rect(tex, Rect2(m - tex.get_size() / 2.0, tex.get_size()), false)
	if id == "speed2x":
		_pic_text(ci, m + Vector2(34, 66) * k, "x2", roundi(38 * k), Color.WHITE)


func _pay_draw(ci: CanvasItem, sz: Vector2, nm: String, items: Array, id := "") -> void:   # 결제창: 배경, 빛살, 큰 구성품(없으면 상점 주인), 리본 이름
	var bg := UiTheme.backdrop(game.pool_world())
	var kept := [bg]
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.5, 0.45, 0.6))
	var t := Time.get_ticks_msec() / 1000.0
	UiTheme.rays(ci, Vector2(sz.x / 2.0, sz.y * 0.4), sz.x * 0.6, Color(1.0, 0.85, 0.4, 0.7), t)
	if id in PlayerGame.ONE_TIME:   # 입은 모습
		items = []
		_perk_draw(ci, id, Vector2(sz.x / 2.0, sz.y - 58.0), 1.1)
	elif items.is_empty():
		var npc := UiTheme.sprite("npc_shop")
		kept.append(npc)
		var ns := npc.get_size() * (sz.y - 30.0) / npc.get_height()
		ci.draw_texture_rect(npc, Rect2((sz.x - ns.x) / 2.0, 12, ns.x, ns.y), false)
	var step := minf(150.0, sz.x / maxf(items.size(), 1))
	var bw := minf(128.0, step - 8.0)   # 구성품마다 칸
	for i in range(items.size()):
		var tex := UiTheme.icon(_art_path(items[i][0]), int(minf(108.0, bw - 12.0)))
		kept.append(tex)
		var x := sz.x / 2.0 + (i - (items.size() - 1) / 2.0) * step
		var graded: bool = items[i].size() > 2
		var rc: Color = Codex.rarities[items[i][2]]["color"] if graded else UiTheme.GOLD.darkened(0.35)
		ci.draw_style_box(_grade_box(rc) if graded else UiTheme.box(Color("171b30"), rc, 10, 2), Rect2(x - bw / 2.0, 14, bw, 148))
		ci.draw_texture_rect(tex, Rect2(Vector2(x, 76.0 + 4.0 * sin(t * 2.4 + i)) - tex.get_size() / 2.0, tex.get_size()), false)
		var w := get_theme_default_font().get_string_size(Lang.s(items[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		_pic_text(ci, Vector2(x - w / 2.0, 152), items[i][1], 22, Color.WHITE)
		if graded:
			var rn: String = Codex.rarities[items[i][2]]["name"]
			var rnw := get_theme_default_font().get_string_size(Lang.s(rn), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
			ci.draw_style_box(UiTheme.box(rc, rc, 7, 0), Rect2(x - bw / 2.0 - 4.0, 6, rnw + 14.0, 26))
			ci.draw_string(get_theme_default_font(), Vector2(x - bw / 2.0 + 3.0, 26), Lang.s(rn), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("14162a"))
	ci.set_meta("kept", kept)
	var rw := get_theme_default_font().get_string_size(Lang.s(nm), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	UiTheme.ribbon(ci, Vector2(sz.x / 2.0, sz.y - 34.0), minf(maxf(240.0, rw + 60.0), sz.x - 50.0), 44.0, Color("b8322c"))
	_mid_text(ci, sz.y - 26.0, sz.x, nm, 24, Color(1.0, 0.92, 0.6))


static func _hms(n: int) -> String:
	return "%d:%02d:%02d" % [n / 3600, n / 60 % 60, n % 60]


const AD_SEC := 5.0


func _ad(then: Callable) -> void:   # 게임 속 가짜 광고: 끝나고 X 를 누르면 보상. 광고 제거를 사면 나오지 않고, 보던 것도 바로 끝남
	if Ads.skip(game):
		then.call()
		return
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.z_index = 100
	c.set_meta("cut", true)
	c.set_meta("t0", Time.get_ticks_msec())
	var who: Dictionary = Companions.all.pick_random()
	var pic: Texture2D = load(Companions.illust(game, who["id"]))
	var notch := safe_root.offset_top - 12.0   # 카메라 구멍과 아래 제스처 막대만큼
	c.draw.connect(func():
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("0b0d1c"))
		_offer_draw(c, c.size - Vector2(0, 130), who["name"], "", pic)
		c.draw_style_box(UiTheme.box(Color(0, 0, 0, 0.6), Color(0, 0, 0, 0), 8), Rect2(16, 16 + notch, 64, 40))
		_pic_text(c, Vector2(30, 43 + notch), "광고", 20, Color.WHITE))
	var x := _btn(c, "", func(): pass)
	x.name = "x"
	x.custom_minimum_size = Vector2(64, 64)
	x.add_theme_font_size_override("font_size", 26)
	x.add_theme_color_override("font_disabled_color", Color.WHITE)
	x.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	x.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	x.position.y += notch
	var buy := _btn(c, "광고 제거   ₩" + _won(Packages.price(game, "ad_remove")), func(): _buy_package("ad_remove"))
	buy.custom_minimum_size = Vector2(360, 72)
	buy.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 28)
	buy.grow_horizontal = Control.GROW_DIRECTION_BOTH
	buy.position.y += safe_root.offset_bottom + 12.0
	_hl(buy, true)
	add_child(c)
	var done := func():
		if c.is_queued_for_deletion():
			return
		c.remove_meta("cut")
		c.queue_free()
		then.call()
	x.pressed.connect(done)
	var tick := func():
		var s := ceili(AD_SEC - (Time.get_ticks_msec() - int(c.get_meta("t0"))) / 1000.0)
		x.text = str(s) if s > 0 else "X"
		x.disabled = s > 0
		c.queue_redraw()
		if Ads.skip(game) and not _modal_open(false):   # 광고를 보다가 광고 제거를 삼. 구매 완료 창을 닫은 뒤에
			done.call()
	tick.call()
	get_tree().process_frame.connect(tick)
	c.tree_exiting.connect(func(): get_tree().process_frame.disconnect(tick))


func _offer_draw(ci: CanvasItem, sz: Vector2, nm: String, id := "", pic: Texture2D = null) -> void:   # 한정 패키지: 월드 배경, 금빛 빛살, 상점 주인, 리본 이름
	var bg := UiTheme.backdrop(game.pool_world())
	var tex: Texture2D = pic if pic != null else load(Companions.illust(game, Packages.hero_of(game, id))) if id.begins_with("comp_new") or id == "lim_hero" else UiTheme.sprite("npc_shop")   # 영웅 패키지는 그 영웅 그림
	ci.set_meta("kept", [bg, tex])
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.5, 0.45, 0.6))
	var t := Time.get_ticks_msec() / 1000.0
	UiTheme.rays(ci, Vector2(sz.x / 2.0, sz.y * 0.42), sz.x * 0.62, Color(1.0, 0.85, 0.4, 0.7), t)
	var ts := tex.get_size() * minf(sz.x * 0.8 / tex.get_width(), (sz.y - 24.0) / tex.get_height()) * Vector2(1.0, 1.0 + 0.008 * sin(t * 2.2))
	ci.draw_texture_rect(tex, Rect2(sz.x / 2.0 - ts.x / 2.0, sz.y - 16.0 - ts.y, ts.x, ts.y), false)
	var w := get_theme_default_font().get_string_size(Lang.s(nm), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	UiTheme.ribbon(ci, Vector2(sz.x / 2.0, sz.y - 40.0), maxf(260.0, w + 70.0), 48.0, Color("b8322c"))
	_mid_text(ci, sz.y - 31.0, sz.x, nm, 26, Color(1.0, 0.92, 0.6))
	if Packages.LIMITED.has(id):   # 남은 시간
		var lt := _hms(Packages.secs(game, id))
		var lw := get_theme_default_font().get_string_size(Lang.s(lt), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		ci.draw_style_box(UiTheme.box(Color("b8322c"), Color("ffe08a"), 10, 2), Rect2(sz.x - lw - 34.0, 10, lw + 24.0, 38))
		_pic_text(ci, Vector2(sz.x - lw - 22.0, 37), lt, 24, Color.WHITE)


static func _short_pct(x: float) -> String:
	return ("%.0f" % x) if x >= 10.0 else ("%.1f" % x).trim_suffix(".0") if x >= 1.0 else "%.2f" % x


var guide_hand: TextureRect   # 첫 퀘스트 다섯 개 동안 누를 곳을 가리키는 손


const HAND_DAYS := 3   # 손이 나오는 마지막 날


func _hand_target() -> Button:
	if _enh_led and not _modal_open():   # 방치 보상 뒤 저절로 연 강화 화면
		_enh_led = enh_all[0].is_visible_in_tree() and Enhance.any_all(game, 0)
		if _enh_led:
			return enh_all[0]
	if game.loops == 1 and not _modal_open():   # 첫 환생 뒤 열린 특성 화면에서 포인트 쓸 곳
		for tid in PlayerGame.TRAIT_ORDER:
			if game.can_buy_trait(tid):
				return trait_buttons[tid]
		if btn_repeat.is_visible_in_tree() and game.repeat_available():
			return btn_repeat
	if battle_view.in_contest() or _modal_open():
		return null
	if game.day == 1:   # 막 열린 SSR
		for sb in pull_btns:
			if sb[1] == 10 and sb[0].is_visible_in_tree() and _ssr_ten(sb[2]):
				return sb[0]
	var again: bool = game.loops > 1   # 두 번째 환생부터는 자동 환생이 돌아 막혀도 기다리면 됨
	if again:
		var lh := _late_hand()
		if lh != null or game.day > HAND_DAYS:
			return lh
		if game.day > 1:   # 이튿날부터는 가장 큰 두 가지만: 승급, 퀘스트 보상
			if _promo_now():
				return grow_dg_btn if grow_dg_btn.is_visible_in_tree() else menu_btns[MENU_ORDER[0]]
			return quest_btn if Tutorial.quest_ready(game) and quest_btn.is_visible_in_tree() and not event_card.visible else null
	if event_card.visible:   # 돌발 이벤트가 퀘스트 줄을 덮은 동안
		return event_box.find_children("*", "Button", false, false)[0]
	if game.quest_idx in [5, 6] and (Tutorial.quest_ready(game) or Tutorial.quest_def(game)[0] == "dungeon"):   # 첫 던전 소탕까지는 안내 (한 시간 내내 안 끝나던 퀘스트)
		if not Tutorial.quest_ready(game):
			for db in dg_btns:
				if db.is_visible_in_tree() and not db.disabled:
					return db
		return quest_btn
	if game.quest_idx >= 5 and _promo_now():   # 승급은 막히기 전이라도 바로
		return grow_dg_btn if grow_dg_btn.is_visible_in_tree() else menu_btns[MENU_ORDER[0]]
	if game.quest_idx >= 5 and game.loops == 0 and not game.stat_auto and not stat_auto_chk.has_meta("used") and stat_auto_chk.is_visible_in_tree():   # [일괄 강화]를 백 번 누르지 않게
		return stat_auto_chk
	if _boss_easy():
		return boss_btn
	if not again and (_at_wall() or _rebirth_due()) and game.quest_idx >= 5:
		if btn_prestige.is_visible_in_tree() and _rebirth_first() and not _gold_rich():
			return btn_prestige
		if game.gems < 1000.0 and not _gold_rich():
			return btn_prestige if game.marks_preview() >= 3 else _wall_pull(_late_hand())   # 미션과 우편의 다이아
		var go := grow_btn   # [강해지기]가 안 보이면 퀘스트의 [이동]이나 성장 메뉴로, 이미 성장 화면이면 골드 강화나 환생
		if not grow_btn.is_visible_in_tree():
			go = quest_btn if Tutorial.quest_page(game) == "성장" else menu_btns[MENU_ORDER[0]]
			if grow_all_btn.is_visible_in_tree():
				go = grow_all_btn if _gold_rich() else btn_prestige if game.marks_preview() >= 3 else null
		return _wall_pull(go)
	if Tutorial.quest_ready(game):
		return quest_btn
	var here := _late_hand()   # 데려온 화면의 할 일을 마치기 전에 끌고 나오지 않게
	if here != null and (here == miss_all_btn or here in dshop_btns):
		return here
	if game.quest_idx > 1 and (game.gems >= 100 * PlayerGame.PULL_GEMS or Tutorial.quest_def(game)[0] == "pulls") and pull_btns.any(func(q): return q[0].is_visible_in_tree()):   # 소환 화면에서는 살 수 있는 가장 큰 소환
		var big := _wall_pull(null)
		if big != null:
			return big
	if btn_raid.is_visible_in_tree() and Unlocks.raid_cost(game) == 0.0:   # 도전 화면을 열었으면 무료 레이드와 쉬는 원정대까지
		return btn_raid
	if ct["exp"]["hrow"].is_visible_in_tree():
		return ct["exp"]["hrow"].get_child(0)
	var k: String = Tutorial.quest_def(game)[0]
	if k == "dungeon" and dg_all.is_visible_in_tree():   # 칸마다의 단추는 다 돌면 광고로 바뀜
		return dg_all
	if k in ["stage", "kill"]:   # 지켜보는 퀘스트: 막혔을 때만
		if not _at_wall() and _gold_rich():
			return grow_all_btn if grow_all_btn.is_visible_in_tree() else quest_btn
		if game.quest_idx >= 5 and game.gems >= 100 * PlayerGame.PULL_GEMS and game.ratio() < 3.0:   # 몰아치던 돌파가 식었을 때
			return _wall_pull(menu_btns["소환"])
		return _wall_pull(quest_btn) if _at_wall() else page_close_btn if page_area.visible and _closes < 3 else _late_hand() if game.quest_idx >= 20 else null   # 할 일이 없으면 전투로
	if k == "grow" and (Companions.discovered(game) <= 1 or Tutorial.quest_page(game) == "소환"):
		for gb in pull_btns:
			if gb[1] == 10 and gb[0].is_visible_in_tree():
				return gb[0]
	if k == "grow" and comp_ui["auto"].is_visible_in_tree() and comp_ui.get("shows", false):   # 더 센 편성부터
		return comp_ui["auto"]
	if quest_btn.visible and not (k == "upg" and (page_area.visible and page_title.text == HOME_PAGE or game.best_stat() < 0)):   # 살 수 있는 강화가 없으면 가리키지 않음
		return quest_btn
	if k == "pulls":   # 지금 보이는 소환 칸의 [10회]
		for sys in ad_free_buttons:
			if game.quest_idx > 1 and ad_free_buttons[sys].is_visible_in_tree() and Ads.free_pull_ready(game, sys):
				return ad_free_buttons[sys]
		for pb in pull_btns:
			if pb[1] == 10 and pb[0].is_visible_in_tree():
				return pb[0]
	var to: Button = {"upg": grow_all_btn, "raid": btn_raid, "grow": _grow_hand() if Companions.discovered(game) > 1 else comp_ui.get("go")}.get(k)   # 용사뿐이면 소환부터
	return null if to != null and (to.disabled or not to.visible) else to


func _late_hand() -> Button:   # 첫날의 나머지: 쌓인 다이아, 안 받은 미션과 우편 (첫 환생 뒤 손이 바로 사라져 다이아 3만을 쥔 채 멈췄음)
	if game.day > 1:
		return null
	if _boss_easy():
		return boss_btn
	for tid in PlayerGame.TRAIT_ORDER:   # 자동 환생으로 모인 증표
		if game.can_buy_trait(tid):
			return trait_buttons[tid] if trait_buttons[tid].is_visible_in_tree() else menu_btns[MENU_ORDER[0]] if game.loops > 1 else null
	if miss_all_btn.is_visible_in_tree():
		return miss_all_btn if side_dots["일일"].visible and not miss_all_btn.disabled else null
	if game.gems >= 100 * PlayerGame.PULL_GEMS and game.ratio() < 2.0:
		return _wall_pull(menu_btns["소환"])
	for tw in [[btn_tower, game.tower_floor == 0 and Unlocks.tower_can(game)], [ct["hero"]["go"], game.hero_floor == 0 and HeroParty.tower_can(game)]]:   # 아직 안 해 본 두 탑
		if tw[1]:
			for tb: Button in [tw[0]] + head_tabs.get_children().filter(func(x): return x.text == "도전") + [menu_btns["모험"]]:
				if tb.is_visible_in_tree():
					return tb
	if side_dots["일일"].visible and game.quest_idx >= _seen.get("일일", -99) + 40 and side_btns["일일"].is_visible_in_tree():
		return side_btns["일일"]
	if game.quest_idx >= 20 and not _tab_hidden.get("상점", false):   # 하루 한 번 무료 상자
		for di in range(dshop_btns.size()):
			if float(Daily.shop_item(game, di)[1]) == 0.0 and not Daily.shop_bought(game, di):
				if dshop_btns[di].is_visible_in_tree():
					return dshop_btns[di]
				if not (page_area.visible and page_title.text == "상점"):
					return menu_btns["상점"]
	if gift_btn.is_visible_in_tree() and Daily.gift_wait(game) == 0.0:
		return gift_btn
	return mail_btn if mail_dot.visible and game.quest_idx >= _seen.get("우편", -99) + 40 and mail_btn.is_visible_in_tree() else null


func _ssr_ten(s: int) -> bool:   # 10회 안에 SSR 이 확정
	return game.pull_n(s, 10) >= 10 and game.pity_left(s, 1) in range(1, 11)


func _boss_easy() -> bool:   # 자동 도전을 꺼 둔 채 이길 수 있는 보스 앞에 멈춰 있음
	return boss_btn.is_visible_in_tree() and not boss_btn.disabled and game.ratio() >= 1.5


func _grow_hand() -> Button:   # 강화 퀘스트가 데려간 화면에서 누를 [모두 강화], 다른 탭이면 그 탭
	var at := Tutorial.grow_at(game)
	if at.is_empty():
		return null
	var tab: Button = enh_titles[at[0]] if at[1] == 1 else enh_titles[at[0]].get_parent().get_child(0)
	var b: Button = enh_all[at[0]] if at[1] == 1 else comp_ui["up"] if at[0] == Companions.SYS else codex_ui[at[0]]["up"]
	return tab if not b.is_visible_in_tree() and tab.is_visible_in_tree() else b


func _gold_rich() -> bool:   # 능력치를 여덟 번쯤 올릴 골드 (한 번 값마다 손이 깜빡이지 않게)
	var i := game.best_stat()
	return not game.stat_auto and i >= 0 and game.gold >= 8.0 * game.stat_cost(i)


func _promo_now() -> bool:   # 승급하거나 승급 던전에 갈 수 있음
	return game.can_promote() or (game.dungeon_available() and game.best >= (game.tier + 1) * CheatModel.ZONE)


func _wall_pull(go: Button) -> Button:   # 막혔을 때 소환 화면이면 지금 살 수 있는 가장 큰 소환, 아니면 go
	if grow_dg_btn.is_visible_in_tree() and _promo_now():
		return grow_dg_btn
	if dg_all.is_visible_in_tree() and not dg_all.disabled:
		return dg_all
	for lb in sumlv_btns.values():   # 소환 확률이 오르는 레벨 업부터
		if lb.is_visible_in_tree() and not lb.disabled:
			return lb
	for ub: Button in [codex_btn, comp_ui["up"]] + enh_all.values() + codex_ui.values().map(func(u): return u.get("up", codex_btn)):   # [강해지는 방법]이 데려간 화면의 금색 단추
		if ub.is_visible_in_tree() and not ub.disabled and ub.get_meta("hl", false):
			return ub
	for sys in ad_free_buttons:
		if ad_free_buttons[sys].is_visible_in_tree() and (game.gems >= 1000.0 or game.tk[sys] >= 10):
			if Ads.free_pull_ready(game, sys):
				return ad_free_buttons[sys]
			if game.tk[sys] < 10 and _weak_system() != sys:
				return summon_tabs[SUMMON_ORDER.find(_weak_system())]
	for n in [100, 1, 10]:   # 100회가 안 되면 [최대](1). 막힐 때마다 10회씩 되풀이하지 않게
		for pb in pull_btns:
			if mini(pb[1], 100) == n and not (n == 100 and game.tk[pb[2]] > 100) and pb[0].is_visible_in_tree() and (game.pull_max(pb[2]) >= 20 if n == 1 else game.pull_n(pb[2], pb[1]) >= pb[1]) and (n > 1 or pb[0].has_meta("all")):
				return pb[0]
	if game.gems < 1000.0 and grow_all_btn.is_visible_in_tree() and _gold_rich():   # 다이아를 다 썼으면 모인 골드
		return grow_all_btn
	return go


func _hand_tick() -> void:
	var b: Button = _hand_target()
	if guide_hand == null:
		if b == null:
			return
		guide_hand = TextureRect.new()
		guide_hand.texture = UiTheme.icon("res://assets/art/hand.png", 64)
		guide_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
		guide_hand.z_index = 30
		guide_hand.rotation = -0.35
		add_child(guide_hand)
	guide_hand.visible = not (sleep_layer != null and sleep_layer.visible) and b != null and not b.disabled and b.is_visible_in_tree()
	if guide_hand.visible:
		guide_hand.global_position = b.global_position + b.size * (Vector2(0.66, 0.3) if b.size.x > 300.0 else Vector2(0.4, 0.4) if b in menu_btns.values() else Vector2(0.62, 0.86)) + Vector2(0, 5.0 + 5.0 * sin(Time.get_ticks_msec() * 0.007))
		guide_hand.global_position.x = minf(guide_hand.global_position.x, global_position.x + size.x - 80.0)   # 화면 밖으로 잘리지 않게
		guide_hand.global_position.y = minf(guide_hand.global_position.y, global_position.y + size.y - 76.0 + 5.0 * sin(Time.get_ticks_msec() * 0.007))   # 맨 아래 메뉴를 가리킬 때 화면 밖으로 잘리지 않게
		var side: bool = b == quest_btn and page_area.visible   # 왼쪽 위 판에서는 글을 가리지 않게 아래에서
		guide_hand.pivot_offset = Vector2(32, 32) if side else Vector2.ZERO
		guide_hand.rotation = 1.4 if side else -0.35
		if side:
			var sx: float = quest_gem.global_position.x - b.global_position.x if quest_gem.visible else 0.0
			guide_hand.position = b.global_position - global_position + Vector2(sx - 68.0 - 5.0 * sin(Time.get_ticks_msec() * 0.007), b.size.y / 2.0 - 32.0)


func _menu_key(title: String) -> String:   # 묶음 안 페이지(던전 등)는 묶음 이름으로
	if Packages.MENU_PKG.has(title):
		return title
	for gnm in GROUPS:
		if GROUPS[gnm].has(title):
			return gnm
	return ""


# 패키지 구성품을 [그림 + 수량] 칸으로 (상점 줄·메뉴 패키지 창 공용)
const PKG_ART := {"speed2x": "tab_설정", "ad_remove": "tab_이벤트"}

func _pkg_value(parent: Node, id: String) -> Control:   # 어느 상품이 이득인지 (장르 공통 "효율 n%" 표시)
	var n := Packages.value(game, id)
	if n < 150 and id != "pig" and not Packages.EXTRA.get(id, {}).has("enh"):   # 저금통은 쌓이는 대로 값이 바뀜
		return null
	var pc := PanelContainer.new()
	pc.visible = n >= 150
	var sb := UiTheme.box(Color("d8342c") if n >= 300 else Color("e07a1f"), Color("ffe08a"), 10, 2)
	sb.set_content_margin_all(5)
	pc.add_theme_stylebox_override("panel", sb)
	pc.custom_minimum_size.x = 72
	pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -4)
	pc.add_child(v)
	for tx in [["효율", 16], ["%d%%" % n, 22]]:
		var l := Label.new()
		l.text = tx[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", tx[1])
		v.add_child(l)
	pc.set_meta("faces", v.get_children())
	return pc


func _value_face(pc: Control, id: String) -> void:   # 강화 재료가 든 상품은 오르는 전투력, 나머지는 다이아 효율
	var x := Enhance.power(game, Packages.EXTRA[id]["enh"]) if Packages.EXTRA.get(id, {}).has("enh") else 1.0
	var n := Packages.value(game, id)
	var f: Array = pc.get_meta("faces")
	f[0].text = "전투력" if x >= 1.01 else "효율"
	f[1].text = "%d%%" % n if x < 1.01 else "x%.1f" % x if x >= 2.0 else "+%d%%" % roundi((x - 1.0) * 100.0)
	pc.visible = x >= 1.01 or n >= 150


func _grid3(parent: Node) -> GridContainer:   # 화면 폭을 똑같이 나누는 세 칸
	var g3 := GridContainer.new()
	g3.columns = 3
	g3.add_theme_constant_override("h_separation", 6)
	g3.add_theme_constant_override("v_separation", 6)
	if parent != null:
		parent.add_child(g3)
	return g3


func _gem_art(n: float) -> String:   # 다이아 양에 맞는 그림 (tools/gen_gem_packs.py)
	return "gem_pack_%d" % (1 + [2000.0, 20000.0, 50000.0, 100000.0].filter(func(x): return n >= x).size())


func _shop_free(deal := false) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if dshop_btns[0].is_visible_in_tree() and (deal or not shop_all.visible):   # 전체 구매가 있으면 맨 위의 VIP 띠부터
		(_find_page("상점") as ScrollContainer).ensure_control_visible(dshop_btns[0])
		if Daily.deal_open(game):
			(_find_page("상점") as ScrollContainer).scroll_vertical = int(deal_box.position.y)


func _shop_go(tab: String) -> void:   # 상점 탭 고르기
	shop_tab = tab
	(_find_page("상점") as ScrollContainer).scroll_vertical = 0
	for b in shop_tab_btns:
		b.button_pressed = b.get_meta("k") == tab
	_refresh()


func _pkg_tile(parent: Node, id: String, big: bool, buy: Callable) -> Array:   # 배경 위 구성품, 이름·한도, 값 [카드, 글, 버튼]
	var cv := _card(parent)
	var box: Control = cv.get_parent()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if Packages.price(game, id) >= BIG_WON:   # 비싼 상품은 금테
		var gsb: StyleBox = UiTheme.box(Color("3a2a5c"), UiTheme.GOLD, 12, 3)
		for sd in 4:
			gsb.set_content_margin(sd, box.get_theme_stylebox("panel").get_margin(sd))
		box.add_theme_stylebox_override("panel", gsb)
	var world := 1 + Packages.ids(Packages.CATALOG[id][0]).find(id) % 10
	var pics := HBoxContainer.new()
	pics.alignment = BoxContainer.ALIGNMENT_CENTER if (big and _pkg_items(id).size() < 2) or Packages.value(game, id) < 150 and not Packages.EXTRA.get(id, {}).has("enh") else BoxContainer.ALIGNMENT_BEGIN
	pics.custom_minimum_size.y = 92
	cv.add_child(pics)
	box.set_meta("pics", pics)
	if id in PlayerGame.ONE_TIME:
		pics.custom_minimum_size.y = 150
	else:
		if id == "cos_week":   # 입은 모습을 크게
			pics.custom_minimum_size.y = 150
			pics.alignment = BoxContainer.ALIGNMENT_BEGIN
		_pkg_slots(pics, id, big)
	box.draw.connect(func():
		if not pics.visible:   # 다 산 칸은 그림을 접음
			return
		var bg := UiTheme.backdrop(world)
		box.set_meta("bg", bg)
		var r := Rect2(4, 4, box.size.x - 8, pics.position.y + pics.size.y + 8)
		var ts := bg.get_size()
		var ww := minf(ts.x, ts.y * r.size.x / r.size.y)
		var hh := ww * r.size.y / r.size.x
		box.draw_texture_rect_region(bg, r, Rect2((ts.x - ww) / 2.0, minf(ts.y * 0.45, ts.y - hh), ww, hh), Color(0.7, 0.65, 0.85))
		if id == "cos_week" and _cos_id() != "":
			var ct: Texture2D = load("res://assets/art/comp_%s_cos.png" % _cos_id())
			box.set_meta("cos", ct)
			var cs := ct.get_size()
			var cw := r.size.y * 1.25
			box.draw_texture_rect_region(ct, Rect2(r.end.x - cw - 90.0, r.position.y, cw, r.size.y), Rect2(0, 0, cs.x, cs.x * r.size.y / cw))
		if id in PlayerGame.ONE_TIME:
			_perk_draw(box, id, Vector2(box.size.x / 2.0, pics.position.y + pics.size.y + 2.0), 0.95 * minf(pics.size.y / 150.0, 1.5)))
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cv.add_child(l)
	var pb := _btn(cv, "", buy)
	pb.theme_type_variation = "PayButton"
	pb.custom_minimum_size.y = 48
	var bdg := _pkg_value(box, id)
	if bdg != null:
		bdg.size_flags_horizontal = Control.SIZE_SHRINK_END
		bdg.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		bdg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pb.set_meta("badge", bdg)
	return [box, l, pb]


func _gem_card(parent: Node, id: String) -> void:   # 그림, 양, 값
	var cv := _card(parent)
	var box: Control = cv.get_parent()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var n: float = game.products[id]["diamonds"] * Packages.GEM_MULT
	var ic := TextureRect.new()
	ic.texture = UiTheme.icon("res://assets/icons/%s.png" % _gem_art(n), 124)
	ic.custom_minimum_size.y = 78
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.set_meta("small", 78)
	ic.set_meta("big", 124)
	banner_pics.append(ic)
	cv.add_child(ic)
	var al := Label.new()
	al.text = NumFmt.korean(n)
	al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	al.add_theme_font_size_override("font_size", 22)
	cv.add_child(al)
	var pl := Label.new()   # 첫 구매 2배
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pl.add_theme_font_size_override("font_size", 18)
	pl.add_theme_color_override("font_color", UiTheme.GOLD)
	cv.add_child(pl)
	var pb := _btn(cv, "", func(): _buy_package(id))
	pb.custom_minimum_size.y = 48
	pb.theme_type_variation = "PayButton"
	pkg_rows[id] = [box, pl, pb]
	pkg_cat[id] = "다이아"


static func _art_path(n: String) -> String:   # 아이콘 이름이나 그림 경로
	return n if n.begins_with("res://") else "res://assets/icons/%s.png" % n


func _pkg_name(id: String) -> String:   # 시즌 상품은 지금 시즌 이름으로
	if id == "lim_hero":
		return "%s %s 기념" % [_comp_short(Packages.hero_of(game, id)), "별 상승" if Companions.star(game, Packages.hero_of(game, id)) > 0 else "영입"]
	if id == "cos_week" and _cos_id() != "":
		return "%s  %s" % [_comp_short(_cos_id()), Companions.info(_cos_id())["costume"]]
	return str(game.products[id]["name"]).replace("시즌", Passes.theme(Passes.season_of(game)))


func _cos_id() -> String:   # 코스튬 패키지의 영웅 (이번 주에 샀으면 산 것)
	return Packages.last_cos if Packages.last_cos != "" and Packages.left(game, "cos_week") <= 0 else Packages.costume_of(game)


func _pkg_extra(id: String) -> Array:   # 확정 카드, 강화 재료, 신규 영웅 [[그림, 글]]
	var ex: Dictionary = Packages.EXTRA.get(id, {})
	var out := []
	if ex.has("tk"):
		out.append(["tk_all", "각 %d" % ex["tk"][1]] if ex["tk"][0] < 0 else ["tk_%d" % ex["tk"][0], "%d장" % ex["tk"][1]])
	if ex.has("pick"):
		out.append(["sys_%d" % Packages.pick_sys(game, id), "확정 %d" % int(ex["pick"][1]), Codex.rarity_of_grade(maxi(game.pool_top() - 1, 0))])
	for e in ex.get("enh", []):
		out.append(["sys_%d" % e[0] if e[0] >= 0 else "tab_강화", "%s %d회" % [Enhance.TRACKS[e[1]], e[2]]])
	if ex.has("costume"):
		var cid := _cos_id()
		if cid != "":
			out.append(["res://assets/art/face_comp_%s_cos.png" % cid, "코스튬", int(Companions.info(cid)["rarity"])])
	if ex.has("hero"):
		out.append([Companions.face(game, Packages.hero_of(game, id)), "확정 %d" % int(ex["hero"]), int(Companions.info(Packages.hero_of(game, id))["rarity"])])
	return out


func _pkg_items(id: String, big := false) -> Array:   # _pkg_slots 에서 떼어 냄 [[그림, 글]]
	var items := []
	var dia := Packages.gems_in(game, id)
	if game.is_diamond_product(id) and not game.pkg_buys.has(id):
		dia *= 2.0
	if id in PlayerGame.ONE_TIME:
		items.append([PKG_ART[id], "영구"])
	elif dia > 0.0:
		items.append([_gem_art(dia), ("%s~%s" % [NumFmt.korean(dia * Packages.LUCKY[id][2]), NumFmt.korean(dia * Packages.LUCKY[id][1])]) if Packages.LUCKY.has(id) else NumFmt.korean(dia)])
	if id == "pig":
		items.append(["res://assets/art/pig.png", NumFmt.korean(floorf(game.pig))])
	if Packages.SUB.has(id):
		items.append(["cur_gem", "매일 %s" % NumFmt.korean(Packages.SUB[id])])
		items.append(Packages.SUB_PERK[id])
	var ex: Dictionary = Packages.EXTRA.get(id, {})
	if ex.has("gold_h"):
		items.append(["cur_gold", "%d시간" % int(ex["gold_h"])])
	if ex.has("stone_days"):
		items.append(["cur_stone", str(CheatModel.stone_per_day(game.tier) * int(ex["stone_days"]))])
	items += _pkg_extra(id)
	if id.begins_with("comp_new_") and not ex.has("hero"):   # 마지막 단계에 나오는 영웅을 미리 보여 줌
		items.append([Companions.face(game, Packages.featured(game)), "5단계", int(Companions.info(Packages.featured(game))["rarity"])])
	return items


func _pkg_slots(parent: Node, id: String, big := false) -> void:   # big: 추천 상품은 그림을 크게
	var items := _pkg_items(id, big)
	for it in items:
		var pc := PanelContainer.new()
		var psb := UiTheme.box(Color("171b30"), UiTheme.GOLD.darkened(0.35), 8, 2)
		if items.size() > 2:
			psb.content_margin_left = 4
			psb.content_margin_right = 4
		pc.add_theme_stylebox_override("panel", psb)
		pc.custom_minimum_size = Vector2((110 if items.size() != 2 else 100) if big else 80 if items.size() < 3 else 62, 0)
		pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		parent.add_child(pc)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 0)
		pc.add_child(cv)
		if it.size() > 2:
			_rar_mark(pc, it[2])
			(pc.get_theme_stylebox("panel") as StyleBox).set_content_margin_all(5)
			if str(it[0]).begins_with("sys_"):   # 확정권은 월드가 열리면 등급이 오름
				pc.add_to_group("pkg_pick")
		var ic := TextureRect.new()
		ic.texture = UiTheme.icon(_art_path(it[0]), 72 if id == "pig" else 66 if big else 50)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		cv.add_child(ic)
		var l := Label.new()
		l.text = it[1]
		if it[0] == "cur_stone":   # 승급하면 늘어나므로 다시 적음
			l.set_meta("pkg", id)
			l.add_to_group("pkg_stone")
		if id == "pig":   # 소환할 때마다 늘어나므로 다시 적음
			l.add_to_group("pkg_pig")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 18 if items.size() < 3 else 16)   # 셋이면 효율 딱지에 닿지 않게
		cv.add_child(l)


func _pkg_pics(parent: Node, id: String) -> void:   # 구성품 그림 칸을 가운데에 (결제창·한정 패키지 창)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	parent.add_child(h)
	_pkg_slots(h, id, true)
	_pkg_value(h, id)


func _pkg_note(id: String) -> String:   # 그림 칸으로 못 보여 주는 것만
	if Packages.LUCKY.has(id):
		var lk: Array = Packages.LUCKY[id]   # 소환 패키지 창이 화면보다 넓어져 두 줄로
		var lb: float = game.products[id]["diamonds"] * Packages.GEM_MULT
		return "%s  %d%%\n%s~%s  %d%%" % [NumFmt.korean(lb * lk[1]), roundi(lk[0] * 100.0), NumFmt.korean(lb * lk[2]), NumFmt.korean(lb * lk[3]), roundi((1.0 - lk[0]) * 100.0)]
	if id == "pig":
		return "가득 참" if game.pig >= Packages.PIG_CAP else "%s / %s" % [NumFmt.korean(floorf(game.pig)), NumFmt.korean(Packages.PIG_CAP)]
	if id == "comp_star" or id == "comp_new_5":   # 누구인지
		return Companions.info(Packages.featured(game))["name"]
	if id == "pkg_newbie":
		return "%d일 남음" % (8 - game.day)
	if id in PlayerGame.ONE_TIME:
		return {"speed2x": "전투 속도 2배", "ad_remove": "광고 없음, 공격 x1.5\n방치·출석 보상 2배"}[id]
	return "첫 구매 2배" if game.is_diamond_product(id) and not game.pkg_buys.has(id) else ""


func _pkg_owned(gm: PlayerGame, id: String) -> bool:
	return id in PlayerGame.ONE_TIME and gm.owned[id]


func _pkg_text(id: String) -> String:   # 이름 / 한도 + 그림으로 못 보여 주는 것
	var note := ""
	if Packages.next(id) != "" or Packages.prev(id) != "":   # 단계 상품은 몇 단계까지 있는지
		var last := id
		while Packages.next(last) != "":
			last = Packages.next(last)
		var fnm: String = "\n" + _pkg_note(id) if id == "comp_new_5" else ""
		return "%s\n%s / %s%s" % [_pkg_name(id), id.get_slice("_", id.count("_")), last.get_slice("_", last.count("_")), fnm]
	if Packages.LIMITED.has(id):
		return "%s\n%s%s" % [_pkg_name(id), _hms(Packages.secs(game, id)), "  ·  %d/%d" % [Packages.left(game, id), Packages.CATALOG[id][1]] if Packages.CATALOG[id][1] > 1 else ""]
	if Packages.LUCKY.has(id) or id in ["comp_star", "pig"]:
		note = "\n" + _pkg_note(id)
	elif id in PlayerGame.ONE_TIME or id == "pkg_newbie":
		note = _pkg_note(id)
		note = "\n" + note if note != "" else ""
	elif game.is_diamond_product(id) and not game.pkg_buys.has(id):
		note = "  ·  첫 구매 2배!"
	if Packages.CATALOG[id][2] == "once":   # 한 번 사는 상품은 "계정 한도 0/1" 이 필요 없음
		return str(game.products[id]["name"]) + note
	return "%s\n%s %d/%d%s" % [_pkg_name(id), Packages.PERIOD_NAME[Packages.CATALOG[id][2]], Packages.left(game, id), Packages.CATALOG[id][1], note]


func _vip_popup() -> void:   # VIP 단계마다 선물과 혜택
	var dlg := AcceptDialog.new()
	dlg.title = "VIP"
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	dlg.add_child(vb)
	_pop_scene(vb, Vector2(630, 180), func(ci, sz): _shop_draw(ci, sz))
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	vb.add_child(g)
	var lv := game.vip_level()
	for n in range(1, 16):
		var got := n <= game.vip_gift
		var open := n <= lv and not got
		var pc := PanelContainer.new()
		pc.custom_minimum_size = Vector2(121, 132)
		pc.add_theme_stylebox_override("panel", UiTheme.box(Color("34407e") if open else Color("2a3350"), UiTheme.GOLD if open or n == lv else Color(1, 1, 1, 0.15), 10, 2))
		pc.modulate = Color(0.65, 0.65, 0.72) if got else Color.WHITE
		g.add_child(pc)
		var tv := VBoxContainer.new()
		pc.add_child(tv)
		for q in [["VIP %d" % n, 19, UiTheme.GOLD], ["받음" if got else NumFmt.korean(PlayerGame.VIP_GIFT[n - 1]), 18, Color.WHITE], [PlayerGame.vip_text(n), 15, Color("7dff8a")]]:
			if q[0] == "":
				continue
			var l := Label.new()
			l.text = q[0]
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.add_theme_font_size_override("font_size", q[1])
			l.add_theme_color_override("font_color", q[2])
			l.add_theme_constant_override("line_spacing", -4)
			tv.add_child(l)
		var ic := TextureRect.new()
		ic.texture = _rw_icon(PlayerGame.VIP_GIFT[n - 1], 38)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		tv.add_child(ic)
		tv.move_child(ic, 1)
	var can := lv > game.vip_gift
	dlg.ok_button_text = "모두 받기" if can else "닫기"
	if can:
		dlg.confirmed.connect(func(): _claim.call_deferred("VIP 선물", func(): game.vip_claim()))
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _menu_packages() -> void:   # 이 메뉴용 패키지 창 — 줄마다 구매 버튼 → 결제창
	var key := _menu_key(page_title.text)
	var dlg := AcceptDialog.new()
	dlg.title = "%s 패키지" % (key if key != "" else "추천")
	dlg.ok_button_text = "닫기"
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(620, 0)
	dlg.add_child(vb)
	var pids: Array = Packages.MENU_PKG.get(key, ["today_deal", "daily", "weekly"]).filter(func(q): return Packages.shown(game, q))
	pids = pids.filter(func(q): return Packages.can_buy(game, q)) + pids.filter(func(q): return not Packages.can_buy(game, q))   # 살 수 있는 것부터
	var hb: HBoxContainer
	for i in range(pids.size()):
		if i % (2 if pids.size() == 4 else 3) == 0:   # 셋씩 (넷이면 둘씩)
			hb = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 6)
			vb.add_child(hb)
		var id: String = pids[i]
		var r := _pkg_tile(hb, id, false, func():
			dlg.hide()
			_buy_package(id))
		var rp: HBoxContainer = r[0].get_meta("pics")
		rp.custom_minimum_size.y = 144
		rp.alignment = BoxContainer.ALIGNMENT_CENTER
		for sl in rp.get_children():
			sl.size_flags_vertical = Control.SIZE_SHRINK_END
		r[1].autowrap_mode = TextServer.AUTOWRAP_OFF   # 창 안의 줄바꿈 글은 창을 길게 늘림
		r[1].text = _pkg_text(id)
		var ok := Packages.can_buy(game, id)
		r[2].text = "₩" + _won(Packages.price(game, id)) if ok or id == "pig" and Packages.left(game, id) > 0 else "보유 중" if id in PlayerGame.ONE_TIME else "%d일 남음" % int(game.subs[id]) if Packages.subbed(game, id) else Packages.again(game, id).replace("내일", "내일 다시")
		r[2].disabled = not ok
		_hl(r[2], ok and i == 0)
		if not ok:
			r[0].modulate = Color(0.75, 0.75, 0.82)
			if r[2].has_meta("badge"):
				r[2].get_meta("badge").visible = false
	add_child(dlg)
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	dlg.popup_centered()


func _cos_popup() -> void:   # 코스튬 패키지: 받을 영웅 고르기 (편성 중인 쪽부터 여덟)
	var dlg := AcceptDialog.new()
	dlg.title = "코스튬 선택"
	dlg.ok_button_text = "닫기"
	var gr := GridContainer.new()
	gr.columns = 4
	dlg.add_child(gr)
	for id in Packages.costumes(game).slice(0, 8):
		var b := _btn(gr, _comp_short(id), func():
			Packages.cos_pick = id
			dlg.hide()
			_buy_package("cos_week", true))
		_tile(b, Vector2(152, 262), 210)
		b.icon = UiTheme.icon("res://assets/art/comp_%s_cos.png" % id, 210)
		_tile_look(b, Companions.color(id), true)
		b.add_theme_color_override("icon_normal_color", Color.WHITE)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _buy_package(id: String, picked := false) -> void:   # 패키지 → 결제창 → 구매
	if not Packages.can_buy(game, id):
		return
	if id == "cos_week" and not picked and Packages.costumes(game).size() > 1:
		_cos_popup()
		return
	var nm := _pkg_name(id)
	_checkout(nm, Packages.price(game, id), _pkg_note(id), func():
		var g0: float = game.gold
		var s0: int = game.stones
		var c0 := game.cp()
		var hero_new: String = Packages.hero_of(game, id) if Packages.EXTRA.get(id, {}).has("hero") and not Companions.owned(game, Packages.hero_of(game, id)) else ""
		var got := Packages.purchase(game, id)
		if got < 0.0:   # 결제 창을 보는 사이 한정 시간이 끝남
			battle_view.flash("판매 종료")
			return
		var cf := Companions.sync(game)   # 확정권에서 나온 것
		var won: Array = Companions.last_gain.keys().map(func(q): return [Companions.face(game, q), "조각 %d" % Companions.last_shard[q] if not cf.has(q) else "NEW", int(Companions.info(q)["rarity"])])
		var xf := Codex.sync(game)
		won += Codex.last_gain.keys().map(func(q): return [Codex.icon(q), "NEW" if xf.has(q) else "x%d" % int(Codex.last_gain[q]), int(Codex.item(q)["rarity"])])
		var gd := game.gold - g0
		var sd := game.stones - s0
		if Packages.LUCKY.has(id):   # 상자를 여는 연출, 대박이면 무지개까지 올라감
			var big_win: bool = got > game.products[id]["diamonds"] * Packages.LUCKY[id][3] * Packages.GEM_MULT * 1.01
			await _summon_burst(Codex.rarities[5 if big_win else 1]["color"], 5 if big_win else 1, false)
			nm = "대박  %d배" % int(Packages.LUCKY[id][1]) if big_win else nm
		if hero_new != "":
			await _comp_cut(hero_new)
		elif Packages.price(game, id) >= BIG_WON:
			var top := 5 if Packages.price(game, id) >= 99000.0 else 4
			await _summon_burst(Codex.rarities[top]["color"], top, false)
		await _new_cuts([{"system": Companions.SYS, "new_items": cf}, {"system": 0, "new_items": xf}])
		_reward_popup(nm, got, gd, sd, id, won, _cp_card(c0, 1.01)), id)


func _bundle_won(bun: Array) -> float:
	return bun.reduce(func(a, b): return a + Packages.price(game, b[0]) * b[1], 0.0)


func _shop_bundle() -> Array:   # 보고 있는 탭의 상품. 추천 탭에서는 한 번이라도 산 뒤부터 상점 전체
	if shop_tab == "한정" or shop_tab == "추천" and game.spent_total <= 0.0:
		return []
	return Packages.bundle(game, Packages.CATS.filter(func(c): return not c in ["한정", "영구"]) if shop_tab == "추천" else SHOP_TABS[shop_tab])


func _buy_all() -> void:   # 보고 있는 탭을 한 번에. 보상도 한 창에 합침
	var bun := _shop_bundle()
	var total := _bundle_won(bun)
	var pics := []
	var dia: float = bun.reduce(func(a, b): return a + Packages.gems_in(game, b[0]) * b[1], 0.0)
	if dia > 0.0:
		pics.append([_gem_art(dia), NumFmt.korean(dia)])
	var tks: int = bun.reduce(func(a, b): return a + Packages.tk_sys(b[0]).size() * int(Packages.EXTRA.get(b[0], {}).get("tk", [0, 0])[1]) * b[1], 0)
	if tks > 0:
		pics.append(["tk_all", "%d장" % tks])
	if bun.any(func(b): return Packages.EXTRA.get(b[0], {}).has("enh")):
		pics.append(["tab_강화", "강화 재료"])
	for b in bun:
		if Packages.EXTRA.get(b[0], {}).has("hero"):
			pics.append([Companions.face(game, Packages.hero_of(game, b[0])), "확정", int(Companions.info(Packages.hero_of(game, b[0]))["rarity"])])
			break
	_checkout("모두 구매", total, "%d개" % bun.reduce(func(a, b): return a + b[1], 0), _buy_bundle.bind(bun, total), "", pics)


func _buy_bundle(bun: Array, total: float) -> void:
	var was := [game.gold, game.stones, game.cp(), game.tk.duplicate(), game.item_tickets.size()]
	var gems := 0.0
	var sums := {}   # [종류, 트랙] 이나 ["hero", 영웅] → 횟수
	var won := []
	var hero_new := ""
	var cf := []   # 다음 상품을 사는 동안 도감에 들어가 버리므로 하나 살 때마다 셈
	var xf := []
	var cg := {}
	var xg := {}
	for b in bun:
		var ex: Dictionary = Packages.EXTRA.get(b[0], {})
		var hid: String = Packages.hero_of(game, b[0]) if ex.has("hero") else ""
		if hid != "" and not Companions.owned(game, hid):
			hero_new = hid
		var rows := _pkg_extra(b[0]) if ex.has("costume") else []
		var n := 0
		var up0: Array = ex.get("enh", []).map(func(e): return (PlayerGame.SYS if e[0] < 0 else [e[0]]).map(func(s): return Enhance.steps(game, s, e[1])))   # 사기 전 가진 재료로 오를 단계
		while n < b[1]:
			var got := Packages.purchase(game, b[0])
			if got < 0.0:
				break
			gems += got
			n += 1
			cf += Companions.sync(game)
			for q in Companions.last_gain:
				cg[q] = int(cg.get(q, 0)) + int(Companions.last_shard[q])
			xf += Codex.sync(game)
			for q in Codex.last_gain:
				xg[q] = int(xg.get(q, 0)) + int(Codex.last_gain[q])
		if n > 0:
			won += rows
			if hid != "":
				sums[["hero", hid]] = int(sums.get(["hero", hid], 0)) + n * int(ex["hero"])
			for i in range(up0.size()):   # 실제로 는 단계 (상한 위에서는 적힌 횟수보다 적음)
				var e: Array = ex["enh"][i]
				var ss: Array = PlayerGame.SYS if e[0] < 0 else [e[0]]
				sums[[e[0], e[1]]] = int(sums.get([e[0], e[1]], 0)) + range(ss.size()).map(func(j): return Enhance.steps(game, ss[j], e[1]) - up0[i][j]).min()
	var gold: float = game.gold - was[0]   # 연출을 보는 동안 사냥한 몫은 빼고
	var stones: int = game.stones - was[1]
	for k in sums:   # 같은 것은 한 칸에
		if str(k[0]) == "hero":
			won.append([Companions.face(game, k[1]), "확정 %d" % sums[k], int(Companions.info(k[1])["rarity"])])
		else:
			won.append(["sys_%d" % k[0] if k[0] >= 0 else "tab_강화", "%s %d회" % [Enhance.TRACKS[k[1]], sums[k]] if sums[k] > 0 else Enhance.TRACKS[k[1]]])
	won += cg.keys().map(func(q): return [Companions.face(game, q), "조각 %d" % cg[q] if not cf.has(q) else "NEW", int(Companions.info(q)["rarity"])])
	won += xg.keys().map(func(q): return [Codex.icon(q), "NEW" if xf.has(q) else "x%d" % xg[q], int(Codex.item(q)["rarity"])])
	for s in PlayerGame.SYS:
		if game.tk[s] > was[3][s]:
			won.append(["tk_%d" % s, "%d장" % (game.tk[s] - was[3][s])])
		var picks: int = game.item_tickets.slice(was[4]).filter(func(t): return int(t[0]) == s).size()
		if picks > 0:
			won.append(["sys_%d" % s, "확정 %d" % picks])
	if hero_new != "":
		await _comp_cut(hero_new)
	elif total >= BIG_WON:
		await _summon_burst(Codex.rarities[5]["color"], 5, false)
	await _new_cuts([{"system": Companions.SYS, "new_items": cf}, {"system": 0, "new_items": xf}])
	_reward_popup("모두 구매", gems, gold, stones, "", won, _cp_card(was[2], 1.01))


func _reward_popup(nm: String, gems: float, gold: float, stones: int, id: String, won := [], more := []) -> void:   # won: 확정권에서 나온 것 [[그림, 글, 등급]]. 구매 완료도 공용 보상 띠로, 빠져 있던 확정권·영구 상품 그림까지
	var items := []
	if gems > 0.0:
		items.append([["cur_gem"], gems])
	if gold > 0.0:
		items.append([["cur_gold"], gold])
	if stones > 0:
		items.append([["cur_stone"], float(stones)])
	if Packages.SUB.has(id):
		items.append([["cur_gem"], "매일 %s" % NumFmt.korean(Packages.SUB[id])])
		items.append([[Packages.SUB_PERK[id][0]], Packages.SUB_PERK[id][1]])
	for e in _pkg_extra(id).filter(func(q): return won.is_empty() or not str(q[0]).begins_with("sys_") or not str(q[1]).begins_with("확정")) + won:
		items.append([[e[0]]] + e.slice(1))
	if id in PlayerGame.ONE_TIME:
		items.append([["perk", id], "영구"])
	items += more
	var acts := []
	var nx := Packages.next(id)
	if nx != "" and Packages.can_buy(game, nx):
		acts.append(["%s  ₩%s" % [_pkg_name(nx), _won(Packages.price(game, nx))], func(): _buy_package(nx)])
	if Packages.EXTRA.get(id, {}).has("tk") or gems >= 10.0 * PlayerGame.PULL_GEMS:
		var ts: int = Packages.EXTRA.get(id, {}).get("tk", [-1])[0]
		acts.append(["소환", func(): _open_summon(ts if ts >= 0 else Companions.SYS)])
	if game.vip_level() > game.vip_gift or Packages.pay_ready(game):   # VIP 선물과 누적 결제 칸을 산 자리에서. 받은 뒤에도 앞의 할 일이 남음
		var rest := acts.duplicate()
		acts.append(["결제 보상 받기", func(): _claim("결제 보상", func(): game.vip_claim(); Packages.pay_claim(game), Callable(), 0.0, {"acts": rest})])
	_gain_popup(nm, items, true, acts)


# ── 특성 탭 ──
const TRAIT_ICON := {"batch": "tab_강화", "start1": "tab_콘텐츠", "auto": "tab_특성", "start2": "tab_콘텐츠"}


func _trait_banner(ci: CanvasItem, sz: Vector2) -> void:   # 배우는 동안: 별하늘 아래 용사와 남은 포인트
	if sz.y < 40.0:
		return
	var bg: Texture2D = load("res://assets/art/season_1.jpg")
	ci.set_meta("tex", [bg])
	# 용사는 아래에서 battle_view.draw_hero 로
	var rs := sz * minf(bg.get_width() / sz.x, bg.get_height() / sz.y)   # 그림보다 높은 칸이면 양옆을 자름
	ci.draw_texture_rect_region(bg, Rect2(Vector2.ZERO, sz), Rect2((bg.get_size() - rs) * Vector2(0.5, 0.6), rs))
	battle_view.draw_hero(ci, Vector2(sz.x * 0.82, sz.y - 14.0), sz.y * 0.0078, game.owned)
	_pic_text(ci, Vector2(20, 44), "특성 포인트", 20, Color.WHITE)
	_pic_text(ci, Vector2(20, 100), str(game.trait_points()), 52, UiTheme.GOLD)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _trait_lines(tg: Control) -> void:   # 특성 나무: 앞 특성을 배우면 이어진 선이 금색
	if (tg as GridContainer).columns != 2:   # 다 배워 접은 모양에는 선 없음
		return
	for id in PlayerGame.TRAIT_ORDER:
		var to: Rect2 = (trait_buttons[id].get_meta("card") as Control).get_rect()
		for q in PlayerGame.TRAITS[id]["req"]:
			var fr: Rect2 = (trait_buttons[q].get_meta("card") as Control).get_rect()
			var a := Vector2(fr.get_center().x, fr.end.y)
			var b := Vector2(to.get_center().x, to.position.y)
			var my := (a.y + b.y) / 2.0
			var on: bool = game.traits.has(q)
			tg.draw_polyline(PackedVector2Array([a, Vector2(a.x, my), Vector2(b.x, my), b]), UiTheme.GOLD if on else Color("4a5590"), 6.0 if on else 4.0)


func _build_traits() -> void:
	var v := VBoxContainer.new()
	v.name = "특성"
	tabs.add_child(v)
	trait_info = Label.new()
	trait_info.add_theme_color_override("font_color", UiTheme.GOLD)
	trait_info.add_theme_font_size_override("font_size", 18)
	v.add_child(trait_info)
	trait_ban = Control.new()
	trait_ban.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trait_ban.set_meta("small", 150)
	trait_ban.set_meta("big", 250)
	trait_ban.draw.connect(func(): _trait_banner(trait_ban, trait_ban.size))
	banner_pics.append(trait_ban)
	v.add_child(trait_ban)
	v.move_child(trait_ban, 0)
	trait_ban.set_meta("ord", 0)   # 줄 순서 (0 배우는 중, 1 다 배움, 2 다 배우고 포인트가 남음)
	v.visibility_changed.connect(func(): if not v.is_visible_in_tree() and trait_ban.get_meta("ord") == 2: trait_ban.set_meta("ord", -1))
	var tg := GridContainer.new()   # 두 칸씩
	tg.columns = 2
	tg.add_theme_constant_override("h_separation", 8)
	tg.add_theme_constant_override("v_separation", 30)
	tg.draw.connect(func(): _trait_lines(tg))
	tg.sort_children.connect(tg.queue_redraw)
	v.add_child(tg)
	for id in PlayerGame.TRAIT_ORDER:
		var row := BoxContainer.new()   # 크게 볼 때는 세로 카드 (방향은 _refresh 에서)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		var tcv := _card(tg)
		tcv.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tcv.add_child(row)
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var tic := TextureRect.new()   # 특성 그림
		tcv.get_parent().set_meta("row", row)
		tic.texture = UiTheme.icon("res://assets/icons/%s.png" % TRAIT_ICON[id], 150)
		tic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tcv.get_parent().set_meta("ic", tic)
		tic.custom_minimum_size = Vector2(64, 64)
		tic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(tic)
		var tlv := VBoxContainer.new()   # 이름은 크게, 설명은 흐리게
		tlv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tlv.alignment = BoxContainer.ALIGNMENT_CENTER
		tlv.add_theme_constant_override("separation", 2)
		row.add_child(tlv)
		for tt in [[PlayerGame.TRAITS[id]["name"], 21, UiTheme.TEXT], [PlayerGame.TRAITS[id]["desc"], 16, UiTheme.TEXT_DIM]]:
			var tl := Label.new()
			tl.text = tt[0]
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tl.add_theme_font_size_override("font_size", tt[1])
			tl.add_theme_color_override("font_color", tt[2])
			tlv.add_child(tl)
			if tt[1] == 21:
				tcv.get_parent().set_meta("nm", tl)
			else:
				tcv.get_parent().set_meta("ds", tl)
		var b := _btn(row, "", func():
			if game.buy_trait(id):
				if id == "batch":
					game.stat_auto = true
					if not game.batch_cheat:
						game.run_batch(false)   # 배운 자리에서 쌓인 강화부터 (다이아와 티켓은 쓰지 않음)
				_sfx("enhance")
				_boost(tcv.get_parent(), "")
			_refresh())
		b.custom_minimum_size = Vector2(84, 60)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.set_meta("grid", tg)
		b.set_meta("card", tcv.get_parent())
		trait_buttons[id] = b
	trait_go = _btn(v, "환생   특성 포인트 +1", _prestige_popup)
	trait_go.custom_minimum_size.y = 64
	# 금색은 _refresh 에서 (막혔을 때만)
	var rrow := HBoxContainer.new()   # 화면 폭 버튼 두 줄 → 한 줄에 나란히
	rrow.add_theme_constant_override("separation", 8)
	v.add_child(rrow)
	var rpt := Label.new()   # 글 단추 하나 → 이름, 막대, 값 단추
	rpt.text = "전투력"
	rpt.custom_minimum_size.x = 116
	rpt.add_theme_color_override("font_color", UiTheme.GOLD)
	rrow.add_child(rpt)
	repeat_bar = _bar(rrow) + [rpt]
	btn_repeat = _btn(rrow, "", func():
		var rn := 0
		while game.buy_repeat():
			rn += 1
		if rn > 0:
			_sfx("enhance")
			_boost(rrow, "")
		_refresh())
	btn_repeat.custom_minimum_size.x = 120
	_hold_repeat(btn_repeat)
	step_reset = _btn(rrow, "초기화", _step_reset_popup)
	btn_respec = _btn(rrow, "특성 재배치", _respec_popup)
	btn_respec.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sgr := GridContainer.new()   # 5강마다 셋 가운데 하나를 골라 올림
	sgr.columns = 3
	sgr.add_theme_constant_override("h_separation", 8)
	v.add_child(sgr)
	step_cards = []
	for st in [["보스 피해", "ct_raid", "d8483c"], ["던전 보상", "dg_1", "e2a83c"], ["방치 보상", "../art/chest", "2fb39a"]]:
		var scv := _card(sgr)
		_card_tint(scv.get_parent(), Color(st[2]))
		scv.alignment = BoxContainer.ALIGNMENT_CENTER
		scv.custom_minimum_size.y = 150
		scv.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sic := TextureRect.new()
		sic.texture = UiTheme.icon("res://assets/icons/%s.png" % st[1], 64)
		sic.custom_minimum_size = Vector2(56, 56)
		sic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		scv.add_child(sic)
		var sls: Array = [scv.get_parent()]
		for sl in [[st[0], 18, UiTheme.TEXT], ["", 28, Color("7dff8a")]]:
			var slb := Label.new()
			slb.text = sl[0]
			slb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			slb.add_theme_font_size_override("font_size", sl[1])
			slb.add_theme_color_override("font_color", sl[2])
			scv.add_child(slb)
			sls.append(slb)
		var sk := step_cards.size()
		sls.append(_btn(scv, "+%d%%" % roundi(PlayerGame.STEP_PCT[sk] * 100.0), func():
			if game.pick_step(sk):
				_sfx("enhance")
				_boost(sls[0], "+%d%%" % roundi(PlayerGame.STEP_PCT[sk] * 100.0))
			_refresh()))
		step_cards.append(sls)
	var autoc := _card(v)   # 자동 설정 두 줄은 카드 하나에
	autoc.add_theme_constant_override("separation", 10)
	var hrow := func() -> HBoxContainer:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		autoc.add_child(r)
		r.visibility_changed.connect(func(): autoc.get_parent().visible = autoc.get_children().any(func(q): return q.visible))
		return r
	var arow: HBoxContainer = hrow.call()
	chk_auto = _switch(arow, "자동 환생·승급", game.auto_on, func(on: bool): game.auto_on = on; _refresh())
	chk_batch_cheat = CheckBox.new()
	chk_batch_cheat.text = "일괄 처리가 치트도 사용 (V₩ 충전·★5까지 구매·골드 상자·영구 상품)"
	chk_batch_cheat.toggled.connect(func(on): game.batch_cheat = on)
	v.add_child(chk_batch_cheat)
	chk_batch_cheat.visible = false   # 재설계 — 치트 없음
	var brow: HBoxContainer = hrow.call()
	chk_batch = _switch(brow, "환생 때 자동 소환", game.batch_on, func(on: bool): game.batch_on = on)
	chk_batch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn(brow, "모두 강화", _batch_now).custom_minimum_size = Vector2(170, 50)
	trait_rows["batch"] = [brow]
	trait_rows["auto"] = [chk_auto, arow]


# ── 치트 탭 ──
func _build_cheat() -> void:
	var v := VBoxContainer.new()
	v.name = "치트"
	v.visible = false
	add_child(v)
	var row := HBoxContainer.new()
	v.add_child(row)
	for a in [[1e4, "1만"], [1e6, "100만"], [1e8, "1억"], [1e12, "1조"], [1e16, "1경"]]:
		_btn(row, "V₩ +" + a[1], func(): game.cheat_charge(a[0]); _refresh())
	var row2 := HBoxContainer.new()
	v.add_child(row2)
	custom_won = LineEdit.new()
	custom_won.placeholder_text = "직접 입력 (예: 2.4e12)"
	custom_won.custom_minimum_size = Vector2(240, 0)
	row2.add_child(custom_won)
	_btn(row2, "충전", func(): game.cheat_charge(float(custom_won.text)); _refresh())
	var row3 := HBoxContainer.new()
	v.add_child(row3)
	_btn(row3, "하루 종료", func(): game.cheat_end_day(1); _refresh())
	custom_days = LineEdit.new()
	custom_days.placeholder_text = "N일"
	custom_days.custom_minimum_size = Vector2(100, 0)
	row3.add_child(custom_days)
	_btn(row3, "N일 종료", func(): game.cheat_end_day(clampi(int(custom_days.text), 0, 9999)); _refresh())
	cheat_info = Label.new()
	v.add_child(cheat_info)


# ── 패스 탭 (시즌·성장, 25 문서) ──
func _build_pass() -> void:
	var v := VBoxContainer.new()
	v.name = "패스"
	tabs.add_child(v)
	pass_label = Label.new()
	pass_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var psc := _card(v)   # G-22 — 장르 공통 시즌 패스 머리: 큰 금색 시즌·남은 날 + 포인트 막대 + 작은 설명
	pass_head = Label.new()
	pass_head.add_theme_font_size_override("font_size", 22)
	pass_head.add_theme_color_override("font_color", UiTheme.GOLD)
	psc.add_child(pass_head)
	pass_head.visible = false   # 시즌 이름·남은 날은 배너 그림 위에
	var pp := Control.new()   # 시즌마다 다른 배너 그림
	pp.custom_minimum_size.y = 180
	pp.clip_contents = true
	pp.draw.connect(func(): _season_draw(pp, pp.size))
	psc.add_child(pp)
	pass_pic = pp
	pp.set_meta("big", 180)
	pp.set_meta("small", 104)
	banner_pics.append(pp)
	pass_bar = _pbar()
	pass_bar.custom_minimum_size = Vector2(0, 26)
	pass_bar.show_percentage = false
	pass_bar.max_value = 2700
	psc.add_child(pass_bar)
	pass_bar.add_child(pass_label)
	pass_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	pass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pass_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pass_label.add_theme_constant_override("outline_size", 6)   # 금색 막대 위의 흰 글자
	pass_label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.1))
	hero_row = HBoxContainer.new()
	hero_row.add_theme_constant_override("separation", 10)
	var hic := TextureRect.new()
	hic.texture = UiTheme.icon("res://assets/icons/stat_0.png", 34)
	hic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero_row.add_child(hic)
	var hnl := Label.new()
	hero_row.add_child(hnl)
	hero_bar = _bar(hero_row) + [hnl]
	hero_btn = _btn(hero_row, "받기", func(): _claim("시즌 보너스", func(): Passes.claim_hero(game)))
	hero_btn.custom_minimum_size.x = 120
	var seg := _segments(v, ["시즌 패스", "성장 패스"])
	var pcd: Node = psc.get_parent()   # 시즌 배너는 시즌 패스 칸 안으로
	v.remove_child(pcd)
	seg[1][0].add_child(pcd)
	pcd.visible = false   # 성장 패스 배너와 같은 모양으로: 카드 없이 그림 안에 막대 (_season_draw)
	psc.remove_child(pp)
	seg[1][0].add_child(pp)
	seg[1][0].add_child(hero_row)
	_pass_table(seg[1][0], "시즌", seg[0][0])
	hero_row.reparent(pass_ui["시즌"]["all"].get_parent())
	hero_row.get_parent().move_child(hero_row, 0)
	hero_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var gp := Control.new()   # 숫자표만 있던 성장 패스에 머리 배너
	gp.custom_minimum_size.y = 180
	gp.clip_contents = true
	gp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gp.set_meta("big", 180)
	gp.set_meta("small", 104)
	gp.draw.connect(func(): _growth_draw(gp, gp.size))
	gp.visibility_changed.connect(gp.queue_redraw)
	growth_ban = gp
	banner_pics.append(gp)
	seg[1][1].add_child(gp)
	_pass_table(seg[1][1], "성장", seg[0][1])


const PASS_COL := [Color("4a5a7a"), Color("2f6fd6"), Color("8a3fd1")]   # 무료·일반·슈퍼
const PASS_GAP := 12


func _pass_table(v: VBoxContainer, kind: String, tab: Button) -> void:   # [단계 | 무료 | 일반 | 슈퍼] 보상표 (장르 공통 패스 화면)
	var season := kind == "시즌"
	var bar := HBoxContainer.new()
	v.add_child(bar)
	var all_b := _btn(bar, "모두 받기", func(): _claim("보상", func(): Badges.claim_all(game)))
	var buy_b := _btn(bar, "", func():
		if not season:
			_buy_all_growth()
		elif game.season_owned == 0:
			_pass_checkout(false)
		else:
			_pass_checkout(true))
	buy_b.theme_type_variation = "PayButton"
	for b in [all_b, buy_b]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var keys: Array = ["f", "n", "s"] if season else ["f", "n"]
	var hd := HBoxContainer.new()
	hd.add_theme_constant_override("separation", PASS_GAP)
	v.add_child(hd)
	for t in ["단계" if season else "승급"] + (["무료", "일반", "슈퍼"] if season else ["무료", "구매"]):
		var hl := Label.new()
		hl.text = t
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var hi := hd.get_child_count()
		hl.add_theme_font_size_override("font_size", 18)
		if hi > 0:
			hl.add_theme_stylebox_override("normal", UiTheme.box(PASS_COL[hi - 1], Color(1, 1, 1, 0.25), 8, 1))
		if hi == 0:
			hl.custom_minimum_size.x = 76
		else:
			hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hd.add_child(hl)
	var gv := VBoxContainer.new()   # 가로·세로 간격을 같게
	gv.add_theme_constant_override("separation", PASS_GAP)
	v.add_child(gv)
	var rows: Array = []
	for i in range(Passes.rows(kind).size()):
		var rw: Dictionary = Passes.rows(kind)[i]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", PASS_GAP)
		gv.add_child(h)
		var nl := Label.new()
		nl.text = str(rw["level"] if season else rw["req"])
		nl.custom_minimum_size.x = 76
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.add_theme_font_size_override("font_size", 22)
		h.add_child(nl)
		var cells: Array = []
		for k in keys:
			var cb := _btn(h, "", func(): _claim("%s 패스" % kind, func(): Passes.claim_season(game, i + 1) if season else Passes.claim_growth(game, i + 1)))
			cb.set_meta("ic", Passes.item(game, i + 1, k, [1.0, 1.0])[0] if season else "cur_gem")
			cb.draw.connect(func():   # 아직 안 산 칸은 왼쪽 위에 자물쇠
				cb.draw_style_box(UiTheme.box(PASS_COL[keys.find(k)].lightened(0.25), Color(0, 0, 0, 0), 3), Rect2(10, 3, cb.size.x - 20, 6))   # 머리 줄이 화면 밖이어도 어느 열인지
				if cb.get_meta("lk", false):
					_draw_lock(cb, Vector2(22, 24), 0.9, true))
			if k != "f":   # 목록을 내리면 구매 버튼이 안 보임 → 잠긴 칸을 눌러도 결제창 (끌어서 넘긴 것은 빼고)
				cb.gui_input.connect(func(ev: InputEvent):
					if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
						return
					if ev.pressed:
						cb.set_meta("at", ev.global_position)
					elif cb.get_meta("lk", false) and buy_b.visible and ev.global_position.distance_to(cb.get_meta("at", Vector2.INF)) < 12.0:
						buy_b.pressed.emit())
			cb.custom_minimum_size.y = 96
			cb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_cell_labels(cb)
			var pal: Label = cb.get_node("amt")   # 그림 아래 가운데
			pal.offset_right = 0.0
			pal.offset_bottom = -5.0
			pal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			pal.add_theme_font_size_override("font_size", 20)
			cb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			cb.draw.connect(func():
				if cb.get_meta("next", false):
					cb.draw_style_box(UiTheme.box(Color("ffc840", 0.12), UiTheme.GOLD, 10, 2), Rect2(Vector2.ZERO, cb.size)))
			cb.set_meta("n", float(rw[{"f": "free", "n": "normal", "s": "super"}[k]]))
			cb.icon = _it_icon([cb.get_meta("ic"), cb.get_meta("n")], 52)
			cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cb.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))
			cb.set_meta("amt", _amt(rw[{"f": "free", "n": "normal", "s": "super"}[k]]))
			cells.append(cb)
		if rw["free"] >= 400.0 and season:   # 10단계마다 큰 보상 칸
			nl.add_theme_font_size_override("font_size", 28)
			for cb in cells:
				cb.icon = _it_icon([cb.get_meta("ic"), cb.get_meta("n")], 76)
				cb.custom_minimum_size.y = 108
				cb.set_meta("big", true)
		rows.append([h, nl, cells])
	pass_ui[kind] = {"all": all_b, "buy": buy_b, "rows": rows, "keys": keys, "tab": tab}


func _refresh_pass(kind: String) -> void:
	var gm := game
	var ui: Dictionary = pass_ui[kind]
	var rdy := Passes.ready(gm, kind) or (kind == "시즌" and Passes.hero_ready(gm))
	_dot_on(ui["tab"], rdy)
	ui["all"].disabled = not rdy
	_hl(ui["all"], rdy)
	ui["all"].visible = rdy   # 받을 것이 없으면 회색 줄 대신 숨김
	var n := 0   # 살 수 있는 성장 구간 수
	var top := 0   # 마지막으로 도달한 단계
	for lv in range(1, ui["rows"].size() + 1):
		if Passes.reached(gm, kind, lv):
			top = lv
			if kind == "성장" and not gm.growth_bought.has("%d" % lv):
				n += 1
	ui["buy"].visible = gm.season_owned < 2 if kind == "시즌" else n > 0
	ui["buy"].text = ("일반 패스  ₩" + _won(Passes.SEASON_NORMAL_WON) if gm.season_owned == 0 else "슈퍼 패스  ₩" + _won(Passes.SEASON_SUPER_WON)) if kind == "시즌" else "성장 패스 %d구간  ₩%s" % [n, _won(Passes.GROWTH_WON * n)]
	var now := 0.0   # 지금 사면 바로 받는 다이아
	for lv in range(1, top + 1):
		if kind == "성장":
			now += float(Passes.rows(kind)[lv - 1]["normal"]) if not gm.growth_bought.has("%d" % lv) and Passes.reached(gm, kind, lv) else 0.0
		else:
			var it := Passes.item(gm, lv, "n" if gm.season_owned == 0 else "s", [1.0, 1.0])
			now += it[1] if it[0] == "cur_gem" else 0.0
	ui["buy"].icon = UiTheme.icon("res://assets/icons/cur_gem.png", 28) if now > 0.0 else null
	if now > 0.0:
		ui["buy"].text = "즉시 %s   %s" % [NumFmt.korean(now), ui["buy"].text]
	var bs := Passes.base(gm) if kind == "시즌" and pass_pic.is_visible_in_tree() else []
	for i in range(ui["rows"].size()):
		var r: Array = ui["rows"][i]
		var st: Array = ui["keys"].map(func(k): return Passes.cell(gm, kind, i + 1, k))
		r[0].visible = st.has(1) or (i >= top - 3 and st.any(func(q): return q != 2))
		_tint(r[1], "font_color", UiTheme.GOLD if i < top else UiTheme.TEXT if i == top else UiTheme.TEXT_DIM)
		if r[2][0].get_meta("next", false) != (i == top):   # 다음 단계의 무료 칸
			r[2][0].set_meta("next", i == top)
			r[2][0].queue_redraw()
		for k in range(st.size()):
			var cb: Button = r[2][k]
			if not bs.is_empty():   # 골드·재료 양은 지금 진행에 맞춤
				cb.set_meta("amt", _amt(Passes.item(gm, i + 1, ui["keys"][k], bs)[1]))
			(cb.get_node("amt") as Label).text = cb.get_meta("amt")
			(cb.get_node("ok") as TextureRect).visible = st[k] == 2
			cb.disabled = st[k] != 1
			_hl(cb, st[k] == 1)
			var lk: bool = k > 0 and (k > gm.season_owned if kind == "시즌" else not gm.growth_bought.has("%d" % (i + 1)))
			if cb.get_meta("lk", false) != lk:
				cb.set_meta("lk", lk)
				cb.queue_redraw()
			cb.modulate.a = 0.75 if kind == "시즌" and lk else 1.0
			_wait_look(cb, st[k] != 1 and st[k] != 2)


func _claim_all_season() -> void:
	for lv in range(1, 31):
		Passes.claim_season(game, lv)
	Passes.claim_hero(game)
	_refresh()


func _step_reset_popup() -> void:
	var dlg := ConfirmationDialog.new()
	dlg.title = "특성 초기화"
	dlg.dialog_text = "보스 피해, 던전 보상, 방치 보상을 다시 고릅니다."
	dlg.ok_button_text = "초기화  %s" % NumFmt.korean(PlayerGame.STEP_RESET)
	dlg.cancel_button_text = "취소"
	dlg.get_ok_button().icon = UiTheme.icon("res://assets/icons/cur_gem.png", 24)
	dlg.get_ok_button().disabled = game.gems < PlayerGame.STEP_RESET
	dlg.confirmed.connect(func(): game.reset_steps(); _refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _respec_popup() -> void:
	var dlg := ConfirmationDialog.new()
	dlg.title = "특성 재배치"
	dlg.dialog_text = "배운 특성을 모두 되돌릴까요?"
	dlg.ok_button_text = "되돌리기"
	dlg.cancel_button_text = "취소"
	dlg.confirmed.connect(func(): game.respec(); _refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _cp_card(c0: float, least: float) -> Array:   # 전투력이 오른 만큼을 보상 칸으로
	var up := game.cp() / c0
	return [[["stat_0"], "전투력 x%s" % NumFmt.korean(roundf(up)) if up >= 10.0 else "전투력 +%s%%" % _short_pct((up - 1.0) * 100.0)]] if up > least else []


func _batch_now() -> void:
	var c0 := game.cp()
	game.run_batch(false)   # 다이아와 티켓은 쓰지 않음
	var items := _cp_card(c0, 1.0001)
	if items.is_empty():
		battle_view.flash("더 할 것이 없습니다")
	else:
		_gain_popup("모두 강화", items)
	_refresh()


func _buy_gold_box() -> void:   # 무엇이 얼마나 오르는지 결제 앞뒤로
	var g := game.gold_box_gain()
	var pics := []
	for i in range(4):
		if g[i] > 0:
			pics.append(["stat_%d" % i, "+%s" % NumFmt.korean(g[i])])
	_checkout("골드 상자", PlayerGame.GOLD_BOX_WON, "능력치 레벨", func(): game.buy_gold_box(); _gain_popup("골드 상자", pics.map(func(q): return [[q[0]], "Lv " + q[1]])), "", pics)


func _pass_checkout(sup: bool) -> void:   # 결제창에 무엇을 받는지: 모든 단계의 다이아 합
	var sums := {}   # 종류별 합
	var bs := Passes.base(game)
	for lv in range(1, 31):
		var it := Passes.item(game, lv, "s" if sup else "n", bs)
		var nk: String = "mat_0" if str(it[0]).begins_with("mat_") else it[0]
		sums[nk] = float(sums.get(nk, 0.0)) + it[1]
	var pics := []
	for q in ["cur_gem", "tab_패스", "cur_gold", "mat_0"]:
		pics.append([_gem_art(sums[q]) if q == "cur_gem" else q, _amt(sums[q])])
	var nm := "%s 패스" % ("슈퍼" if sup else "일반")   # 누른 단추와 같은 이름
	_checkout(nm, Passes.SEASON_SUPER_WON if sup else Passes.SEASON_NORMAL_WON, "30단계 합계", func(): _pass_paid(nm, func(): Passes.buy_season(game, sup), _claim_all_season), "", pics)


func _pass_paid(nm: String, buy: Callable, claim: Callable) -> void:
	buy.call()
	var p0 := _purse()   # 다이아 말고도 받으므로
	claim.call()
	_gain_popup(nm, [[["tab_패스"], "구매 완료"]] + _gains(p0))


func _buy_all_growth() -> void:
	var n := 0   # 결제창(0원) 경유 — 열린 미구매 구간 수만큼 정가 표시
	var sum := 0.0   # 구간마다 다른 보상의 합
	for lv in range(1, 21):
		if Passes.growth_level_open(game, lv) and not game.growth_bought.has("%d" % lv):
			n += 1
			sum += float(Passes.rows("성장")[lv - 1]["normal"])
	if n > 0:
		_checkout("성장 패스 %d구간" % n, Passes.GROWTH_WON * n, "", func(): _pass_paid("성장 패스", _buy_all_growth_paid, _claim_all_growth), "", [[_gem_art(sum), NumFmt.korean(sum)]])


func _buy_all_growth_paid() -> void:   # 원래 _buy_all_growth 본문 (결제 뒤 실행)
	for lv in range(1, 21):
		if Passes.growth_level_open(game, lv):
			Passes.buy_growth(game, lv)
	_refresh()


func _claim_all_growth() -> void:
	for lv in range(1, 21):
		Passes.claim_growth(game, lv)
	_refresh()


# ── 업적 탭 ──
const ACH_ICON := {"stage": "icons/stat_0", "world": "icons/tab_콘텐츠", "tier": "icons/cur_stone", "prestige": "icons/tab_특성", "pull": "icons/tab_소환", "normal": "art/face_hero", "ending": "art/boss_10",
	"fast": "codex/r24", "event": "icons/tab_이벤트", "raid": "icons/ct_raid", "tower": "icons/ct_tower", "trial": "icons/stat_1", "vip15": "icons/tab_패스", "paid": "icons/tab_상점", "attend": "icons/tab_일일",
	"hero": "icons/tab_성장", "comp": "icons/sys_2", "dun": "icons/dg_2", "quest": "icons/tab_리포트"}

const ACH_GO := {"stage": "성장", "world": "성장", "tier": "성장", "prestige": "성장", "pull": "소환", "raid": "도전", "tower": "도전", "vip15": "상점", "paid": "상점", "attend": "일일", "comp": "소환", "dun": "던전"}   # 누르면 그 업적을 하러 가는 화면


func _ach_medal(parent: Node, fam: String, n: int, sz: float) -> void:   # 둥근 메달 (같은 종류를 깬 만큼 동·은·금)
	var md := PanelContainer.new()
	var rim: Color = [Color("4b4f7d"), Color("c98a52"), Color("cfd8e6"), UiTheme.GOLD][mini(n, 3)]
	md.add_theme_stylebox_override("panel", UiTheme.box(rim.darkened(0.72), rim, int(sz / 2.0), 4))
	md.custom_minimum_size = Vector2(sz, sz)
	md.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	md.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(md)
	var ic := TextureRect.new()
	var wboss := fam.begins_with("world_")
	ic.texture = UiTheme.icon("res://assets/%s.png" % (fam.replace("world_", "art/boss_") if wboss else ACH_ICON.get(fam, "icons/tab_업적")), int(sz * (0.8 if wboss else 0.67)))
	ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	if wboss:   # 옆으로 넓은 보스가 메달을 타원으로 늘리지 않게
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	md.add_child(ic)


func _ach_got_fill(gm: PlayerGame) -> void:   # 달성하면 화면에서 사라져 모은 것을 볼 수 없던 업적
	var got: Array = Achievements.list(gm).filter(func(q): return gm.ach_done.has(q[0]))
	ach_got.get_parent().get_parent().visible = not got.is_empty()
	if ach_got.get_meta("n", 0) == got.size():
		return
	ach_got.set_meta("n", got.size())
	for ch in ach_got.get_children():
		ach_got.remove_child(ch)
		ch.queue_free()
	var rank := {}
	var top := {}
	for q in got:
		var qf: String = str(q[0]).split("_")[0]
		rank[qf] = rank.get(qf, 0) + 1
		top[qf] = q
	ach_got.columns = 4 if top.size() in [4, 7, 8] else 5
	for fam in top:
		var q: Array = top[fam]
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ach_got.add_child(v)
		_ach_medal(v, "ending" if q[0] == "stage_4" else str(q[0]) if fam == "world" else fam, rank[fam], 72)
		var l := Label.new()
		l.text = str(q[1]).trim_suffix(" 돌파").trim_suffix(" 진입")
		if l.text.length() > 8:
			l.text = l.text.left(l.text.rfind(" ")) + "\n" + l.text.substr(l.text.rfind(" ") + 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 18)
		v.add_child(l)


func _ach_tile(gm: PlayerGame, a: Array) -> void:   # 업적 한 칸: 메달(같은 종류를 깬 만큼 동·은·금), 이름, 진행, 보상
	var fam: String = str(a[0]).split("_")[0]
	var n := 0
	for k in gm.ach_done:
		if str(k).split("_")[0] == fam:
			n += 1
	var v := _card(ach_box)
	(v.get_parent() as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if n > 0:
		_card_tint(v.get_parent(), [Color("c98a52"), Color("7fa6d8"), UiTheme.GOLD][mini(n, 3) - 1], 0.25)
	_ach_medal(v, "ending" if a[0] == "stage_4" else str(a[0]) if fam == "world" else fam, n, 68)
	var due: bool = gm.ach_due.has(a[0])
	if ACH_GO.has(fam) and not due:   # 눌러도 아무 일이 없던 칸
		var gb := Button.new()
		for st in ["normal", "hover", "focus"]:
			gb.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		gb.add_theme_stylebox_override("pressed", UiTheme.box(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), 8))
		gb.mouse_filter = Control.MOUSE_FILTER_PASS   # 칸을 잡고 끌어도 목록이 내려가게
		gb.pressed.connect(func(): _sfx("click"); _go_page(ACH_GO[fam]))
		var gl := Label.new()
		gl.text = "▶"
		gl.add_theme_font_size_override("font_size", 18)
		gl.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		gl.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		gb.add_child(gl)
		v.get_parent().add_child(gb)
	var nl := Label.new()
	nl.text = a[1]
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.add_theme_font_size_override("font_size", 18)
	nl.clip_text = true
	v.add_child(nl)
	var pb := _pbar()
	pb.show_percentage = false
	pb.max_value = 1.0
	pb.step = 0.001
	pb.value = maxf(Achievements.ratio(gm, a[0]), 0.0)
	pb.custom_minimum_size.y = 20
	v.add_child(pb)
	var pl := Label.new()
	pl.text = Achievements.progress(gm, a[0]).trim_prefix("지금 ")
	pl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pl.add_theme_font_size_override("font_size", 18)
	pl.add_theme_color_override("font_outline_color", Color("14142b"))
	pl.add_theme_constant_override("outline_size", 6)
	pl.grow_vertical = Control.GROW_DIRECTION_BOTH
	pb.add_child(pl)
	pb.visible = not due and (Achievements.ratio(gm, a[0]) >= 0.0 or pl.text != "")
	var gc := HBoxContainer.new()
	gc.alignment = BoxContainer.ALIGNMENT_CENTER
	if Achievements.TITLES.has(a[0]):   # 이 업적이 주는 칭호
		var tt: Array = Achievements.TITLES[a[0]]
		var tl := Label.new()
		tl.text = tt[0]
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 18)
		tl.add_theme_color_override("font_color", Codex.rarities[tt[2]]["color"])
		v.add_child(tl)
	gc.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END   # 보상은 늘 칸 맨 아래
	v.add_child(gc)
	if due:
		var db := _btn(gc, NumFmt.korean(Achievements.reward(a[0])), func(): _claim("업적", func(): Achievements.claim(game)))
		db.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 28)
		db.custom_minimum_size = Vector2(150, 48)
		return
	_chips(gc, [[["cur_gem"], Achievements.reward(a[0])]], 26)


func _build_ach() -> void:
	var sc := ScrollContainer.new()
	sc.name = "업적"
	tabs.add_child(sc)
	var av := VBoxContainer.new()   # UI-6 — 머리글 + 카드 목록
	av.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(av)
	ach_label = Label.new()
	ach_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ach_label.add_theme_color_override("font_color", UiTheme.GOLD)
	ach_label.add_theme_font_size_override("font_size", 18)
	var ahr := HBoxContainer.new()
	ahr.add_theme_constant_override("separation", 14)
	_card_head(_card(av)).add_child(ahr)
	ach_all_btn = _btn(ahr, "모두 받기", func(): _claim("보상", func(): Badges.claim_all(game)))
	_hl(ach_all_btn, true)
	ach_all_btn.custom_minimum_size = Vector2(130, 48)
	ach_all_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ahr.move_child.call_deferred(ach_all_btn, -1)
	var tbn := _btn(ahr, "칭호", func(): _title_popup())
	tbn.custom_minimum_size = Vector2(96, 48)
	tbn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ahr.move_child.call_deferred(tbn, -1)
	var atr := TextureRect.new()
	atr.texture = UiTheme.icon("res://assets/icons/tab_업적.png", 72)
	atr.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	ahr.add_child(atr)
	var amv := VBoxContainer.new()
	amv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	amv.alignment = BoxContainer.ALIGNMENT_CENTER
	ahr.add_child(amv)
	ach_label.add_theme_font_size_override("font_size", 24)
	amv.add_child(ach_label)
	ach_bar = _pbar()
	ach_bar.show_percentage = false
	ach_bar.custom_minimum_size.y = 18
	amv.add_child(ach_bar)
	ach_box = _grid3(av)
	var gcv := _card(av)
	ach_got = _grid3(gcv)
	ach_got.columns = 5
	ach_got.add_theme_constant_override("v_separation", 12)


# ── 일일 탭 (출석부·미션, 13 문서) ──
func _cell_labels(b: Button, low := 4.0) -> void:   # 보상 칸 공통: 오른쪽 아래 작은 수량(amt), 가운데 받음 표시(ok)
	var al := Label.new()
	al.name = "amt"
	al.add_theme_font_size_override("font_size", 17)
	al.add_theme_color_override("font_color", Color.WHITE)
	al.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.14))
	al.add_theme_constant_override("outline_size", 6)
	al.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	al.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	al.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(al)
	al.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	al.offset_right = -9.0
	al.offset_bottom = -low
	var ok := TextureRect.new()
	ok.name = "ok"
	ok.visible = false
	ok.texture = UiTheme.icon("res://assets/art/ui_ok.png", 22)
	ok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ok)
	ok.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)   # 받은 그림과 수량을 덮지 않게 모서리에
	ok.position += Vector2(-20, -4)


func _reward_tile(b: Button, h: int) -> void:   # 다이아 그림 + 양 + 조건 칸
	_tile(b, Vector2(0, h), 64)
	b.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 40)
	b.set_meta("h", h)
	b.set_meta("low", 48.0 if h >= 108 else 38.0)
	b.draw.connect(func():   # 다음에 받을 칸은 금테와 옅은 금빛
		if b.get_meta("next", false):
			b.draw_style_box(UiTheme.box(Color("ffc840", 0.12), UiTheme.GOLD, 10, 2), Rect2(Vector2.ZERO, b.size)))
	_cell_labels(b, b.get_meta("low"))
	var al: Label = b.get_node("amt")   # 그림, 수량, 조건을 가운데 맞춘 세 줄로
	al.offset_right = 0.0
	al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	al.add_theme_font_size_override("font_size", 20)
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))


func _wait_look(b: Button, on: bool) -> void:   # 아직 못 받는 보상 칸은 밝은 그림과 글자로
	if b.get_meta("wait", false) == on:
		return
	b.set_meta("wait", on)
	if on:
		b.add_theme_stylebox_override("disabled", UiTheme.box(Color("35285c"), b.get_meta("edge", UiTheme.GOLD), 10, 2) if b.has_meta("big") else UiTheme.tex("tab_off"))
		b.add_theme_color_override("font_disabled_color", UiTheme.TEXT)
		b.add_theme_color_override("icon_disabled_color", Color.WHITE)
	else:
		b.remove_theme_stylebox_override("disabled")
		b.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)
		b.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))


func _it_icon(it: Array, px: int) -> Texture2D:   # [그림, 양] → 그림 (다이아는 많을수록 큰 더미)
	return _rw_icon(it[1], px) if it[0] == "cur_gem" else UiTheme.icon("res://assets/icons/%s.png" % it[0], px)


func _rw_icon(n: float, px: int) -> Texture2D:   # 보상 다이아가 많을수록 큰 더미 그림
	if n >= 10000.0 and px == 40:   # 상자는 다이아보다 키가 커서 수량에 닿음: 자리는 40 그대로 두고 그림만 작게
		var at := AtlasTexture.new()
		at.atlas = _rw_icon(n, 34)
		at.region = Rect2(Vector2.ZERO, at.atlas.get_size())   # 비워 두면 여백이 크기에 들어가지 않음
		at.margin = Rect2(3, 1, 6, 6)
		return at
	return UiTheme.icon("res://assets/icons/%s.png" % ("cur_gem" if n < 500.0 else "gem_pack_2" if n < 2000.0 else "gem_pack_3" if n < 10000.0 else "gem_pack_4" if n < 100000.0 else "gem_pack_5"), px)


func _reward_row(row: Array) -> void:   # 보상 한 줄: 아직 안 받은 첫 칸을 돋보이게, 다 받은 줄은 조건을 빼고 낮게
	var left := row.filter(func(b): return not (b.get_node("ok") as TextureRect).visible)
	for b: Button in row:
		var nx: bool = not left.is_empty() and b == left[0]
		if b.get_meta("next", false) != nx:
			b.set_meta("next", nx)
			b.queue_redraw()
		if b.get_meta("done", false) != left.is_empty():
			b.set_meta("done", left.is_empty())
			b.custom_minimum_size.y = 84 if left.is_empty() else b.get_meta("h")
			(b.get_node("amt") as Label).offset_bottom = -8.0 if left.is_empty() else -float(b.get_meta("low"))


func _reward_state(b: Button, amount: float, cond: String, got: bool, can: bool, frac := -1.0, pic := "cur_gem") -> void:   # pic: 다이아가 아닌 보상 그림
	b.text = "" if b.get_meta("done", false) else cond
	(b.get_node("amt") as Label).text = _amt(amount)
	(b.get_node("ok") as TextureRect).visible = got
	(b.get_node("amt") as Label).modulate.a = 0.7 if got else 1.0
	if b.get_meta("amt", -1.0) != amount:
		b.set_meta("amt", amount)
		b.icon = _it_icon([pic, amount], 40)
	b.disabled = not can
	_hl(b, can)
	_wait_look(b, not got and not can)
	if got:   # 조건 글도 수량과 같은 세기로, 금테는 끔
		b.remove_theme_stylebox_override("disabled")
		_tint(b, "font_disabled_color", Color("aab3dc"))
		_tint(b, "icon_disabled_color", Color(1, 1, 1, 0.45))
	_tile_state(b, "", false, -1.0 if got else frac)


const MISSION_ICON := {"login": "icons/tab_일일", "upg": "icons/tab_성장", "pulls": "icons/tab_소환", "boss": "art/boss_1", "dungeon": "icons/tab_던전", "events": "icons/tab_이벤트", "wev": "icons/tab_이벤트", "qh": "icons/tab_사냥",
	"kill": "icons/stat_0", "mon": "icons/stat_0", "exp": "icons/tab_콘텐츠", "raid": "icons/ct_raid", "tower": "icons/ct_tower", "promo": "icons/cur_stone", "boxdays": "icons/tab_업적", "dshop": "icons/tab_상점", "world": "art/boss_2", "team": "icons/sys_2"}   # 원정 그림


func _mission_row(box: Node, key: Callable, pts: int) -> Dictionary:   # 미션 한 줄: 그림, 이름, 막대(안에 진행 수), 점수, [이동]
	var card := _card(box)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.custom_minimum_size.y = 48
	card.add_child(h)
	var ic := TextureRect.new()
	ic.custom_minimum_size = Vector2(44, 44)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	var l := Label.new()
	v.add_child(l)
	var bar := _bar(v)
	bar[0].custom_minimum_size.y = 26
	bar[1].add_theme_font_size_override("font_size", 18)
	var pl := Label.new()
	pl.text = "+%d점" % pts
	pl.add_theme_color_override("font_color", UiTheme.GOLD)
	h.add_child(pl)
	var b := _btn(h, "이동", func():
		var pg: String = MISSION_GO.get(key.call(), "")
		if pg != "":
			_go_page(pg))
	b.custom_minimum_size = Vector2(72, 48)
	return {"card": card.get_parent(), "icon": ic, "name": l, "bar": bar, "go": b, "key": ""}


func _mission_set(r: Dictionary, info: Array, n: int, done: bool) -> void:   # 끝난 미션은 숨김 (점수는 위 막대에 보임)
	r["card"].visible = not done
	r["name"].text = info[0]
	r["bar"][0].value = float(mini(n, info[2])) / float(info[2])
	r["bar"][1].text = "%d / %d" % [mini(n, info[2]), info[2]]
	r["go"].disabled = not MISSION_GO.has(info[1])
	r["go"].modulate.a = 1.0 if MISSION_GO.has(info[1]) else 0.0   # 갈 곳이 없어도 자리는 남겨 줄을 맞춤
	var at := _page_lock(MISSION_GO.get(info[1], ""))   # 잠긴 곳은 여는 스테이지를 어둡게
	r["go"].text = "이동" if at == "" else at
	r["go"].self_modulate = Color.WHITE if at == "" else Color(0.72, 0.72, 0.82)
	if r["key"] != info[1]:
		r["key"] = info[1]
		r["icon"].texture = UiTheme.icon("res://assets/%s.png" % MISSION_ICON.get(info[1], "icons/tab_일일"), 40)


func _build_daily() -> void:
	var v := VBoxContainer.new()
	v.name = "일일"
	v.add_theme_constant_override("separation", 12)
	tabs.add_child(v)
	var crow := HBoxContainer.new()   # [한 번에 끝내기]와 한 줄로
	v.add_child(crow)
	var ca := _btn(crow, "모두 받기", func(): _claim("보상", func(): Badges.claim_all(game)))
	miss_all_btn = ca
	ca.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chore_btn = _btn(crow, "한 번에 끝내기", func():
		if Packages.subbed(game, "monthly"):
			_claim("오늘 할 일", func(): Badges.chores(game))
		else:
			_buy_package("monthly"))
	chore_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chore_btn.custom_minimum_size = Vector2(0, BTN_MIN_H)
	var chb := chore_btn
	chb.draw.connect(func():   # 월정액이 없으면 자물쇠
		if not chb.get_meta("sub", false):
			_draw_lock(chb, Vector2(26, chb.size.y / 2.0), 0.9, true))
	claim_all_btn = ca
	ca.custom_minimum_size = Vector2(0, BTN_MIN_H)
	var arow := HBoxContainer.new()
	_card(v).add_child(arow)
	for i in range(Daily.ATTEND_CYCLE.size()):
		var at := _btn(arow, "", func():
			if Ads.left(game, "attend") > 0 and not Ads.skip(game):   # 광고 보고 2배를 고를 수 있게
				_attend_popup()
			else:
				_claim("출석 보상", func(): Daily.claim_attend(game)))
		_reward_tile(at, 116)
		if i == Daily.ATTEND_CYCLE.size() - 1:   # 마지막 날은 보라 테 (금테는 다음에 받을 칸)
			at.set_meta("big", true)
			at.set_meta("edge", Color("b070f0"))
		attend_tiles.append(at)
	day_pic = Control.new()   # [크게] 로 볼 때 맨 위 그림 (작은 화면에서는 자리만 차지해 숨김)
	day_pic.custom_minimum_size.y = 170
	day_pic.clip_contents = true
	var dp := day_pic
	dp.draw.connect(func():
		_team_draw(dp, dp.size)
		dp.draw_rect(Rect2(Vector2.ONE, dp.size - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)
		_left_shade(dp, dp.size, 170.0)
		_pic_text(dp, Vector2(16, 42), "%d일차" % game.day, 30, UiTheme.GOLD))
	v.add_child(day_pic)
	v.move_child(day_pic, 0)
	daily_label = Label.new()
	daily_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var dcard := _card(v)   # 일일 미션 카드
	dcard.add_child(daily_label)
	for i in range(Daily.SLOTS.size()):
		mission_rows.append(_mission_row(dcard, func(): return Daily.slot_info(game, i)[1], 10))
	var row := HBoxContainer.new()
	dcard.add_child(row)
	dcard.move_child(row, 1)   # G-17 — 장르 공통: 포인트 상자 줄은 미션 목록 위 (제목 바로 아래)
	var rowp := _pbar()   # G-17 — 포인트 막대
	rowp.show_percentage = false
	rowp.custom_minimum_size = Vector2(0, 10)
	rowp.max_value = Daily.CHEST_POINTS[-1]
	dcard.add_child(rowp)
	dcard.move_child(rowp, 1)
	pt_bars.append(rowp)
	for i in range(Daily.CHEST_POINTS.size()):
		chest_buttons.append(_btn(row, "", func(): _claim("일일 상자", func(): Daily.claim_chest(game, i))))
	weekly_label = Label.new()   # 주간 미션
	weekly_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var wcard := _card(v)   # 주간 미션 카드
	wcard.add_child(weekly_label)
	for i in range(Daily.WSLOTS.size()):
		wmission_rows.append(_mission_row(wcard, func(): return Daily.wslot_info(game, i)[1], 15))
	var wrow := HBoxContainer.new()
	wcard.add_child(wrow)
	wcard.move_child(wrow, 1)   # G-17 — 장르 공통: 포인트 상자 줄은 미션 목록 위 (제목 바로 아래)
	var wrowp := _pbar()   # G-17 — 포인트 막대
	wrowp.show_percentage = false
	wrowp.custom_minimum_size = Vector2(0, 10)
	wrowp.max_value = Daily.WCHEST_POINTS[-1]
	wcard.add_child(wrowp)
	wcard.move_child(wrowp, 1)
	pt_bars.append(wrowp)
	for i in range(Daily.WCHEST_POINTS.size()):
		wchest_buttons.append(_btn(wrow, "", func(): _claim("주간 상자", func(): Daily.claim_wchest(game, i))))
	var evp := VBoxContainer.new()   # G-4 — 주간 이벤트(룰렛·주사위·빙고·월드 오픈·처치 레이스)는 장르 공통 [이벤트] 탭으로 (일일 탭엔 출석·미션만)
	evp.name = "이벤트"
	tabs.add_child(evp)
	v = evp
	var evt := HBoxContainer.new()
	evt.add_theme_constant_override("separation", 8)
	v.add_child(evt)
	ev_back = _btn(evt, "목록", func(): _ev_go(""))   # 펼친 이벤트에서 배너 목록으로
	ev_back.theme_type_variation = "SubButton"
	ev_back.custom_minimum_size = Vector2(130, 52)
	claim_ev_btn = _btn(evt, "모두 받기", func(): _claim("이벤트 보상", func(): Badges.claim_events(game)))   # 이벤트 것만
	claim_ev_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ev2 := HBoxContainer.new()   # 이번 주 이벤트는 크게, 다음 주 것은 작게
	v.add_child(ev2)
	roulette_btn = _btn(ev2, "", _wheel)
	dice_btn = _btn(ev2, "", _dice)
	bingo_btn = _btn(ev2, "", _bingo)
	ev2.add_theme_constant_override("separation", 6)
	for it in [[roulette_btn, "ev_wheel"], [dice_btn, "ev_dice"], [bingo_btn, "ev_bingo"]]:
		_tile(it[0], Vector2(200, 104), 60)
		it[0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pic := Control.new()
		pic.clip_contents = true
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		it[0].add_child(pic)
		pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		pic.draw.connect(func(): _ev_draw(pic, pic.size, it[1]))
		pic.create_tween().set_loops().tween_callback(func():
			if pic.is_visible_in_tree():
				pic.queue_redraw()).set_delay(0.05)
	wopen_label = Label.new()   # 월드 오픈 이벤트 (7일)
	wopen_label.clip_contents = true   # 월드 그림 띠 (글 위에 덮어 그림)
	wopen_label.draw.connect(func(): if WorldOpen.active(game): _wopen_draw(wopen_label, wopen_label.size))
	v.add_child(wopen_label)
	wopen_box = VBoxContainer.new()
	v.add_child(wopen_box)
	for i in range(WorldOpen.GEMS.size()):
		var wr := HBoxContainer.new()
		wr.add_theme_constant_override("separation", 12)
		_card(wopen_box).add_child(wr)
		var wic := TextureRect.new()   # 일일 미션처럼 줄마다 그림
		wic.texture = UiTheme.icon("res://assets/%s.png" % (MISSION_ICON[WorldOpen.key(game, i)] if i < 6 else "icons/tab_업적"), 44)
		wic.custom_minimum_size = Vector2(48, 48)
		wic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		wr.add_child(wic)
		var wv := VBoxContainer.new()
		wv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wr.add_child(wv)
		var wl := Label.new()
		wl.text = WorldOpen.title(game, i)
		wv.add_child(wl)
		wopen_bars.append(_bar(wv))
		wopen_bars[-1][0].custom_minimum_size.y = 24
		var wgo := WorldOpen.key(game, i)   # (누를 때 다시 물음)
		# 일일 미션처럼 할 곳으로
		var wg := _btn(wr, "이동", func(): _go_page(MISSION_GO[WorldOpen.key(game, i)]))
		wg.custom_minimum_size = Vector2(72, 48)
		wg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		wg.modulate.a = 1.0 if wgo != "" else 0.0   # 갈 곳이 없어도 자리는 남겨 줄을 맞춤
		wg.disabled = wgo == ""
		var wb := _btn(wr, "", func(): _claim("월드 미션", func(): WorldOpen.claim(game, i)))
		wb.set_meta("go", wg)
		wb.custom_minimum_size = Vector2(138, 60)
		wb.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		wb.icon = _rw_icon(WorldOpen.GEMS[i], 50) if i > 0 else UiTheme.icon("res://assets/icons/tab_패스.png", 50)
		wb.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))
		_cell_labels(wb)
		var wal: Label = wb.get_node("amt")   # 그림 왼쪽, 수량 오른쪽
		wal.offset_bottom = 0.0
		wal.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		wal.add_theme_font_size_override("font_size", 20)
		wopen_buttons.append(wb)
	race_label = Label.new()   # 주간 처치 레이스
	var race_pic := Control.new()
	race_pic.clip_contents = true
	race_pic.draw.connect(func(): _race_draw(race_pic, race_pic.size))
	v.add_child(race_pic)
	var rcard := _card(v)
	rcard.add_child(race_label)
	var rrow := HBoxContainer.new()
	rcard.add_child(rrow)
	for i in range(Daily.RACE_KILLS.size()):
		race_buttons.append(_btn(rrow, "", func(): _claim("처치 레이스", func(): Daily.claim_race(game, i))))
	srace_label = Label.new()
	rcard.add_child(srace_label)
	var srow := HBoxContainer.new()
	rcard.add_child(srow)
	for i in range(Daily.RACE_PULLS.size()):
		race_buttons.append(_btn(srow, "", func(): _claim("소환 레이스", func(): Daily.claim_race(game, Daily.RACE_KILLS.size() + i))))
	_season_shop(v)
	_rift_card(v)
	ev_secs = {"rift": [rift_pic, rift_btn.get_parent().get_parent().get_parent()], "week": [ev2, null], "world": [wopen_label, wopen_box], "race": [race_pic, rcard.get_parent()], "shop": [sx_pic, sx_cells.values()[-1][0].get_parent().get_parent().get_parent()]}
	for k in ev_secs:
		if k != "week":
			_ev_tap(ev_secs[k][0], k)
	for cb in chest_buttons + wchest_buttons + race_buttons:   # 보상 버튼 줄 글자 줄바꿈 — 한 줄이면 1280 화면보다 넓어져 오른쪽이 잘림
		_reward_tile(cb, 116)
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL


# ── 콘텐츠 탭 (레이드·탑·원정, 26 문서) ──


# 이벤트 화면: 배너 목록. 배너를 누르면 그 이벤트만 펼침
var ev_secs := {}   # 이름 → [배너, 내용]
var ev_open := ""   # 펼친 이벤트
var ev_back: Button


func _ev_go(key: String) -> void:
	ev_open = key
	(_find_page("이벤트") as ScrollContainer).scroll_vertical = 0
	_refresh()


func _ev_tap(ban: Control, key: String) -> void:   # 배너 전체를 덮는 단추. 오른쪽 아래에 할 일이나 진행을 적음
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	ban.add_child(b)
	ban.move_child(b, 0)   # 배너 위에 얹은 단추보다 뒤
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.pressed.connect(func(): _sfx("click"); _ev_go(key if ev_open == "" else ""))
	b.draw.connect(func():
		var t: String = b.get_meta("tag", "")
		if t == "":
			return
		var todo: bool = b.get_meta("todo", false)
		var f := b.get_theme_default_font()
		var w := f.get_string_size(Lang.s(t), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 28.0
		var r := Rect2(b.size.x - w - 10.0, b.size.y - 44.0, w, 34)
		b.draw_style_box(UiTheme.box(UiTheme.GOLD if todo else Color(0.05, 0.06, 0.14, 0.85), Color("fff1c0") if todo else UiTheme.GOLD, 10, 2), r)
		b.draw_string(f, r.position + Vector2(14, 25), Lang.s(t), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("14162a") if todo else Color.WHITE))
	ban.set_meta("tap", b)


func _race_draw(ci: CanvasItem, sz: Vector2) -> void:   # 레이스 배너: 지금 월드의 몬스터 무리
	var w := clampi(game.pool_world(), 1, Formulas.WORLDS)
	var bg := UiTheme.backdrop(w)
	var kept := [bg]
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.85), bs), false, Color(0.75, 0.75, 0.85))
	var ms: Array = BattleView.world_mons(w)
	for k in range(5):
		var t := UiTheme.sprite("mon_%s_%d" % [ms[k % ms.size()], w])
		kept.append(t)
		var h := sz.y * 0.62
		var mw := h * t.get_width() / t.get_height()
		ci.draw_texture_rect(t, Rect2(sz.x - 150.0 - k * 62.0 - mw / 2.0, sz.y - h - 8.0, -mw, h), false)
	ci.set_meta("kept", kept)
	_left_shade(ci, sz)
	_pic_text(ci, Vector2(16, 36), "%d일 남음" % Daily.week_days_left(game), 20, UiTheme.TEXT)
	_pic_text(ci, Vector2(16, 76), "레이스", 32, UiTheme.GOLD)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _refresh_events(gm: PlayerGame) -> void:   # 할 것이 있는 배너부터, 다 끝난 것은 어둡게 맨 아래
	var rn := race_buttons.size()
	var can := range(rn).filter(func(i): return Daily.race_can(gm, i)).size()
	var wo := WorldOpen.active(gm)
	var wn := range(WorldOpen.GEMS.size()).filter(func(i): return wo and not gm.wopen_claimed.has(i) and WorldOpen.done(gm, i)).size()
	var pk := Rift.picks(gm)
	var ra := Rift.active(gm)
	var info := {   # [보임, 할 것, 끝남, 적을 글]
		"rift": [ra, pk > 0 or Rift.ready(gm), ra and Rift.st(gm)["got"].size() >= Rift.GEMS.size(), "축복 %d" % pk if pk > 0 else "받기" if Rift.ready(gm) else ""],
		"week": [true, Daily.roulette_left(gm) + Daily.dice_left(gm) + Daily.bingo_left(gm) > 0, false, ""],
		"world": [wo and gm.wopen_claimed.size() < WorldOpen.GEMS.size(), wn > 0, false, "받기 %d" % wn if wn > 0 else "%d / %d" % [gm.wopen_claimed.size(), WorldOpen.GEMS.size()]],
		"race": [gm.day >= 2, can > 0, gm.race_claimed.size() >= rn, "받기 %d" % can if can > 0 else "%d / %d" % [gm.race_claimed.size(), rn]],
		"shop": [gm.day >= 2, Passes.shop_dot(gm), false, "구매" if Passes.shop_dot(gm) else ""]}   # 레이스와 교환소는 이튿날부터
	if ev_open != "" and not info[ev_open][0]:
		ev_open = ""
	ev_back.visible = ev_open != ""
	(ev_back.get_parent() as Control).visible = ev_back.visible or claim_ev_btn.visible
	var nb := info.values().filter(func(q): return q[0]).size()
	var h := clampf(((_find_page("이벤트") as Control).size.y - 56.0) / nb - 8.0, 88.0, 170.0)   # 배너가 적은 날은 크게
	var keys := info.keys()
	keys.sort_custom(func(a, b): return _ev_rank(info[a]) * 10 + ev_secs.keys().find(a) < _ev_rank(info[b]) * 10 + ev_secs.keys().find(b))
	var at := 1   # 맨 위 단추 줄 다음부터
	for k in range(keys.size()):
		var q: Array = info[keys[k]]
		var ban: Control = ev_secs[keys[k]][0]   # 주간 놀이는 펼치지 않고 창으로
		var body: Control = ev_secs[keys[k]][1]
		var on: bool = ev_open == keys[k]
		ban.visible = q[0] and (ev_open == "" or on)
		ban.custom_minimum_size.y = 150.0 if on else h
		ban.modulate = Color(0.6, 0.6, 0.68) if q[2] and not on else Color.WHITE
		ban.queue_redraw()
		for nd: Control in [ban, body]:
			if nd != null:
				if nd.get_index() != at:
					nd.get_parent().move_child(nd, at)
				at += 1
		if body == null:
			continue
		body.visible = on
		var tap: Button = ban.get_meta("tap")
		tap.set_meta("tag", "완료" if q[2] else q[3])
		tap.set_meta("todo", q[1])
		tap.queue_redraw()


func _ev_rank(q: Array) -> int:
	return 0 if q[1] else 2 if q[2] else 1


func _rift_card(v: Node) -> void:   # 전투 그림, 단계 막대와 다음 보상, 축복 세 칸
	rift_pic = Control.new()
	rift_pic.clip_contents = true
	rift_pic.draw.connect(func(): _rift_draw(rift_pic, rift_pic.size))
	rift_pic.create_tween().set_loops().tween_callback(func():
		if rift_pic.is_visible_in_tree():
			rift_pic.queue_redraw()).set_delay(0.05)
	v.add_child(rift_pic)
	var cv := _card(v)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	cv.add_child(row)
	rift_bar = _bar(row)
	rift_btn = _btn(row, "", func(): _claim("균열 토벌", func(): Rift.claim_all(game)))
	_reward_tile(rift_btn, 84)
	rift_btn.custom_minimum_size.x = 110
	rift_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	var g3 := _grid3(cv)
	for i in range(Rift.BLESS.size()):
		var b := _btn(g3, "", func():
			var s0: int = Rift.st(game)["s"]
			if Rift.pick(game, i):
				_sfx("enhance")
				var up: int = int(Rift.st(game)["s"]) - s0
				_boost(rift_bless[i], "+%d단계" % up if up > 0 else "Lv%d" % Rift.st(game)["bless"][i])
			_refresh())
		_tile(b, Vector2(0, 104), 44)
		_cell_labels(b, 40.0)
		b.icon = UiTheme.icon("res://assets/%s.png" % ["icons/stat_0", "icons/cur_gold", "art/moon"][i], 44)
		b.text = "%s x%s" % [Rift.BLESS[i][0], Rift.BLESS[i][1]]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)
		b.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))
		rift_bless.append(b)


func _rift_draw(ci: CanvasItem, sz: Vector2) -> void:   # 시즌 배경 앞에서 용사가 몬스터와 싸움. 30단계마다 몬스터가 바뀌고 그 앞은 보스
	if not Rift.active(game):
		return
	var s: int = Rift.st(game)["s"]
	var bg: Texture2D = load("res://assets/art/season_%d.jpg" % (game.season_idx % Passes.THEMES.size()))
	ci.set_meta("bg", bg)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.75), bs), false, Color(0.7, 0.6, 0.9))
	var hit := fmod(Time.get_ticks_msec() / 1000.0, 0.9) / 0.9
	var lunge := sin(minf(hit / 0.35, 1.0) * PI)
	battle_view.draw_hero(ci, Vector2(sz.x - 300.0 + lunge * 46.0, sz.y - 14.0), minf(0.95, sz.y / 190.0), game.owned)
	var w := mini((s - 1) / Rift.STEP + 1, Formulas.WORLDS)
	var boss := s % 10 == 0
	var t := UiTheme.sprite("boss_%d" % w if boss else "mon_%s_%d" % [BattleView.world_mons(w)[s % 3], w])
	var h := (140.0 if boss else 92.0) * sz.y / 170.0
	var mw := h * t.get_width() / t.get_height()
	var back := maxf(0.0, sin((hit - 0.15) * PI)) * 10.0 if hit > 0.15 and hit < 0.6 else 0.0
	ci.draw_texture_rect(t, Rect2(sz.x - 110.0 - mw / 2.0 + back, sz.y - h - 12.0, -mw, h), false, Color(1.5, 1.3, 1.3) if hit > 0.15 and hit < 0.28 else Color.WHITE)
	_left_shade(ci, sz)
	_pic_text(ci, Vector2(16, 36), "균열 토벌  ·  %d일 남음" % Rift.days_left(game), 20, UiTheme.TEXT)
	_pic_text(ci, Vector2(16, 82), "%d단계" % s, 36, UiTheme.GOLD)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _refresh_rift(gm: PlayerGame) -> void:
	var on := Rift.active(gm)
	if not on:
		return
	var r := Rift.st(gm)
	var left := range(Rift.GEMS.size()).filter(func(i): return not r["got"].has(i))
	(rift_bar[0].get_parent() as Control).visible = not left.is_empty()
	if not left.is_empty():
		var i: int = left[0]
		var goal := Rift.STEP * (i + 1)
		rift_bar[0].value = clampf(float(r["s"]) / goal, 0.0, 1.0)
		rift_bar[1].text = "%d / %d" % [mini(r["s"], goal), goal]
		_reward_state(rift_btn, Rift.GEMS[i] if goal < Rift.TOP else 1.0, "%d단계" % goal, false, Rift.can(gm, i), -1.0, "cur_gem" if goal < Rift.TOP else "tab_패스")   # 마지막은 등급 선택권을 보여 줌
	var n := Rift.picks(gm)
	for i in range(rift_bless.size()):
		var b: Button = rift_bless[i]
		b.disabled = n <= 0
		(b.get_node("amt") as Label).text = "Lv%d" % r["bless"][i] if r["bless"][i] > 0 else ""
		_tile_state(b, "", false, -1.0)


func _season_shop(v: Node) -> void:
	sx_pic = Control.new()
	sx_pic.clip_contents = true
	sx_pic.draw.connect(func(): _sx_draw(sx_pic, sx_pic.size))
	v.add_child(sx_pic)
	var cv := _card(v)
	var g3 := _grid3(cv)
	for id in Passes.SHOP:
		var price: String = NumFmt.korean(Passes.SHOP[id][0])
		if id == "cos":   # 배너 왼쪽 아래
			var cb := _btn(sx_pic, price, _sx_buy.bind(id))
			cb.custom_minimum_size = Vector2(150, 48)
			cb.position = Vector2(14, 90)
			cb.icon = UiTheme.icon("res://assets/art/coin_raid.png", 26)
			sx_cells[id] = [cb, null, null, cb]
			continue
		var c := _card(g3)
		c.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var left := Label.new()
		left.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		left.add_theme_font_size_override("font_size", 18)
		left.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		c.add_child(left)
		var box := HBoxContainer.new()
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.custom_minimum_size.y = 46
		c.add_child(box)
		var b := _btn(c, price, _sx_buy.bind(id))
		b.custom_minimum_size.y = 48
		b.icon = UiTheme.icon("res://assets/art/coin_raid.png", 24)
		sx_cells[id] = [c.get_parent(), box, left, b]


func _sx_buy(id: String) -> void:
	if id != "cos":
		_claim(Passes.theme(game.season_idx) + " 교환소", func(): Passes.shop_buy(game, id))
		return
	var cid := Packages.costume_of(game)
	if Passes.shop_buy(game, id):
		_gain_popup("%s  %s" % [_comp_short(cid), Companions.info(cid)["costume"]], [[["res://assets/art/face_comp_%s_cos.png" % cid], "코스튬", int(Companions.info(cid)["rarity"])]])
		_refresh()


func _sx_draw(ci: Control, sz: Vector2) -> void:   # 시즌 배경, 코스튬을 입은 영웅, 가진 주화
	var bg: Texture2D = load("res://assets/art/season_%d.jpg" % (game.season_idx % Passes.THEMES.size()))
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.75), bs), false)
	var kept := [bg]
	var cid := Packages.costume_of(game) if Passes.shop_left(game, "cos") > 0 else ""
	if cid != "":
		var ct: Texture2D = load("res://assets/art/comp_%s_cos.png" % cid)
		kept.append(ct)
		var cs := ct.get_size()
		var cw := sz.y * 1.25
		ci.draw_texture_rect_region(ct, Rect2(sz.x - cw - 90.0, 0, cw, sz.y), Rect2(0, 0, cs.x, cs.x * sz.y / cw))
	ci.set_meta("kept", kept)
	_left_shade(ci, sz)
	_pic_text(ci, Vector2(14, 36), Passes.theme(game.season_idx) + " 교환소", 26, UiTheme.GOLD)
	_pic_text(ci, Vector2(14, 66), "%d일 남음  ·  미션 점수로 획득" % (Passes.SEASON_DAYS - (game.day - 1) % Passes.SEASON_DAYS), 17, UiTheme.TEXT)
	var n := NumFmt.korean(Passes.coins(game))
	var w := get_theme_default_font().get_string_size(Lang.s(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 46.0
	ci.draw_style_box(UiTheme.box(Color(0.05, 0.06, 0.14, 0.85), UiTheme.GOLD, 10, 2), Rect2(sz.x - w - 10.0, 10, w, 34))
	ci.draw_texture_rect(UiTheme.icon("res://assets/art/coin_raid.png", 26), Rect2(sz.x - w - 4.0, 14, 26, 26), false)
	_pic_text(ci, Vector2(sz.x - w + 26.0, 34), n, 20, UiTheme.TEXT)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _refresh_sx(gm: PlayerGame) -> void:
	sx_pic.queue_redraw()
	for id in sx_cells:
		var c: Array = sx_cells[id]
		var left := Passes.shop_left(gm, id)
		c[3].disabled = not Passes.shop_can(gm, id)
		_poor(c[3], c[3].disabled and left > 0)   # 다 산 것과 주화가 모자란 것이 다르게 보이게
		if id == "cos":
			c[0].visible = ev_open == "shop" and left > 0 and Packages.costume_of(gm) != ""
			_hl(c[3], not c[3].disabled)
			continue
		c[0].visible = id != "stone" or not gm.stones_rich()
		c[2].text = "%d/%d" % [left, Passes.SHOP[id][1]]
		_hl(c[3], Passes.shop_last(gm) and not c[3].disabled)   # 시즌이 끝나기 전에 다 쓰게
		c[0].modulate = Color(0.75, 0.75, 0.82) if left <= 0 else Color.WHITE
		_chips(c[1], [Passes.shop_item(gm, id)], 40)


# ── 모험 화면 공통 — 배경 그림이 깔린 배너 카드 + 보상 그림 칩 ──
var quest_at := -1   # 전투 화면 쪽 퀘스트 줄의 원래 자리
var banner_pics: Array = []   # [크게] 로 볼 때 그림 카드를 키워 빈 아래쪽을 채움


var _warm_n := -30   # 켜고 3초 뒤부터
var _warm_keep: Array = []
var _warm_own: Array = []   # [그림, 높이]


func _warm() -> void:
	if _warm_n > 0 and _warm_n <= Formulas.WORLDS and ResourceLoader.load_threaded_get_status("res://assets/art/bg_%d.jpg" % _warm_n) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return   # 느린 휴대폰: 다 읽을 때까지 기다리지 않고 다음 차례에
	_warm_n += 1
	if _warm_n <= 0:
		return
	if _warm_n > Formulas.WORLDS + 1 + Companions.all.size():   # 다음은 편성 영웅과 가진 장비·펫·유물 그림. 메뉴를 처음 열 때 멈칫하지 않게
		var k := _warm_n - Formulas.WORLDS - 2 - Companions.all.size()
		if k == 0:
			_warm_own = Companions.all.filter(func(x): return Companions.owned(game, x["id"])).map(func(x): return [Companions.illust(game, x["id"]), 0]) + Companions.party(game).map(func(id): return [Companions.illust(game, id), 72]) + Codex.items.filter(func(x): return Codex.copies(game, x["id"]) > 0).map(func(x): return [Codex.icon(x["id"]), 128])
		if k < _warm_own.size():
			if _warm_own[k][1] == 0:   # 목록의 상반신이 쓰는 원본
				_warm_own[k][0] = load(_warm_own[k][0])
			else:
				UiTheme.icon(_warm_own[k][0], _warm_own[k][1])
		return
	if _warm_n > 1 and _warm_n <= Formulas.WORLDS + 1:   # 앞에서 부탁한 배경을 받아 둠 (아무도 안 쥐면 다시 버려짐)
		var wbg: Resource = ResourceLoader.load_threaded_get("res://assets/art/bg_%d.jpg" % (_warm_n - 1))
		if not OS.has_feature("mobile") or _warm_n - 1 - game.pool_world() in [0, 1]:   # 휴대폰은 메모리를 아껴 지금과 다음 월드만
			_warm_keep.append(wbg)
	if _warm_n <= Formulas.WORLDS:
		ResourceLoader.load_threaded_request("res://assets/art/bg_%d.jpg" % _warm_n)
	elif _warm_n > Formulas.WORLDS + 1:
		_comp_face(game, Companions.all[_warm_n - Formulas.WORLDS - 2]["id"])


func _late_bg(r: TextureRect, world: int) -> void:
	var f := func():
		if r.texture == null and r.is_visible_in_tree():
			r.texture = UiTheme.backdrop(world)
	r.ready.connect(f)
	r.visibility_changed.connect(f)


func _banner(parent: Node, bg: int, pic: Texture2D, title: String) -> Dictionary:   # {root, title, sub, chips, body, cnt, side}
	var pc := PanelContainer.new()
	var sb := UiTheme.box(UiTheme.PANEL, Color(0, 0, 0, 0), 12)
	sb.set_content_margin_all(0)
	pc.add_theme_stylebox_override("panel", sb)
	pc.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW   # 배경 그림도 둥근 모서리로
	parent.add_child(pc)
	pc.theme = UiTheme.on_art()
	var im := TextureRect.new()
	_late_bg(im, bg)
	im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pc.add_child(im)
	var gr := Gradient.new()   # 오른쪽(글·버튼)으로 갈수록 어둡게
	gr.colors = PackedColorArray([Color(0.05, 0.06, 0.14, 0.05), Color(0.05, 0.06, 0.14, 0.72), Color(0.05, 0.06, 0.14, 0.62), Color(0.05, 0.06, 0.14, 0.4)])
	gr.offsets = PackedFloat32Array([0.0, 0.2, 0.45, 0.75])
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	var sh := TextureRect.new()
	sh.texture = gt
	sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pc.add_child(sh)
	var mg := MarginContainer.new()
	for k in ["left", "right", "top", "bottom"]:
		mg.add_theme_constant_override("margin_" + k, 10)
	pc.add_child(mg)
	var body := VBoxContainer.new()
	mg.add_child(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var pt := TextureRect.new()
	pt.texture = pic
	pt.texture_filter = UiTheme.FILTER
	pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pt.custom_minimum_size = Vector2(100, 92)
	pt.set_meta("big", 138 if parent == dg_box else 92)
	banner_pics.append(pt)
	row.add_child(pt)
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(mid)
	var tl := Label.new()
	tl.text = title
	tl.add_theme_font_size_override("font_size", 20)
	tl.add_theme_color_override("font_color", UiTheme.GOLD)
	mid.add_child(tl)
	var sl := Label.new()
	mid.add_child(sl)
	var ch := HFlowContainer.new()
	ch.add_theme_constant_override("h_separation", 12)
	mid.add_child(ch)
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = 150
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(side)
	var cl := Label.new()
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side.add_child(cl)
	var fr := Panel.new()
	fr.add_theme_stylebox_override("panel", UiTheme.box(Color(0, 0, 0, 0), UiTheme.BORDER, 12, 2))
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(fr)
	return {"root": pc, "pic": pt, "title": tl, "sub": sl, "chips": ch, "body": body, "cnt": cl, "side": side}


func _amt(v: Variant) -> String:   # 보상 양 — 10 미만의 소수만 한 자리까지
	if v is String:
		return v
	return NumFmt.korean(roundf(float(v)) if v >= 1.0 and v < 10000.0 else float(v)) if v >= 1.0 or v == 0 else "%.1f" % v


func _chips(box: Container, items: Array, px := 26) -> void:   # [[그림 이름들], 양] 목록을 그림+숫자로 (바뀔 때만 다시 만듦)
	var sig := str(items.map(func(it): return [it[0], _amt(it[1])]))
	if box.get_meta("sig", "") == sig:
		return
	box.set_meta("sig", sig)
	for c in box.get_children():
		c.queue_free()
	for it in items:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 3)
		box.add_child(hb)
		var pack := HBoxContainer.new()   # 여럿이 숫자 하나를 나눠 쓰면 겹쳐서 한 묶음으로 보이게
		pack.add_theme_constant_override("separation", -px / 4)
		hb.add_child(pack)
		for n in it[0]:
			var ic := TextureRect.new()
			ic.texture = UiTheme.icon("res://assets/icons/%s.png" % n, px if it[0].size() == 1 else px * 4 / 5)
			ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			pack.add_child(ic)
		var l := Label.new()
		l.text = _amt(it[1])
		hb.add_child(l)


func _tall(b: Dictionary, draw: Callable) -> Dictionary:   # 가로 배너를 세로 카드로: 제목·횟수, 큰 그림, 글, 보상, 버튼
	var body: VBoxContainer = b["body"]
	var row: Node = b["pic"].get_parent()
	banner_pics.erase(b["pic"])
	b["root"].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b["root"].custom_minimum_size.x = 300
	var gt: GradientTexture2D = (b["root"].get_child(1) as TextureRect).texture
	gt.fill_to = Vector2(0, 1)
	gt.gradient.colors = PackedColorArray([Color(0.05, 0.06, 0.14, 0.1), Color(0.05, 0.06, 0.14, 0.85)])
	gt.gradient.offsets = PackedFloat32Array([0.36, 0.58])
	var pic := Control.new()
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.custom_minimum_size.y = 80
	pic.set_meta("small", 80)
	pic.set_meta("big", 126)
	pic.draw.connect(func(): draw.call(pic, pic.size))
	banner_pics.append(pic)
	var top := HBoxContainer.new()
	body.add_child(top)
	for n in [b["title"], b["cnt"]]:
		n.reparent(top)
		n.add_theme_constant_override("outline_size", 8)
		n.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.1))
	b["title"].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(pic)
	body.move_child(pic, 0)
	body.move_child(top, 1)
	for n in [b["sub"], b["chips"], b["side"]]:
		n.reparent(body)
	b["chips"].size_flags_vertical = Control.SIZE_EXPAND_FILL   # 나란한 카드의 단추를 같은 높이에
	b["pic"] = pic
	row.queue_free()
	return b


func _disc(ci: CanvasItem, at: Vector2, r: Vector2, col: Color, rim: Color) -> void:   # 발판·바닥 그림자: 눌러 그린 원은 가장자리가 도트처럼 각져서 타원을 바로 그림
	var pts := PackedVector2Array()
	for i in range(49):
		pts.append(at + Vector2.from_angle(TAU * i / 48.0) * r)
	ci.draw_colored_polygon(pts.slice(0, 48), col)
	ci.draw_polyline(pts, rim, 2.0, true)


func _raid_draw(ci: CanvasItem, sz: Vector2) -> void:
	var t := UiTheme.sprite("raid_boss_%d" % int(ci.get_meta("boss", 0)))
	ci.set_meta("tex", t)
	var h := minf(sz.y + 6.0, sz.x * t.get_height() / t.get_width())
	var w := h * t.get_width() / t.get_height()
	_disc(ci, Vector2(sz.x / 2.0, sz.y - 4.0), Vector2(w * 0.45, w * 0.09), Color(0, 0, 0, 0.45), Color(0, 0, 0, 0.22))
	ci.draw_texture_rect(t, Rect2((sz.x - w) / 2.0, sz.y - h, -w, h), false)


func _team_cast(id: String) -> Array:   # 원정 팀에 나올 그림: 고른 역할의 영웅 셋, 펫 팀은 데리고 다니지 않는 펫 둘
	if id == "pet":
		var ps: Array = Codex.list(3).map(func(q): return q["id"]).filter(func(q): return Codex.copies(game, q) > 0 and q != Codex.pet(game))
		ps.reverse()   # 등급이 높은 순
		return ps.slice(0, 2).map(func(q): return UiTheme.icon(Codex.icon(q), 60))
	return Unlocks.exp_heroes(game, id).map(func(q): return UiTheme.icon(Companions.illust(game, q), 66))


func _team_scene(ci: Control, sz: Vector2, id: String) -> void:   # 파견 중이면 배경이 흐르고 걸음, 쉬는 중이면 제자리, 잠긴 팀은 그림자
	var op := Unlocks.team_open(game, id)
	var away: bool = game.exp_teams.has(id)
	var t := Time.get_ticks_msec() / 1000.0
	if not ci.has_meta("cast") or t - float(ci.get_meta("cast_t")) > 1.0:   # 1초에 한 번만 다시 고름
		ci.set_meta("cast", _team_cast(id))
		ci.set_meta("cast_t", t)
	var bg := UiTheme.backdrop([2, 4, 7, 9][Unlocks.TEAMS.keys().find(id)])
	ci.set_meta("bg", bg)
	var bw := sz.y * 1.25 * bg.get_width() / bg.get_height()
	var off := fposmod(t * 26.0, bw * 2.0) if away else 0.0
	for i in range(3):   # 하나 걸러 뒤집어 이음새가 안 보이게
		ci.draw_texture_rect(bg, Rect2(i * bw - off, -sz.y * 0.25, -bw if i == 1 else bw, sz.y * 1.25), false, Color.WHITE if away else Color(0.6, 0.6, 0.72) if op else Color(0.25, 0.25, 0.35))
	var cast: Array = ci.get_meta("cast")
	for i in range(cast.size()):
		var tx: Texture2D = cast[i]
		var ts := tx.get_size()
		var x := sz.x * (i + 1.0) / (cast.size() + 1.0)
		var hop := absf(sin(t * 7.0 + i * 1.3)) * 5.0 if away else 0.0
		ci.draw_texture_rect(tx, Rect2(x - ts.x / 2.0, sz.y - 5.0 - ts.y - hop, ts.x, ts.y), false, Color.WHITE if op else Color(0.05, 0.05, 0.12))


func _tower_draw(ci: CanvasItem, sz: Vector2) -> void:   # 층층이 쌓인 탑: 아래는 용사가 선 층, 위는 다음 상대
	var f := game.tower_floor
	var one := sz.y < 150.0
	var fh := sz.y * (1.0 if one else 0.5)
	var x0 := 18.0 if one else sz.x * 0.12
	var w := sz.x - x0 * 2.0
	for i: int in ([1] if one else [0, 1, 2]):
		var base := sz.y - 2.0 - (0.0 if one else fh * i)
		var r := Rect2(x0, base - fh, w, fh)
		var bg := UiTheme.backdrop(((f + i - 1) / 10) % 10 + 1 if f + i > 0 else 1)
		ci.set_meta("bg%d" % i, bg)
		var bh := bg.get_width() * r.size.y / r.size.x
		ci.draw_texture_rect_region(bg, r, Rect2(0, (bg.get_height() - bh) * 0.85, bg.get_width(), bh), Color(0.72, 0.72, 0.82) if i == 0 else Color(0.62, 0.42, 0.5))
		ci.draw_polygon(PackedVector2Array([r.position, r.position + Vector2(w, 0), r.position + Vector2(w, fh * 0.45), r.position + Vector2(0, fh * 0.45)]), PackedColorArray([Color(0, 0, 0, 0.6), Color(0, 0, 0, 0.6), Color(0, 0, 0, 0), Color(0, 0, 0, 0)]))
		for px: float in [x0 - 10.0, x0 + w - 8.0]:
			ci.draw_rect(Rect2(px, base - fh, 18, fh), Color(0.3, 0.27, 0.38))
			ci.draw_rect(Rect2(px, base - fh, 4, fh), Color(0.43, 0.39, 0.52))
			for q in range(int(fh / 11.0) + 1):   # 벽돌 줄눈
				ci.draw_rect(Rect2(px, base - fh + q * 11.0, 18, 1.5), Color(0.14, 0.12, 0.2))
				ci.draw_rect(Rect2(px + (6.0 if q % 2 == 0 else 12.0), base - fh + q * 11.0, 1.5, 11), Color(0.14, 0.12, 0.2))
		ci.draw_rect(Rect2(x0 - 16.0, base - 6.0, w + 32.0, 8), Color(0.24, 0.21, 0.31))
		ci.draw_rect(Rect2(x0 - 16.0, base - 6.0, w + 32.0, 2.5), Color(0.55, 0.5, 0.66))
		if i == 1:
			var tw := (f / 10) % 10 + 1
			var m := UiTheme.sprite("boss_%d" % tw if (f + 1) % 10 == 0 else "mon_%s_%d" % [BattleView.world_mons(tw)[f % 3], tw])
			ci.set_meta("tex", m)
			var mh := (fh - 8.0) * (0.72 if one else 0.95)
			var mw := mh * m.get_width() / m.get_height()
			if not one and mw > w * 0.72:
				mh *= w * 0.72 / mw
				mw = w * 0.72
			if one:
				battle_view.draw_hero(ci, Vector2(x0 + w * 0.42, base - 5.0), mh / 105.0, {})
			ci.draw_texture_rect(m, Rect2(x0 + w * (0.76 if one else 0.62) - mw / 2.0, base - 5.0 - mh, -mw, mh), false, Color.WHITE if f < Unlocks.tower_max_floor(game) else Color(0.12, 0.08, 0.18))   # 아직 못 가는 층은 그림자만
		elif i == 0:
			battle_view.draw_hero(ci, Vector2(x0 + w * 0.6, base - 5.0), fh * 0.95 / 105.0, {})
		if i < 2 and ct["tower"].get("open", false):
			_pic_text(ci, Vector2(x0 + 14.0, base - fh * (0.78 if one else 0.5) + 6.0), "%d층" % (f + i), 18, UiTheme.GOLD if i == 0 else Color.WHITE)


func _pic_lock(pic: Control, on: bool) -> void:   # 잠기면 그림을 어둡게 하고 가운데에 자물쇠
	pic.self_modulate = Color(0.42, 0.42, 0.52) if on else Color.WHITE
	var lk: Control = pic.get_node_or_null("lock")
	if lk == null:
		if not on:
			return
		lk = Control.new()
		lk.name = "lock"
		lk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lk.set_anchors_preset(Control.PRESET_FULL_RECT)
		lk.draw.connect(func(): _draw_lock(lk, lk.size / 2.0, 1.6, true))
		pic.add_child(lk)
	lk.visible = on


func _lock(b: Dictionary, stage: int) -> void:   # 잠긴 배너: 그림은 어둡게, 여는 곳만 적음
	_pic_lock(b["pic"], true)
	b["sub"].text = "%s 개방" % Formulas.label(stage)
	b["chips"].visible = false
	b["side"].visible = false


func _event_press(i: int) -> void:   # 돌발 이벤트: 고블린은 알림만, 보스는 전투 장면, 상인은 보상 창
	match game.event.get("id", ""):
		"goblin":
			if game.event_act(i) and game.event.is_empty():
				battle_view.toast("보물 고블린   다이아 +100")
				_sfx("reward")
		"intruder":
			var wd := Formulas.world_of(game.g)
			_claim("보스 난입", func(): game.event_act(i), func(): battle_view.contest(wd, ["boss_%d" % wd], "보스 난입", 0, 1, "", "승리!"))
		_:
			_claim("떠돌이 상인", func(): game.event_act(i))
	_refresh()


func _purse() -> Array:   # 받은 것을 셈하려고 앞뒤로 찍는 가진 것
	var a := [[["cur_stone"], game.stones], [["cur_gem"], game.gems], [["cur_gold"], game.gold], [["rune"], game.runes], [["stat_0"], float(game.dg_stat) + (Passes.HERO_MULT - 1.0) * 100.0 * game.hero_count]]   # 길드 뺌, 시즌 보너스 +50% / 길드 레벨 전투력도
	a.push_front([["tab_패스"], float(game.grade_tickets())])
	for i in PlayerGame.SYS:
		a.append([["mat_%d" % i], float(game.mats[i])])
	for i in range(game.books.size()):
		a.append([["book_%d" % i], float(game.books[i])])
	for i in PlayerGame.SYS:
		a.append([["tk_%d" % i], float(game.tk[i])])
	for i in PlayerGame.SYS:
		a.append([["sys_%d" % i], float(game.frag[i])])
	Companions._ensure()
	for c in Companions.all:   # 영웅 조각
		a.append([[Companions.face(game, c["id"])], float(Companions.shards(game, c["id"])), int(c["rarity"])])
	return a


func _gains(b: Array, paid := 0.0) -> Array:   # b 를 찍은 뒤로 늘어난 것 (_claim 에서 떼어 냄)
	var a := _purse()
	var got: Array = []
	for i in range(a.size()):
		var d: float = a[i][1] - b[i][1] + (paid if a[i][0][0] == "cur_gem" else 0.0)
		if d > 0.001:
			got.append([a[i][0], "+%d%%" % int(d) if a[i][0][0] == "stat_0" else "등급 선택권" + (" %d" % int(d) if d > 1.0 else "") if a[i][0][0] == "tab_패스" else d] + a[i].slice(2))
	return got


# 버튼을 누르면 fn 을 하고, 늘어난 것을 보상 창으로 (장르 공통 — 예전에는 아무 표시가 없거나 화면 맨 아래에 글로만 나왔음)
func _claim(title: String, fn: Callable, show := Callable(), paid := 0.0, res := {}) -> void:   # res: fn 이 채운 결과 (win 이 false 면 패배 창) / paid: 입장료로 낸 다이아
	if battle_view.in_contest():
		return
	var b := _purse()
	var att0 := game.attend_count
	var att_h := Daily.attend_hero(game, att0 + 1)
	var full0: bool = game.daily_chests.has(Daily.CHEST_POINTS.size() - 1)
	fn.call()
	var lines := []
	if not full0 and game.daily_chests.has(Daily.CHEST_POINTS.size() - 1):   # 오늘의 마지막 상자: 하루의 마무리
		title = "오늘 할 일 끝"
		var up: float = game.cp() / maxf(float(game.daily.get("cp0", game.cp())), 1.0)
		if up >= 1.05:
			lines.append("오늘 전투력 x" + ("%.1f" % up if up < 100.0 else NumFmt.korean(up)))
		lines.append(_tomorrow())
	var more := _gains(b, paid)   # 아래 반복문을 함수로 (등장 장면 전에 셈)
	var got: Array = []
	if Packages.pay_hero != "":   # 누적 결제 마지막 칸의 신규 영웅
		var phid: String = Packages.pay_hero
		Packages.pay_hero = ""
		await _comp_cut(phid)
		got.append([[Companions.face(game, phid)], Companions.info(phid)["name"], int(Companions.info(phid)["rarity"])])
	if att_h != "" and game.attend_count > att0:   # 7일과 11일 출석의 영웅 (출석 창·칸·모두 받기 어디서 받든)
		await _comp_cut(att_h)
		got.append([[Companions.face(game, att_h)], Companions.info(att_h)["name"], int(Companions.info(att_h)["rarity"])])
	got.append_array(more)
	if not got.is_empty() and show.is_valid():
		show.call()
	_refresh()
	if not got.is_empty() and show.is_valid():
		if battle_view.in_contest():
			await battle_view.contest_done
	if not got.is_empty():
		var win: bool = res.get("win", true)
		if res.has("mvp"):
			lines.push_front([res["mvp"]])
		_gain_popup(res.get("title", title) if win else "패배", got, win, res.get("acts", []), res.get("next", []), lines)


func _gain_cards(box: Node, items: Array, h := 52) -> void:   # h 그림 높이
# _gain_popup 에서 떼어 냄
	var g := GridContainer.new()
	g.columns = 5 if items.size() > 12 else 3 if items.size() in [5, 6, 9] else clampi(items.size(), 1, 4)
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	g.sort_children.connect(func():
		var r := g.get_child_count() % g.columns
		for k in range(g.get_child_count() - r, g.get_child_count()):
			var last: Control = g.get_child(k)
			last.position.x += (g.columns - r) * (last.size.x + 8.0) / 2.0)
	box.add_child(g)
	for it in items:
		var cv := _card(g)
		cv.custom_minimum_size = Vector2(minf(h * 2, 680.0 / g.columns - 32.0), 0)
		if it.size() > 2:   # [그림, 양, 등급]
			_rar_mark(cv.get_parent(), it[2])
		elif it[0][0] == "tab_패스" or (it[0][0] == "cur_gem" and not it[1] is String and it[1] >= 3000.0):   # 큰 보상은 금색 칸
			_card_tint(cv.get_parent(), UiTheme.GOLD, 0.5)
		if it[0][0] == "perk":   # 영구 상품
			var pk := Control.new()
			pk.custom_minimum_size = Vector2(220, 190)
			pk.draw.connect(func(): _perk_draw(pk, it[0][1], Vector2(110, 186), 1.2))
			cv.add_child(pk)
			continue
		if it[0].size() > 1:   # 그림 여럿은 한 자리에 두 줄로
			var mg := GridContainer.new()
			mg.columns = 2
			mg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			for sep in ["h_separation", "v_separation"]:
				mg.add_theme_constant_override(sep, 0)
			for q in it[0]:
				_pic(mg, UiTheme.icon(_art_path(q), h / 2), h / 2)
			cv.add_child(mg)
		var ic := TextureRect.new()
		ic.visible = it[0].size() == 1
		var art: String = _gem_art(float(it[1])) if it[0][0] == "cur_gem" and not it[1] is String else it[0][0]
		ic.texture = UiTheme.icon(_art_path(art), h)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		cv.add_child(ic)
		var l := Label.new()
		l.text = _amt(it[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 18 if h < 60 else 22)
		cv.add_child(l)


func _gain_popup(title: String, items: Array, win := true, acts := [], next := [], notes := []) -> void:   # acts: 띠를 닫고 이어서 할 일 [[글, 할 일]] / next: 다음 층이나 단계 [글, 찬 만큼] / notes: 보상 아래 글, [영웅]이면 MVP
	if not is_inside_tree():
		return
	_sfx("reward" if win else "fail")
	var vlv := game.vip_level()   # 결제로 VIP 단계가 오르면 같은 띠에
	if _vip_seen >= 0 and vlv > _vip_seen:
		items = [[["tab_업적"], "VIP %d" % vlv]] + items
	_vip_seen = vlv
	var dlg := AcceptDialog.new()
	dlg.ok_button_text = "닫기"
	dlg.get_ok_button().get_parent().hide()
	dlg.borderless = true
	var full := Vector2i(get_viewport_rect().size)   # 긴 화면에서도 전체
	dlg.min_size = full
	dlg.transparent = true
	dlg.transparent_bg = true
	dlg.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var area := Control.new()
	area.custom_minimum_size = Vector2(716, 1130)
	dlg.add_child(area)
	var host := area   # 넓은 창: 창은 양옆까지 덮고(어디를 눌러도 닫힘) 내용은 게임 자리에
	area = Control.new()
	area.position.x = global_position.x
	host.add_child(area)
	if _top_win() != self:
		var bk := ColorRect.new()
		bk.color = Color(0, 0, 0, 0.75)
		bk.position = Vector2(-20 - global_position.x, -20)
		bk.size = Vector2(full) + Vector2(40, 40)
		area.add_child(bk)
	var band := TextureRect.new()   # 양 끝이 흐려지는 띠
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.offsets = PackedFloat32Array([0.0, 0.12, 0.88, 1.0])
	gt.gradient.colors = PackedColorArray([Color(0.1, 0.13, 0.32, 0.0), Color(0.1, 0.13, 0.32, 0.96), Color(0.1, 0.13, 0.32, 0.96), Color(0.1, 0.13, 0.32, 0.0)])
	band.texture = gt
	band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	area.add_child(band)
	var edge := UiTheme.GOLD if win else Color("8d97b8")   # 패배는 빛살 없이 회색
	var gl := gt.duplicate()   # 띠 위아래 금색 선
	gl.gradient = Gradient.new()
	gl.gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gl.gradient.colors = PackedColorArray([Color(edge, 0.0), edge, Color(edge, 0.0)])
	var lines: Array = []
	for i in range(2):
		var ln := TextureRect.new()
		ln.texture = gl
		ln.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		area.add_child(ln)
		lines.append(ln)
	var crest := Control.new()   # 제목 뒤의 빛살과 리본
	area.add_child(crest)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 26)
	area.add_child(v)
	var hd := Label.new()
	hd.text = title
	hd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hd.add_theme_font_size_override("font_size", 34)
	hd.add_theme_color_override("font_color", UiTheme.GOLD if win else Color.WHITE)
	hd.add_theme_constant_override("outline_size", 10)
	v.add_child(hd)
	var tw0 := maxf(300.0, get_theme_default_font().get_string_size(Lang.s(title), HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 90.0)
	crest.draw.connect(func():
		var q := minf((Time.get_ticks_msec() - int(crest.get_meta("t0"))) / 180.0, 1.0)
		var at := v.position + hd.position + hd.size / 2.0
		if win:
			UiTheme.rays(crest, at, 340.0 * q, Color(1.0, 0.85, 0.4, 0.55), Time.get_ticks_msec() / 1000.0)
		UiTheme.ribbon(crest, at, tw0 * lerpf(0.4, 1.0, q), 62.0, Color("b8322c") if win else Color("4a5270"), q))
	crest.set_meta("t0", Time.get_ticks_msec())
	crest.create_tween().set_loops().tween_callback(crest.queue_redraw).set_delay(0.03)
	_gain_cards(v, items, 116 if items.size() == 1 else 76 if items.size() < 4 else 52 if items.size() > 12 else 60)
	if not next.is_empty():
		var nr := HBoxContainer.new()
		nr.alignment = BoxContainer.ALIGNMENT_CENTER
		nr.add_theme_constant_override("separation", 12)
		v.add_child(nr)
		var nl := Label.new()
		nl.text = next[0]
		nr.add_child(nl)
		var nb := _pbar()
		nb.show_percentage = false
		nb.max_value = 1.0
		nb.step = 0.001
		nb.value = next[1]
		nb.custom_minimum_size = Vector2(280, 14)
		nb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nr.add_child(nb)
		var np := Label.new()
		np.text = "%d%%" % int(next[1] * 100.0)
		np.add_theme_color_override("font_color", UiTheme.GOLD)
		nr.add_child(np)
	for nt in notes:
		if nt is Array:   # 가장 크게 기여한 영웅
			var mv := HBoxContainer.new()
			mv.alignment = BoxContainer.ALIGNMENT_CENTER
			mv.add_theme_constant_override("separation", 10)
			v.add_child(mv)
			_pic(mv, UiTheme.icon(Companions.face(game, nt[0]), 72), 72)
			var ml := Label.new()
			ml.text = "MVP  %s" % _comp_short(nt[0])
			ml.add_theme_font_size_override("font_size", 26)
			ml.add_theme_color_override("font_color", Companions.color(nt[0]).lightened(0.4))
			mv.add_child(ml)
			continue
		var ll := Label.new()
		ll.text = nt
		ll.visible = nt != ""
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ll.add_theme_font_size_override("font_size", 32 if nt == notes[0] and notes.size() > 1 else 22)
		ll.add_theme_color_override("font_color", Color("7dff9a") if nt == notes[0] and notes.size() > 1 else Color.WHITE)
		v.add_child(ll)
	var hint := Label.new()
	hint.text = "화면을 눌러 닫기"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	v.add_child(hint)
	for n in area.find_children("*", "Control", true, false):
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mb: Button = null   # 받은 재료로 바로 강화
	if items.any(func(q): return str(q[0][0]).begins_with("mat_") or str(q[0][0]).begins_with("sys_") or str(q[0][0]) == "tab_강화") and PlayerGame.SYS.any(func(s): return Enhance.mat_ready(game, s) or Options.empty(game, s)):
		mb = _btn(v, "재료로 강화", func(): pass)
		v.move_child(mb, hint.get_index())
		mb.custom_minimum_size = Vector2(270, 64)
		mb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		mb.add_theme_font_size_override("font_size", 23)
		_hl(mb, true)
		_cp_btn(mb, func(): Enhance.mats_all(game); Options.fill(game); _hl(mb, false))
		if acts.is_empty() and notes.all(func(q): return q is Array):
			mb.pressed.connect(func(): dlg.create_tween().tween_callback(dlg.queue_free).set_delay(0.9))   # 오른 만큼 보이고 저절로 닫힘
	var act_btns := []
	for ac in acts:
		var ab := _btn(v, ac[0], func():
			dlg.hide()
			dlg.queue_free()
			ac[1].call_deferred())
		v.move_child(ab, hint.get_index())
		ab.custom_minimum_size = Vector2(330, 64)
		ab.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ab.add_theme_font_size_override("font_size", 23)
		_hl(ab, ac == acts[0])
		act_btns.append(ab)
	var born := Time.get_ticks_msec()
	dlg.window_input.connect(func(ev):
		if mb != null and not mb.disabled and ev is InputEventMouse and mb.get_global_rect().has_point(ev.position):
			return
		if ev is InputEventMouse and act_btns.any(func(b): return b.get_global_rect().has_point(ev.position)):
			return
		if ev is InputEventMouseButton and ev.pressed and Time.get_ticks_msec() - born > 250:   # 연타로 보기도 전에 닫히지 않게
			dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	dlg.tree_exiting.connect(_ct_scroll)
	dlg.popup(Rect2i(Vector2i.ZERO, full))   # 위아래 끝까지 덮어 어디를 눌러도 닫힘
	v.size = Vector2(716, v.get_combined_minimum_size().y)
	v.position = Vector2(0, full.y / 2.0 - 55.0 - v.size.y / 2.0)
	band.position = Vector2(0, v.position.y - 22.0)
	band.size = Vector2(716, v.size.y + 40.0)
	for i in range(2):
		lines[i].position = band.position + Vector2(0, i * band.size.y - 1.0)
		lines[i].size = Vector2(716, 3)
	var cards: Array = v.get_child(1).get_children()
	for cd in cards:
		cd.modulate.a = 0.0
		if not cd.has_meta("rar"):   # 등급 상자는 그대로
			cd.add_theme_stylebox_override("panel", UiTheme.box(Color("2c3c80"), Color("d9b45a"), 12, 2))
	await get_tree().process_frame   # 칸 자리가 잡힌 뒤 (상자가 배율을 되돌림)
	if not is_instance_valid(dlg):
		return
	for i in range(cards.size()):
		var cd: Control = cards[i]
		cd.pivot_offset = cd.size / 2.0
		cd.scale = Vector2(0.4, 0.4)
		var tw := cd.create_tween()
		tw.tween_interval(i * 0.06)
		tw.tween_property(cd, "modulate:a", 1.0, 0.08)
		tw.parallel().tween_property(cd, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ── 도전 탭 (레이드·탑·원정) ──
var ct := {}   # 배너와 버튼
var ct_all: Button   # [모두 도전]
var ct_cast := ["", [], 1]   # 영웅 콘텐츠 장면 [제목, 영웅들, 한 번에 싸우는 수]


func _build_contents() -> void:
	var v := VBoxContainer.new()
	v.name = "도전"
	tabs.add_child(v)
	ct_all = _btn(v, "모두 도전", func():
		var res := {}
		_claim("모두 도전", func():
			var was := [Unlocks.raid_today(game), game.tower_floor, game.hero_floor]
			Badges.duel_all(game)
			var now := [Unlocks.raid_today(game), game.tower_floor, game.hero_floor]
			var up: Array = range(3).filter(func(k): return now[k] > was[k]).map(func(k): return ["레이드 %d단계", "무한의 탑 %d층", "영웅의 탑 %d층"][k] % now[k])
			if not up.is_empty():
				res["title"] = up[0] if up.size() == 1 else "신기록!", Callable(), 0.0, res))
	ct_all.custom_minimum_size.y = 52
	ct_all.add_theme_font_size_override("font_size", 23)
	var duo := HBoxContainer.new()   # 레이드와 탑은 세로 그림 카드 둘로 나란히
	duo.add_theme_constant_override("separation", 8)
	v.add_child(duo)
	ct["raid"] = _tall(_banner(duo, 9, null, ""), _raid_draw)
	var rrow := HBoxContainer.new()
	ct["raid"]["side"].add_child(rrow)
	raid_form_btn = _btn(rrow, "편성", func(): _hero_popup("raid"))
	btn_raid = _btn(rrow, "", func():
		# 신기록 여부는 run_raid 결과의 first 로 봄)
		var r := {}
		var rn := Unlocks.raid_batch(game)
		var fee := maxf(Unlocks.raid_cost(game), 0.0) * rn
		_claim("레이드 보상", func():
			for i in range(rn):
				r.merge(Unlocks.run_raid(game))
			r["title"] = "신기록!  %d ▶ %d단계" % [r["today"] - r["first"], r["today"]] if r.get("first", 0) > 0 else "레이드 %d단계" % r.get("level", 0)
			r["next"] = ["%d단계" % (Unlocks.raid_today(game) + 1), Unlocks.raid_near(game)]
			r["mvp"] = HeroParty.mvp(game, "raid"), func():
			if r["first"] <= 0:   # 새 기록이 없으면 탑처럼 보상만
				return
			ct_cast = [Unlocks.RAID_NAMES[r["boss"]], HeroParty.team(game, "raid"), HeroParty.RAID_TEAM]
			battle_view.contest(9, ["raid_boss_%d" % r["boss"]], Unlocks.RAID_NAMES[r["boss"]], r["today"] - r["first"], r["today"], "단계", "신기록!")
			battle_view._ct.merge({"len": 4.0, "waves": ceili(ct_cast[1].size() / float(HeroParty.RAID_TEAM)), "left": 0.15 + 0.6 * Unlocks.raid_near(game)}), fee if game.gems >= fee else 0.0, r))
	btn_raid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ct["tower"] = _tall(_banner(duo, 10, null, "무한의 탑"), _tower_draw)
	var climb := func():
		var f0 := game.tower_floor
		var tr := {}
		_claim("무한의 탑", func(): Unlocks.run_tower(game); tr.merge({"title": "무한의 탑 %d층" % game.tower_floor, "next": ["%d층" % (game.tower_floor + 1), Unlocks.tower_near(game)] if game.tower_floor < Unlocks.tower_max_floor(game) else []}), func():
			if game.tower_floor == f0:   # 소탕만 한 날은 오르는 장면 없이 보상만
				return
			var tw := (f0 / 10) % 10 + 1
			var ms := BattleView.world_mons(tw).map(func(m): return "mon_%s_%d" % [m, tw])
			battle_view.contest(10, ms + ["boss_%d" % tw], "무한의 탑", f0, game.tower_floor, "층", "%d층 돌파!" % game.tower_floor), 0.0, tr)
	btn_tower = _btn(ct["tower"]["side"], "", func():
		if Unlocks.tower_can(game):
			climb.call()
		else:
			_tower_lose("무한의 탑", 10, game.tower_floor, Unlocks.tower_near(game), _grow_guide))
	var ht := _banner(v, 7, null, "영웅의 탑")
	ht["pic"].hide()
	((ht["root"].get_child(1) as TextureRect).texture as GradientTexture2D).gradient.set_color(0, Color(0.05, 0.06, 0.14, 0.8))   # 그림이 없어 글이 왼쪽 끝에서 시작함
	ct["hero"] = ht
	ht["go"] = _btn(ht["side"], "도전", func():
		if HeroParty.tower_can(game):
			_hero_climb()
		else:
			ct_cast = ["영웅의 탑", HeroParty.team(game, "tower"), HeroParty.SIZE["tower"] / 2]
			_tower_lose("영웅의 탑", 7, game.hero_floor, HeroParty.near(game), _hero_popup.bind("tower")))
	ht["row"] = HBoxContainer.new()
	ht["body"].add_child(ht["row"])
	for i in range(HeroParty.SIZE["tower"]):   # 편성한 여덟 명
		var hb := _btn(ht["row"], "", func(): _hero_popup("tower"))
		_tile(hb, Vector2(76, 92), 60)
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var e := _banner(v, 3, UiTheme.icon("res://assets/icons/tab_콘텐츠.png", 128), "원정대")   # 곡괭이는 채굴장으로
	ct["exp"] = e
	e["ad"] = _btn(e["side"], "광고 ▶\n즉시 완료", func(): _ad(func(): _claim("원정 완료", func():
		Ads.watch(game, "exp", -1)
		game.exp_cards())))
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 6)
	e["body"].add_child(slots)
	e["slots"] = slots
	for id in Unlocks.TEAMS:
		var cv := _card(slots)
		cv.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tp := Control.new()   # 글자뿐이던 팀 칸에 그 팀 영웅·펫이 걸어가는 장면
		tp.custom_minimum_size.y = 92
		tp.clip_contents = true
		tp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tp.draw.connect(func(): _team_scene(tp, tp.size, id))
		tp.ready.connect(func(): tp.create_tween().set_loops().tween_callback(func(): if tp.is_visible_in_tree(): tp.queue_redraw()).set_delay(0.04))
		cv.add_child(tp)
		var l := Label.new()
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(l)
		team_labels[id] = l
		var pb := _pbar()
		pb.show_percentage = false
		pb.custom_minimum_size.y = 10
		pb.max_value = 1.0
		cv.add_child(pb)
		e[id] = pb
		if game.exp_roles.has(id):   # 누르면 보낼 역할이 바뀜
			var rb := _btn(cv, "", func():
				Unlocks.exp_turn(game, id)
				tp.remove_meta("cast")
				_refresh())
			rb.custom_minimum_size.y = 60
			e["role_" + id] = rb
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 6)
	e["body"].add_child(hrow)
	e["body"].move_child(hrow, slots.get_index())
	e["hrow"] = hrow
	for h in Unlocks.HOUR_OPTIONS:   # 게임 시계 1시간 = 실제 1분
		var hb := _btn(hrow, "", func():
			for id in Unlocks.idle_teams(game):
				Unlocks.dispatch(game, id, h)
			_refresh())
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL


var _lost := {}   # 탑마다 마지막으로 진 [층, %]


func _tower_lose(nm: String, bg: int, f: int, near: float, then: Callable) -> void:   # 못 이기는 층: 모자란 만큼 남기고 진 뒤 할 일. 그대로면 두 번 보이지 않음
	if battle_view.in_contest():
		return
	var key := [f, int(near * 100.0)]
	if _lost.get(nm, []) != key:
		_lost[nm] = key
		battle_view.contest(bg, ["boss_%d" % ((f / 10) % 10 + 1)], nm, f + 1, f + 2, "층", "%d층 %d%%" % [f + 1, key[1]], false)
		battle_view._ct["foe"] = clampf(1.0 - near, 0.02, 0.95)
		if nm == ct_cast[0]:
			battle_view._ct["waves"] = ceili(ct_cast[1].size() / float(ct_cast[2]))
		_sfx("fail")
		await battle_view.contest_done
	then.call()


func _hero_climb() -> void:   # 닿는 층까지 한 번에
	var f0: int = game.hero_floor
	ct_cast = ["영웅의 탑", HeroParty.team(game, "tower"), HeroParty.SIZE["tower"] / 2]
	var tr := {}
	_claim("영웅의 탑", func(): HeroParty.climb(game); tr.merge({"title": "영웅의 탑 %d층" % game.hero_floor, "next": ["%d층" % (game.hero_floor + 1), HeroParty.near(game)], "mvp": HeroParty.mvp(game, "tower")}), func():
		var tw := (f0 / 10) % 10 + 1
		battle_view.contest(7, BattleView.world_mons(tw).map(func(m): return "mon_%s_%d" % [m, tw]) + ["boss_%d" % tw], "영웅의 탑", f0, game.hero_floor, "층", "%d층 돌파!" % game.hero_floor)
		battle_view._ct.merge({"waves": ceili(ct_cast[1].size() / float(ct_cast[2])), "left": 0.15 + 0.6 * HeroParty.near(game)}), 0.0, tr)


func _hero_tile(b: Button, id: String, tag: String, up := false) -> void:
	_tile_look(b, Companions.color(id) if id != "" else Color("4a5488"), id != "")
	_tile_state(b, tag, up, -1.0)
	_bust(b, id, true, "" if id == "" or Companions.lv(game, id) == 0 else "Lv%d" % Companions.lv(game, id))
	_stars(b, Companions.star(game, id), Rect2(0, b.custom_minimum_size.y - 48.0, maxf(b.size.x, b.custom_minimum_size.x), 20))


func _hero_popup(kind: String) -> void:   # 여러 영웅 편성: 위는 편성 칸(누르면 뺌), 아래는 가진 영웅(누르면 넣고 뺌)
	var raid := kind == "raid"
	var dlg := AcceptDialog.new()
	dlg.title = "레이드 편성" if raid else "영웅의 탑"
	dlg.ok_button_text = "닫기"
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	dlg.add_child(v)
	var fl := Label.new()
	fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fl.add_theme_font_size_override("font_size", 28)
	fl.add_theme_color_override("font_color", UiTheme.GOLD)
	v.add_child(fl)
	var pb := _pbar()   # 다음 층, 다음 단계까지
	pb.show_percentage = false
	pb.max_value = 1.0
	pb.step = 0.001
	pb.custom_minimum_size.y = 12
	v.add_child(pb)
	var hint := HBoxContainer.new()   # 레이드는 약점 역할, 탑은 역할 균형
	hint.alignment = BoxContainer.ALIGNMENT_CENTER
	hint.add_theme_constant_override("separation", 4 if raid else 20)
	v.add_child(hint)
	if raid:
		_pic(hint, _role_icon(HeroParty.weak(game), 30), 30)
	var hl := Label.new()
	hint.add_child(hl)
	var bl := Label.new()   # 탑의 인연
	bl.visible = not raid
	hint.add_child(bl)
	var faces := HBoxContainer.new()
	hint.add_child(faces)
	var chips := HFlowContainer.new()
	chips.alignment = FlowContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("h_separation", 16)
	chips.custom_minimum_size.y = 34
	v.add_child(chips)
	var slots := GridContainer.new()
	slots.columns = HeroParty.RAID_TEAM if raid else HeroParty.SIZE["tower"] / 2
	v.add_child(slots)
	var upd := func(): dlg.get_meta("upd").call()
	var pick := func(id: String):
		if HeroParty.toggle(game, kind, id):
			_sfx("click")
		upd.call()
		_refresh()
	var tiles: Array = []
	for i in range(HeroParty.SIZE[kind]):
		var b := _btn(slots, "", func():
			var ids := HeroParty.team(game, kind)
			if i < ids.size():
				pick.call(ids[i]))
		_tile(b, Vector2(124, 104) if raid else Vector2(156, 128), 100)
		var tr := _pic(b, null, 26)
		tr.position = Vector2(93 if raid else 125, 5)
		b.set_meta("role", tr)
		tiles.append(b)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size.x = 636
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 6
	sc.add_child(grid)
	var own: Array = Companions.all.map(func(c): return c["id"]).filter(func(id): return Companions.owned(game, id))
	own.sort_custom(func(a, b): return HeroParty._score(game, kind, a) > HeroParty._score(game, kind, b))
	var cells: Array = []
	for id in own:
		var b := _btn(grid, "", func(): pick.call(id))
		_tile(b, Vector2(100, 104), 90)
		_pic(b, _role_icon(Companions.role_i(id), 26), 26).position = Vector2(69, 5)
		cells.append(b)
	sc.custom_minimum_size.y = clampf(ceilf((own.size() - HeroParty.SIZE[kind]) / 6.0) * 108.0, 108.0, 330.0)   # 쉬는 영웅만큼만
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	v.add_child(foot)
	var auto := _btn(foot, "자동 편성", func():
		HeroParty.auto(game, kind)
		upd.call()
		_refresh())
	var up := _btn(foot, "모두 강화", func():
		if Companions.grow_all(game, HeroParty.team(game, kind)) > 0:
			_sfx("enhance")
		else:
			var no := Companions.lack(game, HeroParty.team(game, kind))
			battle_view.flash("%s가 부족합니다" % no if no != "" else "재료가 부족합니다")
		upd.call()
		_refresh())
	var go := _btn(foot, "도전", func():
		dlg.hide()
		if raid:
			btn_raid.pressed.emit()
		else:
			_hero_climb())
	for b in [auto, up, go]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 60
	dlg.set_meta("upd", func():
		var ids := HeroParty.team(game, kind)
		var bd := [] if raid else HeroParty.bonds(ids)
		var can := false
		if raid:
			_raid_btn(go)   # 다이아가 드는 입장은 여기에도 값을 적음
			can = not go.disabled
			fl.text = "%d단계" % maxi(Unlocks.raid_today(game), 1)
			pb.value = Unlocks.raid_near(game)
			var bt := HeroParty.traits(game).map(func(t): return Companions.TRAITS[t][0])
			hl.text = "약점 %s x%d   %s·%s x%s" % [Companions.ROLES[HeroParty.weak(game)], int(HeroParty.WEAK_X), bt[0], bt[1], ids.filter(func(id): return HeroParty.fits(game, id)).reduce(func(a, id): return maxf(a, HeroParty.TRAIT_X[Companions.trait_lv(game, id)]), HeroParty.TRAIT_X[0])]
			_chips(chips, Unlocks.rewards(game, "raid", Unlocks.raid_n(game)), 30)
			for q in faces.get_children():
				q.free()
			var rl := Label.new()   # 오늘 약점의 기록
			rl.text = "  최고 %d" % int(Unlocks.raid_rec(game)[HeroParty.weak(game) + 1])
			rl.add_theme_color_override("font_color", UiTheme.GOLD)
			faces.add_child(rl)
		else:
			var f: int = game.hero_floor
			var to := HeroParty.reach(game)
			can = to > f
			fl.text = "%d층  ▶  %d층" % [f, to] if can else "%d층" % f
			pb.value = 1.0 if can else HeroParty.near(game)
			hl.text = "네 역할 %d명씩 +%d층" % [HeroParty.MIX_N, roundi(log(HeroParty.MIX_X) / log(HeroParty.TOWER_STEP))]
			bl.text = "인연 %d개 +%d층" % [bd.size(), roundi(HeroParty.bond_log(game, ids) / log(HeroParty.TOWER_STEP))]
			bl.visible = not bd.is_empty()
			bl.add_theme_color_override("font_color", UiTheme.GOLD)
			for q in faces.get_children():
				q.free()
			if bd.is_empty():   # 한 명만 더 얻으면 되는 인연: 없는 영웅은 어둡게
				for x in Companions.BONDS:
					if x[1].filter(func(id): return Companions.owned(game, id)).size() == 2:
						for id in x[1]:
							_pic(faces, _comp_face(game, id), 44).modulate = Color.WHITE if Companions.owned(game, id) else Color(0.3, 0.3, 0.4)
						break
			hl.add_theme_color_override("font_color", UiTheme.GOLD if HeroParty.mixed(ids) else UiTheme.TEXT_DIM)
			var g := HeroParty.gain(f, maxi(to, f + 1))
			var mg := Options.mat_gain(game)
			_chips(chips, [[["cur_gem"], g[0]], [["mat_2"], g[1] * mg], [["book_0", "book_1", "book_2", "book_3"], g[1] * mg * Codex.eff(game, 8)]], 30)
		for i in range(tiles.size()):
			var id: String = ids[i] if i < ids.size() else ""
			_hero_tile(tiles[i], id, "약점" if raid and id != "" and Companions.role_i(id) == HeroParty.weak(game) else Companions.trait_i(id, 0) if raid and id != "" and HeroParty.fits(game, id) else "인연" if bd.any(func(x): return x.has(id)) else "")   # 레이드: 약점 역할과 보스에 통하는 특성. 한 줄이 한 팀
			tiles[i].disabled = id == ""
			tiles[i].get_meta("role").texture = null if id == "" else _role_icon(Companions.role_i(id), 26)
		for i in range(cells.size()):
			cells[i].visible = not ids.has(own[i])   # 편성한 영웅은 위 칸에만
			_hero_tile(cells[i], own[i], Companions.trait_i(own[i], 0) if raid and HeroParty.fits(game, own[i]) else "")
		var ab := HeroParty.auto_better(game, kind)   # 더 센 편성이 있으면 그것부터
		go.disabled = not can
		_hl(auto, ab)
		_hl(go, can and not ab)
		hl.visible = raid or HeroParty.mixed(ids) or ab   # 가장 센 편성에 없는 보너스는 놓친 것처럼 보이지 않게
		_hl(up, not raid and not can and not ab and ids.any(func(id): return Companions.can_up(game, id)) and not Companions.party(game).any(func(id): return Companions.can_up(game, id))))   # 막혔으면 키우기를 권함. 전투 편성을 키울 재료면 거기에 먼저
	upd.call()
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _hero_fight() -> bool:   # 레이드나 영웅의 탑 전투 중
	return battle_view.in_contest() and battle_view.contest_title() == ct_cast[0]


func _raid_btn(b: Button) -> void:   # 카드와 편성 창의 입장 단추: 횟수와 드는 다이아
	var cost := Unlocks.raid_cost(game)
	var rn := Unlocks.raid_batch(game)
	var act := "입장" if Unlocks.raid_first(game) > 0 else "소탕"   # 새 기록이 없으면 전투 없이 보상만
	var go := act if rn < 2 else "%d회 %s" % [rn, act]
	b.text = go if cost == 0.0 else ("%s   %d" % [go, int(cost) * rn] if cost > 0.0 else "내일 다시")
	b.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26) if cost > 0.0 else null
	_mid_icon(b)
	b.disabled = cost < 0.0 or game.gems < cost


func _ct_todo() -> bool:   # 원정대 위쪽에 할 일이 남았는지
	return Unlocks.raid_ready(game) or Unlocks.tower_can(game) or HeroParty.tower_can(game)


func _ct_scroll() -> void:   # 남은 일이 원정뿐이면 원정대까지 내림 (메뉴를 열 때와 보상 창을 닫을 때만)
	if is_inside_tree() and page_title.text == "도전" and page_area.visible and ct["exp"]["open"] and not _ct_todo() and not Unlocks.idle_teams(game).is_empty():
		await get_tree().process_frame
		(_find_page("도전") as ScrollContainer).ensure_control_visible(ct["exp"]["root"])


func _refresh_contents() -> void:
	var gm := game
	var kinds := {"raid": Unlocks.RAID_UNLOCK[0], "exp": Unlocks.TEAMS["t1"][1], "tower": Unlocks.TOWER_UNLOCK[0], "hero": HeroParty.TOWER_OPEN}
	var locked_seen := false
	for k in kinds:   # 여는 순서대로 — 잠긴 것은 바로 다음 것 하나만 보임
		var b: Dictionary = ct[k]
		b["open"] = gm.best >= kinds[k] or (k == "hero" and HeroParty.tower_open(gm))
		b["root"].visible = b["open"] or not locked_seen
		if b["open"]:
			_pic_lock(b["pic"], false)
			b["chips"].visible = true
			b["side"].visible = true
			if k != "hero":
				_chips(b["chips"], Unlocks.rewards(gm, k, Unlocks.raid_n(gm) if k == "raid" else 1))
		else:
			locked_seen = true
			_lock(b, kinds[k])
	var many := Badges.duels(gm) >= 2   # 둘 이상이면 한 번에
	ct_all.visible = many
	_hl(ct_all, many)
	var rs := Unlocks.raid_unlocked(gm)
	var boss: int = rs[-1] if not rs.is_empty() else 0
	ct["raid"]["title"].text = Unlocks.RAID_NAMES[boss]
	ct["raid"]["pic"].set_meta("boss", boss)
	var rpc: Control = ct["raid"]["pic"]   # 레이드만 열린 동안은 그림을 크게
	rpc.set_meta("big", (400 if ct["exp"]["open"] else 600) + _spare_h() * 0.9)
	var tpc: Control = ct["tower"]["pic"]
	tpc.set_meta("big", 400 + _spare_h() * 0.9)
	for dp in [rpc, tpc]:   # 반쪽 화면도 긴 휴대폰이면 그림을 키움
		dp.set_meta("small", 80 + _spare_h() * 0.45)
	tpc.custom_minimum_size.y = tpc.get_meta("big" if page_big else "small")
	rpc.custom_minimum_size.y = rpc.get_meta("big" if page_big else "small")
	ct["raid"]["pic"].queue_redraw()
	ct["tower"]["pic"].queue_redraw()
	if ct["raid"]["open"]:
		var rlv := Unlocks.raid_lv(gm)
		ct["raid"]["sub"].text = "최고 %d단계 · %s 약점 %d단계" % [maxi(rlv, 1), Companions.ROLES[HeroParty.weak(gm)], maxi(Unlocks.raid_today(gm), 1)]
		var rab := HeroParty.auto_better(gm, "raid")   # 더 센 편성이 있으면 그것부터
		_hl(raid_form_btn, rab)
		ct["raid"]["cnt"].text = "%d / %d" % [Unlocks.RAID_FREE + Unlocks.RAID_PAID - gm.raid_runs, Unlocks.RAID_FREE + Unlocks.RAID_PAID]
		_raid_btn(btn_raid)
		_hl(btn_raid, Unlocks.raid_ready(gm) and not rab and not many)
	if ct["tower"]["open"]:
		var can := Unlocks.tower_can(gm)
		ct["tower"]["sub"].text = "%d층" % gm.tower_floor
		var shut: bool = gm.tower_floor >= Unlocks.tower_max_floor(gm) and Unlocks.tower_sections(gm) < 3
		btn_tower.text = "%s 개방" % Formulas.label(Unlocks.TOWER_UNLOCK[Unlocks.tower_sections(gm)]) if shut else "소탕" if can and Unlocks.tower_reach(gm) == gm.tower_floor else "도전" if can or gm.tower_floor >= Unlocks.tower_max_floor(gm) else "필요 전투력 %s" % NumFmt.cp(Unlocks.tower_need(gm))
		btn_tower.disabled = not can and (shut or gm.tower_floor >= Unlocks.tower_max_floor(gm))   # 전투력이 모자라면 누를 때 강해지는 방법
		_hl(btn_tower, can and not many)   # 금색은 위에서부터 할 수 있는 것 하나만
	ct["hero"]["row"].visible = ct["hero"]["open"]
	if ct["hero"]["open"]:
		var can_up := HeroParty.tower_can(gm)
		ct["hero"]["sub"].text = "%d층" % gm.hero_floor
		ct["hero"]["go"].text = "도전" if can_up else "%d층 %d%%" % [gm.hero_floor + 1, int(HeroParty.near(gm) * 100.0)]   # 막혔으면 얼마나 찼는지. 누르면 편성 창
		_hl(ct["hero"]["go"], can_up and not many)
		var hids := HeroParty.team(gm, "tower")
		for i in range(HeroParty.SIZE["tower"]):
			_hero_tile(ct["hero"]["row"].get_child(i), hids[i] if i < hids.size() else "", "")
	var e: Dictionary = ct["exp"]
	e["slots"].visible = e["open"]
	e["hrow"].visible = e["open"] and not Unlocks.idle_teams(gm).is_empty()
	if e["open"]:
		e["sub"].text = ""
		e["ad"].visible = Ads.left(gm, "exp") > 0
		e["ad"].text = ("즉시 완료\n%d / %d" if Ads.skip(gm) else "광고 ▶ 즉시 완료\n%d / %d") % [Ads.left(gm, "exp"), Ads.SURFACES["exp"][1]]
		var idle := Unlocks.idle_teams(gm)
		for hb in e["hrow"].get_children():
			hb.disabled = idle.is_empty()
			var hrs: int = Unlocks.HOUR_OPTIONS[hb.get_index()]
			_hl(hb, hrs == (8 if Daily.count(gm, "exp") == 0 else 360) and not hb.disabled and not _ct_todo())   # 오늘 미션을 채운 뒤로는 길게
			var hsum := 0.0
			for tid in idle:
				hsum += Unlocks.exp_reward(gm, tid, hrs) * Unlocks.TICKET_GEMS
			hb.text = ("%d분  +%s" if hrs < 60 else "%d시간  +%s") % [hrs if hrs < 60 else hrs / 60, NumFmt.korean(roundf(hsum))]
			hb.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 24)
			_mid_icon(hb)
		var next_seen := false
		for id in Unlocks.TEAMS:
			var t: Array = Unlocks.TEAMS[id]
			var op := Unlocks.team_open(gm, id)
			team_labels[id].get_parent().get_parent().visible = op or not next_seen
			next_seen = next_seen or not op
			var nm: String = str(t[0]).replace("원정대 ", "")
			var left := 0.0
			if gm.exp_teams.has(id):
				left = gm.exp_teams[id]["left"]
				e[id].value = 1.0 - left / float(gm.exp_teams[id]["hours"])
				team_labels[id].text = "%s  %d분" % [nm, ceili(left)] if left <= 60.0 else "%s  %d시간" % [nm, ceili(left / 60.0)]
			else:
				e[id].value = 0.0
				team_labels[id].text = "%s  대기" % nm if op else Formulas.label(t[1]) + " 개방"
			team_labels[id].modulate.a = 1.0 if op else 0.5
			if e.has("role_" + id):
				var rb: Button = e["role_" + id]
				rb.visible = op
				rb.disabled = gm.exp_teams.has(id)
				rb.icon = UiTheme.icon("res://assets/icons/%s.png" % Unlocks.exp_icon(Unlocks.exp_role(gm, id)), 28)
				rb.tooltip_text = (Companions.ROLES + ["룬"])[Unlocks.exp_role(gm, id)]
				var rr := Unlocks.exp_role(gm, id)   # 가진 수를 함께: 모자란 것을 고름
				rb.text = "%s\n+%s" % [NumFmt.korean(floorf(gm.runes if rr == Unlocks.EXP_RUNE else gm.books[rr])), NumFmt.korean(Unlocks.exp_books(gm, id, int(gm.exp_teams[id]["hours"]) if rb.disabled else 8 if Daily.count(gm, "exp") == 0 else 360))]   # 금색으로 권하는 시간
	for k in kinds:
		ct[k]["sub"].visible = ct[k]["sub"].text != ""


# VBox 탭을 같은 이름·같은 위치의 스크롤 컨테이너로 감쌈 (탭 이름·순서 유지)
# 세로 화면 맞춤 — 넓은 글(최소 폭 300 넘음)은 줄바꿈하고 남는 폭을 채움. 아이템 칸 등 나중에 만드는 글은 _open_page 에서 다시 부름
# ponytail: 버튼이 많은 넓은 줄은 줄바꿈하지 않음(가로 스크롤로 보임) — 줄별로 HFlowContainer 로 바꾸면 해결
func _fit_portrait(n: Node) -> void:
	for c in n.get_children():
		if c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF and c.get_combined_minimum_size().x > 300:
			c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c.custom_minimum_size.x = 0
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if c is Control and c.custom_minimum_size.x > 620:   # 가로 화면 기준 고정 최소 폭(예: 1100) → 세로 화면 폭 안으로
			c.custom_minimum_size.x = 620
		_fit_portrait(c)


func _wrap_tabs_scroll() -> void:
	for c in tabs.get_children():
		if c is ScrollContainer:
			continue
		var idx := c.get_index()
		var nm := c.name
		tabs.remove_child(c)
		var sc := ScrollContainer.new()
		sc.name = nm
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.visible = true   # 탭 컨테이너가 직계 자식일 때 숨겨 둔 값을 되돌림
		sc.add_child(c)
		tabs.add_child(sc)
		tabs.move_child(sc, idx)


# ── 정보 탭 (확률 공개·가상 화폐 고지) ──
var info_label: Label
var info_box: VBoxContainer


func _build_info() -> void:
	var sc := ScrollContainer.new()
	sc.name = "정보"
	tabs.add_child(sc)
	info_label = Label.new()
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.custom_minimum_size = Vector2(1100, 0)
	info_box = VBoxContainer.new()   # G-19 — 글 덩어리 → "■ 제목"마다 카드 (장르 공통 도움말 형태). info_label 은 숨긴 원문 보관용
	info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(info_box)
	info_label.visible = false
	info_box.add_child(info_label)


const NO_PKG := ["설정", "기록", "도감", "리포트"]   # 머리에 [패키지]가 없는 화면


func _page_note(txt: String) -> void:   # 메뉴 제목 옆 알림, 2초 뒤 지움
	page_toast.text = txt
	pkg_head_btn.visible = false   # 알림이 잘리지 않게 자리를 내줌
	get_tree().create_timer(2.0).timeout.connect(func():
		if page_toast.text == txt:
			page_toast.text = ""
			pkg_head_btn.visible = not page_title.text in NO_PKG)


# 강화 한 단계마다 확실한 체감 — 전투 화면 번쩍임 + 전투력 변화 표시
var _enh_t := 0


func _enhance_buy(si: int, t: int) -> void:
	var held := Time.get_ticks_msec() - _enh_t < 500   # "승급 필요" 칸을 누르면 승급이 있는 화면으로. 누르고 있다가 상한에 닿은 것이면 그대로
	_enh_t = Time.get_ticks_msec()
	if Enhance.wait_tier(game, si, t):
		if not held:
			_open_page("성장")
		return
	var before := game.cp()
	if Enhance.buy(game, si, t):
		var after := game.cp()
		_sfx("enhance")
		_page_note("%s +%.2f%%" % [Enhance.TRACKS[t], (after / before - 1.0) * 100.0])   # 페이지가 열려 있을 때의 알림
		_boost(enh_btns[si][t], "+1")   # 아래 긴 글 대신


# ── 던전 탭 (dungeons.gd) ──
var dg_box: VBoxContainer
var dg_info: Label
var dg_btns: Array = []


var dg_all: Button
var stat_auto_chk: CheckButton   # 성장 화면의 [자동 강화]


const DG_BG := [3, 6, 7, 2, 8, 9, 10]   # 던전마다 어울리는 월드 배경 (황금 사막·화산 대장간·신전·숲·묘지·마계·마왕성)
var dg_ui: Array = []


func _build_dungeons() -> void:   # 배경 그림 배너 카드
	dg_box = VBoxContainer.new()
	dg_box.name = "던전"
	tabs.add_child(dg_box)
	var hd := HBoxContainer.new()
	dg_box.add_child(hd)
	dg_info = Label.new()
	dg_info.add_theme_font_size_override("font_size", 20)
	dg_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hd.add_child(dg_info)
	dg_all = _btn(hd, "모두 소탕", func(): _claim("소탕 완료", func(): Dungeons.sweep_all(game)))
	dg_all.custom_minimum_size.x = 150
	dg_info.custom_minimum_size.y = 48   # 단추가 사라져도 카드가 밀리지 않게
	dg_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for i in range(Dungeons.NAMES.size()):
		var b := _banner(dg_box, DG_BG[i], UiTheme.icon("res://assets/art/dg_%d.png" % i, 128), Dungeons.NAMES[i])
		dg_ui.append(b)
		dg_btns.append(_btn(b["side"], "", func():
			if Dungeons.left(game, i) > 0:
				var n := Dungeons.fresh(game, i)
				var lv := Dungeons.max_level(game)
				var show := func(): battle_view.contest(DG_BG[i], BattleView.world_mons(DG_BG[i]).map(func(m): return "mon_%s_%d" % [m, DG_BG[i]]) + ["boss_%d" % DG_BG[i]], Dungeons.NAMES[i], lv - n, lv, "단계", "%d단계" % lv)
				_claim(Dungeons.NAMES[i], func():
					while Dungeons.run(game, i):
						pass, show if n > 0 else Callable())   # 새 레벨이 있을 때만 싸우는 장면
			else:
				_ad(func(): _claim(Dungeons.NAMES[i], func(): Ads.watch(game, "dungeon", i)))))
	_refresh_dungeons()


func _refresh_dungeons() -> void:
	var gm := game
	var ok := Dungeons.max_level(gm) >= 1
	var any_ad := range(Dungeons.NAMES.size()).any(func(k): return Dungeons.ad_target(gm, k) == k)   # 던전이 함께 쓰는 광고 횟수는 머리에 한 번만
	dg_info.text = "소탕 Lv.%d%s" % [Dungeons.max_level(gm), "   %s %d / %d" % ["추가" if Ads.skip(gm) else "광고", Ads.left(gm, "dungeon"), Ads.SURFACES["dungeon"][1]] if any_ad else ""] if ok else "1-100 개방"
	var next_dg := range(Dungeons.OPEN.size()).filter(func(k): return gm.max_g < Dungeons.OPEN[k])   # 다음에 열릴 던전 하나는 미리 보임
	var hot := Dungeons.hot(gm)
	if dg_box.get_meta("hot", -1) != hot:   # 오늘 두 배인 던전을 맨 위로
		dg_box.set_meta("hot", hot)
		for i in range(dg_ui.size()):
			dg_box.move_child(dg_ui[i]["root"], i + 1)
		if hot >= 0:
			dg_box.move_child(dg_ui[hot]["root"], 1)
	var any := false
	for i in range(Dungeons.NAMES.size()):
		var b: Dictionary = dg_ui[i]
		var left := Dungeons.left(gm, i)
		var can := Dungeons.can_run(gm, i)
		any = any or can
		var locked: bool = gm.max_g < Dungeons.OPEN[i]
		b["root"].visible = not locked or i == next_dg[0]
		b["title"].text = "%s   오늘 x2" % Dungeons.NAMES[i] if i == Dungeons.hot(gm) else "%s   내일 x2" % Dungeons.NAMES[i] if i == Dungeons.hot(gm, 1) and left <= 0 else Dungeons.NAMES[i]
		b["sub"].visible = i == 2 or locked
		if i == 2:
			var dcm := Dungeons.cp_mult(gm)   # 200일차에 "누적 +12566595%" → "x12.6만"
			b["sub"].text = "전투력 +%d%%   누적 %s" % [maxi(left, 1), "x" + NumFmt.korean(dcm) if dcm >= 100.0 else "+%d%%" % roundi((dcm - 1.0) * 100.0)]
		var climb := Dungeons.fresh(gm, i) if can else 0
		b["chips"].visible = ok and (i != 2 or climb > 0)
		_chips(b["chips"], ([] if i == 2 else Dungeons.rewards(gm, i)).map(func(r): return [r[0], r[1] * maxi(left, 1) * Dungeons.hot_x(gm, i) if r[1] is float else r[1]]) + ([[["cur_gem"], climb * Dungeons.LEVEL_GEMS]] if climb > 0 else []))
		var ad := Dungeons.ad_target(gm, i) == i and Ads.left(gm, "dungeon") > 0
		b["cnt"].text = "%d / %d" % ([Ads.left(gm, "dungeon"), Ads.SURFACES["dungeon"][1]] if ad else [left, Dungeons.daily(gm)])
		b["cnt"].visible = not ad
		dg_btns[i].text = ("소탕" if Ads.skip(gm) else "광고 ▶") if ad else "내일 다시" if left <= 0 else "도전" if climb > 0 else "소탕"
		dg_btns[i].disabled = not (can or ad)
		_hl(dg_btns[i], false)
		b["root"].modulate = Color.WHITE if can or ad or locked else Color(0.55, 0.55, 0.62)
		b["side"].visible = true
		_pic_lock(b["pic"], false)
		if locked:
			_lock(b, Dungeons.OPEN[i])
	var shown: int = dg_ui.filter(func(q): return q["root"].visible).size()
	for b in dg_ui:
		b["pic"].set_meta("small", 92 + _spare_h() * 0.36 * (5 - shown) / maxf(shown, 4.0))   # 긴 휴대폰: 아직 안 열린 던전 자리를 나눠 채움
		b["pic"].set_meta("big", (138 if shown >= 5 else 184) + _spare_h() * 0.9 / maxf(shown, 4.0))
		b["pic"].custom_minimum_size = Vector2(100 if shown >= 5 or not page_big else 150, b["pic"].get_meta("big") if page_big else b["pic"].get_meta("small"))
	dg_all.visible = any
	_hl(dg_all, any)


# ── 옵션 탭 (options.gd) ──
var opt_box: VBoxContainer
var opt_info: Label
var opt_head: Label   # G-23 — 룬 보유 큰 글
var opt_runes := {}
var opt_many := false   # 재설정을 한 번에 100회
var opt_many_btns := {}
var opt_xlbl := {}   # 전용 장비 이름과 효과
var opt_slots := {}   # [시스템][칸] = [버튼, 체크박스]


func _build_options() -> void:
	opt_box = VBoxContainer.new()
	opt_box.name = "옵션"
	tabs.add_child(opt_box)
	opt_info = Label.new()
	opt_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var ohc := _card(opt_box)   # G-23 — 머리 카드: 큰 금색 룬 보유 + 아래 작은 설명
	opt_head = Label.new()
	opt_head.add_theme_font_size_override("font_size", 22)
	opt_head.add_theme_color_override("font_color", UiTheme.GOLD)
	ohc.add_child(opt_head)
	ohc.add_child(opt_info)
	for si: int in PlayerGame.SYS:
		var row0 := HBoxContainer.new()   # 전용 장비 한 줄 + 옵션 칸마다 한 줄
		row0.add_theme_constant_override("separation", 14)
		var xw := VBoxContainer.new()
		opt_box.add_child(xw)
		var xcv := _card(xw)
		xcv.get_parent().size_flags_vertical = Control.SIZE_EXPAND_FILL
		xcv.alignment = BoxContainer.ALIGNMENT_CENTER
		xcv.add_child(row0)
		_pic(row0, UiTheme.icon("res://assets/icons/sys_%d.png" % si, 40), 40)
		var xl := Label.new()
		xl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		xl.add_theme_font_size_override("font_size", 18)
		row0.add_child(xl)
		opt_xlbl[si] = xl
		var mb := _btn(row0, "100회", func():
			opt_many = not opt_many
			_refresh())
		mb.custom_minimum_size.x = 84
		opt_many_btns[si] = mb
		var rc := HBoxContainer.new()
		row0.add_child(rc)
		opt_runes[si] = rc
		var rows := VBoxContainer.new()
		opt_box.add_child(rows)
		var sl: Array = []
		for i in range(3):
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 8)
			_card(rows).add_child(h)
			h.set_meta("on", -1)
			var oic := TextureRect.new()   # 옵션 그림 + 등급
			oic.custom_minimum_size = Vector2(40, 40)
			oic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			h.add_child(oic)
			var otl := Label.new()
			otl.custom_minimum_size.x = 52
			h.add_child(otl)
			var ol := Label.new()
			ol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ol.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			ol.add_theme_font_size_override("font_size", 18)
			h.add_child(ol)
			var cb := _btn(h, "", func(): _refresh())
			cb.toggle_mode = true
			cb.toggled.connect(func(on): game.opt_locks[si][i] = on)
			_flat(cb)
			cb.custom_minimum_size.x = 48
			cb.draw.connect(func(): _draw_lock(cb, cb.size / 2.0 + Vector2(0, 2), 1.3, cb.button_pressed))
			var rb := _btn(h, "", func():
				var was0: bool = game.opts[si][i].is_empty()
				var ot0: int = int(game.opts[si][i][1]) if game.opts[si][i].size() == 2 else 0   # 등급이 오를 때마다
				if (Options.reroll_many(game, si, i, Options.batch_n(game)) if opt_many else Options.reroll(game, si, i)) and int(game.opts[si][i][1]) > ot0:
					_sfx("rare" if int(game.opts[si][i][1]) >= 4 else "enhance")
					_boost(h.get_parent(), "")   # 등급 글이 그 자리에서 바뀜
				elif was0:
					_boost(h.get_parent(), "")
				else:   # 안 올라도 돌린 티는 나게
					h.get_parent().modulate = Color(1.6, 1.6, 1.6)
					h.create_tween().tween_property(h.get_parent(), "modulate", Color.WHITE, 0.2)
				_refresh())
			_hold_repeat(rb)
			rb.draw.connect(func():   # 확정까지 찬 만큼
				if rb.get_meta("pity", 0.0) > 0.0:
					rb.draw_rect(Rect2(12, rb.size.y - 8, (rb.size.x - 24) * minf(rb.get_meta("pity"), 1.0), 3), UiTheme.GOLD))
			rb.icon = UiTheme.icon("res://assets/icons/rune.png", 24)
			rb.custom_minimum_size.x = 210
			sl.append([rb, cb, null, ol, oic, otl])
		opt_slots[si] = sl
		opt_rows[si] = [xw, rows]
	_refresh_options()


func _refresh_options() -> void:
	var gm := game
	opt_info.text = "룬 %s\n전투력 +%s · 조각 +%d%% · 재료 +%d%% · 방치 +%.1f시간" % [NumFmt.korean(gm.runes), NumFmt.pct((Options.atk_mult(gm) - 1.0) * 100.0), int(Options._sum(gm, 1) * 100.0), int(Options._sum(gm, 2) * 100.0), Options.offline_hours(gm)]
	var ohl: PackedStringArray = opt_info.text.split("\n", true, 1)   # G-23 — 첫 줄 "룬 n (출처)"을 큰 글로
	opt_head.text = ohl[0]
	opt_info.text = ohl[1] if ohl.size() > 1 else ""
	var TIER_COL := Options.TIER_RARITY.map(func(r): return Codex.rarities[r]["color"])   # 도감과 같은 색
	var firsts := []   # 화면마다 가장 위의 빈 칸 하나만 금색
	for pg: Array in [[Companions.SYS], [0, 3, 4]]:
		var es := pg.duplicate()
		es.sort_custom(func(a, b): return opt_rows[a][0].get_index() < opt_rows[b][0].get_index())
		for e: int in es:
			for i in range(3):
				if Options.slot_open(gm, e, i) and gm.opts[e][i].size() < 2 and not firsts.any(func(f): return pg.has(f[0])):
					firsts.append([e, i])
	for si: int in PlayerGame.SYS:
		_hl(opt_many_btns[si], opt_many)
		var osi: Array = [si] if si == Companions.SYS else [0, 3, 4]
		var otop: bool = opt_top.get(osi[0], osi[0]) == si
		opt_runes[si].visible = otop
		opt_many_btns[si].visible = otop and (gm.runes >= 200.0 or opt_many) and osi.any(func(os): return range(3).any(func(i): return Options.slot_open(gm, os, i) and not gm.opt_locks[os][i] and (gm.opts[os][i].size() < 2 or int(gm.opts[os][i][1]) < Options.RANK_UP.size())))   # 등급을 올릴 칸이 있을 때만
		if not opt_xlbl[si].is_visible_in_tree() and opt_xlbl[si].text != "":
			continue
		_chips(opt_runes[si], [[["rune"], floorf(gm.runes)]])
		opt_xlbl[si].text = "%s 옵션" % PlayerGame.SYSTEM_NAMES[si]
		for i in range(3):
			var o: Array = gm.opts[si][i]
			var open := Options.slot_open(gm, si, i)
			var rb: Button = opt_slots[si][i][0]
			var ol: Label = opt_slots[si][i][3]
			for w in [rb, opt_slots[si][i][1]]:
				w.visible = open
			(ol.get_parent().get_parent().get_parent() as Control).visible = open or i == 0 or Options.slot_open(gm, si, i - 1)   # 안 열린 칸은 다음 것만
			opt_slots[si][i][1].visible = open and o.size() == 2 and i == Options.PICK   # 전투력 칸은 돌려도 잃을 것이 없음
			opt_slots[si][i][1].set_pressed_no_signal(gm.opt_locks[si][i])
			if not open:
				ol.text = "초월 %d 개방" % Options.SLOT_NEED[i]
			elif o.size() == 2:
				ol.text = "%s +%s" % [Options.TYPES[int(o[0])], ("%.1f시간" % Options.VALUE[3][int(o[1])]) if int(o[0]) == 3 else "%d%%" % roundi(Options.VALUE[int(o[0])][int(o[1])] * 100.0)]
				if int(o[1]) < Options.RANK_UP.size() and int(o[0]) != 3:   # 등급이 오르면
					ol.text += "  ▶  +%d%%" % roundi(Options.VALUE[int(o[0])][int(o[1]) + 1] * 100.0)
				if page_big and int(o[1]) < Options.RANK_UP.size():
					ol.text += "\n확정까지 %s회" % NumFmt.korean(Options.up_left(gm, si, i))
			else:
				ol.text = "비어 있음"
			var oic: TextureRect = opt_slots[si][i][4]
			var otl: Label = opt_slots[si][i][5]
			oic.visible = open and o.size() == 2
			otl.visible = oic.visible
			if oic.visible:
				oic.texture = UiTheme.icon("res://assets/icons/%s.png" % ["stat_0", "frag", "mat_%d" % si, "tab_사냥"][int(o[0])], 58 if page_big else 36)
				otl.text = Options.TIER_NAMES[int(o[1])]
				otl.add_theme_color_override("font_color", TIER_COL[int(o[1])])
			ol.add_theme_color_override("font_color", UiTheme.TEXT if open and o.size() == 2 else UiTheme.TEXT_DIM)
			var tier: int = int(o[1]) if open and o.size() == 2 else -1   # 줄 바탕과 테두리도 등급 색
			var oh: Control = ol.get_parent()
			if oh.get_meta("on") != tier:
				oh.set_meta("on", tier)
				var opc: Control = oh.get_parent().get_parent()
				opc.remove_theme_stylebox_override("panel")
				var osb: StyleBox = UiTheme.tex("panel_light", 12, 8)
				if tier >= 0:
					osb = UiTheme.box(Color("34407e"), TIER_COL[tier], 10, 2)
					osb.set_content_margin_all(8)
				opc.add_theme_stylebox_override("panel", osb)
			var rn: int = Options.batch_n(gm) if opt_many else 1
			var rup: String = "" if o.size() < 2 or int(o[1]) >= Options.RANK_UP.size() else ("\n" if page_big else "   ") + "등급업 %s%%" % String.num(Options.up_chance(gm, si, i, rn) * 100.0, 2 if rn == 1 else 1 if Options.up_chance(gm, si, i, rn) < 0.1 else 0).trim_suffix(".0")   # (소수 한 자리)
			if rup != "" and not page_big and int(o[1]) >= 4:   # SSR부터는 확률이 너무 낮아 확정까지 남은 횟수로
				rup = "   확정 %s회" % NumFmt.korean(Options.up_left(gm, si, i))
			rb.text = "재설정 %d%s" % [int(Options.reroll_cost(gm, si)) * (rn if o.size() == 2 and int(o[1]) < Options.RANK_UP.size() else 1), rup]
			rb.disabled = gm.opt_locks[si][i] or gm.runes < Options.reroll_cost(gm, si) or Options.maxed(gm, si, i)
			rb.custom_minimum_size.x = 150 if page_big else 252
			rb.set_meta("pity", 0.0 if rup == "" else float(gm.opt_pity[si][i]) / ceilf(2.0 / Options.RANK_UP[int(o[1])]))
			rb.queue_redraw()
			if not rb.has_meta("ic"):
				rb.set_meta("ic", rb.icon)
			rb.icon = null if gm.opt_locks[si][i] else rb.get_meta("ic")
			if gm.opt_locks[si][i]:
				rb.text = "잠김" + rup
			elif Options.maxed(gm, si, i):
				rb.text = "최고 등급"
			elif open and o.size() < 2:
				rb.text = rb.text.replace("재설정", "부여")
			_hl(rb, open and (o.size() < 2 and firsts.has([si, i]) or Options.spare(gm, si) == i) and not rb.disabled)


# ── 강화 탭 (enhance.gd) ──
var enh_box: VBoxContainer
var enh_labels := {}
var enh_cards := {}   # 시스템별 강화 카드 (시스템 페이지로 이동)
var opt_rows := {}   # 시스템별 옵션 줄 [전용장비 줄, 옵션 줄]
var enh_btns := {}
var enh_chips := {}
var enh_all := {}
var enh_info: Label
var enh_spare := {}   # [합성, 분해]


func _build_enhance() -> void:
	enh_box = VBoxContainer.new()
	enh_box.name = "강화"
	tabs.add_child(enh_box)
	enh_info = Label.new()
	enh_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	enh_box.add_child(enh_info)
	var act := HFlowContainer.new()   # 상단 동작 버튼을 한 줄로 모음
	enh_box.add_child(act)
	# 분해·합성·펫 진화는 종류마다 [강화] 화면 안으로
	# 루프 77회차에 "골드 1 수준·전투 탭과 중복"이라 보고 지웠으나 틀림 — 1회 = 최고 스테이지 수입 15판분, 전투 탭은 공격만(골드 없음)
	# 성장 화면으로
	var ecards := HBoxContainer.new()
	ecards.add_theme_constant_override("separation", 8)
	enh_box.add_child(ecards)
	for si: int in PlayerGame.SYS:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 12, 8))
		ecards.add_child(card)
		enh_cards[si] = card
		var cv := VBoxContainer.new()
		card.add_child(cv)
		_card_head(cv, false)
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 14)
		cv.add_child(head)
		var hic := TextureRect.new()   # 무엇의 배율인지 그림으로
		hic.texture = UiTheme.icon("res://assets/icons/sys_%d.png" % si, 44)
		hic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		head.add_child(hic)
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 28)
		l.add_theme_font_override("font", UiTheme.disp())
		l.add_theme_color_override("font_color", UiTheme.GOLD)
		head.add_child(l)
		enh_labels[si] = l
		var chips := HBoxContainer.new()
		chips.add_theme_constant_override("separation", 14)
		chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chips.alignment = BoxContainer.ALIGNMENT_END
		head.add_child(chips)
		enh_chips[si] = chips
		var tg := GridContainer.new()
		tg.columns = 2
		cv.add_child(tg)
		var bl: Array = []
		for t in range(Enhance.TRACKS.size()):
			var tb := _btn(tg, "", func(): _enhance_buy(si, t))
			tb.visible = not Enhance.off(si, t)
			_tile(tb, Vector2(0, 84), 64)
			tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tb.add_theme_font_size_override("font_size", 18)
			tb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			tb.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			tb.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
			tb.icon = UiTheme.icon("res://assets/icons/%s.png" % _enh_icon(si, t), 96 if si == Companions.SYS else 64)
			tb.add_theme_constant_override("icon_max_width", 96 if si == Companions.SYS else 64)
			tb.add_theme_font_size_override("font_size", 22)
			tb.add_theme_color_override("icon_normal_color", Color.WHITE)
			tb.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)   # 못 사도 드는 양은 읽히게
			tb.add_theme_color_override("icon_disabled_color", Color(0.75, 0.75, 0.8))
			_hold_repeat(tb)
			var gl := Label.new()   # 올리면 얼마나 세지는지
			gl.name = "gain"
			gl.set_anchors_preset(Control.PRESET_FULL_RECT)
			gl.anchor_top = 0.5
			gl.offset_right = -14.0
			gl.offset_top = 1.0
			gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			gl.add_theme_font_size_override("font_size", 18)
			gl.add_theme_color_override("font_color", Color("7dff8a"))
			gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tb.add_child(gl)
			var sl := Label.new()   # 비용이나 막힌 까닭은 작은 글로
			sl.name = "sub"
			sl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			sl.anchor_top = 0.5
			sl.offset_left = 92.0
			sl.offset_top = 1.0
			sl.add_theme_font_size_override("font_size", 18)
			sl.add_theme_color_override("font_color", Color("d3daf8"))
			sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tb.add_child(sl)
			bl.append(tb)
		enh_btns[si] = bl
		var mrow := HBoxContainer.new()   # 남는 장수 쓰는 버튼
		mrow.add_theme_constant_override("separation", 8)
		enh_all[si] = _btn(cv if si == 2 else tg, "모두 강화", func():
			if not Enhance.any_all(game, si) and si == 2 and Enhance.swap_worth(game):   # 쓸 곳 없이 쌓인 재료가 있으면 먼저 교환
				_claim("재료 교환", func(): Enhance.swap(game))
				return
			if not Enhance.any(game, si) and si == 2 and Enhance.rune_gain(game) >= 1.0:
				_claim("재료 교환", func(): Enhance.swap_rune(game))
				return
			if not Enhance.any_all(game, si):   # 재료가 없을 때는 얻는 곳으로
				_open_page("던전")
				return
			game._cp = -1.0
			var ex := game.cp()
			var en := 0
			for so in ([si] if si == Companions.SYS else Enhance.gear(game)):   # 장비·펫·유물은 한 번에
				var lvs := func(): return range(Enhance.TRACKS.size()).map(func(t): return Enhance.lvl(game, so, t))
				var e0: Array = lvs.call()
				en += Enhance.all(game, so)
				_boost_diff(enh_btns[so], e0, lvs.call())
				if so != Companions.SYS:   # 목록의 별 강화도 함께
					Codex.upgrade_all(game, so)
			if en > 0:
				_sfx("enhance")
				game._cp = -1.0
				_boost(enh_all[si], "전투력 " + _mult_text(game.cp() / ex))
			_refresh())
		enh_all[si].size_flags_horizontal = Control.SIZE_EXPAND_FILL   # 돌파가 있던 넷째 칸으로
		cv.add_child(mrow)
		var syb := _btn(mrow, "합성", func():
			var sm := Enhance.synth(game, si)
			battle_view.flash("합성  상위 %s장" % NumFmt.korean(float(sm)))
			_sfx("enhance")
			_refresh())
		var mlb := _btn(mrow, "분해", func():
			_claim("분해", func():
				if Enhance.melt(game, si) == 0:
					battle_view.flash("분해할 것이 없습니다")))
		for mb in mrow.get_children():
			mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			mb.custom_minimum_size.y = 56
		enh_spare[si] = [syb, mlb]
	_refresh_enhance()   # 첫 화면부터 글자가 보이게


func _enh_icon(si: int, t: int) -> String:   # 강화 종류마다 드는 재료 그림
	return ["cur_gold", "sys_%d" % si, "mat_%d" % si][t]


func _seg_dot(titles: Dictionary, si: int, on: bool) -> void:   # 위 버튼에 ▲ (할 수 있는 강화가 있음)
	if titles.has(si):
		var b: Button = titles[si]
		_dot_on(b, on)


func _refresh_enhance() -> void:
	var gm := game
	enh_info.text = "강화 전투력 x%s" % NumFmt.korean(Enhance.total_mult(gm))
	for si: int in PlayerGame.SYS:
		if enh_labels[si].is_visible_in_tree() or enh_labels[si].text == "":
			var esm := Enhance.shown_mult(gm, si)
			enh_labels[si].text = "전투력 " + ("x%s" % NumFmt.korean(esm) if esm >= 100.0 else "x%.2f" % esm)
			_chips(enh_chips[si], [1, 2].map(func(t): return [[_enh_icon(si, t)], floorf(Enhance.have(gm, si, t))]))
			for t in range(Enhance.TRACKS.size()):
				var b: Button = enh_btns[si][t]
				var n := Enhance.lvl(gm, si, t)
				var done: bool = n >= Enhance.cap(gm, t)
				var can := Enhance.can_buy(gm, si, t)
				var more := ""
				var wtier: bool = Enhance.wait_tier(gm, si, t)
				if wtier:
					more = "승급 필요"
				elif done and t > 0 and Enhance.cap_stage(gm, t) > 0:
					more = Formulas.label(Enhance.cap_stage(gm, t)) + " 돌파"
				b.text = "%s %d/%d\n " % [Enhance.TRACKS[t], n, Enhance.cap(gm, t)]
				(b.get_node("sub") as Label).text = "%s" % [more if more != "" else "최대" if done else NumFmt.korean(ceilf(Enhance.cost(gm, si, t)))]
				b.disabled = not can and not wtier
				b.theme_type_variation = "SubButton" if wtier else ""
				_maxed(b, done and not wtier)   # 스테이지에 막힌 만렙도 다 찬 칸으로
				(b.get_node("gain") as Label).text = "" if done else "+%.1f%%" % (Enhance.gain(gm, si, t) * 100.0)
				_tile_state(b, "", can, 1.0 if done else Enhance.have(gm, si, t) / Enhance.cost(gm, si, t))
			var get_mat: bool = not Enhance.any_all(gm, si) and Dungeons.can_run(gm, 1) and range(1, Enhance.TRACKS.size()).any(func(t): return Enhance.lvl(gm, si, t) < Enhance.cap(gm, t))
			var swp574: bool = si == 2 and not Enhance.any(gm, si) and Enhance.swap_worth(gm)
			var to_rune := Enhance.rune_gain(gm) if si == 2 and not swp574 and not Enhance.any(gm, si) else 0.0   # 영웅도 모두 최대면 룬으로
			enh_all[si].text = ("재료 교환\n+%s" if Enhance.swap_to(gm) < 0 else "재료 교환\n훈련서 +%s") % NumFmt.korean(Enhance.swap_gain(gm)) if swp574 else "재료 교환\n룬 +%s" % NumFmt.korean(to_rune) if to_rune >= 1.0 else "재료 얻기" if get_mat else "모두 강화"
			enh_all[si].disabled = not get_mat and not swp574 and to_rune < 1.0 and not Enhance.any_all(gm, si)
			var spare := [0, 0]   # [합성할 수 있는지, 분해할 수 있는지]
			for k in range(Formulas.GRADE_COUNT):
				var ex: int = int(gm.holdings[si][k]) - Formulas.STAR_COPIES[-1]
				spare[0] += int(ex >= Enhance.SYNTH_N and k < gm.pool_top())
				spare[1] += int(ex > 0)
			if spare[0] > 0:
				enh_spare[si][0].text = "합성  상위 %s장" % NumFmt.korean(float(Enhance.synth(gm, si, true)))
			if spare[1] > 0:
				enh_spare[si][1].text = "분해  조각 %s" % NumFmt.korean(float(Enhance.melt(gm, si, true)))
			for q in range(2):
				enh_spare[si][q].disabled = spare[q] == 0
				if enh_spare[si][q].visible != (spare[q] > 0):
					_refresh_stage.call_deferred()
				enh_spare[si][q].visible = spare[q] > 0
			var lv_first: bool = si == Companions.SYS and Companions.party(gm).any(func(id): return Companions.can_up(gm, id))   # 영혼석은 편성 영웅 레벨에 쓰는 쪽이 더 셈
			_hl(enh_all[si], (Enhance.worth(gm, si) and not lv_first) or swp574 or to_rune >= 1.0 or get_mat)   # 재료까지 다 쓰면 던전으로 이어짐
		_seg_dot(enh_titles, si, Enhance.dot(gm, si) and not (si == Companions.SYS and Badges.hero_mats(gm)))
		_seg_dot(opt_titles, si, Options.dot(gm, si))


# ── 보유 탭 (장비·유물 등 이름 목록) ──


# ── 도감 탭 (구역·월드 보스) ──
func _build_codex() -> void:
	var sc := ScrollContainer.new()
	sc.name = "도감"
	tabs.add_child(sc)
	var cvb := VBoxContainer.new()   # 아이템 도감 요약 + 기존 구역 보스 도감
	sc.add_child(cvb)
	item_codex_label = _bar(cvb)[1]
	cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ctr := HBoxContainer.new()   # 작은 숫자 줄 → 종류별 칸 (막대는 모은 비율, 누르면 그 화면)
	ctr.add_theme_constant_override("separation", 4)
	cvb.add_child(ctr)
	for cs in Codex.SYS + [Companions.SYS]:
		var csn: String = PlayerGame.SYSTEM_NAMES[cs]
		var ctb := _btn(ctr, "", func(): _open_page(csn))
		ctb.icon = UiTheme.icon("res://assets/icons/sys_%d.png" % cs, 56)
		_tile(ctb, Vector2(100, 130), 56)
		_tile_look(ctb, UiTheme.GOLD, false)
		ctb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		codex_tiles[cs] = ctb
	var cgo := HFlowContainer.new()
	cvb.add_child(cgo)
	codex_btn = _btn(cgo, "", func():   # 도감 달성 보상
		_claim("도감 보상", func(): Items.codex_claim(game)))
	codex_btn.custom_minimum_size = Vector2(300, 52)
	codex_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for gs in Items.SYS:
		var gname: String = PlayerGame.SYSTEM_NAMES[gs]
		var gb := _btn(cgo, "%s 도감 ▶" % gname, func(): _open_page(gname))
		if ResourceLoader.exists("res://assets/icons/sys_%d.png" % gs):   # 종류 아이콘
			gb.icon = UiTheme.icon("res://assets/icons/sys_%d.png" % gs)
	var wsr := GridContainer.new()
	mon_label = Label.new()
	mon_label.add_theme_font_size_override("font_size", 20)
	mon_label.add_theme_color_override("font_color", UiTheme.GOLD)
	cvb.add_child(mon_label)
	wsr.columns = 2
	wsr.add_theme_constant_override("h_separation", 4)
	wsr.add_theme_constant_override("v_separation", 4)
	cvb.add_child(wsr)
	for w in range(1, Formulas.WORLDS + 1):
		var wp := PanelContainer.new()
		wp.tooltip_text = "월드 %d  %s\n몬스터: %s" % [w, WorldData.world_name(w), " · ".join(BattleView.world_mons(w).map(func(m): return BattleView.mon_name(m, w)))]
		wsr.add_child(wp)
		var wsk := TextureRect.new()
		_late_bg(wsk, w)
		wsk.texture_filter = UiTheme.FILTER
		wsk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		wsk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		wsk.clip_contents = true
		wsk.custom_minimum_size = Vector2(0, 126)
		wp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wp.add_child(wsk)
		var wbo := TextureRect.new()
		wbo.texture = UiTheme.sprite("boss_%d" % w)
		wbo.texture_filter = UiTheme.FILTER
		wbo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		wbo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		wbo.flip_h = true
		wbo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		wbo.offset_top = 6
		wbo.offset_left = 180
		wsk.add_child(wbo)
		var wgl := Label.new()   # G-20 — 칸 오른쪽 위에 그 월드의 소환 최고 등급 (글 목록 대신)
		wgl.text = Codex.rarities[Codex.rarity_of_grade(Formulas.max_grade(w))]["name"]
		wgl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		wgl.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		wgl.offset_right = -8
		wgl.add_theme_color_override("font_color", Codex.rarities[Codex.rarity_of_grade(Formulas.max_grade(w))]["color"].lightened(0.3))
		wgl.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.08))
		wgl.add_theme_constant_override("outline_size", 9)
		wgl.add_theme_font_size_override("font_size", 18)
		wsk.add_child(wgl)
		var wnl := Label.new()
		wnl.text = "%d  %s" % [w, WorldData.world_name(w)]
		wnl.position = Vector2(8, 2)
		wnl.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.08))
		wnl.add_theme_constant_override("outline_size", 9)
		wnl.add_theme_font_size_override("font_size", 18)
		wsk.add_child(wnl)
		wp.set_meta("title", wnl)
		var wmr := HBoxContainer.new()   # 그 월드 몬스터 3종 (하늘 칸 왼쪽 아래, 용사 쪽을 보게 좌우 반전)
		wmr.add_theme_constant_override("separation", 0)
		wmr.position = Vector2(6, 58)
		wsk.add_child(wmr)
		for mn in BattleView.world_mons(w):
			var wmt := TextureRect.new()
			wmt.texture = UiTheme.sprite("mon_%s_%d" % [mn, w])
			wmt.texture_filter = UiTheme.FILTER
			wmt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			wmt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			wmt.flip_h = true
			wmt.custom_minimum_size = Vector2(54, 54)
			wmt.tooltip_text = BattleView.mon_name(mn, w)   # 마우스를 올리면 몬스터 이름
			wmt.set_meta("mon", mn)   # 잠김 여부에 따라 툴팁을 다시 쓰려고 몬스터 키 보관
			wmt.mouse_filter = Control.MOUSE_FILTER_PASS   # 툴팁이 뜨게 (칸 툴팁은 그 밖 영역에서)
			wmr.add_child(wmt)
		var wmb := _pbar()   # 몬스터 도감이 얼마나 찼는지
		wmb.show_percentage = false
		wmb.max_value = 4 * Codex.MON_STEPS.size()
		wmb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wsk.add_child(wmb)
		wmb.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		wmb.offset_left = 8
		wmb.offset_right = -8
		wmb.offset_top = -13
		wmb.offset_bottom = -5
		wp.set_meta("mbar", wmb)
		wp.set_meta("sky", [wsk, wmr])
		var wgo := Button.new()   # 누르면 큰 그림과 몬스터 이름
		wgo.flat = true
		wgo.focus_mode = Control.FOCUS_NONE
		wgo.pressed.connect(_world_view.bind(w))
		wp.add_child(wgo)
		wp.set_meta("go", wgo)
		world_cells.append(wp)
	codex_label = Label.new()
	codex_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	codex_label.custom_minimum_size = Vector2(1100, 0)
	cvb.add_child(codex_label)
	codex_label.visible = false   # 맨 아래 덩그러니 남던 글


# ── 리포트 탭 ──
func _build_report() -> void:
	var v := VBoxContainer.new()
	v.name = "리포트"
	tabs.add_child(v)
	report_label = Label.new()
	report_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	report_pic = Control.new()   # 숫자뿐이던 기록 화면에 내 용사와 영웅·펫
	report_pic.custom_minimum_size.y = 260
	report_pic.set_meta("small", 200)
	report_pic.set_meta("big", 520)
	banner_pics.append(report_pic)
	report_pic.clip_contents = true
	report_pic.draw.connect(func():
		_team_draw(report_pic, report_pic.size)
		report_pic.draw_rect(Rect2(Vector2.ONE, report_pic.size - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)
		_pic_text(report_pic, Vector2(16, 36), Formulas.label(game.g), 28, UiTheme.GOLD)
		_pic_text(report_pic, Vector2(16, 64), "전투력 %s" % NumFmt.cp(game.cp() * game.ad_buff()), 20, UiTheme.TEXT))
	v.add_child(report_pic)
	var rpc := _card(v)   # G-24 — 장르 공통 기록 화면: 큰 결과 + "항목 | 값" 표
	report_head = Label.new()
	report_head.add_theme_font_size_override("font_size", 22)
	report_head.add_theme_color_override("font_color", UiTheme.GOLD)
	rpc.add_child(report_head)
	report_grid = GridContainer.new()
	report_grid.columns = 3
	report_grid.add_theme_constant_override("h_separation", 8)
	report_grid.add_theme_constant_override("v_separation", 8)
	rpc.add_child(report_grid)
	report_label.visible = false
	rpc.add_child(report_label)
	var rb := HBoxContainer.new()
	v.add_child(rb)
	_btn(rb, "공유 이미지 저장", func(): save_card()).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_msg = Label.new()
	rb.add_child(card_msg)
	card_msg.visible = false


func _left_shade(ci: CanvasItem, sz: Vector2, w := 340.0) -> void:   # 배너 왼쪽 글자 뒤를 어둡게
	var a := Color(0.04, 0.05, 0.16, 0.75)
	ci.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, sz.y), Vector2(0, sz.y)]), PackedColorArray([a, Color(a, 0.0), Color(a, 0.0), a]))


func _pic_text(ci: CanvasItem, at: Vector2, t: String, fs: int, col: Color) -> void:   # 테두리 있는 글
	var ft := get_theme_default_font()
	ci.draw_string_outline(ft, at, Lang.s(t), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(6, fs / 4), Color(0.03, 0.03, 0.1, col.a))
	ci.draw_string(ft, at, Lang.s(t), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _ev_draw(ci: CanvasItem, sz: Vector2, art: String) -> void:   # 룰렛은 돌고, 주사위는 튀고, 빙고는 흔들림
	var k := ["ev_wheel", "ev_dice", "ev_bingo"].find(art)
	var left: int = [Daily.roulette_left(game), Daily.dice_left(game), Daily.bingo_left(game)][k]
	var bg := UiTheme.backdrop([4, 7, 1][k])
	var tex: Texture2D = load("res://assets/art/%s.png" % art)
	ci.set_meta("kept", [bg, tex])
	var dim := 1.0 if left > 0 else 0.5
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.7), bs), false, Color(0.6, 0.6, 0.75) * Color(dim, dim, dim, 1.0))
	var t := Time.get_ticks_msec() / 1000.0 if left > 0 else 0.0
	var h := sz.y - 36.0
	var at := Vector2(sz.x / 2.0, h / 2.0 + 2.0)
	if left > 0:
		UiTheme.rays(ci, at, sz.x * 0.6, Color(1.0, 0.88, 0.45, 0.45), t)
	var hop := absf(sin(t * 2.6)) * h * 0.1 if k == 1 else 0.0
	ci.draw_set_transform(at - Vector2(0, hop - h * 0.04), t * 0.9 if k == 0 else 0.08 * sin(t * 2.0) if k == 2 else 0.12 * sin(t * 2.6), Vector2.ONE)
	var d := h * 0.84
	ci.draw_texture_rect(tex, Rect2(-d / 2.0, -d / 2.0, d, d), false, Color(dim, dim, dim))
	ci.draw_set_transform(Vector2.ZERO)
	ci.draw_rect(Rect2(0, sz.y - 34.0, sz.x, 34.0), Color(0.05, 0.05, 0.16, 0.82))
	_mid_text(ci, sz.y - 10.0, sz.x, ["룰렛", "주사위", "빙고"][k] + "  " + _left_text("%d회", left) + "  ·  " + "%d일 남음" % Daily.week_days_left(game) if k == Daily.week_event(game) else "다음 주   " + ["룰렛", "주사위", "빙고"][k], 19, UiTheme.GOLD if left > 0 else UiTheme.TEXT_DIM)


func _draw_bar_box(ci: CanvasItem, r: Rect2, frac: float) -> void:   # 직접 그리는 막대도 메뉴 막대와 같은 홈과 채움
	ci.draw_style_box(get_theme_stylebox("background", "ProgressBar"), r)
	if frac > 0.0:
		ci.draw_style_box(get_theme_stylebox("fill", "ProgressBar"), Rect2(r.position, Vector2(maxf(6.0, r.size.x * minf(frac, 1.0)), r.size.y)))


func _draw_bar(ci: CanvasItem, r: Rect2, a: float, b: float, txt := "") -> void:   # txt: 막대 글을 바꿀 때 / 배너 위 진행 막대
	_draw_bar_box(ci, r, a / b)
	var t := txt if txt != "" else "%d / %d" % [int(a), int(b)]
	_pic_text(ci, r.position + Vector2((r.size.x - get_theme_default_font().get_string_size(Lang.s(t), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x) / 2.0, r.size.y - 4.0), t, 16, Color.WHITE)


func _growth_draw(ci: CanvasItem, sz: Vector2) -> void:   # 성장 패스 배너: 승급 단, 용사, 다음 보상까지
	var bg := UiTheme.backdrop(2)
	ci.set_meta("bg", bg)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.75), bs), false, Color(0.8, 0.75, 0.95))
	battle_view.draw_hero(ci, Vector2(sz.x - 120.0, sz.y - 38.0), minf(0.95, sz.y / 190.0), game.owned)
	var big := sz.y > 140.0
	_left_shade(ci, sz)
	_pic_text(ci, Vector2(16, 34 if big else 26), "성장 패스", 20 if big else 17, UiTheme.TEXT)
	_pic_text(ci, Vector2(16, 74 if big else 58), "승급 %d단" % game.tier, 34 if big else 25, UiTheme.GOLD)
	for rw in Passes.rows("성장"):
		if game.tier < rw["req"]:
			_draw_bar(ci, Rect2(14, sz.y - 30.0, sz.x - 28.0, 20), game.tier, rw["req"])
			break
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # 다른 배너와 같은 금색 테두리


func _sevent_draw(ci: CanvasItem, sz: Vector2) -> void:   # 시즌 이벤트 띠: 시즌 배경 앞의 용사
	var bg: Texture2D = load("res://assets/art/season_%d.jpg" % (game.season_idx % Passes.THEMES.size()))
	ci.set_meta("bg", bg)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.75), bs), false)
	battle_view.draw_hero(ci, Vector2(sz.x - 120.0, sz.y - 14.0), minf(0.95, sz.y / 180.0), game.owned)
	_left_shade(ci, sz)
	_pic_text(ci, Vector2(16, 36), "시즌 이벤트  ·  %d일 남음" % maxi(WorldOpen.DAYS - (game.day - game.wopen_day), 0), 20, UiTheme.TEXT)
	_pic_text(ci, Vector2(16, 78), Passes.theme(game.season_idx), 32, UiTheme.GOLD)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _wopen_draw(ci: CanvasItem, sz: Vector2) -> void:   # 월드 오픈 이벤트 띠: 배경 앞 몬스터와 보스, 이름, 남은 날
	if game.wopen_season > 0:
		_sevent_draw(ci, sz)
		return
	var w := clampi(game.wopen_world, 1, Formulas.WORLDS)
	var bg := UiTheme.backdrop(w)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.85), bs), false, Color(0.85, 0.85, 0.92))
	var x := sz.x - 8.0
	for m in ["boss_%d" % w] + BattleView.world_mons(w).map(func(q): return "mon_%s_%d" % [q, w]):
		var t := UiTheme.sprite(m)
		var h := (150.0 if m.begins_with("boss") else 76.0) * minf(1.5, sz.y / 170.0)   # 그림이 커지면 몬스터도 크게
		var mw := h * t.get_width() / t.get_height()
		x -= mw
		ci.draw_texture_rect(t, Rect2(x, sz.y - h - 8.0, -mw, h), false)   # 너비가 음수면 좌우 반전 (왼쪽을 봄)
	_left_shade(ci, sz)
	_pic_text(ci, Vector2(16, 36), "%s  ·  %d일 남음" % ["월드 %d 오픈" % w if w > 1 else "신규 모험단 이벤트", maxi(WorldOpen.DAYS - (game.day - game.wopen_day), 0)], 20, UiTheme.TEXT)
	_pic_text(ci, Vector2(16, 78), WorldData.world_name(w), 32, UiTheme.GOLD)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # 다른 배너와 같은 금색 테두리


func _season_draw(ci: CanvasItem, sz: Vector2) -> void:   # 시즌 패스 배너: 시즌 배경 앞의 용사, 이름, 남은 날
	var bg: Texture2D = load("res://assets/art/season_%d.jpg" % (game.season_idx % Passes.THEMES.size()))
	ci.set_meta("bg", bg)   # 그림을 놓으면 화면에 나오기 전에 풀려 하얗게 보임
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.75), bs), false)
	battle_view.draw_hero(ci, Vector2(sz.x - 120.0, sz.y - 38.0), minf(0.95, sz.y / 190.0), game.owned)
	_left_shade(ci, sz)
	var big := sz.y > 140.0   # 성장 패스 배너와 같은 크기와 자리
	_pic_text(ci, Vector2(16, 34 if big else 26), "시즌 %d  ·  %d일 남음" % [game.season_idx + 1, Passes.SEASON_DAYS - (game.day - 1) % Passes.SEASON_DAYS], 20 if big else 17, UiTheme.TEXT)
	_pic_text(ci, Vector2(16, 74 if big else 58), Passes.theme(game.season_idx), 34 if big else 25, UiTheme.GOLD)
	var pst := Passes.season_step(game)
	_draw_bar(ci, Rect2(14, sz.y - 30.0, sz.x - 28.0, 20), pst[1], pst[2], "%d단계   미션 %d / %d점" % pst if pst[0] < 30 else "30단계")
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # 다른 배너와 같은 금색 테두리


func _doll_place(box: Control) -> void:   # 착용 칸 자리: 낮으면 한 줄, 높으면 양옆 세 칸씩
	var big := box.size.y > 200.0
	var n := eq_slots.size()
	var w := 124.0 if big else (box.size.x - 4.0 * (n - 1)) / maxi(n, 1)
	for k in range(n):
		var b: Button = eq_slots[k]
		b.size = Vector2(w, 154.0)
		b.position = Vector2(12.0 if k < 3 else box.size.x - w - 12.0, 10.0 + (k % 3) * 158.0) if big else Vector2(k * (w + 4.0), 0.0)
	box.queue_redraw()


func _doll_draw(ci: CanvasItem, sz: Vector2) -> void:
	if sz.y <= 200.0:
		return
	_stage_draw(ci, sz, sz.x / 2.0, 2.3)


func _stage_draw(ci: CanvasItem, sz: Vector2, x: float, k: float, world := 0) -> void:   # world: 0 이면 지금 소환 월드 / 월드 배경, 금빛 발판, 그 위의 용사
	var bg := UiTheme.backdrop(world if world > 0 else game.pool_world())
	ci.set_meta("bg", bg)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.55, 0.55, 0.7))
	var foot := Vector2(x, sz.y - 17.0 * k)
	_disc(ci, foot, Vector2(52.0, 13.0) * k, Color(1.0, 0.85, 0.4, 0.22), Color(1.0, 0.85, 0.4, 0.8))
	battle_view.draw_hero(ci, foot, k, game.owned)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _relic_draw(ci: CanvasItem, sz: Vector2) -> void:
	if sz.y < 100.0:
		return
	var low := sz.y < 200.0   # 기본 크기: 한 줄로
	_stage_draw(ci, sz, sz.x / 2.0, 1.0 if low else 1.5)
	var own := Codex.list(4).filter(func(x): return Codex.copies(game, x["id"]) > 0)
	own.sort_custom(func(a, b): return [a["rarity"], Codex.lv(game, a["id"])] > [b["rarity"], Codex.lv(game, b["id"])])
	own += Codex.list(4).filter(func(x): return Codex.copies(game, x["id"]) == 0)   # 모자란 자리는 아직 없는 유물의 그림자
	var kept: Array = []   # 그림이 그려질 때까지 붙잡아 둠
	for i in range(mini(own.size(), 6)):
		var side := -1.0 if i % 2 == 0 else 1.0
		var r := i / 2
		var at := Vector2(sz.x / 2.0 + side * (108.0 + r * 78.0), sz.y * 0.52) if low else Vector2(sz.x / 2.0 + side * (118.0 + r * 66.0), [150.0, 82.0, 176.0][r])
		var has := Codex.copies(game, own[i]["id"]) > 0
		var col := Codex.color(own[i]["id"])
		for g in range(4):
			ci.draw_circle(at, 52.0 - g * 9.0, Color(col.r, col.g, col.b, 0.13 if has else 0.0))
		var t := UiTheme.icon(Codex.icon(own[i]["id"]), 78)
		kept.append(t)
		ci.draw_texture(t, at - t.get_size() / 2.0, Color.WHITE if has else Color(0.1, 0.12, 0.24, 0.85))
	ci.set_meta("kept", kept)


func _chip_lit(b: Button, on: bool) -> void:   # 전투 화면 칩: 켜져 있으면 금색 테두리와 글자
	if int(b.get_meta("lit", -1)) == int(on):
		return
	b.set_meta("lit", int(on))
	UiTheme.overlay(b, false)
	if on:
		for st in ["normal", "hover", "pressed"]:
			var sb := UiTheme.box(Color(0.07, 0.09, 0.2, 0.85), UiTheme.GOLD, 12, 2)
			sb.set_content_margin_all(6)
			b.add_theme_stylebox_override(st, sb)
	for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(cn, UiTheme.GOLD if on else Color.WHITE)


func _dot_on(b: Control, on: bool) -> void:   # 단추 오른쪽 위 빨간 점 (글자 "▲" 대신)
	var d := b.get_node_or_null("dot") as Panel
	if d == null:
		if not on:
			return
		d = mail_dot.duplicate()
		d.name = "dot"
		b.add_child(d)
	var ds := mail_dot.size
	d.anchor_left = 1.0
	d.anchor_right = 1.0
	d.anchor_top = 0.0
	d.anchor_bottom = 0.0
	var dx := 30.0 if b.has_meta("line") else 13.0   # 밑줄 탭은 칸 모서리와 스크롤 막대에서 떨어뜨림
	d.offset_left = -dx
	d.offset_right = ds.x - dx
	d.offset_top = 1.0
	d.offset_bottom = 1.0 + ds.y
	d.visible = on and not (b.has_meta("line") and b.get_meta("tab_on", 0) == 1)


func _team_draw(ci: CanvasItem, sz: Vector2) -> void:   # 배경 앞에 선 영웅·펫 (리포트, 공유 이미지)
	var bg := UiTheme.backdrop(game.pool_world())
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.85), bs), false, Color(0.78, 0.78, 0.88))
	var team: Array = Companions.party(game)
	team.reverse()   # 첫 칸이 오른쪽 맨 앞
	var pet := Codex.pet(game)
	if pet != "":
		team.append("pet")
	var u := minf(sz.y / (200.0 if sz.x > sz.y * 4.5 else 260.0), sz.x / (team.size() * 112.0 + 30.0))
	for k in range(team.size()):
		var foot := Vector2(sz.x * 0.5 + (k - (team.size() - 1) / 2.0) * 112.0 * u, sz.y - 20.0 * u)
		ci.draw_set_transform(foot, 0.0, Vector2(1.0, 0.25))
		ci.draw_circle(Vector2.ZERO, 46.0 * u, Color(0, 0, 0, 0.35))
		ci.draw_set_transform(Vector2.ZERO)
		var h := (96.0 if team[k] == "pet" else 158.0) * u
		var t := UiTheme.icon(Codex.icon(pet) if team[k] == "pet" else Companions.illust(game, team[k]), roundi(h))
		var w := h * t.get_width() / t.get_height()
		ci.draw_texture_rect(t, Rect2(foot - Vector2(w / 2.0, h), Vector2(w, h)), false)


func _card_draw(ci: CanvasItem) -> void:   # 공유 이미지 1200x675
	_team_draw(ci, Vector2(1200, 520))
	_pic_text(ci, Vector2(40, 72), "돈무한 모험단 키우기", 44, UiTheme.GOLD)
	ci.draw_rect(Rect2(0, 520, 1200, 155), Color("141a3c"))
	ci.draw_rect(Rect2(0, 518, 1200, 4), UiTheme.GOLD)
	var cells := [["최고 기록", Formulas.label(game.best)], ["전투력", NumFmt.cp(game.cp() * game.ad_buff())], ["소환", "%s회" % NumFmt.korean(game.total_pulls)], ["패키지 정가", "₩" + NumFmt.korean(game.spent_total)], ["실제 결제", "0원"]]
	for k in range(cells.size()):
		_pic_text(ci, Vector2(40 + k * 232, 570), cells[k][0], 24, UiTheme.TEXT_DIM)
		_pic_text(ci, Vector2(40 + k * 232, 624), cells[k][1], 38, UiTheme.TEXT)


# 리포트 첫 장 공유 이미지 (16 문서 2.2). user://report_card.png 로 저장하고 클립보드에 경로 복사. 실제 결제·외부 링크 없음
func save_card() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1200, 675)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.11, 0.16)
	bg.size = Vector2(1200, 675)
	vp.add_child(bg)
	var lb := Label.new()
	lb.position = Vector2(48, 36)
	lb.size = Vector2(1104, 600)
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.add_theme_font_size_override("font_size", 26)
	lb.visible = false
	var pic := Control.new()
	pic.size = Vector2(1200, 675)
	pic.draw.connect(func(): _card_draw(pic))
	vp.add_child(pic)
	vp.add_child(lb)
	add_child(vp)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	var fn := "돈무한모험단_%d일차.png" % game.day
	var in_pic := img != null and img.save_png(OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join(fn)) == OK
	var ok := in_pic or (img != null and img.save_png("user://" + fn) == OK)
	vp.queue_free()
	battle_view.on_hidden_flash.call("사진 폴더에 저장했습니다" if in_pic else "저장했습니다" if ok else "저장에 실패했습니다")


# ── 설정 탭 ──
func _switch(parent: Node, txt: String, on: bool, f: Callable) -> CheckButton:
	var b := CheckButton.new()
	b.text = txt
	b.button_pressed = on
	b.custom_minimum_size.y = 50
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(st, UiTheme.box(Color(0.05, 0.06, 0.14, 0.55), Color(1, 1, 1, 0.1), 10, 1))
	b.toggled.connect(f)
	parent.add_child(b)
	return b


func _profile_draw(ci: CanvasItem, sz: Vector2) -> void:   # 설정 맨 위: 월드 배경, 용사, 이름·VIP
	_stage_draw(ci, sz, 118.0, 1.35)
	_pic_text(ci, Vector2(232, 76), Lang.own(game.nick), 34, Color.WHITE)
	_pic_text(ci, Vector2(232, 116), "Lv.%d%s" % [game.hero_level()[0], "   VIP %d" % game.vip_level() if game.vip_level() > 0 else ""], 24, UiTheme.GOLD)
	_pic_text(ci, Vector2(232, 148), "%d일차" % game.day, 20, Color(0.85, 0.9, 1.0))


func _build_settings() -> void:
	_load_vol()   # 음량 막대가 저장된 값으로 시작하도록 (설정 화면이 BGM 시작보다 먼저 만들어짐)
	var v := VBoxContainer.new()
	v.name = "설정"
	tabs.add_child(v)
	_pop_scene(v, Vector2(0, 190), func(ci, sz): _profile_draw(ci, sz))   # 맨 위 용사 소개
	var rnb := _btn(v.get_child(0), "이름 변경", _rename)
	rnb.theme_type_variation = "SubButton"
	rnb.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 14)
	rnb.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	rnb.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var rpb := _btn(v.get_child(0), "리포트", func(): _open_page("리포트"))
	rpb.theme_type_variation = "SubButton"
	rpb.custom_minimum_size.x = rnb.get_combined_minimum_size().x
	rpb.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 14)
	rpb.offset_top -= 56.0
	rpb.offset_bottom -= 56.0
	rpb.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	rpb.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var lrow := HBoxContainer.new()
	_card(v).add_child(lrow)
	var ll := Label.new()
	ll.text = "언어"
	ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lrow.add_child(ll)
	for lg in Lang.LANGS:
		var lgb := _btn(lrow, lg[1], func(): _set_lang(lg[0]))
		lgb.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED   # 어느 언어에서나 제 이름으로
		lgb.custom_minimum_size.x = 130
		_set_tab_on(lgb, Lang.now == lg[0])
	var snd := _card(v)
	var scr := _card(v)
	var opt := _card(v)
	var sgr := GridContainer.new()
	sgr.columns = 2
	sgr.add_theme_constant_override("h_separation", 8)
	sgr.add_theme_constant_override("v_separation", 8)
	scr.add_child(sgr)
	for vo in [["dmg", "피해 숫자"], ["shake", "화면 흔들림"], ["fx", "이펙트"], ["fps30", "30프레임"], ["sleep", "자동 절전"], ["buzz", "진동"]]:
		if vo[0] == "buzz" and not OS.has_feature("mobile"):
			continue
		_switch(sgr, vo[1], view_opt[vo[0]], func(on: bool):
			view_opt[vo[0]] = on
			_cfg_save("view", vo[0], on)
			_fps())
	full_cb = _switch(sgr, "전체 화면", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, _set_full)
	full_cb.visible = not OS.has_feature("mobile")   # 휴대폰은 늘 전체 화면이라 그 자리에 진동
	if not OS.has_feature("mobile"):
		_switch(sgr, "항상 위", DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP), func(on: bool):
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, on)
			_cfg_save("video", "top", on))
		var wrow := HBoxContainer.new()
		scr.add_child(wrow)
		var wl := Label.new()
		wl.text = "창 크기"
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wrow.add_child(wl)
		for ws in [["작게", 0.6], ["보통", 0.75], ["크게", 0.9]]:
			var wb := _btn(wrow, ws[0], func(): _win_size(ws[1]))
			wb.custom_minimum_size.x = 80
			win_btns[wb] = ws[1]
		_win_mark()
		get_window().size_changed.connect(_win_mark)
	var row := HBoxContainer.new()
	opt.add_child(row)
	var l := Label.new()
	l.text = "시간 배율"
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var tsg := ButtonGroup.new()   # 지금 고른 배율 버튼이 눌린 채로 보이게 (하나만 선택)
	for m in [1.0, 10.0, 100.0]:
		var tb := _btn(row, "x%d" % int(m), func(): time_scale = m; _cfg_save("game", "time_scale", m))   # 버튼을 받아 선택 표시, 고른 배율은 설정 파일에 저장
		tb.custom_minimum_size.x = 64   # G-25 — ui_audit 작은 버튼 (x1 은 37px 폭)
		tb.toggle_mode = true
		tb.button_group = tsg
		tb.button_pressed = is_equal_approx(time_scale, m)
		_flat(tb)   # 고른 칸 모양을 다른 화면과 같게
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	_btn(srow, "지금 저장", func(): battle_view.on_hidden_flash.call("저장했습니다" if _save() else "저장에 실패했습니다"))
	for vk in [["bgm", "배경 음악"], ["sfx", "효과음"]]:   # 음량 막대 (상용 공통)
		var key: String = vk[0]
		var vrow := HBoxContainer.new()
		snd.add_child(vrow)
		var vi := TextureRect.new()
		vi.texture = UiTheme.icon("res://assets/art/set_%s.png" % ("note" if key == "bgm" else "speaker"), 32)
		vi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		vrow.add_child(vi)
		var vl := Label.new()
		vl.text = vk[1]
		vl.custom_minimum_size = Vector2(110, 0)
		vrow.add_child(vl)
		var sl := HSlider.new()
		sl.scrollable = false   # 휠로 목록을 내리다 음량이 바뀌지 않게
		sl.min_value = 0.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = float(vol[key])
		sl.custom_minimum_size = Vector2(260, 36)
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vrow.add_child(sl)
		var pl := Label.new()
		pl.text = "%d%%" % int(round(sl.value * 100.0)) if sl.value > 0.0 else "끔"
		pl.custom_minimum_size.x = 56   # 글 길이에 따라 막대 폭이 흔들리지 않게
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vrow.add_child(pl)
		sl.value_changed.connect(func(x: float):
			pl.text = "%d%%" % int(round(x * 100.0)) if x > 0.0 else "끔"
			_set_vol(key, x))
		sl.drag_ended.connect(func(_changed: bool):   # 효과음 막대를 놓으면 그 음량으로 한 번 들려줌
			if key == "sfx":
				_sfx("hit"))
	if not OS.has_feature("mobile"):   # 휴대폰은 앱이 뒤로 가면 저절로 멈춤
		_switch(snd, "다른 창을 볼 때 음소거", view_opt["bgmute"], func(on: bool):
			view_opt["bgmute"] = on
			_cfg_save("view", "bgmute", on))
	save_label = Label.new()
	v.add_child(save_label)
	save_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	save_label.visible = false   # 빈 줄이 남지 않게, 저장·불러오기를 누른 뒤에만
	var bot_btn := _btn(v, "봇 관전 모드 (개발용)", func(): _save(); get_tree().change_scene_to_file("res://scenes/main.tscn"))
	bot_btn.visible = OS.is_debug_build()
	# 새 게임은 두 번 눌러야 시작 (자동 저장이 곧 덮어쓰므로 실수 방지)
	var ngb := _btn(srow, "새 게임", func():
		var nd := ConfirmationDialog.new()
		nd.title = "새 게임"
		nd.set_meta("warn", true)
		nd.dialog_text = "모든 진행이 지워지고 되돌릴 수 없습니다.\n새로 시작할까요?"
		nd.ok_button_text = "새로 시작"
		nd.cancel_button_text = "취소"
		nd.confirmed.connect(func():
			game = PlayerGame.new()
			if _save():
				_ready_done = false
				get_tree().reload_current_scene()
				return
			_close_page()
			_refresh())
		nd.visibility_changed.connect(func(): if not nd.visible: nd.queue_free())
		add_child(nd)
		nd.popup_centered())
	_flat(ngb)   # 지우는 동작은 어둡게
	for b in srow.get_children():
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var about := _card(v)
	var ah := Label.new()
	ah.text = "돈무한 모험단 키우기  v%s" % ProjectSettings.get_setting("application/config/version", "")
	ah.add_theme_font_size_override("font_size", 18)
	ah.add_theme_color_override("font_color", UiTheme.GOLD)
	about.add_child(ah)
	var ab := Label.new()
	ab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ab.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	ab.text = "실제 결제 없음. 기기를 바꿀 때는 이전 코드로 옮겨 주세요."
	about.add_child(ab)
	about.add_child(srow)
	var lb := _btn(srow, "라이선스", _license_popup)
	lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_flat(lb)
	srow.move_child(ngb, -1)
	var mrow := HBoxContainer.new()   # 기기 옮기기
	mrow.add_theme_constant_override("separation", 8)
	about.add_child(mrow)
	_btn(mrow, "이전 코드 복사", func():
		DisplayServer.clipboard_set(game.to_code())
		battle_view.on_hidden_flash.call("이전 코드를 복사했습니다"))
	_btn(mrow, "이전 코드 붙여넣기", func(): _move_in(DisplayServer.clipboard_get()))
	for b: Button in mrow.get_children():
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_flat(b)


static var _reopen := ""   # 화면을 새로 만든 뒤 다시 열 메뉴


func _set_lang(code: String) -> void:   # 이미 만든 글까지 바뀌게 화면을 새로 만듦
	if code == Lang.now:
		return
	_cfg_save("game", "lang", code)
	_save()
	_ready_done = false
	_reopen = "설정"
	get_tree().reload_current_scene.call_deferred()


func _move_in(code: String) -> void:
	var data := PlayerGame.from_code(code)
	if data.is_empty():
		battle_view.on_hidden_flash.call("이전 코드가 잘렸습니다" if "CH1." in code else "복사한 이전 코드가 없습니다")
		return
	var p := PlayerGame.new()
	p.from_dict(data)
	var d := ConfirmationDialog.new()
	d.title = "기록 옮기기"
	d.set_meta("warn", true)
	d.dialog_text = "%s   %d일차   %s\n\n지금 기록을 지우고 이 기록으로 바꿀까요?" % [Lang.own(p.nick), p.day, Formulas.label(p.best)]
	d.ok_button_text = "바꾸기"
	d.cancel_button_text = "취소"
	d.confirmed.connect(func():
		if game.save_to(SAVE_PATH, data):
			_ready_done = false   # 다시 열기 전에 옛 기록이 덮지 않게
			get_tree().reload_current_scene()
		else:
			battle_view.on_hidden_flash.call("저장에 실패했습니다"))
	d.visibility_changed.connect(func(): if not d.visible: d.queue_free())
	add_child(d)
	d.popup_centered()


static func license_text() -> String:
	var out := "Godot Engine\n\n" + Engine.get_license_text()
	for f in [["Noto Sans KR", "res://assets/fonts/NotoSansKR_LICENSE.txt"], ["Pixel FX", "res://assets/fx/PIXELFX_LICENSE.txt"]]:
		out += "\n\n%s\n\n%s" % [f[0], FileAccess.get_file_as_string(f[1])]
	for c in Engine.get_copyright_info():   # 엔진에 든 라이브러리 (FreeType, zlib 등)도 저작권 표시가 필요함
		out += "\n\n%s" % c["name"]
		for p in c["parts"]:
			out += "\n(c) %s\n%s" % ["\n(c) ".join(p["copyright"]), p["license"]]
	var info := Engine.get_license_info()
	for k in info:
		out += "\n\n%s\n\n%s" % [k, info[k]]
	return out


func _license_popup() -> void:   # MIT·OFL 은 라이선스 전문을 함께 배포해야 함
	var dlg := AcceptDialog.new()
	dlg.title = "라이선스"
	dlg.get_ok_button().hide()
	var l := RichTextLabel.new()
	l.custom_minimum_size = Vector2(620, 860)
	l.threaded = true   # 글이 길어 창이 늦게 뜨지 않게
	l.add_theme_font_size_override("normal_font_size", 18)
	l.text = RegEx.create_from_string("([^\\n-][^\\n]{44,})\\n(?=[^\\n-])").sub(license_text(), "$1 ", true)
	dlg.add_child(l)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


var _rolls := {}   # 글 → [보이는 값, 실제 값]


func _roll_to(l: Label, v: float) -> void:
	v = floorf(v)
	if not _rolls.has(l) or not _ready_done:   # 불러오는 중에는 바로
		_rolls[l] = [v, v]
		l.text = NumFmt.korean(v)
		return
	if l != chip_gold and v > _rolls[l][1]:
		for c: CanvasItem in [l.get_parent().get_child(0), l]:
			c.modulate = Color(2.2, 2.2, 2.2) if c != l else UiTheme.GOLD
			c.create_tween().tween_property(c, "modulate", Color.WHITE, 0.5)
	_rolls[l][1] = v


func _roll_tick(delta: float) -> void:
	for l: Label in _rolls:
		var r: Array = _rolls[l]
		if r[0] == r[1]:
			continue
		r[0] = lerpf(r[0], r[1], minf(1.0, delta * 12.0))
		if absf(r[1] - r[0]) <= maxf(absf(r[1]) * 0.004, 0.6):
			r[0] = r[1]
		l.text = NumFmt.korean(floorf(r[0]))


# → 껐다 켠 것과 같게: 지난 날 정산, 방치 보상 창, 출석
var _seen_unix := 0.0
var _woke_got := [[], []]   # 떠 있던 창을 기다리는 동안 쌓인 소탕과 절전 몫
var _woke_wait := false   # 같은 보상 창이 두 번 뜨지 않게


func _woke(now: float) -> bool:
	var away := now - _seen_unix if _seen_unix > 0.0 else 0.0
	_seen_unix = clampf(maxf(_seen_unix, game._seen_at), now, now + 86400.0)
	game._seen_at = _seen_unix
	if away < PlayerGame.OFFLINE_MIN_SEC or not _ready_done:
		if away >= 2.0 and _ready_done:   # 메신저를 잠깐 보고 온 사이: 창 없이 그만큼만
			Rift.advance(game, away, true)
			game.offline_reward(away)
		return false
	var was := _purse()
	var slept := []
	if _sleeping() and Time.get_ticks_msec() / 1000.0 - float(_sleep_start[0]) >= SLEEP_SHOW:
		slept = _slept()
		game.exp_cards()   # 절전 중 돌아온 원정은 절전 몫에 들어 있음
		game.idle_news = 0.0
	var today := PlayerGame.local_day(now)
	Rift.advance(game, away, true)   # 날이 넘어가기 전에
	if _utc_day >= 0 and today > _utc_day:
		get_tree().call_group("week_ev", "hide")
		game.real_days_passed(today - _utc_day)
	_utc_day = maxi(_utc_day, today)
	var old := [game.offline_gold, game.offline_gems, game.offline_items, game.offline_span[0]] if game.offline_gold > 0.0 else []
	game.offline_reward(away)
	var nap := false   # 소탕까지 절전 요약에 들어 있음
	if _sleeping():
		nap = game.offline_span[0] < SLEEP_SHOW and Time.get_ticks_msec() / 1000.0 - float(_sleep_start[0]) >= SLEEP_SHOW
		if game.offline_span[0] >= SLEEP_SHOW:
			_sleep_start = [0.0, 0.0, 0]   # 아래 방치 보상 창에 함께 적음. 짧게 비웠으면 절전 요약이 뜸
		else:
			slept = []
		sleep_layer.visible = false
		_fps()
	var swept := [] if nap else _swept(was)
	if not old.is_empty():   # 아직 고르지 않은 앞의 몫도 [2배]에 남김 (창이 떠 있거나, 차례를 기다리거나, 광고를 보는 중)
		game.offline_gold += old[0]
		game.offline_gems += old[1]
		game.offline_items = range(3).map(func(i): return game.offline_items[i] + old[2][i])
		game.offline_span[0] += old[3]
	if old.is_empty() and swept.is_empty() and _offline_brief():
		if nap:   # 절전 요약에 들어 있음
			game.idle_news = 0.0
		_attend_wait = _attend_wait or Daily.attend_ready(game)
		return true
	_woke_popup(swept, slept)
	return true


func _woke_popup(swept: Array, slept := []) -> void:
	_woke_got = [_woke_got[0] + swept, _woke_got[1] + slept]
	if _woke_wait:
		return
	_woke_wait = true
	while _modal_open() or battle_view.in_contest():   # 떠 있던 창을 닫은 뒤에
		await get_tree().create_timer(0.3).timeout
	_woke_wait = false
	swept = _woke_got[0]
	slept = _woke_got[1]
	_woke_got = [[], []]
	if game.offline_gold <= 0.0:   # 떠 있던 창이 앞선 방치 보상이라 [2배]로 함께 받음
		return
	_offline_popup(swept, slept)
	_attend_wait = _attend_wait or Daily.attend_ready(game)


func _day_later(n: int) -> void:
	var b := _purse()
	game.real_days_passed(n)
	var got := _gains(b)
	while _modal_open() or battle_view.in_contest():
		await get_tree().create_timer(0.3).timeout
	if not got.is_empty():
		_gain_popup("소탕", got)


func _process(delta: float) -> void:
	if _woke(Time.get_unix_time_from_system()):
		return
	_roll_tick(delta)
	dim.visible = _modal_open(false)
	var seeing := dim.visible or Time.get_ticks_msec() - _modal_ms < 1500   # 이어 뜨는 창 사이의 틈까지
	_hold_t = _hold_t + delta if seeing else 0.0
	game.auto_hold = seeing and _hold_t < 60.0   # 창 뒤에서 환생하지 않게. 띄워 둔 채 자리를 비우면 1분 뒤 다시 진행
	var left := delta * time_scale
	var n := 0
	if game.loops == 0 and dim.visible and _hold_t < 60.0:   # 첫 환생 전에는 소환 창 뒤에서 보스를 지나치지 않게 멈춤. 닫으면 세진 만큼 눈앞에서 돌파
		left = 0.0
	while left > 0.0 and n < 4000:
		var d := minf(left, GameLoop.DT_MAX)
		game.step(d)
		left -= d
		n += 1
	_autosave += delta
	_hand_tick()
	_sleep_tick()
	if _ready_done:   # 접속 선물 — 실제 화면 시간
		Daily.online_tick(game, delta)
		if not game.daily.has("eve") and PlayerGame.day_left() <= 6 * 3600:   # 18시부터
			game.daily["eve"] = true
		_first_prestige_tick(delta)
	if quest_btn != null:   # 퀘스트 보상을 받을 수 있으면 [보상 받기]가 금색으로 깜빡임
		var qrd := Tutorial.quest_ready(game) or Tutorial.unlock_ready(game)
		_hl(quest_btn, qrd)
		quest_btn.modulate = Color.WHITE * (1.05 + 0.07 * sin(Time.get_ticks_msec() * 0.008)) if qrd else Color.WHITE
	if _autosave >= 60.0 and _ready_done and PlayerGame.local_day(Time.get_unix_time_from_system()) <= _utc_day:   # 자정 직후에는 하루를 넘긴 다음에
		_autosave = 0.0
		if not _save() and get_tree().get_script() == null:
			battle_view.on_hidden_flash.call("저장에 실패했습니다")
	_tick += delta
	if _tick > 0.1:
		_tick = 0.0
		var utc_day := PlayerGame.local_day(Time.get_unix_time_from_system())   # 기기 시간 자정
		if _utc_day < 0:
			_utc_day = maxi(utc_day, game._seen_day)
		elif utc_day > _utc_day and _ready_done:
			get_tree().call_group("week_ev", "hide")   # 어제 연 룰렛·주사위·빙고 창의 단추가 죽은 채 남지 않게
			if sleep_layer != null and sleep_layer.visible:
				game.real_days_passed(utc_day - _utc_day)
			elif _modal_open() or battle_view.in_contest():
				_day_later(utc_day - _utc_day)
			else:
				_claim("소탕", func(): game.real_days_passed(utc_day - _utc_day))
			_utc_day = utc_day
			_attend_wait = _attend_wait or Daily.attend_ready(game)
		if sleep_layer != null and sleep_layer.visible:   # 절전 중엔 무거운 화면 갱신 대신 요약 글만
			_sleep_text()
		else:
			_ticking = true
			_tick_n += 1
			_refresh()
			_ticking = false
			_warm()


# 탭 점진 공개 — 초반엔 핵심 탭만 보이고 진행하며 열림 (조건: [탭 이름, 최고 스테이지, 일차])
# 장르 공통 점진 해금: 처음엔 성장·장비·영웅·소환·상점만, 펫·유물·이벤트·특성은 진행에 따라 (환생하면 모두 열림)
const TAB_LOOP := {"특성": 1, "이벤트": 2, "업적": 3, "패스": 3}
const TAB_OPEN := [["던전", 100, 0], ["강화", 100, 0], ["도감", 50, 0], ["펫", Ads.SYS_OPEN[3], 0], ["유물", Ads.SYS_OPEN[4], 0], ["도전", 1000, 0], ["옵션", 2000, 0], ["특성", 3000, 0], ["이벤트", 0, 2], ["패스", 0, 3], ["업적", 0, 2], ["리포트", 1 << 30, 0]]   # 기록 화면은 엔딩을 본 뒤에만


# 탭 아이콘 (assets/icons/tab_<이름>.png, tools/gen_icons.py 로 생성)
func _apply_tab_icons() -> void:
	for i in range(tabs.get_tab_count()):
		var nm: String = tabs.get_tab_title(i)
		var path := "res://assets/icons/tab_%s.png" % GROUP_ICON.get(nm, nm)
		if ResourceLoader.exists(path):
			tabs.set_tab_icon(i, UiTheme.icon(path))


# 메인 화면 메뉴 버튼 격자 — 누르면 해당 페이지가 열림
const MENU_ORDER := ["성장·특성", "영웅·펫", "장비·유물", "소환", "모험", "상점"]   # 미션은 전투 화면 왼쪽 아이콘, 설정은 성장 화면 톱니로 열음


func _build_menu() -> void:
	var grid := GridContainer.new()
	grid.columns = MENU_ORDER.size()
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	main_area.get_parent().add_child(grid)
	var gsb := UiTheme.tex("panel_bar")
	grid.draw.connect(func(): grid.draw_style_box(gsb, Rect2(Vector2.ZERO, grid.size)))   # 칸마다 상자 대신 한 줄로 이어진 판
	for nm in MENU_ORDER:
		if _find_page(nm) == null:
			continue
		var b := Button.new()
		b.text = nm.get_slice("·", 0)
		b.custom_minimum_size = Vector2(0, 64)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.expand_icon = false
		b.add_theme_font_size_override("font_size", 20)
		var path := "res://assets/icons/tab_%s.png" % GROUP_ICON.get(nm, nm)   # 묶음 아이콘
		var sidx := PlayerGame.SYSTEM_NAMES.find(GROUP_ICON.get(nm, nm))   # G-1 — 장비·유물 묶음은 장비 아이콘
		if sidx >= 0:
			path = "res://assets/icons/sys_%d.png" % sidx   # 시스템 페이지는 시스템 아이콘
		if ResourceLoader.exists(path):
			b.icon = UiTheme.icon(path, 64)
		b.pressed.connect(func():
			if b.get_meta("lock", "") != "":
				_say_locked(nm, b.get_meta("lock"))
				return
			_close_page() if page_area.visible and _in_menu(nm) else _open_page(nm))
		grid.add_child(b)
		b.set_meta("bar", path)
		menu_btns[nm] = b
		b.tooltip_text = OS.get_keycode_string(MENU_KEYS[MENU_ORDER.find(nm)])
		var dot := Panel.new()   # 빨간 점 (오른쪽 위)
		var sb := UiTheme.dot_box()
		dot.add_theme_stylebox_override("panel", sb)
		dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)   # 칸 모서리가 아니라 그림 어깨에
		dot.offset_left = 20.0
		dot.offset_right = 36.0
		dot.offset_top = 8.0
		dot.offset_bottom = 24.0
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.visible = false
		b.add_child(dot)
		menu_dots[nm] = dot
		if nm == "모험":
			menu_hot = PanelContainer.new()
			var hsb := UiTheme.box(Color(1.0, 0.85, 0.2), Color.TRANSPARENT, 3)
			hsb.set_content_margin_all(2)
			menu_hot.add_theme_stylebox_override("panel", hsb)
			menu_hot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			menu_hot.visible = false
			b.add_child(menu_hot)
			var hrow := HBoxContainer.new()
			hrow.add_theme_constant_override("separation", 1)
			hrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			menu_hot.add_child(hrow)
			var hic := TextureRect.new()
			hic.custom_minimum_size = Vector2(22, 22)
			hic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			hic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			hic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hrow.add_child(hic)
			var hx := Label.new()
			hx.text = "x2"
			hx.add_theme_font_size_override("font_size", 18)
			hx.add_theme_color_override("font_color", Color(0.15, 0.08, 0.0))
			hx.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
			hx.add_theme_constant_override("outline_size", 0)
			hrow.add_child(hx)
			menu_hot.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
			menu_hot.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			menu_hot.position += Vector2(2, -9)
		if nm == "소환":
			var ft := Label.new()
			ft.text = "FREE"
			ft.add_theme_font_size_override("font_size", 18)
			ft.add_theme_color_override("font_color", Color(0.15, 0.08, 0.0))
			ft.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
			ft.add_theme_constant_override("outline_size", 0)   # 테마 글자 외곽선이 작은 글자를 뭉개서 끔
			var fsb := StyleBoxFlat.new()
			fsb.bg_color = Color(1.0, 0.85, 0.2)
			fsb.set_corner_radius_all(3)
			fsb.content_margin_left = 3
			fsb.content_margin_right = 3
			ft.add_theme_stylebox_override("normal", fsb)
			ft.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ft.visible = false
			b.add_child(ft)
			ft.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
			ft.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			ft.position += Vector2(2, -9)
			menu_free[nm] = ft


func _page_lock(nm: String) -> String:   # 아직 안 열린 화면이면 여는 곳("1-100"), 열렸으면 ""
	if _tab_hidden.get(nm, false):
		for t in TAB_OPEN:
			if t[0] == nm:
				return Formulas.label(t[1]) if t[1] > 0 else "환생 %d회" % TAB_LOOP[nm]
	return ""


func _say_locked(nm: String, at: String) -> void:   # 잠긴 메뉴와 미션 [이동] 이 함께 씀
	var lt := "%s  %s 개방" % [nm, at]
	if battle_view.is_visible_in_tree():
		battle_view.toast(lt)
	else:
		battle_view.on_hidden_flash.call(lt)


func _go_page(nm: String) -> void:   # 미션에서 이동: 잠긴 화면은 열지 않음
	if nm == "@qh":
		_qh_popup()
		return
	if nm == "@battle":   # 전투를 크게
		_close_page()
		return
	var at := _page_lock(nm)
	if at != "":
		_say_locked(nm, at)
	else:
		_open_page(nm)


func _open_page(nm: String) -> void:
	if battle_view.in_contest():   # 다른 메뉴를 누르면 전투는 결과로
		battle_view.skip_contest()
	if nm == "상점" and shop_tab != "추천" and shop_ban != null:   # 열 때는 늘 첫 탭부터 (무료 상자)
		_shop_go("추천")
	var c := _find_page(nm)
	if c == null:
		return
	var par := c.get_parent()
	if par is TabContainer and par != tabs:   # 묶음 안의 페이지: 바깥은 묶음으로, 안쪽은 그 탭으로
		(par as TabContainer).current_tab = (par as TabContainer).get_tab_idx_from_control(c)
		tabs.current_tab = tabs.get_tab_idx_from_control(par)
	elif c is TabContainer:   # 묶음 자체: 보이는 첫 탭
		var tc := c as TabContainer
		for i in range(tc.get_tab_count()):
			if not tc.is_tab_hidden(i):
				tc.current_tab = i
				nm = tc.get_child(i).name
				break
		tabs.current_tab = tabs.get_tab_idx_from_control(c)
	else:
		tabs.current_tab = tabs.get_tab_idx_from_control(c)
	if _ready_done and (page_title.text != nm or not page_area.visible):
		_slide_in(tabs)
	page_title.text = nm
	_seen[nm] = game.quest_idx
	if nm == "이벤트":   # 고를 축복이 있으면 바로 그 이벤트
		ev_open = "rift" if Rift.picks(game) > 0 else ""
	if nm == "소환":   # 다이아가 많아 켜진 점은 한 번 보면 그날은 끔
		game.daily["sum_seen"] = game.gems
	if nm == "상점" and _ready_done and shop_tab == "추천" and (Daily.deal_new(game) or not Daily.shop_bought(game, 0)):   # 점이 가리킨 할인과 무료 상자가 화면 아래에 있음
		_shop_free.call_deferred(Daily.deal_new(game))
	var esi := PlayerGame.SYSTEM_NAMES.find(nm)   # 점이 가리키는 할 일이 있는 탭으로
	if _ready_done and enh_titles.has(esi):
		opt_many = game.runes >= Options.SPARE   # 룬이 많으면 처음부터 100회씩
		if _badge.has(nm + "_0") and not (esi == 0 and Enhance.dot(game, 0)):   # 장비는 [모두 강화]가 별 강화까지 함께
			enh_titles[esi].get_parent().get_child(0).pressed.emit()
		elif Enhance.dot(game, esi):
			enh_titles[esi].pressed.emit()
		elif Options.dot(game, esi):
			opt_titles[esi].pressed.emit()
	if c is ScrollContainer:
		(c as ScrollContainer).scroll_vertical = 0
	var psb := UiTheme.tex("panel_in", 12, 12)   # 메뉴마다 판의 색조가 달라 어디에 있는지 색으로 알게
	for m in PAGE_TINT:
		if m == nm or GROUPS.get(m, []).has(nm):
			psb.modulate_color = PAGE_TINT[m]
	tabs.add_theme_stylebox_override("panel", psb)
	page_icon.texture = null   # 열린 메뉴(또는 그 페이지를 품은 묶음) 버튼의 아이콘
	for m in menu_btns:
		if m == nm or GROUPS.get(m, []).has(nm):
			page_icon.texture = menu_btns[m].icon
	var own_ic := PlayerGame.SYSTEM_NAMES.find(nm)
	var own_path := "res://assets/icons/sys_%d.png" % own_ic if own_ic >= 0 else "res://assets/icons/tab_%s.png" % ("콘텐츠" if nm == "도전" else nm)   # 화면 이름만 바꾸고 그림 파일 이름은 그대로
	if ResourceLoader.exists(own_path):
		page_icon.texture = UiTheme.icon(own_path, 46)
	page_toast.text = ""
	pkg_head_btn.visible = not nm in NO_PKG
	set_btn.visible = false   # 설정은 전투 화면에서
	page_area.visible = true
	_layout_page(true)
	_refresh()
	_fit_portrait(c)   # 새로 만든 글도 세로 화면 폭에 맞춤
	_ct_scroll()


# PC 키보드 단축키 — Esc: 열린 메뉴 닫기 (팝업은 창이 스스로 Esc 처리), 1·2·3: 스킬 (상용 PC 방치형 공통)
# 실제 세이브 쓰기는 모두 여기로. 점검·캡처 스크립트(SceneTree 를 스크립트로 띄운 실행)에선 쓰지 않음
# — 점검 중 실제 세이브를 덮어쓴 사고(2026-12-19 03:22) 재발 방지. 정식 실행은 SceneTree 에 스크립트가 없음
const OWNER_PATH := "user://owner"
var _owner_id := ""


func _own(path := OWNER_PATH) -> void:
	_owner_id = "%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:   # 표식을 못 남기면 확인하지 않음
		_owner_id = ""
		return
	f.store_string(_owner_id)


func _taken(path := OWNER_PATH) -> bool:   # 다른 창이 나중에 켜졌는지
	if _owner_id == "" or not FileAccess.file_exists(path):
		return false
	var now := FileAccess.get_file_as_string(path)
	return now != "" and now != _owner_id


func _save_soon() -> void:   # 결제와 소환 뒤 튕겨도 남게. 연타는 1초에 한 번
	_autosave = maxf(_autosave, 59.0)


func _save() -> bool:
	if get_tree().get_script() != null:
		return false
	if _taken():
		get_tree().quit()
		return false
	_win_save()
	return game.save_to(SAVE_PATH)


var _away := false   # 다른 창을 보는 중


func _mute() -> bool:
	var off: bool = _away and view_opt["bgmute"]
	AudioServer.set_bus_mute(0, off or not OS.has_feature("template"))
	return off


# 창을 닫거나 다른 창으로 넘어갈 때 저장 (자동 저장 60초 사이의 진행·구매를 잃지 않게)
func _notification(what: int) -> void:
	if (what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED) and _ready_done and game != null:
		_autosave = 0.0
		_save()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:   # 다른 일을 하는 동안: PC 는 옆에 띄워 두고 보므로 30프레임, 휴대폰은 10프레임
		_away = true
		_fps()
		_mute()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_away = false
		_mute()
		if _taken():
			get_tree().quit()
		_fps()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:   # 출시 폴리싱 — 폰 뒤로 가기 = ESC (열린 메뉴 닫기, 첫 화면이면 저장 후 종료)
		_go_back()


func _mouse_back(ev: InputEvent) -> void:   # PC: 오른쪽 단추와 옆 단추로 맨 위 창이나 화면을 닫음. 첫 화면에서는 아무 일도 없음
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_XBUTTON1]):
		return
	var w := _top_win()
	if w == self and (_modal_open() or not page_area.visible or page_title.text == HOME_PAGE) or w is Window and w.gui_get_focus_owner() is LineEdit:   # 글 칸에서는 붙여넣기 메뉴
		return
	_go_back()


func _tomorrow() -> String:   # 내일 다시 올 까닭
	if Tutorial.tier_tomorrow(game):
		return "승급 %d단   내일" % (game.tier + 1)
	return "%s   내일 x2" % Dungeons.NAMES[Dungeons.hot(game, 1)] if Dungeons.max_level(game) >= 1 else ""


func _go_back() -> void:
	if _sleeping():
		sleep_layer.visible = OS.has_feature("mobile")   # 휴대폰은 주머니에서 화면 가장자리가 쓸려도 안 풀리게 밀어서만
		return
	if ending_layer != null:
		return
	var w := _top_win()
	if w != self:
		w.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)   # 창의 X 를 누른 것과 같음
	elif _modal_open():   # 소환 연출 중. 다 본 광고는 X 를 누른 것과 같음
		for c in get_children():
			if c.has_meta("cut") and c.get_node_or_null("x") is Button and not c.get_node("x").disabled:
				c.get_node("x").pressed.emit()
	elif battle_view.in_contest():   # 던전·레이드 전투는 누른 것처럼 결과로
		battle_view.skip_contest()
	elif page_area.visible:
		_close_page()
	else:
		var dlg := ConfirmationDialog.new()
		dlg.title = "게임 종료"
		dlg.dialog_text = "게임을 종료할까요?"
		if _ready_done and _tomorrow() != "":
			dlg.dialog_text += "\n\n" + Lang.s(_tomorrow())
		dlg.ok_button_text = "종료"
		dlg.cancel_button_text = "취소"
		dlg.confirmed.connect(func():
			if _ready_done:
				_save()
			get_tree().quit())
		dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
		add_child(dlg)
		dlg.popup_centered()


func _input(ev: InputEvent) -> void:
	if (ev is InputEventMouseButton or ev is InputEventKey) and ev.pressed:
		_press_ms = Time.get_ticks_msec()
	# Space 는 퀘스트 [받기]·[이동]. 단추보다 먼저 받아야 방금 누른 [소환] 같은 단추가 다시 눌리지 않음
	if ev is InputEventKey and ev.keycode == KEY_SPACE and not _modal_open() and not _sleeping() and not get_viewport().gui_get_focus_owner() is LineEdit:
		if ev.pressed and not ev.echo and quest_btn.is_visible_in_tree():
			quest_btn.pressed.emit()
		get_viewport().set_input_as_handled()
		return


const MENU_KEYS := [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_T, KEY_Y]   # PC 단축키: 왼쪽부터 차례로


func _unhandled_input(ev: InputEvent) -> void:
	if not (ev is InputEventKey and ev.pressed and not ev.echo):
		return
	var kc: int = ev.keycode
	if kc == KEY_F11 or (kc == KEY_ENTER and ev.alt_pressed):   # 전체 화면 전환
		_set_full(DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif _sleeping():   # 절전 중 아무 키나 누르면 해제
		sleep_layer.visible = false
	elif kc == KEY_ESCAPE:
		_go_back()
	elif kc >= KEY_1 and kc < KEY_1 + comp_sk_btns.size() and comp_sk_btns[kc - KEY_1].is_visible_in_tree() and not comp_sk_btns[kc - KEY_1].disabled:   # 영웅 스킬
		comp_sk_btns[kc - KEY_1].pressed.emit()
	elif MENU_KEYS.has(kc) and not _modal_open():   # 아래 메뉴 여섯 칸
		menu_btns[MENU_ORDER[MENU_KEYS.find(kc)]].pressed.emit()
	else:
		return
	get_viewport().set_input_as_handled()


func _close_page() -> void:
	_closes += 1
	page_area.visible = false
	main_area.visible = true
	_layout_page(false)


# 아래 패널이 열리면 전투 화면은 고정 높이로 줄이고 안내 글은 숨김, 닫히면 전투 화면이 남는 공간을 차지
static func battle_h(h: float) -> float:
	return clampf(BATTLE_H_PORTRAIT + (h - 1280.0) * 0.3, BATTLE_H_PORTRAIT, 598.0)


const BATTLE_H_PORTRAIT := 410.0   # 세로 화면(720x1280)에서 메뉴를 열었을 때의 전투 화면 높이 — 화면의 약 32%


func _title_popup() -> void:   # 칭호 목록: 가진 것부터, 누르면 바꿔 닮
	var dlg := AcceptDialog.new()
	dlg.title = "칭호   전투력 +%.1f%%" % ((Achievements.title_mult(game) - 1.0) * 100.0)
	dlg.ok_button_text = "닫기"
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(600, 760)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dlg.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(v)
	var cond := {}
	for a in Achievements.list(game):
		cond[a[0]] = a[1]
	var ids: Array = Achievements.TITLES.keys()
	var own: Array = ids.filter(func(id): return game.ach_done.has(id))
	own.reverse()
	var worn := Achievements.title(game)
	for id in own + ids.filter(func(id): return not game.ach_done.has(id)):
		var has: bool = game.ach_done.has(id)
		var t: Array = Achievements.TITLES[id]
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		var tcv := _card(v)
		tcv.add_child(hb)
		if has:
			_card_tint(tcv.get_parent(), Codex.rarities[t[2]]["color"])
		if id == worn:
			var wsb := UiTheme.box(Color("3d4a94"), UiTheme.GOLD, 10, 3)
			wsb.set_content_margin_all(8)
			wsb.content_margin_left = 12
			tcv.get_parent().add_theme_stylebox_override("panel", wsb)
		var c := VBoxContainer.new()
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_child(c)
		var n := Label.new()
		n.text = t[0]
		n.add_theme_font_size_override("font_size", 22)
		n.add_theme_color_override("font_color", Color("f4f1ff") if has else UiTheme.TEXT_DIM)   # 등급은 띠와 색조로
		c.add_child(n)
		if not has:   # 가진 칭호의 조건은 다시 적지 않음
			var q := Label.new()
			q.text = cond[id]
			q.add_theme_font_size_override("font_size", 18)
			c.add_child(q)
		var e := Label.new()
		e.text = "전투력 +%.1f%%" % (t[1] * 100.0)
		e.add_theme_color_override("font_color", UiTheme.GOLD if has else UiTheme.TEXT_DIM)
		hb.add_child(e)
		if has:
			var b := _btn(hb, "해제" if id == worn else "장착", func():
				_sfx("click")
				game.title = "-" if id == worn else id
				dlg.hide()
				_refresh()
				_title_popup.call_deferred())
			b.custom_minimum_size = Vector2(96, 48)
		else:
			hb.custom_minimum_size.y = 48
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _mult_text(x: float) -> String:
	return "x%.2f" % x if x < 100.0 else "x" + NumFmt.korean(x)


func _show_cp_detail() -> void:   # 항목별 배율 (모두 곱하면 기본 전투력)
	var dlg := AcceptDialog.new()
	dlg.title = "캐릭터 정보"
	dlg.ok_button_text = "닫기"
	# 가운데 용사(산 외형 그대로), 양옆에 장착한 장비와 펫 그림, 아래에 파티 영웅. 전투력 구성 막대는 뺌
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	dlg.add_child(vb)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	vb.add_child(top)
	var cols: Array = []
	for ci in range(3):
		var col: Control = VBoxContainer.new() if ci != 1 else _hero_pic(Vector2(330, 320), 2.8)
		top.add_child(col)
		cols.append(col)
	for ek in range(6):
		_char_slot(dlg, cols[0 if ek < 3 else 2], 0, Codex.worn(game, ek), ek)
	var ttb := _btn(vb, "칭호", func():
		dlg.hide()
		dlg.queue_free()
		_title_popup.call_deferred())
	var ttn := Achievements.title(game)
	if ttn != "":
		ttb.text = Achievements.TITLES[ttn][0]
		var ttc: Color = Codex.rarities[Achievements.TITLES[ttn][2]]["color"]
		for tk in ["font_color", "font_hover_color", "font_pressed_color"]:
			ttb.add_theme_color_override(tk, ttc.lightened(0.15))
		for tk in ["normal", "hover", "pressed"]:
			ttb.add_theme_stylebox_override(tk, UiTheme.box(Color("141a3c"), ttc, 10, 2))
	ttb.custom_minimum_size = Vector2(240, 48)
	ttb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var cpl := Label.new()
	cpl.text = "전투력 %s" % NumFmt.cp(game.cp() * game.ad_buff())
	cpl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cpl.add_theme_font_size_override("font_size", 28)
	cpl.add_theme_color_override("font_color", UiTheme.GOLD)
	vb.add_child(cpl)
	var stg := GridContainer.new()
	stg.columns = 2
	vb.add_child(stg)
	var stv: Array = ["공격력  Lv %s" % NumFmt.korean(game.stats[0]), "체력  Lv %s" % NumFmt.korean(game.stats[1]), "치명 확률  %s" % PlayerGame.crit_text(game.stats[2]), "치명 피해  +%s%%" % NumFmt.korean(float(game.stats[3]))]
	var sti_ic := ["stat_0", "stat_1", "stat_2", "stat_3"]
	if game.loops > 0:   # 무엇이 전투력을 얼마나 올렸는지
		stv.append_array(["승급  " + _mult_text(pow(Formulas.TIER_MULT, game.tier)), "증표  " + _mult_text(pow(Formulas.MARK_MULT, game.marks)), "특성  " + _mult_text(pow(PlayerGame.REPEAT_MULT, game.repeat_count)), "강화  " + _mult_text(Enhance.total_mult(game))])
		sti_ic.append_array(["cur_stone", "tab_업적", "tab_특성", "tab_강화"])
	for sti in range(stv.size()):
		var stb := PanelContainer.new()
		stb.add_theme_stylebox_override("panel", UiTheme.box(Color(0.05, 0.07, 0.16, 0.6), Color(0, 0, 0, 0), 8, 0))
		stb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stg.add_child(stb)
		var srw := HBoxContainer.new()
		srw.add_theme_constant_override("separation", 8)
		stb.add_child(srw)
		var sic := TextureRect.new()
		sic.texture = UiTheme.icon("res://assets/icons/%s.png" % sti_ic[sti], 28)
		sic.custom_minimum_size = Vector2(40, 34)
		sic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		srw.add_child(sic)
		var stt := Label.new()
		stt.text = stv[sti]
		srw.add_child(stt)
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.add_theme_constant_override("separation", 6)
	vb.add_child(prow)
	var pty := Companions.party(game)
	for pi in range(Companions.slots(game)):
		var pid: String = pty[pi] if pi < pty.size() else ""
		_char_slot(dlg, prow, Companions.SYS, pid)
	_char_slot(dlg, prow, 3, _best_item(3))
	add_child(dlg)
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	dlg.popup_centered()


func _hero_pic(sz: Vector2, k: float) -> Control:   # 산 외형을 입은 용사
	var hc := Control.new()
	hc.custom_minimum_size = sz
	hc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hc.draw.connect(func(): battle_view.draw_hero(hc, Vector2(hc.size.x * 0.5, hc.size.y - 6.0), k, game.owned))
	return hc


func _best_item(sys: int) -> String:   # 그 종류에서 쓰고 있는 것
	var best := ""
	for it in Codex.list(sys):
		if Codex.copies(game, it["id"]) > 0 and (best == "" or [it["rarity"], Codex.lv(game, it["id"])] > [Codex.item(best)["rarity"], Codex.lv(game, best)]):
			best = it["id"]
	return best


func _char_slot(dlg: Window, parent: Node, sys: int, id: String, k := 0) -> void:   # 이름 대신 그림과 별, k 는 칸 번호 / 캐릭터 정보의 장착 칸, 누르면 그 화면으로
	var sb := Button.new()
	var comp := sys == Companions.SYS
	var sz := Vector2(116, 104) if sys == 0 else Vector2(78, 88)
	_tile(sb, sz, int(sz.y) - 28)
	if id != "":
		sb.icon = _comp_face(game, id) if comp else UiTheme.icon(Codex.icon(id), int(sz.y) - 28)
	_tile_look(sb, (Companions.color(id) if comp else Codex.color(id)) if id != "" else Color.WHITE, id != "")
	_tile_state(sb, "", false, -1.0)
	_stars(sb, 0 if id == "" else Companions.star(game, id) if comp else Codex.lv(game, id), Rect2(0, sz.y - 27.0, sz.x, 22))
	if sys != 0:
		(sb.get_node("stars") as Label).add_theme_font_size_override("font_size", 13)   # 별 다섯 개가 칸 밖으로 나가지 않게
	if id == "":   # 빈 칸: 장비는 부위 그림자, 나머지는 메뉴 그림
		if sys == 0:
			_ghost(sb, Codex.icon(Codex.items.filter(func(x): return int(x["system"]) == 0 and EQ_SLOTS[k][1].has(x["shape"]))[0]["id"]), 74)
		else:
			_ghost(sb, "res://assets/icons/sys_%d.png" % sys, 48)
	sb.pressed.connect(func():
		dlg.hide()
		dlg.queue_free()
		_open_page(PlayerGame.SYSTEM_NAMES[sys]))
	parent.add_child(sb)


func _layout_page(open: bool) -> void:
	# 세로 화면 장르 표준 — 전투 화면은 열림·닫힘과 상관없이 같은 높이(BATTLE_H_PORTRAIT), 그 아래를 메뉴 패널(열림) 또는 퀘스트·소식(닫힘)이 채움
	main_area.size_flags_vertical = Control.SIZE_FILL if open else Control.SIZE_EXPAND_FILL
	battle_view.custom_minimum_size.y = battle_h(size.y)
	var full: bool = page_title.text == "소환"   # 소환은 언제나 화면 가득
	var big := open and (page_big or full) and page_title.text != HOME_PAGE
	main_area.visible = not big
	var qto: Control = battle_view if not open else page_area if big else main_area   # 전투가 화면 전체면 왼쪽 위 판, 메뉴를 크게 보면 탭 바 위, 아니면 전투 아래 한 줄
	if quest_card != null and quest_card.get_parent() != qto:
		if quest_at < 0:
			quest_at = quest_card.get_index()
		for qc in [quest_card, event_card]:
			qc.reparent(qto, false)
			qc.custom_minimum_size = Vector2.ZERO
		if qto == main_area:
			main_area.move_child(quest_card, quest_at)
			main_area.move_child(event_card, quest_at + 1)
		_quest_look(not open)
	banner_pics = banner_pics.filter(func(q): return is_instance_valid(q))
	for bp in banner_pics:
		bp.custom_minimum_size.y = bp.get_meta("big") if big else bp.get_meta("small", 92)
	page_big_btn.visible = page_title.text != HOME_PAGE and not full
	page_big_btn.text = ""
	page_big_btn.icon = UiTheme.icon("res://assets/art/%s.png" % ("ui_down" if page_big else "ui_up"), 24)
	page_big_btn.tooltip_text = "작게" if page_big else "크게"
	battle_box.size_flags_vertical = Control.SIZE_FILL if open else Control.SIZE_EXPAND_FILL
	if _side_cols.size() > 1:
		side_btns["패스"].visible = not open and not _tab_hidden.get("패스", true)
		var rc := _side_cols[1] as BoxContainer
		var lc := _side_cols[0] as BoxContainer   # 전투가 화면 전체면 오른쪽 한 줄로 이어 붙임
		for sb: Button in side_btns.values() + [mail_btn, qh_btn, lim_btn]:
			sb.custom_minimum_size = Vector2(67, 70) if open else Vector2(84, 76)
			sb.add_theme_constant_override("icon_max_width", 40 if open else 58)
			if sb.get_child_count() > 0:   # 빨간 점
				sb.get_child(0).position = Vector2(50, 0) if open else Vector2(62, 2)
		lim_btn.reparent(rc if open else chips, false)   # 전투 화면에서는 몬스터를 가리지 않게 위쪽 칩 줄에
		UiTheme.overlay(lim_btn, open)
		lim_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP if open else VERTICAL_ALIGNMENT_CENTER
		lim_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if open else HORIZONTAL_ALIGNMENT_LEFT
		if not open:
			lim_btn.custom_minimum_size = Vector2(122, 48)
			lim_btn.add_theme_constant_override("icon_max_width", 26)
		lc.set_anchors_preset(Control.PRESET_TOP_LEFT if open else Control.PRESET_TOP_RIGHT)
		lc.grow_horizontal = Control.GROW_DIRECTION_END if open else Control.GROW_DIRECTION_BEGIN
		lc.offset_right = 14.0 if open else -4.0
		lc.offset_left = lc.offset_right
		lc.offset_top = 72.0 if open else 124.0
		lc.offset_bottom = lc.offset_top
		rc.vertical = not open
		rc.grow_vertical = Control.GROW_DIRECTION_BEGIN if open else Control.GROW_DIRECTION_END
		rc.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if open else Control.PRESET_TOP_RIGHT)
		rc.offset_right = -140.0 if open else -4.0
		rc.offset_left = rc.offset_right - 72.0
		rc.offset_top = -4.0 if open else 124.0 + side_btns.values().filter(func(q): return q.visible).size() * 79.0
		rc.offset_bottom = rc.offset_top
		rc.add_theme_constant_override("separation", 3)
		wide_row.visible = not open
		auto_round.visible = not open
		skill_auto_btn.visible = open
		chips.position = Vector2(92, 76) if open else Vector2(12, 124)
	hint.visible = not open or page_title.text == HOME_PAGE
	msg_box.visible = false
	msg_box.size_flags_vertical = Control.SIZE_FILL if open else Control.SIZE_EXPAND_FILL
	page_close_btn.text = ""
	page_close_btn.icon = UiTheme.icon("res://assets/art/ui_close.png", 24)
	page_close_btn.tooltip_text = "닫기"
	if gift_btn != null:
		gift_btn.visible = Daily.gift_wait(game) == 0.0 or not open and Daily.gift_wait(game) > 0.0
	for nm in menu_btns:   # 열린 메뉴 버튼 강조
		_set_tab_on(menu_btns[nm], open and _in_menu(nm))


func _in_menu(nm: String) -> bool:   # 지금 열린 화면이 이 메뉴 안의 것인지
	return page_title.text == nm or GROUPS.get(nm, []).has(page_title.text)


func _set_tab_on(b: Button, on: bool) -> void:   # 선택된 탭 강조 — 금색 테두리 틀 + 금색 글자 (아이콘을 물들이지 않음)
	if b.get_meta("tab_on", -1) == int(on):
		return
	b.set_meta("tab_on", int(on))
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, UiTheme.tex("tab_on" if on else "tab_off"))
	if b.has_meta("line"):   # 화면 안 탭은 위 제목 탭과 층이 구별되게 밑줄만
		for st in ["normal", "hover", "pressed"]:
			var ls := UiTheme.box(Color(1, 1, 1, 0.06 if on else 0.0), UiTheme.GOLD if on else UiTheme.BORDER, 0)
			ls.border_width_bottom = 4 if on else 2
			b.add_theme_stylebox_override(st, ls)
	if b.has_meta("bar"):   # 아래 탭: 고른 칸만 판 위로 솟고 그림이 커짐
		b.icon = UiTheme.icon(b.get_meta("bar"), 70 if on else 64)
		b.z_index = int(on)
		for st in ["normal", "hover", "pressed"]:
			var bs: StyleBox = UiTheme.tex("tab_on") if on else UiTheme.box(Color(1, 1, 1, 0.08 if st == "hover" else 0.0), Color.TRANSPARENT, 10)
			if on:
				(bs as StyleBoxTexture).expand_margin_top = 12.0
			else:
				bs.content_margin_top = 14.0
			b.add_theme_stylebox_override(st, bs)
	b.add_theme_color_override("font_color", UiTheme.GOLD if on else Color("c3cbf0"))


func _flat(b: Button) -> void:   # 켜고 끄는 고르기 버튼: 꺼지면 짙은 칸, 켜지면 금색
	for st in ["normal", "hover"]:
		b.add_theme_stylebox_override(st, UiTheme.tex("tab_off"))
	for st in ["pressed", "hover_pressed"]:   # 고른 칸도 탭과 같은 모양 (금색은 눌러야 할 단추에만)
		b.add_theme_stylebox_override(st, UiTheme.tex("tab_on"))
	for fcn in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(fcn, UiTheme.GOLD)


var _tab_hidden := {}   # 메뉴 이름 → 지난번 숨김 여부 (개방 알림용)


func _apply_tab_open(gm) -> void:
	for t in TAB_OPEN:
		var c := _find_page(t[0])
		if c == null:
			continue
		var hide: bool = not (gm.best >= t[1] and gm.day >= t[2]) and not gm.ended and not (TAB_LOOP.has(t[0]) and gm.loops >= TAB_LOOP[t[0]])
		var ptc := c.get_parent() as TabContainer   # 묶음 안의 탭도 지원
		var pcur := ptc.current_tab
		ptc.set_tab_hidden(ptc.get_tab_idx_from_control(c), hide)
		if not hide and pcur >= 0 and ptc.current_tab != pcur:   # 다 숨어 있던 묶음은 -1
			ptc.current_tab = pcur
		if side_btns.has(t[0]):   # G-6 — 아직 안 열린 탭의 왼쪽 빠른 아이콘도 숨김
			var sbv: bool = not hide and not (t[0] == "패스" and page_area.visible)   # 메뉴를 열면 패스는 뒷줄 영웅을 가려서 뺌
			if side_btns[t[0]].visible != sbv:
				side_btns[t[0]].visible = sbv
				if _ready_done:
					_layout_page(page_area.visible)   # 아래 우편·사냥 자리도 다시
		if _tab_hidden.get(t[0], false) and not hide and _ready_done:   # 숨겨졌던 메뉴가 열리는 순간 배너 + 다음 개방 목표 (상용 공통)
			battle_view.banner("%s 개방" % t[0])
			_sfx("enhance")
		var was: bool = _tab_hidden.get(t[0], true)
		_tab_hidden[t[0]] = hide
		if hide and not was and page_area.visible and page_title.text == t[0]:   # 보던 메뉴가 잠기면(새 게임·불러오기) 닫음
			_close_page.call_deferred()
		if t[0] == "강화":
			for si in enh_cards:
				enh_cards[si].visible = not hide and (si == Companions.SYS or Ads.sys_open(gm, si))
				if enh_titles.has(si):
					enh_titles[si].visible = not hide
		if t[0] == "옵션":
			for si in opt_rows:
				if opt_titles.has(si):
					opt_titles[si].visible = not hide
				for r in opt_rows[si]:
					r.visible = not hide and (si == Companions.SYS or Ads.sys_open(gm, si))
		if menu_btns.has(t[0]):
			_menu_lock(t[0], t[1] if hide else 0)
	for s in Ads.SYS_OPEN:   # 소환 탭은 그 메뉴와 함께 열림
		var stb: Button = summon_tabs[SUMMON_ORDER.find(s)]
		stb.visible = Ads.sys_open(gm, s)
		if not stb.visible and stb.get_meta("on_seg", false):
			summon_tabs[0].pressed.emit()
	for g in GROUPS:   # 묶음 버튼은 안의 페이지가 하나라도 열리면 보임
		var gc := tabs.get_node_or_null(g) as TabContainer
		if gc != null and menu_btns.has(g):
			var open_n := 0
			for i in range(gc.get_tab_count()):
				if not gc.is_tab_hidden(i):
					open_n += 1
			_menu_lock(g, 0 if open_n > 0 else TAB_OPEN.filter(func(x): return x[0] == GROUPS[g][0])[0][1])
	for si in enh_titles:   # [도감] 하나만 남은 나누기 줄도 숨김
		enh_titles[si].get_parent().visible = enh_titles[si].visible or opt_titles[si].visible
		for tb: Button in [enh_titles[si], opt_titles[si]]:
			if not tb.visible and tb.get_meta("on_seg", false):
				(tb.get_parent().get_child(0) as Button).pressed.emit()


func _draw_lock(ci: CanvasItem, m: Vector2, z: float, shut: bool) -> void:   # 자물쇠 (z: 크기, shut: 잠김. 풀려 있으면 흐리게)
	var sz := Vector2.ONE * 32.0 * z
	ci.draw_texture_rect(UiTheme.icon("res://assets/art/ui_lock.png", roundi(sz.y)), Rect2(m - Vector2(0, 2) * z - sz / 2.0, sz), false, Color.WHITE if shut else Color(0.6, 0.65, 0.85, 0.4))


func _menu_lock(nm: String, stage: int) -> void:   # 아직 안 열린 메뉴: 어둡게 + 자물쇠 (stage 0 이면 열림)
	var b: Button = menu_btns[nm]
	b.set_meta("lock", Formulas.label(stage) if stage > 0 else "")
	b.self_modulate = Color(0.5, 0.5, 0.6) if stage > 0 else Color.WHITE
	var k := b.get_node_or_null("Lock") as Control
	if k == null:
		if stage <= 0:
			return
		k = Control.new()
		k.name = "Lock"
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.set_anchors_preset(Control.PRESET_FULL_RECT)
		k.draw.connect(func():
			_draw_lock(k, Vector2(k.size.x / 2.0 + 16.0, k.size.y * 0.42), 1.0, true))
		b.add_child(k)
	k.visible = stage > 0


var _icons_done := false   # 탭 아이콘은 첫 갱신에서 한 번만 적용 (탭이 모두 만들어진 뒤)
var _seen_dg := -1   # 새 던전 개방 알림용 (개방된 던전 수)
var _ready_done := false   # _ready 완료 여부 (자동 저장 보호)
var _cp_held := false   # 창을 닫으면 보일 상승분이 있음
var _last_cp := -1.0   # 전투력 상승 알림용 직전 기본 전투력
var _seen_world := -1   # 마지막으로 확인한 소환 풀 월드 (개방 알림용)


var _ticking := false   # 0.1초마다 도는 자동 갱신인지
var _tick_n := 0
var _badge := {}


var _team_sig := 0
var _team_dot := false

func _due(k: int, every := 5) -> bool:   # 무거운 묶음은 자동 갱신 다섯 번에 한 번씩 번갈아 (누른 때는 늘 전부)
	return not _ticking or _tick_n % every == k


func _refresh_ach(gm: PlayerGame) -> void:   # _refresh 에서 떼어 냄
	var al: Array = []
	var al_done: Array = []   # 달성한 업적은 아래로 (남은 업적이 먼저 보이게)
	var apr_seen := {}
	for a in Achievements.list(gm):
		if gm.ach_done.has(a[0]):
			al_done.append("✔ %s" % a[1])
		else:
			var apr := Achievements.progress(gm, a[0])   # 미달성 업적에 지금 진행 표시
			var afam: String = str(a[0]).split("_")[0]   # 같은 종류(stage·world·tier…)는 첫 미달성 줄에만
			if apr_seen.has(afam):
				apr_seen[afam][1] += 1
				continue
			apr_seen[afam] = [al.size(), 0]
			al.append("· %s%s" % [a[1], "   %s" % apr if apr != "" else ""])
	var ach_total := Achievements.list(gm).size()   # 줄 수가 아니라 전체 업적 수
	al.append_array(al_done)
	ach_all_btn.visible = not gm.ach_due.is_empty()
	ach_label.text = "달성 %d / %d" % [Achievements.got(gm), ach_total]
	ach_bar.max_value = ach_total
	ach_bar.value = Achievements.got(gm)
	_ach_got_fill(gm)
	al.append(str(gm.ach_due))
	if "\n".join(al) != ach_sig:   # UI-6 — 바뀔 때만 다시 그림 (refresh 0.1초마다)
		ach_sig = "\n".join(al)
		for ch in ach_box.get_children():
			ch.queue_free()
		var ach_rows: Array = Achievements.list(gm)   # 종류마다 다음 단계만 골라, 거의 다 된 것부터
		var ach_seen := {}
		ach_rows = ach_rows.filter(func(q):
			var qf: String = str(q[0]).split("_")[0]
			if gm.ach_done.has(q[0]) or ach_seen.has(qf):
				return false
			ach_seen[qf] = true
			return true)
		var ach_rt := {}
		for q in ach_rows:
			ach_rt[q[0]] = Achievements.ratio(gm, q[0])
		ach_rows.sort_custom(func(x, y): return ach_rt[x[0]] > ach_rt[y[0]])
		for a in Achievements.list(gm).filter(func(q): return gm.ach_due.has(q[0])):   # 받을 것부터
			_ach_tile(gm, a)
		for a in ach_rows:
			if not apr_seen.has(str(a[0]).split("_")[0]) or gm.ach_done.has(a[0]):
				continue
			apr_seen.erase(str(a[0]).split("_")[0])
			_ach_tile(gm, a)


func _refresh() -> void:
	if not is_inside_tree():
		return
	if not _ticking:
		_autosave = maxf(_autosave, 58.0)
	var gm := game
	_bgm_world(Formulas.world_of(gm.g))
	var dg_open := 0
	for o in Dungeons.OPEN:
		if gm.max_g >= o:
			dg_open += 1
	if _seen_dg >= 0 and dg_open > _seen_dg:   # 새 던전 개방 배너
		battle_view.banner("새 던전 개방!  %s" % Dungeons.NAMES[dg_open - 1])
	_seen_dg = dg_open
	if _seen_world < 0:
		_seen_world = gm.pool_world()
	elif gm.pool_world() > _seen_world:   # 월드 개방 → 신규 소환 등급 알림
		_seen_world = gm.pool_world()
		_sfx("world")
		_buzz(120)
		if _ready_done:   # 신규 캐릭터 공개 창 (성공 방치형 공통 — 새 지역 = 새 영웅 소개)
			_pending_reveal = _seen_world
	if _due(0):
		_apply_tab_open(gm)
	if not _ticking or _tick_n % 2 == 1:   # 0.1초마다 몰리던 일을 두 번에 나눔
		_refresh_stage()
	back_bg.texture = UiTheme.blur(gm.pool_world())
	if side_bg.visible:
		side_bg.texture = UiTheme.backdrop(Formulas.world_of(gm.g))
	var cpn := gm.cp()   # 기본 전투력이 0.5% 이상 오르면 알림 (버프·환생 하락은 제외)
	var held := _modal_open() and cpn > _last_cp   # 창 뒤에서 사라지지 않게, 닫는 순간 한 번에 보임
	if _last_cp > 0.0 and cpn > _last_cp * 1.005 and not battle_view.in_contest() and not held:
		battle_view.cp_up((cpn / _last_cp - 1.0) * 100.0)
		if _cp_held and cpn >= _last_cp * 1.5:   # 산 것과 뽑은 것으로 크게 세졌을 때
			battle_view.banner("전투력 x%s" % NumFmt.korean(cpn / _last_cp))
			battle_view.power_up()
	if not held or _last_cp < 0.0:
		_last_cp = cpn
	_cp_held = held
	var auto_sys: Array = []   # 이번에 자동 편성한 시스템 (알림 한 줄로)
	for ns in Items.SYS:   # 새 아이템 발견 알림 (처음 갱신 때는 기준만 잡음)
		var newl: Array = []
		var seen: Dictionary = _seen_items.get(ns, {})
		for nk in range(Formulas.GRADE_COUNT):
			for nv in range(Items.VARIANTS):
				if Items.count(gm, ns, nk, nv) > 0 and not seen.has(Items.key(nk, nv)):
					seen[Items.key(nk, nv)] = true
					newl.append(Items.name_of(ns, nk, nv))
		if not gm.formation.has(str(ns)) and not seen.is_empty():   # 처음 얻은 시스템은 자동 편성 (한 번도 편성한 적 없을 때만 — 직접 비운 편성은 그대로)
			Items.auto_form(gm, ns)
			auto_sys.append(PlayerGame.SYSTEM_NAMES[ns])
		if _seen_items.has(ns) and not newl.is_empty():
			battle_view.toast("NEW [%s]  %s%s" % [PlayerGame.SYSTEM_NAMES[ns], newl[-1], " 외 %d종" % (newl.size() - 1) if newl.size() > 1 else ""])
		_seen_items[ns] = seen
	if not auto_sys.is_empty():
		battle_view.toast("도감 [%s] 자동 편성" % auto_sys[0])
	_refresh_extras(gm)   # 우편함·빠른 사냥·일일 상점·길드
	if _due(1, 10):   # 레이드 힘까지 셈해서 무거움. 아래 [한 번에 끝내기]와 번갈아
		_badge = Badges.menus(gm)
		var tsig := hash([gm.comp, gm.comp_shard, Companions.party(gm), gm.holdings[Companions.SYS], gm.blocked])   # 편성이 바뀔 때만 계산
		if tsig != _team_sig:
			_team_sig = tsig
			_team_dot = Companions.auto_better(gm, 1.2) and Companions.auto_shows(gm)
		if _team_dot:   # 훨씬 센 편성이 있을 때만 (조금 약한 조합은 취향으로 둠)
			_badge["영웅"] = true
			_badge["영웅_0"] = true
		for bi in enh_titles:   # 첫 탭(도감·편성)의 점
			_dot_on(enh_titles[bi].get_parent().get_child(0), _badge.has(PlayerGame.SYSTEM_NAMES[bi] + "_0"))
	var badge := _badge   # 받을 보상이 있는 메뉴에 빨간 점
	for nm in menu_dots:
		menu_dots[nm].visible = badge.has(nm) and menu_btns[nm].get_meta("lock", "") == ""
		for sub in GROUPS.get(nm, []):   # G-1 — 묶음 안 메뉴에 점이 있으면 묶음 버튼에도
			if badge.has(sub) and not _tab_hidden.get(sub, false):
				menu_dots[nm].visible = true
		if page_area.visible and _in_menu(nm):   # 이미 들어와 있는 메뉴. 안쪽 탭의 점이 대신 알림
			menu_dots[nm].visible = false
	var any_free := false   # FREE 딱지 — 시스템별 무료 소환, [소환]은 하나라도 있으면
	for si: int in PlayerGame.SYS:
		var fr: bool = Ads.free_pull_ready(gm, si)
		any_free = any_free or fr
		if menu_free.has(PlayerGame.SYSTEM_NAMES[si]):
			menu_free[PlayerGame.SYSTEM_NAMES[si]].visible = fr
	if menu_free.has("소환"):
		menu_free["소환"].visible = any_free
	for g in GROUPS:   # G-1 — 묶음 안 시스템이 무료 소환 가능하면 묶음 버튼에 FREE
		if menu_free.has(g):
			var gf := false
			for sub in GROUPS[g]:
				var gsi := PlayerGame.SYSTEM_NAMES.find(sub)
				if gsi >= 0 and Ads.free_pull_ready(gm, gsi):
					gf = true
			menu_free[g].visible = gf
	for nm in menu_free:   # FREE 딱지가 보이면 빨간 점은 숨김 (같은 알림 두 번 — 하단 버튼 줄이 표시투성이였음)
		if menu_free[nm].visible and menu_dots.has(nm):
			menu_dots[nm].visible = false
	var hd := Dungeons.hot(gm)
	menu_hot.visible = Dungeons.can_run(gm, hd) and menu_btns["모험"].get_meta("lock", "") == "" and not (page_area.visible and _in_menu("모험"))
	if menu_hot.visible:
		menu_dots["모험"].visible = false
		if menu_hot.get_meta("i", -1) != hd:
			menu_hot.set_meta("i", hd)
			(menu_hot.get_child(0).get_child(0) as TextureRect).texture = UiTheme.icon("res://assets/icons/%s.png" % ["cur_gold", "frag", "stat_0", "sys_3", "sys_4", "sys_2", "rune"][hd], 22)
	side_dots["일일"].visible = badge.has("일일") or badge.has("업적") and not _tab_hidden.get("업적", false)
	_head_tabs(badge)
	side_dots["패스"].visible = badge.has("패스")
	side_dots["이벤트"].visible = badge.has("이벤트")
	speed_btn.text = ("x2" if gm.speed_on else "x1") if gm.owned["speed2x"] else "구매"
	_chip_lit(speed_btn, gm.owned["speed2x"] and gm.speed_on)
	if not _icons_done:
		_icons_done = true
		_apply_tab_icons()
	btn_demon.visible = not gm.demon_bought and gm.max_g > 9 * Formulas.STAGES and shop_tab == "추천"
	var hl: Array = gm.hero_level()   # 용사 레벨·경험치
	battle_view.lead = Companions.illust(gm, Companions.party(gm)[0]).get_file().get_basename() if not Companions.party(gm).is_empty() else "hero"
	if profile_face.get_meta("pic", "") != battle_view.lead:   # 대표 그림은 편성 첫 칸
		profile_face.set_meta("pic", battle_view.lead)
		get_tree().call_group("lead", "queue_redraw")
		profile_face.texture = load("res://assets/art/face_%s.png" % battle_view.lead)
	profile_name.text = "%s Lv.%d%s" % [Lang.own(gm.nick), hl[0], "   VIP %d" % gm.vip_level() if gm.vip_level() > 0 else ""]
	var vb5 := gm.vip_level() / 5   # VIP 5·10·15 마다 얼굴 틀 색이 오름
	if int(profile_face.get_meta("vb", 0)) != vb5:
		profile_face.set_meta("vb", vb5)
		(profile_face.get_parent() as Control).add_theme_stylebox_override("panel", _grade_box(Codex.rarities[vb5 + 2]["color"], 4))
	profile_name.add_theme_font_size_override("font_size", 15 if gm.nick.length() > 5 else 18)   # 여덟 글자 이름에 VIP 까지 붙으면 윗줄이 넘침
	exp_bar.value = hl[1]
	if _seen_level >= 0 and hl[0] > _seen_level and not battle_view.in_contest():
		battle_view.flash("LEVEL UP!  Lv.%d" % hl[0])   # 레벨 업은 잦아서 작은 효과로
	_seen_level = hl[0]
	top.text = "%d일차%s%s" % [gm.day, " · 환생 %d회" % gm.loops if gm.loops > 0 else "", " · " + BattleView.rank_text(gm.tier) if gm.tier > 0 else ""]
	_roll_to(chip_gold, gm.gold)
	gold_rate.text = "+%s/분" % NumFmt.korean(gm.gold_per_min())
	if _vip_seen < 0:
		_vip_seen = gm.vip_level()
	gold_rate.visible = gm.best >= 100 or gm.loops > 0   # 첫 3분은 나아갈수록 줄어들기만 하는 숫자라 뺌
	if not battle_view.in_contest() and not _gem_hold:
		_roll_to(chip_gem, gm.gems)
		_roll_to(chip_stone, gm.stones)
	if gold_rate.visible and (safe_root.get_child(0) as Control).get_combined_minimum_size().x > size.x - 24.0 - (20.0 if _rate_hid else 0.0):
		gold_rate.visible = false
	_rate_hid = not gold_rate.visible
	chip_won.text = NumFmt.korean(gm.won)
	var r := gm.ratio()
	var gap := gm.boss_gap(gm.g)
	var next_boss := (gm.g + gap - 1) / gap * gap   # 다음(또는 현재) 보스 이름
	world_label.text = "%s  |  다음 보스: %s (%s)" % [WorldData.world_name(Formulas.world_of(gm.g)), WorldData.boss_name(next_boss), Formulas.label(next_boss)]
	line_label.text = ""
	ticker_label.text = ""
	ticker_label.visible = ticker_label.text != "" and not page_area.visible   # 비어 있으면 줄 숨김 (세로 공간 절약)
	line_label.visible = line_label.text != "" and not page_area.visible
	_tint(ticker_label, "font_color", UiTheme.TEXT_DIM)
	_tint(line_label, "font_color", UiTheme.TEXT_DIM)
	if _cur() == info_box.get_parent():   # 정보 탭은 보고 있을 때만 갱신
		var itx := Info.text(gm)
		if itx != info_label.text:   # G-19 — 글이 바뀔 때만 카드 다시
			info_label.text = itx
			for c in info_box.get_children():
				if c != info_label:
					c.queue_free()
			for blk in itx.split("\n\n", false):
				var ln: PackedStringArray = blk.strip_edges().split("\n", true, 1)
				var ic := _card(info_box)
				var it := Label.new()
				it.text = ln[0].trim_prefix("■").strip_edges()
				_tint(it, "font_color", UiTheme.GOLD)
				it.add_theme_font_size_override("font_size", 18)
				ic.add_child(it)
				if ln.size() > 1:
					var rates := HBoxContainer.new()   # "N: 91%" 글 줄 → 등급 색 칸
					rates.add_theme_constant_override("separation", 8)
					ic.add_child(rates)
					var rest: Array = []
					for one in ln[1].split("\n"):
						var kv: PackedStringArray = one.strip_edges().split(": ")
						var rk: Array = Codex.rarities.filter(func(r): return r["name"] == kv[0])
						if kv.size() < 2 or rk.is_empty():
							rest.append(one.strip_edges())
							continue
						var rl := Label.new()
						rl.text = "%s\n%s" % [kv[0], kv[1]]
						rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
						rl.add_theme_stylebox_override("normal", UiTheme.box(Color(rk[0]["color"]).darkened(0.68), rk[0]["color"], 8, 2))
						rates.add_child(rl)
					ln[1] = "\n".join(rest)
					var ib := Label.new()
					ib.text = ln[1]
					ib.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					ib.custom_minimum_size.x = 600
					ic.add_child(ib)
	for si: int in PlayerGame.SYS:   # 시스템 페이지 갱신
		if _cur() == _find_page(PlayerGame.SYSTEM_NAMES[si]):   # (래핑 후 탭 노드는 스크롤 컨테이너)
			_refresh_enhance()
			_refresh_options()
			if item_ui.has(si):   # 개별 아이템
				_refresh_items(si)
			if codex_ui.has(si):   # 장비·유물 도감
				_refresh_codex(si)
			if si == Companions.SYS and not comp_ui.is_empty():
				_refresh_comp()
			sys_info[si].text = summon_rows[si].text.replace("\n", "   ")
			var parts: Array = []
			for k in range(Formulas.GRADE_COUNT - 1, -1, -1):
				if game.holdings[si][k] > 0:
					parts.append("%s %s장" % [PlayerGame.GRADE_NAMES[k], NumFmt.count(game.holdings[si][k])])
			sys_hold[si].text = "보유: " + (" · ".join(parts) if parts.size() > 0 else "없음")
			if Codex.SYS.has(si) or si == Companions.SYS:   # 장비·유물(·영웅)은 도감 등급별 발견 수 (위 도감 머리글과 겹치지 않게 짧게)
				sys_hold[si].text = "소환 등급 확률: N ~ %s 까지 등장" % Codex.rarities[Codex.rarity_of_grade(game.pool_top())]["name"]
	if _cur() == dg_box.get_parent():
		_refresh_dungeons()
	if _cur() == opt_box.get_parent():
		_refresh_options()   # 옵션 탭은 보고 있을 때만 갱신
	if _cur() == enh_box.get_parent():
		_refresh_enhance()   # 강화 탭은 보고 있을 때만 갱신
	if _cur() != null and _cur().name == "도감":   # 아이템 도감 요약 (발견 수·보너스)
		var ic: Array = []
		var tot := 0
		for cs in Codex.SYS:
			var dn := Codex.discovered(gm, cs)
			tot += dn
			ic.append("%s %d/%d" % [PlayerGame.SYSTEM_NAMES[cs], dn, Codex.list(cs).size()])
		tot += Companions.discovered(gm)
		ic.append("영웅 %d/%d" % [Companions.discovered(gm), Companions.all.size()])
		var cr := Items.codex_ready(gm)   # 도감 달성 보상 버튼
		var cn := 0   # 끝없이 이어지는 단계
		while gm.codex_claimed.has(cn):
			cn += 1
		codex_btn.disabled = cr < 0
		_hl(codex_btn, cr >= 0)
		var cgsum := 0.0   # 받을 수 있는 단계 합계
		var cgi := 0
		var cgp := Items.codex_score(gm)
		while Items.codex_goal(cgi) <= cgp:
			if not gm.codex_claimed.has(cgi):
				cgsum += Items.codex_gems(cgi)
			cgi += 1
		codex_btn.text = "도감 보상  %s" % NumFmt.korean(cgsum) if cr >= 0 else "다음 보상  %s" % NumFmt.korean(Items.codex_gems(cn))
		codex_btn.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26) if cr >= 0 or cn >= 0 else null
		_mid_icon(codex_btn)
		item_codex_label.text = "도감 점수  %d / %d" % [cgp, Items.codex_goal(cgi)]
		(item_codex_label.get_parent() as ProgressBar).value = float(cgp) / Items.codex_goal(cgi)
		mon_label.text = "몬스터 도감   전투력 +%.1f%%" % ((Codex.mon_mult(gm) - 1.0) * 100.0)
		for wi in range(world_cells.size()):
			var wmb: ProgressBar = world_cells[wi].get_meta("mbar")
			var sky: Array = world_cells[wi].get_meta("sky")   # 긴 휴대폰에서 크게 보면 그림 칸을 키워 아래를 채움
			var wh := 126.0 + (_spare_h() * 0.19 if page_big else 0.0)
			sky[0].custom_minimum_size.y = wh
			var ms := minf(54.0 * wh / 126.0, 68.0)
			for wmt in sky[1].get_children():
				wmt.custom_minimum_size = Vector2(ms, ms)
			sky[1].position.y = wh - ms - 14.0
			wmb.value = range(wi * 4, wi * 4 + 4).reduce(func(a, i): return a + Codex.mon_lv(gm, i), 0)
			wmb.visible = gm.max_g > wi * Formulas.STAGES
		for cs in codex_tiles:
			var cf: int = Companions.discovered(gm) if cs == Companions.SYS else Codex.discovered(gm, cs)
			var ca: int = Companions.all.size() if cs == Companions.SYS else Codex.list(cs).size()
			codex_tiles[cs].text = "%s\n%d/%d" % [PlayerGame.SYSTEM_NAMES[cs], cf, ca]
			_tile_state(codex_tiles[cs], "", false, float(cf) / ca)
	if gm.best != _codex_best or gm.pool_world() != _codex_world:
		_codex_best = gm.best
		_codex_world = gm.pool_world()
		var cl: Array = []
		for z in WorldData.codex(gm.best):
			cl.append(z["name"])
		codex_label.text = "처치한 보스 %d" % cl.size()
		for wi in range(world_cells.size()):   # 그림 칸 상태 — 지나온/지금/잠김
			var wcp: PanelContainer = world_cells[wi]
			wcp.get_meta("go").disabled = wi + 1 > gm.pool_world()
			var wst := StyleBoxFlat.new()
			wst.bg_color = Color(0, 0, 0, 0)
			wst.set_border_width_all(3 if wi + 1 == gm.pool_world() else 1)
			wst.border_color = UiTheme.GOLD if wi + 1 == gm.pool_world() else Color(0.1, 0.1, 0.15)
			wcp.add_theme_stylebox_override("panel", wst)
			var wopen: bool = wi + 1 <= gm.pool_world()   # 안 열린 월드는 몬스터를 그림자로, 이름은 ???
			wcp.modulate = Color.WHITE if wopen else Color(0.55, 0.55, 0.65)
			wcp.get_meta("title").text = "%d  %s" % [wi + 1, WorldData.world_name(wi + 1) if wopen else "???"]
			wcp.tooltip_text = "월드 %d  %s" % [wi + 1, WorldData.world_name(wi + 1) if wopen else "???"]
			for wmt in wcp.find_children("*", "TextureRect", true, false):
				if wmt != wcp.get_child(0): wmt.self_modulate = Color.WHITE if wopen and (wmt.has_meta("mon") or gm.best >= (wi + 1) * Formulas.STAGES) else Color(0.02, 0.02, 0.06)
				wmt.tooltip_text = BattleView.mon_name(wmt.get_meta("mon", ""), wi + 1) if wi + 1 <= gm.pool_world() else "???"   # 몬스터 그림 툴팁도 잠기면 ???
	battle.text = "%s %s   전투력 %s / 권장 %s   (x%s)" % [Formulas.label(gm.g), "[보스]" if gm.is_boss() else "", NumFmt.cp(gm.cp() * gm.ad_buff()), NumFmt.cp(gm.req()), NumFmt.korean(r)]
	var allies := []   # 함께 싸우는 영웅·펫 — 시스템별 최고 등급과 등급 색 (없으면 -1)
	for si in [2, 3, 0]:
		var bk := -1
		for kk in range(Formulas.GRADE_COUNT):
			if gm.holdings[si][kk] > 0:
				bk = kk
		allies.append([bk, GRADE_COLORS[bk] if bk >= 0 else Color.WHITE, PlayerGame.GRADE_NAMES[bk] if bk >= 0 else ""])
	var worn_i := Codex.list(0).rfind_custom(func(it): return Codex.copies(gm, it["id"]) > 0)   # 용사 빛은 옛 12단계 색(분홍) 대신 가진 장비의 가장 높은 등급 색
	allies[2] = [int(Codex.list(0)[worn_i]["rarity"]), Codex.color(Codex.list(0)[worn_i]["id"]), ""] if worn_i >= 0 else [-1, Color.WHITE, ""]
	var team := []   # 편성한 영웅·펫 [그림 경로, 등급 색, 펫인지]
	# 편성한 영웅 — 일러스트 기반 도트로 함께 싸움
	var line_up: Array = Companions.party(gm)
	if _hero_fight():   # 여러 팀이 차례로 싸움
		var per: int = ct_cast[2]
		var wave := int(battle_view.contest_part() * ceilf(float(ct_cast[1].size()) / per))
		line_up = ct_cast[1].slice(wave * per, (wave + 1) * per)
		if int(battle_view._ct.get("wave", -1)) != wave and not line_up.is_empty() and not battle_view._ct_over():   # 팀이 나올 때마다 가장 센 영웅이 스킬을 씀
			battle_view._ct["wave"] = wave
			var ace: String = line_up.reduce(func(x, y): return y if HeroParty.power(gm, y) > HeroParty.power(gm, x) else x)
			battle_view.comp_fx(Companions.role_name(ace), _comp_face(gm, ace), tr(Companions.info(ace)["skill"]), Companions.info(ace)["fx"], int(Companions.info(ace)["rarity"]))
	line_up.reverse()   # 첫 칸이 맨 앞
	var raiding: bool = _hero_fight() and ct_cast[2] == HeroParty.RAID_TEAM
	var bonded := HeroParty.bonds(ct_cast[1]) if _hero_fight() and not raiding else []
	for cid in line_up:
		var tag := ""   # 맞춘 약점·특성·인연 (편성 창의 딱지와 같은 말)
		if raiding:
			tag = "약점" if Companions.role_i(cid) == HeroParty.weak(gm) else Companions.trait_i(cid, 0) if HeroParty.fits(gm, cid) else ""
		elif bonded.any(func(x): return x.has(cid)):
			tag = "인연"
		team.append([Companions.sprite(gm, cid), Companions.color(cid), false, 2.1, BattleView.ROLE_COLORS[Companions.role_name(cid)] if Companions.active_left(gm, cid) > 0.0 else null, Companions.info(cid)["fx"], tag])
	for cc in gm.comp_casts if not _hero_fight() else []:   # 영웅 스킬 발동 알림. 다른 팀이 싸우는 동안은 숨김
		battle_view.comp_fx(Companions.role_name(cc[0]), _comp_face(gm, cc[0]), tr(Companions.info(cc[0])["skill"]) + tr(cc[1]) + "  " + Lang.s(Companions.skill_gain(gm, cc[0])), Companions.info(cc[0])["fx"], int(Companions.info(cc[0])["rarity"]))
	gm.comp_casts.clear()
	# 펫 — 도감에서 가장 좋은 펫이 용사를 따라다님
	var pbest := Codex.pet(gm)   # 고른 펫
	if pbest != "":
		team.append([Codex.icon(pbest), Codex.color(pbest), true])
	var gear := []   # 편성한 장비·유물 그림 — 용사 주위를 떠다님
	for gs in [0, 4]:   # 장비·유물 도감에서 가장 좋은 것 하나씩
		var gbest := ""
		for git in Codex.list(gs):
			if Codex.copies(gm, git["id"]) > 0 and (gbest == "" or [git["rarity"], Codex.lv(gm, git["id"])] > [Codex.item(gbest)["rarity"], Codex.lv(gm, gbest)]):
				gbest = git["id"]
		if gbest != "":
			gear.append(Codex.icon(gbest))
	for gs in []:
		for gk in Items.team(gm, gs):
			var gkv: PackedStringArray = str(gk).split("_")
			if Items.count(gm, gs, int(gkv[0]), int(gkv[1])) > 0:
				gear.append(Items.icon(gs, int(gkv[0]), int(gkv[1])))
	# boss_mult 추가 (보스 피해 펫 표시)
	var fin := gm.finale_sec()
	var ttl := Achievements.title(gm)
	var hunting: bool = gm.farming and not gm.boss_auto and battle_view._fail_t <= 0.0 and battle_view._fails_seen == gm.boss_fails   # [보스 도전]을 기다리며 앞 스테이지를 되풀이하는 동안은 몬스터
	var bossing: bool = gm.is_boss() and not hunting and (r < CheatModel.DASH_RATIO or fin > 0.0)   # 질주 중에는 스치는 보스를 세우지 않음
	battle_view.update_state({"title": Achievements.TITLES[ttl][0] if ttl != "" else "", "title_col": Codex.rarities[Achievements.TITLES[ttl][2]]["color"] if ttl != "" else Color.WHITE, "nick": gm.nick, "allies": allies, "team": team, "gear": gear, "g": gm.g, "boss": bossing, "boss_mult": Codex.boss_mult(gm), "blocked": gm.blocked, "boss_dmg": fin / 35.0 if fin > 0.0 else gm.boss_dmg if gm.boss_g == gm.g else 0.0, "boss_t": fin if fin > 0.0 else gm.boss_t if gm.boss_g == gm.g else 0.0, "boss_lim": gm.boss_limit(), "boss_fails": gm.boss_fails, "boss_left": gm.boss_last[1], "boss_ago": gm.boss_last[1] if gm.boss_last[0] == gm.g else 0.0, "next_kind": str(WorldData.zone_info(next_boss).get("kind", "")), "boss_gem": gm.boss_prize() if gm.is_boss() else gm.boss_gem, "ratio": gm.ratio(), "dash": r >= CheatModel.DASH_RATIO and not battle_view.in_contest(), "quiet": r >= CheatModel.DASH_RATIO or gm.g <= gm.record_start, "world": Formulas.world_of(mini(gm.g, Formulas.TOTAL)),
			"buff": "▶▶ " + _climb_x() if gm.loops > 0 and gm.g <= gm.record_start else "",   # 지난 기록까지 빨리 달리는 동안
			"tier": gm.tier, "goblin": gm.event.get("id", "") == "goblin", "next": _next_goal(gm),
			"top_world": Formulas.world_of(maxi(gm.max_g, 1)),
			"stage": Formulas.label(gm.g), "owned": gm.owned, "wall": _at_wall(), "boss_name": WorldData.boss_name(next_boss).trim_prefix(WorldData.world_name(Formulas.world_of(next_boss)) + " "), "world_name": WorldData.world_name(Formulas.world_of(gm.g)), "gap": gap, "progress": float(gm.g % gap) / gap, "castle": clampf(float(gm.max_g) / Formulas.TOTAL, 0.0, 1.0),   # 마왕성까지의 전체 진행도, 보스 이름(경고·게이지)
			"cp_val": gm.cp() * gm.ad_buff(),
			"ts": time_scale,   # 시간 배율 표시용
			"ended": gm.ended and not gm.cutscene_seen,   # 엔딩 띠 표시용
			"boss_kind": str(WorldData.zone_info(gm.g).get("kind", "")) if gm.is_boss() else "",   # 구역/월드 보스 구분 연출용
			"cp": NumFmt.cp(gm.cp() * gm.ad_buff()), "dmg_avg": (gm.cp() * gm.ad_buff() if battle_view.in_contest() else gm.might(bossing)) * 0.1 * NumFmt.CP_SHOW, "stats": gm.stats})
	battle_view.covered = _modal_open()
	if _pending_reveal > 0 and not battle_view.covered and maxf(battle_view._banner_t, maxf(battle_view._win_t, battle_view._world_t)) <= 0.0:   # 격파 띠, 새 월드 카드, 던전 개방 띠가 지나간 뒤에
		_world_reveal(_pending_reveal)
		_pending_reveal = 0
	bar.max_value = gap
	bar.value = gm.g % gap
	var sp := Passes.season_points(gm)
	var done_lv := 0
	for rw in Passes.rows("시즌"):
		if sp >= rw["req"]:
			done_lv += 1
	var gl := 0
	for lv in range(1, 21):
		if Passes.growth_level_open(gm, lv):
			gl += 1
	hero_bar[2].text = "전투력 +%d%%" % roundi((Passes.HERO_MULT - 1.0) * 100.0)
	hero_bar[0].value = float(sp) / Passes.HERO_POINTS
	hero_bar[1].text = "%d / %d" % [mini(sp, Passes.HERO_POINTS), Passes.HERO_POINTS]
	_hl(hero_btn, Passes.hero_ready(gm))
	if _due(4):
		hero_row.visible = gm.hero_season != gm.season_idx and not (Passes.ready(gm, "시즌") or Passes.hero_ready(gm))
	hero_btn.visible = false
	if pass_ui["시즌"]["tab"].is_visible_in_tree():
		for pk in ["시즌", "성장"]:
			if _due(2 if pk == "시즌" else 3):
				_refresh_pass(pk)
		if growth_ban.get_meta("tier", -1) != gm.tier:
			growth_ban.set_meta("tier", gm.tier)
			growth_ban.queue_redraw()
	hero_btn.disabled = not Passes.hero_ready(gm)
	pass_label.text = "시즌 %d %s  %d일 남음 · %d / 2700점" % [gm.season_idx + 1, Passes.theme(gm.season_idx), Passes.SEASON_DAYS - (gm.day - 1) % Passes.SEASON_DAYS, sp]
	var psp: PackedStringArray = pass_label.text.split("  ", false, 1)   # G-22 — "시즌 n [테마] (종료까지 n일)"만 큰 글로
	pass_head.text = psp[0]
	var pst := Passes.season_step(gm)
	pass_label.text = "%d단계   미션 %d / %d점" % pst if pst[0] < 30 else "30단계"
	if pass_pic.get_meta("sig", "") != str([gm.season_idx, gm.day, gm.owned, pst]):   # 바뀔 때만 다시 그림
		pass_pic.set_meta("sig", str([gm.season_idx, gm.day, gm.owned, pst]))
		pass_pic.queue_redraw()
	pass_bar.max_value = pst[2]
	pass_bar.value = pst[1]
	var srows: Array = Passes.rows("시즌")   # 다음 단계 보상 미리보기 (장르 패스는 보상 칸을 보여 줌)
	if done_lv < srows.size():
		var nr: Dictionary = srows[done_lv]
		# "라이벌 [봇]까지 x없음 (1위)" 처럼 뜻이 깨지던 줄 정리
	if ach_box.is_visible_in_tree() or ach_sig == "":
		_refresh_ach(gm)
	var a_in := gm.attend_count % 7 if Daily.attend_ready(gm) else (gm.attend_count - 1) % 7 + 1   # 이번 7일 중 받은 칸 수
	day_pic.visible = page_big
	var dsig := str([gm.day, gm.attend_count, Companions.party(gm), gm.pool_world(), gm.owned])
	if day_pic.get_meta("sig", "") != dsig:   # 바뀔 때만 다시 그림
		day_pic.set_meta("sig", dsig)
		day_pic.queue_redraw()
	for i in range(attend_tiles.size() if not _ticking or attend_tiles[0].is_visible_in_tree() else 0):
		var ait := Daily.attend_item(gm, i)
		_reward_state(attend_tiles[i], ait[1], "내일" if i == a_in and not Daily.attend_ready(gm) else "%d일" % (i + 1), i < a_in, i == a_in and Daily.attend_ready(gm), -1.0, ait[0])
	_reward_row(attend_tiles)
	for i in range(attend_tiles.size()):   # 영웅이 오는 날은 그 영웅 얼굴
		var ahd := Daily.attend_hero(gm, gm.attend_count - a_in + i + 1) if i >= a_in else ""
		if ahd != "":
			attend_tiles[i].icon = UiTheme.icon(Companions.face(gm, ahd), 46)
			attend_tiles[i].set_meta("amt", -1.0)
			(attend_tiles[i].get_node("amt") as Label).text = ""
		_rar_mark(attend_tiles[i], int(Companions.info(ahd)["rarity"]) if ahd != "" else -1)
	var any_r: bool = _badge.has("미션") or not gm.inbox.is_empty() or Daily.gift_wait(gm) == 0.0   # [모두 받기]가 우편과 접속 선물도 받음
	claim_all_btn.disabled = not any_r
	_hl(claim_all_btn, any_r)
	claim_all_btn.visible = any_r
	if _due(6, 10):   # 첫날은 하나씩 해 보게 숨김
		var sub := Packages.subbed(gm, "monthly")
		chore_btn.visible = gm.day >= 2 and Badges.chores_left(gm) and (sub or Packages.can_buy(gm, "monthly"))
		if not chore_btn.has_meta("sub") or chore_btn.get_meta("sub") != sub:
			chore_btn.set_meta("sub", sub)
			chore_btn.queue_redraw()
		_hl(chore_btn, sub)
	(chore_btn.get_parent() as Control).visible = any_r or chore_btn.visible
	day_pic.custom_minimum_size.y = 114 if any_r or chore_btn.visible else 170
	if _due(4):
		claim_ev_btn.visible = Badges.mission_tabs(gm).has("이벤트")
	_hl(claim_ev_btn, claim_ev_btn.visible)
	var dl: Array = ["일일 미션  %d / 100" % Daily.points(gm)]
	for i in range(Daily.SLOTS.size()):
		var si := Daily.slot_info(gm, i)
		_mission_set(mission_rows[i], si, Daily.count(gm, si[1]), Daily.slot_done(gm, i))
	var left_day := PlayerGame.day_left()   # 자정까지 / 일일 초기화까지 남은 시간 (저장 기준과 같은 UTC 날짜 경계)
	dl[0] += "    %s 뒤 초기화" % PlayerGame.fmt_time(maxf(left_day, 60.0))
	daily_label.text = "\n".join(dl)
	var wl: Array = ["주간 미션  %d / 120    %d일 남음" % [Daily.wpoints(gm), Daily.week_days_left(gm)]]
	for i in range(Daily.WSLOTS.size()):
		var wi := Daily.wslot_info(gm, i)
		_mission_set(wmission_rows[i], wi, Daily.wcount(gm, wi[1]), Daily.wslot_done(gm, i))
	weekly_label.text = "\n".join(wl)
	for i in range(Daily.WCHEST_POINTS.size() if not _ticking or wchest_buttons[0].is_visible_in_tree() else 0):
		# 좁은 버튼에서 "(다이\n아 500)"처럼 끊기지 않게 두 줄로
		_reward_state(wchest_buttons[i], Daily.WCHEST_GEMS[i], "%d점" % Daily.WCHEST_POINTS[i], gm.weekly_chests.has(i), not gm.weekly_chests.has(i) and Daily.wpoints(gm) >= Daily.WCHEST_POINTS[i])
	_reward_row(wchest_buttons)
	var evs := [roulette_btn, dice_btn, bingo_btn]
	var ek := Daily.week_event(gm)
	for i in range(3):
		_hl(evs[i], [Daily.roulette_left(gm), Daily.dice_left(gm), Daily.bingo_left(gm)][i] > 0)
		_tile_state(evs[i], "", false, -1.0)
		evs[i].visible = i != (ek + 2) % 3
		evs[i].disabled = i != ek
		evs[i].size_flags_stretch_ratio = 2.0 if i == ek else 1.0
	if evs[ek].get_index() != 0:
		evs[ek].get_parent().move_child(evs[ek], 0)
	_refresh_rift(gm)
	_refresh_events(gm)
	for i in range(WorldOpen.GEMS.size() if not _ticking or wopen_box.is_visible_in_tree() else 0):
		var wp: Array = WorldOpen.prog(gm, i)
		var got: bool = gm.wopen_claimed.has(i)
		wopen_buttons[i].get_parent().get_parent().get_parent().visible = not got   # 일일 미션처럼 받은 줄은 숨김
		wopen_bars[i][0].value = float(wp[0]) / wp[1]
		(wopen_bars[i][0].get_parent().get_child(0) as Label).text = WorldOpen.title(gm, i)   # 첫 월드는 목표가 다름
		if i < 6:   # 이벤트마다 목표가 다름
			(wopen_buttons[i].get_parent().get_child(0) as TextureRect).texture = UiTheme.icon("res://assets/%s.png" % MISSION_ICON[WorldOpen.key(gm, i)], 44)
		var wlk := WorldOpen.locked(gm, i)
		wopen_bars[i][1].text = "%d일차" % (gm.wopen_day + i) if wlk else "%d / %d" % wp
		if wlk:
			wopen_bars[i][0].value = 0.0
		wopen_buttons[i].get_parent().modulate.a = 0.55 if wlk else 1.0
		(wopen_buttons[i].get_node("amt") as Label).text = NumFmt.korean(WorldOpen.gem(gm, i)) if i > 0 else "1"
		(wopen_buttons[i].get_node("ok") as TextureRect).visible = got
		wopen_buttons[i].disabled = got or not WorldOpen.done(gm, i)
		(wopen_buttons[i].get_meta("go") as Button).visible = not got and not wlk and not WorldOpen.done(gm, i)
		_hl(wopen_buttons[i], not wopen_buttons[i].disabled)
		_wait_look(wopen_buttons[i], not got and wopen_buttons[i].disabled)
	var word := range(wopen_buttons.size())
	word.sort_custom(func(x, y):
		var rx := 2 if gm.wopen_claimed.has(x) else 0 if WorldOpen.done(gm, x) else 1
		var ry := 2 if gm.wopen_claimed.has(y) else 0 if WorldOpen.done(gm, y) else 1
		return rx * 10 + x < ry * 10 + y)
	for k in range(word.size()):
		var wrow_: Node = wopen_buttons[word[k]].get_parent().get_parent().get_parent()
		if wrow_.get_index() != k:
			wopen_box.move_child(wrow_, k)
	ticket_btn.text = "사용 %d" % gm.grade_tickets() if gm.grade_tickets() > 0 else "사용"
	mile_bar[0].value = (gm.mileage % 1000) / 1000.0
	mile_bar[1].text = "%d / 1000" % (gm.mileage % 1000)
	_hl(ticket_btn, gm.grade_tickets() > 0)
	ticket_btn.disabled = gm.grade_tickets() <= 0
	var gk := Ads.gem_key(gm)   # 광고 4칸
	for k in ["gold", "atk", "gem", "summon"]:
		var an := Ads.gem_left(gm) if k == "gem" else Ads.left(gm, k)
		var am: int = Ads.SURFACES["gem_box" if k == "gem" else k][1]
		ad_buttons[k].text = "%s\n%s" % [AD_LOOK[gk if k == "gem" and gk != "" else ("gem_box" if k == "gem" else k)][0], "적용 중" if Ads.full(gm, k) else "%d/%d" % [maxi(an, 0), am]]
		if Ads.skip(gm) and k in ["gem", "summon"]:   # 남은 횟수를 한 번에 받음
			ad_buttons[k].text = "다이아 %d" % (int(Ads.GEMS) * an) if k == "gem" else "%d회 소환" % (Ads.PULLS * an)
		ad_buttons[k].disabled = Ads.full(gm, k)
		ad_buttons[k].visible = an > 0
	var dry: bool = not PlayerGame.SYS.any(func(s): return gm.pull_n(s, 1) > 0 or Ads.free_pull_ready(gm, s))
	for k in ["summon", "gem"]:
		_hl(ad_buttons[k], (dry or Ads.skip(gm)) and ad_buttons[k].visible)
		dry = dry and not ad_buttons[k].visible
	ad_buttons["head"].visible = Ads.total_used(gm) < Ads.DAILY_TOTAL and ["gold", "atk", "gem", "summon"].any(func(k): return ad_buttons[k].visible)
	ad_buttons["head"].text = "무료 보상" if Ads.skip(gm) else "광고 보상"
	var gw := Daily.gift_wait(gm)   # 접속 선물 칩 갱신
	gift_btn.visible = gw == 0.0 or gw > 0.0 and not page_area.visible   # 메뉴를 열어도 받을 수 있으면 보임
	gift_btn.text = NumFmt.korean(Daily.gift_gems(gm)) if gw == 0.0 else "18시" if gw > 600.0 else "%d:%02d" % [int(gw / 60.0), int(gw) % 60]
	_chip_lit(gift_btn, gw == 0.0)
	_dot_on(gift_btn, gw == 0.0)
	for bk in buff_btns:   # 버프 칩 갱신
		var left_s: float = gm.ad_gold_left if bk == "gold" else gm.ad_atk_left
		var nm: String = "골드x2" if bk == "gold" else "공격x1.5"
		buff_btns[bk].text = (("%d분" % int(left_s / 60.0)) if left_s >= 600.0 else "%d:%02d" % [int(left_s / 60.0), int(left_s) % 60]) if left_s > 0.0 else nm.trim_prefix("골드").trim_prefix("공격").strip_edges()
		_chip_lit(buff_btns[bk], left_s > 0.0 or (bk == "atk" and Ads.skip(gm)))
		buff_btns[bk].visible = left_s > 0.0 or (Ads.left(gm, bk) > 0 and not Ads.full(gm, bk))   # 지금 켤 수 없거나 늘 켜져 있으면 숨김
	for s in tk_lbls:
		tk_lbls[s].text = "%s  %s" % [Lang.s(PlayerGame.TK_NAMES[s]), _cnt(gm.tk[s])]
	# 첫 소환 퀘스트에서는 손이 가리키는 10회 / 지금 할 수 있는 가장 큰 묶음을 금색으로
	var wish_new := func(s: int) -> bool: return pick_btns.has(s) and pick_btns[s].get_meta("hl", false)   # 찜부터 권하는 동안
	var wish_left := func(s: int) -> bool:   # 고르지 않은 찜. 첫 환생 전에는 소환부터
		return int(gm.shop_seen.get("wish_%d" % s, 0)) < gm.pool_top() and gm.loops > 0 and pick_btns.has(s) and range(Companions.WISH_MIN, Codex.rarities.size()).any(func(r): return Codex.rarity_open(gm, r) and Companions.wished(gm, r, s) == "")
	var free_first := func(s: int) -> bool: return Ads.free_pull_ready(gm, s) and (gm.quest_idx != 1 or gm.loops > 0) and not _ssr_ten(s)   # 첫 소환은 영웅이 확정인 10회부터
	for pb in pull_btns:
		if pb[1] >= 100:   # 다이아가 많으면 100회씩 되풀이하지 않게
			pb[1] = 1000 if gm.gems >= 2000 * PlayerGame.PULL_GEMS else 100
		var can: int = gm.pull_max(pb[2]) if pb[0].has_meta("all") else gm.pull_n(pb[2], pb[1])
		var ten := _ssr_ten(pb[2])
		var pn := 100 if not ten and gm.pull_n(pb[2], 100) >= 100 and (gm.quest_idx > 1 or gm.loops > 0) else 10
		pb[0].disabled = can < pb[1]
		if not pb[0].has_meta("all"):
			_pull_face(pb[0], pb[2], pb[1], "%d회\n" % pb[1])
		_poor(pb[0], pb[0].disabled and pb[0].text.contains("\n"))
		var most: bool = not ten and (gm.quest_idx > 1 or gm.loops > 0) and gm.pull_max(pb[2]) >= 20 and (gm.pull_n(pb[2], 100) < 100 or gm.tk[pb[2]] > 100)   # 100회가 안 되거나 소환권이 100장 넘게 있으면 [최대]로 한 번에
		if pb[0].has_meta("all"):
			pb[0].text = pb[0].get_meta("all") + NumFmt.count(can) + "회" if not pb[0].disabled else pb[0].get_meta("all").strip_edges()
		if pb[0].get_meta("all", "") == "최대\n" and gm.pull_n(pb[2], 10) < 10 and not Tutorial.quest_ready(gm) and Tutorial.quest_page(gm) == "소환":
			_hl(pb[0], not pb[0].disabled and not Ads.free_pull_ready(gm, pb[2]))
			continue
		_hl(pb[0], (pb[0].has_meta("all") if most else mini(pb[1], 100) == pn and not pb[0].has_meta("all")) and not pb[0].disabled and not free_first.call(pb[2]) and (ten or not wish_new.call(pb[2])))
	for s in ad_free_buttons:
		var fr0: bool = Ads.free_pull_ready(gm, s)   # 무료를 다 쓰면 같은 자리가 다이아 1회
		ad_free_buttons[s].text = "무료\n%d회" % PlayerGame.SYS.filter(func(k): return Ads.free_pull_ready(gm, k)).size()
		ad_free_buttons[s].icon = null
		if not fr0:
			_pull_face(ad_free_buttons[s], s, 1, "1회\n")
		_hl(ad_free_buttons[s], free_first.call(s))
		ad_free_buttons[s].disabled = not fr0 and gm.pull_n(s, 1) < 1
		_poor(ad_free_buttons[s], ad_free_buttons[s].disabled)
		summon_bars[s][6].visible = (fr0 or gm.sumlv_ready(s) or gm.tk[s] >= 10) and not tk_lbls[s].is_visible_in_tree()   # 보고 있는 탭에는 점을 달지 않음
		if pick_btns.has(s):
			_hl(pick_btns[s], not fr0 and wish_left.call(s))   # 창을 한 번 열어 봤으면 점만 남기고 소환을 권함
			_dot_on(pick_btns[s], wish_left.call(s))
	if sx_pic.is_visible_in_tree() or not _ticking:
		_refresh_sx(gm)
	race_label.text = "처치 레이스   %s   %d일 남음" % [NumFmt.korean(Daily.race_n(gm, "kill")), Daily.week_days_left(gm)]
	srace_label.text = "소환 레이스   %s" % NumFmt.korean(Daily.wcount(gm, "pulls"))
	for i in range(race_buttons.size() if not _ticking or race_buttons[0].is_visible_in_tree() else 0):
		var rr := Daily.race_row(gm, i)   # 처치 칸과 소환 칸을 같이
		_reward_state(race_buttons[i], rr[2], NumFmt.korean(rr[1]) + ("킬" if rr[0] == "kill" else "회"), gm.race_claimed.has(i), Daily.race_can(gm, i), float(Daily.race_n(gm, rr[0])) / rr[1])
	_reward_row(race_buttons.slice(0, Daily.RACE_KILLS.size()))
	_reward_row(race_buttons.slice(Daily.RACE_KILLS.size()))
	for i in range(Daily.CHEST_POINTS.size() if not _ticking or chest_buttons[0].is_visible_in_tree() else 0):
		# 좁은 버튼에서 "(다이\n아 500)"처럼 끊기지 않게 두 줄로
		_reward_state(chest_buttons[i], Daily.CHEST_GEMS[i], "%d점" % Daily.CHEST_POINTS[i], gm.daily_chests.has(i), not gm.daily_chests.has(i) and Daily.points(gm) >= Daily.CHEST_POINTS[i])
	_reward_row(chest_buttons)
	pt_bars[0].value = Daily.points(gm)
	pt_bars[1].value = Daily.wpoints(gm)
	if _cur() == ct["exp"]["root"].get_parent().get_parent():   # 도전 탭은 보고 있을 때만 갱신
		if _due(3, 20):   # 가장 무거운 둘은 2초에 한 번
			_refresh_contents()
	finale_box.visible = gm.g == Formulas.TOTAL and gm.finale_phase >= 1 and gm.finale_phase <= 4 and gm.ratio() >= 1.0
	finale_label.text = gm.finale_text()
	finale_bar.value = gm.finale_left / PlayerGame.FINALE_LEFT
	if gm.demon_paid > _finale_hit and finale_box.visible:
		battle_view.flash("맞았다!")
	_finale_hit = gm.demon_paid
	finale_btn.visible = gm.finale_phase <= 3
	finale_bar.visible = finale_btn.visible
	mail_box.visible = false
	mail_label.text = gm.mail_text() + "  "
	btn_block.visible = gm.mails_seen >= 3
	cut_box.visible = false
	if gm.ended and not gm.cutscene_seen and ending_layer == null:
		_ending_on()
	cut_label.text = "\n".join(gm.cutscene_lines())
	var sig := "%s|%s|%s" % [gm.event.get("id", ""), gm.event_prompt(), str(gm.event_options())]
	if sig != _event_sig:   # 내용이 바뀔 때만 버튼을 다시 만든다 (클릭이 씹히지 않게)
		_event_sig = sig
		for c in event_box.get_children():
			c.queue_free()
		if not gm.event.is_empty():
			var eid: String = gm.event["id"]   # 글뿐이던 이벤트 줄에 누가 왔는지 그림
			_pic(event_box, {"goblin": UiTheme.sprite("mon_goblin_1"), "intruder": UiTheme.sprite("boss_%d" % Formulas.world_of(gm.g)), "merchant": UiTheme.sprite("npc_shop")}.get(eid, UiTheme.icon("res://assets/icons/%s.png" % ("tab_상점" if eid == "fairy" else "tab_던전"), 48)), 48)
			var pl := Label.new()
			event_box.set_meta("lab", pl)
			pl.text = gm.event_prompt()
			pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 길어도 화면 폭 안
			pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_tint(pl, "font_color", UiTheme.GOLD)
			var evc := VBoxContainer.new()   # 퀘스트 줄처럼 글 아래에 남은 시간 막대
			evc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			evc.alignment = BoxContainer.ALIGNMENT_CENTER
			evc.add_theme_constant_override("separation", 2)
			event_box.add_child(evc)
			evc.add_child(pl)
			var evp := _pbar()
			evp.show_percentage = false
			evp.custom_minimum_size.y = 20
			evp.add_theme_stylebox_override("fill", UiTheme.bar_fill(Color("d2662e"), 6))
			evc.add_child(evp)
			event_box.set_meta("bar", evp)
			event_box.set_meta("sec", _bar_text(evp))
			var opts := gm.event_options()
			for i in range(opts.size()):
				var evb := _btn(event_box, opts[i], func(): _event_press(i))   # 받을 것의 그림, 금색
				evb.custom_minimum_size.x = 84
				_hl(evb, true)
				if eid in ["goblin", "intruder", "merchant"]:
					evb.icon = UiTheme.icon("res://assets/icons/%s.png" % ("cur_gold" if i == 1 else "cur_gem"), 24)
					_mid_icon(evb)   # "[그림] 받기100" → 다른 단추처럼 "받기 [그림] 100"
	if page_area.visible:
		event_card.custom_minimum_size.y = maxf(event_card.custom_minimum_size.y, quest_card.size.y)   # 같은 높이로 바꿔 끼움
	event_card.visible = not gm.event.is_empty() and (page_area.visible or not battle_view.in_contest())
	quest_card.visible = not (event_card.visible if page_area.visible else battle_view.in_contest())   # 전투가 화면 전체면 자리가 따로 있음
	if not gm.event.is_empty() and event_box.has_meta("lab"):
		event_box.get_meta("lab").text = gm.event_prompt()
		event_box.get_meta("sec").text = "%d초" % int(gm.event["left"])
		event_box.get_meta("bar").value = float(gm.event["left"]) / (float(PlayerGame.EVENT_TIME[gm.event["id"]])) * 100.0
	for k in range(2):
		var bl: float = [gm.buff_cp_left, gm.buff_dash_left][k]
		_ev_chips[k].visible = bl > 0.0 and not page_area.visible
		_ev_chips[k].text = "%d초" % ceili(bl)
	buff_label.text = "%s%s" % ["  전투 각성 %d초" % int(gm.buff_cp_left) if gm.buff_cp_left > 0.0 else "", "  질풍 %d초" % int(gm.buff_dash_left) if gm.buff_dash_left > 0.0 else ""]
	report_label.text = "\n".join(gm.report_lines())
	if report_grid.is_visible_in_tree():   # G-24 — 보일 때만 표 갱신 (줄 수가 같으면 글만 바꿈)
		report_label.visible = false
		report_head.text = "%d일차%s" % [gm.day, "   마왕 처치" if gm.ended else ""]
		var tiles := [["codex/r24", "플레이", PlayerGame.fmt_time(gm.play_sec)], ["icons/tab_소환", "소환", "%s회" % NumFmt.korean(gm.total_pulls)], ["icons/tab_특성", "환생", "%d회" % gm.loops],
			["icons/cur_stone", "승급", "%d단" % gm.tier], ["icons/tab_업적", "업적", "%d개" % Achievements.got(gm)], 
			["icons/ct_raid", "레이드", "%d회" % gm.raid_total], ["icons/ct_tower", "무한의 탑", "%d층" % gm.tower_floor], ["icons/tab_콘텐츠", "원정", "%d회" % gm.exp_total],
			["icons/tab_이벤트", "돌발 이벤트", "%d회" % gm.ev_done], ["icons/tab_패스", "VIP", str(gm.vip_level())], ["icons/tab_상점", "패키지 정가", "₩" + NumFmt.korean(gm.spent_total)]]
		if report_grid.get_meta("sig", "") != str(tiles):
			report_grid.set_meta("sig", str(tiles))
			report_pic.queue_redraw()
			for c in report_grid.get_children():
				c.queue_free()
			for t in tiles:
				var th := HBoxContainer.new()
				th.add_theme_constant_override("separation", 8)
				var tc := _card(report_grid)
				tc.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
				tc.add_child(th)
				var ti := TextureRect.new()
				ti.texture = UiTheme.icon("res://assets/%s.png" % t[0], 38)
				ti.custom_minimum_size = Vector2(44, 44)
				ti.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
				th.add_child(ti)
				var tv := VBoxContainer.new()
				tv.add_theme_constant_override("separation", 0)
				th.add_child(tv)
				for q in range(2):
					var tl := Label.new()
					tl.text = t[1 + q]
					tl.add_theme_font_size_override("font_size", 14 if q == 0 else 18)
					_tint(tl, "font_color", UiTheme.TEXT_DIM if q == 0 else UiTheme.TEXT)
					tv.add_child(tl)
	if gm.ended and not gm.cutscene_seen:
		hint.text = "마왕 처치!"
	elif _at_wall():
		hint.text = "보스에 막혔습니다. 소환·강화·승급으로 전투력을 올리거나, 기록을 넘겼다면 환생하세요."
		hint.text = "전투력 x%s 필요" % NumFmt.korean(maxf(ceilf(10.0 / gm.ratio()) / 10.0, 1.1))   # 스킬과 보스 피해까지 넣은 값
		if gm.ratio() >= 1.0:   # 스킬 버프까지 넣은 값
			hint.text = "보스 도전 중"
		var todo: Array = []
		if gm.gold >= gm.stat_cost(0):
			todo.append("[성장] 능력치 강화")
		if gm.gems >= PlayerGame.PULL_GEMS * 10:
			todo.append("[소환] 10회")
		if Daily.qh_cost(gm) == 0.0:
			todo.append("[빠른 사냥] 무료")
		if not gm.inbox.is_empty():
			todo.append("[우편] 받기")
		var bp := Items.boss_pet(gm)   # 보스 피해 펫 추천
		if bp != "":
			pass
	elif r >= CheatModel.DASH_RATIO:
		hint.text = ""
	else:
		hint.text = ""
	if gm.season_msg != "" and not _modal_open():   # 새 시즌·균열 토벌. 접속 보상 창을 닫은 뒤에
		battle_view.toast(gm.season_msg)
		gm.season_msg = ""
	if gm.last_ach.size() > 0 and gm.last_ach != _last_ach_seen:   # 업적 달성 알림 띠
		for an in gm.last_ach.slice(0, 1):
			var aid: String = Achievements.list(gm).filter(func(q): return q[1] == an)[0][0]   # 칭호를 얻으면 칭호도
			battle_view.toast("%s   다이아 %d%s" % [an, Achievements.reward(aid), "   칭호 " + Achievements.TITLES[aid][0] if Achievements.TITLES.has(aid) else ""] + (Lang.s("   외 %d개") % (gm.last_ach.size() - 1) if gm.last_ach.size() > 1 else ""))
		_sfx("enhance")
	_last_ach_seen = gm.last_ach
	var mr: bool = _badge.has("미션")
	if gm.rebirth_news > 0:
		battle_view.rebirth("증표 +%d" % gm.rebirth_news, "영구 전투력 " + _rebirth_x(gm.rebirth_news))
		_sfx("rebirth")
		gm.rebirth_news = 0
	var climb := gm.loops > 0 and gm.g <= gm.record_start
	if _climbing and not climb:   # 환생해 다시 달리다 지난 기록을 넘는 순간
		battle_view.banner("신기록!")
		_sfx("promote")
	_climbing = climb
	var calm := not _modal_open() and Time.get_ticks_msec() - _modal_ms > 600   # 켤 때 줄지어 뜨는 창 사이의 틈에 알림이 나와 다음 창 뒤에 깔리지 않게
	if calm and Badges.bond_ready(gm):   # 다 모인 인연은 저절로 켜짐
		var b0: float = Companions.bond_mult(gm)
		var on_i := Companions.bond_all(gm)
		battle_view.toast("인연 %s   전투력 +%s%%" % [Companions.BONDS[on_i[-1]][0], _short_pct((Companions.bond_mult(gm) / b0 - 1.0) * 100.0)])
		_sfx("enhance")
	if gm.promo_news > 0 and calm:
		battle_view.toast("승급 %d단" % gm.tier + ("   증표 한도 +%d" % Formulas.MARK_CAP_PER_TIER if gm.marks >= Formulas.mark_cap(gm.tier - 1) else ""))   # 한도에 막혀 있었으면 환생이 다시 열림
		_promo_band(gm.promo_news)
		gm.promo_news = 0
	if gm.batch_news > 0:
		battle_view.toast("새 영웅 %d명" % gm.batch_heroes if gm.batch_heroes > 0 else "자동 소환 %s회" % NumFmt.korean(gm.batch_news))
		gm.batch_news = 0
		gm.batch_heroes = 0
	if gm.exp_news > 0.0 and calm:
		var xb: float = gm.exp_mats[0] + gm.exp_mats[1] + gm.exp_mats[2] + gm.exp_mats[3]
		battle_view.toast(Lang.s("원정 완료   다이아 +%s") % NumFmt.korean(roundf(gm.exp_news)) + (Lang.s("   훈련서 +%s") % NumFmt.korean(roundf(xb)) if xb > 0.0 else "") + (Lang.s("   룬 +%s") % NumFmt.korean(roundf(gm.exp_mats[5])) if gm.exp_mats[5] > 0.0 else ""))
		gm.exp_cards()
	if gm.idle_news > 0.0 and calm:
		battle_view.toast("방치 보상   다이아 +%s" % NumFmt.korean(gm.idle_news))
		gm.idle_news = 0.0
	if mr and not _mission_ready and _ready_done:
		battle_view.toast("미션 완료")
	_mission_ready = mr
	grow_btn.visible = _at_wall()   # 막혔을 때만
	_hl(grow_btn, not page_area.visible)   # 메뉴를 보는 동안에는 메뉴의 금색만
	var bb: Control = boss_btn.get_parent()
	bb.visible = _at_wall() and battle_view._fail_t <= 0.0 and not battle_view.in_contest() and battle_view._world_t <= 0.0
	bb.offset_top = 62.0 if battle_view.low() else 182.0 if battle_view._wide() else 98.0   # 메뉴를 연 낮은 화면에서는 용사 머리 위를 비우게 보스 막대 바로 아래로
	var cpw := chips.get_children().reduce(func(a: float, c: Control): return a + (c.get_combined_minimum_size().x + 6.0 if c.visible else 0.0), 0.0) as float
	chips.columns = 5 if battle_view._wide() else 3 if battle_view.low() and (chips.position.x + cpw <= (battle_view.size.x - bb.get_combined_minimum_size().x) / 2.0 or not bb.visible) else 1   # 낮은 화면에서는 뒷줄 영웅을 가리지 않게 한 줄로, [강해지기] 줄과 부딪힐 때만 세로로
	chips.visible = maxf(battle_view._fail_t, maxf(battle_view._win_t, battle_view._world_t)) <= 0.0   # 큰 띠와 겹치지 않게
	battle_view.chip_r = maxf(166.0, chips.position.x + chips.get_combined_minimum_size().x + 8.0)
	for sb: Button in comp_sk_btns:
		sb.custom_minimum_size = Vector2(56, 56) if battle_view.low() else Vector2(84, 84)
	bb.offset_bottom = bb.offset_top
	boss_btn.disabled = gm.boss_auto or not gm.farming   # 자동 도전이면 저절로 다시 도전
	boss_btn.visible = not gm.boss_auto
	_hl(boss_btn, _boss_easy())
	boss_auto_btn.set_pressed_no_signal(gm.boss_auto)
	if gm.blocked:
		grow_btn.modulate = Color.WHITE * (1.05 + 0.07 * sin(Time.get_ticks_msec() / 200.0))
	skill_auto_btn.set_pressed_no_signal(gm.skill_auto)
	auto_round.queue_redraw()
	if _ready_done:   # 새 콘텐츠가 열리는 순간 (켜거나 불러온 직후는 빼고). 던전은 자기 알림이 따로 있음
		var opened: Array = Tutorial.UNLOCKS.filter(func(u): return gm.best >= u[0])
		if _open_n >= 0 and opened.size() > _open_n and opened[-1][2] != "던전":
			battle_view.banner("%s 개방" % opened[-1][1])
			_sfx("enhance")
		_open_n = opened.size()
	if eq_slots[0].is_visible_in_tree():
		for k in range(EQ_SLOTS.size()):
			var eqid := _eq_id(0, k)   # 장착 효과를 칸에
			_eq_tile(eq_slots[k], eqid, EQ_SLOTS[k][0] if eqid == "" else "%s\n+%s%%" % [EQ_SLOTS[k][0], String.num(Codex.equip_value(gm, eqid) * 100.0, 1 if Codex.equip_value(gm, eqid) < 0.0995 else 0).trim_suffix(".0")])
			if eq_slots[k].get_meta("eq", "") != "" and eq_slots[k].get_meta("eq") != eqid:   # 지난번에 본 뒤로 더 좋은 장비로 바뀐 칸
				_boost(eq_slots[k], "▲")
			eq_slots[k].set_meta("eq", eqid)
			if _eq_id(0, k) == "":   # 빈 칸은 무엇을 끼우는 자리인지 실루엣으로
				_ghost(eq_slots[k], Codex.icon(Codex.items.filter(func(x): return int(x["system"]) == 0 and EQ_SLOTS[k][1].has(x["shape"]))[0]["id"]), 74)
	var cpid: Array = Companions.party(gm)   # 편성 영웅 스킬 버튼 갱신
	for ci in range(comp_sk_btns.size()):
		var cb: Button = comp_sk_btns[ci]
		cb.visible = ci < cpid.size() and not _hero_fight()   # 레이드와 영웅의 탑은 다른 팀이 싸움
		if not cb.visible:
			continue
		var cid: String = cpid[ci]
		var cinf := Companions.info(cid)
		var fpx := 54 if battle_view.low() else 76
		if cb.get_meta("cid", "") != cid + str(fpx):
			cb.set_meta("cid", cid + str(fpx))
			cb.icon = UiTheme.icon(Companions.face(gm, cid), fpx)
			_skill_slot_col(cb, Codex.rarities[int(cinf["rarity"])]["color"])
		var cleft := Companions.active_left(gm, cid)
		var ccd: float = float(gm.comp_cd.get(cid, 0.0))
		_skill_slot_set(cb, cleft, ccd, Companions.skill_cd(gm, cid))
		_tint(cb, "font_disabled_color", Color("7dff9a") if cleft > 0.0 else Color("8f98c0"))
		_tint(cb, "font_color", Companions.color(cid).lightened(0.3))
		if _due(1): cb.tooltip_text = Companions.describe(gm, cid)
	var qq := Tutorial.quest(gm)   # 가이드 퀘스트 줄
	quest_label.text = ("퀘스트 %d   %s" if page_area.visible else "퀘스트 %d\n%s") % [gm.quest_idx + 1, qq[0]]
	if quest_pips.get_meta("i", -1) != gm.quest_idx:
		quest_pips.set_meta("i", gm.quest_idx)
		quest_pips.queue_redraw()
	(quest_gem.get_meta("n") as Label).text = str(int(Tutorial.quest_gems(gm)))
	if Tutorial.quest_def(gm)[0] == "stage" and qq[1] >= qq[2] - 50:
		qq = [qq[0], qq[1] - qq[2] + 50, 50]
	quest_num.text = "%s / %s" % [NumFmt.korean(qq[1]), NumFmt.korean(qq[2])]
	if Tutorial.quest_def(gm)[0] == "stage" and qq[2] > 50:
		quest_num.text = Formulas.label(int(qq[1]))
	quest_gem.visible = not Tutorial.quest_ready(gm)
	quest_prog.value = clampf(float(qq[1]) / maxf(float(qq[2]), 1.0), 0.0, 1.0) * 100.0
	quest_btn.text = "받기  %d" % int(Tutorial.quest_gems(gm)) if Tutorial.quest_ready(gm) else "이동"
	quest_btn.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 24) if Tutorial.quest_ready(gm) else null
	_mid_icon(quest_btn)
	quest_btn.visible = Tutorial.quest_ready(gm) or not page_area.visible or page_title.text == HOME_PAGE or page_title.text != Tutorial.quest_page(gm)   # 이미 그 화면이면 눌러도 그대로인 [바로 가기] 숨김
	quest_card.mouse_default_cursor_shape = CURSOR_POINTING_HAND if quest_btn.visible else CURSOR_ARROW
	var ul := Tutorial.unlock_ready(gm)   # 새로 열린 콘텐츠가 있으면 퀘스트보다 먼저
	if ul:
		quest_label.text = "%s 개방" % Tutorial.UNLOCKS[gm.unlock_got][1]
		quest_num.text = ""
		quest_prog.value = 100.0
		quest_gem.visible = false
		quest_btn.visible = true
		quest_btn.text = "받기  %d" % int(Tutorial.UNLOCK_GEMS)
		quest_btn.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 24)
		_mid_icon(quest_btn)
	quest_pips.visible = not ul and page_area.visible
	if not page_area.visible:   # 판에서는 보상을 단추 위에 따로
		quest_gem.visible = true
		if ul or Tutorial.quest_ready(gm):
			(quest_gem.get_meta("n") as Label).text = str(int(Tutorial.UNLOCK_GEMS if ul else Tutorial.quest_gems(gm)))
			quest_btn.text = "받기"
			quest_btn.icon = null
	quest_num.visible = page_area.visible or not (ul or Tutorial.quest_ready(gm))   # 판에서는 다 채웠으면 숫자 대신 글 자리
	if not page_area.visible:   # 긴 글이 줄을 바꾸기 전에 넓어진 판을 되돌림
		quest_card.size = Vector2(306, 108)
	_tint(quest_label, "font_color", UiTheme.GOLD if ul or Tutorial.quest_ready(gm) else UiTheme.TEXT)
	var tut := Tutorial.next_step(gm)   # 튜토리얼 안내 한 줄
	if tut != "":
		hint.text += ("\n" if hint.text != "" else "") + tut
	btn_prestige.disabled = not gm.can_prestige()
	btn_prestige.text = "환생  " + _rebirth_x() if gm.marks_preview() > 0 else "환생"
	btn_promote.disabled = not gm.can_promote()
	btn_promote.text = "승급 %d단" % gm.promote_target()
	# 장르 공통 — 늘 떠 있는 회색 버튼 대신, 할 수 있을 때만 금색으로 나타남 (조건 안내는 퀘스트·메시지 상자)
	var on_home := not page_area.visible or page_title.text == HOME_PAGE   # G-8 — 승급·환생은 성장 화면(또는 메인)에서만 (다른 메뉴마다 위에 떠 있던 줄)
	btn_promote.visible = not btn_promote.disabled and on_home
	promo_row.visible = false
	btn_prestige.visible = _rebirth_worth() and (_at_wall() and gm.marks_preview() >= 3 or _rebirth_due() or gm.loops > 0 or gm.best >= 3000) and on_home
	_hl(btn_promote, true)
	_hl(btn_prestige, gm.marks_preview() > 0 and _at_wall())
	for s in (PlayerGame.SYS if _due(3) else []):
		var best_k := -1
		for k in range(Formulas.GRADE_COUNT):
			if gm.holdings[s][k] > 0:
				best_k = k
		var txt := "아직 없음"   # 카드 제목에 시스템 이름이 있어 생략
		if best_k >= 0:
			var n: int = gm.holdings[s][best_k]
			txt = "%s  ★%d  (%s장)\n배율 x%s" % [PlayerGame.GRADE_NAMES[best_k], mini(4, PlayerGame._floor_log2(n)) + 1, NumFmt.count(n), NumFmt.korean(gm.system_mult(s) * gm.complete_mult(s))]
		if gm.pool_world() >= 2 and gm.holdings[s][gm.pool_top()] == 0:   # 월드 개방으로 새로 열린 최고 등급을 아직 못 뽑았으면 NEW (첫 소환 전까지)
			txt += "\nNEW [%s]" % PlayerGame.GRADE_NAMES[gm.pool_top()]
		if Codex.SYS.has(s):   # 장비·유물은 도감 등급(N~EX)으로
			var cbest := -1
			for cit in Codex.list(s):
				if Codex.copies(gm, cit["id"]) > 0:
					cbest = maxi(cbest, int(cit["rarity"]))
			txt = "아직 없음" if cbest < 0 else "최고 %s · %d/%d종\n배율 x%s" % [Codex.rarities[cbest]["name"], Codex.discovered(gm, s), Codex.list(s).size(), NumFmt.korean(gm.system_mult(s) * gm.complete_mult(s) * Codex.cp_mult(gm) if s == 0 else gm.system_mult(s) * gm.complete_mult(s))]
			var top_r := Codex.rarity_of_grade(gm.pool_top())
			if gm.pool_world() >= 2 and int(Codex.rarities[top_r]["min_grade"]) == gm.pool_top() and gm.holdings[s][gm.pool_top()] == 0:
				txt += "\nNEW [%s]" % Codex.rarities[top_r]["name"]
		if s == Companions.SYS:   # 영웅 — 최고 등급·보유 수
			var cb := -1
			for cc in Companions.all:
				if Companions.owned(gm, cc["id"]):
					cb = maxi(cb, int(cc["rarity"]))
			txt = "아직 없음" if cb < 0 else "최고 %s · 영웅 %d/%d명\n배율 x%s" % [Codex.rarities[cb]["name"], Companions.discovered(gm), Companions.all.size(), NumFmt.korean(gm.system_mult(s) * gm.complete_mult(s) * Companions.cp_mult(gm))]
		if Codex.SYS.has(s) or s == Companions.SYS:   # 내부 "배율 x113" 대신 장르 공통 천장(확정까지 남은 횟수)
			pass
			txt = txt.replace("\n" + txt.get_slice("\n", 1), "") if txt.contains("\n") else txt
			_refresh_summon_faces(s)
			if gm.wish_covered(s):   # 옛 저장에서 쓸모없는 등급을 골라 둔 때
				gm.wish[s] = 0
			wish_btns[s].get_parent().visible = gm.first_ten(s) or not gm.wish_covered(s)
			var w0: int = int(gm.wish[s])   # 고를 등급이 하나뿐이면 [등급 변경] 을 숨김
			gm.wish_cycle(s)
			wish_btns[s].visible = not gm.wish_covered(s) and int(gm.wish[s]) != w0
			gm.wish[s] = w0
			var wr := float(gm.wish_gauge[s]) / maxf(float(gm.wish_need(s)), 1.0)
			summon_bars[s][3].value = wr
			summon_bars[s][4].text = "%s / %s" % [NumFmt.korean(floorf(gm.wish_gauge[s])), NumFmt.korean(ceilf(gm.wish_need(s)))]
			var wrr: Dictionary = Codex.rarities[Codex.rarity_of_grade(gm.wish_grade(s))]
			summon_bars[s][5].text = "%s%s 확정" % [wrr["name"], "+".repeat(gm.wish_grade(s) - int(wrr["min_grade"]))]
			if gm.first_ten(s):
				summon_bars[s][3].value = 1.0
				summon_bars[s][4].text = "SR 1명 확정"
				summon_bars[s][5].text = "첫 10회"
		summon_rows[s].text = txt
		_tint(summon_rows[s], "font_color", UiTheme.GOLD if txt.contains("NEW [") else UiTheme.TEXT)
		var smx: bool = int(gm.sumlv[s]) >= gm.sumlv_cap()
		summon_bars[s][0].value = 1.0 if smx else float(gm.sum_exp[s]) / maxf(gm.sumlv_cost(s), 1.0)
		summon_bars[s][1].text = "최대" if smx else "%s / %s" % [NumFmt.korean(floorf(gm.sum_exp[s])), NumFmt.korean(ceilf(gm.sumlv_cost(s)))]
		summon_bars[s][2].text = "소환 Lv %d" % gm.sumlv[s]
		sumlv_ex[s].text = "추가 +%.1f%%" % (gm.sumlv_bonus(s) * 100.0)
		sumlv_ex[s].visible = gm.sumlv_bonus(s) > 0.0
		summon_bars[s][0].get_meta("next").visible = not smx
		sumlv_btns[s].disabled = not gm.sumlv_ready(s)
		_hl(sumlv_btns[s], gm.sumlv_ready(s))
		if int(gm.sumlv[s]) < gm.sumlv_cap():   # 다음 종류 선택권·랜덤권 단계
			var nl: int = (int(gm.sumlv[s]) / Items.TICKET_EVERY + 1) * Items.TICKET_EVERY
			var nr: HBoxContainer = summon_bars[s][0].get_meta("next")
			nr.get_child(0).text = "Lv %d" % nl
			nr.get_child(2).text = NumFmt.korean(Items.sumlv_gems(nl))
		wish_btns[s].text = "소원 %s (%d/%d)" % [PlayerGame.GRADE_NAMES[gm.wish_grade(s)], gm.wish_gauge[s], gm.wish_need(s)]   # 소원 목록 표시
		if Codex.SYS.has(s) or s == Companions.SYS:   # 도감 시스템은 N~EX 이름으로 (옛 15등급 "영웅·전설" 표기 정리)
			wish_btns[s].text = "등급 변경"
	var sbest := gm.best_stat()   # [일괄 강화]와 같은 기준, 살 수 있는 것만 추천
	grow_all_btn.visible = not gm.stat_auto   # 자동 강화 중에는 누를 일이 없어 숨기고 승급을 올려 보임
	if grow_grid.columns != (2 if gm.stat_auto else 1):   # 저절로 오르는 능력치는 작게, 누를 것이 있는 승급을 크게
		grow_grid.columns = 2 if gm.stat_auto else 1
		for i in range(4):
			stat_btns[i].visible = not gm.stat_auto
			(stat_lvs[i].get_parent().get_parent() as Control).custom_minimum_size.x = 0 if gm.stat_auto else 300
	rank_way.visible = gm.stat_auto and gm.tier < CheatModel.MAX_TIER
	rank_win.custom_minimum_size.y = 170 if gm.stat_auto else 62
	grow_dg_btn.custom_minimum_size.y = 76 if gm.stat_auto else 54
	rank_way.queue_redraw()
	growth_info.add_theme_font_size_override("font_size", 26 if gm.stat_auto else 18)
	for mb in stat_auto_chk.get_parent().get_children().slice(2):   # 배수도 직접 올릴 때만
		mb.visible = not gm.stat_auto
	grow_all_btn.disabled = sbest < 0
	grow_all_btn.text = "일괄 강화" if sbest >= 0 else "승급 필요" if gm.stat_wait_tier(0) and gm.stat_wait_tier(1) else "골드 부족"   # 왜 꺼졌는지 단추에 바로
	_charge(grow_all_btn, clampf(gm.gold / range(4).map(func(i): return gm.stat_cost(i)).min(), 0.0, 1.0))
	for i in range(4 if not _ticking or _tick_n % 2 == 0 and stat_rows[0].is_visible_in_tree() else 0):
		var snx: Array = gm.stats.duplicate()   # 다음 1레벨이 골드 능력치 배율(전투력)을 몇 % 올리는지
		snx[i] += 1 if grow_mult == 1 else maxi(1, int(_grow_n(gm, i)[1]))
		var sgain := (PlayerGame.gold_part(snx) / PlayerGame.gold_part(gm.stats) - 1.0) * 100.0
		# 치명 행이 0% 일 때 레벨당 효과(확률 +0.1%, 피해 +1%)와 짝 능력치를 안내
		var sn: int = snx[i] - gm.stats[i]
		stat_rows[i].text = "%s  Lv %d%s\n%s" % [PlayerGame.STAT_NAMES[i], gm.stats[i], "" if gm.level_cap(i) >= PlayerGame.STAT_UNLIMITED else " / %d" % gm.level_cap(i), ("%s" % [("전투력 +%s%%" % _short_pct(sgain) if sgain >= (0.1 if i >= 2 and mini(gm.stats[2], gm.stats[3]) < 100 else 0.005) else ("치명 확률 +%.1f%%" % (0.1 * sn) if i == 2 else "치명 피해 +%d%%" % sn))]) if gm.stats[i] < gm.level_cap(i) else "최대 레벨"]
		if i == 2 and gm.stats[2] > 0:   # 지금 확률과 다중 치명
			stat_rows[i].text = stat_rows[i].text.replace("\n", "  %s\n" % PlayerGame.crit_text(gm.stats[2]).replace("중 치명)", "중)"))
		elif i == 3 and gm.stats[3] > 0:
			stat_rows[i].text = stat_rows[i].text.replace("\n", "   +%s%%\n" % NumFmt.korean(float(gm.stats[3])))
		stat_tags[i].visible = i == sbest and not gm.stat_auto
		stat_gains[i].text = stat_rows[i].text.get_slice("\n", 1)
		var brk: int = (mini(gm.stats[0], gm.stats[1]) / 100 + 1) * 100
		if i < 2:
			var bon: bool = gm.stats[i] < brk and brk <= gm.level_cap(i)
			stat_brks[i][0].visible = bon
			stat_brks[i][1].value = maxi(0, gm.stats[i] - brk + 100)
			stat_brks[i][2].text = "%d / 100" % maxi(0, gm.stats[i] - brk + 100)
		var nl2: PackedStringArray = stat_rows[i].text.get_slice("\n", 0).split("  ", true, 1)
		stat_rows[i].text = nl2[0]
		stat_lvs[i].text = nl2[1]
		if gm.stat_auto:   # 반 폭 칸: 지금 값만
			stat_lvs[i].text = "Lv %d" % gm.stats[i]
			stat_gains[i].text = "승급 필요" if gm.stat_wait_tier(i) else nl2[1].get_slice("  ", 1).strip_edges() if i >= 2 and gm.stats[i] > 0 else "" if stat_brks[mini(i, 1)][0].visible else stat_gains[i].text
			stat_gains[i].visible = stat_gains[i].text != ""
		else:
			stat_gains[i].visible = true
		var smax: bool = gm.stats[i] >= gm.level_cap(i)   # 장르 공통: 비용은 버튼 안에, 골드가 모자라면 회색
		stat_btns[i].text = "최대" if smax else "강화\n%s" % _grow_cost_text(gm, i)
		stat_btns[i].icon = null if smax else UiTheme.icon("res://assets/icons/cur_gold.png", 26)
		stat_btns[i].disabled = smax or gm.gold < gm.stat_cost(i)
		if gm.stat_auto and not smax and stat_btns[i].disabled:   # 모으는 중: 막대가 차면 저절로 오름
			stat_btns[i].text = "자동"
		if gm.stat_wait_tier(i):
			stat_btns[i].text = "승급 필요"
			stat_btns[i].icon = null
		_poor(stat_btns[i], stat_btns[i].disabled and stat_btns[i].text.contains("\n"))
		_charge(stat_btns[i], 0.0 if smax or gm.stat_wait_tier(i) else clampf(gm.gold / gm.stat_cost(i), 0.0, 1.0))
	var spare := gm.stones_spare()
	growth_info.visible = spare > 0 or gm.tier < CheatModel.MAX_TIER and (gm.can_promote() or gm.tier > 0 or gm.stones > 0 or gm.best >= CheatModel.ZONE)
	grow_dg_btn.get_parent().get_parent().get_parent().visible = growth_info.visible
	_hl(grow_all_btn, stat_btns.any(func(b): return not b.disabled))
	growth_info.text = BattleView.rank_text(gm.tier) + ("" if gm.tier >= CheatModel.MAX_TIER or gm.can_promote() or gm.dungeon_available() or gm.ticket_runs >= PlayerGame.TICKETS_PER_DAY or gm.stones >= gm.stone_need() else "   내일 승급" if Tutorial.tier_tomorrow(gm) else "   내일 다시")   # 입장권만 답처럼 보이지 않게
	if gm.loops > 0 and gm.marks >= Formulas.mark_cap(gm.tier) and not growth_info.text.contains("내일"):   # 환생 단추가 사라진 까닭. 승급하면 한도가 늘어남
		growth_info.text += "   증표 %d/%d" % [gm.marks, Formulas.mark_cap(gm.tier)]
	var gst := (gm.tier + 1) * CheatModel.ZONE
	var gfar: bool = gm.best < gst   # 승급석이 있어도 기록이 모자라면 못 오름 → 모자란 쪽을 보여 줌
	stone_bar[0].value = clampf(1.0 - float(gst - gm.best) / CheatModel.ZONE, 0.0, 1.0) if gfar and gm.stones >= gm.stone_need() else clampf(float(gm.stones) / maxf(gm.stone_need(), 1.0), 0.0, 1.0)
	stone_bar[1].text = ("%s / %s" % [Formulas.label(gm.best), Formulas.label(gst)]) if gfar and gm.stones >= gm.stone_need() else "%s / %s" % [NumFmt.korean(gm.stones), NumFmt.korean(gm.stone_need())]
	var gdg: bool = gm.dungeon_available()
	var gtk: bool = not gdg and gm.ticket_runs < PlayerGame.TICKETS_PER_DAY
	grow_dg_btn.theme_type_variation = "PayButton" if gtk and not gdg else ""
	grow_dg_btn.text = "승급 던전" if gdg else "입장권\n₩" + _won(PlayerGame.STONE_TICKET_WON) if gtk else "내일 다시"
	grow_dg_btn.disabled = not gdg and not gtk
	if gfar and gm.stones >= gm.stone_need() and not gdg:
		grow_dg_btn.text = "승급 %d단" % (gm.tier + 1)
		grow_dg_btn.disabled = true
	if gm.can_promote():
		grow_dg_btn.text = "승급 %d단" % gm.promote_target()
		grow_dg_btn.disabled = false
	elif spare > 0:
		grow_dg_btn.text = "교환 +%s" % NumFmt.korean(spare)
		grow_dg_btn.disabled = false
		if gm.tier >= CheatModel.MAX_TIER:
			stone_bar[0].value = 1.0
			stone_bar[1].text = "최대"
	grow_dg_btn.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26) if spare > 0 and not gm.can_promote() else null
	_hl(grow_dg_btn, (gdg and gm.stones < gm.stone_need()) or gm.can_promote() or spare > 0)
	btn_promote.visible = btn_promote.visible and not growth_info.visible   # 카드에 있으면 머리의 버튼은 뺌
	if _ticking:
		_check_offers(gm)
	if _due(12, 20):   # 상점은 따로 떼어 번갈아
		_refresh_shop(gm)
	_refresh_rest(gm)


func _refresh_shop(gm: PlayerGame) -> void:   # _refresh 의 상점 부분
	for cat in pkg_heads:   # G-18 — 분류 탭: 고른 분류 제목만
		var has: bool = Packages.ids(cat).any(func(id): return Packages.shown(gm, id) and not _pkg_owned(gm, id))   # 다 가진 분류는 제목·탭도 숨김
		var secs: Array = SHOP_TABS[shop_tab]   # 두 분류가 한 탭에 있을 때만 제목
		var buy: bool = cat in ["일일", "추천"] or Packages.ids(cat).any(func(id): return Packages.can_buy(gm, id))
		pkg_heads[cat].visible = has and buy and cat in secs and secs.size() > 1 and shop_tab == "추천"
		for b in shop_tab_btns:
			if cat == SHOP_TABS[b.get_meta("k")][-1]:
				b.visible = has or cat == "한정" or SHOP_TABS[b.get_meta("k")].size() > 1 or shop_tab == b.get_meta("k")
				if not has and cat != "한정" and SHOP_TABS[shop_tab] == [cat]:
					_shop_go.call_deferred("추천")
	dshop_lbl.visible = shop_tab == "추천"
	(dshop_lbl.get_parent() as Control).visible = dshop_lbl.visible
	_dot_on(shop_tab_btns[0], not Daily.shop_bought(gm, 0) or Packages.is_new(gm, "추천"))
	dshop_box.visible = dshop_lbl.visible
	shop_ban.visible = shop_tab == "추천"
	shop_ban.queue_redraw()
	var bun := _shop_bundle()
	shop_all.visible = bun.size() >= 2
	if shop_all.visible:
		shop_all.text = ("상점 전체 구매   ₩" if shop_tab == "추천" else "모두 구매   ₩") + _won(_bundle_won(bun))
	for b in shop_tab_btns:   # 살 것이 없는 탭은 흐리게
		b.modulate.a = 1.0 if b.get_meta("k") in ["추천", shop_tab] or SHOP_TABS[b.get_meta("k")].any(func(c): return Packages.ids(c).any(func(id): return Packages.can_buy(gm, id))) else 0.5
	shop_tab_btns[0].get_parent().visible = page_title.text == "상점"
	pkg_head_btn.text = "패키지" if page_title.text != "상점" else "VIP %d" % gm.vip_level() if gm.vip_level() > 0 else "VIP"
	var vg: bool = page_title.text == "상점" and gm.vip_level() > gm.vip_gift
	_dot_on(pkg_head_btn, vg)
	_hl(pkg_head_btn, vg)
	var feat := Packages.featured(gm) + str([gm.limits.get("lim_hero", []), gm.limits.get("lim_gear", []), _cos_id(), gm.pool_top()])   # 확정권 등급 / 월드가 열려 신규 영웅이 바뀌면 그림도
	if feat != _feat:
		_feat = feat
		for pk in get_tree().get_nodes_in_group("pkg_pick"):
			_rar_mark(pk, Codex.rarity_of_grade(maxi(gm.pool_top() - 1, 0)))
			(pk.get_theme_stylebox("panel") as StyleBox).set_content_margin_all(5)
		for id in pkg_rows:
			if id.begins_with("comp_new_") or id in ["comp_star", "lim_hero", "lim_gear", "cos_week"]:
				var fp: Control = pkg_rows[id][0].get_meta("pics")
				for ch in fp.get_children():
					fp.remove_child(ch)
					ch.queue_free()
				_pkg_slots(fp, id, _pkg_items(id).size() < 3)
	_refresh_pay(gm)
	if shop_tab_btns[0].is_visible_in_tree() or not shop_tab_btns[0].has_meta("drawn"):
		shop_tab_btns[0].set_meta("drawn", true)
		_refresh_pkgs(gm)
	_refresh_shop_side(gm)


func _refresh_pkgs(gm: PlayerGame) -> void:   # _refresh_shop 의 상품 줄
	var bare: bool = shop_tab != "추천" and not pkg_rows.keys().any(func(id): return pkg_cat[id] in SHOP_TABS[shop_tab] and Packages.can_buy(gm, id))
	for id in pkg_rows:   # 패키지 줄 — 이름·구성·남은 횟수, 조건 안 맞으면 숨김
		var cat: Array = Packages.CATALOG[id]
		var row: Array = pkg_rows[id]
		row[0].visible = Packages.shown(gm, id) and not _pkg_owned(gm, id) and pkg_cat[id] in SHOP_TABS[shop_tab]
		row[1].text = _pkg_text(id).replace("\n", "   ") if pkg_cat[id] in ["월드", "일간", "주간", "월간"] or id == "cos_week" else _pkg_text(id)   # 한 줄이라야 둘째 줄의 단추가 보임
		if Packages.LUCKY.has(id):   # 확률은 둘째 줄에 모음
			row[1].text = _pkg_text(id).trim_suffix("\n" + _pkg_note(id)).replace("\n", "   ") + "\n" + _pkg_note(id).replace("\n", " · ")
		if pkg_cat[id] == "다이아":
			row[1].text = "첫 구매 2배" if not gm.pkg_buys.has(id) else ""
		row[2].disabled = not Packages.can_buy(gm, id)
		row[0].modulate = Color(0.75, 0.75, 0.82) if row[2].disabled and Packages.left(gm, id) <= 0 else Color.WHITE   # 다 산 상품은 어둡게
		if pkg_cat[id] != "추천":
			row[0].get_parent().visible = pkg_cat[id] in SHOP_TABS[shop_tab]   # 빈 상자가 벌려 놓던 틈
		if pkg_cat[id] == "추천" or Packages.next(id) != "" or Packages.prev(id) != "":
			_hl(row[2], not row[2].disabled)
		if row[2].has_meta("badge") and row[2].get_meta("badge") != null:   # 다 산 상품은 할인표를 뺌
			_value_face(row[2].get_meta("badge"), id)
			if row[2].disabled:
				row[2].get_meta("badge").visible = false
		var sold: bool = row[2].disabled and Packages.left(gm, id) <= 0
		row[2].text = "%d일 남음" % int(gm.subs[id]) if sold and Packages.subbed(gm, id) else Packages.again(gm, id).replace("내일", "내일 다시") if sold else "₩" + _won(Packages.price(gm, id))
		if sold and pkg_soon.has(pkg_cat[id]):
			row[0].visible = row[0].visible and (bare or Packages.subbed(gm, id))   # 산 월정액은 남은 날을 보이게
		if Packages.SUB.has(id):   # 추천 탭에서는 살 수 있을 때만, 월간 탭에서는 늘
			row[0].visible = shop_tab == "월간" or shop_tab == "추천" and not sold
			row[0].get_parent().visible = Packages.SUB.keys().any(func(q): return pkg_rows[q][0].visible)
		if Packages.SUB.has(id) and Packages.subbed(gm, id) and not sold:   # 남은 채로 다시 살 수 있을 때
			row[1].text = _pkg_name(id) + "   %d일 남음" % int(gm.subs[id])
		if LIM_WHEN.has(id) and Packages.secs(gm, id) <= 0:
			row[0].visible = shop_tab == "한정" and not (id == "lim_hero" and int(Companions.info(Packages.hero_of(gm, id))["rarity"]) < 3)   # SSR 부터 열리는 상품
			row[0].modulate = Color(0.75, 0.75, 0.82)
			row[1].text = _pkg_name(id)
			row[2].text = LIM_WHEN[id]
		if id in PlayerGame.ONE_TIME and gm.owned[id]:
			row[2].text = "보유 중"
	var bv := 0   # 효율 딱지는 보이는 것 가운데 가장 높은 상품에만
	var bids := pkg_rows.keys().filter(func(id): return pkg_rows[id][0].visible and pkg_rows[id][2].has_meta("badge") and pkg_rows[id][2].get_meta("badge") != null and pkg_rows[id][2].get_meta("badge").visible and pkg_rows[id][2].get_meta("badge").get_meta("faces")[0].text == "효율")
	for id in bids:
		bv = maxi(bv, Packages.value(gm, id))
	for id in bids:
		if Packages.value(gm, id) < bv:
			pkg_rows[id][2].get_meta("badge").visible = false
	for cat in pkg_heads:   # 다 산 상품은 분류 맨 아래로
		var pstep := func(id: String) -> bool: return Packages.next(id) != "" or Packages.prev(id) != ""   # 단계 상품을 맨 앞에
		var pks: Array = Packages.ids(cat).filter(pstep) + Packages.ids(cat).filter(func(id): return not pstep.call(id))
		if cat == "한정":   # 비싼 것부터
			pks.sort_custom(func(x, y): return Packages.price(gm, x) > Packages.price(gm, y))
		pks = pks.filter(func(id): return id != "cos_week" and not Packages.SUB.has(id))   # 격자 밖 맨 위 칸이라 순서를 안 옮김
		if not pks.is_empty() and cat != "다이아":
			_pack((pks.filter(func(id): return not pkg_rows[id][2].disabled) + pks.filter(func(id): return pkg_rows[id][2].disabled)).map(func(id): return pkg_rows[id][0]))
	for cat in pkg_soon:
		var ids := Packages.ids(cat).filter(func(id): return Packages.shown(gm, id) and not _pkg_owned(gm, id) and not Packages.SUB.has(id))
		var open_ids := ids.filter(func(id): return (Packages.can_buy(gm, id) or Packages.subbed(gm, id)) and id != "cos_week")   # 격자에 놓인 것만 셈
		var when := {}
		for id in ids:
			if not id in open_ids and id != "cos_week":
				when[Packages.again(gm, id)] = int(when.get(Packages.again(gm, id), 0)) + 1
		var wk := when.keys()
		wk.sort_custom(func(x, y): return _soon_day(x) < _soon_day(y))
		pkg_soon[cat].text = "다음 입고   " + ("" if wk.is_empty() else str(wk[0]))
		var odd: bool = open_ids.size() > 1 and open_ids.size() % 2 == 1
		var cell: Label = pkg_soon[cat].get_meta("cell")
		cell.text = pkg_soon[cat].text.replace("다음 입고   ", "다음 입고\n")
		cell.get_parent().get_parent().visible = odd and cat in SHOP_TABS[shop_tab] and not when.is_empty()
		cell.get_parent().get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pkg_soon[cat].visible = cat in SHOP_TABS[shop_tab] and not when.is_empty() and not odd and not bare and (shop_tab != "추천" or not open_ids.is_empty())
		var sgp := pkg_rows[Packages.ids(cat)[-1]][0].get_parent() as GridContainer   # 영구 상품은 격자가 아님
		if sgp != null:
			sgp.columns = 1 if open_ids.size() == 1 else 2
	var said := []
	for cat in pkg_soon:
		if pkg_soon[cat].get_meta("cell").get_parent().get_parent().visible:
			said.append(pkg_soon[cat].text)
	var soon_l: Label = null
	for cat in pkg_soon:
		if pkg_soon[cat].visible:
			pkg_soon[cat].visible = not pkg_soon[cat].text in said
			said.append(pkg_soon[cat].text)
			if pkg_soon[cat].visible:
				if soon_l != null:
					soon_l.visible = false
					if _soon_day(soon_l.text.trim_prefix("다음 입고   ")) < _soon_day(pkg_soon[cat].text.trim_prefix("다음 입고   ")):
						pkg_soon[cat].text = soon_l.text
				soon_l = pkg_soon[cat]
	for cat in ["한정", "시즌"]:
		if cat == "한정" or shop_tab == "추천":
			pkg_soon[cat].visible = false
			pkg_soon[cat].get_meta("cell").get_parent().get_parent().visible = false
	(pkg_rows["lim_hero"][0].get_parent() as GridContainer).columns = 2
	if shop_tab == "추천":   # 시즌은 앞의 둘만
		var sn := 0
		for ch in pkg_rows["season_step_1"][0].get_parent().get_children():
			sn += int(ch.visible)
			ch.visible = ch.visible and sn <= 2
	if shop_tab_btns[0].is_visible_in_tree():   # 열어 본 탭의 상품은 본 것으로
		for sc in ([shop_tab] if shop_tab == "추천" else SHOP_TABS[shop_tab]):
			gm.shop_seen[sc] = Packages.offers(gm, sc)


func _refresh_pay(gm: PlayerGame) -> void:
	var won := Packages.paid_month(gm)
	for sc in ["주간", "월간", "시즌", "월드"]:   # 처음 파는 상품에는 점을 켜지 않음
		if not gm.shop_seen.has(sc):
			gm.shop_seen[sc] = Packages.offers(gm, sc)
	for b in shop_tab_btns:
		if b.get_meta("k") == "월간":
			_dot_on(b, Packages.pay_ready(gm) or Packages.is_new(gm, "월간"))
		elif b.get_meta("k") in ["주간", "시즌·월드"]:   # 다시 채워진 탭
			_dot_on(b, SHOP_TABS[b.get_meta("k")].any(func(c): return Packages.is_new(gm, c)))
	pay_card.visible = shop_tab == "월간" or shop_tab == "추천" and (gm.spent_total <= 0.0 or Packages.pay_ready(gm))   # 아직 아무것도 안 샀거나 받을 칸이 있으면 첫 화면에도
	if not pay_card.is_visible_in_tree():
		return
	pay_label.text = "누적 결제   ₩%s   %d일 남음" % [_won(won), 30 - (gm.day - 1) % 30]
	for i in range(Packages.PAY.size()):
		var r: Array = Packages.PAY[i]
		var got: bool = i < int(gm.pay_mon[2])
		var hero: bool = r[1] == "hero"
		_reward_state(pay_btns[i], r[2], "₩" + NumFmt.korean(r[0]), got, not got and won >= r[0], won / r[0], "sys_2" if hero else r[1])
		if hero:
			var hid := Packages.featured(gm)
			if hid != "" and pay_btns[i].get_meta("hero", "") != hid:   # 월드가 열려 신규 영웅이 바뀌면 얼굴도
				pay_btns[i].set_meta("hero", hid)
				pay_btns[i].icon = UiTheme.icon(Companions.face(gm, hid), 50)
				_rar_mark(pay_btns[i], int(Companions.info(hid)["rarity"]))


func _refresh_shop_side(gm: PlayerGame) -> void:   # _refresh_shop 의 나머지
	_dot_on(shop_tab_btns[1], Packages.is_new(gm, "한정"))
	var lo := Packages.lim_open(gm)
	lim_btn.visible = not lo.is_empty()
	var li := 1 if not lo.is_empty() else shop_tab_btns.size() - 1   # 열린 한정 상품이 없으면 맨 뒤로
	if shop_tab_btns[1].get_index() != li:
		shop_tab_btns[1].get_parent().move_child(shop_tab_btns[1], li)
	if not lo.is_empty():
		lim_btn.text = _hms(Packages.secs(gm, lo[0]))
	for pl in get_tree().get_nodes_in_group("pity"):
		var near: int = gm.pity_left(pl.get_meta("s"), 1)   # SSR 확정이 100회 안이면 그것만 크게
		var hot := near > 0 and near <= 100
		pl.text = "%s 확정까지 %d회" % [Codex.rarities[PlayerGame.PITY[1][0]]["name"], near] if hot else _pity_text(pl.get_meta("s"), "\n")
		pl.add_theme_font_size_override("font_size", 26 if hot else 18)
		pl.add_theme_color_override("font_color", Color.WHITE if hot else UiTheme.GOLD)
		pl.self_modulate.a = 0.0 if pl.text == "" else 1.0   # 빈 딱지가 남지 않게
	for gl in get_tree().get_nodes_in_group("pkg_pig"):
		gl.text = NumFmt.korean(floorf(gm.pig))
	for sl in get_tree().get_nodes_in_group("pkg_stone"):
		sl.text = str(CheatModel.stone_per_day(gm.tier) * int(Packages.EXTRA[sl.get_meta("pkg")]["stone_days"]))


func _refresh_rest(gm: PlayerGame) -> void:   # _refresh 의 나머지
	for id in shop_buttons:
		shop_buttons[id].disabled = gm.owned[id]
	var gbg: int = gm.gold_box_gain().reduce(func(a, b): return a + b, 0)   # "능력치 레벨 충전 1개" → 실제로 오르는 만큼
	(gold_box_btn.get_meta("l") as Label).text = "골드 상자\n능력치 레벨 +%s" % NumFmt.korean(gbg)
	gold_box_btn.disabled = gm.gold_box_stock <= 0 or gm.gold_box_gain().max() <= 0
	gold_box_btn.get_parent().get_parent().get_parent().visible = shop_tab == "일간" and gm.gold_box_stock > 0 and gbg > 0
	cheat_info.text = "충전 합계 V₩ %s   흘려보낸 날 %d일   (V₩는 가상 화폐입니다)" % [NumFmt.korean(gm.charged_total), gm.days_skipped]
	trait_info.text = "특성 포인트 %d" % gm.trait_points()
	var tall: bool = PlayerGame.TRAIT_ORDER.all(func(t): return gm.traits.has(t))   # 다 배운 뒤엔 길·시련·자동 환생을 위로
	var tgr: GridContainer = trait_buttons[PlayerGame.TRAIT_ORDER[0]].get_meta("grid")
	var fold := tall and not page_big   # 다 배웠고 반쪽 화면이면 나무를 접음
	tgr.visible = not fold
	trait_ban.visible = page_big or _spare_h() > 160.0 or gm.traits.is_empty() or PlayerGame.TRAIT_ORDER.all(func(t): return gm.traits.has(t))
	if not page_big:
		trait_ban.custom_minimum_size.y = (112.0 if tall and gm.step_left() > 0 else 128.0 if tall else 150.0) + _spare_h() * (0.65 if fold else 0.45)   # 긴 휴대폰에서 아래가 비지 않게
	trait_ban.queue_redraw()
	trait_go.text = "환생   특성 포인트 +%d" % gm.rebirth_points()
	trait_go.visible = not tall and _rebirth_worth() and gm.rebirth_points() > 0 and not PlayerGame.TRAIT_ORDER.any(func(t): return gm.can_buy_trait(t))
	_hl(trait_go, gm.marks_preview() > 0 and _at_wall())   # 성장 화면의 [환생]과 같은 기준
	if page_big:   # 자동 줄 두 개와 [환생]이 함께 나올 때만 그림을 줄여 한 화면에
		trait_ban.custom_minimum_size.y = (190.0 if tall or (trait_go.visible and gm.traits.has("auto")) else 250.0) + _spare_h() * 0.4
	trait_info.visible = not trait_ban.visible
	for id in (PlayerGame.TRAIT_ORDER if _due(4) else []):
		var tb: Button = trait_buttons[id]
		tb.text = "✔" if gm.traits.has(id) else "배우기\n%d점" % PlayerGame.TRAITS[id]["cost"]
		_hl(tb, gm.can_buy_trait(id))
		for w in trait_rows.get(id, []):
			w.visible = gm.traits.has(id)
		tb.disabled = not gm.can_buy_trait(id)
		var tcd: Control = tb.get_meta("card")
		tcd.custom_minimum_size.y = (104.0 if trait_ban.visible or tall or gm.traits.has("auto") else 140.0) if not page_big else 186.0 if tall else 254.0 if gm.traits.has("auto") or (trait_go.visible and not gm.traits.is_empty()) else 290.0
		if page_big:
			tcd.custom_minimum_size.y += _spare_h() * 0.25
		var tics := 92.0 if tall else 140.0 if gm.traits.has(id) else 120.0   # 단계 보상이 들어갈 자리 / 세로 카드라 더 크게
		(tcd.get_meta("row") as BoxContainer).vertical = page_big
		for tk in ["nm", "ds"]:
			var tkl := tcd.get_meta(tk) as Label
			tkl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if page_big else HORIZONTAL_ALIGNMENT_LEFT
			tkl.add_theme_font_size_override("font_size", (26 if tk == "nm" else 19) if page_big else (21 if tk == "nm" else 16))
		tb.custom_minimum_size.x = 170.0 if page_big else 84.0
		tb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tb.text = tb.text.replace("\n", "  ") if page_big else tb.text
		# 단추가 있는 칸은 설명이 한 줄에 들어가게 그림을 조금 작게
		(tcd.get_meta("ic") as Control).custom_minimum_size = Vector2(tics, tics) if page_big else Vector2(64, 64)
		(tcd.get_meta("ds") as Label).visible = true
		var learned: bool = gm.traits.has(id)   # 배운 특성은 금색 테두리와 이름, 단추 없음
		tb.visible = not learned
		var dst: String = PlayerGame.TRAITS[id]["desc"]   # 큰 그림과 단추 사이에서 낱말 가운데가 끊기지 않게
		(tcd.get_meta("ds") as Label).text = dst
		if tcd.get_meta("on", false) != learned:
			tcd.set_meta("on", learned)
			(tcd.get_meta("nm") as Label).add_theme_color_override("font_color", UiTheme.GOLD if learned else UiTheme.TEXT)
			tcd.remove_theme_stylebox_override("panel")
			if learned:
				var lsb := UiTheme.box(Color("34407e"), UiTheme.GOLD, 10, 2)
				lsb.set_content_margin_all(8)
				tcd.add_theme_stylebox_override("panel", lsb)
			(tb.get_meta("grid") as Control).queue_redraw()
		tcd.modulate.a = 1.0 if gm.traits.has(id) or PlayerGame.TRAITS[id]["req"].all(func(q): return gm.traits.has(q)) else 0.55
	# 막대는 다음 단계까지
	repeat_bar[0].value = float(int(gm.repeat_count) % PlayerGame.REPEAT_STEP) / PlayerGame.REPEAT_STEP
	repeat_bar[2].text = "강화 Lv %d" % gm.repeat_count
	(step_cards[0][0].get_parent() as Control).visible = tall
	for si in range(3):
		step_cards[si][2].text = "+%d%%" % roundi(gm.step_bonus(si) * 100.0)
		step_cards[si][3].visible = gm.step_left() > 0
		_hl(step_cards[si][3], gm.step_left() > 0)
	step_reset.visible = tall and gm.step_pick != [0, 0, 0]
	# 끝이 없음
	var rmx := pow(PlayerGame.REPEAT_MULT, gm.repeat_count)
	repeat_bar[1].text = "%d / %d   " % [int(gm.repeat_count) % PlayerGame.REPEAT_STEP, PlayerGame.REPEAT_STEP] + _mult_text(rmx)
	repeat_bar[0].visible = tall
	repeat_bar[2].visible = tall
	_hl(btn_repeat, gm.repeat_available())   # 남은 포인트를 쓸 곳
	btn_repeat.disabled = not gm.repeat_available()
	btn_repeat.text = "강화  %d점" % maxi(gm.trait_points(), 1)
	btn_repeat.visible = tall
	btn_respec.visible = gm.respec_free and not gm.traits.is_empty() and gm.trait_points_earned < PlayerGame.trait_total()
	chk_batch.set_pressed_no_signal(gm.batch_on)
	stat_auto_chk.set_pressed_no_signal(gm.stat_auto)
	chk_auto.set_pressed_no_signal(gm.auto_on)
	var nw := gm.pool_world() + 1   # 다음 월드 예고
	if nw <= Formulas.WORLDS and Formulas.max_grade(nw) > gm.pool_top():
		var gww := nw
		while gww <= Formulas.WORLDS and _gname(Formulas.max_grade(gww)) == _gname(gm.pool_top()):
			gww += 1
		next_world_label.text = "월드 %d  %s" % [nw, WorldData.world_name(nw)]
		if gww <= Formulas.WORLDS:
			next_world_label.text += "\n%s 등급 등장" % _gname(Formulas.max_grade(gww)) if gww == nw else "\n월드 %d  %s 등급 등장" % [gww, _gname(Formulas.max_grade(gww))]
		pass   # 다음 월드에서 만날 몬스터 예고
		if next_world_mons_w != nw:   # 몬스터 그림 (월드가 바뀔 때만 다시 만듦)
			next_world_mons_w = nw
			for c in next_world_mons.get_children():
				c.queue_free()
			for mn in BattleView.world_mons(nw):
				var nmt := TextureRect.new()
				nmt.texture = UiTheme.sprite("mon_%s_%d" % [mn, nw])
				nmt.texture_filter = UiTheme.FILTER
				nmt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				nmt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				nmt.flip_h = true
				nmt.custom_minimum_size = Vector2(36, 36)
				nmt.tooltip_text = BattleView.mon_name(mn, nw)
				next_world_mons.add_child(nmt)
		next_world_mons.visible = true
		next_world_mons.visible = false   # 다 열리면 그림 줄 숨김
	next_world_label.get_parent().get_parent().get_parent().visible = next_world_mons.visible
