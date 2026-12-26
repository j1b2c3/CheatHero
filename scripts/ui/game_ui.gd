# Added: 플레이어용 임시 화면 (수직 슬라이스 1차). 도형·글자만 쓰는 기능 확인용이며, 그림이 들어오면 보기 좋게 다시 꾸민다.
extends Control

var game := PlayerGame.new()
var time_scale := 1.0
var top: Label
var profile_name: Label   # Added: 프로필 이름·VIP 줄
var exp_bar: ProgressBar   # Added: 용사 경험치 막대
var _seen_level := -1
var gold_rate: Label   # Added
var _rate_hid := false   # Added: C-552
var sleep_layer: ColorRect   # Added: 절전 모드 검은 화면 (누르면 해제)
var sleep_label: Label
var _utc_day := -1   # Added: 지금 세션의 UTC 날짜 (자정 넘김 감지)
# Removed: var _sleep_start := [0.0, 0.0, 0]   # [시작 시각(초), 시작 골드, 시작 최고 스테이지]
var _sleep_start := [0.0, 0.0, 0]   # [시작 시각(초), 시작 골드, 시작 최고 스테이지]
var sleep_gain: HBoxContainer   # Added: C-64
var sleep_clock: Label   # Added: C-34
var grow_btn: Button   # Added: 성장 가이드 버튼
var promo_row: HBoxContainer   # Added: G-8 — 승급·환생·돌발 이벤트 줄 (빈 줄이면 숨김)
var grow_mult := 1   # Added: G-10 — 성장 배수 (x1/x10/x100/최대=1000000)
var grow_mult_btns: Array = []
var grow_all_btn: Button   # Added: C-39 — [일괄 강화]
const EQ_SLOTS := [["무기", ["sword", "axe", "bow", "spear", "staff"]], ["투구", ["helmet"]], ["갑옷", ["armor"]], ["장갑", ["gloves"]], ["신발", ["boots"]], ["방패", ["shield"]]]   # Added: G-14 — 장비 착용 칸 (칸마다 가진 것 중 가장 좋은 것)
var eq_slots: Array = []   # Added: G-14 — [아이콘, 글]
var sk_slots: Array = []   # Added: G-13 — 스킬 화면 맨 위 장착 스킬 3칸 [아이콘, 글]
var side_btns := {}   # Added: G-6 — 왼쪽 빠른 아이콘 (탭이 숨겨지면 같이 숨김)
var boss_btn: Button   # Added: G-3 — [보스 도전] (막혔을 때)
var boss_auto_btn: CheckButton   # Added: G-3 — 자동 도전
var _skill_on := {}
var _last_ach_seen: Array = []   # Added: 알림 띠용 이전 상태
var _mission_ready := true   # Modified: C-623 (false) — 켤 때마다 접속 미션 때문에 "미션 완료" 부터 뜨던 것: 켠 순간의 상태는 빨간 점만   # Added: 스킬 발동 상태 (연출 감지용)
var msg_box: PanelContainer   # Added: 안내·공지 글을 담는 시스템 메시지 상자
var battle: Label
var bar: ProgressBar
var battle_view: BattleView
var hint: Label
var quest_label: Label   # Added: 가이드 퀘스트 줄
var quest_btn: Button
var quest_pips: Control   # Added: C-439
var dshop_names: Array = []   # Added: C-440
var stat_brks: Array = []   # Added: C-439 — 공격력·체력 줄의 돌파 막대 [상자, 막대, 글]
var quest_num: Label   # Added: C-202
var quest_gem: HBoxContainer
var quest_prog: ProgressBar   # Added: 퀘스트 진행 막대
var skill_btns: Array = []   # Added: 액티브 스킬 버튼 3칸 (전투 화면 오른쪽 아래)
var skill_auto_btn: CheckButton
# Removed: var comp_sk_btns: Array = []   # Added: 편성 동료 스킬 버튼 3칸 (전투 화면 왼쪽 아래)
var comp_sk_btns: Array = []   # 편성 동료 스킬 버튼 3칸 (전투 화면 왼쪽 아래)
var qh_dot: Panel   # Added: C-43
var side_dots: Dictionary = {}   # Added: 전투 화면 왼쪽 빠른 아이콘의 빨간 점 (페이지 이름 → 점)
var speed_btn: Button
var btn_prestige: Button
var btn_promote: Button
var tabs: TabContainer
var summon_rows: Array = []
var ad_free_buttons: Array = []   # Added: 무료 1연·광고 버튼
var ad_buttons := {}
var gift_btn: Button   # Added: 접속 선물 칩
var side_extra: Array = []   # Added: 메뉴 화면이 열려 전투 화면이 낮아지면 숨기는 왼쪽 칩 (절전·버프; 선물은 갱신에서 따로)
var _ev_chips: Array[Button] = []   # Added: C-203 — [각성, 질풍]
var buff_btns := {}   # Added: 전투 화면 버프 칩 (골드·공격, 남은 시간 / 꺼지면 광고로 켜기)
# Removed: var ad_sys_pick: OptionButton
var mile_bar: Array = []   # Added: C-52 — 등급 선택권 마일리지 막대
# Removed: var ad_system := 0
var ad_system := 2   # Modified: C-52 — 고르기 칸 대신 위에서 보고 있는 종류를 따라감
var ticket_btn: Button
var summon_result: Label
var stat_rows: Array = []
var stat_btns: Array = []   # Added: C-9 — 능력치 강화 버튼 (비용 표시)
# Removed: var growth_info: Label
var growth_info: Label
var stat_tags: Array = []   # Added: C-354 — 능력치 줄의 "추천" 딱지
var stat_gains: Array = []   # Added: C-55 — 능력치 줄 둘째 줄 (오르는 양, 초록)
var stone_bar: Array = []   # Added: C-55 — 다음 승급까지 승급석
var grow_dg_btn: Button   # Added: C-55
var shop_info: Label
var shop_buttons: Dictionary = {}
var pkg_rows: Dictionary = {}   # Added: 패키지 id → [카드, 글, 구매 버튼]
var pkg_heads: Dictionary = {}   # Added: 분류 제목
# Removed: var shop_tab := ""   # Added: G-18 — 상점 분류 탭 ("" = 전체)
var shop_tab := "추천"   # Modified: C-156 — [전체]는 없앰
var shop_tab_btns: Array = []
var lim_btn: Button   # Added: BM — 전투 화면 오른쪽 한정 패키지
var _feat := ""   # Added: BM — 상점에 그려 둔 신규 동료
var pkg_cat: Dictionary = {}   # Added: G-18 — 패키지 id → 분류
var chk_batch: CheckButton   # Added: C-192
var _vip_seen := -1   # Added: C-190 — 마지막으로 알린 VIP 단계
var pkg_head_btn: Button   # Added: 페이지 머리 [패키지] 버튼
var _offered := {}   # Added: 이미 띄운 한정 제안 (id + 기간 키) — 같은 제안을 두 번 띄우지 않음
var cheat_info: Label
var custom_won: LineEdit
var custom_days: LineEdit
var _tick := 0.0
const SAVE_PATH := "user://save.json"   # Added: 저장 위치와 자동 저장 간격(실제 60초, 19 문서 2장)
var _autosave := 0.0
var trait_info: Label
var trait_ban: Control   # Added: C-145
var trait_go: Button   # Added: C-162
var growth_ban: Control   # Added: C-378 — 성장 패스 머리 배너
# C-211 — 길·시련 없앰
# Removed: var trait_th: Label   # Added: C-58
var trait_buttons: Dictionary = {}
var btn_repeat: Button
var step_cards: Array = []   # Added: C-459 — 특성 강화 단계 보상 [[칸, 지금 값, 다음 단계]]
var repeat_bar: Array = []   # Added: C-215 — [막대, 글, 이름]
var btn_respec: Button
# Removed: var path_pick: OptionButton
# C-211 — 길·시련 없앰
# Removed: var path_lbl: Label   # Added: C-71
# Removed: var path_btns := {}   # Modified: C-47 — 드롭다운 → 나란한 버튼
# Removed: var ratio_pick: OptionButton
var ratio_btns := {}   # Modified: C-47
var chk_auto: CheckButton   # Modified: C-154
var chk_batch_cheat: CheckBox
var save_label: Label
var btn_event: Button
var buff_label: Label
var report_label: Label
var report_head: Label   # Added: G-24 — 결과 큰 글
var report_pic: Control   # Added: C-104
var report_grid: GridContainer   # Added: G-24 — 항목 | 값 표
var event_box: HBoxContainer
var event_card: Control   # Added: C-30
var quest_card: Control   # Added: C-30
var _event_sig := ""
# C-211 — 길·시련 없앰
# Removed: var trial_buttons: Dictionary = {}
var shop_labels: Dictionary = {}
var pass_label: Label
var pass_head: Label   # Added: G-22 — 시즌 이름·남은 날 큰 글
var pass_pic: Control   # Added: C-111
var pass_bar: ProgressBar   # Added: G-22 — 시즌 포인트 막대
var claim_ev_btn: Button   # Added: C-62
var _gem_hold := false   # Added: C-304 — 룰렛·주사위가 도는 동안 위쪽 다이아 수를 멈춤
var hero_row: HBoxContainer   # Added: C-216
var hero_bar: Array = []   # [막대, 글, 이름]
var hero_btn: Button
var league_label: Label
var league_head: Label   # Added: G-21 — 리그 이름·내 순위 큰 글
var league_box: VBoxContainer   # Added: UI-7 — 순위표를 카드 줄로 (장르 리그 화면)
var league_sig := ""
var league_enter_btn: Button   # Added: 루프 34회차
# Removed: var btn_demon: Button
var btn_demon: Button
var gold_box_btn: Button   # Added: C-46
var ticker_label: Label
var ach_label: Label
var ach_bar: ProgressBar   # Added: C-132
var ach_box: GridContainer   # Added: UI-6 — 업적을 한 줄씩 카드로 (장르 업적 목록)
var ach_sig := ""
var ach_got: GridContainer   # Added: C-223 — 달성한 업적 메달
var weekly_label: Label
var wchest_buttons: Array = []
var race_label: Label            # Added: 주간 처치 레이스
var race_buttons: Array = []
var srace_label: Label   # Added: C-530 — 주간 소환 레이스 (단추는 race_buttons 뒤에 이어짐)
var sx_pic: Control              # Added: C-490 — 시즌 교환소 배너와 상품 칸 {id: [칸, 그림들, 남은 수, 버튼]}
var sx_cells := {}
var roulette_btn: Button         # Added: 주간 행운 룰렛
var roulette_msg := ""
var dice_btn: Button             # Added: 주간 주사위 보드
var wopen_label: Label           # Added: 월드 오픈 이벤트
# Removed: var wopen_buttons: Array = []
var wopen_buttons: Array = []
var wopen_box: VBoxContainer   # Added: C-42
var wopen_bars: Array = []   # Added: C-42 — [막대, 글]
# Removed: var bingo_label: Label           # Added: 주간 빙고
# Removed: var bingo_buttons: Array = []
var bingo_btn: Button   # Modified: C-92 — 이벤트 화면의 칸 25개 → 룰렛·주사위 옆 단추 + 창
var daily_label: Label
var mission_rows: Array = []   # Added: 일일 미션 줄 [글, 이동 버튼]
# Removed: const MISSION_GO := {"upg": "성장", "pulls": "소환", "dungeon": "던전", "exp": "콘텐츠", "raid": "콘텐츠", "tower": "콘텐츠"}
# Removed: const MISSION_GO := {"upg": "성장", "pulls": "소환", "dungeon": "던전", "exp": "도전", "raid": "도전", "tower": "도전", "dshop": "상점", "qh": "@qh", "promo": "성장"}   # Modified: 루프 17회차 — 새 일일 미션 (@qh = 빠른 사냥 창)   # Added: 미션 카운터 → 바로 갈 화면 (Modified: 주간 미션 레이드·탑 추가)   # Modified: 루프 72회차 — 승급 미션도 [이동]
const MISSION_GO := {"upg": "성장", "pulls": "소환", "dungeon": "던전", "exp": "도전", "raid": "도전", "tower": "도전", "dshop": "상점", "qh": "@qh", "promo": "성장", "boss": "@battle", "events": "@battle", "kill": "@battle", "record": "성장"}   # Modified: 루프 17회차 — 새 일일 미션 (@qh = 빠른 사냥 창)   # Added: 미션 카운터 → 바로 갈 화면 (Modified: 주간 미션 레이드·탑 추가)   # Modified: 루프 72회차 — 승급 미션도 [이동] / C-344 — 전투로 채우는 미션만 [이동] 이 없던 것 (환생 단추는 성장 화면에)
var wmission_rows: Array = []   # Added: 주간 미션 줄 [글, 이동 버튼]
var btn_attend: Button
var claim_all_btn: Button      # Added: C-29
var chore_btn: Button   # Added: C-431
var day_pic: Control   # Added: C-112
var attend_tiles: Array = []   # Added: C-29 — 출석 7칸
var pass_ui := {}              # Added: C-29 — 종류(시즌·성장) → 보상표
var trait_rows := {}           # Added: C-29 — 특성이 있어야 보이는 줄
var btn_wheel: Button   # Added: 행운 룰렛
var chest_buttons: Array = []
var pt_bars: Array = []   # Added: G-17 — 일일·주간 포인트 막대 (상자 줄 위)
var card_msg: Label
var cont_info: Label
var cont_msg: Label
var btn_raid: Button
var raid_cards: Array = []   # Added: 레이드 보스 그림 카드
var btn_tower: Button
var team_labels: Dictionary = {}
var next_world_label: Label   # Added: 소환 화면 다음 월드 예고
var next_world_mons: HBoxContainer   # Added: 다음 월드 예고 — 그 월드 몬스터 그림 3개
var next_world_mons_w := 0   # Added: 그림을 그린 월드 (바뀔 때만 다시 만듦)
var team_ad_btns := {}   # Added: 원정 광고 즉시 완료 버튼 (팀 id → 버튼)
var team_hour_btns := {}   # Added: 루프 32회차 — 팀 id → [시간 파견 버튼들] (잠김·파견 중엔 숨김)
# Removed: var finale_box: HBoxContainer
var finale_box: Control   # Modified: C-52 — 글 한 줄 → 붉은 카드
var finale_bar: ProgressBar   # Added: C-52
var finale_btn: Button   # Added: C-52
var _finale_hit := 0   # Added: C-52 — 맞은 횟수가 늘면 알림
var finale_label: Label
# var mail_box: HBoxContainer   # Removed
var mail_box: HFlowContainer   # Modified: 세로 화면 — 답장 버튼이 다음 줄로 내려가게
var mail_label: Label
var btn_block: Button
# var cut_box: HBoxContainer   # Removed
var cut_box: HFlowContainer   # Modified: 세로 화면 — 건너뛰기 버튼이 다음 줄로
# Removed: var cut_label: Label
var cut_label: Label
var ending_layer: Control   # Added: C-51
var world_label: Label
var line_label: Label
var codex_label: Label
var world_cells: Array = []   # Added: 월드 지도 그림 칸 (도감)
var _codex_best := -1
var _codex_world := 0   # Added: 월드 지도 갱신용
var main_area: VBoxContainer   # Added: 메인 화면 (전투 + 메뉴 버튼)
var page_icon: TextureRect   # Added: 메뉴 제목 아이콘
var page_close_btn: Button   # Added
var page_big_btn: Button   # Added: C-78 — [크게]: 전투 화면을 접고 목록을 화면 가득
var page_big := false
const HOME_PAGE := "성장"   # Added: 세로 화면 장르 표준 — 아래 패널은 비지 않고 기본으로 성장 탭
var page_area: VBoxContainer   # Added: 페이지 화면 (뒤로 + 탭 내용)
var page_title: Label
var page_toast: Label
var dim: ColorRect   # Added: C-15 — 창 뒤 어두운 막
var menu_btns: Dictionary = {}   # 탭 이름 → 메뉴 버튼
var menu_free: Dictionary = {}   # Added: 메뉴 이름 → FREE 딱지 (무료 소환 가능)
var menu_dots: Dictionary = {}   # Added: 메뉴 이름 → 빨간 점 (받을 보상 알림)
var mail_btn: Button   # Added: 전투 화면 오른쪽 — 우편함
var mail_dot: Panel
var qh_btn: Button     # Added: 전투 화면 오른쪽 — 빠른 사냥
var dshop_box: GridContainer   # Added: C-97
var pay_card: Control   # Added: C-529 — 월간 누적 결제
var pay_label: Label
var pay_btns: Array = []
var pkg_soon := {}   # Added: C-205 — 분류 → 다 산 상품이 다시 나오는 날 한 줄
var dshop_btns: Array = []   # Added: 일일 상점 버튼
var dshop_all: Button   # Added: C-387
var dshop_lbl: Label   # Added: 루프 63회차 — 일일 상점 초기화까지 남은 시간
# Removed: C-388 — var tapgold_btn: Button   # Added: 루프 81회차 — 탭 골드 버튼 (받는 양 표시)
var guild_ui := {}     # Added: 길드 화면
var chip_gold: Label   # Added: 상단 재화 칩
var chip_gem: Label
var chip_stone: Label
var chip_won: Label


# Added: 세로 화면 창 — 모니터 사용 영역 높이의 90%, 9:16, 가운데 (tests/ui_portrait.gd 가 계산을 확인)
static func window_rect(ur: Rect2i) -> Rect2i:
	var wh := int(ur.size.y * 0.9)
	var sz := Vector2i(wh * 9 / 16, wh)
	return Rect2i(ur.position + (ur.size - sz) / 2, sz)


var side_bg: TextureRect   # Added: C-424 — 가로로 넓은 창·전체 화면의 양옆


var safe_root: Control   # Added: C-500 — 상단 줄·화면·하단 메뉴가 담긴 상자


func _safe_fit() -> void:   # Added: C-500 — 휴대폰 카메라 구멍(노치)과 아래 제스처 막대에 이름·재화 줄, 메뉴가 가리지 않게
	if OS.has_feature("mobile"):
		_safe_pad(DisplayServer.get_display_safe_area(), DisplayServer.screen_get_size())


func _safe_pad(sa: Rect2i, scr: Vector2i) -> void:
	var k := size.y / maxf(scr.y, 1.0)
	safe_root.offset_top = 12.0 + maxf(sa.position.y, 0.0) * k
	safe_root.offset_bottom = -12.0 - maxf(scr.y - sa.end.y, 0.0) * k


func _wide_fit() -> void:   # Added: C-424 — 넓은 창에서 양옆이 새까맣던 것 → 게임은 가운데 720 폭 그대로, 양옆은 어두운 월드 배경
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
	# Removed: if get_tree().get_script() == null and not get_tree().root.is_embedded_in_editor():   — Window 에 그런 함수가 없어 실제 실행 때 _ready 가 여기서 멈춤(회색 화면, P164 버그)
	# Removed: 	var ur := DisplayServer.screen_get_usable_rect()
	# Removed: 	var wh := int(ur.size.y * 0.9)
	# Removed: 	DisplayServer.window_set_size(Vector2i(wh * 9 / 16, wh))
	# Removed: 	DisplayServer.window_set_position(ur.position + (ur.size - Vector2i(wh * 9 / 16, wh)) / 2)
	if get_tree().get_script() == null and not Engine.is_embedded_in_editor():   # Modified: Engine.is_embedded_in_editor() 로 (점검 스크립트 실행엔 안 함)
		_own()   # Added: C-621
		var wr := window_rect(DisplayServer.screen_get_usable_rect())
		DisplayServer.window_set_size(wr.size)
		DisplayServer.window_set_position(wr.position)
	# Removed: child_entered_tree.connect(func(n: Node):   # Added: C-32 — 창마다 눌러야 할 버튼 하나를 금색으로
		# Removed: if n is AcceptDialog:
			# Removed: _gold_ok.call_deferred(n))   # 나중에 붙는 버튼까지 본 뒤
	get_tree().node_added.connect(func(n: Node):   # Added: C-212 — 모든 창의 글자와 그림이 흐리던 것
		if n.has_meta("hooked"):   # Modified: C-214 — 자리를 옮겨 다시 붙은 것
			return
		if n is AcceptDialog:   # Modified: C-374 — 화면에 바로 붙은 창만 보아, 창 위에 겹쳐 뜬 창은 금색 단추가 없던 것
			_gold_ok.call_deferred(n)
			n.visibility_changed.connect(func():   # Added: C-550 — 창 안의 칸을 눌러 닫으면 지워지지 않고 쌓이던 것 ([강해지기] · 패키지 모음 · 방치 보상). 숨긴 창을 다시 띄우는 곳은 없음
				if not n.visible:
					n.queue_free())
		if n is Window:
			n.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # Added: C-283 — 창 안의 크게 줄인 그림이 거칠던 것 (본 화면과 같게)
			n.msaa_2d = get_viewport().msaa_2d   # Added: C-286 — 창 안의 빛살·룰렛 같은 도형도 본 화면처럼 가장자리를 매끈하게
			if n is AcceptDialog and n.ok_button_text == "닫기":   # Added: C-282 — 닫기는 어느 창이나 오른쪽 위 X 하나로
				n.get_ok_button().hide()
			if n is AcceptDialog and n.dialog_text != "":   # Added: C-308 — 글만 있는 확인 창이 다른 창보다 유난히 작던 것
				var tl: Label = n.get_label()
				tl.custom_minimum_size = Vector2(440, 120)
				tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				tl.add_theme_font_size_override("font_size", 24)
			n.set_meta("hooked", true)
			n.size_changed.connect(_crisp.bind(n), CONNECT_DEFERRED)
			n.visibility_changed.connect(_crisp.bind(n), CONNECT_DEFERRED)
		elif n.get_class() == "Button":   # Added: C-214
			n.set_meta("hooked", true)
			var bar := n.get_parent() as HBoxContainer   # Added: C-418 — 창 아래 단추 글자
			if bar != null and bar.get_parent() is AcceptDialog and bar == (bar.get_parent() as AcceptDialog).get_ok_button().get_parent() and not n.has_theme_font_size_override("font_size"):
				n.add_theme_font_size_override("font_size", 20)
			n.draw.connect(_hug.bind(n)))
	get_window().size_changed.connect(func():
		for w in get_window().find_children("*", "Window", true, false):
			_crisp(w), CONNECT_DEFERRED)
	get_tree().quit_on_go_back = false   # Added: 출시 폴리싱 — 뒤로 가기는 _notification 에서 처리 (기본값은 곧바로 종료)
	_mute()   # Modified: C-619
	# Removed: AudioServer.set_bus_mute(0, not OS.has_feature("template"))   # Modified: R-4 — 내보낸 빌드(출시)는 소리 켬, 소스에서 띄운 개발·점검 실행만 음소거 (음량 막대가 출시 빌드에서 작동하도록)
	if AudioServer.get_bus_effect_count(0) == 0:   # Added: C-618 — 전투 전체 -24 → -20 LUFS (휴대용 기기 권장 -18±2). 겹친 소리가 깨지지 않게 리미터 안에서 키움
		var lim := AudioEffectHardLimiter.new()
		lim.pre_gain_db = 2.5
		AudioServer.add_bus_effect(0, lim)
	# AudioServer.set_bus_mute(0, true)   # Removed: R-4 — 아래 원래 줄 — 일단 모든 소리 음소거 (사용자 요청 2026-12-19 — 테스트로 켤 때마다 소리가 남). 다시 켜려면 이 줄을 주석 처리
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	add_child(root)
	safe_root = root   # Added: C-500
	resized.connect(_safe_fit)
	resized.connect(func():   # Added: C-598
		if battle_view != null:
			battle_view.custom_minimum_size.y = battle_h(size.y))
	_safe_fit()
	theme = UiTheme.make()   # Added: 전체 테마 (남색 + 금색)
	get_window().size_changed.connect(_wide_fit)   # Added: C-424
	_wide_fit()
	get_window().title = "돈무한 용사 키우기"   # Added: 창 제목에서 치트(CheatHero) 삭제 — 프로젝트 이름은 세이브 폴더 경로라 그대로 둠
	var bgp := ColorRect.new()   # Added: 전체 배경색
	bgp.color = UiTheme.BG
	bgp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bgp)
	move_child(bgp, 0)
	# top = Label.new() ... # Removed: 한 줄 글자 → 재화 칩 줄 (아래). top 은 일차·VIP 글자로만 사용
	var dim_layer := CanvasLayer.new()   # Added: 비판 평가 C-15 — 창이 뜨면 뒤 화면을 어둡게 (장르 공통, 창과 배경이 뒤섞여 보이던 것)
	dim_layer.layer = 100
	add_child(dim_layer)
	dim = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.visible = false
	dim_layer.add_child(dim)
	var topbar := HBoxContainer.new()   # Added: 상단 재화 칩
	topbar.add_theme_constant_override("separation", 8)
	root.add_child(topbar)
	# Added: 프로필 (장르 공통 왼쪽 위 — 초상화 틀 + 이름·VIP + 일차·환생)
	var face := PanelContainer.new()
	face.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 4, 4))
	topbar.add_child(face)
	var ft := TextureRect.new()
	var at := AtlasTexture.new()
	# Removed: at.atlas = load("res://assets/pixel/hero.png")
	# Removed: at.region = Rect2(1, 0, 12, 9)   # 얼굴 부분
	at.atlas = load("res://assets/hero/hero_illust.png")   # Modified: 용사 일러스트 얼굴 (tools/gen_hero_illust.py, 교체 가능)
	at.region = Rect2(104, 40, 176, 132)
	# Removed: ft.texture = at
	ft.texture = load("res://assets/art/face_hero.png")   # Modified: 그래픽 개편 — 새 용사 얼굴
	ft.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
	ft.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ft.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ft.custom_minimum_size = Vector2(48, 36)
	face.add_child(ft)
	ft.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.mouse_filter = Control.MOUSE_FILTER_STOP
	face.gui_input.connect(func(ev: InputEvent):   # Added: C-54 — 초상화를 누르면 캐릭터 정보 (장르 공통)
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_show_cp_detail())
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 0)
	topbar.add_child(pv)
	profile_name = Label.new()
	profile_name.add_theme_font_size_override("font_size", 18)
	profile_name.add_theme_color_override("font_color", UiTheme.GOLD)
	profile_name.mouse_filter = Control.MOUSE_FILTER_STOP   # Added: 이름 눌러 닉네임 바꾸기
	profile_name.tooltip_text = "눌러서 이름 바꾸기"
	profile_name.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_rename())
	pv.add_child(profile_name)
	exp_bar = ProgressBar.new()   # Added: 경험치 막대 (이름 아래 얇게)
	exp_bar.custom_minimum_size = Vector2(170, 6)
	exp_bar.show_percentage = false
	exp_bar.max_value = 1.0
	# Removed: var eb_fill := StyleBoxFlat.new(); eb_fill.bg_color = Color("6cd96c")
	var eb_fill := UiTheme.bar_fill(Color("6cd96c"), 4)   # Modified: C-427
	exp_bar.add_theme_stylebox_override("fill", eb_fill)
	pv.add_child(exp_bar)
	top = Label.new()
	top.add_theme_font_size_override("font_size", 14)   # Modified: 출시 폴리싱 — 13 → 14 (ui_audit 작은 글자) / 18 → 13, 프로필 아랫줄
	top.add_theme_color_override("font_color", UiTheme.TEXT_DIM)   # Modified: 금색 → 흐린 글자
	pv.add_child(top)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(sp)
	chip_gold = UiTheme.chip(topbar, "res://assets/icons/cur_gold.png")
	gold_rate = Label.new()   # Added: 분당 골드 (방치 효율)
	gold_rate.add_theme_font_size_override("font_size", 14)   # Modified: 출시 폴리싱 — 12 → 14 (ui_audit 작은 글자)
	gold_rate.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
	chip_gold.get_parent().add_child(gold_rate)
	chip_gem = UiTheme.chip(topbar, "res://assets/icons/cur_gem.png")
	chip_stone = UiTheme.chip(topbar, "res://assets/icons/cur_stone.png")
	chip_won = UiTheme.chip(topbar, "res://assets/icons/cur_won.png")
	chip_won.get_parent().get_parent().visible = false   # Added: 재설계 — V₩(치트 충전 화폐) 칩 숨김
	# Modified: 하단 탭 바 → 메인 화면(전투+메뉴 버튼) / 페이지 화면(뒤로 버튼 + 내용) 전환 방식 (다른 방치형 RPG처럼 메뉴를 누르면 새 페이지가 열림)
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
	# _btn(head, "◀ 뒤로", func(): _close_page())   # Removed: 아래 패널 방식이라 오른쪽 닫기 버튼으로
	page_icon = TextureRect.new()   # Added: 전체 화면 메뉴 제목 옆에 그 메뉴 아이콘
	page_icon.custom_minimum_size = Vector2(46, 46)   # Modified: C-549 — 그림 크기가 화면마다 달라(46 · 54) 메뉴를 옮길 때 아래 내용이 6px 들썩이던 것 (32)
	page_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	page_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(page_icon)
	page_title = Label.new()
	page_title.add_theme_font_size_override("font_size", 22)
	page_title.add_theme_color_override("font_color", UiTheme.GOLD)
	head.add_child(page_title)
	get_window().window_input.connect(func(_ev): _touch_ms = Time.get_ticks_msec())   # Added: C-549 — 자동 절전
	page_toast = Label.new()   # 강화 성공 같은 알림 (전투 화면이 가려져 있을 때)
	page_toast.add_theme_color_override("font_color", UiTheme.GOLD)
	page_toast.add_theme_font_size_override("font_size", 18)
	head.add_child(page_toast)
	page_toast.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Added: C-246 — 긴 알림이 화면 전체를 옆으로 밀어내던 것 → 남는 자리만 쓰고 넘치면 줄임
	page_toast.clip_text = true
	page_toast.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var ptm := StyleBoxEmpty.new()   # Added: C-544 — 알림이 제목의 일부로 읽히던 것("모험 용사 Lv.30 …") → 전투 화면 알림과 같은 둥근 테두리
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
		var ptw := page_toast.get_theme_font("font").get_string_size(page_toast.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		ptb.position = Vector2(8, page_toast.size.y / 2.0 - 18.0)
		ptb.size = Vector2(minf(ptw + 28.0, page_toast.size.x - 8.0), 36))
	# Removed: var hsp := Control.new()   # Added: 닫기 버튼을 오른쪽 끝으로
	# Removed: hsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Removed: head.add_child(hsp)
	# Removed: pkg_head_btn = _btn(head, "🎁 패키지", func(): _menu_packages())   # Added: 재설계 — 모든 메뉴에 그 메뉴용 패키지
	# Removed: pkg_head_btn = _btn(head, "패키지", func(): _menu_packages())   # Added: 재설계 — 모든 메뉴에 그 메뉴용 패키지   # Modified: C-24 — 글 줄임
	pkg_head_btn = _btn(head, "패키지", func(): _vip_popup() if page_title.text == "상점" else _menu_packages())   # Modified: C-189 — 상점에서는 VIP
	# Removed: pkg_head_btn.modulate = UiTheme.GOLD.lightened(0.3)
	# Removed: _hl(pkg_head_btn, true)

	for hb in [btn_promote, btn_prestige]:   # Added: C-39 — 혼자 한 줄을 차지해 강화 목록을 밀어내던 것 → 성장 제목 줄 안으로
		hb.reparent(head)
		head.move_child(hb, pkg_head_btn.get_index())
	page_big_btn = _btn(head, "크게", func():   # Added: C-78 — 목록이 두 줄만 보이던 것
		page_big = not page_big
		_cfg_save("view", "page_big", page_big)   # Added: C-120 — 다음에 켤 때도 고른 크기로
		_layout_page(true))
	# Removed: page_close_btn = _btn(head, "✕ 닫기", func(): _close_page())   # Modified: 변수로 (기본 탭 성장에선 숨김)
	page_close_btn = _btn(head, "", func(): _close_page())   # Modified: C-204 — 글 → 그림 / 변수로 (기본 탭 성장에선 숨김)
	for hb2 in [page_big_btn, page_close_btn]:
		hb2.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hb2.custom_minimum_size.x = 52
	tabs = TabContainer.new()
	tabs.tabs_visible = false   # Modified: 탭 바는 숨기고 메뉴 버튼으로 페이지를 연다
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# Removed: page_area.add_child(tabs)   # C-508 — 아래에서 다 만든 뒤 붙임
	_build_summon()
	_build_growth()
	# Removed: 훈련소 탭 삭제 (골드는 강화 레벨·마일스톤으로 사용)
	_build_dungeons()   # Added: 던전 탭 (재화 던전 3종)
	_build_enhance()   # Added: 강화 탭 (시스템 5종 × 레벨·각성·초월)
	_build_options()   # Added: 옵션 탭 (전용 장비·옵션 3칸)
	_build_shop()
	_build_traits()
	_build_cheat()
	_build_daily()
	_build_ach()
	# Removed: _build_league()   # P-26
	_build_pass()
	_build_contents()
	_build_codex()
	_build_info()   # Added: 정보 탭 (확률 공개)
	# Removed: _build_owned()   # Added: 보유 장비·스킬·동료·펫·유물 목록 — 비판 평가 C-8: 옛 15등급 이름 글 목록이라 도감·장비 화면(그림 격자)과 이름이 달라 헷갈림
	_build_report()
	_build_settings()
	# Removed: _build_guild()   # Added: 길드   # P-25
	_build_system_pages()   # Added: 장비·스킬·동료·펫·유물 전용 페이지
	_wrap_tabs_scroll()   # Added: 긴 탭은 스크롤
	_build_groups()   # Added: 비슷한 페이지를 한 메뉴로 묶음 (모험·미션·기록·일괄)
	page_area.add_child(tabs)   # Modified: C-508 — 화면에 붙인 채 만들면 칸을 옮길 때마다 테마를 다시 돌려 켜는 시간이 늘던 것
	_fit_portrait(tabs)   # Added: 세로 화면(720) — 가로 1280 기준으로 만든 긴 글을 줄바꿈
	_build_menu()   # Added: 메인 화면 메뉴 버튼 격자
	_open_page.call_deferred(HOME_PAGE)   # Added: 시작하면 아래 패널에 기본 탭(성장)
	var was := []   # Added: C-408
	# Removed: if game.load_from(SAVE_PATH):
	if game.load_from(SAVE_PATH, func(): was.append_array(_purse())):   # Modified: C-408   # Added: 시작할 때 이어하기
		if game.loops > 0:   # Added: C-33 — 환생한 뒤엔 1레벨이 +0.01% 라 하나씩 누를 일이 없음 → [최대]로 시작
			grow_mult_btns[-1].pressed.emit()
		if game.offline_msg != "":   # Added: 오프라인 보상 팝업 (장르 공통 '자리 비운 동안' 카드)
			# Removed: var od := _offline_popup()   # Modified: 함수로 분리 (캡처 점검용)
			# Removed: var od := _offline_popup(_swept(was))
			_offline_popup(_swept(was))   # Modified: C-609   # Modified: C-408 — 날이 바뀌며 소탕한 보상도
			if Daily.attend_ready(game):   # Added: 접속 보상 창을 닫으면 출석판이 이어서 뜸
				# Removed: od.visibility_changed.connect(func(): if not od.visible: _attend_popup(), CONNECT_ONE_SHOT)
				_attend_wait = true   # Modified: C-609 — 닫히는 순간 패키지 창과 출석 창이 겹쳐 열리던 것 → _check_offers 가 출석, 패키지 차례로 하나씩
				# Removed: od.visibility_changed.connect(func(): if not od.visible: _attend_popup.call_deferred(), CONNECT_ONE_SHOT)   # Modified: 닫히는 중인 창이 아직 독점 창이라 한 프레임 뒤에 띄움
		elif Daily.attend_ready(game):
			# Removed: _attend_popup()   # Added: 하루 첫 접속 출석판
			if game.quest_idx > 1 or game.loops > 0:
				_attend_popup()
			else:
				_attend_wait = true   # Modified: C-151 — 새 게임은 첫 소환까지 마친 뒤에 (3초 만에 화면을 가리던 것)
	game.batch_cheat = false   # Added: 치트는 게임 밖 요소 — 예전 세이브에 켜져 있어도 게임 안에서는 치트 자동(충전·하루 종료)을 끔
	game.auto_cheat_days = false
	_start_bgm()   # Added: 배경 음악
	_ready_done = true   # Added: 불러오기까지 끝나야 자동 저장 허용
	_refresh()


func _swept(was: Array) -> Array:   # Added: C-408 — 지난 날 소탕으로 늘어난 것 (방치 보상 몫은 뺌)
	var out := []
	var now := _purse()
	for i in range(mini(was.size(), now.size())):
		var k: String = now[i][0][0]
		var d: float = now[i][1] - was[i][1] - (game.offline_gold if k == "cur_gold" else game.offline_gems if k == "cur_gem" else game.offline_items[2] if k == "rune" else 0.0)   # Modified: C-428
		if d >= 1.0 and k in ["cur_stone", "cur_gem", "cur_gold", "rune"]:   # 재료 열 가지까지 다 적지 않음
			out.append([now[i][0], d])
	return out


# Removed: func _offline_popup() -> ConfirmationDialog:
func _offline_popup(swept := []) -> ConfirmationDialog:   # Modified: C-408
		var dlg := ConfirmationDialog.new()   # Modified: [받기] / [2배 받기] (상용 접속 보상 창)
		# Removed: dlg.title = "돌아오신 것을 환영합니다"
		dlg.title = "방치 보상"   # Modified: C-308 — 틀에 박힌 인사말
		var sp: Array = game.offline_span   # Added: 방치 한도 막대 (상용 공통 "최대 ○시간 중")
		var fill := int(round(10.0 * float(sp[0]) / maxf(float(sp[1]), 1.0)))
		# Removed: var gauge := "■".repeat(fill) + "□".repeat(10 - fill) + "  최대 …"
		# Removed: var gauge := "최대 %d시간 중 %d시간 %d분" % [int(float(sp[1]) / 3600.0), int(float(sp[0]) / 3600.0), int(fmod(float(sp[0]), 3600.0) / 60.0)]
		# Removed: var gauge := "최대 %d시간 중 %d시간 %d분" % [int(float(sp[1]) / 3600.0), int(float(sp[0]) / 3600.0), int(fmod(float(sp[0]), 3600.0) / 60.0)]
		# Removed: var gauge := "%d시간 %d분 / %d시간" % [int(float(sp[0]) / 3600.0), int(fmod(float(sp[0]), 3600.0) / 60.0), int(float(sp[1]) / 3600.0)]   # Modified: C-308 — 글 줄임
		var gauge := "%s / %d시간" % [PlayerGame.fmt_time(float(sp[0])), int(float(sp[1]) / 3600.0)]   # Modified: C-347
		if fill >= 10:   # Modified: C-65 — "최대 18시간 중 18시간 43분" 처럼 앞뒤가 안 맞던 것
			# Removed: gauge = "%d시간 %d분" % [int(float(sp[0]) / 3600.0), int(fmod(float(sp[0]), 3600.0) / 60.0)]
			gauge = PlayerGame.fmt_time(float(sp[0]))   # Modified: C-347
		if fill >= 10:
			# Removed: gauge += "\n방치 한도를 꽉 채웠어요! (VIP·옵션으로 한도가 늘어납니다)"
			gauge += "   방치 한도 도달"   # Modified: C-435 — 두 줄 → 한 줄 / C-24 — 글 줄임
		# Removed: dlg.dialog_text = game.offline_msg + "\n\n" + gauge + "\n\n%s 님은 쉬지 않고 사냥했습니다." % game.nick
		var ovb := VBoxContainer.new()   # Modified: 받은 골드를 아이콘 카드로 크게 + 아래에 요약·한도 막대 (구매 완료 창과 같은 모양)
		dlg.add_child(ovb)
		var opic := Control.new()   # Added: C-105 — 매번 처음 보는 창이 허전하던 것: 기다린 동료·용사·펫 (보상 칸 위)
		# Removed: opic.custom_minimum_size = Vector2(560, 210)
		opic.custom_minimum_size = Vector2(600, 240)   # Modified: C-174 — 출석 창과 같은 크기
		opic.clip_contents = true
		opic.draw.connect(func(): _team_draw(opic, opic.size))
		ovb.add_child(opic)
		# Removed: var ocv := _card(ovb)
		# Removed: ocv.get_parent().size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		# Removed: ocv.custom_minimum_size = Vector2(160, 0)
		# Removed: if ResourceLoader.exists("res://assets/icons/cur_gold.png"):
			# Removed: var oic := TextureRect.new()
			# Removed: oic.texture = UiTheme.icon("res://assets/icons/cur_gold.png")   # Modified: 그래픽 개편
			# Removed: oic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			# Removed: oic.custom_minimum_size = Vector2(0, 36)
			# Removed: ocv.add_child(oic)
		# Removed: var ogl := Label.new()
		# Removed: ogl.text = "골드 +%s" % NumFmt.korean(game.offline_gold)
		# Removed: if game.offline_gems > 0.0:   # Added: 루프 13회차 — 다이아도
			# Removed: ogl.text += "\n다이아 +%s" % NumFmt.korean(game.offline_gems)
		# Removed: ogl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Removed: ogl.add_theme_color_override("font_color", UiTheme.GOLD)
		# Removed: ogl.add_theme_font_size_override("font_size", 20)
		# Removed: ocv.add_child(ogl)
		# Removed: var oit := [[["cur_gold"], game.offline_gold]]   # Modified: C-32 — 보상 칸 공용
		# Removed: if game.offline_gems > 0.0:
			# Removed: oit.append([["cur_gem"], game.offline_gems])
		var own := Ads.skip(game)   # Added: C-390 — 광고 제거를 샀으면 늘 2배: [받기]나 X 를 누르면 절반을 놓치던 것
		var om := 2.0 if own else 1.0
		var oit := [[["cur_gold"], game.offline_gold * om]]   # Modified: C-390 / C-32 — 보상 칸 공용
		if game.offline_gems > 0.0:
			oit.append([["cur_gem"], game.offline_gems * om])
		oit.append_array(game.idle_cards(game.offline_items, om))   # Added: C-428
		if own:
			game.double_offline()
		# Removed: _gain_cards(ovb, oit)
		_gain_cards(ovb, oit, 84)   # Modified: C-174 — 받은 양이 작게 묻히던 것
		var obar := ProgressBar.new()   # Added: C-15 — 네모 글자 게이지 → 막대
		obar.max_value = 1.0
		obar.step = 0.001
		obar.value = float(sp[0]) / maxf(float(sp[1]), 1.0)
		obar.show_percentage = false
		obar.custom_minimum_size = Vector2(0, 18)
		ovb.add_child(obar)
		var otl := Label.new()
		# Removed: otl.text = game.offline_msg + "\n\n" + gauge + "\n\n%s 님은 쉬지 않고 사냥했습니다." % game.nick
		otl.text = gauge   # Modified: C-24 — 글 줄임
		otl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # Added: 루프 35회차 — 알림 줄이 길어져 팝업이 화면보다 넓어지던 것
		otl.custom_minimum_size = Vector2(560, 0)
		otl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Added: C-15
		ovb.add_child(otl)
		if not swept.is_empty():   # Added: C-408 — 말없이 들어오던 지난 날 소탕 보상
			var swl := Label.new()
			swl.text = "던전 소탕"
			swl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			swl.add_theme_color_override("font_color", UiTheme.GOLD)
			ovb.add_child(swl)
			_gain_cards(ovb, swept, 40)
		dlg.cancel_button_text = "받기"
		# Removed: dlg.ok_button_text = "2배 받기" + ("" if game.owned.get("ad_remove", false) else " (광고 보기)")
		# Removed: dlg.ok_button_text = "2배 받기" if game.owned.get("ad_remove", false) else "광고 보고 2배 ▶"
		dlg.ok_button_text = "받기" if own else "광고 보고 2배 ▶"   # Modified: C-390
		dlg.get_cancel_button().visible = not own   # Added: C-390   # Modified: C-174 — 출석 창과 같은 이름
		dlg.confirmed.connect(func():
			# Removed: var ogems: float = game.offline_gems   # Added: 다이아도 2배 알림
			# Removed: var add := game.double_offline()
			# Removed: battle_view.flash("골드 +%s%s (2배!)" % [NumFmt.korean(add), " · 다이아 +%s" % NumFmt.korean(ogems) if ogems > 0.0 else ""])
			if own:   # Added: C-390 — 이미 2배로 들어옴
				_sfx("reward")   # Modified: C-614 ("enhance")
				return
			var o2: Array = [[["cur_gold"], game.offline_gold * 2.0], [["cur_gem"], game.offline_gems * 2.0]].filter(func(x): return x[1] > 0.0)   # Modified: C-130 — 글 → 보상 창
			o2.append_array(game.idle_cards(game.offline_items, 2.0))   # Added: C-428
			game.double_offline()
			_gain_popup.call_deferred("2배 보상", o2)
			# Removed: _sfx("enhance")   # C-614 — 보상 창 소리와 겹치던 것
			_refresh())
		add_child(dlg)
		dlg.popup_centered()
		return dlg


# Added: 강화 반응 — 실제로 오른 만큼(n>0)만 그 줄을 초록으로 번쩍 후 원래 색 (상용 공통)
func _flash_if(c: CanvasItem, n: int) -> void:
	if n <= 0:
		return
	c.modulate = Color(0.5, 1.6, 0.5)
	create_tween().tween_property(c, "modulate", Color.WHITE, 0.35)


# Added: 꾹 누르기 연속 실행 — 0.4초 누르고 있으면 0.08초마다 다시 누름 (상용 공통 "꾹 눌러 연속 강화")
# Added: C-28 — 지금 누를 만한 버튼은 금색 버튼으로 (파란 버튼에 금색을 곱해 탁한 녹색이 되던 것 대신)
func _gold_ok(d: AcceptDialog) -> void:   # Added: C-32 — [닫기]·[확인]뿐인 창은 그대로, 덧붙인 버튼(다시 소환·모두 받기 …)이 있으면 그 버튼
	if d.has_meta("warn"):   # Added: C-239 — 되돌릴 수 없는 일은 금색으로 권하지 않음
		return
	var pick := d.get_ok_button()
	if d.ok_button_text in ["닫기", "확인", "나중에"]:
		# Removed: var more := pick.get_parent().get_children().filter(func(x): return x is Button and x != pick and x.visible and not x.disabled and not (d is ConfirmationDialog and x == d.get_cancel_button()))
		var more := pick.get_parent().get_children().filter(func(x): return x is Button and x != pick and x.visible and not x.disabled and not x.has_meta("plain") and not (d is ConfirmationDialog and x == d.get_cancel_button()))   # Modified: C-234 — plain: 권하지 않는 버튼
		if more.is_empty() and d.ok_button_text != "확인":
			return
		if not more.is_empty():
			pick = more[-1]
	_hl(pick, true)


# Added: C-212 — 안에 띄운 창은 720 기준 크기로 그린 뒤 화면 비율로 늘이거나 줄여 흐려짐 → 처음부터 실제 화면 크기로 그림 (입력 좌표는 그대로)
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


# Added: C-214 — 값 단추의 그림이 왼쪽 끝에, 글자는 가운데에 따로 놀던 것 → 그림을 글자 바로 앞에 그림 (둘을 합쳐 가운데)
const HUG := ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color", "icon_focus_color", "icon_disabled_color"]


func _hug(b: Button) -> void:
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
	var tw := b.get_theme_font("font").get_multiline_string_size(b.text, HORIZONTAL_ALIGNMENT_CENTER, -1, b.get_theme_font_size("font_size")).x
	var x := sb.get_margin(SIDE_LEFT) + maxf(0.0, (b.size.x - sb.get_minimum_size().x - isz.x - b.get_theme_constant("h_separation") - tw) / 2.0)
	var y := sb.get_margin(SIDE_TOP) + (b.size.y - sb.get_minimum_size().y - isz.y) / 2.0
	b.draw_texture_rect(b.icon, Rect2(Vector2(x, y), isz), false, Color(1, 1, 1, 0.45) if b.disabled else Color.WHITE)


func _hl(b: Button, on: bool) -> void:
	if b.get_meta("hl", false) == on:
		return
	b.set_meta("hl", on)
	if on:   # 금색 위의 금색 글자는 안 읽힘
		b.add_theme_color_override("font_color", Color.WHITE)
	else:
		b.remove_theme_color_override("font_color")
	for st in ["normal", "hover"]:
		if on:
			b.add_theme_stylebox_override(st, UiTheme.tex("btn_gold"))
		else:
			b.remove_theme_stylebox_override(st)


func _maxed(b: Button, on: bool) -> void:   # Added: C-252 — 끝까지 올린 칸은 금테 (재료가 모자란 회색 칸과 구별)
	if b.get_meta("mx", false) == on:
		return
	b.set_meta("mx", on)
	if on:
		b.add_theme_stylebox_override("disabled", UiTheme.box(Color("3a2a5c"), UiTheme.GOLD, 12, 2))
		b.add_theme_color_override("font_disabled_color", UiTheme.GOLD)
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
		if b.disabled:   # Added: C-9 — 누르는 도중 골드가 떨어져 꺼지면 button_up 이 안 올 수 있어 여기서 멈춤
			t.stop()
			return
		if t.wait_time > 0.1:
			t.start(0.08)
		b.pressed.emit())


# Added: C-509 — 멈춘 그림 한 장이던 엔딩: 지나온 열 월드와 보스가 스쳐 가고(누르면 건너뜀), 일행이 하나씩 나타나며 꽃잎이 날림
func _ending_show(row: Control, info: Control) -> void:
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
	for c in row.get_children():
		c.modulate.a = 0.0
		tw.tween_property(c, "modulate:a", 1.0, 0.35)
	info.modulate.a = 0.0
	tw.tween_property(info, "modulate:a", 1.0, 0.5)
	past.gui_input.connect(func(e: InputEvent): if e is InputEventMouseButton and e.pressed: tw.custom_step(60.0))


func _ending_on() -> void:   # Added: C-51 — 엔딩: 평화를 되찾은 초원에 용사와 함께 싸운 동료, 기록 셋
	ending_layer = TextureRect.new()
	ending_layer.texture = UiTheme.backdrop(1)
	ending_layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ending_layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ending_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	ending_layer.mouse_filter = Control.MOUSE_FILTER_STOP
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
	cast.insert(cast.size() / 2, UiTheme.sprite("hero"))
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
		p.custom_minimum_size.x = 165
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
	ok.add_theme_font_size_override("font_size", 26)   # Added: C-509
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hl(ok, true)
	_ending_show(row, b)   # Added: C-509
	ending_layer.modulate.a = 0.0
	create_tween().tween_property(ending_layer, "modulate:a", 1.0, 1.0)
	_sfx("world")


# Added: 절전(방치) 모드 — 검은 화면에 경과 시간·획득 골드·스테이지. 아무 데나 누르면 해제 (상용 공통)
func _sleep_on() -> void:
	if sleep_layer == null:
		sleep_layer = ColorRect.new()
		sleep_layer.color = Color(0, 0, 0, 1.0)
		sleep_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		# Removed: sleep_layer.gui_input.connect(func(ev):
		# Removed: 	if ev is InputEventMouseButton and ev.pressed:
		# Removed: 		sleep_layer.visible = false
		# Removed: 		_refresh())
		sleep_label = Label.new()
		sleep_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		sleep_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sleep_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sleep_label.add_theme_font_size_override("font_size", 22)
		sleep_label.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
		sleep_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Removed: sleep_layer.add_child(sleep_label)
		var sbox := VBoxContainer.new()   # Modified: C-64 — 글자만 있던 화면에 용사 그림과 얻은 것 그림
		sbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		sbox.alignment = BoxContainer.ALIGNMENT_CENTER
		sbox.add_theme_constant_override("separation", 14)
		sbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sleep_layer.add_child(sbox)
		# Removed: var shero := TextureRect.new()
		var shero := _hero_pic(Vector2(0, 300), 2.0)   # Modified: C-77 — 산 외형 그대로
		# Removed: shero.texture = UiTheme.sprite("hero")
		# Removed: shero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		# Removed: shero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		# Removed: shero.custom_minimum_size.y = 200
		shero.modulate = Color(0.55, 0.55, 0.65)
		shero.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sbox.add_child(shero)
		sleep_clock = sleep_label.duplicate()   # Added: C-34 — 큰 시계
		# Removed: sleep_clock.offset_bottom = -330.0
		# Removed: var shint: Label = sleep_label.duplicate()   # Added: C-64
		# Removed: shint.text = "화면을 누르면 해제"
		var shint: Label = sleep_label.duplicate()   # Modified: C-596
		shint.text = "밀어서 해제"
		shint.offset_top = 1000.0
		shint.modulate.a = 0.6
		sleep_layer.add_child(shint)
		var from := [Vector2.INF]
		sleep_layer.gui_input.connect(func(ev):   # Modified: C-596 — 스치기만 해도 풀리던 것 → 밀어서 해제 (장르 공통)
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
		# Removed: sleep_layer.add_child(sleep_clock)
		sbox.add_child(sleep_clock)   # Modified: C-64
		sbox.add_child(sleep_label)
		sleep_gain = HBoxContainer.new()
		sleep_gain.alignment = BoxContainer.ALIGNMENT_CENTER
		sleep_gain.add_theme_constant_override("separation", 24)
		sleep_gain.custom_minimum_size.y = 40
		sleep_gain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sbox.add_child(sleep_gain)
		sleep_layer.visible = false
		sleep_layer.visibility_changed.connect(func():   # Added: C-324 — 검은 화면 뒤에서 전투를 계속 그려 오히려 더 돌던 것 → 가려진 화면은 쉬고 초당 10프레임
			(battle_view.get_parent() as Control).visible = not _sleeping()
			side_bg.self_modulate = Color.BLACK if _sleeping() else Color.WHITE   # Added: C-424 — 양옆도 끔
			_sleep_got()   # Added: C-630
			_fps())
		add_child(sleep_layer)
	# Removed: _sleep_start = [Time.get_ticks_msec() / 1000.0, game.gold, game.best]
	_sleep_start = [Time.get_ticks_msec() / 1000.0, _purse(), game.g]   # Modified: C-64
	sleep_layer.visible = true
	move_child(sleep_layer, -1)
	_sleep_text()


const SLIDE := 180.0   # Added: C-596 — 이만큼 밀면 절전이 풀림
const AUTO_SLEEP := 300.0   # Added: C-549 — 이만큼(초) 아무것도 누르지 않으면 절전
var _touch_ms := 0


func _sleep_tick() -> void:   # 창이 떠 있는 동안은 창을 볼 수 있게 두고, 닫은 뒤부터 다시 셈
	if _sleeping() or ending_layer != null or _modal_open():
		_touch_ms = Time.get_ticks_msec()
	elif view_opt["sleep"] and Time.get_ticks_msec() - _touch_ms >= AUTO_SLEEP * 1000.0:
		_sleep_on()


func _sleeping() -> bool:   # Added: C-324
	return sleep_layer != null and sleep_layer.visible


func _sleep_text() -> void:
	var sec := Time.get_ticks_msec() / 1000.0 - float(_sleep_start[0])
	# Removed: sleep_label.text = "절전 모드\n\n방치 시간  %d분 %02d초\n획득 골드  +%s\n스테이지  %s  (최고 +%d)\n\n화면을 누르면 돌아갑니다" % [
		# Removed: int(sec / 60.0), int(sec) % 60, NumFmt.korean(maxf(0.0, game.gold - float(_sleep_start[1]))), Formulas.label(game.g), game.best - int(_sleep_start[2])]
	sleep_clock.text = Time.get_time_string_from_system().left(5)   # Modified: C-34 — 큰 시계 + 숫자 세 줄만
	(sleep_clock.get_parent() as Control).position = Vector2(cos(floorf(sec / 60.0) * 2.4) * 60.0, sin(floorf(sec / 60.0) * 2.4) * 140.0 - 40.0)   # Added: C-596 — 밤새 같은 자리에 떠 있어 화면에 자국이 남지 않게 1분마다 옮김
	# Removed: sleep_label.text = "%s\n골드 +%s\n%d:%02d:%02d\n\n\n화면을 누르면 해제" % [
	# Removed: Formulas.label(game.g), NumFmt.korean(maxf(0.0, game.gold - float(_sleep_start[1]))), int(sec / 3600.0), int(sec / 60.0) % 60, int(sec) % 60]
	var s0: int = _sleep_start[2]   # Modified: C-64
	sleep_label.text = "%s\n%d:%02d:%02d" % [Formulas.label(game.g) if game.g <= s0 else "%s ▶ %s" % [Formulas.label(s0), Formulas.label(game.g)], int(sec / 3600.0), int(sec / 60.0) % 60, int(sec) % 60]
	_chips(sleep_gain, _slept().slice(0, 5), 34)


func _slept() -> Array:   # Modified: C-630 — _sleep_text 에서 떼어 냄
	var now := _purse()
	var got: Array = []
	for i in range(now.size()):
		if now[i][0][0] != "stat_0" and now[i][1] - _sleep_start[1][i][1] >= 1.0:
			got.append([now[i][0], now[i][1] - _sleep_start[1][i][1]])
	return got


const SLEEP_SHOW := 600.0   # 이만큼(초) 넘게 절전했으면 풀 때 보상 창


func _sleep_got() -> void:   # Added: C-630 — 밤새 켜 둔 뒤 절전을 풀면 얻은 것(자정 소탕 포함)이 말없이 사라지던 것 → 보상 창 (장르 공통)
	if _sleeping() or not _sleep_start[1] is Array:
		return
	if Time.get_ticks_msec() / 1000.0 - float(_sleep_start[0]) >= SLEEP_SHOW:
		var got := _slept()
		game.idle_news = 0.0   # 이 창에 들어 있음
		if not got.is_empty():
			_gain_popup("절전 보상", got)
	_sleep_start = [0.0, 0.0, 0]


func _left_text(fmt: String, left: int) -> String:   # Added: C-293 — 하루 횟수를 다 쓰면 언제 다시 되는지
	return fmt % left if left > 0 else "내일 다시"


func _wheel() -> void:   # Added: 행운 룰렛 — 보상은 먼저 지급, 칸 강조가 돌다가 당첨 칸에 멈춤 (Modified: 주간 행운 룰렛 spin_roulette 에 연결)
	# Removed: var got := Daily.spin_roulette(game)
	# Removed: if got < 0.0:
		# Removed: return
	# Removed: var base := got - Daily.ROULETTE_BOX if got > Daily.ROULETTE_GEMS.max() else got   # 완주 상자 몫을 뺀 칸 값
	# Removed: var hit: int = Daily.ROULETTE_GEMS.find(base)
	# Removed: roulette_msg = "  → 다이아 +%d" % got
	# Removed: _refresh()
	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "행운 룰렛"
	dlg.title = "룰렛   %d일 남음" % Daily.week_days_left(game)   # Modified: C-372 — 주마다 판이 초기화되는데 남은 날이 어디에도 없던 것
	# Removed: dlg.title = "룰렛"   # Modified: C-315 — 이벤트 화면·보상 창과 같은 이름
	# Removed: dlg.ok_button_text = "확인"
	# Removed: # Removed: 	var grid := GridContainer.new()
	# Removed: # Removed: 	grid.columns = 4
	# Removed: # Removed: 	dlg.add_child(grid)
	# Removed: # Removed: 	var cells: Array = []
	# Removed: # Removed: 	for w in Daily.ROULETTE_GEMS:   # Modified: WHEEL → ROULETTE_GEMS
	# Removed: # Removed: 		var c := Button.new()
	# Removed: # Removed: 		# Removed: c.text = "💎\n%s" % NumFmt.korean(w)
	# Removed: # Removed: 		c.text = NumFmt.korean(w)   # Modified: C-15 — 작은 이모지 → 다이아 그림
	# Removed: # Removed: 		c.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 40)
	# Removed: # Removed: 		c.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Removed: # Removed: 		c.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	# Removed: # Removed: 		c.custom_minimum_size = Vector2(110, 84)   # Modified: C-15 — 90x64
	# Removed: # Removed: 		c.focus_mode = Control.FOCUS_NONE
	# Removed: # Removed: 		grid.add_child(c)
	# Removed: # Removed: 		cells.append(c)
	# Removed: # Removed: 	var steps: int = Daily.ROULETTE_GEMS.size() * 3 + hit
	# Removed: # Removed: 	var tw := dlg.create_tween()
	# Removed: # Removed: 	tw.tween_method(func(x: float):
	# Removed: # Removed: 		for k in range(cells.size()):
	# Removed: # Removed: 			cells[k].modulate = UiTheme.GOLD if k == int(x) % cells.size() else Color(0.6, 0.6, 0.6), 0.0, float(steps), 2.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	# Removed: # Removed: 	tw.tween_callback(func():
	# Removed: # Removed: 		_sfx("enhance")
	# Removed: # Removed: 		battle_view.flash(("룰렛 당첨!  다이아 +%s" % NumFmt.korean(got)) + ("  (완주 상자 포함)" if got > base else "")))
	dlg.ok_button_text = "닫기"   # Modified: C-159 — 카드를 누르자마자 횟수를 쓰던 것 → 창 안의 [돌리기]
	dlg.get_ok_button().hide()   # Added: C-212 — 닫기는 오른쪽 위 X 하나로
	# Added: C-90 — 4+3 칸짜리 표 → 돌아가는 돌림판
	var n := Daily.ROULETTE.size()   # Modified: C-460
	var gifts: Array = Daily.ROULETTE.map(func(it): return Daily.gift(game, it))   # Added: C-460
	# Removed: var ord: Array = range(0, n, 2) + range(1, n, 2)   # 같은 값이 나란히 오지 않게 섞음   # C-460 — 표가 이미 번갈아 있음
	# Removed: var kinds — C-460
	# Removed: var pal := [Color("3f6fd8"), Color("7a4fd0"), Color("2f9e8f"), Color("d9682f"), Color("e0a91f"), Color("d04f8a")]
	var pal := [Color("2f5fc4"), Color("6a3fc0"), Color("1f8f80"), Color("c9562a"), Color("c98f1a"), Color("c03f7c"), Color("3c8f3f"), Color("b8323c")]   # Modified: C-591 — 여덟 칸이 모두 다른 색
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	dlg.add_child(vb)
	var wh := Control.new()
	wh.custom_minimum_size = Vector2(420, 430)
	vb.add_child(wh)
	var res := Label.new()
	res.text = " "
	res.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	res.add_theme_font_size_override("font_size", 30)
	res.add_theme_color_override("font_color", UiTheme.GOLD)
	vb.add_child(res)
	res.visible = false   # Added: C-240 — 바로 뜨는 보상 창과 같은 말이고, 돌리기 전에는 빈 줄이던 것
	var gem := UiTheme.icon("res://assets/icons/cur_gem.png", 52)
	var arc := TAU / n
	# Removed: var rot := [0.0]
	var rot := [-arc / 2.0]   # Modified: C-591 — 바늘이 칸 경계가 아니라 칸 가운데를 가리키며 시작
	wh.draw.connect(func():
		var m := Vector2(wh.size.x / 2.0, 222.0)
		wh.draw_circle(m, 200.0, Color("6b4312"))
		wh.draw_circle(m, 194.0, UiTheme.GOLD)
		for k in range(n):
			var a0: float = rot[0] - PI / 2.0 + arc * k
			var pts := PackedVector2Array([m])
			for q in range(13):
				pts.append(m + Vector2.from_angle(a0 + arc * q / 12.0) * 180.0)
			var v: float = gifts[k][1]   # Modified: C-460
			# Removed: wh.draw_colored_polygon(pts, pal[k % pal.size()])
			var pc: Color = pal[k % pal.size()]   # Modified: C-591 — 단색 → 가운데는 어둡고 바깥은 밝게, 칸 양옆은 그늘
			var pcs := PackedColorArray([pc.darkened(0.6)])
			for q in range(13):
				pcs.append(pc.lightened(0.22 * sin(PI * q / 12.0)).darkened(0.18 * absf(q - 6.0) / 6.0))
			wh.draw_polygon(pts, pcs)
			wh.draw_line(m, pts[1], Color(1, 0.93, 0.7), 3.0, true)
			# Removed: wh.draw_set_transform(m, a0 + arc / 2.0 + PI / 2.0)
			wh.draw_set_transform(m + Vector2.from_angle(a0 + arc / 2.0) * 124.0)   # Modified: C-591 — 아래쪽 숫자가 거꾸로 서고 칸 밖으로 나가던 것 → 늘 바로 섬
			wh.draw_texture_rect(UiTheme.icon("res://assets/icons/%s.png" % gifts[k][0], 52) if gifts[k][0] != "cur_gem" else _rw_icon(v, 52), Rect2(-29, -40, 58, 58), false)   # Modified: C-591 / C-460
			var fnt := wh.get_theme_default_font()
			wh.draw_string_outline(fnt, Vector2(-50, 32), _amt(v), HORIZONTAL_ALIGNMENT_CENTER, 100, 22 if gifts[k][0] == "cur_gold" else 26, 8, Color(0.05, 0.05, 0.15))
			wh.draw_string(fnt, Vector2(-50, 32), _amt(v), HORIZONTAL_ALIGNMENT_CENTER, 100, 22 if gifts[k][0] == "cur_gold" else 26, Color.WHITE)   # Modified: C-500 — "39.1" 개
			wh.draw_set_transform(Vector2.ZERO)
		for k in range(n * 3):   # 테두리 전구
			wh.draw_circle(m + Vector2.from_angle(TAU * k / (n * 3)) * 187.0, 4.0, Color(1, 1, 0.9))
		wh.draw_circle(m, 34.0, Color("6b4312"))
		wh.draw_circle(m, 29.0, UiTheme.GOLD)
		wh.draw_circle(m, 22.0, UiTheme.GOLD.darkened(0.25))   # Added: C-591 — 볼록한 축
		wh.draw_circle(m + Vector2(-2, -3), 19.0, UiTheme.GOLD.lightened(0.25))
		wh.draw_colored_polygon(PackedVector2Array([m + Vector2(-24, -218), m + Vector2(24, -218), m + Vector2(0, -166)]), Color("6b4312"))
		wh.draw_colored_polygon(PackedVector2Array([m + Vector2(-17, -214), m + Vector2(17, -214), m + Vector2(0, -175)]), Color("ff5648")))
	# Removed: var tw := dlg.create_tween()
	# Removed: tw.tween_method(func(x: float):
		# Removed: rot[0] = x
		# Removed: wh.queue_redraw(), 0.0, TAU * 5.0 - arc * (ord.find(hit) + 0.5), 2.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	# Removed: tw.tween_callback(func():
		# Removed: _sfx("enhance")
		# Removed: res.text = "다이아 +%s" % NumFmt.korean(got)
		# Removed: # Removed: battle_view.flash("룰렛 당첨!  다이아 +%s" % NumFmt.korean(got)))
		# Removed: _gain_popup("룰렛", [[["cur_gem"], got]]))   # Modified: C-130 — 창 뒤에 가려 안 보이던 글
	var top := HBoxContainer.new()   # Added: C-159 — 한 주에 열 번 돌리면 받는 상자 (빙고 창과 같은 모양)
	top.add_theme_constant_override("separation", 10)
	vb.add_child(top)
	vb.move_child(top, 0)
	var goal := _bar(top)
	goal[0].custom_minimum_size.y = 26
	goal[0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	goal[0].size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var chest := _pic(top, null, 56)
	chest.draw.connect(func(): if Daily.wcount(game, "spin") < Daily.ROULETTE_GOAL: _corner_text(chest, Rect2(Vector2.ZERO, chest.size), NumFmt.korean(Daily.ROULETTE_BOX)))   # Added: C-222
	var go := _btn(vb, "", func(): pass)   # 누르면 할 일은 아래 go.pressed 에서
	go.custom_minimum_size = Vector2(220, 64)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var paint := func():
		var left := Daily.roulette_left(game)
		var n10 := mini(Daily.wcount(game, "spin"), Daily.ROULETTE_GOAL)
		goal[0].value = float(n10) / Daily.ROULETTE_GOAL
		goal[1].text = "%d / %d" % [n10, Daily.ROULETTE_GOAL]
		chest.texture = UiTheme.icon("res://assets/art/%s.png" % ("chest_open" if n10 >= Daily.ROULETTE_GOAL else "chest"), 56)
		# Removed: go.text = "돌리기  %d회" % left
		go.text = _left_text("돌리기\n%d회 남음", left)   # Modified: C-293 — 다 쓰면 "0회" → 내일 다시   # Modified: C-378 — "2회"만 적혀 한 번에 두 번 도는 것처럼 읽히던 것
		go.disabled = left <= 0
		_hl(go, left > 0)
	paint.call()
	go.pressed.connect(func():
		var got := Daily.spin_roulette(game)   # 보상은 먼저 지급 (창을 닫아도 잃지 않음)
		if got < 0:   # Modified: C-460 — 칸 번호
			return
		var box: float = Daily.ROULETTE_BOX if Daily.wcount(game, "spin") == Daily.ROULETTE_GOAL else 0.0
		var to: float = -arc * (got + 0.5)
		go.disabled = true
		_gem_hold = true   # Added: C-304
		res.text = " "
		_sfx("click")
		var tw := dlg.create_tween()
		tw.tween_method(func(x: float):
			rot[0] = x
			wh.queue_redraw(), rot[0], rot[0] + TAU * 5.0 + fposmod(to - rot[0], TAU), 2.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tw.tween_callback(func():
			_gem_hold = false   # Added: C-304
			# Removed: _sfx("enhance")   # C-614 — 보상 창 소리와 겹치던 것
			# Removed: res.text = "다이아 +%s" % NumFmt.korean(got)   # C-460 — 안 보이는 글
			paint.call()
			_refresh()
			# Removed: _gain_popup("룰렛", [[["cur_gem"], got]])))
			_box_popup("룰렛", gifts[got][1] + box, box, gifts[got][0])))   # Modified: C-337 — 완주 상자를 받아도 숫자에 섞여 안 보이던 것
	# Removed: dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	# Removed: dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free(); _refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: _gem_hold = false; dlg.queue_free(); _refresh())   # Modified: C-304
	add_child(dlg)
	dlg.popup_centered()


func _dice() -> void:   # Added: C-91 — 주간 주사위 말판: 21칸(출발 + 20)을 지그재그로, 끝 칸은 완주 상자
	var dlg := AcceptDialog.new()
	dlg.title = "주사위   %d일 남음" % Daily.week_days_left(game)   # Modified: C-372 — 주마다 판이 초기화되는데 남은 날이 어디에도 없던 것
	# Removed: dlg.title = "주사위"
	dlg.ok_button_text = "닫기"
	dlg.get_ok_button().hide()   # Added: C-212 — 닫기는 오른쪽 위 X 하나로
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)
	var bd := Control.new()
	bd.custom_minimum_size = Vector2(588, 262)
	vb.add_child(bd)
	var face := UiTheme.icon("res://assets/icons/face_hero.png", 72)
	var chest := UiTheme.icon("res://assets/art/chest.png", 64)
	# Removed: var at := [float(Daily.dice_pos(game))]   # 말 위치 (칸 사이는 소수)
	var at := [float(Daily.wcount(game, "dicepos"))]   # Modified: C-222 — 이번 주에 간 칸 수 (칸 사이는 소수)
	var gem := UiTheme.icon("res://assets/icons/cur_gem.png", 44)   # Added: C-222
	var gifts: Array = [[]] + range(1, Daily.DICE_TILES + 1).map(func(t): return Daily.dice_gift(game, t))   # Added: C-460
	var eye := [6]
	var cell := func(i: int) -> Vector2:
		var row := i / 7
		return Vector2((i % 7 if row % 2 == 0 else 6 - i % 7) * 84.0 + 42.0, row * 88.0 + 43.0)
	bd.draw.connect(func():
		var bg := UiTheme.backdrop(game.pool_world())   # Added: C-471 — 맨바닥이던 말판에 지금 월드 그림
		var gh := bg.get_width() * bd.size.y / bd.size.x
		bd.draw_texture_rect_region(bg, Rect2(Vector2.ZERO, bd.size), Rect2(0, (bg.get_height() - gh) * 0.7, bg.get_width(), gh), Color(0.62, 0.62, 0.75))
		bd.draw_rect(Rect2(Vector2.ONE, bd.size - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)
		for i in range(Daily.DICE_TILES):
			bd.draw_line(cell.call(i), cell.call(i + 1), Color(0.05, 0.05, 0.15, 0.8), 16.0)   # Added: C-471 — 그림 위에서도 길이 보이게
			bd.draw_line(cell.call(i), cell.call(i + 1), Color("e0a91f"), 10.0)
		var now := Daily.dice_tile(int(at[0]))   # Added: C-222
		var boxed: bool = at[0] >= Daily.DICE_TILES   # Added: C-222 — 상자는 한 주에 한 번, 그 뒤에는 다이아 칸
		for i in range(Daily.DICE_TILES + 1):
			var r := Rect2(cell.call(i) - Vector2(35, 35), Vector2(70, 70))
			var sb := StyleBoxFlat.new()
			sb.set_corner_radius_all(12)
			sb.set_border_width_all(3)
			# Removed: sb.bg_color = Color("c98a1b") if i == Daily.DICE_TILES else (Color("4a63c8") if i <= at[0] else Color("28305f"))
			# Removed: sb.border_color = UiTheme.GOLD if i <= at[0] or i == Daily.DICE_TILES else Color("5a6bb5")
			var rich: bool = i > 0 and (Daily.DICE_GIFT.has(i) or Daily.DICE_GEMS[i - 1] >= 100.0)   # Modified: C-460 / C-222
			sb.bg_color = Color("c98a1b") if i == Daily.DICE_TILES else Color("6a3fb0") if rich else (Color("4a63c8") if i <= now else Color("28305f"))
			sb.border_color = UiTheme.GOLD if i <= now or i == Daily.DICE_TILES else Color("5a6bb5")
			bd.draw_style_box(sb, r)
			# Removed: if i == Daily.DICE_TILES:
			# Removed: bd.draw_texture_rect(chest, Rect2(r.position + Vector2(5, 5), Vector2(60, 60)), false)
			# Removed: else:
			# Removed: bd.draw_string(bd.get_theme_default_font(), r.position + Vector2(0, 45), "출발" if i == 0 else str(i), HORIZONTAL_ALIGNMENT_CENTER, 70, 24, Color(1, 1, 1, 0.85))
			if i == now and fmod(at[0], 1.0) == 0.0:   # Added: C-240 — 말 뒤로 숫자가 비치던 것
				continue
			if i == 0:   # Modified: C-222 — 칸 번호 → 그 칸의 다이아
				bd.draw_string(bd.get_theme_default_font(), r.position + Vector2(0, 45), "출발", HORIZONTAL_ALIGNMENT_CENTER, 70, 24, Color(1, 1, 1, 0.85))
			else:
				var last: bool = i == Daily.DICE_TILES and not boxed
				bd.draw_texture_rect(chest if last else gem if gifts[i][0] == "cur_gem" else UiTheme.icon("res://assets/icons/%s.png" % gifts[i][0], 44), Rect2(r.position + (Vector2(5, 3) if last else Vector2(12, 5)), Vector2(60, 60) if last else Vector2(46, 46)), false)
				_corner_text(bd, r, NumFmt.korean(Daily.DICE_BOX if last else gifts[i][1]))
		var lo := int(floor(at[0]))
		var fr: float = at[0] - lo
		# Removed: var p: Vector2 = cell.call(lo).lerp(cell.call(mini(lo + 1, Daily.DICE_TILES)), fr) - Vector2(0, 26.0 * sin(PI * fr))
		var p: Vector2 = cell.call(Daily.dice_tile(lo)).lerp(cell.call(Daily.dice_tile(lo + 1)), fr) - Vector2(0, 26.0 * sin(PI * fr))   # Modified: C-222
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
	# Removed: var res := Label.new()
	# Removed: res.custom_minimum_size.x = 170
	# Removed: res.text = " "
	# Removed: res.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Removed: res.add_theme_font_size_override("font_size", 26)
	# Removed: res.add_theme_color_override("font_color", UiTheme.GOLD)
	# Removed: low.add_child(res)
	# Removed: vb.add_child(res)   # Modified: C-159 — 굴리기 줄이 왼쪽으로 쏠리던 것
	var paint := func():
		var left := Daily.dice_left(game)
		# Removed: go.text = "굴리기  %d회" % left
		go.text = _left_text("굴리기\n%d회 남음", left)   # Modified: C-293 — 다 쓰면 "0회" → 내일 다시   # Modified: C-378 — 룰렛과 같게
		go.disabled = left <= 0
		_hl(go, left > 0)
	paint.call()
	go.pressed.connect(func():
		var w0 := Daily.wcount(game, "dicepos")   # Modified: C-460
		var n := Daily.roll_dice(game)   # 보상은 먼저 지급 (창을 닫아도 잃지 않음)
		if n <= 0:
			return
		# Removed: var to := float(Daily.dice_pos(game))
		var to := float(Daily.wcount(game, "dicepos"))   # Modified: C-222
		var got: Array = gifts[Daily.dice_pos(game)]   # Modified: C-460
		var box: float = Daily.DICE_BOX if w0 < Daily.DICE_TILES and to >= Daily.DICE_TILES else 0.0
		go.disabled = true
		_gem_hold = true   # Added: C-304
		# Removed: res.text = " "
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
			# Removed: _sfx("enhance")   # C-614 — 보상 창 소리와 겹치던 것
			# Removed: res.text = "다이아 +%s" % NumFmt.korean(got)
			# Removed: _boost(die, "+%s" % NumFmt.korean(got))   # Modified: C-257 — 굴리기 전에 빈 줄이 남던 것 → 주사위 위로 떠오름
			_gem_hold = false   # Added: C-304
			# Removed: _gain_popup("완주" if got >= Daily.DICE_BOX else "주사위", [[["cur_gem"], got]])   # Modified: C-304 — 흰 주사위 위의 작은 글이라 안 보이던 것 → 룰렛처럼
			_box_popup("주사위", got[1] + box, box, got[0])   # Modified: C-337 / C-304 — 흰 주사위 위의 작은 글이라 안 보이던 것 → 룰렛처럼
			paint.call()
			_refresh()))
	# Removed: dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free(); _refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: _gem_hold = false; dlg.queue_free(); _refresh())   # Modified: C-304
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _box_popup(title: String, got: float, box: float, icon := "cur_gem") -> void:   # Modified: C-460 — 다이아 말고도   # Added: C-337 — 룰렛·주사위·빙고: 완주 상자는 상자 그림으로 따로
	var items: Array = [[[icon], got - box]]
	if box > 0.0:
		items.append([["chest_open"], box])
	_gain_popup("완주" if box > 0.0 else title, items)


func _corner_text(ci: CanvasItem, r: Rect2, t: String) -> void:   # Added: C-222 — 칸 오른쪽 아래 작은 수량 (_draw 에서)
	var f := (ci as Control).get_theme_default_font()
	var at := Vector2(r.position.x, r.end.y - 6.0)
	ci.draw_string_outline(f, at, t, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 5.0, 17, 6, Color(0.08, 0.06, 0.14))
	ci.draw_string(f, at, t, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 5.0, 17, Color.WHITE)


func _bingo() -> void:   # Added: C-92 — 주간 빙고 판: 상자를 누르면 열리고, 줄이 완성되면 선을 그음
	var dlg := AcceptDialog.new()
	dlg.title = "빙고   %d일 남음" % Daily.week_days_left(game)   # Modified: C-372 — 주마다 판이 초기화되는데 남은 날이 어디에도 없던 것
	# Removed: dlg.title = "빙고"
	dlg.ok_button_text = "닫기"
	dlg.get_ok_button().hide()   # Added: C-212 — 닫기는 오른쪽 위 X 하나로
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)
	var top := HBoxContainer.new()   # 완성한 줄 5개까지의 막대와 상자
	top.add_theme_constant_override("separation", 10)
	vb.add_child(top)
	var bar5 := ProgressBar.new()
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
	cnt.add_theme_font_size_override("font_size", 17)
	bar5.add_child(cnt)
	var box := TextureRect.new()
	box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.custom_minimum_size = Vector2(56, 56)
	top.add_child(box)
	box.draw.connect(func(): if Daily.bingo_lines(Daily.bingo_cells(game)) < 5: _corner_text(box, Rect2(Vector2.ZERO, box.size), NumFmt.korean(Daily.BINGO_BOX)))   # Added: C-222
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	vb.add_child(grid)
	var res := Label.new()
	res.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	res.add_theme_font_size_override("font_size", 26)
	res.add_theme_color_override("font_color", UiTheme.GOLD)
	# Removed: vb.add_child(res)
	var brow := HBoxContainer.new()   # Added: C-240 — 한 줄에 무엇을 받는지 어디에도 없던 것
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
	_chips(bg, [[["cur_gem"], Daily.BINGO_LINE_GEMS]], 34)
	var nums := range(25)   # Added: C-257 — 번호 자리는 주마다 섞임
	var wk := Daily.week_of(game, game.day)   # Modified: C-372 — day / 7 은 판이 초기화되기 하루 전에 번호가 바뀌던 것
	nums.sort_custom(func(x, y): return hash([wk, x]) < hash([wk, y]))
	# Removed: nums.sort_custom(func(x, y): return hash([game.day / 7, x]) < hash([game.day / 7, y]))
	var cells: Array = []
	var stars := Companions.all.filter(func(x): return int(x["rarity"]) >= 3)   # Added: C-470 — 숫자 단추만 깔려 있던 판 뒤에 이번 주 동료 그림. 연 칸만큼 드러남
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
			over.draw_line(a - ext, b + ext, Color("7a3a00", 0.7), 8.0, true)   # Modified: C-470 — 15 → 8, 뒤의 그림이 보이게
			over.draw_line(a - ext, b + ext, Color("ffe27a", 0.9), 4.0, true)   # Modified: C-470 — 9 → 4
		for i in Daily.bingo_cells(game):   # Added: C-470 — 연 칸의 얇은 금색 테두리
			over.draw_rect(Rect2(cells[i].position, cells[i].size), Color(UiTheme.GOLD, 0.55), false, 2.0)
		var hv := Daily.bingo_cells(game)   # Added: C-361 — 누르면 줄이 완성되는 칸: 숫자 색만으로는 안 보여 금색 테두리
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
			# Removed: _hl(cells[i], have.has(i))
			cells[i].self_modulate.a = 0.0 if have.has(i) else 1.0   # Modified: C-470 — 연 칸은 비워 뒤의 그림을 보임
			# Removed: cells[i].icon = UiTheme.icon("res://assets/art/check_on.png" if have.has(i) else "res://assets/icons/tab_이벤트.png", 56)
			# Removed: cells[i].icon = UiTheme.icon("res://assets/art/check_on.png", 56) if have.has(i) else null   # C-470
			# Modified: C-257 — 열어도 나오는 것이 없는 선물 상자 → 번호 칸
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
			var g0 := game.gems
			var was := Daily.bingo_lines(Daily.bingo_cells(game))   # Added: C-337
			if not Daily.open_bingo(game, i):
				return
			_sfx("enhance" if game.gems > g0 else "click")
			# Removed: res.text = "다이아 +%s" % NumFmt.korean(game.gems - g0) if game.gems > g0 else "%d회 남음" % Daily.bingo_left(game)
			# Removed: res.text = "다이아 +%s" % NumFmt.korean(game.gems - g0) if game.gems > g0 else _left_text("%d회 남음", Daily.bingo_left(game))   # Modified: C-293 — 다 쓰면 "0회" → 내일 다시
			res.text = _left_text("%d회 남음", Daily.bingo_left(game))   # Modified: C-304 — 줄 보상은 보상 창으로
			paint.call()
			if game.gems > g0:   # Added: C-304 — 600이 구석의 작은 글로만 나오던 것
				# Removed: _gain_popup("빙고", [[["cur_gem"], game.gems - g0]])
				_box_popup("빙고", game.gems - g0, Daily.BINGO_BOX if was < 5 and Daily.bingo_lines(Daily.bingo_cells(game)) >= 5 else 0.0)   # Modified: C-337
			cells[i].pivot_offset = cells[i].size / 2.0
			cells[i].scale = Vector2(0.6, 0.6)
			cells[i].create_tween().tween_property(cells[i], "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_refresh())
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
	# Removed: res.text = "%d회 남음" % Daily.bingo_left(game)
	res.text = _left_text("%d회 남음", Daily.bingo_left(game))   # Modified: C-293 — 다 쓰면 "0회" → 내일 다시
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free(); _refresh())
	_top_win().add_child(dlg)
	dlg.popup_centered()


# Removed: P-25 — 쿠폰 없앰 (코드를 알 방법이 없음)
# func _coupon() -> void:   # Added: 쿠폰 입력 (설정 화면 버튼)
# 	var dlg := ConfirmationDialog.new()
# 	dlg.title = "쿠폰 입력"
# 	dlg.ok_button_text = "받기"
# 	dlg.cancel_button_text = "취소"
# 	var le := LineEdit.new()
# 	# Removed: le.placeholder_text = "쿠폰 코드"   # C-323 — 제목과 같은 말이고 커서가 글 가운데에 겹침
# 	# Removed: le.custom_minimum_size = Vector2(260, 0)
# 	le.custom_minimum_size = Vector2(440, 56)   # Modified: C-239
# 	le.alignment = HORIZONTAL_ALIGNMENT_CENTER
# 	# Removed: dlg.add_child(le)
# 	var cv := VBoxContainer.new()   # Modified: C-323 — 틀린 까닭을 입력 칸 아래에
# 	cv.add_child(le)
# 	var msg := Label.new()
# 	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# 	msg.add_theme_color_override("font_color", Color("ff8a7a"))
# 	msg.visible = false
# 	cv.add_child(msg)
# 	dlg.add_child(cv)
# 	dlg.dialog_hide_on_ok = false   # Added: C-323 — 틀려도 창이 닫혀 처음부터 다시 열어야 하던 것
# 	dlg.get_ok_button().disabled = true   # Added: C-323 — 빈 칸으로는 못 누름
# 	le.text_changed.connect(func(t: String):
# 		dlg.get_ok_button().disabled = t.strip_edges() == ""
# 		msg.visible = false)
# 	dlg.register_text_enter(le)
# 	dlg.confirmed.connect(func():
# 		# Removed: battle_view.flash(Daily.redeem(game, le.text))
# 		var g0 := game.gems   # Modified: C-323 — 글 한 줄 → 다른 보상처럼 받은 것 창
# 		msg.text = Daily.redeem(game, le.text)
# 		msg.visible = game.gems <= g0
# 		if not msg.visible:
# 			dlg.hide()
# 			_gain_popup("쿠폰", [[["cur_gem"], game.gems - g0]])
# 		_refresh())
# 	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
# 	add_child(dlg)
# 	dlg.popup_centered()
# 	le.grab_focus()
#
#
# # Added: 닉네임 바꾸기 (최대 8자, 비우면 "용사")


func _rename() -> void:
	var dlg := ConfirmationDialog.new()
	# Removed: dlg.title = "이름 바꾸기"
	dlg.title = "이름 변경"   # Modified: C-312 — 누른 버튼과 같은 말
	# Removed: dlg.ok_button_text = "바꾸기"
	dlg.ok_button_text = "변경"   # Modified: C-312
	dlg.cancel_button_text = "취소"
	var le := LineEdit.new()
	le.max_length = 8
	le.text = game.nick
	le.placeholder_text = "최대 8자"
	# Removed: le.custom_minimum_size = Vector2(260, 0)
	le.custom_minimum_size = Vector2(440, 56)   # Modified: C-239
	le.alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlg.add_child(le)
	dlg.register_text_enter(le)
	dlg.confirmed.connect(func():
		var nn := le.text.strip_edges()
		game.nick = nn if nn != "" else "용사"
		_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()
	le.grab_focus()
	le.select_all()


# Added: C-21 — 지금 보스를 못 넘고 있는지. game.blocked 는 스킬 버프가 켜질 때마다 꺼지므로 보스를 넘을 때까지 유지되는 farming 도 본다
func _at_wall() -> bool:
	return game.blocked or game.farming


# Added: C-21 — 환생 창: 얻는 것 / 그대로인 것 / 처음으로 돌아가는 것 (장르 공통)
func _pop_scene(parent: Node, sz: Vector2, draw: Callable) -> void:   # Added: C-146 — 확인 창 위쪽의 움직이는 장면
	var ci := Control.new()
	ci.custom_minimum_size = sz
	ci.clip_contents = true
	ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ci.draw.connect(func(): draw.call(ci, ci.size))
	parent.add_child(ci)
	ci.create_tween().set_loops().tween_callback(ci.queue_redraw).set_delay(0.04)


func _mid_text(ci: CanvasItem, y: float, w: float, t: String, fs: int, col: Color) -> void:   # Added: C-146
	_pic_text(ci, Vector2((w - get_theme_default_font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) / 2.0, y), t, fs, col)


# Removed: func _rebirth_draw(ci: CanvasItem, sz: Vector2, gain: int) -> void:   # Added: C-146 — 별하늘 아래 빛기둥 속 용사와 얻는 증표
func _rebirth_got() -> String:   # Added: C-195 — 얻는 증표가 없으면 "증표 +0" 대신
	var n := game.marks_preview()
	if n > 0:
		return "증표 +%d" % n
	return "증표 최대" if game.marks >= Formulas.mark_cap(game.tier) else "특성 포인트 +1"


func _rebirth_draw(ci: CanvasItem, sz: Vector2, got: String) -> void:   # Modified: C-195 / C-146 — 별하늘 아래 빛기둥 속 용사와 얻는 증표
	var bg: Texture2D = load("res://assets/art/season_1.jpg")
	ci.set_meta("bg", bg)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.7), bs), false, Color(0.75, 0.75, 0.9))
	var t := Time.get_ticks_msec() / 1000.0
	var at := Vector2(sz.x / 2.0, sz.y * 0.46)
	# Removed: for i in range(12):   # 도는 빛살
	# Removed: 	var a := t * 0.25 + i * TAU / 12.0
	# Removed: 	ci.draw_colored_polygon(PackedVector2Array([at, at + Vector2.from_angle(a) * sz.x, at + Vector2.from_angle(a + 0.24) * sz.x]), Color(1.0, 0.85, 0.4, 0.13))
	UiTheme.rays(ci, at, sz.x * 0.8, Color(1.0, 0.85, 0.4, 0.4), t)   # Modified: C-583
	# Removed: for i in range(4):   # 빛기둥
	# Removed: 	var w := 150.0 - i * 32.0
	# Removed: 	ci.draw_rect(Rect2(at.x - w / 2.0, 0, w, sz.y), Color(1.0, 0.92, 0.6, 0.09 + 0.02 * sin(t * 3.0)))
	var lit := Color(1.0, 0.92, 0.6, 0.42 + 0.06 * sin(t * 3.0))   # 빛기둥: 가운데가 밝고 양옆으로 옅어짐
	var off := Color(lit, 0.0)
	for sd: float in [-84.0, 84.0]:
		ci.draw_polygon(PackedVector2Array([Vector2(at.x, 0), Vector2(at.x + sd, 0), Vector2(at.x + sd, sz.y), Vector2(at.x, sz.y)]), PackedColorArray([lit, off, off, lit]))
	var foot := Vector2(at.x, sz.y - 62.0)
	battle_view.draw_hero(ci, foot, 1.2, game.owned)
	for i in range(16):   # 솟는 빛 알갱이
		var q := fmod(t * 0.35 + i * 0.618, 1.0)
		ci.draw_circle(Vector2(at.x + sin(i * 2.4) * 95.0, sz.y * (1.0 - q)), 3.0 * (1.0 - q) + 1.0, Color(1.0, 0.95, 0.7, 0.9 * (1.0 - q)))
	# Removed: _mid_text(ci, sz.y - 16.0, sz.x, "증표 +%d" % gain, 40, UiTheme.GOLD)
	_mid_text(ci, sz.y - 16.0, sz.x, got, 40, UiTheme.GOLD)   # Modified: C-195
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


# Removed: func _qh_draw(ci: CanvasItem, sz: Vector2, gold: float) -> void:
func _qh_draw(ci: CanvasItem, sz: Vector2, gold: float, n := 1) -> void:   # Modified: C-390 — n: 이어서 하는 횟수   # Added: C-146 — 지금 월드의 용사, 쏟아지는 골드와 양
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
	# Removed: var tx := "+" + NumFmt.short(gold)
	var tx := "+" + NumFmt.korean(gold)   # Modified: C-166 — 골드는 다른 화면처럼 "4.04만" (k 는 대미지에만)
	_pic_text(ci, Vector2(x - get_theme_default_font().get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x / 2.0, sz.y * 0.76), tx, 34, UiTheme.GOLD)
	# Removed: _pic_text(ci, Vector2(x - 28.0, sz.y - 14.0), "2시간", 20, Color.WHITE)
	_pic_text(ci, Vector2(x - 28.0, sz.y - 14.0), "%d시간" % (2 * n), 20, Color.WHITE)   # Modified: C-390


func _rebirth_x() -> String:   # Added: C-232 — 환생하면 전투력이 몇 배인지 (버튼·환생 창·강해지기 창이 같은 수를 보이게)
	var m := pow(Formulas.MARK_MULT, game.marks_preview())
	return "x%s" % NumFmt.korean(roundf(m)) if m >= 100.0 else "x%.1f" % m if m >= 2.0 else "x%.2f" % m


func _prestige_popup() -> void:
	if not game.can_prestige():
		return
	var gain := game.marks_preview()
	var got := _rebirth_got()   # Added: C-195
	var rs := game.record_start   # 환생 뒤 시작 스테이지 (출발 지점 특성 반영)
	game.record_start = game.best
	var st := game.start_stage()
	game.record_start = rs
	var dlg := ConfirmationDialog.new()
	dlg.title = "환생"
	dlg.ok_button_text = "환생하기"
	dlg.cancel_button_text = "나중에"
	var vb := VBoxContainer.new()
	# Removed: vb.custom_minimum_size = Vector2(360, 0)
	vb.custom_minimum_size = Vector2(480, 0)   # Modified: C-55
	vb.add_theme_constant_override("separation", 6)
	dlg.add_child(vb)
	# Removed: for r in [
	# Removed: ["얻는 것", "증표 +%d  →  전투력 영구 x%.2f\n특성 포인트 +1" % [gain, pow(Formulas.MARK_MULT, gain)], UiTheme.GOLD],
	# Removed: ["그대로인 것", "장비 · 스킬 · 동료 · 펫 · 유물 · 다이아 · 승급 · 최고 기록", Color("8fe388")],
	# Removed: ["처음으로 돌아가는 것", "스테이지 %s → %s\n골드와 골드 강화 레벨" % [Formulas.label(game.g), Formulas.label(st)], Color("ff9a8a")],
	# Removed: ]:
	# Removed: var cv := _card(vb)
	# Removed: var t := Label.new()
	# Removed: t.text = r[0]
	# Removed: t.add_theme_color_override("font_color", r[2])
	# Removed: t.add_theme_font_size_override("font_size", 20)
	# Removed: cv.add_child(t)
	# Removed: var l := Label.new()
	# Removed: l.text = r[1]
	# Removed: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Removed: l.custom_minimum_size.x = 470
	# Removed: cv.add_child(l)
	# Removed: var tip := Label.new()
	# Removed: tip.text = "더 강해진 채로 시작해서 막혔던 곳까지 금방 돌아옵니다."
	# Removed: tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Removed: tip.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	# Removed: vb.add_child(tip)
	# Removed: for r in [["증표 +%d" % gain, 30, UiTheme.GOLD], ["전투력 x%.2f" % pow(Formulas.MARK_MULT, gain), 20, UiTheme.TEXT], ["%s부터 다시 시작" % Formulas.label(st), 16, UiTheme.TEXT_DIM]]:   # Modified: C-24 — 세 줄로
	# Removed: 	var l := Label.new()
	# Removed: 	l.text = r[0]
	# Removed: 	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Removed: 	l.add_theme_font_size_override("font_size", r[1])
	# Removed: 	l.add_theme_color_override("font_color", r[2])
	# Removed: 	vb.add_child(l)
	# Removed: _pop_scene(vb, Vector2(480, 280), func(ci, sz): _rebirth_draw(ci, sz, gain))   # Modified: C-146
	_pop_scene(vb, Vector2(480, 280), func(ci, sz): _rebirth_draw(ci, sz, got))   # Modified: C-195
	# Removed: var big := Label.new()   # Modified: C-55 — 글 세 줄 → 큰 숫자와 표
	# Removed: big.text = "증표 +%d" % gain
	# Removed: big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Removed: big.add_theme_font_size_override("font_size", 38)
	# Removed: big.add_theme_color_override("font_color", UiTheme.GOLD)
	# Removed: vb.add_child(big)
	# Removed: _rows(vb, [[UiTheme.icon("res://assets/icons/tab_특성.png", 36), "증표", "%d → %d" % [game.marks, game.marks + gain], UiTheme.TEXT],
	var ptr := []   # Added: C-194 — 쓸 곳이 없으면 빼는 줄
	if true:   # Modified: P-8 — 포인트는 늘 쓸 곳이 있음
		# Removed: ptr = [[UiTheme.icon("res://assets/icons/tab_특성.png", 36), "특성 포인트", "+%d" % (2 if game.trial != "" and not game.trials_done.has(game.trial) else 1), UiTheme.GOLD]]
		ptr = [[UiTheme.icon("res://assets/icons/tab_특성.png", 36), "특성 포인트", "+1", UiTheme.GOLD]]   # Modified: C-211
	# Removed: _rows(vb, [[UiTheme.icon("res://assets/icons/tab_특성.png", 36), "특성 포인트", "+%d" % (2 if game.trial != "" and not game.trials_done.has(game.trial) else 1), UiTheme.GOLD],   # Modified: C-72 — 위 큰 글자와 겹치던 "증표 0 → 4" 대신
	if gain > 0:   # Added: C-195 — "x1.00" 줄은 뺌
		# Removed: ptr.append([UiTheme.icon("res://assets/icons/stat_0.png", 36), "전투력", "x%s" % NumFmt.korean(pow(Formulas.MARK_MULT, gain)) if pow(Formulas.MARK_MULT, gain) >= 100.0 else "x%.2f" % pow(Formulas.MARK_MULT, gain), UiTheme.TEXT])
		ptr.append([UiTheme.icon("res://assets/icons/stat_0.png", 36), "전투력", _rebirth_x(), UiTheme.TEXT])   # Modified: C-232
	# Removed: _rows(vb, ptr + [
	# Removed: [UiTheme.icon("res://assets/icons/stat_0.png", 36), "전투력", "x%s" % NumFmt.korean(pow(Formulas.MARK_MULT, gain)) if pow(Formulas.MARK_MULT, gain) >= 100.0 else "x%.2f" % pow(Formulas.MARK_MULT, gain), UiTheme.TEXT],
	_rows(vb, ptr + [
		[UiTheme.icon("res://assets/icons/tab_콘텐츠.png", 36), "다시 시작", Formulas.label(st), UiTheme.TEXT]] + (   # Added: C-89
			[[UiTheme.icon("res://assets/icons/cur_gem.png", 36), "첫 환생 선물", "+%s" % NumFmt.korean(PlayerGame.FIRST_REBIRTH_GEMS), UiTheme.GOLD]] if game.loops == 0 else []))
	dlg.confirmed.connect(func():
		if game.prestige():
			_sfx("rebirth")   # Modified: C-614 — 강화와 같은 소리였던 것
			# Removed: battle_view.flash("환생 %d회!  증표 +%d · 특성 포인트 +1" % [game.loops, gain])
			# Removed: battle_view.flash("환생!  증표 +%d" % gain)   # Modified: C-24 — 글 줄임
			# Removed: battle_view.rebirth(gain)   # Modified: C-115
			battle_view.rebirth(got)   # Modified: C-195
			if game.loops == 1:   # Added: C-72 — 첫 환생 뒤에는 받은 포인트를 쓸 곳으로
				_refresh()   # 특성 메뉴가 먼저 열려야 함
				_open_page("특성")
		_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


# Added: C-21 — 첫 환생 안내: 소환할 다이아도 다 쓰고 1분 넘게 막혀 있으면 환생 창을 한 번 띄움 (환생을 해 본 적 없는 플레이어만)
var _wall_t := 0.0

func _first_prestige_tick(dt: float) -> void:
	if game.loops > 0 or _wall_t < 0.0 or not _at_wall() or game.marks_preview() < 3 or game.gems >= 1000.0:
		return
	_wall_t += dt
	# Removed: if _wall_t >= 60.0 and not _modal_open():
	if _wall_t >= 60.0 and not _modal_open() and not _sleeping():   # Modified: C-324 — 절전 화면 위에 뜨지 않게
		_wall_t = -1.0   # 이번 실행에서는 다시 띄우지 않음
		_prestige_popup()


# Added: 성장 가이드 — 지금 할 수 있는 성장을 먼저(★), 누르면 그 메뉴로 바로 감
func _weak_system() -> int:   # Added: C-85 — 공짜 소환이 남은 종류, 없으면 가장 적게 뽑은 종류
	if Companions.discovered(game) == 0:   # Added: C-165 — 동료가 한 명도 없으면 동료부터
		return Companions.SYS
	var o := range(Formulas.SYSTEM_COUNT)
	for s in o:
		if Ads.free_pull_ready(game, s):
			return s
	if game.gems < 1000.0:   # Added: C-519 — 다이아가 없을 때 남은 할 일은 다른 탭의 소환 레벨 업인데 동료 탭을 열던 것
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
	if game.is_boss() and battle_view._b_pic != null:   # Added: C-165 — 못 이긴 보스와 지난 도전에서 남은 체력
		_pop_scene(vb, Vector2(474, 190), _wall_draw)
	var mb := Badges.menus(game)   # Added: C-64
	var rm := pow(Formulas.MARK_MULT, game.marks_preview())   # Added: C-196 — 환생으로 몇 배가 되는지, 두 배 이상이면 소환보다 먼저
	# Removed: var rrow := [game.marks_preview() >= 3, "환생   전투력 x%s" % (NumFmt.korean(roundf(rm)) if rm >= 100.0 else _short_pct(rm) if rm >= 2.0 else "%.2f" % rm), "환생"]
	var rrow := [game.marks_preview() >= 3, "환생   전투력 " + _rebirth_x(), "환생"]   # Modified: C-232
	var rows := [
		# Removed: [game.can_promote(), "승급 시험 보기 — 승급하면 전투력이 크게 오릅니다", "성장"],
		[game.can_promote(), "승급 시험", "성장"],   # Modified: C-24 — 글 줄임
		[not game.can_promote() and game.dungeon_available() and game.best >= (game.tier + 1) * CheatModel.ZONE, "승급 던전", "성장"],   # Added: C-179 — 승급석만 모자랄 때
		# Removed: [game.can_prestige(), "환생하기 — 증표로 처음부터 더 강하게", "성장"],
		# Removed: [game.gems >= 1000.0, "소환하기 — 다이아 %s개로 더 높은 등급을" % NumFmt.korean(game.gems), "소환"],
		# Removed: [game.gems >= 1000.0, "소환", "소환"],   # Modified: C-24 — 글 줄임
		[mb.has("특성"), "특성", "특성"],   # Modified: C-520 — 여섯 칸 밖으로 잘려, 환생을 네 번 하도록 포인트를 하나만 쓰던 것 → 공짜로 바로 강해지는 것부터
		[rrow[0] and rm >= 1.15, rrow[1], rrow[2]],   # Modified: C-521 (2.0) — 4~5분마다 1.2~1.4배라 가장 큰 성장인데 소환·던전 뒤로 밀리던 것 / Added: C-196
		[game.gems >= 1000.0 or mb.has("소환"), "소환", "소환"],   # Modified: C-196 — 무료 소환이 남아 있어도
		[mb.has("던전"), "던전", "던전"],   # Added: C-86 — 오늘 남은 던전 (첫 개방 뒤에도 알려주는 곳이 없던 것)
		# Removed: [game.marks_preview() >= 3, "환생하기 — 증표 +%d, 전투력 x%.2f 로 다시 시작" % [game.marks_preview(), pow(Formulas.MARK_MULT, game.marks_preview())], "환생"],   # Modified: C-21 — 소환할 다이아가 있으면 소환이 먼저, 누르면 환생 창
		# Removed: [game.marks_preview() >= 3, "환생   증표 +%d" % game.marks_preview(), "환생"],   # Modified: C-21 — 소환할 다이아가 있으면 소환이 먼저, 누르면 환생 창   # Modified: C-24 — 글 줄임
		[rrow[0] and rm < 1.15, rrow[1], rrow[2]],   # Modified: C-521 (2.0) / C-196 / C-21 — 조금 오를 때는 소환이 먼저
		# Removed: [game.gold >= 1.0, "능력치 올리기 — 골드 %s로 공격력·체력 강화" % NumFmt.korean(game.gold), "성장"],
		# Removed: [game.best_stat() >= 0, "능력치 강화", "성장"],   # Modified: C-87 — 골드가 모자라도 ▲ 가 뜨던 것   # Modified: C-24 — 글 줄임
		# Removed: [false, "장비 강화·세트 맞추기", "장비"],   # 항상 가능한 것은 ★ 없이
		# Removed: [false, "장비 강화", "장비"],   # 항상 가능한 것은 ★ 없이   # Modified: C-24 — 글 줄임
		[mb.has("장비"), "장비 강화", "장비"],   # Modified: C-64 — 할 수 있으면 금색
		# Removed: [false, "동료·펫 키우기", "동료"],
		# Removed: [false, "동료 강화", "동료"],   # Modified: C-24 — 글 줄임
		# Removed: [mb.has("동료"), "동료 강화", "동료"],   # Modified: C-64
		[mb.has("동료"), "동료 강화", "동료"],   # Modified: C-64
		[mb.has("스킬"), "스킬 강화", "스킬"],   # Added: C-196
		# Removed: [mb.has("특성"), "특성", "특성"],   # Added: C-196
		# Removed: [false, "패키지로 한 번에 강해지기 (결제 0원)", "상점"],
		# Removed: [false, "패키지", "상점"],   # Modified: C-24 — 글 줄임
		[game.best_stat() >= 0, "능력치 강화", "성장"],   # Modified: C-522 — 후반에는 +0.1%인데 골드가 몇 초마다 차서 늘 +5%짜리 장비 강화보다 앞이던 것 → 재료 강화 뒤로
		[Daily.qh_cost(game) == 0.0, "빠른 사냥", "빠른 사냥"],   # Added: C-165 — 공짜 골드
		[true, "패키지", "상점"],   # Modified: C-165 — 늘 맨 끝
	]
	# Removed: rows.sort_custom(func(a, b): return a[0] and not b[0])
	# Removed: rows = rows.filter(func(a): return a[0]) + rows.filter(func(a): return not a[0] and not a[2] in ["환생", "던전"])   # Modified: C-21 — 위 순서를 지키며 ★ 먼저 (sort_custom 은 같은 값의 순서를 섞음)
	rows = rows.filter(func(a): return a[0])   # Modified: C-165 — 지금 할 수 있는 것만 (어두운 칸을 눌러도 할 일이 없던 것)
	if rows.size() == 1:   # 할 것이 없으면 골드가 모이는 대로 할 능력치 강화
		rows.push_front([true, "능력치 강화", "성장"])
	var bp := Items.boss_pet(game)   # Added: 보스 피해 펫 바로 편성 (맨 위)
	if bp != "":
		var bv := bp.split("_")
		# Removed: var bb := _btn(vb, "★ 보스 피해 펫 편성 — %s (보스전 전투력 +%.1f%%)" % [Items.name_of(3, int(bv[0]), int(bv[1])), Items.value(game, 3, int(bv[0]), int(bv[1])) * 100.0], func():
		var bb := _btn(vb, "★ 보스 피해 펫 편성   %s +%.1f%%" % [Items.name_of(3, int(bv[0]), int(bv[1])), Items.value(game, 3, int(bv[0]), int(bv[1])) * 100.0], func():   # Modified: C-24 — 글 줄임
			if not Items.toggle(game, 3, int(bv[0]), int(bv[1])):
				Items.replace_weakest(game, 3, int(bv[0]), int(bv[1]))
			battle_view.flash("보스 피해 펫 편성!")
			dlg.hide()
			_refresh())
		bb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bb.add_theme_color_override("font_color", Color(1.0, 0.5, 0.45))
	# Removed: if rows.size() % 3 == 1:   # Added: C-84 — 마지막 [패키지] 하나만 셋째 줄에 남지 않게 (화면 머리에도 있음)
	# Removed: 	rows.pop_back()
	rows = rows.slice(0, 6)   # Modified: C-165 — 두 줄까지
	if rows.size() == 5:   # 한 자리가 비지 않게 (패키지는 화면 머리에도 있음)
		rows.pop_back()
	var gg := GridContainer.new()   # Added: C-84 — 긴 버튼 여섯 줄 → 그림 칸, 금색은 먼저 할 것 하나만
	# Removed: gg.columns = 3
	gg.columns = rows.size() if rows.size() < 4 else (2 if rows.size() == 4 else 3)   # Modified: C-165
	gg.add_theme_constant_override("h_separation", 6)
	gg.add_theme_constant_override("v_separation", 6)
	vb.add_child(gg)
	for r in rows:
		var page: String = r[2]
		# Removed: var b := _btn(vb, ("★ " if r[0] else "· ") + r[1], func():
		var b := _btn(gg, str(r[1]).replace("   ", "\n"), func():   # Modified: C-24 — 글 줄임
			dlg.hide()
			# Removed: if page == "환생":   # Added: C-21
			if page == "빠른 사냥":   # Added: C-165
				_qh_popup.call_deferred()
			elif page == "환생":   # Added: C-21
				_prestige_popup()
			elif page == "소환":   # Added: C-85 — 늘 동료 소환만 열려 나머지 네 종류가 놀던 것
				_open_summon(_weak_system())
			else:
				_open_page(page)
				var gsi := PlayerGame.SYSTEM_NAMES.find(page)   # Added: C-522 — 강화하러 왔는데 도감 탭이 열려 할 일이 안 보이던 것
				if gsi >= 0:
					(enh_titles[gsi] if Enhance.mat_ready(game, gsi) else enh_titles[gsi].get_parent().get_child(0)).pressed.emit())
		# Removed: b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Removed: _tile(b, Vector2(154, 126), 60)   # Modified: C-84
		_tile(b, Vector2((474.0 - 6.0 * (gg.columns - 1)) / gg.columns, 126), 60)   # Modified: C-165
		b.add_theme_font_size_override("font_size", 17)   # Added: C-196
		# Removed: _hl(b, r[0])   # Modified: C-32 — ★·금색 글자 → 금색 버튼 + 메뉴 그림
		_hl(b, r[0] and b.get_index() == 0)   # Modified: C-84
		# Removed: _tile_state(b, "추천" if r[0] and b.get_index() == 0 else "", r[0] and b.get_index() > 0, -1.0)
		_tile_state(b, "추천" if b.get_index() == 0 else "", b.get_index() > 0 and page != "상점", -1.0)   # Modified: C-165
		if not r[0] and page != "상점":   # Added: C-87 — 지금 할 수 없는 칸은 어둡게
			b.modulate = Color(0.55, 0.55, 0.62)
		# Removed: var gic := "res://assets/icons/%s.png" % {"환생": "tab_특성", "장비": "sys_0", "동료": "sys_2", "빠른 사냥": "tab_사냥"}.get(page, "tab_" + page)
		var gic := "res://assets/icons/%s.png" % {"환생": "face_hero", "장비": "sys_0", "스킬": "sys_1", "동료": "sys_2", "빠른 사냥": "tab_사냥"}.get(page, "tab_" + page)   # Modified: C-196 — 특성과 같은 그림이던 것
		# Removed: if ResourceLoader.exists(gic):
		# Removed: if ResourceLoader.exists(gic) or page == "빠른 사냥":   # Modified: C-165 — 이 그림은 assets/art 에만 있음
		if ResourceLoader.exists(gic) or ResourceLoader.exists(gic.replace("/icons/", "/art/")):   # Modified: C-196
			# Removed: b.icon = UiTheme.icon(gic, 30)
			b.icon = UiTheme.icon("res://assets/icons/cur_stone.png" if str(r[1]).begins_with("승급") else gic, 60)   # Modified: C-64 — 능력치 강화와 같은 그림이던 것
		b.expand_icon = false
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	add_child(dlg)
	dlg.popup_centered()


# Added: 출석판 창 (상용 공통) — 7일 주기 칸, 받은 날은 ✔, 오늘 칸은 금색 테두리. [출석 받기]


func _wall_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-165 — 막힌 보스 앞의 용사, 위에 지난 도전에서 남은 체력
	# Removed: _stage_draw(ci, sz, 110.0, 0.8 if game.owned.get("mount", false) else 1.0, Formulas.world_of(game.g))   # C-167 — 그 보스의 월드, 탈것을 타도 막대에 안 가리게
	_stage_draw(ci, sz, 110.0, 1.0, Formulas.world_of(game.g))   # C-167 — 그 보스의 월드   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
	var t: Texture2D = battle_view._b_pic
	ci.set_meta("kept", [t])
	var bs := t.get_size() * minf(220.0 / t.get_width(), 132.0 / t.get_height()) * Vector2(1.0, 1.0 + 0.012 * sin(Time.get_ticks_msec() * 0.003))
	ci.draw_texture_rect(t, Rect2(sz.x - 130.0 - bs.x / 2.0, sz.y - 12.0 - bs.y, -bs.x, bs.y), false, battle_view._b_tint)
	if game.boss_last[0] == game.g:
		var r := Rect2(12, 12, sz.x - 24.0, 28)
		ci.draw_rect(r, Color(0.05, 0.05, 0.12, 0.9))
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x * game.boss_last[1], r.size.y)), Color("d8342e"))
		_mid_text(ci, 33.0, sz.x, "남은 체력 %d%%" % ceili(game.boss_last[1] * 100.0), 20, Color.WHITE)


func _attend_popup() -> void:
	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "출석 보상 (누적 %d일)" % game.attend_count
	dlg.title = "출석 보상" + ("   누적 %d일" % game.attend_count if game.attend_count > 0 else "")   # Modified: C-72 — 첫날 "누적 0일" 뺌
	# Removed: dlg.ok_button_text = "출석 받기"
	var x2: bool = Ads.skip(game) and Ads.left(game, "attend") > 0   # Added: C-364 — 광고 제거를 사면 2배가 기본 (금색 [출석 받기]를 누르면 2배를 놓치던 것)
	# Removed: dlg.ok_button_text = "2배 받기" if x2 else "출석 받기"
	dlg.ok_button_text = "출석 받기"   # Modified: C-389 — 칸에 두 배 값을 바로 적음
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	# Removed: dlg.add_child(hb)
	var n := Daily.ATTEND_CYCLE.size()
	var today := game.attend_count % n
	var avb := VBoxContainer.new()   # Added: C-173 — 매일 가장 먼저 뜨는 창인데 칸만 있어 밋밋하던 것: 위에 용사와 오늘 보상
	avb.add_theme_constant_override("separation", 8)
	dlg.add_child(avb)
	# Removed: _pop_scene(avb, Vector2(624, 236), func(ci, sz): _attend_draw(ci, sz, today + 1, float(Daily.ATTEND_CYCLE[today][1])))
	var amt0 := Daily.attend_item(game, today)   # Modified: C-463 / C-389
	_pop_scene(avb, Vector2(624, 236), func(ci, sz): _attend_draw(ci, sz, today + 1, amt0))
	avb.add_child(hb)
	for i in range(n):
		var r := Daily.attend_item(game, i)   # Modified: C-463
		var pc := PanelContainer.new()
		var st := UiTheme.tex("card_white", 8, 6)
		st.modulate_color = Color("ffb02e") if i == today else (Color("3a4a6a") if i < today else Color("2a3350"))
		pc.add_theme_stylebox_override("panel", st)
		pc.custom_minimum_size = Vector2(84, 96)
		var l := Label.new()
		# Removed: l.text = "%d일\n%s\n%d%s" % [i + 1, r[0], int(r[1]), "\n✔" if i < today else ""]
		# Removed: l.text = "%s\n%d" % [r[0], int(r[1])]   # Modified: C-15 — 글자뿐이던 칸에 보상 그림
		# Removed: l.text = "%d" % int(r[1])
		l.text = _amt(r[1])   # Modified: C-500 — "78.2" 개 / C-463
		# Removed: l.text = "%d" % int(Daily.attend_gems(game, i))   # Modified: C-389 / C-73 — 모두 다이아라 이름 뺌
		l.add_theme_font_size_override("font_size", 22 if i < n - 1 else 26)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", Color.WHITE)
		# Removed: pc.add_child(l)
		var av := VBoxContainer.new()   # Added: C-15 — 날짜 / 그림 / 보상
		av.alignment = BoxContainer.ALIGNMENT_CENTER
		pc.add_child(av)
		var dl := l.duplicate() as Label
		dl.text = "받음 ✔" if i < today else "%d일" % (i + 1)
		av.add_child(dl)
		var aic := TextureRect.new()
		# Removed: aic.texture = UiTheme.icon("res://assets/icons/%s.png" % ("cur_gem" if r[0] == "다이아" else "tab_소환"), 44)
		# Removed: aic.texture = _rw_icon(r[1], 44) if r[0] == "다이아" else UiTheme.icon("res://assets/icons/tab_소환.png", 44)
		aic.texture = _it_icon(r, 44)   # Modified: C-463
		# Removed: aic.texture = _rw_icon(Daily.attend_gems(game, i), 44) if r[0] == "다이아" else UiTheme.icon("res://assets/icons/tab_소환.png", 44)   # Modified: C-112
		aic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		if i == n - 1 and game.attend_count < n:   # Added: C-430
			aic.texture = _comp_face(game, Daily.ATTEND_HERO)
			aic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			aic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			aic.custom_minimum_size = Vector2(56, 44)
			# Removed: l.text = "SSR"
			l.text = dl.text   # Modified: C-576 — 등급은 딱지로, 날짜는 딱지에 가리지 않게 아래로
			dl.text = " "
			_rar_mark(pc, int(Companions.info(Daily.ATTEND_HERO)["rarity"]))
		av.add_child(aic)
		av.add_child(l)
		pc.modulate.a = 0.55 if i < today else 1.0
		hb.add_child(pc)
	dlg.confirmed.connect(func():
		# Removed: var r2: Array = Daily.attend_reward(game)
		# Removed: if Daily.claim_attend(game):
			# Removed: battle_view.flash("출석 %d일째!  %s +%d" % [game.attend_count, r2[0], int(r2[1])])
			# Removed: _sfx("enhance")
		# Removed: _refresh())
		# Removed: _sfx("enhance")   # C-614 — 보상 창 소리와 겹치던 것
		# Removed: _claim("출석 %d일째" % (game.attend_count + 1), func(): Daily.claim_attend(game)))   # Modified: C-130 — 글 → 보상 창
		_claim("출석 보상", func(): Daily.claim_attend(game)))   # Modified: C-310 — 창에는 "5일째"인데 받으면 "33일째"라던 것
	# Removed: if Ads.left(game, "attend") > 0:
	if Ads.left(game, "attend") > 0 and not x2:   # Modified: C-364 / Added: [광고 보고 2배] — 출석 전에만
		dlg.add_button("광고 보고 2배 ▶", true, "x2")
		dlg.custom_action.connect(func(_a):
			# Removed: var r3: Array = Daily.attend_reward(game)
			# Removed: if Ads.watch(game, "attend"):
				# Removed: battle_view.flash("출석 %d일째!  %s +%d (2배)" % [game.attend_count, r3[0], int(r3[1]) * 2])
				# Removed: _sfx("enhance")
			# Removed: dlg.queue_free()
			# Removed: _refresh())
			dlg.hide()   # Modified: C-130 — 글 → 보상 창
			dlg.queue_free()
			# Removed: _sfx("enhance")   # C-614 — 보상 창 소리와 겹치던 것
			# Removed: _claim("출석 %d일째" % (game.attend_count + 1), func(): Ads.watch(game, "attend")))
			_claim("출석 보상", func(): Ads.watch(game, "attend")))   # Modified: C-310 — 창에는 "5일째"인데 받으면 "33일째"라던 것
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	add_child(dlg)
	dlg.popup_centered()


# Added: 메뉴 묶음 — 묶음 이름 → 속한 페이지 (묶음 페이지 안에서 위쪽 탭으로 전환)
# const GROUPS := {"모험": ["던전", "콘텐츠", "리그"], "미션": ["일일", "업적", "패스"], "기록": ["도감", "보유", "정보", "리포트"], "일괄": ["강화", "옵션"]}   # Removed: G-1
# const GROUP_ICON := {"모험": "던전", "미션": "일일", "기록": "도감", "일괄": "강화"}   # Removed: G-1
# Modified: G-1 — 장르 대표 하단 탭(성장·장비·스킬·동료·소환·던전·상점)에 맞춰 유물은 장비 안, 펫은 동료 안 하위 탭으로


func _attend_draw(ci: CanvasItem, sz: Vector2, day: int, it: Array) -> void:   # Modified: C-463 — 양 → [그림, 양]
# Removed: func _attend_draw(ci: CanvasItem, sz: Vector2, day: int, amt: float) -> void:   # Added: C-173 — 지금 월드의 용사, 빛나는 상자와 오늘 받을 다이아
	_stage_draw(ci, sz, 150.0, 1.25)
	var box := UiTheme.sprite("chest_open")
	var gem := _it_icon(it, 84)   # Modified: C-463
	ci.set_meta("kept", [box, gem])
	var c := Vector2(sz.x * 0.7, sz.y * 0.56)
	var t := Time.get_ticks_msec() / 1000.0
	for k in range(6, 0, -1):
		ci.draw_circle(c, 18.0 * k + 4.0 * sin(t * 2.0), Color(1.0, 0.85, 0.45, 0.07))
	var bw := 150.0
	ci.draw_texture_rect(box, Rect2(c - Vector2(bw / 2.0, 20.0), Vector2(bw, bw * box.get_height() / box.get_width())), false)
	ci.draw_texture(gem, c - gem.get_size() / 2.0 - Vector2(0, 40.0 + 5.0 * sin(t * 2.4)))
	var tx := "+" + _amt(it[1])   # Modified: C-500   # Modified: C-463
	_pic_text(ci, Vector2(c.x - get_theme_default_font().get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x / 2.0, sz.y - 16.0), tx, 38, UiTheme.GOLD)
	_pic_text(ci, Vector2(16, 36), "%d일째" % day, 26, UiTheme.GOLD)


const GROUPS := {"장비·유물": ["장비", "유물"], "동료·펫": ["동료", "펫"], "모험": ["던전", "도전"], "미션": ["일일", "이벤트", "업적", "패스"],   # Modified: G-4 — 이벤트 탭
	 "일괄": ["강화", "옵션", "정보"]}   # Modified: C-49 "정보" 를 숨김 묶음으로 — 거의 빈 정보 탭 숨김 (확률은 소환, 결제 안내는 설정에 있음)   # Modified: C-8 — "보유" 제거
const GROUP_ICON := {"장비·유물": "장비", "동료·펫": "동료", "모험": "던전", "미션": "일일", "일괄": "강화"}


func _fill_tabs(gc: TabContainer) -> void:   # Added: C-98 — 왼쪽에 작게 몰려 있던 안쪽 탭이 폭을 채우게
	var wide := 0.0
	var n := 0
	for i in range(gc.get_tab_count()):
		if not gc.is_tab_hidden(i):
			n += 1
			wide += gc.get_theme_font("font").get_string_size(gc.get_tab_title(i), HORIZONTAL_ALIGNMENT_LEFT, -1, gc.get_theme_font_size("font_size")).x
	var pad := floorf((gc.get_tab_bar().size.x - wide - gc.get_theme_constant("tab_separation") * (n - 1)) / (2 * maxi(n, 1))) - 1.0
	if n < 2 or pad < 22.0 or gc.get_meta("pad", 0.0) == pad:
		return
	gc.set_meta("pad", pad)
	for k in ["tab_selected", "tab_unselected", "tab_hovered"]:
		var st: StyleBox = gc.get_theme_stylebox(k).duplicate()
		st.content_margin_left = pad
		st.content_margin_right = pad
		gc.add_theme_stylebox_override(k, st)


func _tab_dots(badge: Dictionary) -> void:   # Added: C-57 — 묶음 안쪽 탭의 빨간 점 (메뉴에는 점이 있는데 어느 탭인지 알 수 없던 것)
	for g in GROUPS:
		var gc := tabs.get_node_or_null(g) as TabContainer
		if gc == null or not gc.is_visible_in_tree():
			continue
		_fill_tabs(gc)   # Added: C-98
		var bar := gc.get_tab_bar()
		for i in range(gc.get_tab_count()):
			var d := bar.get_node_or_null("dot%d" % i) as Panel
			if d == null:
				d = mail_dot.duplicate()
				d.name = "dot%d" % i
				bar.add_child(d)
				bar.draw.connect(func():   # Added: C-416 — 처음 열 때 탭 너비가 정해지기 전에 재서 점이 가운데로 밀리던 것
					var r := bar.get_tab_rect(i)
					d.position = Vector2(r.end.x - 11.0, r.position.y + 1.0))
				bar.queue_redraw()
			# Removed: var r := bar.get_tab_rect(i)
			# Removed: d.position = Vector2(r.end.x - 11.0, r.position.y + 1.0)
			d.visible = badge.has(String(gc.get_tab_control(i).name)) and not gc.is_tab_hidden(i)


func _build_groups() -> void:
	for g in GROUPS:
		var sub := TabContainer.new()
		sub.name = g
		sub.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sub.deselect_enabled = true   # Added: C-274 — 새 게임에서 안쪽 탭이 모두 잠기면 엔진 오류가 나던 것
		tabs.add_child(sub)
		for nm in GROUPS[g]:
			var c := tabs.get_node_or_null(nm)
			if c == null:
				continue
			tabs.remove_child(c)
			sub.add_child(c)
		sub.tab_clicked.connect(func(i: int): _open_page(sub.get_tab_control(i).name))   # Added: 하위 탭을 누르면 제목·그림도 그 화면 것으로 (전엔 내용만 바뀌고 제목은 처음 연 화면 이름에 머묾)


# 현재 보이는 가장 안쪽 페이지 (묶음 안의 탭까지)
func _cur() -> Control:
	var c := tabs.get_current_tab_control()
	while c is TabContainer:
		c = (c as TabContainer).get_current_tab_control()
	return c


var _pages := {}   # Added: C-447


func _find_page(nm: String) -> Node:
	# Removed: return tabs.find_child(nm, true, false)
	if not _ready_done:   # 만드는 중에는 페이지가 스크롤·묶음 안으로 옮겨짐
		return tabs.find_child(nm, true, false)
	if not _pages.has(nm):   # Modified: C-447 — 0.1초마다 화면 전체를 뒤져 찾던 것
		_pages[nm] = tabs.find_child(nm, true, false)
	return _pages[nm]


# Added: 효과음 (tools/gen_sfx.py 로 생성). 설정의 음소거로 끔
var sfx_mute := false
var _sfx_players := {}


func _battle_sfx(nm: String) -> void:   # Added: 전투 효과음 — 절전 중엔 끔
	if sleep_layer == null or not sleep_layer.visible:
		_sfx(nm)


func _buzz(ms: int) -> int:   # Added: C-553 — 휴대폰 진동. 드물고 큰 순간에만 (SSR 이상 등장, 새 월드). 울린 길이를 돌려줌
	if not view_opt["buzz"] or ms <= 0:
		return 0
	Input.vibrate_handheld(ms)   # PC 에서는 아무 일도 없음. Android 로 내보낼 때 VIBRATE 권한이 필요
	return ms


func _sfx(nm: String, pitch := 1.0) -> void:   # Modified: C-451 — pitch: 소환 등급이 오를수록 높은 음
	if sfx_mute:
		return
	if not _sfx_players.has(nm):
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/sfx/%s.wav" % nm)
		if nm == "hit":   # Added: C-615 — 1분에 108번 나는 소리. 세 가지를 섞고 높이·크기도 조금씩 다르게
			var rz := AudioStreamRandomizer.new()
			for hs in [p.stream, load("res://assets/sfx/hit_2.wav"), load("res://assets/sfx/hit_3.wav")]:
				rz.add_stream(-1, hs)
			rz.random_pitch = 1.1
			rz.random_volume_offset_db = 2.0
			p.stream = rz
		add_child(p)
		_sfx_players[nm] = p
	_sfx_players[nm].volume_db = linear_to_db(maxf(float(vol["sfx"]), 0.0001))   # Added: 효과음 음량
	_sfx_players[nm].pitch_scale = pitch   # Added: C-451
	_sfx_players[nm].play()


# Added: 배경 음악 (tools/gen_sfx.py 의 bgm.wav, 16초 루프). 설정에서 끔
const BGM_DB := -5.0   # Modified: C-618 (-10) — 음악이 효과음보다 작아 묻히던 것
var bgm: AudioStreamPlayer


# Added: 음량 설정 (0~1, 0이면 끔) — 세이브와 별도 파일(user://settings.cfg)에 저장해 다음 실행에도 유지
const SETTINGS_PATH := "user://settings.cfg"
var vol := {"bgm": 1.0, "sfx": 1.0}


func _load_vol() -> void:
	var c := ConfigFile.new()
	if c.load(SETTINGS_PATH) == OK:
		for k in vol:
			vol[k] = clampf(float(c.get_value("sound", k, 1.0)), 0.0, 1.0)
		time_scale = clampf(float(c.get_value("game", "time_scale", 1.0)), 1.0, 100.0)   # Added: 고른 시간 배율 유지
		if bool(c.get_value("video", "fullscreen", false)) and DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:   # Added: 저장된 전체 화면 적용
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		for k in view_opt:   # Added: C-153
			view_opt[k] = bool(c.get_value("view", k, view_opt[k]))
	sfx_mute = float(vol["sfx"]) <= 0.0
	_fps()


var view_opt := {"dmg": true, "shake": true, "fx": true, "fps30": false, "sleep": OS.has_feature("mobile"), "buzz": OS.has_feature("mobile"), "bgmute": true}   # Modified: C-619 — bgmute   # Modified: C-553 — 진동   # Modified: C-549 — 이펙트 끄기, 자동 절전 (휴대폰만 처음부터 켜짐)   # Added: C-153 — 피해 숫자·화면 흔들림·30프레임


func _fps() -> void:
	# Removed: Engine.max_fps = 30 if view_opt["fps30"] else 0
	Engine.max_fps = 10 if _sleeping() else 30 if view_opt["fps30"] else 60 if OS.has_feature("mobile") else 0   # Modified: C-552 — 120Hz 휴대폰에서 초당 120번 그려 배터리를 두 배로 쓰던 것   # Modified: C-324 — 절전


func _set_vol(k: String, v: float) -> void:
	vol[k] = v
	sfx_mute = float(vol["sfx"]) <= 0.0
	if bgm != null:
		bgm.stream_paused = float(vol["bgm"]) <= 0.0
		bgm.volume_db = BGM_DB + linear_to_db(maxf(float(vol["bgm"]), 0.0001))
	_cfg_save("sound", k, v)   # Modified: 다른 설정(전체 화면)을 지우지 않게 읽고 고쳐 저장
	# var c := ConfigFile.new()   # Removed
	# for kk in vol:
	# 	c.set_value("sound", kk, vol[kk])
	# c.save(SETTINGS_PATH)


func _cfg_save(sec: String, k: String, v: Variant) -> void:   # Added: 설정 파일 한 값만 바꿔 저장
	if get_tree().get_script() != null:   # Added: C-120 — 점검·캡처에서는 설정도 쓰지 않음 (_save 와 같은 이유)
		return
	var c := ConfigFile.new()
	c.load(SETTINGS_PATH)
	c.set_value(sec, k, v)
	c.save(SETTINGS_PATH)


# Added: 전체 화면 (F11 · Alt+Enter · 설정 체크박스), 설정 파일에 저장
var full_cb: BaseButton   # Modified: C-153


func _set_full(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
	if full_cb != null:
		full_cb.set_pressed_no_signal(on)
	_cfg_save("video", "fullscreen", on)


func _start_bgm() -> void:
	_load_vol()   # Added
	bgm = AudioStreamPlayer.new()
	bgm.stream = load("res://assets/sfx/bgm.wav")
	bgm.volume_db = -40.0   # Modified: 시작 때 갑자기 크게 나지 않게 2초 동안 서서히 키움
	bgm.finished.connect(bgm.play)   # 끝나면 다시 (루프)
	add_child(bgm)
	bgm.play()
	bgm.stream_paused = float(vol["bgm"]) <= 0.0   # Added: 저장된 음량 0이면 꺼진 채 시작
	create_tween().tween_property(bgm, "volume_db", BGM_DB + linear_to_db(maxf(float(vol["bgm"]), 0.0001)), 2.0)   # Modified: 저장된 음량까지


# Added: C-456 — 월드마다 다른 배경 음악 (월드 1 은 bgm.wav, 나머지는 tools/gen_bgm.py). 환생 뒤 월드를 빠르게 지나갈 때 곡이 자꾸 바뀌지 않게 8초 머문 뒤에
var _bgm_w := 1
var _bgm_at := 0


static func bgm_path(w: int) -> String:
	return "res://assets/sfx/bgm.wav" if w <= 1 else "res://assets/sfx/bgm_%d.ogg" % w


func _bgm_world(w: int) -> void:
	if bgm == null or w == _bgm_w:
		_bgm_at = 0
		return
	if _bgm_at == 0:
		_bgm_at = Time.get_ticks_msec()
	if Time.get_ticks_msec() - _bgm_at < 8000:
		return
	_bgm_w = w
	_bgm_at = 0
	var tw := create_tween()
	tw.tween_property(bgm, "volume_db", -50.0, 1.2)
	tw.tween_callback(func():
		bgm.stream = load(bgm_path(w))
		bgm.play()
		bgm.stream_paused = float(vol["bgm"]) <= 0.0)
	tw.tween_method(func(k: float): bgm.volume_db = BGM_DB + linear_to_db(maxf(float(vol["bgm"]) * k, 0.0001)), 0.0, 1.0, 1.5)


const BTN_MIN_H := 48.0   # Added: UI 평가 (tests/ui_audit.gd 기준)


func _btn(parent: Node, text: String, fn: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(fn)
	b.pressed.connect(_sfx.bind("click"))   # Added: 클릭음
	b.custom_minimum_size.y = BTN_MIN_H   # Added: UI 평가 — 기본 버튼 높이 34px(폰에서 약 17dp)이라 누르기 작음 → 48px. 따로 크기를 정한 버튼은 그 값이 덮어씀
	parent.add_child(b)
	return b


func _skill_slot(b: Button) -> void:   # Added: C-43 — 네모 스킬 칸 (장르 공통: 그림 + 위에서 걷히는 가림막 + 남은 초)
	b.custom_minimum_size = Vector2(66, 66)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_color_override("icon_disabled_color", Color.WHITE)
	b.add_theme_stylebox_override("disabled", UiTheme.tex("tab_off", 12, 6))
	b.clip_contents = true
	var sh := ColorRect.new()
	sh.name = "cd"
	# Removed: sh.color = Color(0.02, 0.03, 0.08, 0.55)
	sh.color = Color(0.02, 0.03, 0.08, 0.34)   # Modified: C-517 — 푸른 스킬이 파란 칸에 묻혀 무엇인지 안 보이던 것
	sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 4)
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sh)
	var on := Panel.new()   # Added: C-200 — 효과가 도는 동안 빛나는 테두리
	on.name = "on"
	on.visible = false
	on.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	on.add_theme_stylebox_override("panel", UiTheme.box(Color(0, 0, 0, 0), Color("7dff9a"), 10, 4))
	b.add_child(on)
	var l := Label.new()
	l.name = "sec"
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Removed: l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM   # Modified: C-200 — 숫자가 얼굴·그림 가운데를 가리던 것
	# Removed: l.add_theme_font_size_override("font_size", 22)
	l.add_theme_font_size_override("font_size", 20)   # Modified: C-200
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08))
	b.add_child(l)


func _skill_slot_col(b: Button, col: Color) -> void:   # Added: C-200 — 등급 색 바탕 (어두운 남색 위에서 그림이 묻히던 것)
	for st in ["normal", "hover", "pressed", "disabled"]:
		# Removed: var sb := UiTheme.box(col.darkened(0.5 if st == "hover" else 0.62), col, 10, 2)
		var sb := UiTheme.box(_deep(col, 0.5 if st == "hover" else 0.62), col, 10, 2)   # Modified: C-221
		sb.set_content_margin_all(5)
		b.add_theme_stylebox_override(st, sb)


func _tint(c: Control, nm: String, col: Color) -> void:   # Added: C-527 — 같은 색을 0.1초마다 다시 넣으면 엔진이 글자를 매번 새로 계산함 → 바뀔 때만
	if not c.has_theme_color_override(nm) or c.get_theme_color(nm) != col:
		c.add_theme_color_override(nm, col)


func _skill_slot_set(b: Button, left: float, cd: float, cd_max: float) -> void:   # left: 효과가 남은 초
	var sh: ColorRect = b.get_node("cd")
	sh.visible = cd > 0.0 and left <= 0.0
	sh.anchor_top = 1.0 - clampf(cd / maxf(cd_max, 0.1), 0.0, 1.0)
	var l: Label = b.get_node("sec")
	l.text = "%.0f" % ceilf(left if left > 0.0 else cd) if left > 0.0 or cd > 0.0 else ""
	_tint(l, "font_color", Color("7dff9a") if left > 0.0 else Color.WHITE)   # Modified: C-527
	b.disabled = cd > 0.0
	(b.get_node("on") as Panel).visible = left > 0.0   # Added: C-200


var _side_cols: Array[Control] = []   # Added: C-118 — 전투 화면 양옆 버튼 열
var _ct_page := false   # Added: C-118 — 싸움이 끝나면 보던 메뉴로 돌아갈지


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
	battle.visible = false   # Modified: 전투 화면 위 겹침 글로 대체 (코드는 유지)
	root.add_child(battle)
	battle_view = BattleView.new()   # Added: 임시 도형 전투 화면
	# Removed: battle_view.contest_start.connect(func(): main_area.visible = true)   # Added: C-78 — 메뉴를 크게 펼쳤어도 싸우는 장면은 보이게
	battle_view.contest_start.connect(_contest_open)   # Modified: C-118 — 싸우는 동안 전투를 화면 가득
	# Removed: battle_view.contest_done.connect(func(): _layout_page(page_area.visible))
	battle_view.contest_done.connect(_contest_close)   # Modified: C-118
	battle_view.on_hidden_flash = func(txt: String):   # Added: C-78
		if txt.begins_with("LEVEL UP"):
			return
		# Removed: page_toast.text = "  " + txt
		_page_note(txt)   # Modified: C-544
	battle_view.on_fail = func():   # Added: C-85 — 초반에 다이아를 쥔 채 막히면 보스마다 한 번 강해지는 방법을 띄움
		if battle_view._fail_new:   # Added: C-451 — 막힌 보스에 거듭 도전할 때마다 울리지 않게 보스마다 한 번
			_battle_sfx("fail")
		var gk := "guide%d" % game.g
		if game.best < 1000 and game.gems >= 1000.0 and not _offered.has(gk) and not _modal_open() and (not page_area.visible or page_title.text == HOME_PAGE):   # Modified: C-124 — 소환하는 중에 끼어들던 것
			_offered[gk] = true
			# Removed: _grow_guide()
			while battle_view._fail_t > 0.0:   # Modified: C-197 — "도전 실패" 연출을 덮던 것 → 끝나면 엶
				await get_tree().process_frame
			if _at_wall() and not _modal_open() and (not page_area.visible or page_title.text == HOME_PAGE):
				_grow_guide()
	battle_view.on_stage = func(): _open_page("도감")   # Added: 스테이지 글 → 월드 지도(도감)
	# Removed: battle_view.on_toast = func(txt: String): _open_page("업적" if txt.begins_with("업적") else "일일")
	# Removed: battle_view.on_toast = func(txt: String): _open_page(txt.get_slice("[", 1).get_slice("]", 0) if txt.begins_with("도감 [") else ("업적" if txt.begins_with("업적") else "일일"))   # Modified: 새 아이템 발견 알림 → 그 시스템 화면   # Added: 알림 띠 누르면 해당 화면
	# Removed: battle_view.on_toast = func(txt: String): if not txt.ends_with("개방"): _open_page(txt.get_slice("[", 1).get_slice("]", 0) if txt.begins_with("도감 [") else ("업적" if txt.begins_with("업적") else "일일"))   # Modified: 새 아이템 발견 알림 → 그 시스템 화면   # Added: 알림 띠 누르면 해당 화면   # Modified: C-161 — 잠금 안내는 눌러도 그대로
	# Removed: battle_view.on_toast = func(txt: String): if not txt.ends_with("개방"): _open_page("도전" if txt.begins_with("원정") else "특성" if txt.begins_with("시련") else txt.get_slice("[", 1).get_slice("]", 0) if txt.begins_with("도감 [") else ("업적" if txt.begins_with("업적") else "일일"))   # Modified: 새 아이템 발견 알림 → 그 시스템 화면   # Added: 알림 띠 누르면 해당 화면   # Modified: C-161 — 잠금 안내는 눌러도 그대로 / C-182
	# Removed: battle_view.on_toast = func(txt: String): if not txt.ends_with("개방"): _open_page("도전" if txt.begins_with("원정") else "특성" if txt.begins_with("자동 소환") or txt.begins_with("시련") else txt.get_slice("[", 1).get_slice("]", 0) if txt.begins_with("도감 [") else ("업적" if txt.begins_with("업적") else "일일"))   # Modified: 새 아이템 발견 알림 → 그 시스템 화면   # Added: 알림 띠 누르면 해당 화면   # Modified: C-161 — 잠금 안내는 눌러도 그대로 / C-182   # Modified: C-192
	battle_view.on_toast = func(txt: String): if not txt.ends_with("개방"): _open_page("도전" if txt.begins_with("원정") else "특성" if txt.begins_with("자동 소환") else HOME_PAGE if txt.begins_with("승급") else txt.get_slice("[", 1).get_slice("]", 0) if txt.begins_with("도감 [") else ("업적" if txt.begins_with("업적") else "일일"))   # Modified: 새 아이템 발견 알림 → 그 시스템 화면   # Added: 알림 띠 누르면 해당 화면   # Modified: C-161 — 잠금 안내는 눌러도 그대로 / C-182   # Modified: C-192   # Modified: C-211
	battle_view.on_goblin = func(): _event_press(0)   # Added: C-188
	battle_view.on_tap = func() -> bool:   # Added: 탭 공격 (Modified: 첫 탭에 안내 끄고 기억)
		if battle_view.tap_hint:
			battle_view.tap_hint = false
			_cfg_save("tip", "tap", true)
		return game.tap()
	var tcfg := ConfigFile.new()   # Added: 탭 안내는 한 번도 안 눌러 본 사람에게만
	tcfg.load(SETTINGS_PATH)
	battle_view.tap_hint = not bool(tcfg.get_value("tip", "tap", false))
	page_big = bool(tcfg.get_value("view", "page_big", false)) and get_tree().get_script() == null   # Added: C-120
	battle_view.opt = view_opt   # Added: C-153
	battle_view.sfx = _battle_sfx   # Added: 타격음·보스 처치음 연결
	root.add_child(battle_view)
	battle_view.size_flags_vertical = Control.SIZE_EXPAND_FILL   # Added: 메인 화면에서 남는 세로 공간을 전투 화면이 차지
	var side := VBoxContainer.new()   # Added: 전투 화면 왼쪽 빠른 아이콘 열 (보편적인 방치형의 이벤트 사이드바)
	side.position = Vector2(10, 72)
	side.add_theme_constant_override("separation", 3)   # Modified: 6→3 (칩이 늘어 아래 동료 머리와 닿지 않게)
	battle_view.add_child(side)
	# for it in [["일일", "출석·미션"], ["패스", "패스"], ["업적", "업적"]]:   # Removed
	# for it in [["일일", "미션"], ["패스", "패스"], ["업적", "업적"]]:   # Modified: 64폭 작은 버튼에 "출석·미션" 이 빽빽 — 메뉴 이름과 같은 "미션"
	for it in [["일일", "미션"], ["이벤트", "이벤트"], ["패스", "패스"]]:   # Modified: G-4 — 장르 공통 왼쪽 [이벤트] 아이콘 (업적은 미션 묶음 안에 그대로)
		var qb := _btn(side, it[1], func(): _close_page() if page_area.visible and page_title.text == it[0] else _open_page(it[0]))
		# qb.custom_minimum_size = Vector2(84, 30)   # Removed
		qb.custom_minimum_size = Vector2(64, 50)   # Modified: 세로 화면 장르 표준 — 아이콘 위·글자 아래 작은 네모 버튼 (전투 화면을 덜 가림)
		qb.add_theme_font_size_override("font_size", 16)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)   # C-552 (14)
		qb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		qb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		qb.expand_icon = true
		# Removed: qb.add_theme_constant_override("icon_max_width", 26)
		qb.custom_minimum_size = Vector2(64, 60)   # Modified: C-5 — 상자를 빼고 그림을 크게
		qb.add_theme_constant_override("icon_max_width", 40)
		UiTheme.overlay(qb, true)
		var ip := "res://assets/icons/tab_%s.png" % it[0]
		if ResourceLoader.exists(ip):
			qb.icon = UiTheme.icon(ip)   # Modified: 그래픽 개편
		var dt := Panel.new()
		var dsb := UiTheme.dot_box()   # Modified: C-427
		# Removed: dsb.bg_color = Color(0.95, 0.2, 0.2); dsb.set_corner_radius_all(5)
		dt.add_theme_stylebox_override("panel", dsb)
		dt.size = Vector2(14, 14)   # Modified: C-427 (10)
		dt.position = Vector2(56, -2)   # Modified: 76 → 56 (버튼 폭 64)
		dt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		qb.add_child(dt)
		side_dots[it[0]] = dt
		side_btns[it[0]] = qb   # Added: G-6
	var rside := VBoxContainer.new()   # Added: 전투 화면 오른쪽 열 — 우편함·빠른 사냥 (방치형 공통)
	_side_cols = [side, rside]   # Added: C-118
	rside.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	rside.offset_left = -76
	rside.offset_right = -4   # Added: 새 게임의 긴 글이 화면 밖으로 밀려 잘리던 것 — 넓어지면 왼쪽으로
	rside.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	# Removed: rside.offset_top = 110
	rside.offset_top = 70   # Modified: C-54 — [캐릭터 정보] 자리가 비어 왼쪽 열과 높이를 맞춤
	rside.add_theme_constant_override("separation", 4)
	battle_view.add_child(rside)
	mail_btn = _btn(rside, "우편", _mail_popup)
	qh_btn = _btn(rside, "빠른 사냥", _qh_popup)
	lim_btn = _btn(rside, "", func():   # Added: BM — 한정 패키지: 먼저 닫히는 것의 남은 시간
		_open_page("상점")
		_shop_go("한정"))
	lim_btn.custom_minimum_size = Vector2(66, 60)
	lim_btn.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
	lim_btn.icon = UiTheme.icon("res://assets/art/chest.png")
	lim_btn.expand_icon = true
	lim_btn.add_theme_constant_override("icon_max_width", 40)
	lim_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	lim_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.overlay(lim_btn, true)
	for rb in [mail_btn, qh_btn]:
		rb.custom_minimum_size = Vector2(66, 48)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)
		rb.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
		var rart := "tab_우편" if rb == mail_btn else "tab_사냥"   # Added: C-5 — 왼쪽 열과 같은 그림 버튼
		if ResourceLoader.exists("res://assets/art/%s.png" % rart):
			# Removed: rb.icon = UiTheme.icon("res://assets/art/%s.png" % rart, 40)
			rb.icon = UiTheme.icon("res://assets/art/%s.png" % rart)   # Modified: C-90 — 왼쪽 열과 같은 크기·간격 (그림과 글자가 떨어져 있던 것)
			rb.expand_icon = true
			rb.custom_minimum_size = Vector2(66, 60)
			rb.add_theme_constant_override("icon_max_width", 40)
			rb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			rb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UiTheme.overlay(rb, true)
	mail_dot = Panel.new()
	# Removed: var mdsb := StyleBoxFlat.new() (빨간 원, 모서리 5)
	var mdsb := UiTheme.dot_box()   # Modified: C-427 — 납작한 점 → 흰 테두리와 그림자가 있는 알림 점
	mail_dot.add_theme_stylebox_override("panel", mdsb)
	# Removed: mail_dot.size = Vector2(10, 10)
	mail_dot.size = Vector2(14, 14)   # Modified: C-427
	mail_dot.position = Vector2(58, -2)
	mail_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Removed: mail_btn.add_child(mail_dot)
	mail_btn.add_child(mail_dot)
	qh_dot = mail_dot.duplicate()   # Added: C-43 — 무료가 남으면 글 대신 빨간 점
	qh_btn.add_child(qh_dot)
	# Removed: speed_btn = _btn(side, …)
	speed_btn = _btn(rside, "", func():   # Modified: C-5 — 왼쪽 7개 → 양쪽으로 나눔 / Added: 배속 버튼 (2배속 구매 시 켜고 끄기, 미구매면 상점으로)
		if game.owned["speed2x"]:
			game.speed_on = not game.speed_on
		else:
			_open_page("상점")
			# Removed: _shop_go("영구")   # Added: C-156 — 배속 상품이 있는 칸으로 바로
			_shop_go("다이아")   # Modified: BM
		_refresh())
	speed_btn.custom_minimum_size = Vector2(64, 48)   # Modified: C-433 — 누르는 자리 48 (44)   # Modified: C-427 (36)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)  (옛: # Modified: 84 → 64 (세로 화면)   # Modified: 30→26 (접속 선물 칩이 늘어 아래 동료와 겹치지 않게))
	speed_btn.add_theme_font_size_override("font_size", 16)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)   # C-552 (14)
	# Removed: var sleep_btn := _btn(side, …)
	var sleep_btn := _btn(rside, "절전", func(): _sleep_on())   # Added: 절전(방치) 모드 버튼
	sleep_btn.custom_minimum_size = Vector2(64, 48)   # Modified: C-433 — 누르는 자리 48 (44)   # Modified: C-427 (36)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)  (옛: # Modified: 84 → 64   # Modified: 30→26 (접속 선물 칩이 늘어 아래 동료와 겹치지 않게))
	sleep_btn.add_theme_font_size_override("font_size", 16)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)   # C-552 (14)
	side_extra.append(sleep_btn)   # Added
	UiTheme.overlay(speed_btn, false)   # Added: C-5
	UiTheme.overlay(sleep_btn, false)
	for si in [[speed_btn, "fast"], [sleep_btn, "moon"]]:   # Added: C-199 — 글자만 있던 칩에 그림
		si[0].icon = UiTheme.icon("res://assets/art/%s.png" % si[1], 20)
	for ec in [["cp", "stat_3"], ["dash", "tab_특성"]]:   # Added: C-203 — 돌발 이벤트 버프(각성·질풍) 남은 시간
		var eb := _btn(rside, "", func(): pass)
		eb.custom_minimum_size = Vector2(74, 48)   # Modified: C-433 — 누르는 자리 48 (36)
		eb.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
		eb.icon = UiTheme.icon("res://assets/art/%s.png" % ec[1], 20)
		eb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		eb.visible = false
		_chip_lit(eb, true)
		_ev_chips.append(eb)
	gift_btn = _btn(side, "", func():   # Added: 접속 선물 칩 — 남은 시간 / 받기
		# Removed: var gg := Daily.claim_gift(game)
		# Removed: if gg > 0.0:
			# Removed: battle_view.flash("접속 선물  다이아 +%s" % NumFmt.korean(gg))
			# Removed: _sfx("enhance")
		# Removed: _refresh())
		_claim("접속 선물", func(): Daily.claim_gift(game)))   # Modified: C-130 — 글 → 보상 창
	gift_btn.custom_minimum_size = Vector2(64, 48)   # Modified: C-433 — 누르는 자리 48 (36)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)  (옛: # Modified: 84 → 64   # Modified: 30→26 (접속 선물 칩이 늘어 아래 동료와 겹치지 않게))
	gift_btn.add_theme_font_size_override("font_size", 16)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)   # C-552 (14)
	# Removed: UiTheme.overlay(gift_btn, false)   # Added: C-5
	UiTheme.overlay(gift_btn, false)
	gift_btn.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 20)   # Added: C-43 — 무엇의 시간인지 그림으로
	for bk in ["gold", "atk"]:   # Added: 버프 칩 — 켜져 있으면 남은 시간, 꺼져 있으면 누르면 광고 보고 켜기 (상용 공통)
		var key: String = bk
		# Removed: var bb := _btn(side, "", func(): Ads.watch(game, key); _refresh())
		var bb := _btn(side, "", func():   # Modified: C-339 — 꽉 찼을 때 눌러 광고 횟수를 버리지 않게
			if Ads.full(game, key):
				# Removed: battle_view.flash("최대 2시간")
				battle_view.flash("적용 중" if key == "atk" and Ads.skip(game) else "최대 2시간")   # Modified: C-364 — 광고 제거를 사도 "광고"가 남던 것
			else:
				Ads.watch(game, key)
			_refresh())
		# Removed: bb.custom_minimum_size = Vector2(64, 36)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)
		bb.custom_minimum_size = Vector2(74, 48)   # Modified: C-433 — 누르는 자리 48 (36)   # Modified: C-199 — "118분" 이 들어가도 폭이 안 바뀌게
		bb.add_theme_font_size_override("font_size", 16)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)   # C-552 (14)
		# Removed: buff_btns[key] = bb
		buff_btns[key] = bb
		# Removed: bb.icon = UiTheme.icon("res://assets/icons/%s.png" % ("cur_gold" if key == "gold" else "stat_0"), 20)   # Added: C-43
		bb.icon = UiTheme.icon("res://assets/icons/cur_gold.png" if key == "gold" else "res://assets/art/role_1.png", 20)   # Modified: C-199 — 가는 칼은 작게 보면 안 읽힘
		UiTheme.overlay(bb, false)   # Added: C-5
		side_extra.append(bb)   # Added
	# Removed: var cpb := _btn(battle_view, "캐릭터 정보 ▸", func(): _show_cp_detail())   # Modified: 전투력 상세 → 캐릭터 정보 (장착 슬롯 창)
	var cpb := _btn(battle_view, "캐릭터 정보", func(): _show_cp_detail())   # Modified: C-43 — 큰 파란 버튼 → 다른 칩과 같은 모양
	UiTheme.overlay(cpb, false)
	cpb.visible = false   # Added: C-54 — 초상화·전투력을 누르면 되므로 버튼은 뺌
	battle_view.on_cp = _show_cp_detail
	cpb.custom_minimum_size = Vector2(0, 36)
	cpb.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	cpb.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	cpb.position += Vector2(-12, 46)
	cpb.add_theme_font_size_override("font_size", 16)   # Modified: UI-3 — 전투 화면 빠른 버튼 키움 (ui_audit: 26px 칩·11px 글자)   # C-552 (14)
	# Removed: grow_btn = _btn(battle_view, "⚡ 강해지기", func(): _grow_guide())   # Added: 보스에 막혔을 때만 보이는 성장 가이드 (상용 공통)
	grow_btn = _btn(battle_view, "강해지기", func(): _grow_guide())   # Added: 보스에 막혔을 때만 보이는 성장 가이드 (상용 공통)   # Modified: C-24 — 글 줄임
	grow_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	grow_btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	grow_btn.position += Vector2(-12, 86)
	grow_btn.add_theme_font_size_override("font_size", 16)
	# Removed: grow_btn.add_theme_color_override("font_color", UiTheme.GOLD)
	_hl(grow_btn, true)   # Modified: C-30
	grow_btn.visible = false
	var bbox := HBoxContainer.new()   # Added: G-3 — 장르 공통: 보스에 지면 [보스 도전] 버튼 + 자동 도전 토글
	# Removed: bbox.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bbox.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)   # Modified: 비판 평가 C-4 — 아래쪽이라 싸우는 캐릭터를 덮던 것 → 이름표 위 하늘 (높이는 _refresh 에서)
	bbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	# Removed: bbox.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# Removed: bbox.position.y -= 86
	battle_view.add_child(bbox)
	# Removed: boss_btn = _btn(bbox, "⚔ 보스 도전", func():
	boss_btn = _btn(bbox, "보스 도전", func():   # Modified: C-24 — 글 줄임
		game.challenge_boss()
		_refresh())
	boss_btn.add_theme_font_size_override("font_size", 18)
	boss_btn.add_theme_color_override("font_color", Color(1, 0.5, 0.4))
	boss_auto_btn = CheckButton.new()
	boss_auto_btn.text = "자동 도전"
	boss_auto_btn.custom_minimum_size.y = BTN_MIN_H
	_toggle_chip(boss_auto_btn)   # Added: C-335 — 켜 둔 스위치가 [강해지기]와 똑같은 금색 단추로 보이던 것
	boss_auto_btn.toggled.connect(func(on: bool): game.boss_auto = on)
	bbox.add_child(boss_auto_btn)
	grow_btn.get_parent().remove_child(grow_btn)   # Added: G-6 — [⚡ 강해지기]를 오른쪽 위(우편 버튼과 겹침) → 보스 도전 줄로
	grow_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	grow_btn.position = Vector2.ZERO
	bbox.add_child(grow_btn)
	bbox.visible = false
	var sk := HBoxContainer.new()   # Added: 액티브 스킬 슬롯 (전투 화면 위 겹침, 오른쪽 아래)
	sk.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	sk.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	sk.grow_vertical = Control.GROW_DIRECTION_BEGIN
	sk.position += Vector2(-10, -10)
	battle_view.add_child(sk)
	skill_auto_btn = CheckButton.new()
	skill_auto_btn.text = "AUTO"
	skill_auto_btn.custom_minimum_size.y = BTN_MIN_H   # Added: C-433
	skill_auto_btn.toggled.connect(func(on): game.skill_auto = on)
	sk.add_child(skill_auto_btn)
	skill_auto_btn.size_flags_vertical = Control.SIZE_SHRINK_END   # Added: C-200 — 화면에서 가장 크고 밝던 금색 단추 → 옆 칩과 같은 모양
	# Removed: 	UiTheme.overlay(skill_auto_btn, false)
	# Removed: 	for ast in ["pressed", "hover_pressed"]:
	# Removed: 		var asb := UiTheme.box(Color(0.32, 0.2, 0.03, 0.85), UiTheme.GOLD, 12, 2)
	# Removed: 		asb.set_content_margin_all(6)
	# Removed: 		skill_auto_btn.add_theme_stylebox_override(ast, asb)
	# Removed: 	for acn in ["font_pressed_color", "font_hover_pressed_color"]:
	# Removed: 		skill_auto_btn.add_theme_color_override(acn, UiTheme.GOLD)
	_toggle_chip(skill_auto_btn)   # Modified: C-335
	for i in range(PlayerGame.SKILLS.size()):
		var sb := _btn(sk, "", func():
			game.cast_skill(i)   # Modified: 연출은 _refresh 에서 발동 감지로 (자동 스킬도 연출)
			# battle_view.flash(...)   # Removed: 스킬 연출(skill_fx)로 교체
			_refresh())
		# Removed: sb.custom_minimum_size = Vector2(96, 56)
		_skill_slot(sb)   # Modified: C-43 — 이름·초 글 칸 → 네모 그림 + 쿨타임 가림막
		for ick in HUG:   # Added: C-517 — 가는 스킬 그림이 작은 칸에서 칙칙하던 것
			sb.add_theme_color_override(ick, Color(1.45, 1.45, 1.45))
		sb.add_theme_font_size_override("font_size", 16)   # Added: "회오리"가 잘리지 않게   # C-552 (15)
		sb.clip_text = true   # Added: 긴 도감 스킬 이름("밀림 대족장의 회오리")이 버튼을 밀어 넓히지 않게
		sb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		sb.tooltip_text = "단축키 %d" % (i + 1)   # Added: 키보드 단축키 안내
		# Removed: var ip := "res://assets/icons/sys_1.png"
		var ip := "res://assets/icons/skill_%d.png" % i   # Modified: 스킬마다 다른 아이콘
		if not ResourceLoader.exists(ip):
			ip = "res://assets/icons/sys_1.png"
		if ResourceLoader.exists(ip):
			# Removed: sb.icon = UiTheme.icon(ip, 32)   # Modified: 그래픽 개편
			sb.icon = UiTheme.icon(ip, 50)   # Modified: C-43
		skill_btns.append(sb)
	var csk := HBoxContainer.new()   # Added: 편성 동료 스킬 (왼쪽 아래) — 영웅마다 자기 스킬 버튼, AUTO 가 꺼져 있으면 직접 눌러 발동
	csk.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	csk.grow_vertical = Control.GROW_DIRECTION_BEGIN
	csk.position += Vector2(8, -10)
	csk.add_theme_constant_override("separation", 4)
	battle_view.add_child(csk)
	for ci in range(Companions.SLOTS):
		var cb := _btn(csk, "", func():
			var pid: Array = Companions.party(game)
			if ci < pid.size():
				Companions.cast(game, pid[ci])
			_refresh())
		# Removed: cb.custom_minimum_size = Vector2(88, 56)
		_skill_slot(cb)   # Modified: C-43
		cb.clip_text = true
		cb.expand_icon = false
		cb.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
		cb.visible = false
		comp_sk_btns.append(cb)
	bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 22)
	bar.visible = false   # Modified: 전투 화면 위 겹침 막대로 대체
	root.add_child(bar)
	world_label = Label.new()
	world_label.visible = false   # Modified: 전투 화면 위 겹침 글로 대체
	root.add_child(world_label)
	var qbox := _card(root)   # Added: 가이드 퀘스트 카드 (전투 화면 바로 아래)
	var qrow := HBoxContainer.new()
	qbox.add_child(qrow)
	quest_card = qbox.get_parent()   # Added: C-30
	event_box = HBoxContainer.new()   # Added: C-30 — 돌발 이벤트는 퀘스트 줄 자리에 (환생 버튼과 한 줄이라 화면보다 넓어져 오른쪽이 잘리고, 뜰 때마다 아래가 밀리던 것)
	event_card = _card(root).get_parent()
	event_card.get_child(0).add_child(event_box)
	var esb := UiTheme.box(Color("4a2f6e"), UiTheme.GOLD, 10, 2)   # Added: C-202 — 퀘스트 줄과 같은 색이라 온 줄 모르던 것
	esb.content_margin_left = 12
	esb.content_margin_right = 12
	esb.content_margin_top = 8
	esb.content_margin_bottom = 8
	event_card.add_theme_stylebox_override("panel", esb)
	event_card.visible = false
	quest_label = Label.new()
	quest_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quest_label.add_theme_font_size_override("font_size", 16)
	# qrow.add_child(quest_label)   # Removed
	var qcol := VBoxContainer.new()   # Added: 퀘스트 글 아래 얇은 진행 막대 (장르 표준)
	qcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	qcol.add_theme_constant_override("separation", 2)
	qrow.add_child(qcol)
	# Removed: qcol.add_child(quest_label)
	var qtop := HBoxContainer.new()   # Modified: C-439 — 글 오른쪽에 열 칸 표시 (다 차면 큰 보상)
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
	quest_prog = ProgressBar.new()
	quest_prog.show_percentage = false
	# Removed: quest_prog.custom_minimum_size.y = 6
	quest_prog.custom_minimum_size.y = 20   # Modified: C-202 — 가늘어 안 보이던 막대 → 안에 "3 / 10"
	qcol.alignment = BoxContainer.ALIGNMENT_CENTER
	var qfill := StyleBoxFlat.new()
	# Removed: qfill.bg_color = UiTheme.GOLD
	qfill.bg_color = UiTheme.BAR   # Modified: C-358
	# Removed: quest_prog.add_theme_stylebox_override("fill", qfill)
	quest_prog.add_theme_stylebox_override("fill", UiTheme.bar_fill(UiTheme.BAR, 4))   # Modified: C-427
	var qbg := StyleBoxFlat.new()
	qbg.bg_color = Color(0.05, 0.05, 0.12)
	quest_prog.add_theme_stylebox_override("background", qbg)
	# Removed: qcol.add_child(quest_prog)
	qcol.add_child(quest_prog)
	for qsb in [qfill, qbg]:   # Added: C-202
		qsb.set_corner_radius_all(6)
	quest_num = _bar_text(quest_prog)
	quest_gem = HBoxContainer.new()   # Added: C-202 — 끝내기 전에도 보상이 보이게
	quest_gem.add_theme_constant_override("separation", 3)
	qrow.add_child(quest_gem)
	_pic(quest_gem, UiTheme.icon("res://assets/icons/cur_gem.png", 24), 24)
	var qgl := Label.new()
	qgl.text = str(int(Tutorial.QUEST_GEMS))
	qgl.add_theme_font_size_override("font_size", 16)
	quest_gem.add_child(qgl)
	quest_gem.set_meta("n", qgl)   # Added: C-439
	quest_btn = _btn(qrow, "보상 받기", func():
		if not Tutorial.quest_ready(game):   # Added: 아직이면 바로 가기 (스테이지 → 성장, 소환 → 소환)
			# Removed: _open_page("소환" if game.quest_idx % 2 == 1 else "성장")
			var qk: String = Tutorial.quest_def(game)[0]   # Modified: C-114
			if _at_wall() and (qk in ["stage", "kill"] or (qk == "upg" and game.best_stat() < 0)):   # Modified: C-86 — 골드가 모자란 강화 퀘스트도   # Modified: C-85 — 처치 퀘스트도   # Modified: C-20 — 돌파가 막혔으면 강해지는 방법(환생·승급 등)을 바로 보여 줌
				_grow_guide()
			else:
				_open_page(Tutorial.quest_page(game))
				var qat: Array = Tutorial.grow_at(game) if qk == "grow" else []   # Added: C-407 — 골드·재료 강화는 안쪽 [강화] 탭에 있음
				if not qat.is_empty() and qat[1] == 1:
					enh_titles[qat[0]].pressed.emit()
				if Tutorial.quest_page(game) == "성장":   # Added: C-65 — 이미 성장 화면이면 눌러도 아무 일이 없던 것 → 누를 버튼을 반짝임
					var qtw := create_tween().set_loops(3)
					qtw.tween_property(grow_all_btn, "modulate", Color(1.25, 1.25, 1.25), 0.2)   # Modified: C-83 — 1.7 은 샛노랗게 타서 글자가 안 읽힘
					qtw.tween_property(grow_all_btn, "modulate", Color.WHITE, 0.2)
			return
		var qg := int(Tutorial.quest_gems(game))   # Added: C-439
		if Tutorial.claim_quest(game):
			_sfx("click" if qg <= int(Tutorial.QUEST_GEMS) else "enhance")   # Modified: C-439
			battle_view.flash("퀘스트 완료!  다이아 +%d" % qg)   # Modified: C-439
		_refresh())
	msg_box = PanelContainer.new()   # Added: 맨 글자로 떠 있던 안내·공지를 어두운 시스템 메시지 상자에 담음
	msg_box.add_theme_stylebox_override("panel", UiTheme.tex("chip", 12, 6))
	root.add_child(msg_box)
	msg_box.size_flags_vertical = Control.SIZE_EXPAND_FILL   # Added: 세로 화면 — 메뉴가 닫혀 있으면 전투 화면 아래 남는 공간을 소식 칸이 채움
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 2)
	msg_box.add_child(mv)
	hint = Label.new()
	hint.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
	mv.add_child(hint)   # Modified: root → 메시지 상자
	ticker_label = Label.new()   # Added: 가짜 서버 공지
	ticker_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ticker_label.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
	mv.add_child(ticker_label)   # Modified: root → 메시지 상자
	line_label = Label.new()
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
	mv.add_child(line_label)   # Modified: root → 메시지 상자
	# Added: 엔딩 연출 패널 (피날레 / 운영팀 메일 / 컷신). 필요할 때만 보임
	# Removed: finale_box = HBoxContainer.new()
	finale_box = PanelContainer.new()   # Modified: C-52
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
	# Removed: finale_box.add_child(finale_label)
	finale_label.add_theme_font_size_override("font_size", 22)
	finale_label.add_theme_color_override("font_color", UiTheme.GOLD)
	fcol.add_child(finale_label)
	finale_bar = _bar(fcol)[0]
	# Removed: _btn(finale_box, "막기", func(): game.cancel_payment(); _refresh())   # Modified: 결제 취소(치트 전제) → 막기
	finale_btn = _btn(frow, "막기", func():   # Modified: C-52
		if game.cancel_payment():
			battle_view.flash("막았다!")
			_sfx("hit")
		_refresh())
	finale_btn.custom_minimum_size = Vector2(150, 68)
	finale_btn.add_theme_font_size_override("font_size", 24)
	_hl(finale_btn, true)
	root.add_child(finale_box)
	# mail_box = HBoxContainer.new()   # Removed
	mail_box = HFlowContainer.new()   # Modified: 폭 1095 → 화면 폭 안 (세로 화면에서 넘침)
	mail_label = Label.new()
	mail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # Added: 긴 메일 글은 줄바꿈
	mail_label.custom_minimum_size = Vector2(620, 0)   # Added
	mail_box.add_child(mail_label)
	for i in range(PlayerGame.MAIL_ANSWERS.size()):
		_btn(mail_box, PlayerGame.MAIL_ANSWERS[i], func(): game.answer_mail(i); _refresh())
	btn_block = _btn(mail_box, "메일 차단", func(): game.block_mail(); _refresh())
	root.add_child(mail_box)
	# cut_box = HBoxContainer.new()   # Removed
	cut_box = HFlowContainer.new()   # Modified: 폭 1117 → 화면 폭 안
	cut_label = Label.new()
	cut_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# cut_label.custom_minimum_size = Vector2(900, 0)   # Removed
	cut_label.custom_minimum_size = Vector2(620, 0)   # Modified: 900 → 620 (세로 화면 폭 720 안)
	cut_box.add_child(cut_label)
	_btn(cut_box, "건너뛰기 (원정 기록 보기)", func(): game.cutscene_seen = true; _open_page("리포트"))
	root.add_child(cut_box)
	var row := HBoxContainer.new()
	root.add_child(row)
	promo_row = row   # Added: G-8
	# Removed: btn_promote = _btn(row, "승급", func(): game.promote(); _refresh())
	btn_promote = _btn(row, "승급", func():   # Modified: 루프 60회차 — 오를 수 있는 만큼 한 번에
		var pn := 0
		while game.promote():
			pn += 1
		if pn > 0:
			# Removed: battle_view.flash("승급 %d단계 → %d단" % [pn, game.tier])
			battle_view.flash("승급 %d단" % game.tier)   # Modified: C-330 — "1단계 → 1단" 은 무슨 뜻인지 모름
			_sfx("promote")   # Modified: C-614 ("enhance")   # Added: C-330 — 강화와 같은 소리와 빛 (승급만 조용하던 것)
			if grow_dg_btn.is_visible_in_tree():
				_boost(grow_dg_btn.get_parent(), "+%d" % pn)
		_refresh())
	# Removed: btn_prestige = _btn(row, "환생", func(): game.prestige(); _refresh())
	btn_prestige = _btn(row, "환생", func(): _prestige_popup())   # Modified: C-21 — 누르면 바로 초기화되던 것 → 얻는 것·처음으로 돌아가는 것을 보여 주고 확인
	# Added: 돌발 이벤트 카드 (24 문서). 미니게임은 차기, 지금은 [처리] 한 번 클릭
	# Modified: 1클릭 처리 → 종류별 조작 (event_act). 옵션 버튼은 _refresh 에서 구성
	# Removed: event_box = HBoxContainer.new() / row.add_child(event_box)   (C-30)
	buff_label = Label.new()
	row.add_child(buff_label)


# ── 시스템 페이지 (장비·스킬·동료·펫·유물): 소환 · 강화 · 전용 장비·옵션을 한곳에 ──
var sys_info: Array = []
var sys_hold: Array = []
var enh_titles: Array = []
var opt_titles: Array = []


# Added: 카드 — 둥근 패널 안에 세로 상자. 반환값에 자식을 붙인다
func _bar_text(b: ProgressBar) -> Label:   # Added: C-202 — 막대 가운데 글
	var l := Label.new()
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.08))
	l.grow_vertical = Control.GROW_DIRECTION_BOTH   # Added: C-633 — 글 칸(22)이 막대(16)보다 커서 아래로만 자라 글이 막대 밖으로 처지던 것
	b.add_child(l)
	return l


func _card(parent: Node) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 12, 8))   # Modified: 픽셀 틀
	parent.add_child(pc)
	var cv := VBoxContainer.new()
	pc.add_child(cv)
	return cv


func _segments(parent: VBoxContainer, names: Array) -> Array:   # Added: C-28 — 화면 안 나누기 [[버튼들], [상자들]]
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
			for k in range(vs.size()):
				vs[k].visible = k == i
				bs[k].set_meta("on_seg", k == i)   # Added: C-175
				_set_tab_on(bs[k], k == i)
			var up: Node = row   # Added: C-237 — 앞 칸에서 내린 자리 그대로 열리던 것
			while up != null and not up is ScrollContainer:
				up = up.get_parent()
			if up != null:
				(up as ScrollContainer).scroll_vertical = 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bs.append(b)
	for bx in vs:
		parent.add_child(bx)
	for k in range(bs.size()):   # Modified: C-39
		_set_tab_on(bs[k], k == 0)
	return [bs, vs]


var sys_stage: Array = []   # Added: C-121 — [배너 자리, 첫 상자] 종류별


# Added: C-121 — [크게] 로 볼 때 강화·옵션 탭 아래가 절반 넘게 비던 것 → 가진 것 중 좋은 다섯을 위에 크게, 칸도 크게
func _refresh_stage() -> void:
	for si in range(sys_stage.size()):
		var box: HBoxContainer = sys_stage[si][0]
		# Removed: var on: bool = page_big and not sys_stage[si][1].visible and not (si == Companions.SYS and bond_ui["box"].visible)
		var low: bool = not page_big   # Added: C-467 — 기본 크기에서도 강화·옵션 아래가 비고 무엇을 키우는지 그림이 없던 것 → 낮은 그림 줄
		var on: bool = (page_big or not enh_spare[si].any(func(sb): return sb.visible)) and not sys_stage[si][1].visible and not (si == Companions.SYS and bond_ui["box"].visible)   # Modified: C-438
		if si < enh_btns.size():
			for tb in enh_btns[si]:
				# Removed: tb.custom_minimum_size.y = 116 if page_big else 84
				# Removed: tb.custom_minimum_size.y = (144 if si == 3 else 160) if page_big else 84   # Modified: C-227 — 아래가 비던 것
				# Removed: tb.custom_minimum_size.y = [182, 206, 182, 144, 182][si] if page_big else 84   # Modified: C-261 / C-227 — 아래가 비던 것
				var sprow := 32 if enh_spare[si].any(func(sb): return sb.visible) else 0   # Added: C-343 — [합성] [분해] 줄이 나오면 화면 밖으로 잘리던 것 (펫은 진화 단추가 늘 있어 이미 뺐음)
				# Removed: tb.custom_minimum_size.y = [206, 230, 206, 206, 206][si] - sprow if page_big else 84   # Modified: P-27   # Modified: C-343 / C-261
				tb.custom_minimum_size.y = (([206, 230, 206, 206, 206][si] - sprow) * 2 - 80) / 3 if page_big else 84   # Modified: C-594 — 펼치면 휑한 네모 넷 → 한 줄에 하나씩 셋, 아래에 [모두 강화] (전체 높이는 그대로)
				(tb.get_parent() as GridContainer).columns = 1 if page_big else 2   # Added: C-594
				enh_all[si].custom_minimum_size.y = 72 if page_big else 0   # Added: C-594
				enh_all[si].add_theme_font_size_override("font_size", 24 if page_big else 17)   # Added: C-419
				if tb.get_meta("wide", false) != page_big:   # Added: C-287 — 칸만 커지고 그림과 글은 작은 화면 크기 그대로이던 것
					tb.set_meta("wide", page_big)
					tb.icon = UiTheme.icon("res://assets/icons/%s.png" % _enh_icon(si, enh_btns[si].find(tb)), 72 if page_big else 46)
					tb.add_theme_constant_override("icon_max_width", 76 if page_big else 52)
					tb.add_theme_font_size_override("font_size", 21 if page_big else 17)
					(tb.get_node("gain") as Label).add_theme_font_size_override("font_size", 22 if page_big else 18)
		if si < opt_rows.size():
			opt_rows[si][0].custom_minimum_size.y = 84 if page_big else 0
			for sl in opt_slots[si]:
				# Removed: sl[4].custom_minimum_size.y = 74 if page_big else 40
				# Removed: sl[3].custom_minimum_size.y = 74 if page_big else 40
				# Removed: sl[3].custom_minimum_size.y = 98 if page_big else 40   # Modified: C-228 — 아래가 비던 것 / C-175 — 비어 있는 줄은 그림이 숨어 낮아지던 것 → 늘 보이는 글 기준
				sl[3].custom_minimum_size.y = (128 if si == 1 else 112) if page_big else 40   # Modified: C-261 / C-228 — 아래가 비던 것 / C-175 — 비어 있는 줄은 그림이 숨어 낮아지던 것 → 늘 보이는 글 기준
				if sl[3].get_meta("wide", false) != page_big:   # Added: C-287 — 줄만 높아지고 내용은 그대로, 단추는 세로로 길쭉하던 것
					sl[3].set_meta("wide", page_big)
					sl[3].add_theme_font_size_override("font_size", 21 if page_big else 18)
					sl[4].custom_minimum_size.x = 60 if page_big else 40
					sl[0].custom_minimum_size.x = 150 if page_big else 210   # Modified: P-28
					# Removed: sl[2].custom_minimum_size.x = 100 if page_big else 112   # P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)
					for wb in [sl[0], sl[1]]:
						wb.custom_minimum_size.y = 64 if page_big else 0
						wb.size_flags_vertical = Control.SIZE_SHRINK_CENTER if page_big else Control.SIZE_FILL
		box.visible = on
		if not box.is_visible_in_tree():
			continue
		var is_c := si == Companions.SYS
		var pt := Companions.party(game)
		var own: Array = (Companions.all if is_c else Codex.list(si)).filter(func(x): return Companions.owned(game, x["id"]) if is_c else Codex.copies(game, x["id"]) > 0)
		var key := func(x) -> Array: return [int(is_c and pt.has(x["id"])), x["rarity"], Companions.star(game, x["id"]) if is_c else Codex.lv(game, x["id"])]
		own.sort_custom(func(a, b): return key.call(a) > key.call(b))
		own = own.slice(0, 5)
		box.modulate = Color(0.42, 0.42, 0.55) if own.is_empty() else Color.WHITE   # Added: C-384 — 가진 것이 없으면 그림 자리가 사라져 아래 절반이 비던 것 → 얻을 수 있는 SR 다섯을 어둡게
		if own.is_empty():
			own = (Companions.all if is_c else Codex.list(si)).filter(func(x): return x["rarity"] == 2).slice(0, 5)
		box.visible = not own.is_empty()
		var sig := str(own.map(func(x): return x["id"]), game.pool_world(), low, int(_spare_h()))   # Modified: C-467
		if own.is_empty() or box.get_meta("sig", "") == sig:
			continue
		box.set_meta("sig", sig)
		box.set_meta("low", low)   # Added: C-467
		for ch in box.get_children():
			ch.queue_free()
		_summon_banner(box, si, own)


func _build_system_pages() -> void:
	for si in range(Formulas.SYSTEM_COUNT):
		var pg := VBoxContainer.new()
		pg.name = PlayerGame.SYSTEM_NAMES[si]
		tabs.add_child(pg)
		var seg := _segments(pg, ["편성" if si == Companions.SYS else "도감", "강화", "옵션"] + (["인연"] if si == Companions.SYS else []))   # Modified: C-438   # Modified: C-28 — 긴 목록 맨 아래에 묻혀 있던 강화·옵션을 위 버튼으로
		var stg := HBoxContainer.new()   # Added: C-121
		pg.add_child(stg)
		pg.move_child(stg, 1)
		sys_stage.append([stg, seg[1][0]])
		for sb in seg[0]:
			sb.pressed.connect(_refresh_stage)
		var v: VBoxContainer = seg[1][0]
		var head := HBoxContainer.new()
		v.add_child(head)
		var ic := TextureRect.new()
		ic.texture = UiTheme.icon("res://assets/icons/sys_%d.png" % si)   # Modified: 그래픽 개편
		ic.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		head.add_child(ic)
		var il := Label.new()
		il.add_theme_font_size_override("font_size", 18)
		head.add_child(il)
		sys_info.append(il)
		head.visible = false   # Added: 비판 평가 C-19 — 소환 정보(최고 등급·확정까지)는 [소환] 화면에 같은 글이 있음
		var hl := Label.new()   # Added: 등급별 보유 장수 (비어 있는 초반에도 페이지에 내용이 있게)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		v.add_child(hl)
		sys_hold.append(hl)
		hl.visible = false   # Added: C-19
		if si == 0:   # Added: G-14 — 장르 공통: 장비 화면 맨 위에 착용 칸 6개
			# Removed: var eqr := HBoxContainer.new()
			# Removed: eqr.add_theme_constant_override("separation", 4)
			# Removed: v.add_child(eqr)
			var eqr := Control.new()   # Modified: C-134 — 크게 볼 때는 가운데 용사, 양옆에 세 칸씩 (장르 공통 착용 화면)
			eqr.custom_minimum_size.y = 156   # Modified: C-457 (140) — 장착 효과 줄이 잘리지 않게
			eqr.set_meta("big", 486)   # Modified: C-457 (446)
			eqr.set_meta("small", 156)
			banner_pics.append(eqr)
			eqr.clip_contents = true
			eqr.draw.connect(func(): _doll_draw(eqr, eqr.size))
			eqr.resized.connect(func(): _doll_place(eqr))
			v.add_child(eqr)
			# Removed: for es in EQ_SLOTS:
				# Removed: var ep := PanelContainer.new()
				# Removed: ep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# Removed: ep.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 12, 8))
				# Removed: eqr.add_child(ep)
				# Removed: var ev := VBoxContainer.new()
				# Removed: ep.add_child(ev)
				# Removed: var ei := TextureRect.new()
				# Removed: ei.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
				# Removed: ei.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
				# Removed: ei.custom_minimum_size.y = 34
				# Removed: ev.add_child(ei)
				# Removed: var el := Label.new()
				# Removed: el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				# Removed: ev.add_child(el)
				# Removed: eq_slots.append([ei, el, es[0]])
			for k in range(EQ_SLOTS.size()):   # Modified: C-60 — 글자만 등급 색이던 칸 → 등급 색 카드, 누르면 상세 창
				# Removed: var eb := _btn(eqr, "", func(): if _eq_id(0, k) != "": _codex_detail(_eq_id(0, k)))
				var eb := _btn(eqr, "", func(): if _eq_id(0, k) != "": _codex_detail(_eq_id(0, k)) else: _open_summon(0))   # Modified: C-101 — 빈 칸을 누르면 장비 소환으로
				# Removed: _tile(eb, Vector2(0, 104), 52)
				_tile(eb, Vector2(0, 112), 68)   # Modified: C-552 (76) — 글자가 커진 만큼   # Modified: C-94 — 그림이 작고 아래가 비던 것
				eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				eq_slots.append(eb)
		if PlayerGame.SYSTEM_NAMES[si] == "스킬":   # Added: G-13 — 장르 공통: 스킬 화면 맨 위에 장착 중인 스킬 칸
			# Removed: var skr := HBoxContainer.new()
			# Removed: skr.add_theme_constant_override("separation", 6)
			# Removed: v.add_child(skr)
			var skr := Control.new()   # Modified: C-135 — 크게 볼 때는 왼쪽에 용사, 오른쪽에 장착 스킬 세 칸
			skr.custom_minimum_size.y = 156
			skr.set_meta("big", 250)
			skr.set_meta("small", 156)
			banner_pics.append(skr)
			skr.clip_contents = true
			skr.draw.connect(func(): if skr.size.y > 200.0: _stage_draw(skr, skr.size, 112.0, 1.35))
			skr.resized.connect(func(): _skill_place(skr))
			v.add_child(skr)
			# Removed: for k in range(PlayerGame.SKILLS.size()):
				# Removed: var skp := PanelContainer.new()
				# Removed: skp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# Removed: skp.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 12, 8))
				# Removed: skr.add_child(skp)
				# Removed: var skh := HBoxContainer.new()
				# Removed: skp.add_child(skh)
				# Removed: var ski := TextureRect.new()
				# Removed: ski.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
				# Removed: ski.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
				# Removed: skh.add_child(ski)
				# Removed: var skl := Label.new()
				# Removed: skl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				# Removed: skl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# Removed: skh.add_child(skl)
				# Removed: sk_slots.append([ski, skl])
			for k in range(PlayerGame.SKILLS.size()):   # Modified: C-60 — 장비 칸과 같은 등급 색 카드
				var kb := _btn(skr, "", func(): if _eq_id(1, k) != "": _codex_detail(_eq_id(1, k)))
				# Removed: _tile(kb, Vector2(0, 124), 56)
				_tile(kb, Vector2(0, 132), 68)   # Modified: C-552 (76)   # Modified: C-94
				kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sk_slots.append(kb)
		# Removed: G-7/G-9 — 장르 공통: 소환은 [소환] 탭에서만 (각 화면 맨 위 소환 버튼 4개 중복)
		# var qs := HBoxContainer.new()   # 빠른 소환 줄
		# v.add_child(qs)
		# for n in [1, 10, 100]:
		# 	# Removed: _btn(qs, "소환 %d회" % n, func(): _show_summon(game.summon(si, n)))
		# 	_btn(qs, "소환 %d회\n다이아 %s" % [n, NumFmt.korean(float(n * PlayerGame.PULL_GEMS))], func(): _show_summon(game.summon(si, n)))   # Modified: 루프 67회차 — 버튼에 비용
		# # Removed: _btn(qs, "소환 최대", func(): _show_summon_all_one(si))
		# _btn(qs, "소환 최대\n가진 다이아로", func(): _show_summon_all_one(si))   # Modified: 루프 68회차 — 옆 버튼과 같은 두 줄
		# var ex := HBoxContainer.new()   # Added: 소환 레벨 · 소원 · 무료 1연 (소환 페이지에서 이동)   # Removed: G-9
		# Removed: C-19 — 소환 레벨·확정·무료 1연 줄은 [소환] 화면 카드로 옮김 (_build_summon)
		# var ex := HFlowContainer.new()   # Modified: G-9 — 소환 바로가기 버튼이 붙어 넘치면 다음 줄로
		# v.add_child(ex)
		# var go := _btn(ex, "⭐ 소환 ▶", func(): _open_page("소환"))   # Added: G-9 — 소환 탭으로 바로 가기
		# go.add_theme_color_override("font_color", UiTheme.GOLD)
		# # Removed: sumlv_btns.append(_btn(ex, "", func(): game.sumlv_up(si); _refresh()))
		# sumlv_btns.append(_btn(ex, "", func():   # Modified: 단계 보상 권을 받으면 알림
			# var n0: int = game.item_tickets.size()
			# var lv0: int = int(game.sumlv[si])   # Added: 루프 9회차 — 다이아 단계 보상 알림
			# game.sumlv_up(si)
			# if int(game.sumlv[si]) > lv0 and int(game.sumlv[si]) % Items.TICKET_EVERY == 0 and not Items.SYS.has(si):
				# battle_view.flash("소환 Lv%d 보상 — 다이아 %s!" % [int(game.sumlv[si]), NumFmt.korean(Items.sumlv_gems(int(game.sumlv[si])))])
			# if game.item_tickets.size() > n0:
				# var t: Array = game.item_tickets[-1]
				# battle_view.flash("%s 종류 %s 획득!" % [PlayerGame.SYSTEM_NAMES[si], "선택권" if t[2] else "랜덤권"])
			# _refresh()))
		# wish_btns.append(_btn(ex, "", func(): game.wish_cycle(si); _refresh()))
		# ad_free_buttons.append(_btn(ex, "무료 1연", func(): _show_summon(Ads.free_pull(game, si))))
		# Removed: if Items.SLOTS.has(si):   # Added: 개별 아이템 — 편성 칸 + 종류별 목록(도감 겸용, 안 가진 것은 ???)
		if Items.SYS.has(si):   # Modified: 동료·펫만 개별 아이템 편성
			_build_items(v, si)
		elif Codex.SYS.has(si):   # Added: 장비·유물 — 등급 도감 (codex.gd)
			_build_codex_grid(v, si)
		elif si == Companions.SYS:   # Added: 동료 — 핵심 뽑기 (companions.gd)
			_build_comp(v)
			_build_bonds(seg[1][3], seg[0][3])   # Added: C-438
		enh_titles.append(seg[0][1])   # Modified: C-28 — 제목 글 대신 위 버튼 (_apply_tab_open 이 숨기고 보임)
		opt_titles.append(seg[0][2])
		var card: Control = enh_cards[si]
		card.get_parent().remove_child(card)
		card.size_flags_horizontal = Control.SIZE_FILL
		seg[1][1].add_child(card)
		for r in opt_rows[si]:
			r.get_parent().remove_child(r)
			seg[1][2].add_child(r)
		# Removed: var enh_t := Label.new()
		# Removed: enh_t.text = "강화 (레벨 · 각성 · 초월 · 돌파)"
		# Removed: enh_t.add_theme_color_override("font_color", UiTheme.GOLD)
		# Removed: v.add_child(enh_t)
		# Removed: enh_titles.append(enh_t)
		# Removed: var card: Control = enh_cards[si]
		# Removed: card.get_parent().remove_child(card)
		# Removed: card.size_flags_horizontal = Control.SIZE_FILL
		# Removed: v.add_child(card)
		# Removed: var opt_t := Label.new()
		# Removed: opt_t.text = "전용 장비 · 옵션"
		# Removed: opt_t.add_theme_color_override("font_color", UiTheme.GOLD)
		# Removed: v.add_child(opt_t)
		# Removed: opt_titles.append(opt_t)
		# Removed: for r in opt_rows[si]:
		# Removed: r.get_parent().remove_child(r)
		# Removed: v.add_child(r)


# Added: 개별 아이템 UI (items.gd) — item_ui[시스템] = {"head": Label, "slots": HBox, "grid": [[버튼, 등급, 종류]]}
var item_ui := {}
var _seen_items := {}   # Added: 시스템별 이미 본 아이템 (새 발견 알림용)
var codex_btn: Button   # Added: 도감 달성 보상 버튼
var codex_tiles := {}   # Added: C-81 — 시스템 → 도감 요약 칸
var mon_label: Label   # Added: C-575 — 몬스터 도감 합계
var item_codex_label: Label   # Added: 도감 탭 아이템 도감 요약


func _build_items(v: VBoxContainer, si: int) -> void:
	var hb := HBoxContainer.new()
	v.add_child(hb)
	var hl := Label.new()
	hl.add_theme_color_override("font_color", UiTheme.GOLD)
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(hl)
	var own_only := CheckButton.new()   # Added: 보유만 보기 (안 가진 ??? 숨김)
	own_only.text = "보유만"
	own_only.toggled.connect(func(_on): _refresh())
	hb.add_child(own_only)
	# Removed: _btn(hb, "자동 편성", func(): Items.auto_form(game, si); _refresh())
	var tkb := _btn(hb, "", func(): _use_item_ticket(si))   # Added: 종류 선택권·랜덤권 사용 (있을 때만 보임)
	tkb.modulate = Color(1.0, 0.85, 0.3)
	var ab := _btn(hb, "자동 편성", func(): Items.auto_form(game, si); _refresh())   # Modified: 더 좋은 편성이 있으면 금색 ▲
	_btn(hb, "일괄 강화", func():   # Added: 편성한 아이템을 조각이 될 때까지 싼 것부터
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
			# Removed: b.icon = load("res://assets/icons/item_%d_%d.png" % [si, iv])
			b.icon = UiTheme.icon(Items.icon(si, k, iv))   # Modified: 등급 단계별 그림   # Modified: 그래픽 개편
			b.custom_minimum_size = Vector2(150, 52)   # Modified: UI-2 — 14px 글자에 맞춰 칸 키움
			b.add_theme_font_size_override("font_size", 16)   # Modified: UI-2 — 11px 는 폰에서 읽기 어려움 (ui_audit 작은 글자) → 14px   # C-552 (14)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			grid.append([b, k, iv])
	item_ui[si] = {"head": hl, "slots": slots, "grid": grid, "own": own_only, "auto": ab, "tk": tkb}


func _refresh_items(si: int) -> void:
	var ui: Dictionary = item_ui[si]
	var team := Items.team(game, si)
	# Removed: ui["head"].text = "편성 %d/%d칸 · 도감 %d/%d종 (전체 도감 전투력 x%s)" % [team.size(), Items.SLOTS[si], Items.discovered(game, si), Formulas.GRADE_COUNT * Items.VARIANTS, NumFmt.korean(Items.codex_mult(game))]
	ui["head"].text = "편성 %d/%d · 도감 %d/%d" % [team.size(), Items.SLOTS[si], Items.discovered(game, si), Formulas.GRADE_COUNT * Items.VARIANTS]   # Modified: C-24 — 글 줄임
	ui["head"].text += " · 등급 세트 %d/%d" % [Items.sets(game, si), Formulas.GRADE_COUNT]   # Added
	if si == 2:   # Added: 파티 시너지 안내
		# Removed: ui["head"].text += "\n%s 파티 시너지: 서로 다른 직업 3명 → 전투력 +%d%%" % ["✔" if Items.synergy(game) else "✘", int(Items.SYNERGY_PCT * 100.0)]
		ui["head"].text += "\n%s 직업 시너지 +%d%%" % ["✔" if Items.synergy(game) else "✘", int(Items.SYNERGY_PCT * 100.0)]   # Modified: C-24 — 글 줄임
	var tks: Array = game.item_tickets.filter(func(t): return int(t[0]) == si)   # Added: 이 시스템의 선택권·랜덤권
	ui["tk"].visible = not tks.is_empty()
	ui["tk"].text = "%s 사용 (%d장)" % ["종류 선택권" if tks.any(func(t): return t[2]) else "종류 랜덤권", tks.size()]
	var better := Items.auto_better(game, si)   # Added: 더 좋은 편성 추천
	ui["auto"].text = "자동 편성 ▲" if better else "자동 편성"
	ui["auto"].modulate = Color(1.0, 0.85, 0.3) if better else Color.WHITE
	var slots: HBoxContainer = ui["slots"]
	var ssig := "%s|%s" % [team, team.map(func(x): return Items.lv(game, si, int(str(x).split("_")[0]), int(str(x).split("_")[1])))]   # Added: 편성·레벨이 그대로면 칸을 다시 만들지 않음 (0.1초마다 재생성이 무거움)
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
			# Removed: b.icon = load("res://assets/icons/item_%d_%d.png" % [si, iv])
			b.icon = UiTheme.icon(Items.icon(si, k, iv))   # Modified: 등급 단계별 그림   # Modified: 그래픽 개편
			# Removed: b.modulate = GRADE_COLORS[k].lightened(0.3)
			b.add_theme_color_override("font_color", GRADE_COLORS[k].lightened(0.3))   # Modified: 글자만 등급 색 (그림 테두리가 보이게)
			b.add_theme_font_size_override("font_size", 16)   # Modified: UI-2 — 11px 는 폰에서 읽기 어려움 (ui_audit 작은 글자) → 14px   # C-552 (14)
		else:
			var e := _btn(slots, "빈 칸\n(아래 목록에서 선택)", func(): pass)
			e.disabled = true
			e.add_theme_font_size_override("font_size", 16)   # Modified: UI-2 — 11px 는 폰에서 읽기 어려움 (ui_audit 작은 글자) → 14px   # C-552 (14)
	for it in ui["grid"]:
		var b: Button = it[0]
		var k: int = it[1]
		var iv: int = it[2]
		b.visible = k <= game.pool_top()   # 아직 안 열린 월드의 등급은 숨김 (보유 화면에 🔒 안내)
		var n := Items.count(game, si, k, iv)
		if ui["own"].button_pressed and n == 0:   # Added: 보유만 보기
			b.visible = false
		var bsig := "%s|%d|%s|%s" % [n > 0, Items.lv(game, si, k, iv), team.has(Items.key(k, iv)), Items.is_upgrade(game, si, k, iv) if n > 0 else false]   # Added: 바뀐 칸만 다시 그림
		# Removed: bsig += "|%s" % Items.grade_set(game, si, k)
		bsig += "|%s|%s" % [Items.grade_set(game, si, k), n]   # Modified: 보유 수가 바뀌면 툴팁도 새로
		if b.get_meta("sig", "") == bsig:
			continue
		b.set_meta("sig", bsig)
		if n > 0:
			b.text = "%s%s\n%s Lv%d" % ["★" if team.has(Items.key(k, iv)) else ("▲" if Items.is_upgrade(game, si, k, iv) else ""), Items.name_of(si, k, iv), PlayerGame.GRADE_NAMES[k], Items.lv(game, si, k, iv)]   # Modified: 편성보다 좋으면 ▲
			if Items.grade_set(game, si, k):   # Added: 등급 세트 완성 표시
				b.text += " 세트✔"
			b.tooltip_text = "%s · 보유 %s장 · Lv %d\n편성 효과: %s +%.1f%%%s" % [Items.name_of(si, k, iv), NumFmt.count(n), Items.lv(game, si, k, iv), Items.EFFECT_NAMES[Items.EFFECT[si][iv]], Items.value(game, si, k, iv) * 100.0, "  (편성 중)" if team.has(Items.key(k, iv)) else ""]   # Added: 마우스 올리면 효과
			b.modulate = Color.WHITE
			b.add_theme_color_override("font_color", GRADE_COLORS[k].lightened(0.35))   # 등급 색 글자
			b.add_theme_color_override("icon_normal_color", Color.WHITE)
			# Removed: b.icon = load(Items.icon(si, k, iv))   # Added: 얻으면 등급 그림
			_set_icon(b, Items.icon(si, k, iv))   # Modified: 바뀔 때만 불러옴 (0.1초마다 75칸 load 가 무거움)
		else:
			b.text = "???\n%s" % PlayerGame.GRADE_NAMES[k]
			# Removed: b.tooltip_text = "아직 발견하지 못함 — [%s] 소환 또는 종류 선택권" % PlayerGame.GRADE_NAMES[k]   # Added
			b.tooltip_text = "미보유 [%s]" % PlayerGame.GRADE_NAMES[k]   # Added   # Modified: C-24 — 글 줄임
			b.modulate = Color(0.55, 0.55, 0.6)
			b.remove_theme_color_override("font_color")
			b.add_theme_color_override("icon_normal_color", Color(0, 0, 0, 0.85))   # 실루엣
			# Removed: b.icon = load(Items.icon(si, 0, iv))   # Added: 그림자는 테두리·후광 없는 기본 그림으로 (덩어리 방지)
			_set_icon(b, Items.icon(si, 0, iv))   # Modified: 바뀔 때만


# Added: 장비·유물 소환 결과 — 도감 등급별 장수 + 새로 발견한 아이템 그림
func _stage_dlg(dlg: AcceptDialog, v: VBoxContainer, title: String, col: Color) -> void:   # Added: C-138 — 소환 결과: 화면 전체, 가장 높은 등급 색 빛살, 큰 제목
	dlg.min_size = Vector2i(size)   # Modified: C-424 — 넓은 창에서도 게임 폭만큼 (get_viewport_rect)
	dlg.borderless = true
	dlg.transparent = true
	dlg.transparent_bg = true
	# Removed: var sb := StyleBoxFlat.new()
	# Removed: sb.bg_color = Color(0.03, 0.03, 0.1, 0.94)
	var sb := StyleBoxTexture.new()   # Modified: C-152 — 거의 검은 바탕 → 어둡게 물들인 월드 배경
	sb.texture = UiTheme.backdrop(game.pool_world())
	var bw := sb.texture.get_height() * float(dlg.min_size.x) / dlg.min_size.y
	sb.region_rect = Rect2((sb.texture.get_width() - bw) / 2.0, 0, bw, sb.texture.get_height())
	sb.modulate_color = Color(0.2, 0.18, 0.36)
	sb.set_content_margin_all(14)
	# Removed: sb.content_margin_bottom = 120
	sb.content_margin_bottom = 64   # Modified: C-417
	sb.content_margin_top = 56   # Added: C-295 — 카드가 많으면 제목 띠가 오른쪽 위 다이아를 가리던 것
	dlg.add_theme_stylebox_override("panel", sb)
	var gem_ic := UiTheme.icon("res://assets/icons/cur_gem.png", 38)   # Added: C-245
	var rays := Control.new()
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.draw.connect(func():
		var m := rays.size * Vector2(0.5, 0.48)
		var t := Time.get_ticks_msec() * 0.00012
		# Removed: for k in range(12):
		# Removed: var an := t + k * TAU / 12.0
		# Removed: rays.draw_colored_polygon(PackedVector2Array([m, m + Vector2.from_angle(an) * 1100.0, m + Vector2.from_angle(an + 0.22) * 1100.0]), Color(col, 0.07))
		UiTheme.rays(rays, m, 900.0, Color(col.lightened(0.2), 0.3), t * 8.0)   # Modified: C-152
		for k in range(8):
			# Removed: rays.draw_circle(m, 380.0 - k * 44.0, Color(col, 0.025)))
			rays.draw_circle(m, 380.0 - k * 44.0, Color(col, 0.025))
		# Removed: var gt := NumFmt.korean(game.gems)   # Added: C-245 — [다시 소환]이 있는 화면에 남은 다이아가 없던 것
		var gt := NumFmt.korean(floorf(game.gems))   # Modified: C-264 — "66.2" / C-245 — [다시 소환]이 있는 화면에 남은 다이아가 없던 것
		var gx := rays.size.x - 18.0 - get_theme_default_font().get_string_size(gt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		# Removed: rays.draw_texture_rect(gem_ic, Rect2(gx - 46.0, 12, 38, 38), false)
		rays.draw_texture_rect(gem_ic, Rect2(gx - 46.0, -30, 38, 38), false)   # Modified: C-295 — 위 여백만큼 올림
		# Removed: _pic_text(rays, Vector2(gx, 41), gt, 26, Color.WHITE))
		_pic_text(rays, Vector2(gx, -1), gt, 26, Color.WHITE))   # Modified: C-295 — 위 여백만큼 올림
	rays.ready.connect(func(): rays.create_tween().set_loops().tween_callback(rays.queue_redraw).set_delay(0.03))
	dlg.add_child(rays)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	dlg.add_child(v)
	# Removed: var hd := Label.new()
	# Removed: hd.text = title
	# Removed: hd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Removed: hd.add_theme_font_size_override("font_size", 34)
	# Removed: hd.add_theme_color_override("font_color", UiTheme.GOLD)
	# Removed: hd.add_theme_constant_override("outline_size", 10)
	# Removed: v.add_child(hd)
	var hd := Control.new()   # Modified: C-152 — 노란 글자 → 등급 색 리본
	hd.custom_minimum_size.y = 84
	hd.draw.connect(func():
		UiTheme.ribbon(hd, Vector2(hd.size.x / 2.0, 36.0), 380.0, 58.0, col.darkened(0.35) if col.s > 0.1 else Color("4a5a8c"))
		_mid_text(hd, 47.0, hd.size.x, title, 32, Color(1.0, 0.95, 0.75)))
	v.add_child(hd)
	# Removed: dlg.get_ok_button().custom_minimum_size = Vector2(200, 60)
	dlg.add_theme_constant_override("buttons_min_width", 270)   # Modified: C-417 — 대화 창은 단추 크기를 테마 값으로 덮어써서 작게 나오던 것
	dlg.add_theme_constant_override("buttons_min_height", 72)
	dlg.get_ok_button().add_theme_font_size_override("font_size", 23)


func _use_ticket(si: int) -> void:   # Added: C-295 — 소환 화면 단추와 결과 창의 [다시 사용]이 같이 씀
	if game.use_grade_ticket(si):
		_sfx("summon")
		_summon_popup(game.last_ticket)
	_refresh()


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
	if summon_cut and not r.has("ticket") and _top_win() == self:   # Added: C-96
		# Removed: await _summon_burst(Codex.rarities[top]["color"])
		await _summon_burst(Codex.rarities[top]["color"], top)   # Modified: BM
	# Removed: if si == Companions.SYS and summon_cut and not r.has("ticket"):   # Added: C-36 — 새 SR 이상 동료 등장 장면 (높은 등급 셋까지)
	# Removed: 	var news: Array = r.get("new_items", []).filter(func(id): return int(Companions.info(id).get("rarity", 0)) >= 2)
	# Removed: 	news.sort_custom(func(a, b): return Companions.info(a)["rarity"] > Companions.info(b)["rarity"])
	# Removed: 	for id in news.slice(0, 3):
	# Removed: 		await _comp_cut(id)
	await _new_cuts([r])   # Modified: C-452 — 동료만 나오던 것 → 장비·스킬·펫·유물도
	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "소환 결과 — %s %s회" % [PlayerGame.SYSTEM_NAMES[si], _cnt(r["n"])]
	dlg.title = "%s 소환 %s회" % [PlayerGame.SYSTEM_NAMES[si], _cnt(r["n"])]   # Modified: C-24 — 글 줄임
	var plus: float = r["got"].reduce(func(a, x): return a + float(x), 0.0) - float(r["n"])   # Added: C-172 — 소환 레벨 덤 (10회에 카드가 12장 나와 이상하던 것)
	if plus > 0.0:
		dlg.title += " +%s" % _cnt(plus)
	if r.has("ticket"):   # Added: 루프 22회차 — 등급 선택권 결과는 제목도 선택권으로
		# Removed: dlg.title = "등급 선택권 사용 — %s" % PlayerGame.SYSTEM_NAMES[si]
		# Removed: dlg.title = "등급 선택권 (%s)" % PlayerGame.SYSTEM_NAMES[si]   # Modified: C-24 — 글 줄임
		dlg.title = "%s 등급 선택권" % PlayerGame.SYSTEM_NAMES[si]   # Modified: C-306
	dlg.ok_button_text = "확인"
	# Removed: var vb := VBoxContainer.new()
	# Removed: dlg.add_child(vb)
	var vb := VBoxContainer.new()
	_stage_dlg(dlg, vb, dlg.title, Codex.rarities[top]["color"])   # Modified: C-138 — 작은 창 → 화면 전체 결과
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
	var reveal: Array = []   # Added: C-36
	var cells: Array = []   # Added: C-449
	var gain: Dictionary = r.get("gain", {})   # Added: 루프 6회차 — 뽑은 아이템을 그림 카드로 (장르 공통: 결과 창에 실제 아이템), 높은 등급부터 최대 20종
	if not gain.is_empty():
		var ids: Array = gain.keys()
		var is_cg: bool = si == Companions.SYS   # Added: 루프 7회차 — 동료는 얼굴 그림 · 동료 상세
		var rar := func(id): return int(Companions.info(id)["rarity"]) if is_cg else int(Codex.item(id)["rarity"])
		ids.sort_custom(func(a, b): return [rar.call(a), gain[a]] > [rar.call(b), gain[b]])
		var grow := HFlowContainer.new()
		grow.alignment = FlowContainer.ALIGNMENT_CENTER
		# Removed: grow.custom_minimum_size = Vector2(560, 0)
		grow.custom_minimum_size = Vector2(690, 0)   # Modified: C-138
		vb.add_child(grow)
		flow.visible = ids.size() > 10   # Added: C-36 — 몇 종 안 되면 아래 카드와 같은 말
		# Removed: for id in ids.slice(0, 20):
		# Removed: var shown: Array = ids.slice(0, 20)
		var cap := 20 if r.get("gear", []).is_empty() else 15   # Added: C-449 — 전용 장비 줄이 함께 나오면 창이 화면보다 길어지던 것
		var shown: Array = ids.slice(0, cap)
		var single := float(r["n"]) <= 10.0   # Added: C-138 — 10회까지는 "x4" 로 묶지 않고 뽑은 만큼 한 장씩
		if single:
			shown = []
			for id in ids:
				for _k in range(int(gain[id])):
					shown.append(id)
		var seen := {}
		# Added: C-417 — 많이 뽑으면 가장 높은 등급도 같은 크기라 묻히던 것 → 셋까지는 맨 위에 크게
		var rest := shown.filter(func(id): return rar.call(id) < top).size()
		var geared: bool = not r.get("gear", []).is_empty()
		var hero := 0
		if not single and top >= 2 and shown.size() - rest <= 3 and rest >= 5:
			hero = 150 if rest <= 10 and not geared else 110 if rest <= 15 or not geared else 0
		if hero > 0:   # Added: C-449 — 큰 카드 아래로 세 줄, 전용 장비 줄도 있으면 두 줄까지 (넘으면 창이 화면보다 길어짐)
			shown = shown.slice(0, shown.size() - rest + (10 if geared else 15))
		var trow := HBoxContainer.new()
		trow.alignment = BoxContainer.ALIGNMENT_CENTER
		trow.add_theme_constant_override("separation", 18)
		trow.visible = hero > 0
		vb.add_child(trow)
		vb.move_child(trow, grow.get_index())
		for id in shown:
			# Removed: var gb := _btn(grow, "x%s" % _cnt(gain[id]), func(): _comp_detail(id) if is_cg else _codex_detail(id))
			var gb := _btn(trow if hero > 0 and rar.call(id) == top else grow, "x%s" % _cnt(gain[id]), func(): _comp_detail(id) if is_cg else _codex_detail(id))   # Modified: C-417
			if is_cg:
				gb.icon = _comp_face(game, id)
				gb.expand_icon = true
				gb.custom_minimum_size = Vector2(96, 96)
			else:
				gb.icon = UiTheme.icon(Codex.icon(id))   # Modified: 그래픽 개편
			gb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			gb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			if not is_cg:
				gb.custom_minimum_size = Vector2(96, 64)
			# Removed: gb.add_theme_color_override("font_color", Codex.rarities[rar.call(id)]["color"])
			gb.add_theme_color_override("font_color", Color.WHITE)   # Modified: C-49 — 등급 색 바탕에 등급 색 글자라 안 읽히던 것
			gb.add_theme_color_override("icon_normal_color", Color.WHITE)
			gb.tooltip_text = Companions.describe(game, id) if is_cg else Codex.describe(game, id)
			# Removed: if r.get("new_items", []).has(id): gb.text = "NEW " + gb.text
			var gnm: String = Companions.info(id)["name"] if is_cg else Codex.item(id)["name"]   # Added: C-18 — 소환 결과도 등급 색 카드 + 이름
			gb.text = gnm.get_slice(" ", gnm.count(" ")) if is_cg else _two_line(gnm)
			if not is_cg:
				gb.icon = UiTheme.icon(Codex.icon(id), 60)
			# Removed: _tile(gb, Vector2(104, 132), 72 if is_cg else 60)
			# Removed: var big := 200 if ids.size() == 1 else 120 if ids.size() <= 6 else 72 if is_cg else 60   # Modified: C-66 — 몇 장 안 될 때는 크게
			# Removed: var big := 220 if shown.size() == 1 else 112 if single else 84   # Modified: C-66 — 몇 장 안 될 때는 크게. C-138: 한 줄에 다섯
			# Removed: var big := 220 if shown.size() == 1 else 112 if shown.size() <= 15 else 84   # Modified: C-172 — 100회도 열다섯 종까지는 큰 카드(동료는 전신)로, 아래 절반이 비던 것
			var big := 220 if shown.size() == 1 else 112 if shown.size() <= (10 if geared else 15) else 84   # Modified: C-417 — 전용 장비 줄이 있으면 창이 넘치던 것
			if hero > 0:   # Added: C-417
				big = hero if rar.call(id) == top else 112 if rest <= 10 else 84
			var bw: int = {220: 260, 150: 190, 110: 160}.get(big, 134)
			# Removed: _tile(gb, Vector2(104, 132) if big < 100 else Vector2(big + 40, big + 70), big)
			_tile(gb, Vector2(134, 142) if big < 100 else Vector2(bw, big + 62), big)   # Modified: C-138
			if big >= 100:
				gb.icon = _comp_face(game, id) if is_cg else UiTheme.icon(Codex.icon(id), big)
				gb.add_theme_font_size_override("font_size", 18)
				if is_cg:   # Added: C-152 — 얼굴 대신 전신이 보이는 긴 카드
					gb.icon = UiTheme.icon(Companions.illust(game, id), int(big * 1.5))
					gb.add_theme_constant_override("icon_max_width", bw - 8)
					var cw := gb.icon.get_width()   # Added: C-317 — 폭에 맞춰 줄어든 그림은 이름까지 올라가던 것 → 위를 비워 모두 같은 바닥에 섬
					var gap := cw * big * 1.5 / (bw - 8.0) - gb.icon.get_height()
					if cw > bw - 8 and gap > 0.0:
						var at := AtlasTexture.new()
						at.atlas = gb.icon
						at.region = Rect2(Vector2.ZERO, gb.icon.get_size())
						at.margin = Rect2(0, gap, 0, gap)
						gb.icon = at
					gb.custom_minimum_size.y = big * 1.5 + 56.0
			if rar.call(id) == top and top >= 2:   # Added: C-152 — 이번에 가장 좋은 것 뒤에 빛
				var glow := Control.new()
				glow.show_behind_parent = true
				glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
				glow.set_anchors_preset(Control.PRESET_FULL_RECT)
				glow.draw.connect(func():
					var gt := 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.005)
					for g in range(1, 8):
						glow.draw_style_box(UiTheme.box(Color(Codex.rarities[top]["color"].lightened(0.3), 0.13 * gt), Color(0, 0, 0, 0), 10 + g * 3), Rect2(Vector2.ZERO, glow.size).grow(g * 3.0)))
				glow.ready.connect(func(): glow.create_tween().set_loops().tween_callback(glow.queue_redraw).set_delay(0.03))
				gb.add_child(glow)
				gb.z_index = 1
			_tile_look(gb, Codex.rarities[rar.call(id)]["color"], true)
			_rar_mark(gb, rar.call(id))   # Added: C-576
			# Removed: _tile_state(gb, ("NEW x%s" if r.get("new_items", []).has(id) else "x%s") % _cnt(gain[id]), false, -1.0)
			var nw: bool = r.get("new_items", []).has(id) and not seen.has(id)   # Modified: C-138
			# Removed: seen[id] = true
			seen[id] = int(seen.get(id, 0)) + 1
			# Removed: _tile_state(gb, ("NEW" if nw else "") if single else ("NEW x%s" if nw else "x%s") % _cnt(gain[id]), false, -1.0)
			# Removed: _tile_state(gb, _n_tag(1.0 if single else float(gain[id]), nw), false, -1.0)   # Modified: C-229
			_got_state(gb, is_cg, id, _n_tag(1.0 if single else float(gain[id]), nw), float(gain[id]) - seen[id] if single else 0.0)   # Modified: C-448
			reveal.append([gb, rar.call(id)])   # Added: C-36
			cells.append([gb, is_cg, id])   # Added: C-449
		if not single and shown.size() < ids.size():   # Modified: C-449
			var more := Label.new()
			more.text = "외 %d종" % (ids.size() - shown.size())
			more.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
			grow.add_child(more)
	if not r.get("gear", []).is_empty():   # Added: C-25 — 함께 나온 동료 전용 장비 (높은 등급 주인부터 최대 5개)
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
			_rar_mark(b, int(Companions.info(ge[0])["rarity"]))   # Added: C-576
			b.add_theme_color_override("icon_normal_color", Color.WHITE)
			_tile_state(b, "전용" + (" x%s" % _cnt(ge[2]) if ge[2] > 1 else ""), false, -1.0)
	var fresh: Array = r.get("new_items", [])
	var nl := Label.new()
	# Removed: nl.text = ("NEW! 동료 %d명 합류" if si == Companions.SYS else "NEW! 도감 %d종 발견") % fresh.size() if not fresh.is_empty() else "새로 만난 것 없음 — 중복은 조각이 되어 강화에 쓰입니다"   # Modified: 동료 문구
	nl.text = ("NEW 동료 %d명" if si == Companions.SYS else "NEW %d종") % fresh.size() if not fresh.is_empty() else ""   # Modified: 동료 문구   # Modified: C-24 — 글 줄임
	# Removed: nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Removed: nl.visible = not fresh.is_empty()   # Added: C-49 — 빈 줄이 자리를 차지하던 것
	nl.visible = not fresh.is_empty() and (gain.is_empty() or gain.size() > 20)   # Modified: C-229 — 카드마다 NEW 가 있으면 같은 말
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.4) if not fresh.is_empty() else UiTheme.TEXT_DIM)
	vb.add_child(nl)
	var srow := HBoxContainer.new()   # Added: C-449 — 확정 횟수와 [별 강화]를 한 줄에 (따로 두면 카드가 많을 때 창이 화면보다 길어짐)
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 18)
	vb.add_child(srow)
	if not r.has("ticket"):   # Added: BM — 확정까지 남은 횟수
		var wl := Label.new()
		wl.text = _pity_text(si)
		wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wl.add_theme_font_size_override("font_size", 20)
		wl.add_theme_color_override("font_color", UiTheme.GOLD)
		srow.add_child(wl)   # Modified: C-449
	_star_btn(srow, [si], cells)   # Added: C-449
	var irow := HFlowContainer.new()
	irow.alignment = FlowContainer.ALIGNMENT_CENTER
	irow.custom_minimum_size = Vector2(560, 0)
	# Removed: vb.add_child(irow)
	vb.add_child(irow)
	irow.visible = gain.is_empty()   # Added: C-49
	for id in ([] if not gain.is_empty() else fresh):   # Modified: 아이템 카드가 있으면 NEW 줄 중복 생략
		var is_c: bool = si == Companions.SYS   # Added: 동료는 일러스트 얼굴
		var b := _btn(irow, "", func(): _comp_detail(id) if is_c else _codex_detail(id))
		if is_c:
			b.icon = _comp_face(game, id)
			b.expand_icon = true
			b.custom_minimum_size = Vector2(72, 64)
			b.tooltip_text = Companions.describe(game, id)
		else:
			b.icon = UiTheme.icon(Codex.icon(id))   # Modified: 그래픽 개편
			b.tooltip_text = Codex.describe(game, id)
		b.add_theme_color_override("icon_normal_color", Color.WHITE)
	# Removed: add_child(dlg)
	_top_win().add_child(dlg)   # Modified: C-86 — 등장 장면 동안 뜬 창(던전 보상 등)과 겹치지 않게
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	if game.gems >= PlayerGame.PULL_GEMS and not r.has("ticket"):   # 다시 소환 (같은 횟수)   # Modified: 루프 21회차 — 등급 선택권 결과엔 다이아 소환 버튼 안 붙임
		# Removed: dlg.add_button("다시 소환 (%s회)" % _cnt(r["n"]), true, "again")
		# Removed: var again := dlg.add_button("다시 소환  %s" % NumFmt.korean(minf(float(r["n"]), floorf(game.gems / PlayerGame.PULL_GEMS)) * PlayerGame.PULL_GEMS), true, "again")   # Modified: C-66 — 횟수는 제목에 있으니 값을
		var an := minf(float(r["n"]), floorf(game.gems / PlayerGame.PULL_GEMS))
		var again := dlg.add_button("%s  %s" % ["다시 소환" if an >= float(r["n"]) else "%s회 소환" % _cnt(an), NumFmt.korean(an * PlayerGame.PULL_GEMS)], true, "again")   # Modified: C-363 — 다이아가 모자라 횟수가 줄 때도 "다시 소환"이라 10회를 100에 하는 것처럼 보이던 것
		again.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26)
		_mid_icon(again)   # Added: C-370
		# Removed: again.custom_minimum_size = Vector2(240, 60)   # Added: C-138
		again.add_theme_font_size_override("font_size", 23)   # Added: C-417
		dlg.custom_action.connect(func(_a):
			dlg.hide()
			_show_summon(game.summon(si, int(r["n"]))))
	if r.has("ticket") and game.grade_tickets() > 0:   # Added: C-295 — 여러 장이면 한 장마다 창을 닫고 다시 눌러야 하던 것
		dlg.add_button("다시 사용  %d" % game.grade_tickets(), true, "again").custom_minimum_size = Vector2(240, 60)
		dlg.custom_action.connect(func(_a):
			dlg.hide()
			_use_ticket(si))
	# Removed: dlg.popup_centered()
	# Removed: _reveal(reveal)   # Added: C-36
	dlg.popup(Rect2i(Vector2i(global_position), dlg.min_size))   # Modified: C-138
	_reveal(reveal)   # Added: C-36
	if top >= 3:
		_sfx("enhance")


# Added: 장르 보완 UI — 우편함·빠른 사냥·일일 상점·길드 (D:\agent\CheatHero_장르비교_보완.md)
# Added: 루프 72회차 — 미션 줄 [글, 버튼] 목록에서 끝난 줄을 아래로 (남은 줄이 먼저, 원래 순서 유지)
func _sink_done(rows: Array, done: Callable) -> void:
	if rows.is_empty():
		return
	# var nodes: Array = rows.map(func(r): return r[0].get_parent())   # Removed: G-16
	var nodes: Array = rows.map(func(r): return r[1].get_parent())   # Modified: G-16 — 글은 진행 막대와 함께 세로 칸 안으로 들어가서, 줄은 버튼의 부모로
	var base: int = nodes.map(func(n): return n.get_index()).min()
	var order: Array = []
	for i in range(nodes.size()):
		if not done.call(i):
			order.append(nodes[i])
	for i in range(nodes.size()):
		if done.call(i):
			order.append(nodes[i])
	for k in range(order.size()):
		if order[k].get_index() != base + k:
			order[k].get_parent().move_child(order[k], base + k)


func _refresh_extras(gm) -> void:
	# Removed: mail_btn.text = "우편\n%d통" % gm.inbox.size() if not gm.inbox.is_empty() else "우편"
	mail_btn.text = "우편"   # Modified: C-43 — 통 수는 빨간 점으로
	mail_dot.visible = not gm.inbox.is_empty()
	var qc := Daily.qh_cost(gm)
	# Removed: qh_btn.text = "빠른 사냥\n%s" % ("무료 %d" % (Daily.QH_FREE - Daily.qh_used(gm)) if qc == 0.0 else ("완료" if qc < 0.0 else "다이아"))
	qh_btn.text = "빠른 사냥"   # Modified: C-43
	qh_dot.visible = qc == 0.0
	if dshop_lbl:   # Added: 루프 63회차 — 미션 화면과 같은 UTC 날짜 경계
		var dsl_left := PlayerGame.day_left()   # Modified: C-469 — 자정까지
		# Removed: dshop_lbl.text = "■ 일일 상점  (초기화까지 %d시간 %02d분)" % [dsl_left / 3600, dsl_left % 3600 / 60]
		# Removed: dshop_lbl.text = "일일 상점  %d:%02d" % [dsl_left / 3600, dsl_left % 3600 / 60]   # Modified: C-24 — 글 줄임
		dshop_lbl.text = "일일 상점   %s 뒤 초기화" % PlayerGame.fmt_time(maxf(dsl_left, 60.0))   # Modified: C-356 — "16:00" 이 오후 4시처럼 읽히던 것
	if dshop_all:   # Added: C-387
		var dc := Daily.shop_cost(gm)
		dshop_all.visible = range(Daily.SHOP.size()).filter(func(k): return not Daily.shop_bought(gm, k)).size() >= 2
		dshop_all.disabled = gm.gems < dc
		dshop_all.text = "다이아 부족" if dshop_all.disabled else "모두 구매   %d" % int(dc)
		dshop_all.icon = null if dshop_all.disabled else UiTheme.icon("res://assets/icons/cur_gem.png", 26)
		_mid_icon(dshop_all)
	for di in range(dshop_btns.size()):
		var it: Array = Daily.shop_item(gm, di)   # Modified: 루프 25회차 — 다 쓴 재료는 골드 주머니로
		var b: Button = dshop_btns[di]
		var bought := Daily.shop_bought(gm, di)
		if it[2] is int:   # Added: C-440 — 늘어난 양
			dshop_names[di].text = it[0]
		# Removed: b.text = "%s\n%s" % [it[0], "구매 완료" if bought else ("무료" if float(it[1]) == 0.0 else "다이아 %d" % int(it[1]))]
		# Removed: b.text = "구매 완료" if bought else "무료" if float(it[1]) == 0.0 else str(int(it[1]))   # Modified: C-97
		b.text = "내일 다시" if bought else "무료" if float(it[1]) == 0.0 else str(int(it[1]))   # Modified: C-303 / C-97
		(b.get_meta("pic") as Control).modulate = Color(0.5, 0.5, 0.55) if bought else Color.WHITE
		b.disabled = bought or gm.gems < float(it[1])
		# Removed: b.modulate = UiTheme.GOLD if float(it[1]) == 0.0 and not bought else Color.WHITE   # Added: 루프 87회차 — 안 받은 무료 상자 강조 (장르 공통) (버튼 전체가 어둡게 보여서)
		# Removed: b.add_theme_color_override("font_color", UiTheme.GOLD if float(it[1]) == 0.0 and not bought else Color.WHITE)   # Added: 루프 87회차 — 안 받은 무료 상자는 금색 글자
		_hl(b, float(it[1]) == 0.0 and not bought)   # Modified: C-30 — 금색 글자 → 금색 버튼, 물건 그림
		# Removed: b.icon = UiTheme.icon("res://assets/icons/%s.png" % ("mat_%d" % it[2] if it[2] is int else "cur_gem" if it[2] == "gems" else "cur_gold"), 38)
		b.icon = null if bought or float(it[1]) == 0.0 else UiTheme.icon("res://assets/icons/cur_gem.png", 26)   # Modified: C-97 — 물건 그림은 카드에
	# Removed: if not guild_ui.is_empty() and page_area.visible and page_title.text == "길드":   # P-25
		# _refresh_guild()


func _mail_gains(mails: Array) -> Array:   # Added: C-531 — 우편들에 든 것을 종류별로 더해 보상 창 모양으로
	var sum := {}
	for m in mails:
		for it in Mailbox.items(m):
			sum[it[0][0]] = sum.get(it[0][0], 0.0) + it[1]
	return sum.keys().map(func(k): return [[k], "등급 선택권 %d" % int(sum[k]) if k == "tab_패스" else sum[k]])


func _mail_popup() -> void:
	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "우편함 (%d통)" % game.inbox.size()
	# Removed: dlg.title = "우편함" if game.inbox.is_empty() else "우편함 (%d통)" % game.inbox.size()   # Modified: C-179
	dlg.title = "우편"   # Modified: C-350 — 단추와 같은 이름, 통 수는 줄로 보임
	dlg.ok_button_text = "닫기"
	var sc := ScrollContainer.new()
	# Removed: sc.custom_minimum_size = Vector2(560, clampi(game.inbox.size() * 66, 80, 420))   # Modified: C-32 — 적으면 창도 작게
	# Removed: sc.custom_minimum_size = Vector2(560, clampi(game.inbox.size() * 76, 80, 456))   # Modified: C-45
	# Removed: sc.custom_minimum_size = Vector2(560, clampi(game.inbox.size() * 96, 96, 480))   # Modified: C-179 / C-45
	sc.custom_minimum_size = Vector2(560, clampi(game.inbox.size() * 80, 80, 480))   # Modified: C-230 — 우편 아래 빈칸
	dlg.add_child(sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(vb)
	if game.inbox.is_empty():
		var el := Label.new()
		# Removed: el.text = "받은 우편이 없습니다.\n매일 접속 선물, 새 월드 도달 축하, 길드 주간 보상이 우편으로 옵니다."
		el.text = "받은 우편이 없습니다"   # Modified: C-24 — 글 줄임   # Modified: C-612 — 다른 화면과 같은 말
		el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Added: C-146
		el.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		el.custom_minimum_size.y = 40   # Modified: C-159 — 76
		sc.custom_minimum_size.y = 190
		var ep := _pic(vb, UiTheme.icon("res://assets/icons/tab_우편.png", 110), 120)
		ep.modulate = Color(0.75, 0.75, 0.9)
		vb.add_child(el)
	for i in range(game.inbox.size() - 1, -1, -1):   # 최근 우편 먼저
		var m: Array = game.inbox[i]
		var row := HBoxContainer.new()
		# Removed: vb.add_child(row)
		row.add_theme_constant_override("separation", 12)
		_card(vb).add_child(row)   # Modified: C-45 — 줄마다 카드
		# Removed: var l := Label.new()
		# Removed: l.text = "%s\n%s\n보상: %s" % [m[0], m[1], Mailbox.reward_text(game, i)]
		# Removed: l.text = "%s\n%s\n보상: %s" % [m[0], str(m[1]).replace("치트용사", "용사"), Mailbox.reward_text(game, i)]   # Modified: 예전 세이브에 저장된 옛 제목
		var mit := []   # Modified: C-32 — 인사말 대신 보상 그림
		# Removed: for mk in [[2, "cur_gem"], [3, "cur_gold"]]:
			# Removed: if float(m[mk[0]]) > 0.0:
				# Removed: mit.append([[mk[1]], float(m[mk[0]])])
		mit = Mailbox.items(m)   # Modified: C-531 — 재료·룬·선택권도
		# Removed: _pic(row, UiTheme.icon("res://assets/icons/tab_우편.png", 60), 60)   # Added: C-179 — 봉투, 제목 아래에 보상
		var mart: String = "tab_우편" if mit.is_empty() else _gem_art(mit[0][1]) if mit[0][0][0] == "cur_gem" else mit[0][0][0]   # Added: C-315 — 줄마다 같은 봉투 → 받을 보상 그림 (공지는 봉투)
		_pic(row, UiTheme.icon("res://assets/icons/%s.png" % mart, 60), 60)   # Modified: C-315 / C-179
		var mcol := VBoxContainer.new()
		mcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mcol.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(mcol)
		# Removed: var mch := VBoxContainer.new()
		# Removed: mch.custom_minimum_size.x = 120
		# Removed: row.add_child(mch)
		# Removed: mch.alignment = BoxContainer.ALIGNMENT_CENTER   # Added: C-45 — 그림과 글 높이 맞춤
		var mch := HBoxContainer.new()   # Modified: C-230 — 다이아와 골드를 한 줄에 (두 줄이면 목록 끝이 잘림)
		mch.add_theme_constant_override("separation", 14)
		# Removed: row.add_child(mch)
		# Removed: _chips(mch, mit, 34)
		var l := Label.new()
		l.text = str(m[0] if not mit.is_empty() else m[1]).replace("치트용사", "용사")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: row.add_child(l)
		mcol.add_child(l)   # Modified: C-179
		mcol.add_child(mch)
		# Removed: _chips(mch, mit, 28)
		if mit.size() == 1:   # Modified: C-315 — 그림은 왼쪽에 있으니 받는 양만 크게
			var ma := Label.new()
			ma.text = "+" + _amt(mit[0][1])
			ma.add_theme_font_size_override("font_size", 22)
			ma.add_theme_color_override("font_color", UiTheme.GOLD)
			mch.add_child(ma)
		else:
			_chips(mch, mit.slice(0, 3), 28)   # Modified: C-531 — 여러 가지면 앞의 셋만 (나머지는 받을 때 보임)
		var ix := i
		# Removed: _btn(row, "받기", func():
		var gbt := _btn(row, "받기", func():
			# Removed: battle_view.flash("우편 보상: %s" % Mailbox.claim(game, ix))
			# Removed: _sfx("click")
			# Removed: dlg.hide()
			# Removed: _refresh()
			# Removed: _mail_popup.call_deferred())
			# Removed: var mg: Array = [[["cur_gem"], float(m[2])], [["cur_gold"], float(m[3])]].filter(func(x): return x[1] > 0.0)   # Modified: C-130 — 글 → 보상 창, 남은 우편이 있을 때만 우편함을 다시 엶
			var mg := _mail_gains([m])   # Modified: C-531
			var mt: String = m[0]
			Mailbox.claim(game, ix)
			_sfx("click")
			dlg.hide()
			_refresh()
			if not game.inbox.is_empty():
				_mail_popup.call_deferred()
			if not mg.is_empty():
				_gain_popup.call_deferred(mt, mg))
		# Removed: vb.add_child(HSeparator.new())
		gbt.custom_minimum_size = Vector2(96, 48)   # Modified: C-45
		# Removed: _hl(gbt, true)   # Added: C-230 — 다른 [받기] 와 같은 금색
		_hl(gbt, game.inbox.size() == 1)   # Modified: C-350 — 여러 통이면 [모두 받기] 만 금색
		gbt.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # Added: C-179
	if not game.inbox.is_empty():
		# Removed: dlg.add_button("모두 받기", true, "all")
		# Removed: dlg.add_button("모두 받기", true, "all").visible = game.inbox.size() > 1   # Modified: C-179 — 한 통이면 [받기]와 같은 버튼
		var allb := dlg.add_button("모두 받기", true, "all")   # Modified: C-350 — 줄마다 있는 [받기] 보다 작던 것
		allb.visible = game.inbox.size() > 1
		dlg.add_theme_constant_override("buttons_min_width", 240)   # 창이 단추 크기를 이 값으로 정함
		dlg.add_theme_constant_override("buttons_min_height", 60)
		_hl(allb, true)
		dlg.custom_action.connect(func(a):
			if a == "all":
				# Removed: var g0: float = game.gems
				# Removed: var o0: float = game.gold
				var mga := _mail_gains(game.inbox)   # Added: C-531
				var n := Mailbox.claim_all(game)
				# Removed: battle_view.flash("우편 %d통 받기 — 다이아 +%s" % [n, NumFmt.korean(game.gems - g0)])
				# Removed: battle_view.flash("우편 %d통   다이아 +%s" % [n, NumFmt.korean(game.gems - g0)])   # Modified: C-24 — 글 줄임
				# Removed: _gain_popup.call_deferred("우편 %d통" % n, [[["cur_gem"], game.gems - g0], [["cur_gold"], game.gold - o0]].filter(func(x): return x[1] > 0.0))   # Modified: C-32 — 보상 창
				_gain_popup.call_deferred("우편 %d통" % n, mga)   # Modified: C-531 / C-32 — 보상 창
				_sfx("click")
				dlg.hide()
				_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _qh_popup() -> void:
	var qc := Daily.qh_cost(game)
	if qc < 0.0:
		# Removed: battle_view.flash("오늘 빠른 사냥을 모두 썼습니다 (하루 %d회)" % Daily.QH_MAX)
		battle_view.flash("오늘은 모두 사용했습니다")   # Modified: C-24 — 글 줄임
		return
	# Removed: var dlg := ConfirmationDialog.new()
	var dlg := AcceptDialog.new()   # Modified: C-293 — 오른쪽 위 X 와 겹치는 [취소] 뺌
	dlg.title = "빠른 사냥"
	# Removed: dlg.dialog_text = "지금 스테이지에서 2시간 동안 사냥한 골드를 바로 받습니다.\n받을 골드: %s\n" % NumFmt.korean(game.farm_preview(Daily.QH_SEC)) + "오늘 %d / %d회 사용 (무료 %d회)\n비용: %s" % [Daily.qh_used(game), Daily.QH_MAX, Daily.QH_FREE, "무료" if qc == 0.0 else "다이아 %d (보유 %s)" % [int(qc), NumFmt.korean(game.gems)]]   # Modified: 루프 74회차 — 받을 골드 미리 보기 (장르 공통) / 루프 75회차 — 실제와 같은 계산(farm_preview)
	# Removed: dlg.dialog_text = "2시간 사냥\n골드 +%s\n\n" % NumFmt.korean(game.farm_preview(Daily.QH_SEC)) + "오늘 %d / %d\n%s" % [Daily.qh_used(game), Daily.QH_MAX, "무료" if qc == 0.0 else "다이아 %d" % int(qc)]   # Modified: 루프 74회차 — 받을 골드 미리 보기 (장르 공통) / 루프 75회차 — 실제와 같은 계산(farm_preview)   # Modified: C-24 — 글 줄임
	var qv := VBoxContainer.new()   # Modified: C-32 — 글 → 보상 칸
	dlg.add_child(qv)
	# Removed: _gain_cards(qv, [[["cur_gold"], game.farm_preview(Daily.QH_SEC)]])
	# Removed: var qg := game.farm_preview(Daily.QH_SEC)
	# Removed: _pop_scene(qv, Vector2(460, 210), func(ci, sz): _qh_draw(ci, sz, qg))
	var qn := maxi(Daily.qh_free(game) - Daily.qh_used(game), 1)   # Added: C-390 — 무료는 한 번에 (하나씩 누르고 창을 다시 열던 것)
	var qg := game.farm_preview(Daily.QH_SEC * qn) * Codex.eff(game, 21)   # Modified: C-455
	_pop_scene(qv, Vector2(460, 210), func(ci, sz): _qh_draw(ci, sz, qg, qn))   # Modified: C-146
	var ql := Label.new()
	# Removed: ql.text = "오늘 %d / %d" % [Daily.qh_used(game), Daily.QH_MAX]
	ql.text = "오늘 %d / %d" % [Daily.QH_MAX - Daily.qh_used(game), Daily.QH_MAX]   # Modified: C-370 — 다른 화면처럼 남은 횟수
	ql.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ql.custom_minimum_size.x = 340
	qv.add_child(ql)
	# Removed: dlg.ok_button_text = "무료" if qc == 0.0 else "다이아 %d" % int(qc)   # Modified: C-32 — 값을 버튼에
	# Removed: dlg.ok_button_text = "무료" if qc == 0.0 else "%d" % int(qc)   # Modified: C-217 / C-32 — 값을 버튼에
	# Removed: dlg.ok_button_text = "무료 사냥" if qc == 0.0 else "사냥   %d" % int(qc)
	dlg.ok_button_text = ("무료 사냥" if qn < 2 else "무료 사냥 %d회" % qn) if qc == 0.0 else "사냥   %d" % int(qc)   # Modified: C-293 — 무엇을 하는 단추인지
	dlg.get_ok_button().icon = null if qc == 0.0 else UiTheme.icon("res://assets/icons/cur_gem.png", 26)
	_mid_icon(dlg.get_ok_button())   # Added: C-370
	# Removed: dlg.cancel_button_text = "취소"
	if game.gems < qc:   # Added: C-370 — 모자라도 금색으로 눌리고 창만 닫히던 것
		dlg.ok_button_text = "다이아 부족"
		dlg.get_ok_button().icon = null
		dlg.get_ok_button().disabled = true
	dlg.confirmed.connect(func():
		# Removed: var got := Daily.quick_hunt(game)
		var qi := game.idle_cards(game.idle_items(Daily.QH_SEC / 3600.0), qn)   # Added: C-428
		var got := range(qn).reduce(func(a, _k): return a + Daily.quick_hunt(game), 0.0) as float   # Modified: C-390
		if got < 0.0:
			battle_view.flash("다이아가 부족합니다")
		else:
			# Removed: battle_view.flash("빠른 사냥: 골드 +%s" % NumFmt.korean(got))
			_gain_popup.call_deferred("빠른 사냥", [[["cur_gold"], got]] + qi)   # Modified: C-32 — 보상 창
			_sfx("click")
		_refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


# Removed: P-25 — 길드 없앰 (길드원이 모두 가짜이고 할 일이 단추 누르기뿐이라)
# func _build_guild() -> void:
# 	var v := VBoxContainer.new()
# 	v.name = "길드"
# 	tabs.add_child(v)
# 	var head := Label.new()
# 	head.add_theme_color_override("font_color", UiTheme.GOLD)
# 	# Removed: head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# 	head.add_theme_font_size_override("font_size", 20)   # Modified: C-58
# 	# Removed: v.add_child(head)
# 	var hrow := HBoxContainer.new()   # Modified: C-58 — 이름 · 효과 · 코인을 한 줄에
# 	hrow.add_theme_constant_override("separation", 14)
# 	hrow.visible = false   # Added: C-133 — 이름·효과는 길드 배너 그림 위에, 코인은 상점 제목 옆에
# 	var gp := Control.new()
# 	gp.custom_minimum_size.y = 92
# 	gp.clip_contents = true
# 	# Removed: gp.draw.connect(func(): _guild_draw(gp, gp.size))
# 	gp.draw.connect(func(): _guild_draw(gp, gp.size - Vector2(0, 22 if Guild.is_open(game) else 0)))   # Modified: C-269 — 아래에 경험치 막대
# 	gp.set_meta("big", 170)
# 	gp.set_meta("small", 104)
# 	banner_pics.append(gp)
# 	v.add_child(gp)
# 	gp.add_child(hrow)   # 숨겨 둔 글 (갱신 코드가 씀)
# 	hrow.add_child(head)
# 	var buff := Label.new()
# 	buff.add_theme_color_override("font_color", Color("7dff8a"))
# 	buff.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# 	hrow.add_child(buff)
# 	var coin := Label.new()
# 	var bar := ProgressBar.new()
# 	# Removed: bar.custom_minimum_size = Vector2(0, 18)
# 	bar.custom_minimum_size = Vector2(0, 22)   # Modified: C-58
# 	bar.show_percentage = false
# 	# Removed: v.add_child(bar)
# 	gp.add_child(bar)   # Modified: C-269 — 배너 안 아래로
# 	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
# 	bar.offset_top = -22
# 	var bt := Label.new()   # Added: C-58 — 막대 위 경험치 숫자
# 	bt.set_anchors_preset(Control.PRESET_FULL_RECT)
# 	bt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# 	bt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
# 	bt.add_theme_font_size_override("font_size", 14)
# 	bar.add_child(bt)
# 	var bb := _banner(v, 8, UiTheme.sprite("boss_8"), "길드 보스")   # Added: C-58 — 글 버튼이던 보스를 다른 도전처럼 배너로
# 	# Removed: var acts := HFlowContainer.new()
# 	var acts := _grid3(null)   # Modified: C-97
# 	acts.columns = 2
# 	acts.add_theme_constant_override("h_separation", 6)
# 	acts.add_theme_constant_override("v_separation", 6)
# 	v.add_child(acts)
# 	var b_check := _btn(acts, "", func():
# 		# Removed: if Guild.check_in(game):
# 			# Removed: battle_view.flash("길드 출석! 코인 +10")
# 			# Removed: _sfx("click")
# 		# Removed: _refresh())
# 		_sfx("click")
# 		# Removed: _claim("길드 출석", func(): Guild.check_in(game)))   # Modified: C-133 — 글 → 보상 창
# 		_guild_claim("길드 출석", func(): Guild.check_in(game)))   # Modified: C-336 — 길드 레벨이 올라도 알리지 않던 것
# 	var b_don := _btn(acts, "", func():
# 		# Removed: if Guild.donate(game):
# 			# Removed: battle_view.flash("길드 기부! 코인 +5 · 길드 경험치 +20")
# 			# Removed: _sfx("click")
# 		# Removed: _refresh())
# 		_sfx("click")
# 		# Removed: _claim("길드 기부", func(): Guild.donate(game)))   # Modified: C-133
# 		# Removed: _guild_claim("길드 기부", func(): Guild.donate(game)))
# 		_guild_claim("길드 기부", func():   # Modified: C-391 — 하루 세 번 따로 누르던 것
# 			for k in range(Guild.donate_n(game)):
# 				Guild.donate(game)))   # Modified: C-336
# 	# Removed: var b_boss := _btn(acts, "", func():
# 	var b_boss := _btn(bb["side"], "도전", func():   # Modified: C-58
# 		# Removed: var n := Guild.boss(game)
# 		# Removed: var n := 0 if battle_view.in_contest() else Guild.boss(game)   # Modified: C-35
# 		# Removed: if n > 0:
# 			# Removed: # Removed: battle_view.flash("길드 보스 공격! 코인 +%d" % n)
# 			# Removed: battle_view.contest(8, ["boss_8"], "길드 보스", 0, 1, "", "코인 +%d" % n)   # Modified: C-35 — 전투 장면
# 			# Removed: _sfx("enhance")
# 		# Removed: _refresh())
# 		# Removed: _claim("길드 보스", func(): Guild.boss(game), func():   # Modified: C-133 — 레이드처럼 전투 뒤 보상 창
# 		# Removed: _guild_claim("길드 보스", func(): Guild.boss(game), func():   # Modified: C-336
# 		_guild_claim("길드 보스", func():   # Modified: C-391 — 항상 이기는 같은 싸움을 하루 세 번 보던 것
# 			for k in range(Guild.boss_n(game)):
# 				Guild.boss(game), func():   # Modified: C-336
# 			# Removed: battle_view.contest(8, ["boss_8"], "길드 보스", 0, 1, "", "승리!")))
# 			battle_view.contest(Guild.boss_world(game), ["boss_%d" % Guild.boss_world(game)], Guild.boss_name(game), 0, 1, "", "승리!")))   # Modified: C-256
# 	# Removed: for b in [b_check, b_don, b_boss]:
# 	for b in [b_check, b_don]:   # Modified: C-58
# 		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# 		# Removed: b.custom_minimum_size = Vector2(216, 52)
# 		# Removed: b.custom_minimum_size = Vector2(0, 60)   # Modified: C-110 — 52, 두 줄 글이 테두리에 닿던 것
# 		b.custom_minimum_size = Vector2(0, 44)   # Modified: P-10 / Modified: C-269 — 한 줄 글
# 		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# 	var sl := Label.new()
# 	# Removed: sl.text = "■ 길드 상점"
# 	sl.text = "길드 상점"   # Modified: C-24 — 글 줄임
# 	sl.add_theme_color_override("font_color", UiTheme.GOLD)
# 	# Removed: v.add_child(sl)
# 	var gsr := HBoxContainer.new()   # Added: P-10 — 길드 기술
# 	gsr.add_theme_constant_override("separation", 10)
# 	v.add_child(gsr)
# 	var gst := Label.new()
# 	gst.add_theme_color_override("font_color", UiTheme.GOLD)
# 	gst.add_theme_font_size_override("font_size", 18)
# 	gsr.add_child(gst)
# 	var gse := Label.new()
# 	gse.text = "전투력 +%d%%" % roundi(Guild.SKILL_STEP * 100.0)
# 	gse.add_theme_color_override("font_color", Color("7dff8a"))
# 	gse.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# 	gsr.add_child(gse)
# 	var gsb := _btn(gsr, "", func():
# 		if Guild.skill_up(game):
# 			_sfx("enhance")
# 			_boost(gst, "+1")
# 			_refresh())
# 	gsb.custom_minimum_size = Vector2(130, 44)
# 	gsb.icon = UiTheme.icon("res://assets/icons/coin_guild.png", 26)
# 	var slr := HBoxContainer.new()   # Modified: C-133 — 제목 옆에 가진 코인
# 	slr.add_theme_constant_override("separation", 10)
# 	v.add_child(slr)
# 	sl.add_theme_font_size_override("font_size", 18)
# 	slr.add_child(sl)
# 	var cic := TextureRect.new()
# 	cic.texture = UiTheme.icon("res://assets/icons/coin_guild.png", 26)
# 	cic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
# 	slr.add_child(cic)
# 	slr.add_child(coin)
# 	coin.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Added: C-208
# 	var gall := _btn(slr, "모두 구매", func(): _claim("길드 상점", func():   # Added: C-208 — 매일 여섯 칸을 하나씩 누르던 것
# 		for k in range(Guild.SHOP.size()):
# 			Guild.buy(game, k)))
# 	gall.custom_minimum_size = Vector2(130, 44)
# 	# Removed: var shop := HFlowContainer.new()
# 	var shop := _grid3(null)   # Modified: C-97
# 	shop.add_theme_constant_override("h_separation", 6)
# 	shop.add_theme_constant_override("v_separation", 6)
# 	v.add_child(shop)
# 	var sbtns: Array = []
# 	for i in range(Guild.SHOP.size()):
# 		var ix := i
# 		var scv := _card(shop)   # Modified: C-133 — 글 단추 → 일일 상점과 같은 그림 카드
# 		(scv.get_parent() as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
# 		var spc := TextureRect.new()
# 		# Removed: spc.custom_minimum_size.y = 62
# 		spc.custom_minimum_size.y = 38   # Modified: P-10 / Modified: C-269
# 		spc.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
# 		scv.add_child(spc)
# 		var snl := Label.new()
# 		snl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# 		snl.add_theme_font_size_override("font_size", 18)
# 		scv.add_child(snl)
# 		var sb := _btn(scv, "", func():
# 			# Removed: if Guild.buy(game, ix):
# 				# Removed: battle_view.flash("길드 상점: %s" % Guild.item(game, ix)[0])   # Modified: 루프 26회차
# 				# Removed: _sfx("click")
# 			# Removed: _refresh())
# 			_sfx("click")
# 			_claim("길드 상점", func(): Guild.buy(game, ix)))   # Modified: C-133
# 		# Removed: sb.custom_minimum_size = Vector2(216, 48)
# 		# Removed: sb.custom_minimum_size = Vector2(0, 48)
# 		sb.icon = UiTheme.icon("res://assets/icons/coin_guild.png", 26)   # Added: C-133
# 		sb.set_meta("pic", spc)
# 		sb.set_meta("nm", snl)
# 		sb.custom_minimum_size = Vector2(0, 44)   # Modified: P-10 / Modified: C-110
# 		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# 		sbtns.append(sb)
# 	var ml := Label.new()
# 	# Removed: ml.text = "■ 길드원"
# 	# Removed: ml.text = "길드원"   # Modified: C-24 — 글 줄임
# 	ml.text = "길드원"   # Modified: C-24 — 글 줄임
# 	ml.visible = false   # Added: C-269 — 얼굴과 기여가 보여 줌
# 	ml.add_theme_color_override("font_color", UiTheme.GOLD)
# 	v.add_child(ml)
# 	# var mem := Label.new()   # Removed: UI-8 — 길드원 글 덩어리
# 	# Removed: var mem := VBoxContainer.new()   # Modified: UI-8 — 길드원 한 명씩 카드
# 	var mem := GridContainer.new()   # Modified: C-269 — 열 줄이 길게 이어지던 것 → 두 칸씩 / UI-8 — 길드원 한 명씩 카드
# 	mem.columns = 2
# 	mem.add_theme_constant_override("h_separation", 6)
# 	mem.add_theme_constant_override("v_separation", 4)
# 	v.add_child(mem)
# 	# Removed: guild_ui = {"head": head, "bar": bar, "check": b_check, "don": b_don, "boss": b_boss, "shop": sbtns, "mem": mem, "msig": ""}
# 	var lk := _banner(v, 1, load("res://assets/icons/tab_길드.png"), "길드")   # Added: C-51 — 열리기 전엔 잠긴 배너 하나만
# 	_lock(lk, Guild.OPEN_STAGE)
# 	# Removed: guild_ui = {"head": head, "bar": bar, "check": b_check, "don": b_don, "boss": b_boss, "shop": sbtns, "mem": mem, "msig": "", "lock": lk["root"]}
# 	guild_ui = {"head": head, "buff": buff, "coin": coin, "bt": bt, "bb": bb, "bar": bar, "check": b_check, "don": b_don, "boss": b_boss, "shop": sbtns, "mem": mem, "msig": "", "lock": lk["root"]}   # Modified: C-58
# 	guild_ui["all"] = gall   # Added: C-208
# 	guild_ui["skill"] = [gst, gsb]   # Added: P-10
# 	guild_ui["pic"] = gp   # Added: C-160


# Removed: P-26 — 리그 없앰 (상대가 모두 가짜이고 내 전투력에 맞춰 만들어져 순위에 뜻이 없음)
# func _bot_id(bot: int) -> String:   # Added: C-98 — 순위표 상대의 그림으로 쓰는 동료
# 	return str(Companions.all[(maxi(bot, 0) * 7 + 3) % Companions.all.size()]["id"])
#
#
# # Removed: P-26 — 리그 없앰 (상대가 모두 가짜이고 내 전투력에 맞춰 만들어져 순위에 뜻이 없음)
# # func _bot_pic(bot: int) -> String:   # Added: C-349 — 상대와 길드원이 내가 산 코스튬을 입고 나와 순위표 얼굴과 달라 보이던 것 → 늘 기본 옷
# # 	return "res://assets/art/comp_%s.png" % _bot_id(bot)
# #
# #
# # # Removed: P-26 — 리그 없앰 (상대가 모두 가짜이고 내 전투력에 맞춰 만들어져 순위에 뜻이 없음)
# # # func _podium(box: Node, top: Array) -> void:   # Added: C-98 — 리그 1~3위 시상대 [[순위, 이름, 전투력, 나인지]]
# # # 	var pn := Panel.new()
# # # 	pn.add_theme_stylebox_override("panel", UiTheme.box(Color("141a3c"), UiTheme.GOLD, 10, 2))
# # # 	# Removed: pn.custom_minimum_size.y = 292
# # # 	pn.custom_minimum_size.y = 252   # Modified: C-265 — 크게 봐도 마지막 순위 줄이 잘리던 것
# # # 	box.add_child(pn)
# # # 	var bg := TextureRect.new()
# # # 	# Removed: bg.texture = UiTheme.backdrop(7)
# # # 	bg.texture = UiTheme.backdrop(11)   # Modified: C-251 — 리그는 원형 경기장
# # # 	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
# # # 	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
# # # 	bg.modulate = Color(0.6, 0.6, 0.75)
# # # 	pn.add_child(bg)
# # # 	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
# # # 	for k in range(top.size()):
# # # 		var x: Array = top[k]
# # # 		var col: Color = [Color("ffd75e"), Color("d8e0ea"), Color("e0a070")][k]
# # # 		# Removed: var step: float = [74.0, 52.0, 36.0][k]
# # # 		var step: float = [60.0, 44.0, 32.0][k]   # Modified: C-265
# # # 		var pic := TextureRect.new()
# # # 		# Removed: pic.texture = UiTheme.icon("res://assets/art/hero.png" if x[3] else Companions.illust(game, _bot_id(League.BOARD_NAMES.find(str(x[1]).rstrip("0123456789")))), 150)
# # # 		pic.texture = UiTheme.icon("res://assets/art/hero.png" if x[3] else _bot_pic(League.BOARD_NAMES.find(str(x[1]).rstrip("0123456789"))), 150)   # Modified: C-349
# # # 		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
# # # 		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
# # # 		if x[3]:   # Added: C-133 — 날개·탈것 없는 맨 용사가 서 있던 것
# # # 			pic.texture = null
# # # 			# Removed: pic.draw.connect(func(): battle_view.draw_hero(pic, Vector2(pic.size.x / 2.0, pic.size.y - 2.0), 1.0, game.owned))
# # # 			# Removed: pic.draw.connect(func(): battle_view.draw_hero(pic, Vector2(pic.size.x / 2.0, pic.size.y - 2.0), 0.82, game.owned))   # Modified: C-265 — 왕관이 시상대 밖으로 나가지 않게
# # # 			var foot := game.owned.duplicate()   # Modified: C-292 — 탈것이 키를 차지해 1위인 용사가 2·3위보다 작던 것 → 걸어서 섬
# # # 			# Removed: foot["mount"] = false
# # # 			pic.draw.connect(func(): battle_view.draw_hero(pic, Vector2(pic.size.x / 2.0, pic.size.y - 2.0), 1.04, foot))
# # # 		var st := Panel.new()
# # # 		var sb := UiTheme.box(col.darkened(0.45), col, 6, 2)
# # # 		sb.corner_radius_bottom_left = 0
# # # 		sb.corner_radius_bottom_right = 0
# # # 		st.add_theme_stylebox_override("panel", sb)
# # # 		# Removed: var floor_y := 236.0
# # # 		var floor_y := 196.0   # Modified: C-265
# # # 		# Removed: var parts := [[pic, floor_y - step - 150.0, floor_y - step + 3.0], [st, floor_y - step, floor_y]]
# # # 		var parts := [[pic, floor_y - step - 126.0, floor_y - step + 3.0], [st, floor_y - step, floor_y]]   # Modified: C-265
# # # 		for t in [[str(x[0]), 26, col, floor_y - step, floor_y - step + 36.0], [str(x[1]), 18, UiTheme.GOLD if x[3] else UiTheme.TEXT, floor_y + 2.0, floor_y + 26.0], [NumFmt.cp(x[2]), 16, UiTheme.TEXT, floor_y + 26.0, floor_y + 50.0]]:   # Modified: C-113 — NumFmt.cp
# # # 			var l := Label.new()
# # # 			l.text = t[0]
# # # 			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# # # 			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
# # # 			l.add_theme_font_size_override("font_size", t[1])
# # # 			l.add_theme_color_override("font_color", t[2])
# # # 			l.add_theme_constant_override("outline_size", 6)
# # # 			parts.append([l, t[3], t[4]])
# # # 		for q in parts:
# # # 			pn.add_child(q[0])
# # # 			var at: int = [1, 0, 2][k]
# # # 			q[0].anchor_left = 0.05 + at * 0.3
# # # 			q[0].anchor_right = 0.05 + (at + 1) * 0.3
# # # 			q[0].offset_left = 0
# # # 			q[0].offset_right = 0
# # # 			q[0].offset_top = q[1]
# # # 			q[0].offset_bottom = q[2]
# # # 			q[0].mouse_filter = Control.MOUSE_FILTER_IGNORE
# #
# #
# # # Removed: P-26 — 리그 없앰 (상대가 모두 가짜이고 내 전투력에 맞춰 만들어져 순위에 뜻이 없음)
# # # func _rank_row(box: Node, rank: String, bot: int, nm: String, sub: String, val: String, me: bool) -> void:   # Added: C-47 — 순위표·길드원 한 줄: 순위, 얼굴, 이름, 값
# # # 	var row := HBoxContainer.new()
# # # 	row.add_theme_constant_override("separation", 10)
# # # 	# Removed: _card(box).add_child(row)
# # # 	var rcv := _card(box)
# # # 	rcv.add_child(row)
# # # 	if me:   # Added: C-208 — 내 줄이 글자색만 달라 찾기 어려웠음
# # # 		var sb := UiTheme.box(Color("3d3f7a"), UiTheme.GOLD, 10, 2)
# # # 		for sd in 4:
# # # 			sb.set_content_margin(sd, (rcv.get_parent() as Control).get_theme_stylebox("panel").get_margin(sd))
# # # 		rcv.get_parent().add_theme_stylebox_override("panel", sb)
# # # 	var col := Color(1, 0.86, 0.4) if me else UiTheme.TEXT
# # # 	if rank != "":
# # # 		var rl := Label.new()
# # # 		rl.text = rank
# # # 		rl.custom_minimum_size.x = 40
# # # 		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# # # 		rl.add_theme_font_size_override("font_size", 22)
# # # 		rl.add_theme_color_override("font_color", [Color("ffd75e"), Color("d8e0ea"), Color("e0a070")][int(rank) - 1] if int(rank) <= 3 else UiTheme.TEXT_DIM)
# # # 		row.add_child(rl)
# # # 	var fc := TextureRect.new()
# # # 	fc.texture = UiTheme.icon("res://assets/art/face_%s.png" % ("hero" if me else "comp_" + _bot_id(bot)), 44)
# # # 	fc.custom_minimum_size = Vector2(48, 44)
# # # 	fc.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
# # # 	row.add_child(fc)
# # # 	for cell in [[nm, col, true], [sub, UiTheme.TEXT_DIM, false], [val, col, false]]:
# # # 		if cell[0] == "":
# # # 			continue
# # # 		var l := Label.new()
# # # 		l.text = cell[0]
# # # 		l.add_theme_color_override("font_color", cell[1])
# # # 		if cell[2]:
# # # 			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# # # 		else:
# # # 			l.custom_minimum_size.x = 110
# # # 			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
# # # 		row.add_child(l)
# # #
# # #
# # # # Removed: P-25 — 길드 없앰 (길드원이 모두 가짜이고 할 일이 단추 누르기뿐이라)
# # # # func _refresh_guild() -> void:
# # # # 	var gm := game
# # # # 	# Removed: var op := Guild.is_open(gm)
# # # # 	var op := Guild.is_open(gm)
# # # # 	for ch in guild_ui["lock"].get_parent().get_children():   # Added: C-51
# # # # 		# Removed: ch.visible = op != (ch == guild_ui["lock"])
# # # # 		ch.visible = ch != guild_ui["lock"] and (op or ch == guild_ui["pic"]) and not (ch is Label)   # Modified: C-160 — 잠겨 있을 땐 어두운 길드 그림만 크게
# # # # 	# Removed: guild_ui["pic"].set_meta("big", 170 if op else 380)
# # # # 	# Removed: guild_ui["pic"].set_meta("big", 170 if op else 900)   # Modified: C-225 — 잠긴 길드 화면 아래가 비던 것
# # # # 	guild_ui["pic"].set_meta("big", 104 if op else 940)   # Modified: P-10 — 기술 줄 자리 / Modified: C-269 — 길드원까지 한 화면에 / C-225 — 잠긴 길드 화면 아래가 비던 것
# # # # 	guild_ui["pic"].set_meta("small", 104 if op else 380)
# # # # 	guild_ui["pic"].custom_minimum_size.y = guild_ui["pic"].get_meta("big" if page_big else "small")
# # # # 	var gsig := str([op, Guild.lv(gm), Guild.skill(gm)])   # Added: C-336 — 레벨이 올라도 배너의 Lv·전투력이 그대로이던 것
# # # # 	if guild_ui["pic"].get_meta("sig", "") != gsig:
# # # # 		guild_ui["pic"].set_meta("sig", gsig)
# # # # 		guild_ui["pic"].queue_redraw()
# # # # 	# Removed: guild_ui["head"].text = ("%s  Lv %d / %d (경험치 %d / %d)  ·  코인 %d\n길드 버프: 전투력 +%d%% (레벨당 +%d%%)  ·  길드원이 매일 경험치를 쌓고, 주마다 보상 우편이 옵니다" % [Guild.NAME, Guild.lv(gm), Guild.MAX_LV, int(gm.guild.get("exp", 0)), Guild.exp_need(gm), Guild.coin(gm), int(round((Guild.cp_mult(gm) - 1.0) * 100.0)), int(Guild.BUFF_STEP * 100.0)]) if op else "🔒 길드는 스테이지 %d 돌파 후 열립니다 (지금 최고 %d)" % [Guild.OPEN_STAGE, gm.best]   # Modified: 루프 58회차 — 다음 레벨까지 경험치 수치 (막대만 있었음)
# # # # 	# Removed: guild_ui["head"].text = ("%s  Lv %d\n전투력 +%d%%  ·  코인 %d" % [Guild.NAME, Guild.lv(gm), int(round((Guild.cp_mult(gm) - 1.0) * 100.0)), Guild.coin(gm)]) if op else "스테이지 %d부터" % Guild.OPEN_STAGE   # Modified: 루프 58회차 — 다음 레벨까지 경험치 수치 (막대만 있었음)   # Modified: C-24 — 글 줄임
# # # # 	guild_ui["head"].text = "%s  Lv %d" % [Guild.NAME, Guild.lv(gm)]   # Modified: C-58
# # # # 	guild_ui["buff"].text = "전투력 +%d%%" % roundi((Guild.cp_mult(gm) - 1.0) * 100.0)
# # # # 	# Removed: guild_ui["coin"].text = "코인 %s" % NumFmt.korean(float(Guild.coin(gm)))
# # # # 	if not battle_view.in_contest() or guild_ui["coin"].text == "":   # Modified: C-110 — 보스를 잡기도 전에 코인이 오르던 것
# # # # 		guild_ui["coin"].text = NumFmt.korean(float(Guild.coin(gm)))
# # # # 	guild_ui["bt"].text = "최고 레벨" if Guild.lv(gm) >= Guild.MAX_LV else "%d / %d" % [int(gm.guild.get("exp", 0)), Guild.exp_need(gm)]
# # # # 	guild_ui["bar"].max_value = Guild.exp_need(gm)
# # # # 	guild_ui["bar"].visible = op   # Added: C-269
# # # # 	guild_ui["skill"][0].text = "길드 기술 Lv %d" % Guild.skill(gm)   # Added: P-10
# # # # 	guild_ui["skill"][1].text = str(Guild.skill_cost(gm))
# # # # 	guild_ui["skill"][1].disabled = Guild.coin(gm) < Guild.skill_cost(gm)
# # # # 	_mid_icon(guild_ui["skill"][1])
# # # # 	guild_ui["bar"].value = int(gm.guild.get("exp", 0))
# # # # 	var u := func(k): return int(gm.daily.get(k, 0))
# # # # 	# Removed: guild_ui["check"].text = "출석  (%s)\n코인 +10 · 경험치 +10" % ("완료" if u.call("g_check") > 0 else "오늘 1회")
# # # # 	# Removed: guild_ui["check"].text = "출석 (%s)\n코인 +10" % ("완료" if u.call("g_check") > 0 else "오늘 1회")   # Modified: C-24 — 글 줄임
# # # # 	# Removed: guild_ui["check"].text = "출석 완료" if u.call("g_check") > 0 else "출석\n코인 +10"   # Modified: C-58
# # # # 	# Removed: guild_ui["check"].text = "출석 완료" if u.call("g_check") > 0 else "출석\n+10"   # Modified: C-225 — 코인·골드는 글 대신 그림
# # # # 	guild_ui["check"].text = "출석 완료" if u.call("g_check") > 0 else "출석  +10"   # Modified: C-269 / C-225 — 코인·골드는 글 대신 그림
# # # # 	guild_ui["check"].icon = null if u.call("g_check") > 0 else UiTheme.icon("res://assets/icons/coin_guild.png", 28)
# # # # 	_mid_icon(guild_ui["check"])   # Added: C-370
# # # # 	# Removed: guild_ui["don"].icon = UiTheme.icon("res://assets/icons/cur_gold.png", 28)
# # # # 	guild_ui["don"].icon = null if u.call("g_don") >= Guild.DONATE_N else UiTheme.icon("res://assets/icons/cur_gold.png", 28)   # Modified: C-325
# # # # 	guild_ui["check"].disabled = not op or u.call("g_check") > 0
# # # # 	# Removed: guild_ui["don"].text = "골드 기부  %d/%d\n골드 %s → 코인 +5" % [u.call("g_don"), Guild.DONATE_N, NumFmt.korean(Guild.donate_cost(gm))]
# # # # 	# Removed: guild_ui["don"].text = "골드 기부  %d/%d\n골드 %s" % [u.call("g_don"), Guild.DONATE_N, NumFmt.korean(Guild.donate_cost(gm))]   # Modified: C-24 — 글 줄임
# # # # 	# Removed: guild_ui["don"].text = "기부  %d / %d\n골드 %s" % [Guild.DONATE_N - u.call("g_don"), Guild.DONATE_N, NumFmt.korean(Guild.donate_cost(gm))]   # Modified: C-58 — 남은 횟수로 통일
# # # # 	# Removed: guild_ui["don"].text = "기부  %d / %d\n%s" % [Guild.DONATE_N - u.call("g_don"), Guild.DONATE_N, NumFmt.korean(Guild.donate_cost(gm))]   # Modified: C-225
# # # # 	# Removed: guild_ui["don"].text = "기부 %d/%d   %s" % [Guild.DONATE_N - u.call("g_don"), Guild.DONATE_N, NumFmt.korean(Guild.donate_cost(gm))]   # Modified: C-269 / C-225
# # # # 	var dn := Guild.donate_n(gm)   # Added: C-391
# # # # 	# Removed: guild_ui["don"].text = "기부 완료" if u.call("g_don") >= Guild.DONATE_N else "기부 %d/%d   %s" % [Guild.DONATE_N - u.call("g_don"), Guild.DONATE_N, NumFmt.korean(Guild.donate_cost(gm))]
# # # # 	guild_ui["don"].text = "기부 완료" if u.call("g_don") >= Guild.DONATE_N else "%d회 기부   %s" % [dn, NumFmt.korean(Guild.donate_cost(gm) * dn)] if dn > 1 else "기부 %d/%d   %s" % [Guild.DONATE_N - u.call("g_don"), Guild.DONATE_N, NumFmt.korean(Guild.donate_cost(gm))]   # Modified: C-325 — 다 하고도 값이 남아 있던 것
# # # # 	_mid_icon(guild_ui["don"])   # Added: C-370
# # # # 	guild_ui["don"].disabled = not op or u.call("g_don") >= Guild.DONATE_N or gm.gold < Guild.donate_cost(gm)
# # # # 	# Removed: guild_ui["boss"].text = "길드 보스  %d/%d\n코인 +%d" % [u.call("g_boss"), Guild.BOSS_N, Guild.boss_coin(gm)]
# # # # 	guild_ui["bb"]["cnt"].text = "%d / %d" % [Guild.BOSS_N - u.call("g_boss"), Guild.BOSS_N]   # Modified: C-58 — 다른 배너처럼 남은 횟수
# # # # 	# Removed: guild_ui["bb"]["sub"].text = "코인 +%d" % Guild.boss_coin(gm)
# # # # 	# Removed: guild_ui["bb"]["sub"].visible = false   # Modified: C-225
# # # # 	guild_ui["bb"]["sub"].text = "길드 보스"   # Modified: C-256 — 제목은 이번 주 보스 이름
# # # # 	# Removed: _chips(guild_ui["bb"]["chips"], [[["coin_guild"], float(Guild.boss_coin(gm))]])
# # # # 	# Removed: _chips(guild_ui["bb"]["chips"], [[["coin_guild"], float(Guild.boss_coin(gm) * Guild.boss_n(gm))]])   # Modified: C-391
# # # # 	_chips(guild_ui["bb"]["chips"], [[["coin_guild"], float(Guild.boss_coin(gm) * (Guild.BOSS_N if u.call("g_boss") >= Guild.BOSS_N else Guild.boss_n(gm)))]])   # Modified: C-403 — 다 쓴 뒤 1회분으로 줄어 보이던 것 / C-391
# # # # 	var gbw := Guild.boss_world(gm)   # Added: C-256 — 이번 주 보스
# # # # 	guild_ui["bb"]["title"].text = Guild.boss_name(gm)
# # # # 	guild_ui["bb"]["pic"].texture = UiTheme.sprite("boss_%d" % gbw)
# # # # 	(guild_ui["bb"]["root"].get_child(0) as TextureRect).texture = UiTheme.backdrop(gbw)
# # # # 	# Removed: guild_ui["boss"].text = "완료" if u.call("g_boss") >= Guild.BOSS_N else "도전"
# # # # 	# Removed: guild_ui["boss"].text = "내일 다시" if u.call("g_boss") >= Guild.BOSS_N else "도전"
# # # # 	guild_ui["boss"].text = "내일 다시" if u.call("g_boss") >= Guild.BOSS_N else "%d회 도전" % Guild.boss_n(gm) if Guild.boss_n(gm) > 1 else "도전"   # Modified: C-325 — 하루 횟수를 다 쓴 다른 단추와 같은 말
# # # # 	guild_ui["boss"].disabled = not op or u.call("g_boss") >= Guild.BOSS_N
# # # # 	for gk in ["check", "don", "boss"]:   # Added: C-29 — 오늘 할 수 있는 일은 금색
# # # # 		_hl(guild_ui[gk], not guild_ui[gk].disabled)
# # # # 	for i in range(Guild.SHOP.size()):
# # # # 		guild_ui["shop"][i].disabled = not op or Guild.coin(gm) < int(Guild.SHOP[i][1]) or Guild.bought(gm, i)   # Modified: 하루 1회
# # # # 		var gk: Variant = Guild.item(gm, i)[2]   # Added: C-29 — 물건 그림
# # # # 		(guild_ui["shop"][i].get_meta("pic") as TextureRect).texture = UiTheme.icon("res://assets/icons/%s.png" % ("mat_%d" % gk if gk is int else "cur_gem" if gk == "gems" else "cur_gold"), 38)   # Modified: C-269 — 58 / C-133
# # # # 		# Removed: guild_ui["shop"][i].text = "%s\n%s" % [Guild.item(gm, i)[0],   # Modified: 루프 26회차 — 다 쓴 재료는 골드 주머니
# # # # # Removed:  "구매함" if Guild.bought(gm, i) else "코인 %d" % Guild.SHOP[i][1]]   # Added
# # # # 		(guild_ui["shop"][i].get_meta("nm") as Label).text = Guild.item(gm, i)[0]   # Modified: C-133
# # # # 		# Removed: guild_ui["shop"][i].text = "구매함" if Guild.bought(gm, i) else str(Guild.SHOP[i][1])
# # # # 		guild_ui["shop"][i].text = "내일 다시" if Guild.bought(gm, i) else str(Guild.SHOP[i][1])   # Modified: C-303 — 언제 다시 살 수 있는지
# # # # 		guild_ui["shop"][i].icon = null if Guild.bought(gm, i) else UiTheme.icon("res://assets/icons/coin_guild.png", 26)   # Added: C-303 — 산 뒤에도 코인 그림이 남던 것
# # # # 		(guild_ui["shop"][i].get_meta("pic") as Control).modulate = Color(0.5, 0.5, 0.55) if Guild.bought(gm, i) else Color.WHITE   # Added: C-303 — 일일 상점처럼
# # # # 	guild_ui["all"].visible = guild_ui["shop"].filter(func(b): return not b.disabled).size() >= 2   # Added: C-208
# # # # 	guild_ui["all"].text = "모두 구매   %d" % Guild.all_cost(gm)   # Added: C-403 — 일일 상점처럼 값
# # # # 	guild_ui["all"].icon = UiTheme.icon("res://assets/icons/coin_guild.png", 26)
# # # # 	_mid_icon(guild_ui["all"])
# # # # 	var lines: Array = []
# # # # 	for r in Guild.member_rows(gm):
# # # # 		lines.append("%s  ·  승급 %d단  ·  오늘 기여 %d" % r)
# # # # 	# guild_ui["mem"].text = "\n".join(lines)   # Removed: UI-8
# # # # 	if "\n".join(lines) != guild_ui["msig"]:   # Added: UI-8 — 바뀔 때만 카드 다시 그림
# # # # 		guild_ui["msig"] = "\n".join(lines)
# # # # 		for ch in guild_ui["mem"].get_children():
# # # # 			guild_ui["mem"].remove_child(ch)   # Added: C-269 — 새 줄과 한 프레임 겹치지 않게
# # # # 			ch.queue_free()
# # # # # Removed: 		for ln in lines:
# # # # # Removed: 			var gl := Label.new()
# # # # # Removed: 			gl.text = ln
# # # # # Removed: 			if str(ln).begins_with("나 "):
# # # # # Removed: 				gl.add_theme_color_override("font_color", Color(1, 0.86, 0.4))
# # # # # Removed: 			_card(guild_ui["mem"]).add_child(gl)
# # # # 		# Removed: var mi := 0
# # # # 		# Removed: for r in Guild.member_rows(gm):   # Modified: C-47 — 글 한 줄 → 얼굴 있는 줄
# # # # 		# Removed: _rank_row(guild_ui["mem"], "", mi - 1, str(r[0]), "승급 %d단" % r[1], "기여 %d" % r[2], mi == 0)
# # # # 		# Removed: mi += 1
# # # # 		var mr := Guild.member_rows(gm)   # Modified: C-58 — 오늘 기여가 많은 순서로 순위를 붙임
# # # # 		var ord := range(mr.size())
# # # # 		ord.sort_custom(func(x, y): return mr[x][2] > mr[y][2] or (mr[x][2] == mr[y][2] and x < y))
# # # # 		for k in range(ord.size()):
# # # # 			var r: Array = mr[ord[k]]
# # # # 			# Removed: _rank_row(guild_ui["mem"], str(k + 1), ord[k] - 1, str(r[0]), "승급 %d단" % r[1], "기여 %d" % r[2], ord[k] == 0)
# # # # 			_rank_row(guild_ui["mem"], str(k + 1), ord[k] - 1, str(r[0]), "", "기여 %d" % r[2], ord[k] == 0)   # Modified: C-269 — 승급 단 뺌
# # # # 			(guild_ui["mem"].get_child(-1) as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
# # # #
# # # #
# # # #
# # # # # Added: 동료 UI (companions.gd) — 편성 3칸(일러스트 얼굴) + 등급별 동료 목록 + 상세 창(일러스트·스킬·강화·전용 장비·코스튬)


var comp_ui := {}


func _shard_text(have, need) -> String:   # Added: 비판 평가 C-10 — "조각 3.66조/1" 처럼 넘치는 숫자 대신, 모였으면 "강화 가능"
	return "강화 가능" if have >= need else "조각 %s/%s" % [NumFmt.korean(float(have)), NumFmt.korean(float(need))]


# Removed: func _comp_face(p, id: String) -> AtlasTexture:   # 일러스트 얼굴 부분
func _comp_face(p, id: String) -> Texture2D:   # Modified: 그래픽 개편 — 새 초상화가 있으면 그것
	if Companions.face(p, id).begins_with("res://assets/art/"):
		return UiTheme.icon(Companions.face(p, id), 150)   # Modified: 그래픽 개편
	var at := AtlasTexture.new()
	at.atlas = load(Companions.illust(p, id))
	at.region = Rect2(104, 30, 176, 150)
	return at


# Added: 비판 평가 C-18 — 등급 색 카드 (위 그림, 아래 이름, 맨 아래 조각 막대, 왼쪽 위 딱지·오른쪽 위 ▲). 동료·도감·소환 결과 공용
func _tile(b: Button, size: Vector2, icon_w: int) -> void:
	b.custom_minimum_size = size
	b.expand_icon = false
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.add_theme_constant_override("icon_max_width", icon_w)
	b.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
	var bar := ProgressBar.new()
	bar.name = "bar"
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.step = 0.001
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(bar)
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = 8
	bar.offset_right = -8
	bar.offset_top = -13
	bar.offset_bottom = -6
	for t in [["tag", Control.PRESET_TOP_LEFT, UiTheme.GOLD], ["up", Control.PRESET_TOP_RIGHT, Color("6fe06f")]]:
		var tl := Label.new()
		tl.name = t[0]
		tl.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
		tl.add_theme_color_override("font_color", Color(0.1, 0.07, 0.02))
		tl.add_theme_constant_override("outline_size", 0)
		var sb := UiTheme.box(t[2], Color(0, 0, 0, 0), 5, 0)
		sb.set_content_margin_all(1)
		sb.content_margin_left = 5
		sb.content_margin_right = 5
		tl.add_theme_stylebox_override("normal", sb)
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tl)
		tl.set_anchors_preset(t[1])
		tl.grow_horizontal = Control.GROW_DIRECTION_BEGIN if t[0] == "up" else Control.GROW_DIRECTION_END
		# Removed: tl.position = Vector2(size.x - 4, 4) if t[0] == "up" else Vector2(4, 4)
		tl.offset_left = -4.0 if t[0] == "up" else 4.0   # Modified: C-84 — 칸 크기가 정해지기 전에 자리를 잡아 ▲ 가 칸 밖으로 나가던 것
		tl.offset_right = tl.offset_left
		tl.offset_top = 4.0
		tl.offset_bottom = 4.0


# Added: C-36 — "노랑★2" 글자 대신 색 별을 그림 위에 겹쳐 보여 줌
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
		l.add_theme_font_size_override("font_size", 16)
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.1))
		l.add_theme_constant_override("outline_size", 7)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
	l.text = _star_str(n)
	l.add_theme_color_override("font_color", Codex.STAR_COLS[Codex.star_parts(n)[0]])


# Added: C-36 — 처음 만난 SR 이상 동료의 등장 장면 (빛줄기 + 전신 그림). 누르거나 2.5초 뒤 다음
func _toggle_chip(b: Button) -> void:   # Added: C-335 — 전투 화면 위의 켜고 끄는 단추 (AUTO, 자동 도전)
	UiTheme.overlay(b, false)
	for st in ["pressed", "hover_pressed"]:
		var sb := UiTheme.box(Color(0.32, 0.2, 0.03, 0.85), UiTheme.GOLD, 12, 2)
		sb.set_content_margin_all(6)
		b.add_theme_stylebox_override(st, sb)
	for cn in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(cn, UiTheme.GOLD)


func _boost(c: Control, txt: String) -> void:   # Added: C-147 — 강화한 칸: 금빛이 훑고 지나가고 불티와 글이 떠오름
	battle_view.power_up()
	var ov: Control = c.get_meta("boost") if c.has_meta("boost") and is_instance_valid(c.get_meta("boost")) else null
	if ov == null:
		ov = Control.new()
		ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ov.z_index = 20
		# Removed: add_child(ov)
		var host: Window = c.get_window()   # Modified: C-148 — 팝업 안의 칸이면 그 창에 붙임
		if host == get_window():
			add_child(ov)
		else:
			ov.top_level = true   # 창이 자식 크기를 맞춰 버리지 않게
			host.add_child(ov)
		c.set_meta("boost", ov)
		var o := ov
		o.draw.connect(func():
			var t: float = (Time.get_ticks_msec() - int(o.get_meta("t0"))) / 800.0
			if t >= 1.0 or not is_instance_valid(c) or not c.is_visible_in_tree():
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
			var w := get_theme_default_font().get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			# Removed: _pic_text(o, Vector2(sz.x * 0.65 - w / 2.0, sz.y * 0.5 + 9.0 - 22.0 * t), tx, fs, Color(0.55, 1.0, 0.55, minf(5.0 - 5.0 * t, 1.0))))
			_pic_text(o, Vector2(sz.x * 0.65 - w / 2.0, sz.y * (0.5 if sz.y < 120.0 else 0.26) + 9.0 - 22.0 * t), tx, fs, Color(0.55, 1.0, 0.55, minf(5.0 - 5.0 * t, 1.0))))   # Modified: C-320 — 높은 칸은 글 위 빈 곳에 ("72/72+1" 처럼 붙던 것)
		o.create_tween().set_loops().tween_callback(func():
			if Time.get_ticks_msec() - int(o.get_meta("t0")) > 800:
				o.queue_free()
			else:
				if is_instance_valid(c):   # Added: C-148 — 창이 자리 잡거나 목록이 밀려도 칸을 따라감
					o.size = c.size
					o.global_position = c.global_position
				o.queue_redraw()).set_delay(0.016)
	ov.set_meta("t0", Time.get_ticks_msec())   # 꾹 누르는 동안은 같은 칸을 처음부터 다시
	ov.set_meta("txt", txt)
	ov.size = c.size
	ov.global_position = c.global_position


func _boost_diff(cards: Array, before: Array, after: Array) -> void:   # Added: C-147 — 오른 칸만
	var brk := cards == grow_cards and mini(after[0], after[1]) / 100 > mini(before[0], before[1]) / 100   # Added: C-434 — 골드 능력치 돌파
	for i in range(cards.size()):
		if after[i] > before[i]:
			_boost(cards[i], "+%d%s" % [after[i] - before[i], "  돌파!" if brk and i < 2 else ""])   # Modified: C-434


var summon_cut := true


# Removed: BM — 아래 _summon_burst 로 바꿈
# func _summon_burst(col: Color) -> void:   # Added: C-96 — 결과 창 앞 0.7초 소환진: 푸른빛으로 돌다가 이번 최고 등급 색으로 터짐 (누르면 건너뜀)
# 	var c := Control.new()
# 	c.set_anchors_preset(Control.PRESET_FULL_RECT)
# 	c.mouse_filter = Control.MOUSE_FILTER_STOP
# 	c.z_index = 100
# 	c.set_meta("cut", true)
# 	add_child(c)
# 	var t0 := Time.get_ticks_msec()
# 	c.draw.connect(func():
# 		var t := (Time.get_ticks_msec() - t0) / 700.0
# 		var m := c.size * Vector2(0.5, 0.44)
# 		var q := Color("6fb4ff").lerp(col.lightened(0.25), smoothstep(0.35, 0.6, t))
# 		var r := 190.0 * smoothstep(0.0, 0.35, t)
# 		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.02, 0.02, 0.07, 0.85 * minf(t * 6.0, 1.0)))
# 		for k in range(10):   # 번지는 빛
# 			c.draw_circle(m, r * (1.5 - k * 0.13), Color(q, 0.05))
# 		for w in [[1.0, 6.0], [0.86, 2.0], [0.5, 3.0]]:
# 			c.draw_arc(m, r * w[0], 0.0, TAU, 72, q, w[1], true)
# 		for g in range(2):   # 엇갈려 도는 세모 둘
# 			var tri := PackedVector2Array()
# 			for k in range(4):
# 				tri.append(m + Vector2.from_angle(t * 2.5 + g * PI + k * TAU / 3.0) * r * 0.86)
# 			c.draw_polyline(tri, q, 3.0, true)
# 		for k in range(24):   # 가운데로 모이는 빛알
# 			var far := fposmod(k * 0.37 - t * 1.6, 1.0)
# 			c.draw_circle(m + Vector2.from_angle(k * 2.4 + t) * (r * 0.3 + 330.0 * far), 2.0 + 4.0 * (1.0 - far), Color(q.lightened(0.5), 1.0 - far))
# 		c.draw_circle(m, r * 0.22 * (1.0 + 0.25 * sin(t * 22.0)), Color(q.lightened(0.7), 0.9))
# 		var bang := smoothstep(0.72, 1.0, t)
# 		c.draw_circle(m, bang * c.size.y, Color(col.lightened(0.6), bang)))
# 	c.create_tween().set_loops().tween_callback(c.queue_redraw).set_delay(0.016)
# 	c.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: c.queue_free())
# 	c.create_tween().tween_callback(c.queue_free).set_delay(0.7)
# 	await c.tree_exited


const CIRCLE := [preload("res://assets/ui/circle_out.png"), preload("res://assets/ui/circle_in.png")]   # Added: C-582 — tools/gen_circle.py


func _summon_burst(col: Color, top := 1, named := true) -> void:   # Modified: BM — 등급이 한 단계씩 올라가는 연출. 셋에 하나는 파란빛에서 곧바로 터짐 (누르면 건너뜀)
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
			# Removed: _sfx("enhance")
			_sfx("tier", pow(2.0, [0, 0, 0, 4, 7, 12][clampi(at, 0, 5)] / 12.0))   # Modified: C-451 — 오를수록 높은 음
			_buzz([0, 0, 0, 40, 80, 140][clampi(at, 0, 5)])   # Added: C-553 — SSR · UR · EX 로 오를수록 길게
		var hit := clampf(1.0 - (s - float(c.get_meta("hit", -9.0))) / 0.25, 0.0, 1.0)
		var t := s / total
		var m := c.size * Vector2(0.5, 0.44) + Vector2(sin(s * 90.0), cos(s * 77.0)) * 9.0 * hit
		var q: Color = Color("6fb4ff") if at <= 1 and top > 1 else (Codex.rarities[at]["color"] as Color).lightened(0.2)
		if top <= 1:
			q = Color("6fb4ff").lerp(col.lightened(0.25), smoothstep(0.35, 0.6, t))
		var r := 190.0 * smoothstep(0.0, 0.25, s) * (1.0 + 0.09 * maxi(at - 1, 0) + 0.18 * hit)
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.02, 0.02, 0.07, 0.94 * minf(s * 9.0, 1.0)))   # Modified: C-582 (0.85) — 뒤의 메뉴가 비치던 것
		if at >= 3:
			UiTheme.rays(c, m, 620.0, Color(q, 0.35 + 0.4 * hit), s * 2.0)
		for k in range(10):   # 번지는 빛
			c.draw_circle(m, r * (1.5 - k * 0.13), Color(q, 0.05))
		# Removed: for w in [[1.0, 6.0], [0.86, 2.0], [0.5, 3.0]]:
		# Removed: 	c.draw_arc(m, r * w[0], 0.0, TAU, 72, q, w[1], true)
		# Removed: for g in range(2):   # 엇갈려 도는 세모 둘
		# Removed: 	var tri := PackedVector2Array()
		# Removed: 	for k in range(4):
		# Removed: 		tri.append(m + Vector2.from_angle(s * (3.5 + at) + g * PI + k * TAU / 3.0) * r * 0.86)
		# Removed: 	c.draw_polyline(tri, q, 3.0, true)
		for g in range(2):   # Modified: C-582 — 가는 선 도형 → 룬 마법진 그림 두 겹이 엇갈려 돎 (등급이 오를수록 빨리, 커짐)
			var cr := r * 1.25 / 0.86
			c.draw_set_transform(m, (s * (0.8 + 0.5 * at)) * (-1.0 if g == 0 else 1.6))
			c.draw_texture_rect(CIRCLE[g], Rect2(-cr, -cr, cr * 2.0, cr * 2.0), false, q.lightened(0.5 * hit))
		c.draw_set_transform(Vector2.ZERO)
		for k in range(24):   # 가운데로 모이는 빛알
			var far := fposmod(k * 0.37 - s * 2.3, 1.0)
			c.draw_circle(m + Vector2.from_angle(k * 2.4 + s) * (r * 0.3 + 330.0 * far), 2.0 + 4.0 * (1.0 - far), Color(q.lightened(0.5), 1.0 - far))
		# Removed: c.draw_circle(m, r * 0.22 * (1.0 + 0.25 * sin(s * 31.0)), Color(q.lightened(0.7), 0.9))
		for k in range(12):   # Modified: C-582 — 납작한 흰 원 → 번지는 빛덩이
			c.draw_circle(m, r * 0.5 * (1.0 + 0.12 * sin(s * 31.0)) * (1.0 - k / 13.0), Color(q.lightened(0.06 * k), 0.04 + 0.016 * k))
		if hit > 0.0:   # 승급할 때 퍼지는 고리
			c.draw_arc(m, r * 1.25 + 420.0 * (1.0 - hit), 0.0, TAU, 72, Color(q.lightened(0.4), hit), 10.0, true)
		if named and at >= 2:
			var nm := str(Codex.rarities[at]["name"])
			var fs := int(76 + 26 * hit)
			_pic_text(c, m + Vector2(-get_theme_default_font().get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0, r * 1.25 + 105.0), nm, fs, q.lightened(0.3))   # Modified: C-582 — 마법진 아래로
		var bang := smoothstep(total - 0.2, total, s)
		c.draw_circle(m, bang * c.size.y, Color(col.lightened(0.6), bang)))
	c.create_tween().set_loops().tween_callback(c.queue_redraw).set_delay(0.016)
	c.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: c.queue_free())
	c.create_tween().tween_callback(c.queue_free).set_delay(total)
	await c.tree_exited

func _new_cuts(rs: Array) -> void:   # Added: C-452 — 새로 얻은 SR 이상 동료와 SSR 이상 장비·스킬·펫·유물의 등장 장면 (높은 등급 셋까지, 같은 등급이면 동료 먼저)
	if not summon_cut:
		return
	var news: Array = []   # [등급, 동료인지, id]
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


func _comp_cut(id: String) -> void:   # Modified: C-452 — 동료 말고 도감 아이템도
	var it := Codex.item(id)
	# Removed: var col := Companions.color(id)
	var col := Companions.color(id) if it.is_empty() else Codex.color(id)
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.z_index = 100
	c.set_meta("cut", true)   # Added: C-85
	add_child(c)
	var t0 := Time.get_ticks_msec()
	c.draw.connect(func():
		var t := (Time.get_ticks_msec() - t0) / 1000.0
		var a := clampf(t / 0.25, 0.0, 1.0)
		var m := c.size * Vector2(0.5, 0.44)
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.02, 0.02, 0.07, 0.94 * a))
		# Removed: for i in range(14):   # 도는 빛줄기 — 가운데 밝고 끝은 투명
		# Removed: 	var an := i * TAU / 14.0 + t * 0.35
		# Removed: 	var far := 900.0 * a
		# Removed: 	c.draw_polygon(PackedVector2Array([m, m + Vector2.from_angle(an) * far, m + Vector2.from_angle(an + 0.24) * far]), PackedColorArray([Color(col.lightened(0.4), 0.75 * a), Color(col, 0.0), Color(col, 0.0)]))
		UiTheme.rays(c, m, 900.0 * a, Color(col.lightened(0.25), 0.75 * a), t * 1.4)   # Modified: C-583 — 딱딱한 부채꼴 → 소환과 같은 빛살
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, clampf(1.0 - t / 0.45, 0.0, 1.0) * 0.9)))
	var pic := TextureRect.new()
	# Removed: pic.texture = load(Companions.illust(game, id))
	pic.texture = load(Companions.illust(game, id)) if it.is_empty() else UiTheme.icon(Codex.icon(id), 320)   # Modified: C-452
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = UiTheme.FILTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Removed: pic.position = Vector2(size.x * 0.5 - 270.0, size.y * 0.44 - 330.0)
	# Removed: pic.size = Vector2(540, 660)
	pic.size = Vector2(540, 660) if it.is_empty() else Vector2(320, 320)   # Modified: C-452
	pic.position = size * Vector2(0.5, 0.44) - pic.size / 2.0
	pic.pivot_offset = pic.size / 2.0
	c.add_child(pic)
	# Removed: var inf := Companions.info(id)
	var inf := Companions.info(id) if it.is_empty() else {"rarity": it["rarity"], "name": it["name"], "role": "%s %s" % [Codex.EFFECT_NAMES[it["effect"]], Codex.eff_text(game, id)]}   # Modified: C-452
	for t in [["NEW", 0.08, 40, UiTheme.GOLD], [Codex.rarities[inf["rarity"]]["name"], 0.72, 64, col.lightened(0.2)], [inf["name"], 0.79, 40, Color.WHITE], [inf["role"], 0.84, 24, col.lightened(0.45)]]:   # Modified: C-452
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
	var tw := c.create_tween()
	tw.tween_property(pic, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tk := c.create_tween().set_loops()
	tk.tween_callback(c.queue_redraw).set_delay(0.016)
	c.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed and Time.get_ticks_msec() - t0 > 250: c.queue_free())
	c.create_tween().tween_callback(c.queue_free).set_delay(2.5)
	# Removed: _sfx("enhance")
	_sfx("rare" if int(inf["rarity"]) >= 3 else "tier")   # Modified: C-452 / C-451
	await c.tree_exited


func _reveal(cards: Array) -> void:   # Added: C-36 — 낮은 등급부터 한 장씩, SSR 이상은 멈칫한 뒤 번쩍. [카드, 등급]
	for cd in cards:
		cd[0].modulate.a = 0.0
	if cards.is_empty():
		return
	var tw: Tween = cards[0][0].get_parent().create_tween()   # 창이 닫히면 같이 끝남
	for i in range(cards.size() - 1, -1, -1):
		var b: Control = cards[i][0]
		tw.tween_callback(func(): if is_instance_valid(b): b.pivot_offset = b.size / 2.0)
		# Removed: if cards[i][1] >= 3:
		if cards[i][1] >= clampi(cards[0][1], 2, 3):   # Modified: C-152 — 첫 월드에서는 SR 이 가장 좋은 것
			tw.tween_interval(0.18)
			tw.tween_callback(func():
				if is_instance_valid(b):
					b.modulate = Color(3, 3, 3)
					b.scale = Vector2(1.3, 1.3)
					var t2 := b.create_tween().set_parallel()
					t2.tween_property(b, "modulate", Color.WHITE, 0.4)
					t2.tween_property(b, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					# Removed: _sfx("enhance"))
					_sfx("rare" if cards[i][1] >= 3 else "tier"))   # Modified: C-451
		else:
			tw.tween_callback(func(): if is_instance_valid(b): b.create_tween().tween_property(b, "modulate:a", 1.0, 0.12))
			tw.tween_interval(0.05)


func _two_line(nm: String) -> String:   # 카드 폭(102)에 안 들어가는 긴 이름은 마지막 낱말을 다음 줄로
	# Removed: return nm if nm.length() <= 7 or not nm.contains(" ") else nm.substr(0, nm.rfind(" ")) + "\n" + nm.substr(nm.rfind(" ") + 1)
	if nm.length() <= 7 or not nm.contains(" "):
		return nm
	var cut := nm.rfind(" ")   # Modified: C-271 — "별을 가르는 / 검" 처럼 한 글자만 떨어지던 것 → 두 줄이 비슷한 곳에서
	for i in range(cut):
		if nm[i] == " " and maxi(i, nm.length() - i - 1) < maxi(cut, nm.length() - cut - 1):
			cut = i
	return nm.substr(0, cut) + "\n" + nm.substr(cut + 1)


static func _deep(col: Color, k := 0.68) -> Color:   # Added: C-221 — 등급 색의 어두운 바탕. 금색(SSR)은 그대로 어둡게 하면 탁한 올리브색이라 주황 쪽으로
	var c := col.darkened(k)
	return Color.from_hsv(0.065, 0.78, minf(c.v * 1.5, 1.0)) if col.s > 0.5 and col.h > 0.09 and col.h < 0.17 else c


func _tile_look(b: Button, col: Color, own: bool) -> void:   # 등급 색 바탕 + 테두리 (없으면 어두운 회색)
	b.remove_theme_color_override("icon_hover_color")   # Added: C-101 — 빈 칸 실루엣(_ghost) 색 되돌림
	b.remove_theme_color_override("icon_pressed_color")
	for st in ["normal", "hover", "pressed"]:
		# Removed: var bg := col.darkened(0.68) if own else Color("38416a")
		var bg := _deep(col) if own else Color("38416a")   # Modified: C-221
		# Removed: var sb := UiTheme.box(bg.lightened(0.12) if st == "hover" else bg, col if own else Color("39406080"), 10, 2)
		var edge := col if own else Color("39406080")
		if not own and Codex.rarities.any(func(q): return Color(q["color"]) == col):   # Added: C-593 — 못 얻은 칸이 배경에 묻혀 안 보이던 것 → 어두운 등급 색 바탕과 테두리 (빈 자리 칸은 그대로)
			bg = _deep(col, 0.76)
			edge = col.darkened(0.2)
		var sb := UiTheme.box(bg.lightened(0.12) if st == "hover" else bg, edge, 10, 2)   # Modified: C-593
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		sb.content_margin_top = 8
		sb.content_margin_bottom = 16 if b.has_node("bar") else 6
		b.add_theme_stylebox_override(st, sb)


func _rar_mark(host: Control, r: int) -> void:   # Added: C-576 — 등급 색 바탕과 굵은 테두리, 등급 딱지 (사용자 요청: 뽑거나 받는 동료·장비·유물). r < 0 이면 뗌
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
		var pb := UiTheme.box(_deep(col, 0.55), col, 10, 4)
		pb.set_content_margin_all(9)
		host.add_theme_stylebox_override("panel", pb)
	elif host.get_theme_stylebox("normal") is StyleBoxFlat:
		for st in ["normal", "hover", "pressed"]:
			var sb: StyleBoxFlat = host.get_theme_stylebox(st)
			sb.bg_color = _deep(col, 0.55).lightened(0.1 if st == "hover" else 0.0)
			sb.set_border_width_all(4)
	else:   # 그림 틀을 쓰는 보상 칸은 상태마다 바탕이 바뀌므로 테두리만 덧씌움
		if edge == null:
			edge = Panel.new()
			edge.name = "rarf"
			edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			host.add_child(edge)
			# Removed: edge.set_anchors_preset(Control.PRESET_FULL_RECT)
			edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # Modified: C-579 — 테두리가 칸만큼 안 펴지고 조각으로 남던 것
		edge.visible = true
		edge.add_theme_stylebox_override("panel", UiTheme.box(Color(col, 0.0), col, 10, 4))   # Modified: C-579 — 안쪽 색이 그림까지 물들이던 것
	if chip == null:
		chip = Label.new()
		chip.name = "rarc"
		chip.add_theme_font_size_override("font_size", 16)
		chip.add_theme_color_override("font_color", Color(0.06, 0.05, 0.1))
		chip.add_theme_constant_override("outline_size", 0)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(chip)
		if host is Container:
			chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			var lift := func(): chip.position = Vector2(-4, -7)   # Added: C-592 — 작은 상품 칸에서 딱지가 동료 얼굴을 가리던 것 → 모서리에 걸침
			host.sort_children.connect(lift)
		else:
			chip.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			chip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			chip.offset_left = -4.0
			chip.offset_right = -4.0
			chip.offset_top = 4.0
			if edge != null:   # Added: C-579 — 작은 보상 칸은 딱지가 얼굴을 가려 왼쪽 위 모서리로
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


func _n_tag(n: float, fresh: bool) -> String:   # Added: C-229 — 소환 결과 딱지: 한 장이면 "x1" 은 뺌
	return " ".join((["NEW"] if fresh else []) + (["x%s" % _cnt(n)] if n > 1.0 else []))


func _tile_state(b: Button, tag: String, up: bool, frac: float) -> void:   # frac < 0 이면 막대 숨김
	(b.get_node("tag") as Label).text = tag
	(b.get_node("tag") as Label).visible = tag != ""
	(b.get_node("up") as Label).text = "▲"
	(b.get_node("up") as Label).visible = up
	(b.get_node("bar") as ProgressBar).visible = frac >= 0.0
	(b.get_node("bar") as ProgressBar).value = clampf(frac, 0.0, 1.0)


# Removed: func _build_comp(v: VBoxContainer) -> void:
# Removed: 	Companions._ensure()
# Removed: 	var hb := HBoxContainer.new()
# Removed: 	v.add_child(hb)
# Removed: 	var hl := Label.new()
# Removed: 	hl.add_theme_color_override("font_color", UiTheme.GOLD)
# Removed: 	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# Removed: 	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# Removed: 	hb.add_child(hl)
	# Removed: _btn(hb, "⭐ 소환", func(): _open_page("소환")).add_theme_color_override("font_color", UiTheme.GOLD)   # Added: C-19 — 소환 화면 바로가기
# Removed: 	_btn(hb, "소환", func(): _open_page("소환")).add_theme_color_override("font_color", UiTheme.GOLD)   # Added: C-19 — 소환 화면 바로가기   # Modified: C-24 — 글 줄임
# Removed: 	_btn(hb, "자동 편성", func(): Companions.auto_form(game); _refresh())
# Removed: 	var cupb := _btn(hb, "일괄 별 강화", func():   # Modified: 루프 55회차 — 가능 수 표시용으로 보관
# Removed: 		var n := 0
# Removed: 		for c in Companions.all:
# Removed: 			while Companions.star_up(game, c["id"]):
# Removed: 				n += 1
		# Removed: battle_view.flash("동료 별 %d회 강화" % n if n > 0 else "조각이 부족합니다 (같은 동료를 더 만나면 조각)")
# Removed: 		battle_view.flash("동료 별 %d회 강화" % n if n > 0 else "조각이 부족합니다")   # Modified: C-24 — 글 줄임
# Removed: 		if n > 0:
# Removed: 			_sfx("enhance")
# Removed: 		_refresh())
# Removed: 	var party := HBoxContainer.new()
# Removed: 	party.alignment = BoxContainer.ALIGNMENT_CENTER
# Removed: 	party.add_theme_constant_override("separation", 8)
# Removed: 	v.add_child(party)
# Removed: 	var slots: Array = []
# Removed: 	for i in range(Companions.SLOTS):
# Removed: 		var b := Button.new()
# Removed: 		b.custom_minimum_size = Vector2(204, 96)   # Modified: C-18 — 210 → 204, 셋째 칸 끝이 스크롤바에 가리던 것
# Removed: 		b.expand_icon = true
# Removed: 		b.add_theme_font_size_override("font_size", 14)   # Modified: UI-4 — ui_audit 작은 글자/버튼
# Removed: 		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
# Removed: 		var idx := i
# Removed: 		b.pressed.connect(func():
# Removed: 			var pt := Companions.party(game)
# Removed: 			if idx < pt.size():
# Removed: 				_comp_detail(pt[idx]))
# Removed: 		party.add_child(b)
# Removed: 		slots.append(b)
# Removed: 	var rows: Array = []
# Removed: 	var cells: Array = []
# Removed: 	for r in range(Codex.rarities.size()):
# Removed: 		var rl := Label.new()
# Removed: 		rl.add_theme_color_override("font_color", Codex.rarities[r]["color"])
# Removed: 		v.add_child(rl)
# Removed: 		var flow := HFlowContainer.new()
# Removed: 		flow.add_theme_constant_override("h_separation", 4)
# Removed: 		flow.add_theme_constant_override("v_separation", 4)
# Removed: 		v.add_child(flow)
# Removed: 		rows.append([rl, r, flow])
# Removed: 		for c in Companions.all:
# Removed: 			if c["rarity"] != r:
# Removed: 				continue
# Removed: 			var id: String = c["id"]
# Removed: 			var b := _btn(flow, "", func(): _comp_detail(id))
			# Removed: b.expand_icon = true
			# Removed: b.custom_minimum_size = Vector2(166, 52)
			# Removed: b.add_theme_font_size_override("font_size", 14)   # Modified: UI-2 — 11px 는 폰에서 읽기 어려움 (ui_audit 작은 글자) → 14px
			# Removed: b.alignment = HORIZONTAL_ALIGNMENT_LEFT
# Removed: 			_tile(b, Vector2(124, 152), 84)   # Modified: C-18 — 가로로 긴 작은 칸 → 초상화 카드 (한 줄 5명)
# Removed: 			cells.append([b, id])
# Removed: 	comp_ui = {"head": hl, "slots": slots, "rows": rows, "cells": cells, "up": cupb}   # Modified: 루프 55회차 — "up" 추가
#
#
# Removed: func _refresh_comp() -> void:
# Removed: 	var pt := Companions.party(game)
	# Modified: 루프 27회차 — 시너지 표시 ✔/✘(글꼴에서 x 로 보임) → 달성/미달성
# Removed: 	var cups := 0   # Added: 루프 55회차 — 지금 별 강화 가능한 동료 수
# Removed: 	for c in Companions.all:
# Removed: 		if Companions.owned(game, c["id"]) and Companions.shards(game, c["id"]) >= Companions.star_need(game, c["id"]):
# Removed: 			cups += 1
# Removed: 	comp_ui["up"].text = "일괄 별 강화\n%d명 가능" % cups if cups > 0 else "일괄 별 강화"
# Removed: 	comp_ui["up"].modulate = Color(1.0, 0.85, 0.3) if cups > 0 else Color.WHITE
	# Removed: comp_ui["head"].text = "동료 %d/%d명 · 편성 %d/%d · 직업 시너지 %s (서로 다른 직업 3명 → 전투력 +%d%%)\n영혼석 %s · 같은 동료를 또 만나면 조각 → 별 강화" % [Companions.discovered(game), Companions.all.size(), pt.size(), Companions.SLOTS, "달성" if Companions.synergy(game) else "미달성", int(Companions.SYNERGY_PCT * 100.0), NumFmt.korean(float(game.mats[Companions.SYS]))]
# Removed: 	comp_ui["head"].text = "동료 %d/%d명 · 영혼석 %s\n%s" % [Companions.discovered(game), Companions.all.size(), NumFmt.korean(float(game.mats[Companions.SYS])),   # Modified: C-19 — 세 줄 설명 → 두 줄
		# Removed: "직업 시너지 달성! 전투력 +%d%%" % int(Companions.SYNERGY_PCT * 100.0) if Companions.synergy(game) else "서로 다른 직업 3명을 편성하면 전투력 +%d%%" % int(Companions.SYNERGY_PCT * 100.0)]
# Removed: 		"직업 시너지 +%d%%" % int(Companions.SYNERGY_PCT * 100.0) if Companions.synergy(game) else "서로 다른 직업 3명: 전투력 +%d%%" % int(Companions.SYNERGY_PCT * 100.0)]   # Modified: C-24 — 글 줄임
# Removed: 	for i in range(Companions.SLOTS):
# Removed: 		var b: Button = comp_ui["slots"][i]
# Removed: 		var sig := "%s|%s|%d" % [pt[i] if i < pt.size() else "", (Companions.describe(game, pt[i]) if i < pt.size() else ""), Companions.discovered(game)]   # Modified: 루프 52회차 — 보유 수가 바뀌면 빈 칸 문구 갱신
# Removed: 		if b.get_meta("sig", "") == sig:
# Removed: 			continue
# Removed: 		b.set_meta("sig", sig)
# Removed: 		if i < pt.size():
# Removed: 			var c := Companions.info(pt[i])
# Removed: 			b.icon = _comp_face(game, pt[i])
# Removed: 			b.text = "%s\n[%s] %s Lv%d\n%s +%.0f%%" % [c["name"], Companions.rarity_name(pt[i]), Codex.star_text(Companions.star(game, pt[i])), Companions.lv(game, pt[i]), Companions.PASSIVE_NAMES[c["passive_type"]], Companions.passive(game, pt[i]) * 100.0]   # Modified: 색 별
# Removed: 			b.add_theme_color_override("font_color", Companions.color(pt[i]).lightened(0.35))
# Removed: 			_tile_look(b, Companions.color(pt[i]), true)   # Added: C-18
# Removed: 			b.tooltip_text = Companions.describe(game, pt[i])
# Removed: 		else:
# Removed: 			b.icon = null
			# Removed: b.text = "빈 칸\n아래 동료를 눌러 편성"   # Modified: 루프 27회차 — 칸 밖으로 넘치던 문구 줄임
			# Removed: b.text = "빈 칸\n아래 동료를 눌러 편성" if Companions.discovered(game) > pt.size() else "빈 칸\n동료를 더 소환하세요"   # Modified: 루프 52회차 — 편성할 동료가 없으면 소환 안내
# Removed: 			b.text = "빈 칸" if Companions.discovered(game) > pt.size() else "빈 칸"   # Modified: 루프 52회차 — 편성할 동료가 없으면 소환 안내   # Modified: C-24 — 글 줄임
# Removed: 			_tile_look(b, Color.WHITE, false)   # Added: C-18
# Removed: 			b.remove_theme_color_override("font_color")
# Removed: 			b.tooltip_text = ""
# Removed: 	for row in comp_ui["rows"]:
# Removed: 		var n := 0
# Removed: 		var tot := 0
# Removed: 		for c in Companions.all:
# Removed: 			if c["rarity"] == row[1]:
# Removed: 				tot += 1
# Removed: 				n += 1 if Companions.owned(game, c["id"]) else 0
		# Removed: row[0].text = "■ %s  %d/%d%s" % [Codex.rarities[row[1]]["name"], n, tot, "" if Codex.rarity_open(game, row[1]) else "  🔒 더 높은 월드에서 소환에 등장"]
# Removed: 		row[0].text = "%s  %d/%d%s" % [Codex.rarities[row[1]]["name"], n, tot, "" if Codex.rarity_open(game, row[1]) else "  잠김"]   # Modified: C-24 — 글 줄임
# Removed: 	for cell in comp_ui["cells"]:
# Removed: 		var b: Button = cell[0]
# Removed: 		var id: String = cell[1]
# Removed: 		var own := Companions.owned(game, id)
# Removed: 		var sig := "%s|%d|%d|%d|%s|%s" % [own, Companions.star(game, id), Companions.lv(game, id), Companions.shards(game, id), pt.has(id), Companions.wearing(game, id)]
# Removed: 		if b.get_meta("sig", "") == sig:
# Removed: 			continue
# Removed: 		b.set_meta("sig", sig)
# Removed: 		b.icon = _comp_face(game, id)
# Removed: 		b.tooltip_text = Companions.describe(game, id)
# Removed: 		_tile_look(b, Companions.color(id), own)   # Added: C-18
# Removed: 		if own:
			# Removed: b.text = "%s%s%s\n%s Lv%d · %s" % ["★" if pt.has(id) else "", "▲" if Companions.shards(game, id) >= Companions.star_need(game, id) else "", Companions.info(id)["name"], Codex.star_text(Companions.star(game, id)), Companions.lv(game, id), _shard_text(Companions.shards(game, id), Companions.star_need(game, id))]   # Modified: C-10   # Modified: 색 별   # Modified: 큰 수 표시 (억·조)
# Removed: 			b.text = "%s\n%s Lv%d" % [Companions.info(id)["name"].get_slice(" ", Companions.info(id)["name"].count(" ")), Codex.star_text(Companions.star(game, id)), Companions.lv(game, id)]   # Modified: C-18 — 카드엔 이름만, 편성·강화 가능·조각은 딱지와 막대로
# Removed: 			_tile_state(b, "편성" if pt.has(id) else "", Companions.shards(game, id) >= Companions.star_need(game, id), float(Companions.shards(game, id)) / maxf(float(Companions.star_need(game, id)), 1.0))
# Removed: 			b.add_theme_color_override("font_color", Companions.color(id).lightened(0.3))
# Removed: 			b.add_theme_color_override("icon_normal_color", Color.WHITE)
# Removed: 			b.modulate = Color.WHITE
# Removed: 		else:
			# Removed: b.text = "???\n%s · %s" % [Companions.rarity_name(id), Companions.info(id)["class"]]
			# Removed: b.text = "%s\n%s · 미보유" % [Companions.info(id)["name"], Companions.info(id)["class"]]   # Modified: C-17 — 장르 공통: 못 얻은 동료도 누구인지 보여 줘 뽑고 싶게
# Removed: 			b.text = "%s\n미보유" % Companions.info(id)["name"].get_slice(" ", Companions.info(id)["name"].count(" "))   # Modified: C-18
# Removed: 			_tile_state(b, "", false, -1.0)
# Removed: 			b.remove_theme_color_override("font_color")
			# Removed: b.add_theme_color_override("icon_normal_color", Color(0, 0, 0, 0.85))
# Removed: 			b.add_theme_color_override("icon_normal_color", Color(0.5, 0.5, 0.6))   # Modified: C-17 — 검은 그림자 → 어둡게
# Removed: 			b.modulate = Color(0.6, 0.6, 0.65)
#
#
# Removed: func _comp_detail(id: String) -> void:
# Removed: 	var c := Companions.info(id)
# Removed: 	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "동료 — %s [%s · %s]" % [c["name"], Companions.rarity_name(id), c["class"]]
# Removed: 	dlg.title = "%s [%s · %s]" % [c["name"], Companions.rarity_name(id), c["class"]]   # Modified: C-24 — 글 줄임
# Removed: 	dlg.ok_button_text = "닫기"
# Removed: 	var vb := VBoxContainer.new()
# Removed: 	dlg.add_child(vb)
# Removed: 	var top := HBoxContainer.new()
# Removed: 	top.add_theme_constant_override("separation", 10)
# Removed: 	vb.add_child(top)
# Removed: 	var ill := TextureRect.new()
# Removed: 	ill.custom_minimum_size = Vector2(180, 240)
# Removed: 	ill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
# Removed: 	ill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
# Removed: 	top.add_child(ill)
# Removed: 	var l := Label.new()
# Removed: 	l.custom_minimum_size = Vector2(400, 0)
# Removed: 	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# Removed: 	top.add_child(l)
# Removed: 	var grid := GridContainer.new()   # 성장 버튼 2열
# Removed: 	grid.columns = 2
# Removed: 	vb.add_child(grid)
# Removed: 	var go := _btn(vb, "★ 동료 소환하러 가기", func():   # Added: C-17 — 못 얻은 동료는 못 누르는 버튼 6개 대신
# Removed: 		dlg.hide()
# Removed: 		_open_page("소환"))
# Removed: 	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
# Removed: 	go.custom_minimum_size = Vector2(290, 48)
# Removed: 	var acts := {}
# Removed: 	for a in [["lv", "레벨업"], ["star", "별 강화"], ["w", "전용 무기 강화"], ["a", "전용 장신구 강화"], ["cos", "코스튬"], ["form", "편성"]]:
# Removed: 		var key: String = a[0]
# Removed: 		var b := _btn(grid, a[1], func():
# Removed: 			var ok := false
# Removed: 			match key:
# Removed: 				"lv": ok = Companions.lv_up(game, id)
# Removed: 				"star": ok = Companions.star_up(game, id)
# Removed: 				"w": ok = Companions.gear_up(game, id, 0)
# Removed: 				"a": ok = Companions.gear_up(game, id, 1)
# Removed: 				"cos":
# Removed: 					if Companions.has_costume(game, id):
# Removed: 						Companions.toggle_wear(game, id)
# Removed: 					else:
# Removed: 						ok = Companions.buy_costume(game, id)   # 다이아로 바로 구매 (버튼에 가격 표시)
# Removed: 				"form":
# Removed: 					if not Companions.toggle(game, id) and Companions.owned(game, id):   # 꽉 찼으면 맨 뒤 동료와 교체
# Removed: 						game.comp_party = Companions.party(game).slice(0, Companions.SLOTS - 1)
# Removed: 						Companions.toggle(game, id)
# Removed: 			if ok:
# Removed: 				_sfx("enhance")
# Removed: 			dlg.get_meta("upd").call()
# Removed: 			_refresh())
# Removed: 		b.custom_minimum_size = Vector2(290, 40)
# Removed: 		acts[key] = b
# Removed: 	var upd := func():
# Removed: 		var own := Companions.owned(game, id)
# Removed: 		grid.visible = own   # Added: C-17
# Removed: 		go.visible = not own
# Removed: 		ill.texture = load(Companions.illust(game, id))
# Removed: 		ill.texture_filter = UiTheme.FILTER   # Added: 그래픽 개편
		# Removed: ill.modulate = Color.WHITE if own else Color(0, 0, 0, 0.85)   (C-17 — 능력과 그림을 미리 보여 줌)
# Removed: 		l.text = Companions.describe(game, id)
# Removed: 		l.add_theme_color_override("font_color", Companions.color(id).lightened(0.45))   # Modified: C-17 — 못 얻은 동료도 등급 색
# Removed: 		acts["lv"].text = "레벨업 (골드 %s)" % NumFmt.korean(Companions.lv_cost(game, id))
# Removed: 		acts["lv"].disabled = not own or game.gold < Companions.lv_cost(game, id)
# Removed: 		acts["star"].text = "별 강화 (조각 %s/%s)" % [NumFmt.korean(float(Companions.shards(game, id))), NumFmt.korean(float(Companions.star_need(game, id)))]   # Modified: 큰 수 표시 (억·조)
# Removed: 		acts["star"].disabled = not own or Companions.shards(game, id) < Companions.star_need(game, id)
# Removed: 		acts["w"].text = "%s +%d (영혼석 %s)" % [c["weapon"], Companions.weapon(game, id), NumFmt.korean(Companions.gear_cost(game, id, 0))]
# Removed: 		acts["w"].disabled = not own or float(game.mats[Companions.SYS]) < Companions.gear_cost(game, id, 0)
# Removed: 		acts["a"].text = "%s +%d (영혼석 %s)" % [c["acc"], Companions.acc(game, id), NumFmt.korean(Companions.gear_cost(game, id, 1))]
# Removed: 		acts["a"].disabled = not own or float(game.mats[Companions.SYS]) < Companions.gear_cost(game, id, 1)
# Removed: 		acts["cos"].text = ("코스튬 %s: %s" % ["벗기" if Companions.wearing(game, id) else "입기", c["costume"]]) if Companions.has_costume(game, id) else "코스튬 구매: %s (다이아 %s)" % [c["costume"], NumFmt.korean(Companions.costume_cost(id))]
# Removed: 		acts["cos"].disabled = not own or (not Companions.has_costume(game, id) and game.gems < Companions.costume_cost(id))
# Removed: 		var on: bool = Companions.party(game).has(id)
		# Removed: acts["form"].text = "편성 해제" if on else ("편성 (%d/%d)" % [Companions.party(game).size(), Companions.SLOTS] if Companions.party(game).size() < Companions.SLOTS else "편성 (맨 뒤 동료와 교체)")
# Removed: 		acts["form"].text = "편성 해제" if on else ("편성 (%d/%d)" % [Companions.party(game).size(), Companions.SLOTS] if Companions.party(game).size() < Companions.SLOTS else "교체")   # Modified: C-24 — 글 줄임
# Removed: 		acts["form"].disabled = not own
# Removed: 	dlg.set_meta("upd", upd)
# Removed: 	upd.call()
# Removed: 	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
# Removed: 	add_child(dlg)
# Removed: 	dlg.popup_centered()
#
#
# Added: 장비·유물 도감 UI (codex.gd) — 등급(N~EX)별 줄, 아이템 칸에 마우스를 올리면 이름·효과, 누르면 상세(강화)


# ── 동료 화면 (Modified: C-25 — 역할군·네 갈래 강화에 맞춰 새로 짬. 옛 코드는 바로 위에 주석으로 보존) ──
const GROW := [["lv", "레벨", "cur_gold"], ["star", "별", "role_3"], ["skill", "스킬", "mat_1"], ["pas", "패시브", "mat_2"], ["w", "", ""], ["a", "", ""]]   # [종류, 이름, 그림]
var comp_filter := -1   # -1 전체, 0~3 역할


func _role_icon(role: int, h: int) -> Texture2D:
	# Removed: return UiTheme.icon("res://assets/art/role_%d.png" % role, h)
	return UiTheme.icon("res://assets/art/%s.png" % ("role_buff" if role == 3 else "role_%d" % role), h)   # Modified: C-263 — 지원 역할의 금색 별이 옆의 별 등급과 이어져 보이던 것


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
	# Removed: pc.add_child(party)
	var stage := PanelContainer.new()   # Added: C-120 — 빨간 칸 셋 → 월드 배경 위에 나란히 선 세 명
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
			if i < pt.size():
				_comp_detail(pt[i])
			else:
				var rest: Array = comp_ui["cells"].map(func(x): return x[1]).filter(func(x): return Companions.owned(game, x) and not pt.has(x))   # Added: C-243 — 쉬는 동료가 있으면 소환 대신 그 동료 창 ([편성])
				if not rest.is_empty():
					_comp_detail(rest[0])
					return
				_open_summon(Companions.SYS))   # Modified: C-56 — 동료 소환 탭으로
		# Removed: _tile(b, Vector2(200, 180), 118)
		# Removed: _tile(b, Vector2(200, 166), 118)   # Modified: C-44 — 아래 빈 자리만큼 줄여 목록이 더 보이게
		# Removed: _tile(b, Vector2(200, 164), 118)   # Modified: C-95 (옛 142, 96) / C-68 — 열자마자 목록이 보이게
		_tile(b, Vector2(180, 172), 128)   # Modified: C-120
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 16)
		(b.get_node("bar") as ProgressBar).visible = false
		slots.append([b, _pic(b, null, 34)])
		slots[-1][1].position = Vector2(6, 6)
		var plus := Label.new()   # Added: C-243 — 빈 칸의 "+" 가 이름 줄에 깨알만 하던 것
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
	# Removed: pc.add_child(acts)
	# (C-68: 역할 고르기 줄 오른쪽에 붙임)
	var go := _btn(acts, "소환", func(): _open_summon(Companions.SYS))   # Modified: C-56 — 동료 소환 탭으로
	go.add_theme_color_override("font_color", UiTheme.GOLD)
	# Removed: _btn(acts, "자동 편성", func(): Companions.auto_form(game); _refresh())
	var cafb := _btn(acts, "자동 편성", func(): Companions.auto_form(game); _refresh())   # Modified: C-165
	var cupb := _btn(acts, "모두 강화", func():
		# Removed: var lvs := func() -> Array: return Companions.party(game).map(func(x): return Companions.lv(game, x))   # Added: C-148
		var lvs := func() -> Array: return Companions.party(game).map(func(x): return Companions.MAT.keys().reduce(func(a, k): return a + Companions.up_lv(game, x, k), Companions.lv(game, x) + Companions.star(game, x)))   # Modified: C-327 — 레벨 말고 다른 강화만 되면 아무 표시가 없던 것
		var was: Array = lvs.call()
		var n := Companions.grow_all(game, 0.5)   # Modified: C-86 — 골드 5% 로는 모자라 "재료가 부족합니다"만 나오던 것
		# Removed: battle_view.flash("동료 강화 %d회" % n if n > 0 else "재료가 부족합니다")
		if n > 0:
			_sfx("enhance")
			_boost_diff(comp_ui["slots"].slice(0, was.size()).map(func(x): return x[0]), was, lvs.call())   # Modified: C-148 — 글 대신 편성한 동료 칸이 빛남
		else:
			battle_view.flash("재료가 부족합니다")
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
		if r >= 0:   # Added: C-68 — 그림만
			b.text = ""
			b.tooltip_text = Companions.ROLES[r]
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fb.append(b)
	acts.add_theme_constant_override("separation", 4)   # Added: C-68
	acts.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Added: C-120 — 글이 칸에 꽉 차던 것
	acts.size_flags_stretch_ratio = 8.0
	frow.add_child(acts)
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
		flow.resized.connect(_fit_flow.bind(flow, 5))   # Added: C-137 — 오른쪽이 비던 것
		for c in Companions.all:
			if c["rarity"] != r:
				continue
			var id: String = c["id"]
			var b := _btn(flow, "", func(): _comp_detail(id))
			# Removed: _tile(b, Vector2(124, 152), 84)
			_tile(b, Vector2(120, 152), 84)   # Modified: C-120 — 한 줄에 다섯
			# Removed: _pic(b, _role_icon(Companions.ROLES.find(c["role"]), 26), 26).position = Vector2(5, 74)
			_pic(b, _role_icon(Companions.ROLES.find(c["role"]), 26), 26).position = Vector2(5, 32)   # Modified: C-294 — 별을 오른쪽으로 밀던 역할 그림 → 왼쪽 위
			cells.append([b, id])
	comp_ui = {"auto": cafb, "go": go, "bg": bg, "head": hl, "syn": syn, "slots": slots, "rows": rows, "cells": cells, "up": cupb, "filter": fb, "at": frow.get_index() + 1}


# ── 인연 (Added: C-438) ──
var bond_ui := {}


func _build_bonds(v: VBoxContainer, tab: Button) -> void:
	Companions._ensure()
	var top := HBoxContainer.new()
	_card(v).add_child(top)
	var sum := Label.new()
	sum.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sum.add_theme_color_override("font_color", UiTheme.GOLD)
	sum.add_theme_font_size_override("font_size", 20)
	top.add_child(sum)
	var go := _btn(top, "모두 켜기", func():
		var ups := Companions.bond_all(game)
		_sfx("enhance")
		for i in ups:
			var c: Control = bond_ui["rows"][i]["card"]
			var up: Node = c   # 반쯤 가려진 칸에서는 빛이 아래 메뉴까지 덮으므로 다 보이는 칸만
			while up != null and not up is ScrollContainer:
				up = up.get_parent()
			if c.is_visible_in_tree() and up != null and up.get_global_rect().encloses(c.get_global_rect()):
				_boost(c, "+%.1f%%" % (Companions.bond_pct(i, Companions.bond_lv(game, i)) * 100.0))
		_refresh())
	go.custom_minimum_size.x = 170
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
	bond_ui = {"box": v, "tab": tab, "sum": sum, "go": go, "rows": rows}


func _refresh_bonds() -> void:
	var on := Badges.bond_ready(game)
	_dot_on(bond_ui["tab"], on)
	if not bond_ui["box"].is_visible_in_tree():
		return
	bond_ui["sum"].text = "전투력 +%.1f%%" % ((Companions.bond_mult(game) - 1.0) * 100.0)
	bond_ui["go"].disabled = not on
	_hl(bond_ui["go"], on)
	var order: Array = []
	for i in range(bond_ui["rows"].size()):
		var r: Dictionary = bond_ui["rows"][i]
		var can := Companions.bond_can(game, i)
		var cur := Companions.bond_lv(game, i)
		var n: int = r["faces"].filter(func(f): return Companions.owned(game, f[1])).size()
		order.append([0 if can > cur else 1 if cur > 0 else 2, -n if cur == 0 else 0, i, r["card"]])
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
			b.icon = _comp_face(game, f[1])
			_tile_look(b, Companions.color(f[1]), own)
			_tile_state(b, "", false, -1.0)
			_stars(b, Companions.star(game, f[1]) if own else 0, Rect2(0, 76, 92, 24))
			# Removed: b.add_theme_color_override("icon_normal_color", Color.WHITE if own else Color(0.5, 0.5, 0.6))
			# Removed: b.modulate = Color.WHITE if own else Color(0.6, 0.6, 0.65)
			b.add_theme_color_override("icon_normal_color", Color.WHITE if own else Color(0.68, 0.68, 0.78))   # Modified: C-593
			b.modulate = Color.WHITE if own else Color(0.7, 0.7, 0.76)   # Modified: C-593
	order.sort()
	for k in range(order.size()):
		if order[k][3].get_index() != k + 1:
			order[k][3].get_parent().move_child(order[k][3], k + 1)


func _refresh_comp() -> void:
	_refresh_bonds()   # Added: C-438
	var pt := Companions.party(game)
	# Removed: comp_ui["head"].text = "동료 %d/%d   보유 효과 +%.1f%%" % [Companions.discovered(game), Companions.all.size(), (Companions.own_mult(game) - 1.0) * 100.0]
	comp_ui["head"].text = "동료 %d/%d" % [Companions.discovered(game), Companions.all.size()]
	if Companions.own_mult(game) > 1.0:   # Modified: C-101 — 아무도 없을 때 +0.0% 는 숨김
		comp_ui["head"].text += "   보유 효과 +%.1f%%" % ((Companions.own_mult(game) - 1.0) * 100.0)
	comp_ui["syn"].visible = not pt.is_empty()   # Added: C-101
	comp_ui["syn"].text = "역할 3종 +%d%%" % int(Companions.SYNERGY_PCT * 100.0)
	comp_ui["syn"].add_theme_color_override("font_color", Color("6fe06f") if Companions.synergy(game) else UiTheme.TEXT_DIM)
	# Removed: comp_ui["up"].modulate = Color(1.0, 0.85, 0.3) if Badges.comp_up(game) else Color.WHITE
	# Removed: _hl(comp_ui["up"], Badges.comp_up(game))
	var asig := hash([game.comp, Companions.party(game), game.holdings[Companions.SYS]])   # Added: C-362 — 이미 가장 좋은 편성인데도 [자동 편성]이 켜져 눌러도 그대로이던 것
	# Removed: if comp_ui.get("asig", 0) != asig:   # 조합 220가지를 비교하므로 동료가 바뀔 때만
	if comp_ui.get("seen", 0) != asig:   # Added: C-556 — 꾹 눌러 강화할 때마다 조합을 모두 비교해(27ms) 버벅이던 것 → 편성이 그대로면 0.3초 동안 안 바뀐 뒤에 한 번만
		comp_ui["seen"] = asig
		comp_ui["seen_ms"] = Time.get_ticks_msec()
	if comp_ui.get("asig", 0) != asig and (comp_ui.get("bpt", null) != pt or Time.get_ticks_msec() - int(comp_ui["seen_ms"]) >= 300):   # Modified: C-556
		comp_ui["asig"] = asig
		comp_ui["bpt"] = pt.duplicate()
		comp_ui["better"] = Companions.auto_better(game)
	comp_ui["auto"].text = "자동 편성" if comp_ui["better"] else "최적 편성"
	comp_ui["auto"].disabled = not comp_ui["better"]
	_hl(comp_ui["auto"], comp_ui["better"])
	_hl(comp_ui["up"], Badges.comp_up(game) and not comp_ui["better"])   # Modified: C-362 — 금색은 하나만: 편성 먼저
	comp_ui["up"].visible = Companions.discovered(game) > 0   # Added: C-165 — 동료가 없을 때는 [소환] 하나만
	comp_ui["auto"].visible = comp_ui["up"].visible
	_hl(comp_ui["go"], not comp_ui["up"].visible)
	for i in range(comp_ui["filter"].size()):
		# Removed: comp_ui["filter"][i].modulate = Color.WHITE if comp_filter == i - 1 else Color(0.62, 0.62, 0.7)
		_set_tab_on(comp_ui["filter"][i], comp_filter == i - 1)   # Modified: C-39
	comp_ui["bg"].texture = UiTheme.backdrop(game.pool_world())   # Added: C-120
	# Removed: var sh := 300 if page_big else 172
	# Removed: var ih := 244 if page_big else 128
	var sh := 300 if page_big else 112   # Modified: C-413 — 반쪽 화면에서 무대가 자리를 다 차지해 동료 카드가 머리만 보이던 것 → 얼굴 칸으로 낮춤
	var ih := 244 if page_big else 72
	comp_ui["head"].get_parent().visible = page_big   # Added: C-413 — 모은 수와 보유 효과는 크게 볼 때만
	for i in range(Companions.SLOTS):
		var b: Button = comp_ui["slots"][i][0]
		var rp: TextureRect = comp_ui["slots"][i][1]
		var id: String = pt[i] if i < pt.size() else ""
		var sig := "%s|%d|%d|%s|%s" % [id, Companions.star(game, id), Companions.lv(game, id), Companions.passive(game, id) if id != "" else 0.0, Companions.wearing(game, id)] + str(page_big)   # Modified: C-120
		if b.get_meta("sig", "") == sig:
			continue
		b.set_meta("sig", sig)
		rp.visible = id != ""
		comp_ui["slots"][i][2].visible = id == ""   # Added: C-243
		(b.get_node("tag") as Label).visible = false
		(b.get_node("up") as Label).visible = false
		_tile_look(b, Companions.color(id) if id != "" else Color.WHITE, id != "")
		b.custom_minimum_size.y = sh   # Added: C-120
		b.add_theme_constant_override("icon_max_width", ih)
		for st in ["normal", "hover", "pressed"]:
			var ss := StyleBoxFlat.new()
			ss.bg_color = Color(Companions.color(id) if id != "" else Color.WHITE, 0.08 if st == "normal" else 0.2)
			ss.border_color = Companions.color(id) if id != "" else Color("5a6490")
			ss.border_width_bottom = 4
			ss.content_margin_top = 6
			ss.content_margin_bottom = 8
			b.add_theme_stylebox_override(st, ss)
		b.add_theme_color_override("icon_normal_color", Color.WHITE)
		# Removed: _stars(b, Companions.star(game, id) if id != "" else 0, Rect2(0, 86, 200, 24))   # Added: C-36
		# Removed: _stars(b, Companions.star(game, id) if id != "" else 0, Rect2(0, 106, 200, 24))   # Modified: C-95 — 그림을 키운 만큼 아래로
		_stars(b, Companions.star(game, id) if id != "" else 0, Rect2())
		var sl: Label = b.get_node("stars")   # Modified: C-120 — 이름 바로 위 가운데
		sl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		sl.offset_top = -58
		sl.offset_bottom = -34
		if id == "":
			# Removed: b.icon = null
			# Removed: b.text = "빈 칸"
			# Removed: _ghost(b, Companions.illust(game, ["c05", "c01", "c03"][i]), 118)   # Modified: C-101 — 방패·칼·지팡이 실루엣
			_ghost(b, Companions.illust(game, ["c05", "c01", "c03"][i]), ih)   # Modified: C-120
			# Removed: b.text = "+"
			b.text = " "   # Modified: C-243 — "+" 는 가운데 큰 글자로 (줄 높이는 그대로)
			# Removed: b.add_theme_font_size_override("font_size", 30)
			b.add_theme_font_size_override("font_size", 16)   # Modified: C-120 — 옆 칸 이름 줄과 높이가 어긋나던 것
			b.remove_theme_color_override("font_color")
			continue
		# Removed: b.icon = UiTheme.icon(Companions.illust(game, id), 94)
		# Removed: b.icon = UiTheme.icon(Companions.illust(game, id), 118)   # Modified: C-95 — 편성 칸 그림 크게
		# Removed: b.icon = UiTheme.icon(Companions.illust(game, id), ih)   # Modified: C-120
		b.icon = UiTheme.icon(Companions.illust(game, id), ih) if page_big else _comp_face(game, id)   # Modified: C-413
		rp.texture = _role_icon(Companions.ROLES.find(Companions.role_name(id)), 34)
		# Removed: b.text = "%s\n%s  Lv%d" % [_comp_short(id), Codex.star_text(Companions.star(game, id)), Companions.lv(game, id)]
		# Removed: b.text = "%s  Lv%d" % [_comp_short(id), Companions.lv(game, id)]   # Modified: C-44 — 한 줄로 (카드 아래가 비던 것)
		b.text = _comp_short(id) + ("  Lv%d" % Companions.lv(game, id) if Companions.lv(game, id) > 0 else "")   # Modified: C-101 — Lv0 숨김 / C-44
		b.add_theme_font_size_override("font_size", 16)
		# Removed: b.text = "%s\nLv%d" % [_comp_short(id), Companions.lv(game, id)]   # Modified: C-36 — 별은 그림 위 색 별로
		# Removed: b.add_theme_color_override("font_color", Companions.color(id).lightened(0.35))
		b.add_theme_color_override("font_color", Color.WHITE)   # Modified: C-44 — 등급 색 바탕에 등급 색 글자라 이름이 안 읽히던 것 (등급은 테두리로)
		# Removed: b.tooltip_text = Companions.describe(game, id)   # C-263 — 누르면 상세 창이 뜨는데 풍선 글이 옆 칸을 덮던 것
	var order: Array = []   # 가진 등급이 위로
	for row in comp_ui["rows"]:
		var n := 0
		var tot := 0
		for c in Companions.all:
			if c["rarity"] == row[1]:
				tot += 1
				n += 1 if Companions.owned(game, c["id"]) else 0
		# Removed: row[0].text = "%s  %d/%d%s" % [Codex.rarities[row[1]]["name"], n, tot, "" if Codex.rarity_open(game, row[1]) else "  잠김"]
		row[0].text = "%s  %d/%d  %s" % [Codex.rarities[row[1]]["name"], n, tot, Codex.rarity_lock(game, row[1])]   # Modified: C-233 — "잠김" → 여는 월드
		# Removed: order.append([0 if n > 0 else 1, row[2]])
		order.append([0 if n > 0 else 1 if Codex.rarity_open(game, row[1]) else 2, row[2]])   # Modified: C-51
	var at: int = comp_ui["at"]
	# Removed: for want in [0, 1]:
	var far: Array = order.filter(func(o): return o[0] == 2)   # Added: C-242 — 잠긴 등급은 먼저 열리는 것부터
	far.reverse()
	order = order.filter(func(o): return o[0] < 2) + far
	for want in [0, 1, 2]:   # Modified: C-51
		for o in order:
			if o[0] == want:
				if o[1].get_index() != at:
					o[1].get_parent().move_child(o[1], at)
				at += 1
	var osig := str([pt, Companions.all.map(func(c): return [Companions.lv(game, c["id"]), Companions.star(game, c["id"])])])   # Added: C-56 — 같은 등급 안에서 편성·레벨·별 순
	if comp_ui.get("osig", "") != osig:
		comp_ui["osig"] = osig
		var okey := func(id: String) -> Array: return [Companions.info(id)["rarity"], int(pt.has(id)), Companions.lv(game, id), Companions.star(game, id), int(Companions.owned(game, id)), -Companions.all.find(Companions.info(id))]
		comp_ui["cells"].sort_custom(func(x, y): return okey.call(x[1]) > okey.call(y[1]))
		for cell in comp_ui["cells"]:
			cell[0].get_parent().move_child(cell[0], -1)
	for cell in comp_ui["cells"]:
		var b: Button = cell[0]
		var id: String = cell[1]
		b.visible = comp_filter < 0 or Companions.role_name(id) == Companions.ROLES[comp_filter]
		var own := Companions.owned(game, id)
		var sig := "%s|%d|%d|%d|%s|%s" % [own, Companions.star(game, id), Companions.lv(game, id), Companions.shards(game, id), pt.has(id), Companions.wearing(game, id)]
		if b.get_meta("sig", "") == sig:
			continue
		b.set_meta("sig", sig)
		b.icon = _comp_face(game, id)
		# Removed: b.tooltip_text = Companions.describe(game, id)   # C-263 — 누르면 상세 창이 뜨는데 풍선 글이 옆 칸을 덮던 것
		_tile_look(b, Companions.color(id), own)
		if own:
			# Removed: b.text = "%s\n%s Lv%d" % [_comp_short(id), Codex.star_text(Companions.star(game, id)), Companions.lv(game, id)]
			# Removed: b.text = "%s\nLv%d" % [_comp_short(id), Companions.lv(game, id)]   # Modified: C-36
			b.text = _comp_short(id) + ("\nLv%d" % Companions.lv(game, id) if Companions.lv(game, id) > 0 else "")   # Modified: C-95 — 안 키운 동료마다 붙던 Lv0 을 뺌
			# Removed: _stars(b, Companions.star(game, id), Rect2(28, 74, 90, 24))
			# Removed: _stars(b, Companions.star(game, id), Rect2(20, 79, 98, 24))   # Modified: C-272 — 얼굴을 덜 가리게 아래로
			_stars(b, Companions.star(game, id), Rect2(0, 79, 120, 24))   # Modified: C-294 — 별을 칸 가운데로
			_tile_state(b, "편성" if pt.has(id) else "", Companions.shards(game, id) >= Companions.star_need(game, id), float(Companions.shards(game, id)) / maxf(float(Companions.star_need(game, id)), 1.0))
			# Removed: b.add_theme_color_override("font_color", Companions.color(id).lightened(0.3))
			b.add_theme_color_override("font_color", Color.WHITE)   # Modified: C-44 — 등급 색 바탕에 등급 색 글자라 이름이 안 읽히던 것 (등급은 테두리로)
			b.add_theme_color_override("icon_normal_color", Color.WHITE)
			b.modulate = Color.WHITE
		else:
			# Removed: b.text = "%s\n미보유" % _comp_short(id)
			b.text = _comp_short(id)   # Modified: C-101 — 어두운 그림이면 충분
			# Removed: _stars(b, 0, Rect2(28, 74, 90, 24))   # Added: C-228 — 새 게임·불러오기 뒤에 이전 게임의 별이 남던 것
			# Removed: _stars(b, 0, Rect2(20, 79, 98, 24))   # Modified: C-272 / Added: C-228 — 새 게임·불러오기 뒤에 이전 게임의 별이 남던 것
			_stars(b, 0, Rect2(0, 79, 120, 24))   # Modified: C-294 — 별을 칸 가운데로
			_tile_state(b, "", false, -1.0)
			b.remove_theme_color_override("font_color")
			# Removed: b.add_theme_color_override("icon_normal_color", Color(0.5, 0.5, 0.6))
			# Removed: b.modulate = Color(0.6, 0.6, 0.65)
			b.add_theme_color_override("icon_normal_color", Color(0.68, 0.68, 0.78))   # Modified: C-593
			b.modulate = Color(0.7, 0.7, 0.76)   # Modified: C-593


func _mat_text(id: String, key: String) -> String:   # "비전서 255/45" (가진 것/드는 것)
	var m: int = Companions.MAT[key]
	return "%s %s/%s" % [Enhance.MAT_NAMES[m], NumFmt.korean(floorf(game.mats[m])), NumFmt.korean(Companions.up_cost(game, id, key))]   # Modified: C-497 — "18.0/5" 처럼 재료가 소수로 나오던 것


func _comp_detail(first: String) -> void:
	var cur := [first]   # 좌우 화살표로 넘겨 봄
	var dlg := AcceptDialog.new()
	dlg.ok_button_text = "닫기"
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)
	# Removed: var top := HBoxContainer.new()
	# Removed: top.add_theme_constant_override("separation", 12)
	# Removed: vb.add_child(top)
	# Removed: var frame := PanelContainer.new()   # 등급 색 바탕 + 전신 그림
	# Removed: top.add_child(frame)
	# Removed: var ill := TextureRect.new()
	# Removed: ill.custom_minimum_size = Vector2(250, 300)
	# Removed: ill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Removed: ill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Removed: ill.texture_filter = UiTheme.FILTER
	# Removed: frame.add_child(ill)
	# Removed: var info := VBoxContainer.new()
	# Removed: info.custom_minimum_size.x = 370
	# Removed: info.add_theme_constant_override("separation", 4)
	# Removed: top.add_child(info)
	_pop_scene(vb, Vector2(636, 384), func(ci, sz): _comp_draw(ci, sz, cur[0]))   # Modified: C-148 — 창 위쪽 전체가 무대
	var top: Control = vb.get_child(0)
	top.mouse_filter = Control.MOUSE_FILTER_PASS   # 안의 화살표가 눌리게
	var info := VBoxContainer.new()
	info.position = Vector2(306, 12)
	info.size = Vector2(318, 360)
	info.add_theme_constant_override("separation", 4)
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
	var l_name: Label = line.call(26)
	var rr := HBoxContainer.new()
	info.add_child(rr)
	var r_ic := _pic(rr, null, 30)
	var l_role := Label.new()
	rr.add_child(l_role)
	var l_star: Label = line.call(20)
	var l_p1: Label = line.call(18)
	var l_p2: Label = line.call(18)
	# Removed: var l_sk: Label = line.call(18)
	var l_sn: Label = line.call(20)   # Added: C-36 — 스킬 이름은 역할 색으로 (능력치 줄과 섞여 보이던 것)
	var l_sk: Label = line.call(18)
	var nav := HBoxContainer.new()
	nav.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	info.add_child(nav)
	var grid := GridContainer.new()   # 강화 여섯 가지 2열
	grid.columns = 2
	vb.add_child(grid)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)
	var go := _btn(vb, "소환", func():   # 못 얻은 동료
		dlg.hide()
		# Removed: _open_page("소환"))
		_open_summon(Companions.SYS))   # Modified: C-56
	# Removed: go.add_theme_color_override("font_color", UiTheme.GOLD)
	_hl(go, true)   # Modified: C-56
	go.custom_minimum_size.y = 60
	var acts := {}
	for g in GROW:
		var key: String = g[0]
		var b := _btn(grid, "", func():
			var ok := false
			match key:
				"lv": ok = Companions.lv_up(game, cur[0])
				"star": ok = Companions.star_up(game, cur[0])
				_: ok = Companions.up(game, cur[0], key)
			if ok:
				_sfx("enhance")
				_boost(acts[key], "+1")   # Added: C-148
				top.set_meta("t0", Time.get_ticks_msec())
			dlg.get_meta("upd").call()
			_refresh())
		_tile(b, Vector2(312, 84), 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 17)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		if g[2] != "":
			b.icon = UiTheme.icon("res://assets/art/%s.png" % g[2], 48)
		b.add_theme_color_override("icon_normal_color", Color.WHITE)
		b.add_theme_color_override("icon_disabled_color", Color(0.75, 0.75, 0.8))
		b.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)   # Added: C-28
		_tile_state(b, "", false, -1.0)
		var gl: Label = enh_btns[0][0].get_node("gain").duplicate()   # Added: C-68 — 올리면 얼마나 세지는지 (강화 탭과 같은 표시)
		gl.name = "gain"
		gl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		gl.offset_bottom = -18.0
		b.add_child(gl)
		_hold_repeat(b)   # 꾹 누르면 연속 강화
		acts[key] = b
	acts["form"] = _btn(foot, "", func():
		# Removed: if not Companions.toggle(game, cur[0]) and Companions.owned(game, cur[0]):   # 꽉 찼으면 맨 뒤 동료와 교체
		# Removed: Companions.inherit(game, Companions.party(game)[-1], cur[0])   # 키운 만큼 이어받음
		# Removed: game.comp_party = Companions.party(game).slice(0, Companions.SLOTS - 1)
		# Removed: Companions.toggle(game, cur[0])
		if not Companions.toggle(game, cur[0]) and Companions.owned(game, cur[0]):   # Modified: C-56 — 꽉 찼으면 누구와 바꿀지 고름 (맨 뒤 동료가 말없이 빠지던 것)
			_comp_swap(cur[0], dlg.get_meta("upd"))
			return
		dlg.get_meta("upd").call()
		_refresh())
	acts["cos"] = _btn(foot, "", func():
		if Companions.has_costume(game, cur[0]):
			Companions.toggle_wear(game, cur[0])
		# Removed: elif Companions.buy_costume(game, cur[0]):
			# Removed: _sfx("enhance")
		else:   # Modified: C-243 — 보여 주지도 묻지도 않고 다이아가 빠지던 것
			_ask_costume(cur[0], dlg.get_meta("upd"))
			return
		dlg.get_meta("upd").call()
		_refresh())
	for b in foot.get_children():
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for d in [-1, 1]:
		var b := _btn(nav, "◀" if d < 0 else "▶", func():
			var own: bool = Companions.owned(game, cur[0])
			# Removed: var ids: Array = Companions.all.filter(func(c): return Companions.owned(game, c["id"]) == own).map(func(c): return c["id"])
			var ids: Array = comp_ui["cells"].map(func(x): return x[1]).filter(func(x): return Companions.owned(game, x) == own)   # Modified: C-56 — 목록에 보이는 순서대로
			cur[0] = ids[posmod(ids.find(cur[0]) + d, ids.size())]
			dlg.get_meta("upd").call())
		b.custom_minimum_size.x = 80
	var upd := func():
		var id: String = cur[0]
		var c := Companions.info(id)
		var col := Companions.color(id)
		var own := Companions.owned(game, id)
		# Removed: dlg.title = c["name"]
		dlg.title = "동료 정보"   # Modified: C-56 — 바로 아래 이름과 겹쳐서
		grid.visible = own
		foot.visible = own
		go.visible = not own
		var lk := Codex.rarity_lock(game, int(c["rarity"]))   # Added: C-233 — 아직 안 나오는 등급에 [소환] 을 권하던 것
		go.text = "소환" if lk == "" else lk
		go.disabled = lk != ""
		_hl(go, lk == "")
		# Removed: ill.texture = load(Companions.illust(game, id))
		# Removed: ill.modulate = Color.WHITE if own else Color(0.6, 0.6, 0.7)
		# Removed: frame.add_theme_stylebox_override("panel", UiTheme.box(col.darkened(0.62), col, 14, 3))
		l_name.text = c["name"]
		l_name.add_theme_color_override("font_color", col.lightened(0.4))
		r_ic.texture = _role_icon(Companions.ROLES.find(c["role"]), 30)
		l_role.text = "%s  %s" % [Companions.rarity_name(id), c["role"]]
		# Removed: l_star.text = "%s  Lv%d" % [Codex.star_text(Companions.star(game, id)), Companions.lv(game, id)] if own else "미보유"
		# Removed: l_star.text = "%s  Lv%d" % [_star_str(Companions.star(game, id)), Companions.lv(game, id)] if own else "미보유"   # Modified: C-36
		l_star.text = ("%s  Lv%d" % [_star_str(Companions.star(game, id)), Companions.lv(game, id)]).strip_edges() if own else "미보유"   # Modified: C-338 — 별이 없으면 Lv 만 오른쪽으로 밀리던 것 / C-36
		# Removed: l_star.add_theme_color_override("font_color", UiTheme.GOLD if own else UiTheme.TEXT_DIM)
		l_star.add_theme_color_override("font_color", Codex.STAR_COLS[Codex.star_parts(Companions.star(game, id))[0]] if own else UiTheme.TEXT_DIM)
		l_p1.text = Companions.passive_text(game, id)
		var op := Companions.second_open(game, id)
		# Removed: l_p2.text = Companions.passive_text(game, id, true) if op else "★%d  %s" % [Companions.SECOND_STAR, Companions.PASSIVE_NAMES[c["passive2_type"]]]
		l_p2.text = Companions.passive_text(game, id, true) if op else "%s  ★%d 개방" % [Companions.PASSIVE_NAMES[c["passive2_type"]], Companions.SECOND_STAR]   # Modified: C-56   # Modified: C-573 — "열림" → 다른 화면과 같은 "개방"
		l_p2.add_theme_color_override("font_color", UiTheme.TEXT if op else UiTheme.TEXT_DIM)
		# Removed: l_sk.text = "%s\n%s\n쿨타임 %.0f초" % [c["skill"], Companions.skill_text(game, id), Companions.skill_cd(game, id)]
		l_sn.text = c["skill"]   # Modified: C-36
		l_sn.add_theme_color_override("font_color", BattleView.ROLE_COLORS[c["role"]].lightened(0.25))
		# Removed: l_sk.text = "%s\n쿨타임 %.0f초" % [Companions.skill_text(game, id), Companions.skill_cd(game, id)]
		# Removed: l_sk.text = "%s\n%.0f초마다" % [Companions.skill_text(game, id), Companions.skill_cd(game, id)]   # Modified: C-181 — 힐러는 "쿨타임"이 두 줄에 다른 뜻으로 나오던 것
		var scd := Companions.skill_cd(game, id)   # Modified: C-493 — "16초" 와 "16초마다" 가 따로 적혀 뜻이 안 읽히던 것
		var sdu := Companions.skill_dur(id)
		l_sk.text = "%s\n%s" % [Companions.skill_text(game, id, false), "항상 유지" if roundf(scd) <= sdu else "%.0f초마다 %.0f초 동안" % [scd, sdu]]
		if not own:
			return
		for g in GROW:
			var key: String = g[0]
			var b: Button = acts[key]
			var can := false
			match key:
				"lv":
					can = game.gold >= Companions.lv_cost(game, id)
					# Removed: b.text = "레벨 %d\n골드 %s" % [Companions.lv(game, id), NumFmt.korean(Companions.lv_cost(game, id))]
					b.text = "레벨 %d\n%s" % [Companions.lv(game, id), NumFmt.korean(Companions.lv_cost(game, id))]   # Modified: C-305 — 왼쪽에 금화 그림이 있음 (강화 탭과 같게)
				"star":
					var have := Companions.shards(game, id)
					var need := Companions.star_need(game, id)
					can = have >= need
					# Removed: b.text = "별 %s\n조각 %s/%s" % [Codex.star_text(Companions.star(game, id)), NumFmt.korean(float(have)), NumFmt.korean(float(need))]
					b.text = "별 강화\n조각 %s/%s" % [NumFmt.korean(float(have)), NumFmt.korean(float(need))]   # Modified: C-36   # Modified: C-612 — 다른 화면과 같은 말
					_tile_state(b, "", false, float(have) / maxf(float(need), 1.0))
				"skill", "pas":
					can = Companions.can_up(game, id, key)
					# Removed: b.text = "%s 강화 %d\n%s" % [g[1], Companions.up_lv(game, id, key), _mat_text(id, key)]
					b.text = "%s 강화 %d\n%s" % [g[1], Companions.up_lv(game, id, key), _mat_text(id, key).get_slice(" ", 1)]   # Modified: C-305 — 왼쪽에 재료 그림이 있음
				_:
					b.visible = Companions.has_gear(id)   # SSR 부터
					if not b.visible:
						continue
					var slot := 0 if key == "w" else 1
					var tier := Companions.gear_tier(game, id, slot)
					var nx := Companions.gear_next(game, id, slot)
					can = Companions.can_up(game, id, key)
					b.icon = UiTheme.icon(Companions.gear_icon(id, slot), 48)
					var nm: String = c["weapon" if slot == 0 else "acc"]
					if tier == 0:
						b.text = "%s\n미보유" % nm
					elif Companions.up_lv(game, id, key) >= Companions.up_cap(game, id, key):
						b.text = "%s %d등급 +%d\n조각 %d/%d" % [nm, tier, Companions.up_lv(game, id, key), nx[0], nx[1]]
					else:
						b.text = "%s %d등급 +%d\n%s" % [nm, tier, Companions.up_lv(game, id, key), _mat_text(id, key)]
					_tile_state(b, "", false, float(nx[0]) / float(nx[1]))
					# Removed: _tile_look(b, col, tier > 0)   — C-316: 강화할 수 있어도 어두운 붉은색이라 못 누르는 칸처럼 보이던 것 → 위 네 칸과 같은 파란 버튼
			b.disabled = not can
			var capped: bool = key in ["w", "a"] and Companions.up_lv(game, id, key) >= Companions.up_cap(game, id, key)   # Added: C-68
			(b.get_node("gain") as Label).text = "" if capped else "+%s%%" % _short_pct(Companions.gain(game, id, key) * 100.0)   # Modified: C-559
		# Removed: acts["cos"].text = ("평상복" if Companions.wearing(game, id) else c["costume"]) if Companions.has_costume(game, id) else "%s  다이아 %s" % [c["costume"], NumFmt.korean(Companions.costume_cost(id))]
		acts["cos"].text = ("평상복" if Companions.wearing(game, id) else c["costume"]) if Companions.has_costume(game, id) else "%s  %s" % [c["costume"], NumFmt.korean(Companions.costume_cost(id))]   # Modified: C-217
		acts["cos"].icon = null if Companions.has_costume(game, id) else UiTheme.icon("res://assets/icons/cur_gem.png", 26)
		_mid_icon(acts["cos"])   # Added: C-370
		# Removed: acts["cos"].disabled = not Companions.has_costume(game, id) and game.gems < Companions.costume_cost(id)   # C-253 — 다이아가 모자라도 옷은 볼 수 있게 (구매만 막음)
		var pt := Companions.party(game)
		acts["form"].text = "편성 해제" if pt.has(id) else ("편성" if pt.size() < Companions.SLOTS else "교체")
	dlg.set_meta("upd", upd)
	upd.call()
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	# Removed: add_child(dlg)
	_top_win().add_child(dlg)   # Modified: C-49
	dlg.popup_centered()


func _comp_draw(ci: CanvasItem, sz: Vector2, id: String) -> void:   # Added: C-148
	_show_draw(ci, sz, load(Companions.illust(game, id)), Companions.color(id), Companions.owned(game, id), 152.0, 306.0)


func _item_draw(ci: CanvasItem, sz: Vector2, id: String, x: float, tx: float) -> void:   # Added: C-149 — 장비·스킬·펫·유물
	_show_draw(ci, sz, UiTheme.icon(Codex.icon(id), 220), Codex.color(id), Codex.copies(game, id) > 0, x, tx, true)


# Modified: C-149 — 동료 창의 무대를 함께 씀. 월드 배경, 등급 색 빛살, 숨 쉬는 그림. ci 의 메타 "t0" 부터 0.7초는 강화 빛기둥 ("txt" 가 있으면 떠오름)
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
		# Removed: for i in range(12):   # 도는 빛살
		# Removed: 	var a := t * 0.2 + i * TAU / 12.0
		# Removed: 	ci.draw_polygon(PackedVector2Array([at, at + Vector2.from_angle(a) * 330.0, at + Vector2.from_angle(a + 0.26) * 330.0]), PackedColorArray([Color(col, 0.55), Color(col, 0.0), Color(col, 0.0)]))
		UiTheme.rays(ci, at, 330.0, Color(col, 0.55), t)   # Modified: C-583
	var dark := Color(0.04, 0.05, 0.14, 0.86)   # 글 뒤는 어둡게
	if tx > 0.0:
		ci.draw_polygon(PackedVector2Array([Vector2(tx - 76, 0), Vector2(tx + 24, 0), Vector2(tx + 24, sz.y), Vector2(tx - 76, sz.y)]), PackedColorArray([Color(dark, 0.0), dark, dark, Color(dark, 0.0)]))
		ci.draw_rect(Rect2(tx + 24, 0, sz.x - tx - 24.0, sz.y), dark)
	var foot := Vector2(at.x, sz.y - 26.0)
	# Removed: ci.draw_set_transform(foot, 0.0, Vector2(1.0, 0.22))
	# Removed: ci.draw_circle(Vector2.ZERO, rr, Color(col, 0.28))
	# Removed: ci.draw_arc(Vector2.ZERO, rr, 0.0, TAU, 48, Color(col.lightened(0.3), 0.9), 5.0)
	# Removed: ci.draw_set_transform(Vector2.ZERO)
	_disc(ci, foot, Vector2(rr, rr * 0.22), Color(col, 0.28), Color(col.lightened(0.3), 0.9))   # Modified: C-285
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


func _ask_costume(id: String, done: Callable) -> void:   # Added: C-243 — 입은 모습과 오르는 수치를 보고 구매
	var c := Companions.info(id)
	var dlg := ConfirmationDialog.new()
	dlg.title = c["costume"]
	# Removed: dlg.ok_button_text = "구매  다이아 %s" % NumFmt.korean(Companions.costume_cost(id))
	dlg.ok_button_text = "구매  %s" % NumFmt.korean(Companions.costume_cost(id))   # Modified: C-305 — 다른 버튼처럼 다이아는 그림으로
	dlg.get_ok_button().icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26)   # Added: C-305
	_mid_icon(dlg.get_ok_button())   # Added: C-370
	dlg.cancel_button_text = "취소"
	var vb := VBoxContainer.new()
	dlg.add_child(vb)
	var tex: Texture2D = load("res://assets/art/comp_%s_cos.png" % id)
	_pop_scene(vb, Vector2(420, 384), func(ci, sz): _show_draw(ci, sz, tex, Companions.color(id), true, sz.x / 2.0, 0.0))
	var l := Label.new()
	# Removed: l.text = "%s  ▶  +%.1f%%" % [Companions.passive_text(game, id), Companions.passive(game, id) * Companions.COSTUME_MULT * 100.0]
	l.text = "%s  ▶  %s" % [Companions.passive_text(game, id), Companions.passive_num(c["passive_type"], Companions.passive(game, id) * Companions.COSTUME_MULT)]   # Modified: C-253
	dlg.get_ok_button().disabled = game.gems < Companions.costume_cost(id)   # Added: C-253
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


func _comp_swap(id: String, done: Callable) -> void:   # Added: C-56 — 교체할 동료 고르기
	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "교체할 동료"
	dlg.title = "%s 편성" % _comp_short(id)   # Modified: C-393 — 누구를 넣는지 창에 없던 것
	# Removed: dlg.ok_button_text = "취소"
	dlg.ok_button_text = "닫기"   # Modified: C-283 — [취소] 를 금색으로 권하던 것 → 오른쪽 위 X 하나로
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	dlg.add_child(row)
	var pt := Companions.party(game)
	for i in range(pt.size()):
		var old: String = pt[i]
		var gain := Companions.swap_gain(game, i, id)
		# Removed: var b := _btn(row, "%s  Lv%d" % [_comp_short(old), Companions.lv(game, old)], func():
		var gtx := "%+.1f%%" % (gain * 100.0)
		var b := _btn(row, "%s  Lv%d\n%s" % [_comp_short(old), Companions.lv(game, old), "변화 없음" if gtx in ["+0.0%", "-0.0%"] else gtx], func():   # Modified: C-581 — "-0.0%"   # Modified: C-327 — 바꾸면 얼마나 달라지는지
			Companions.inherit(game, old, id)   # 키운 만큼 이어받음
			var np := Companions.party(game)
			np[i] = id
			game.comp_party = np
			game._cp = -1.0   # 전투력 다시 계산
			_sfx("click")
			dlg.hide()
			done.call()
			_refresh())
		# Removed: _tile(b, Vector2(190, 166), 118)
		_tile(b, Vector2(190, 190), 118)   # Modified: C-327
		b.icon = UiTheme.icon(Companions.illust(game, old), 116)
		(b.get_node("bar") as ProgressBar).visible = false
		_tile_look(b, Companions.color(old), true)
		_tile_state(b, "", false, -1.0)
		_pic(b, _role_icon(Companions.ROLES.find(Companions.role_name(old)), 32), 32).position = Vector2(6, 30)   # Added: C-243 — 바꾸면 역할 3종 효과가 남는지
		var np2 := pt.duplicate()
		np2[i] = id
		_tile_state(b, "역할 3종" if Companions._roles(np2) >= Companions.SLOTS else "", false, -1.0)
		_stars(b, Companions.star(game, old), Rect2(0, 108, 190, 24))
		b.add_theme_font_size_override("font_size", 16)
		# Removed: b.add_theme_color_override("font_color", Color.WHITE)
		b.add_theme_color_override("font_color", Color("8dff9a") if gain > 0.0005 else Color("ff9a8a") if gain < -0.0005 else Color.WHITE)   # Modified: C-327 — 스킬 교체 창과 같은 색
		b.add_theme_color_override("icon_normal_color", Color.WHITE)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()





var codex_ui := {}   # 시스템 → {"head": Label, "own": CheckButton, "rows": [[등급 Label, 등급 번호]], "cells": [[버튼, id]]}


func _eq_id(si: int, k: int) -> String:   # Added: C-60 — k번째 칸에 장착된 도감 아이템 (가진 것 중 등급·별이 가장 높은 것)
	if si == 1:
		return game.active_skill(k)
	# Removed: for it in Codex.list(0): 등급·별이 가장 높은 것 고르기 (codex.gd worn 으로 옮김)
	return Codex.worn(game, k)   # Modified: C-457


func _eq_ids(si: int) -> Array:   # Added: C-60 — 장착 중인 것 모두 (유물·펫은 칸이 없음)
	if si == 3:   # Added: C-244 — 펫 목록에만 "장착" 딱지가 없던 것
		return [Codex.pet(game)]
	return range(EQ_SLOTS.size() if si == 0 else PlayerGame.SKILLS.size() if si == 1 else 0).map(func(k): return _eq_id(si, k))


func _ghost(b: Button, path: String, h: int) -> void:   # Added: C-101 — 빈 칸의 어두운 실루엣
	b.icon = UiTheme.icon(path, h)
	b.add_theme_color_override("icon_normal_color", Color(0.1, 0.12, 0.24, 0.85))
	for st in ["hover", "pressed"]:
		b.add_theme_color_override("icon_%s_color" % st, Color(0.16, 0.19, 0.36, 0.9))


func _base_skill_tile(b: Button, k: int) -> void:   # Added: C-234 — 처음부터 쓰는 기본 스킬 칸이 잠긴 것처럼 어둡던 것
	var ic := UiTheme.icon("res://assets/icons/skill_%d.png" % k, 74)
	if b.icon == ic:
		return
	b.icon = ic
	_tile_look(b, Color("5f74c8"), true)
	b.add_theme_color_override("font_color", Color.WHITE)


func _eq_tile(b: Button, id: String, t: String) -> void:   # Added: C-60
	var sig := "%s|%s|%d" % [id, t, Codex.lv(game, id) if id != "" else 0]
	if b.get_meta("sig", "") == sig:
		return
	b.set_meta("sig", sig)
	b.text = t
	# Removed: b.icon = UiTheme.icon(Codex.icon(id), 56) if id != "" else null
	b.icon = UiTheme.icon(Codex.icon(id), 74) if id != "" else null   # Modified: C-94
	_tile_look(b, Codex.color(id) if id != "" else UiTheme.BORDER, id != "")
	_tile_state(b, "", false, -1.0)
	# Removed: _stars(b, Codex.lv(game, id) if id != "" else 0, Rect2(0, 48, 0, 22))
	_stars(b, Codex.lv(game, id) if id != "" else 0, Rect2(0, 64, 0, 22))
	var sl: Label = b.get_node("stars")   # 칸 폭이 화면에 맞춰 늘어나므로 폭을 칸에 묶음
	sl.anchor_right = 1.0
	sl.offset_left = 0.0
	sl.offset_right = 0.0
	sl.offset_top = 64.0 if t.contains("\n") else 74.0   # Added: C-276 — 별이 신발·장갑 그림을 덮던 것 → 이름 바로 위로
	sl.offset_bottom = sl.offset_top + 22.0
	b.add_theme_color_override("font_color", Color.WHITE if id != "" else UiTheme.TEXT_DIM)
	b.add_theme_color_override("icon_normal_color", Color.WHITE)


var pet_pn: Button   # Added: C-102

func _pet_banner(v: VBoxContainer) -> void:   # Added: C-102 — 용사와 함께 다니는 펫 (누르면 상세, 없으면 펫 소환)
	pet_pn = _btn(v, "", func(): _codex_detail(Codex.pet(game)) if Codex.pet(game) != "" else _open_summon(3))
	pet_pn.custom_minimum_size.y = 172
	pet_pn.set_meta("big", 250)   # Added: C-137
	pet_pn.set_meta("small", 172)
	banner_pics.append(pet_pn)
	pet_pn.clip_contents = true
	var cv := Control.new()
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pet_pn.add_child(cv)
	# Removed: cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
	cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # Modified: C-276 — 단추 테두리 대신 장비·유물과 같은 금색 테두리
	cv.clip_contents = true
	cv.draw.connect(func():
		var id := Codex.pet(game)
		var bg := UiTheme.backdrop(game.pool_world())
		var bh := cv.size.x * bg.get_height() / bg.get_width()
		cv.draw_texture_rect(bg, Rect2(0, (cv.size.y - bh) * 0.8, cv.size.x, bh), false, Color(0.62, 0.62, 0.75))
		var u := cv.size.y / 166.0   # Added: C-137 — 칸 높이에 맞춰 커짐
		var y := cv.size.y - 16.0 * u
		# Removed: cv.draw_set_transform(Vector2(cv.size.x * 0.2, y), 0.0, Vector2(1.0, 0.25))
		# Removed: cv.draw_circle(Vector2.ZERO, 44.0 * u, Color(0, 0, 0, 0.35))
		# Removed: cv.draw_set_transform(Vector2(cv.size.x * 0.44, y), 0.0, Vector2(1.0, 0.25))
		# Removed: cv.draw_circle(Vector2.ZERO, 44.0 * u, Color(0, 0, 0, 0.35))
		# Removed: cv.draw_set_transform(Vector2.ZERO)
		for px in [0.2, 0.44]:   # Modified: C-285
			_disc(cv, Vector2(cv.size.x * px, y), Vector2(44.0, 11.0) * u, Color(0, 0, 0, 0.35), Color(0, 0, 0, 0.18))
		cv.draw_rect(Rect2(Vector2.ONE, cv.size - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # Added: C-276
		battle_view.draw_hero(cv, Vector2(cv.size.x * 0.2, y), 0.88 * u, game.owned)
		var pt := UiTheme.icon(Codex.icon(id if id != "" else Codex.list(3)[0]["id"]), roundi(116.0 * u))
		cv.draw_texture_rect(pt, Rect2(cv.size.x * 0.44 - 58.0 * u, y - 116.0 * u, 116.0 * u, 116.0 * u), false, Color.WHITE if id != "" else Color(0.1, 0.12, 0.24, 0.85))
		var ft := get_theme_default_font()
		var x := cv.size.x * 0.61
		var lines := [["+", 40, UiTheme.TEXT, 104.0]] if id == "" else [[Codex.rarity_name(id), 26, Codex.color(id).lightened(0.3), 58.0], [str(Codex.item(id)["name"]), 24, UiTheme.TEXT, 92.0], [_star_str(Codex.lv(game, id)), 24, Codex.STAR_COLS[Codex.star_parts(Codex.lv(game, id))[0]], 126.0]]
		for l in lines:
			cv.draw_string_outline(ft, Vector2(x, l[3] * u), l[0], HORIZONTAL_ALIGNMENT_LEFT, cv.size.x - x - 8.0, l[1], 8, Color(0.03, 0.03, 0.1))
			cv.draw_string(ft, Vector2(x, l[3] * u), l[0], HORIZONTAL_ALIGNMENT_LEFT, cv.size.x - x - 8.0, l[1], l[2]))
	pet_pn.set_meta("cv", cv)


func _build_codex_grid(v: VBoxContainer, si: int) -> void:
	Codex._ensure()   # 등급 표를 먼저 읽음 (없으면 줄이 0개)
	if si == 3:   # Added: C-102
		_pet_banner(v)
	if si == 4:   # Added: C-135 — 크게 볼 때 맨 위: 용사 둘레에 가진 유물 중 가장 좋은 여섯 개
		var rp := Control.new()
		rp.set_meta("big", 270)
		# Removed: rp.set_meta("small", 0)
		rp.set_meta("small", 150)   # Modified: C-167 — 유물만 기본 크기에서 장면 없이 목록부터 나오던 것
		banner_pics.append(rp)
		rp.clip_contents = true
		rp.draw.connect(func(): _relic_draw(rp, rp.size))
		rp.visibility_changed.connect(rp.queue_redraw)
		v.add_child(rp)
	var hb := HBoxContainer.new()
	v.add_child(hb)
	var hl := Label.new()
	hl.add_theme_color_override("font_color", UiTheme.GOLD)
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(hl)
	# Removed: _btn(hb, "⭐ 소환", func(): _open_summon(si)).add_theme_color_override("font_color", UiTheme.GOLD)   # Added: C-19 — 소환 화면 바로가기
	# Removed: _btn(hb, "소환", func(): _open_page("소환")).add_theme_color_override("font_color", UiTheme.GOLD)   # Added: C-19 — 소환 화면 바로가기   # Modified: C-24 — 글 줄임
	# Removed: _btn(hb, "소환", func(): _open_summon(si)).add_theme_color_override("font_color", UiTheme.GOLD)   # Modified: C-60 — 그 종류의 소환으로
	var gob := _btn(hb, "소환", func(): _open_summon(si))   # Modified: C-244 / C-60 — 그 종류의 소환으로
	# Removed: gob.add_theme_color_override("font_color", UiTheme.GOLD)   # C-261 — 파란 단추 가운데 혼자 금색 글자이던 것
	var own_only := CheckButton.new()
	own_only.text = "보유만"
	own_only.toggled.connect(func(_on): _refresh())
	hb.add_child(own_only)
	var autob: Button = null
	if si == 1:   # Added: C-373 — 더 센 스킬이 있어도 알 수 없던 것 (동료의 [자동 편성]과 같은 모양)
		autob = _btn(hb, "자동 장착", func():
			var best := game.skill_best()
			if not best.is_empty():
				game.skill_pick = best
				_sfx("enhance")
			_refresh())
	var upb := _btn(hb, "별 강화", func():   # Modified: C-227 / 루프 54회차 — 강화 가능한 종 수 표시용으로 버튼 보관
		var near: Array = codex_ui[si]["cells"].filter(func(x): return x[0].is_visible_in_tree() and tabs.get_global_rect().encloses(x[0].get_global_rect()))   # Added: C-331 — 화면에 보이는 칸
		var lvs := func() -> Array: return near.map(func(x): return Codex.lv(game, x[1]))
		var was: Array = lvs.call()
		var un := Codex.upgrade_all(game, si)
		# Removed: battle_view.flash("%s %d회 강화" % [PlayerGame.SYSTEM_NAMES[si], un] if un > 0 else "강화할 조각이 부족합니다 (같은 아이템을 더 얻으면 조각)")
		# Removed: battle_view.flash("%s %d회 강화" % [PlayerGame.SYSTEM_NAMES[si], un] if un > 0 else "조각이 부족합니다")   # Modified: C-24 — 글 줄임
		if un > 0:
			_boost_diff(near.map(func(x): return x[0]), was, lvs.call())   # Modified: C-331 — "장비 37회 강화" 글 대신 오른 칸이 빛남 (다른 강화와 같게)
			_sfx("enhance")
		_refresh())
	var rows: Array = []
	var cells: Array = []
	var most := 0   # Added: C-28 — 한 등급에 가장 많은 종 수
	for r in range(Codex.rarities.size()):
		most = maxi(most, Codex.list(si).filter(func(x): return x["rarity"] == r).size())
	# Removed: var cw := floorf((632.0 - 4.0 * (most - 1)) / most)
	var cw := 100.0   # Modified: C-78 — 폭은 아래 _fit_flow 가 줄 폭에 맞춤 (장비·유물은 오른쪽이 한 칸 비던 것)
	for r in range(Codex.rarities.size() - 1, -1, -1):   # Modified: C-37 — 높은 등급부터 (N 이 맨 위라 좋은 것이 아래로 밀리던 것)
		var rl := Label.new()
		rl.add_theme_color_override("font_color", Codex.rarities[r]["color"])
		v.add_child(rl)
		rows.append([rl, r])
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 4)
		flow.add_theme_constant_override("v_separation", 4)
		v.add_child(flow)
		flow.resized.connect(_fit_flow.bind(flow))   # Added: C-78
		rows[-1].append(flow)
		for it in Codex.list(si):
			if it["rarity"] != r:
				continue
			var id: String = it["id"]
			var b := _btn(flow, "", func(): _codex_detail(id))
			# Removed: b.icon = UiTheme.icon(Codex.icon(id))   # Modified: 그래픽 개편
			# Removed: b.expand_icon = false
			# Removed: b.custom_minimum_size = Vector2(166, 52)   # Modified: UI-2 — 14px 글자에 맞춰 칸 키움
			# Removed: b.add_theme_font_size_override("font_size", 14)   # Modified: UI-2 — 11px 는 폰에서 읽기 어려움 (ui_audit 작은 글자) → 14px
			# Removed: b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			# Removed: b.icon = UiTheme.icon(Codex.icon(id), 66)   # Modified: C-78   # Modified: C-18 — 그림 크게
			b.icon = UiTheme.icon(Codex.icon(id), 80)   # Modified: C-94 — 칸에 비해 그림이 작던 것
			# Removed: _tile(b, Vector2(102, 134), 60)   # Modified: C-18 — 카드 (한 줄 6종)
			# Removed: _tile(b, Vector2(cw, 134), 66)   # Modified: C-28 — 5종씩인 스킬·펫은 넓게 (오른쪽이 비던 것)
			_tile(b, Vector2(cw, 146), 86)
			cells.append([b, id])
	# Removed: codex_ui[si] = {"head": hl, "own": own_only, "rows": rows, "cells": cells, "up": upb}
	codex_ui[si] = {"head": hl, "own": own_only, "rows": rows, "cells": cells, "up": upb, "go": gob, "auto": autob}   # Modified: C-373 — "auto" 추가
	# Removed: codex_ui[si] = {"head": hl, "own": own_only, "rows": rows, "cells": cells, "up": upb, "go": gob}   # Modified: C-244 — "go" 추가 / 루프 54회차 — "up" 추가


# Removed: func _fit_flow(flow: HFlowContainer) -> void:   # Added: C-78 — 한 줄에 5칸(6종이면 6칸)이 꼭 차게
	# Removed: var n := clampi(flow.get_child_count(), 5, 6)
func _fit_flow(flow: HFlowContainer, most := 6) -> void:   # Added: C-78 — 한 줄에 5칸(6종이면 6칸)이 꼭 차게. C-137: most
	# Removed: var n := clampi(flow.get_child_count(), 5, most)
	var n := flow.get_child_count()
	n = ceili(n / 2.0) if n > most else maxi(n, 5)   # Modified: C-272 — 일곱, 여덟이면 다섯 + 둘 대신 고르게 두 줄
	var cw := floorf((flow.size.x - 4.0 * (n - 1)) / n)
	for b in flow.get_children():
		b.custom_minimum_size.x = cw
		if b.has_node("stars"):
			# Removed: b.get_node("stars").size.x = cw
			b.get_node("stars").size.x = cw - b.get_node("stars").position.x   # Modified: C-233 — 동료 칸의 별이 오른쪽 테두리에 닿던 것


func _pack(ws: Array) -> void:   # Added: C-38 — 한 부모 안의 노드들을 주어진 순서로 붙여 놓음
	var at: int = ws.map(func(w): return w.get_index()).min()
	for w in ws:
		if w.get_index() != at:
			w.get_parent().move_child(w, at)
		at += 1


func _refresh_codex(si: int) -> void:
	var ui: Dictionary = codex_ui[si]
	if si == 3:   # Added: C-102
		var psig := "%s|%d|%d|%s" % [Codex.pet(game), Codex.lv(game, Codex.pet(game)), game.pool_world(), game.owned]
		if pet_pn.get_meta("sig", "") != psig:
			pet_pn.set_meta("sig", psig)
			(pet_pn.get_meta("cv") as Control).queue_redraw()
	var found := Codex.discovered(game, si)
	var sums := {}   # 효과별 합 배율
	var ups := 0   # Added: 루프 54회차 — 지금 별 강화 가능한 종 수
	for it in Codex.list(si):
		if Codex.copies(game, it["id"]) > 0:
			sums[it["effect"]] = float(sums.get(it["effect"], 1.0)) * (1.0 + Codex.value(game, it["id"]))
		if Codex.can_up(game, it["id"]):
			ups += 1
	# Removed: ui["up"].text = "일괄 강화\n%d종 가능" % ups if ups > 0 else "일괄 강화"   # Added: 루프 54회차
	# Removed: ui["up"].text = "일괄 강화 %d" % ups if ups > 0 else "일괄 강화"
	ui["up"].text = "별 강화 %d" % ups if ups > 0 else "별 강화"   # Modified: C-227 — [강화] 탭의 [모두 강화]와 다른 일인데 이름이 같던 것
	ui["up"].visible = found > 0   # 아직 하나도 없으면 숨김
	# Removed: ui["up"].modulate = Color(1.0, 0.85, 0.3) if ups > 0 else Color.WHITE
	var eqb := si == 1 and not game.skill_best().is_empty()   # Added: C-373
	if si == 1:
		ui["auto"].text = "자동 장착" if eqb else "최적 장착"
		ui["auto"].disabled = not eqb
		ui["auto"].visible = found > 0
		_hl(ui["auto"], eqb)
	_hl(ui["up"], ups > 0 and not eqb)   # Modified: C-373 — 금색은 하나만: 장착 먼저
	# Removed: _hl(ui["up"], ups > 0)
	ui["up"].disabled = ups == 0   # Added: C-244 — 눌러도 "조각이 부족합니다"만 나오던 것
	_hl(ui["go"], found == 0)   # Added: C-244 — 동료 화면처럼 하나도 없으면 [소환]을 금색으로
	ui["go"].custom_minimum_size = Vector2(420, 48) if found == 0 else Vector2.ZERO   # Added: C-351 — 처음에 할 일이 소환뿐인데 단추가 구석에 작게 있던 것
	var parts: Array = []
	for e in sums:
		parts.append("%s +%.1f%%" % [Codex.EFFECT_NAMES[e], (float(sums[e]) - 1.0) * 100.0])
	# Modified: 루프 29회차 — "(무제\n한)" 처럼 끊기던 첫 줄을 한 줄에 맞게 줄임
	# Modified: C-19 — "중복은 조각이 되어 강화 (무제한)" 설명 제거 (카드의 막대와 ▲ 가 보여 줌)
	# Removed: ui["head"].text = "도감 %d/%d종\n보유 효과: %s" % [found, Codex.list(si).size(), ", ".join(parts) if not parts.is_empty() else "없음 (소환으로 얻기)"]
	# Removed: ui["head"].text = "도감 %d/%d\n%s" % [found, Codex.list(si).size(), "  ".join(parts)]   # Modified: C-24 — 글 줄임
	ui["head"].text = "도감 %d/%d" % [found, Codex.list(si).size()]   # Modified: C-28 — 효과 목록은 각 아이템 창에
	ui["own"].visible = found > 0 and found < Codex.list(si).size()   # Added: C-320 — 하나도 없으면 누를 때 목록이 텅 비고, 다 있으면 할 일이 없음
	var order: Array = []   # Added: C-37 — [가진 게 없으면 1, 줄]
	for row in ui["rows"]:
		var r: int = row[1]
		var n := 0
		var tot := 0
		for it in Codex.list(si):
			if it["rarity"] == r:
				tot += 1
				n += 1 if Codex.copies(game, it["id"]) > 0 else 0
		# Removed: row[0].text = "■ %s  %d/%d%s" % [Codex.rarities[r]["name"], n, tot, "" if Codex.rarity_open(game, r) else "  🔒 더 높은 월드에서 소환에 등장"]
		# Removed: row[0].text = "%s  %d/%d%s" % [Codex.rarities[r]["name"], n, tot, "" if Codex.rarity_open(game, r) else "  잠김"]   # Modified: C-24 — 글 줄임
		row[0].text = "%s  %d/%d  %s" % [Codex.rarities[r]["name"], n, tot, Codex.rarity_lock(game, r)]   # Modified: C-233
		row[0].visible = not ui["own"].button_pressed or n > 0
		row[2].visible = row[0].visible
		# Removed: order.append([0 if n > 0 else 1, row])   # Added: C-37
		order.append([0 if n > 0 else 1 if Codex.rarity_open(game, r) else 2, row])   # Modified: C-51 — 지금 뽑을 수 있는 등급 먼저, 잠긴 등급은 맨 아래
# Removed: 	var at: int = ui["rows"].map(func(rw): return rw[0].get_index()).min()   # Added: C-37 — 하나도 없는 등급은 아래로
# Removed: 	for want in [0, 1]:
# Removed: 		for o in order:
# Removed: 			if o[0] == want:
# Removed: 				for w in [o[1][0], o[1][2]]:
# Removed: 					if w.get_index() != at:
# Removed: 						w.get_parent().move_child(w, at)
# Removed: 					at += 1
	var ws: Array = []   # Modified: C-38 — 상점과 같은 정렬 함수로
	# Removed: for want in [0, 1]:
	var far: Array = order.filter(func(o): return o[0] == 2)   # Added: C-242 — 잠긴 등급은 먼저 열리는 것부터
	far.reverse()
	order = order.filter(func(o): return o[0] < 2) + far
	for want in [0, 1, 2]:   # Modified: C-51
		for o in order:
			if o[0] == want:
				ws.append_array([o[1][0], o[1][2]])
	_pack(ws)
	var eqs := _eq_ids(si)   # Added: C-60
	for c in ui["cells"]:
		var b: Button = c[0]
		var id: String = c[1]
		var own := Codex.copies(game, id) > 0
		b.visible = own or not ui["own"].button_pressed
		# Removed: var sig := "%s|%d|%d" % [own, Codex.lv(game, id), Codex.shards(game, id)]
		var sig := "%s|%d|%d|%s" % [own, Codex.lv(game, id), Codex.shards(game, id), eqs.has(id)]   # Modified: C-60
		if b.get_meta("sig", "") == sig:
			continue
		b.set_meta("sig", sig)
		# Removed: b.tooltip_text = Codex.describe(game, id)   # C-263 — 누르면 상세 창이 뜨는데 풍선 글이 옆 칸을 덮던 것
		_tile_look(b, Codex.color(id), own)   # Added: C-18
		if own:
			# Removed: b.text = "%s%s\n%s · %s" % ["▲" if Codex.can_up(game, id) else "", Codex.item(id)["name"], Codex.star_text(Codex.lv(game, id)), _shard_text(Codex.shards(game, id), Codex.need(game, id))]   # Modified: C-10   # Modified: 색 별   # Modified: 큰 수 표시 (억·조)
			b.text = _two_line(Codex.item(id)["name"]) if si != 4 else "%s\n%s" % [Codex.item(id)["name"], Codex.EFFECT_NAMES[Codex.item(id)["effect"]]]   # Modified: C-455 — 유물은 고유 효과를 이름 아래에 / C-18 — 별은 왼쪽 위 딱지로
			# Removed: _tile_state(b, Codex.star_text(Codex.lv(game, id)) if Codex.lv(game, id) > 0 else "", Codex.can_up(game, id), float(Codex.shards(game, id)) / maxf(float(Codex.need(game, id)), 1.0))
			# Removed: _tile_state(b, "", Codex.can_up(game, id), float(Codex.shards(game, id)) / maxf(float(Codex.need(game, id)), 1.0))
			_tile_state(b, ("동행" if id == eqs[0] and Codex.item(id)["system"] == 3 else "장착") if eqs.has(id) else "", Codex.can_up(game, id), float(Codex.shards(game, id)) / maxf(float(Codex.need(game, id)), 1.0))   # Modified: C-60 — 장착 딱지   # Modified: C-377 — 펫은 모습만 바뀌는데 "장착"이라 강해지는 줄 알던 것
			# Removed: _stars(b, Codex.lv(game, id), Rect2(4, 2, 76, 22))   # Modified: C-36 — "노랑★2" 딱지 → 색 별
			# Removed: _stars(b, Codex.lv(game, id), Rect2(0, 68, b.custom_minimum_size.x, 22))   # Modified: C-60 — 동료 카드처럼 그림 아래쪽에 (왼쪽 위는 장착 딱지)
			_stars(b, Codex.lv(game, id), Rect2(0, 68 if b.text.contains("\n") else 76, b.custom_minimum_size.x, 22))   # Modified: C-271 — 그림을 덜 가리게 이름 바로 위로 / C-60 — 동료 카드처럼 그림 아래쪽에
			# Removed: b.add_theme_color_override("font_color", Codex.color(id).lightened(0.3))
			b.add_theme_color_override("font_color", Color.WHITE)   # Modified: C-44 — 등급 색 바탕에 등급 색 글자라 이름이 안 읽히던 것 (등급은 테두리로)
			b.add_theme_color_override("icon_normal_color", Color.WHITE)
			b.modulate = Color.WHITE
		else:
			# Removed: b.text = "???\n%s" % Codex.rarity_name(id)
			b.text = _two_line(Codex.item(id)["name"]) if si != 4 else "%s\n%s" % [Codex.item(id)["name"], Codex.EFFECT_NAMES[Codex.item(id)["effect"]]]   # Modified: C-455 — 유물은 고유 효과를 이름 아래에 / C-69 — 못 얻은 것도 이름과 그림을 보여 줌 (동료 목록처럼 무엇을 노릴지 알게)
			# Removed: _stars(b, 0, Rect2(0, 68, b.custom_minimum_size.x, 22))
			_stars(b, 0, Rect2(0, 68 if b.text.contains("\n") else 76, b.custom_minimum_size.x, 22))   # Modified: C-271
			_tile_state(b, "", false, -1.0)   # Added: C-18
			b.remove_theme_color_override("font_color")
			# Removed: b.add_theme_color_override("icon_normal_color", Color(0, 0, 0, 0.85))   # 실루엣
			b.add_theme_color_override("icon_normal_color", Color(0.9, 0.9, 1.0))   # Modified: C-69
			# Removed: b.modulate = Color(0.6, 0.6, 0.65)
			b.modulate = Color(0.68, 0.68, 0.74)   # Modified: C-593


func _top_win() -> Node:   # Added: C-49 — 지금 맨 위에 열린 창 (없으면 이 화면). 창 위에 창을 열 때 부모로 씀
	var r: Node = self
	for w in find_children("*", "AcceptDialog", true, false):
		if w.visible and not w.is_queued_for_deletion():
			r = w
	return r


func _skill_equip(id: String) -> void:   # Added: C-103 — 고른 스킬을 끼울 칸
	var dlg := AcceptDialog.new()
	dlg.title = str(Codex.item(id)["name"])
	dlg.ok_button_text = "닫기"
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	# Removed: dlg.add_child(row)
	var hold := VBoxContainer.new()   # Added: C-149 — 새로 끼울 스킬을 위에 크게
	hold.add_theme_constant_override("separation", 8)
	dlg.add_child(hold)
	_pop_scene(hold, Vector2(544, 220), func(ci, sz): _item_draw(ci, sz, id, 272.0, 0.0))
	hold.add_child(row)
	# Removed: var at_j := range(PlayerGame.SKILLS.size()).map(func(q): return game.active_skill(q)).find(id)   # Added: C-393 — 지금 끼워 둔 칸 (없으면 -1)
	for k in range(PlayerGame.SKILLS.size()):
		var b := _btn(row, "", func():
			# Removed: game.skill_pick[k] = id
			game.skill_put(k, id)   # Modified: C-242
			_sfx("click")
			dlg.hide()
			_refresh())
		_tile(b, Vector2(176, 150), 76)
		# Removed: _eq_tile(b, game.active_skill(k), "x%.2f ▶ x%.2f\n%d초마다" % [game.skill_power(k), game.skill_power(k, id), int(PlayerGame.SKILLS[k][3])])
		# Removed: b.add_theme_color_override("font_color", Color("8dff9a") if game.skill_power(k, id) > game.skill_power(k) else Color("ff9a8a"))   # Added: C-149 — 세지면 초록, 약해지면 빨강   (아래로)
		# Removed: if is_equal_approx(game.skill_power(k), game.skill_power(k, id)):   # Added: C-373 — "x2.26 ▶ x2.26"
			# Removed: _eq_tile(b, game.active_skill(k), "x%.2f\n%d초마다" % [game.skill_power(k), int(PlayerGame.SKILLS[k][3])])
			# Removed: b.icon = UiTheme.icon("res://assets/icons/skill_%d.png" % k)
		# Removed: b.add_theme_color_override("font_color", Color("8dff9a") if game.skill_power(k, id) > game.skill_power(k) else Color("ff9a8a") if game.skill_power(k, id) < game.skill_power(k) else Color.WHITE)   # Modified: C-234 — 같으면 흰색 / C-149 — 세지면 초록, 약해지면 빨강
		# Removed: if at_j >= 0 and at_j != k and game.active_skill(k) != "" and not is_equal_approx(game.skill_power(k), game.skill_power(k, id)):   # Added: C-393 — 두 칸이 서로 바뀌는데 좋아지는 칸만 보이던 것
			# Removed: var old := game.active_skill(k)
			# Removed: var sk: Array = PlayerGame.SKILLS
			# Removed: b.text = "%d초 x%.2f ▶ x%.2f\n%d초 x%.2f ▶ x%.2f" % [int(sk[k][3]), game.skill_power(k), game.skill_power(k, id), int(sk[at_j][3]), game.skill_power(at_j), game.skill_power(at_j, old)]
			# Removed: var net: float = (game.skill_power(k, id) - game.skill_power(k)) * sk[k][2] / sk[k][3] + (game.skill_power(at_j, old) - game.skill_power(at_j)) * sk[at_j][2] / sk[at_j][3]
			# Removed: b.add_theme_color_override("font_color", Color.WHITE if is_zero_approx(net) else Color("8dff9a") if net > 0.0 else Color("ff9a8a"))
		var gain := game.skill_put_gain(k, id)   # Modified: C-404 — "30초 x4.60 ▶ x5.20 / 20초 x2.26 ▶ x2.08" 은 읽기 어렵고 약해지는 줄도 초록이던 것 → 끼운 결과 하나로
		var gtx := "%+.1f%%" % (gain * 100.0)
		var same := gtx in ["+0.0%", "-0.0%"]
		_eq_tile(b, game.active_skill(k), "%s\n%d초마다 %d초" % ["변화 없음" if same else "공격 " + gtx, game.skill_wait(k), roundi(game.skill_dur(k))])   # Modified: C-555 — 칸마다 이어지는 시간이 다름
		if game.active_skill(k) == "":
			_base_skill_tile(b, k)   # Modified: C-234
		b.add_theme_color_override("font_color", Color.WHITE if same else Color("8dff9a") if gain > 0.0 else Color("ff9a8a"))
		if game.active_skill(k) == id:   # Added: C-242 — 지금 있는 칸
			b.text = "장착 중\n%d초마다 %d초" % [game.skill_wait(k), roundi(game.skill_dur(k))]   # Modified: C-555
			b.disabled = true
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _codex_detail(id: String) -> void:
	var it := Codex.item(id)
	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "%s 도감 — %s 등급" % [PlayerGame.SYSTEM_NAMES[it["system"]], Codex.rarity_name(id)]
# Removed: 	dlg.title = "%s 도감 (%s)" % [PlayerGame.SYSTEM_NAMES[it["system"]], Codex.rarity_name(id)]   # Modified: C-24 — 글 줄임
	# Removed: dlg.title = it["name"] if Codex.copies(game, id) > 0 else "미보유"   # Modified: C-37
	dlg.title = it["name"]   # Modified: C-69 — 못 얻어도 이름
	dlg.ok_button_text = "닫기"
	# Removed: var hb := HBoxContainer.new()
	# Removed: hb.add_theme_constant_override("separation", 12)
	# Removed: dlg.add_child(hb)
# Removed: 	var ic := TextureRect.new()
# Removed: 	ic.texture = UiTheme.icon(Codex.icon(id))   # Modified: 그래픽 개편
# Removed: 	ic.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
# Removed: 	ic.custom_minimum_size = Vector2(96, 96)
# Removed: 	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
# Removed: 	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
# Removed: 	hb.add_child(ic)
# Removed: 	var l := Label.new()
# Removed: 	l.custom_minimum_size = Vector2(360, 0)
# Removed: 	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# Removed: 	hb.add_child(l)
	# Modified: C-37 — 글 뭉치 한 덩어리를 등급 색 그림 틀 + 별 + 효과 + 조각 막대로
	# Removed: var frame := PanelContainer.new()
	# Removed: var fs := StyleBoxFlat.new()
	# Removed: fs.bg_color = Codex.color(id).darkened(0.6)
	# Removed: fs.border_color = Codex.color(id)
	# Removed: fs.set_border_width_all(3)
	# Removed: fs.set_corner_radius_all(10)
	# Removed: fs.set_content_margin_all(10)
	# Removed: frame.add_theme_stylebox_override("panel", fs)
	# Removed: hb.add_child(frame)
	# Removed: var ic := TextureRect.new()
	# Removed: ic.texture = UiTheme.icon(Codex.icon(id))
	# Removed: ic.texture_filter = UiTheme.FILTER
	# Removed: ic.custom_minimum_size = Vector2(150, 150)
	# Removed: ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Removed: ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Removed: frame.add_child(ic)
	# Removed: var vb := VBoxContainer.new()
	# Removed: vb.custom_minimum_size.x = 320
	# Removed: vb.alignment = BoxContainer.ALIGNMENT_CENTER
	# Removed: vb.add_theme_constant_override("separation", 8)
	# Removed: hb.add_child(vb)
	var hold := VBoxContainer.new()   # Modified: C-149 — 동료 창과 같은 무대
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
	for z in [22, 24, 20]:
		var l := Label.new()
		l.add_theme_font_size_override("font_size", z)
		vb.add_child(l)
		ls.append(l)
	# Removed: ls[0].text = Codex.rarity_name(id)
	# Removed: ls[0].text = Codex.rarity_name(id) + ("   장착 중" if _eq_ids(it["system"]).has(id) else "")   # Modified: C-60
	ls[0].text = Codex.rarity_name(id) + ("   동행 중" if it["system"] == 3 and Codex.pet(game) == id else "   장착 중" if _eq_ids(it["system"]).has(id) or (it["system"] == 3 and Codex.pet(game) == id) else "" if Codex.copies(game, id) > 0 else "   미보유")   # Modified: C-69 / C-60   # Modified: C-377 — 펫은 동행
	# Removed: var ski := PlayerGame.SKILL_SHAPES.find(it["shape"]) if it["system"] == 1 else -1   # Added: C-60 — 전투 스킬이면 발동 효과 (보유 효과만 나오던 것)
	var ski := _eq_ids(1).find(id) if it["system"] == 1 else -1   # Modified: C-103 — 끼운 칸의 효과 / C-60
	var skl := Label.new()
	skl.add_theme_font_size_override("font_size", 20)
	skl.add_theme_color_override("font_color", Color("8fd0ff"))
	skl.visible = it["system"] <= 1   # Modified: C-457 — 장비는 장착 효과   # Modified: C-373 — 끼우지 않은 스킬은 공격 효과가 안 보이던 것
	# Removed: skl.visible = ski >= 0
	vb.add_child(skl)
	vb.move_child(skl, 2)
	ls[0].add_theme_color_override("font_color", Codex.color(id).lightened(0.2))
	var bar := ProgressBar.new()
	bar.custom_minimum_size.y = 28
	bar.show_percentage = false
	bar.max_value = 1.0
	vb.add_child(bar)
	var bl := Label.new()
	bl.set_anchors_preset(Control.PRESET_FULL_RECT)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bl.add_theme_font_size_override("font_size", 16)
	bl.add_theme_constant_override("outline_size", 6)
	bl.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.1))
	bar.add_child(bl)
	# Removed: var up := dlg.add_button("강화", false, "up")
	pass   # Modified: C-49 — [강화]·[최대 강화] 둘 → [강화] 하나 (모은 조각만큼)
	# Removed: var upm := dlg.add_button("최대 강화", false, "max")
	var upm := dlg.add_button("별 강화", false, "max")   # Modified: C-49   # Modified: C-377 — 목록의 [별 강화]와 같은 일인데 이름이 다르던 것
	var cgo := dlg.add_button("소환", false, "go")   # Modified: C-546 — 동료 창과 같은 말   # Added: C-17
	var clk := Codex.rarity_lock(game, int(it["rarity"])) if Codex.copies(game, id) <= 0 else ""   # Added: C-233
	if clk != "":
		cgo.text = clk
		cgo.disabled = true
	# Removed: if it["system"] == 3 and Codex.copies(game, id) > 0 and Codex.pet(game) != id:   # Added: C-102 — 함께 다닐 펫 고르기
	if ski >= 0:   # Added: C-242 — 칸마다 배율이 다른데 끼운 스킬의 칸을 바꿀 수 없던 것
		dlg.add_button("칸 변경", false, "pet").set_meta("plain", true)
	if Codex.copies(game, id) > 0 and ((it["system"] == 3 and Codex.pet(game) != id) or (it["system"] == 1 and ski < 0)):   # Modified: C-103 / C-102 — 함께 다닐 펫, 쓸 스킬 고르기
		# Removed: dlg.add_button("장착", false, "pet")
		var eqb := dlg.add_button("동행" if it["system"] == 3 else "장착", false, "pet")   # Modified: C-234   # Modified: C-377 — 펫은 동행
		# Removed: if it["system"] == 1 and not game.skill_better(id):   # Added: C-234 — 지금보다 약한 스킬까지 금색으로 권하던 것
		if it["system"] == 3 or not game.skill_better(id):   # Modified: C-244 — 펫은 모습만 바뀌므로 금색으로 권하지 않음 / C-234
			eqb.set_meta("plain", true)
	var upd := func():
		var own := Codex.copies(game, id) > 0
		# Removed: ic.modulate = Color.WHITE if own else Color(0, 0, 0, 0.85)
		# Removed: ic.modulate = Color.WHITE if own else Color(0.6, 0.6, 0.7)   # Modified: C-69
# Removed: 		l.text = Codex.describe(game, id)
# Removed: 		l.add_theme_color_override("font_color", Codex.color(id).lightened(0.4) if own else UiTheme.TEXT_DIM)
		var sl := Codex.lv(game, id)   # Modified: C-37
		ls[1].text = _star_str(sl)
		ls[1].visible = sl > 0
		ls[1].add_theme_color_override("font_color", Codex.STAR_COLS[Codex.star_parts(sl)[0]])
		# Removed: ls[2].text = "%s +%.1f%%" % [Codex.EFFECT_NAMES[it["effect"]], Codex.value(game, id) * 100.0]
		ls[2].text = "%s %s" % [Codex.EFFECT_NAMES[it["effect"]], Codex.eff_text(game, id)]   # Modified: C-455
		if own:   # Added: C-49 — 다음 강화 효과
			ls[2].text += "  ▶  %s" % Codex.eff_text(game, id, sl + 1)   # Modified: C-455
		if it["system"] == 0:   # Added: C-457 — 보유 효과와 장착 효과를 나란히
			ls[2].text = "보유 " + ls[2].text
			skl.text = "장착 공격력 +%.1f%%" % (Codex.equip_value(game, id) * 100.0)
			if own:
				skl.text += "  ▶  +%.1f%%" % (Codex.equip_value(game, id, sl + 1) * 100.0)
		# Removed: if ski >= 0:   # Added: C-60
		# Removed: skl.text = "공격 x%.2f  ·  %d초마다" % [game.skill_power(ski, id), game.skill_wait(ski)]
		# Removed: elif it["system"] == 1:   # Added: C-373 — 가장 센 칸에 끼웠을 때
		# Removed: skl.text = "공격 최대 x%.2f" % range(PlayerGame.SKILLS.size()).map(func(i): return game.skill_power(i, id)).max()
		if it["system"] == 1:   # Modified: C-555 — 안 끼운 스킬은 대기 시간이, 모든 스킬은 이어지는 시간이 빠져 있던 것 → 동료 창처럼. 안 끼웠으면 배율이 가장 큰 칸 기준
			var sbi := ski
			for k in (range(PlayerGame.SKILLS.size()) if ski < 0 else []):
				if sbi < 0 or game.skill_power(k, id) > game.skill_power(sbi, id):
					sbi = k
			skl.text = "공격 %sx%.2f\n%d초마다 %d초 동안" % ["최대 " if ski < 0 else "", game.skill_power(sbi, id), game.skill_wait(sbi), roundi(game.skill_dur(sbi))]
		bar.visible = own
		bar.value = float(Codex.shards(game, id)) / maxf(float(Codex.need(game, id)), 1.0)
		bl.text = "%s / %s" % [NumFmt.korean(float(Codex.shards(game, id))), NumFmt.korean(float(Codex.need(game, id)))]
		# Removed: up.disabled = not Codex.can_up(game, id)
		upm.disabled = not Codex.can_up(game, id)   # Modified: C-49
		# Removed: upm.disabled = up.disabled
		pass
		# Removed: up.visible = own   # Added: C-17 — 못 얻은 아이템은 강화 대신 소환 안내
		pass
		upm.visible = own
		cgo.visible = not own
		_hl(upm, own and not upm.disabled)   # Added: C-37
		_hl(cgo, not own)
	dlg.custom_action.connect(func(a):
		if a == "go":   # Added: C-17
			dlg.hide()
			_open_summon(it["system"])   # Modified: C-40
			return
		if a == "pet" and it["system"] == 1:   # Added: C-103
			dlg.hide()
			_skill_equip(id)
			return
		if a == "pet":   # Added: C-102
			game.pet_pick = id
			_sfx("click")
			dlg.hide()
			_refresh()
			return
		var n := 0
		while Codex.upgrade(game, id):
			n += 1
			# Removed: if a == "up":
			if false:   # Modified: C-49
				break
		if n > 0:
			_sfx("enhance")
# Removed: 			battle_view.flash("%s %s!" % [it["name"], Codex.star_text(Codex.lv(game, id))])   # Modified: 색 별
			# Removed: battle_view.flash("%s %s" % [it["name"], _star_str(Codex.lv(game, id))])   # Modified: C-37
			battle_view.power_up()   # Modified: C-149 — 글 대신 빛기둥과 오른 수
			stage.set_meta("txt", "+%d" % n)
			stage.set_meta("t0", Time.get_ticks_msec())
		upd.call()
		_refresh())
	upd.call()
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	# Removed: add_child(dlg)
	var nav := HBoxContainer.new()   # Added: C-49 — 동료 상세처럼 앞뒤 아이템으로 넘기기
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 12)
	vb.add_child(nav)
	var own0 := Codex.copies(game, id) > 0
	# Removed: var sibs: Array = Codex.list(it["system"]).filter(func(q): return (Codex.copies(game, q["id"]) > 0) == own0).map(func(q): return q["id"])
	var sibs: Array = codex_ui[it["system"]]["cells"].map(func(x): return x[1]).filter(func(q): return (Codex.copies(game, q) > 0) == own0)   # Modified: C-580 — 목록에 보이는 순서대로 (등급이 거꾸로라 ▶ 가 위 등급으로 튀던 것)
	for d in [-1, 1]:
		var nb := _btn(nav, "◀" if d < 0 else "▶", func():
			dlg.hide()
			_codex_detail(sibs[posmod(sibs.find(id) + d, sibs.size())]))
		nb.custom_minimum_size = Vector2(80, 44)
	nav.visible = sibs.size() > 1
	_top_win().add_child(dlg)   # Modified: C-49 — 소환 결과 창 위에서도 열리게
	dlg.popup_centered()


# Added: 종류 선택권(먼저)·랜덤권 사용 — 선택권은 5종 그림 중 고름, 랜덤권은 바로 받음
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
		# Removed: var v := Items.use_ticket(game, idx)
		# Removed: battle_view.flash("랜덤권: %s!" % Items.name_of(si, k, v))
		var got := []   # Modified: 이 시스템 랜덤권을 모두 한 번에 사용
		for i in range(game.item_tickets.size() - 1, -1, -1):
			var ti: Array = game.item_tickets[i]
			if int(ti[0]) == si and not ti[2]:
				got.append(Items.name_of(si, int(ti[1]), Items.use_ticket(game, i)))
		battle_view.flash("랜덤권 %d장: %s" % [got.size(), ", ".join(got.slice(0, 3)) + (" 외" if got.size() > 3 else "")])
		_refresh()
		return
	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "종류 선택권 — [%s] %s 하나를 고르세요" % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[si]]
	dlg.title = "종류 선택권 [%s] %s" % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[si]]   # Modified: C-24 — 글 줄임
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
		b.icon = UiTheme.icon(Items.icon(si, k, v))   # Modified: 그래픽 개편
		b.expand_icon = false
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(120, 90)
		b.add_theme_font_size_override("font_size", 16)   # Modified: UI-4 — ui_audit 작은 글자/버튼   # C-552 (14)
		if Items.count(game, si, k, v) == 0:   # Added: 미보유 종류 — 도감이 늘어나는 선택
			b.text = "%s\nNEW · 도감+" % Items.name_of(si, k, v)
			b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _mid_icon(b: Button) -> void:   # Added: C-370 — "[그림] 동작  값" → "동작 [그림] 값" (그림이 값과 떨어져 있던 단추들). 글과 그림을 정한 뒤에 부름
	var cut := b.text.rfind("  ")
	if b.icon == null or cut < 0:
		return
	var ic := b.icon
	var head := b.text.left(cut).strip_edges()
	var fnt := b.get_theme_font("font")
	var fs := b.get_theme_font_size("font_size")
	var gap := "   "
	while fnt.get_string_size(gap, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x < ic.get_width() + 10.0:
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
			var x := (b.size.x - bf.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, bs).x) / 2.0 + bf.get_string_size(m[1], HORIZONTAL_ALIGNMENT_LEFT, -1, bs).x
			b.draw_texture(m[0], Vector2(x - m[0].get_width() - 3.0, (b.size.y - m[0].get_height()) / 2.0), Color(1, 1, 1, 0.45 if b.disabled else 1.0)))
	b.set_meta("mid", [ic, head + gap])


func _set_icon(b: Button, path: String) -> void:   # Added: 같은 그림이면 다시 불러오지 않음
	if b.get_meta("ip", "") != path:
		b.icon = UiTheme.icon(path)   # Modified: 그래픽 개편
		b.set_meta("ip", path)


func _item_detail(si: int, k: int, iv: int) -> void:   # Added: 아이템 상세 — 보유·효과·강화·편성
	var dlg := AcceptDialog.new()
	dlg.title = "%s %s" % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[si]]
	dlg.ok_button_text = "닫기"
	var hb := HBoxContainer.new()
	dlg.add_child(hb)
	var ic := TextureRect.new()
	# Removed: ic.texture = load("res://assets/icons/item_%d_%d.png" % [si, iv])
	ic.texture = UiTheme.icon(Items.icon(si, k if Items.count(game, si, k, iv) > 0 else 0, iv))   # Modified: 등급 단계별 그림 (안 가졌으면 기본 그림 그림자)   # Modified: 그래픽 개편
	ic.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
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
			# Removed: l.text = "???\n아직 발견하지 못했습니다.\n[%s] 등급 %s 소환에서 얻을 수 있습니다." % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[si]]
			l.text = "???\n[%s] %s" % [PlayerGame.GRADE_NAMES[k], PlayerGame.SYSTEM_NAMES[si]]   # Modified: C-24 — 글 줄임
			# Removed: l.text += "\n종류 선택권으로 이 종류를 고를 수도 있습니다 (소환 레벨 %d단계 · 성장 패키지)." % Items.PICK_EVERY   # Added: 획득처 안내
			pass   # Added: 획득처 안내   # Modified: C-24 — 글 줄임
		else:
			l.text = "%s\n보유 %s장 · Lv %d/%d\n효과: 편성 시 %s +%.1f%%%s\n강화 비용: %s 조각 %s (보유 %s)" % [Items.name_of(si, k, iv), NumFmt.count(n), lv, Items.MAX_LV, en, Items.value(game, si, k, iv) * 100.0, "" if lv >= Items.MAX_LV else "  → 다음 +%.1f%%" % (0.01 * (k + 1) * (1.0 + Items.LV_STEP * (lv + 1)) * 100.0), PlayerGame.SYSTEM_NAMES[si], NumFmt.korean(Items.cost(game, si, k, iv)), NumFmt.korean(float(game.frag[si]))]
		up.disabled = not Items.can_up(game, si, k, iv)
		var on := Items.team(game, si).has(Items.key(k, iv))
		var full: bool = not on and Items.team(game, si).size() >= Items.SLOTS[si]   # Added: 꽉 찼으면 가장 약한 것과 교체
		var wk := Items.weakest(game, si)
		var wkv: PackedStringArray = wk.split("_") if full and wk != "" else PackedStringArray()
		# Removed: fm.text = "편성 해제" if on else "편성 (%d/%d칸)" % [Items.team(game, si).size(), Items.SLOTS[si]]
		# Removed: fm.disabled = n == 0 or (not on and Items.team(game, si).size() >= Items.SLOTS[si])
		fm.text = "편성 해제" if on else ("교체 (↔ %s)%s" % [Items.name_of(si, int(wkv[0]), int(wkv[1])), " ▲" if Items.is_upgrade(game, si, k, iv) else " ▼"] if wkv.size() == 2 else "편성 (%d/%d칸)" % [Items.team(game, si).size(), Items.SLOTS[si]])   # Modified
		fm.disabled = n == 0 or (full and wkv.size() != 2)   # Modified
	dlg.custom_action.connect(func(a):
		if a == "up" and Items.upgrade(game, si, k, iv):
			_sfx("enhance")
			battle_view.flash("%s Lv %d!" % [Items.name_of(si, k, iv), Items.lv(game, si, k, iv)])   # Added: 강화 성공 연출
		elif a == "form":
			if not Items.toggle(game, si, k, iv):   # Modified: 꽉 차서 못 넣으면 가장 약한 것과 교체
				Items.replace_weakest(game, si, k, iv)
		upd.call()
		_refresh())
	upd.call()
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


# ── 소환 탭 ──
var wish_btns: Array = []
var sumlv_btns: Array = []
var sumlv_ex: Array = []   # Added: C-254 — 소환 레벨 아래 추가 소환 글
var pull_btns: Array = []   # Added: C-30 — [버튼, 횟수]
# Added: C-30 — 광고 칸 [이름, 그림]
const AD_LOOK := {"gold": ["골드 x2 · 1시간", "cur_gold"], "atk": ["공격 x1.5 · 1시간", "stat_0"], "gem_box": ["다이아 100", "cur_gem"], "summon": ["10회 소환", "tab_소환"], "shop": ["다이아 50", "cur_gem"], "box": ["다이아 50", "cur_gem"], "attend": ["출석 보상 2배", "tab_일일"], "dungeon": ["던전 1회 더", "tab_던전"], "tower": ["탑 1회 더", "ct_tower"], "exp": ["원정 즉시 완료", "ct_expe"]}


# Removed: var summon_faces: HBoxContainer   # Added: C-25
var summon_faces: Array = [null, null, null, null, null]   # Modified: C-40 — 종류마다 대표 그림 띠
var summon_bars: Array = []   # Added: C-40 — [소환 레벨 막대, 글, 확정 막대, 글, 레벨 글, 확정 글, 빨간 점]
var summon_tabs: Array = []   # Added: C-40 — 위쪽 종류 버튼 (SUMMON_ORDER 순)
const SUMMON_ORDER := [2, 0, 1, 3, 4]   # Added: C-40 — 핵심 뽑기인 동료 먼저


# Removed: func _refresh_summon_faces() -> void:   # Added: C-25 — 지금 뽑을 수 있는 높은 등급부터 5명
# Removed: 	var top := Codex.rarity_of_grade(game.pool_top())
# Removed: 	if summon_faces.get_meta("top", -1) == top:
# Removed: 		return
# Removed: 	summon_faces.set_meta("top", top)
# Removed: 	for ch in summon_faces.get_children():
# Removed: 		ch.queue_free()
# Removed: 	var picks: Array = Companions.all.filter(func(c): return c["rarity"] <= top)
# Removed: 	picks.sort_custom(func(a, b): return [b["rarity"], a["id"]] < [a["rarity"], b["id"]])
# Removed: 	for c in picks.slice(0, 5):
# Removed: 		var id: String = c["id"]
# Removed: 		var b := _btn(summon_faces, _comp_short(id), func(): _comp_detail(id))
# Removed: 		b.icon = _comp_face(game, id)
# Removed: 		_tile(b, Vector2(118, 126), 84)
# Removed: 		_tile_look(b, Companions.color(id), true)
# Removed: 		b.add_theme_color_override("icon_normal_color", Color.WHITE)
# Removed: 		_tile_state(b, Companions.rarity_name(id), false, -1.0)
# Removed: 		_pic(b, _role_icon(Companions.ROLES.find(c["role"]), 26), 26).position = Vector2(5, 70)
func _open_summon(s: int) -> void:   # Added: C-40 — 그 종류가 골라진 소환 화면
	_open_page("소환")
	summon_tabs[SUMMON_ORDER.find(s)].pressed.emit()


func _bar(parent: Node) -> Array:   # Added: C-40 — 가운데 글이 있는 막대 [막대, 글]
	var bar := ProgressBar.new()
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


func _spare_h() -> float:   # Added: C-498 — 720x1280 보다 긴 휴대폰(20:9 는 320)에서 남는 높이. 그림을 이만큼 키움
	return clampf(safe_root.size.y - 1256.0, 0.0, 400.0)   # Modified: C-500 — 노치 자리를 뺀 높이 (위아래 여백 24)


func _refresh_summon_faces(s: int) -> void:   # Modified: C-40 — 동료만 → 다섯 종류 모두, 지금 뽑을 수 있는 높은 등급부터 5개
	var top := Codex.rarity_of_grade(game.pool_top())
	var box: HBoxContainer = summon_faces[s]
	var key := int(_spare_h()) * 100 + top * 2 + int(game.wish_covered(s) and not game.first_ten(s))   # Modified: C-498 — 화면 높이가 바뀌면 다시   # Added: C-412 — 확정 줄이 없으면 배너가 더 큼
	# Removed: if box.get_meta("top", -1) == top:
	if box.get_meta("top", -1) == key:   # Modified: C-412
		return
	box.set_meta("top", key)
	for ch in box.get_children():
		ch.queue_free()
	var is_c := s == Companions.SYS
	var picks: Array = (Companions.all if is_c else Codex.list(s)).filter(func(x): return x["rarity"] <= top)
	picks.sort_custom(func(a, b): return [b["rarity"], a["id"]] < [a["rarity"], b["id"]])
	# Removed: for x in picks.slice(0, 5):
		# Removed: _face_tile(box, s, x)   # Modified: C-45
	_summon_banner(box, s, picks.slice(0, 5))   # Modified: C-95


func _summon_banner(box: Node, s: int, picks: Array) -> void:   # Added: C-95 — 작은 칸 다섯 → 월드 배경 위의 큰 그림 (누르면 상세)
	var is_c := s == Companions.SYS
	var pn := Panel.new()
	pn.add_theme_stylebox_override("panel", UiTheme.box(Color("141a3c"), UiTheme.GOLD, 10, 2))
	# Removed: pn.custom_minimum_size = Vector2(0, 208)
	var bh := 396.0 if box.get_meta("top", 0) % 2 == 1 else 352.0   # Modified: C-482 (412, 368) — 1~15픽셀 넘쳐 늘 스크롤 막대가 나오던 것   # Added: C-412 — 아래 빈자리만큼 크게
	if not box.has_meta("top"):   # Added: C-419 — 강화·옵션 탭의 배너까지 커져 [합성]·[분해]가 잘리던 것
		bh = 84.0 if box.get_meta("low", false) else 344.0 + _spare_h() * 0.7   # Modified: C-499 — 긴 휴대폰에서 강화·옵션 탭 아래가 비던 것   # Modified: C-467
	else:
		bh += _spare_h() * 0.8   # Added: C-498 — 긴 휴대폰에서 아래 1/4 이 비던 것
	var low: bool = bh < 200.0   # Added: C-467 — 낮은 그림 줄: 이름 없이 그림만
	# Removed: pn.custom_minimum_size = Vector2(0, 344)
	pn.custom_minimum_size = Vector2(0, bh)   # Modified: C-412   # Modified: C-119 — 208 → 372   # Modified: C-124 — 퀘스트 줄 자리만큼 344
	pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pn.clip_contents = true   # Added: C-119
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
	var pt := Label.new()   # Added: BM — 짧은 천장까지 남은 횟수
	pt.add_to_group("pity")
	pt.set_meta("s", s)
	pt.z_index = 2
	pt.position = Vector2(0, 8)
	pt.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	pt.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pt.add_theme_font_size_override("font_size", 17)
	pt.add_theme_color_override("font_color", UiTheme.GOLD)
	pt.add_theme_constant_override("outline_size", 6)
	pt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pn.add_child(pt)
	pt.visible = box.has_meta("top")   # Added: C-419 — 확정까지 남은 횟수는 소환 화면에서만
	for k in range(picks.size() - 1, -1, -1):   # 가장 좋은 것이 가운데 맨 앞
		var x: Dictionary = picks[k]
		var id: String = x["id"]
		var at: int = [2, 1, 3, 0, 4][k]
		# Removed: var h: float = (196.0 if k == 0 else 168.0) if is_c else (124.0 if k == 0 else 100.0)
		var h: float = (318.0 if k == 0 else 270.0) if is_c else (190.0 if k == 0 else 145.0)   # Modified: C-119   # Modified: C-124 — 낮아진 배너에 맞춤
		h *= minf(bh / 344.0, 1.4)   # Modified: C-498 — 더 커지면 옆 동료를 가림   # Added: C-412
		if low:   # Added: C-467
			h = 76.0 if k == 0 else 66.0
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
		tb.texture_normal = _comp_face(game, id) if is_c and low else UiTheme.icon(Companions.illust(game, id) if is_c else Codex.icon(id), int(h))   # Modified: C-467
		tb.ignore_texture_size = true
		tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tb.pressed.connect(func(): _comp_detail(id) if is_c else _codex_detail(id))
		var nm := Label.new()
		# Removed: nm.text = _comp_short(id) if is_c else str(x["name"])
		nm.text = _comp_short(id) if is_c else _two_line(x["name"])   # Modified: C-119 — 긴 스킬 이름이 서로 붙던 것
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Removed: nm.add_theme_font_size_override("font_size", 14)
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.add_theme_font_size_override("font_size", 17)   # Modified: C-119
		nm.add_theme_constant_override("outline_size", 6)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Removed: var bottom := 200.0 if is_c else 172.0
		var bottom := (334.0 if k == 0 else 322.0) if is_c else (272.0 if k == 0 else 249.0)   # Modified: C-119   # Modified: C-124
		# Removed: for q in [[glow, bottom - h * 0.5 - 80.0, bottom - h * 0.5 + 80.0, 16.0], [tb, bottom - h, bottom, 8.0], [nm, 180.0, 204.0, 0.0]]:   # [그림, 위, 아래, 옆으로 넘치는 폭]
		if low:   # Added: C-467
			bottom = 344.0 - (bh - h) / 2.0
			nm.visible = false
		for q in [[glow, bottom - h * 0.5 - 130.0, bottom - h * 0.5 + 130.0, 50.0], [tb, bottom - h, bottom, 40.0], [nm, 310.0 if is_c else 288.0, 336.0, 0.0]]:   # [그림, 위, 아래, 옆으로 넘치는 폭] (Modified: C-119)
			pn.add_child(q[0])
			# Removed: q[0].anchor_left = at / 5.0
			q[0].anchor_left = 0.03 + at * 0.188   # Modified: C-119 — 양끝이 액자에 잘리지 않게
			# Removed: q[0].anchor_right = (at + 1) / 5.0
			q[0].anchor_right = 0.03 + (at + 1) * 0.188
			q[0].offset_left = -q[3]
			q[0].offset_right = q[3]
			q[0].offset_top = q[1] + bh - 344.0   # Modified: C-412
			q[0].offset_bottom = q[2] + bh - 344.0
		if at == 0 or at == 4:   # Added: C-273 — 양끝 그림이 넓으면 액자에 잘리던 것 → 넘치는 만큼 안쪽으로
			# ponytail: 액자 폭 640 고정 (화면 폭 720 고정이라), 폭이 바뀌면 resized 때 다시 계산
			var over := maxf(0.0, h * tb.texture_normal.get_width() / tb.texture_normal.get_height() / 2.0 + 6.0 - 640.0 * 0.124)
			tb.offset_left += over if at == 0 else -over
			tb.offset_right += over if at == 0 else -over
	if low:   # Added: C-467
		shade.visible = false
	if is_c:   # 전신 그림은 발치까지 어둡게 해야 이름이 읽힘
		grad.offsets = PackedFloat32Array([0.62, 0.9])
		pn.move_child(shade, -1)
	for l in pn.get_children().filter(func(n): return n is Label):   # 이름은 그림에 가리지 않게 맨 위
		pn.move_child(l, -1)
	var rk := Label.new()
	rk.text = Codex.rarities[picks[0]["rarity"]]["name"]
	rk.position = Vector2(14, 4)
	rk.add_theme_font_size_override("font_size", 20 if low else 30)   # Modified: C-467
	rk.add_theme_color_override("font_color", Codex.rarities[picks[0]["rarity"]]["color"].lightened(0.35))
	rk.add_theme_constant_override("outline_size", 10)
	pn.add_child(rk)


func _face_tile(box: Node, s: int, x: Dictionary) -> void:   # Added: C-45 — 등급 색 그림 칸 하나 (누르면 상세)
	var is_c := s == Companions.SYS
	var id: String = x["id"]
	var b := _btn(box, _comp_short(id) if is_c else _two_line(x["name"]), func(): _comp_detail(id) if is_c else _codex_detail(id))
	b.icon = _comp_face(game, id) if is_c else UiTheme.icon(Codex.icon(id), 84)
	_tile(b, Vector2(124, 150), 92 if is_c else 78)
	_tile_look(b, Codex.rarities[x["rarity"]]["color"], true)
	b.add_theme_color_override("icon_normal_color", Color.WHITE)
	# Removed: _tile_state(b, Codex.rarities[x["rarity"]]["name"], false, -1.0)
	_tile_state(b, "", false, -1.0)
	_rar_mark(b, int(x["rarity"]))   # Modified: C-577 — UR·EX 딱지가 SSR 과 같은 노란색이던 것
	if is_c:
		# Removed: _pic(b, _role_icon(Companions.ROLES.find(x["role"]), 26), 26).position = Vector2(5, 74)
		_pic(b, _role_icon(Companions.ROLES.find(x["role"]), 26), 26).position = Vector2(5, 32)   # Modified: C-294 — 별을 오른쪽으로 밀던 역할 그림 → 왼쪽 위



func _build_summon() -> void:
	var v := VBoxContainer.new()
	v.name = "소환"
	tabs.add_child(v)
	# Modified: 시스템별 줄 → 카드형 (아이콘·이름·보유 정보·소환 버튼·소원·소환 레벨·무료 1연을 한 카드에). 이전 줄 방식 코드는 아래 주석 블록에 보존
	next_world_label = Label.new()   # Added: 다음 월드 예고 (성공 방치형 공통 — 자물쇠 + 조건 + 열리는 것)
	next_world_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	next_world_label.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	# Removed: _card(v).add_child(next_world_label)
	var nwc := _card(v)   # Modified: 같은 카드에 몬스터 그림 줄도 넣으려고 변수로
	# Removed: nwc.add_child(next_world_label)
	var nwr := HBoxContainer.new()   # Modified: C-124 — 글과 몬스터 그림을 한 줄로
	nwc.add_child(nwr)
	next_world_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nwr.add_child(next_world_label)
	next_world_mons = HBoxContainer.new()
	next_world_mons.add_theme_constant_override("separation", 6)
	# Removed: nwc.add_child(next_world_mons)
	nwr.add_child(next_world_mons)
	# var cards := HBoxContainer.new()   # Removed
	# var cards := HFlowContainer.new()   # Modified: HBox → HFlow (세로 화면 720 — 넘치면 다음 줄로)   # Removed: G-7
	# cards.alignment = FlowContainer.ALIGNMENT_CENTER   # Removed: G-7
	# cards.add_theme_constant_override("h_separation", 8)   # Removed: G-7
	# cards.add_theme_constant_override("v_separation", 8)   # Removed: G-7
	var cards := VBoxContainer.new()   # Modified: G-7 — 장르 공통 소환 화면: 시스템마다 가로로 꽉 찬 배너 한 줄 (왼쪽 정보, 오른쪽 소환 버튼)
	cards.add_theme_constant_override("separation", 6)
	v.add_child(cards)
# Removed: 	for s in range(Formulas.SYSTEM_COUNT):
# Removed: 		var card := PanelContainer.new()
# Removed: 		# card.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Removed
# Removed: 		# card.custom_minimum_size.x = 206   # Modified: 세로 화면 — 고정 폭 3장씩(3+2). 4장 줄은 칸이 좁아 수량이 줄바꿈되고, 늘이기면 마지막 한 장이 전체 폭으로 퍼짐   # Removed: G-7
# Removed: 		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Modified: G-7 — 배너 줄
# Removed: 		card.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 12, 8))   # Modified: 픽셀 틀
# Removed: 		cards.add_child(card)
# Removed: 		var cv := VBoxContainer.new()
# Removed: 		# card.add_child(cv)   # Removed: G-7
# Removed: 		var chb := HBoxContainer.new()   # Added: G-7 — 왼쪽 정보 | 오른쪽 버튼
		# Removed: card.add_child(chb)
# Removed: 		var cout := VBoxContainer.new()   # Modified: C-19 — 위: 정보+소환 버튼, 아래: 무료 1연·소환 레벨·확정
# Removed: 		card.add_child(cout)
# Removed: 		cout.add_child(chb)
# Removed: 		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# Removed: 		chb.add_child(cv)
# Removed: 		var head := HBoxContainer.new()
# Removed: 		cv.add_child(head)
# Removed: 		var ic := TextureRect.new()   # 시스템 아이콘 (sys_<번호>.png)
# Removed: 		ic.texture = UiTheme.icon("res://assets/icons/sys_%d.png" % s)   # Modified: 그래픽 개편
# Removed: 		ic.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
# Removed: 		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
# Removed: 		head.add_child(ic)
# Removed: 		var nm := Label.new()
# Removed: 		nm.text = PlayerGame.SYSTEM_NAMES[s]
# Removed: 		nm.add_theme_font_size_override("font_size", 20)
# Removed: 		nm.add_theme_color_override("font_color", UiTheme.GOLD)
# Removed: 		head.add_child(nm)
# Removed: 		var l := Label.new()
# Removed: 		l.custom_minimum_size = Vector2(0, 54)
# Removed: 		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# Removed: 		cv.add_child(l)
# Removed: 		summon_rows.append(l)
# Removed: 		var grid := GridContainer.new()
# Removed: 		grid.columns = 2
# Removed: 		# cv.add_child(grid)   # Removed: G-7
# Removed: 		grid.custom_minimum_size.x = 300   # Added: G-7
# Removed: 		chb.add_child(grid)
# Removed: 		for n in [1, 10, 100]:
			# Removed: var gb := _btn(grid, "%d회" % n, func(): _show_summon(game.summon(s, n)))
# Removed: 			var gb := _btn(grid, "%d회\n다이아 %s" % [n, NumFmt.korean(float(n * PlayerGame.PULL_GEMS))], func(): _show_summon(game.summon(s, n)))   # Modified: 루프 67회차 — 버튼에 비용 (장르 공통)
# Removed: 			gb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# Removed: 			pull_btns.append([gb, n])   # Added: C-30
		# Removed: var mb := _btn(grid, "최대", func(): _show_summon_all_one(s))
# Removed: 		var mb := _btn(grid, "최대", func(): _show_summon_all_one(s))   # Modified: 루프 67회차
# Removed: 		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: 소원·소환 레벨·무료 1연 버튼은 시스템 페이지(_build_system_pages)로 이동
# Removed: 		var ex := HBoxContainer.new()   # Added: C-19 — 시스템 화면에서 옮겨 옴 (소환에 관한 것은 소환 화면 한 곳에)
# Removed: 		cout.add_child(ex)
# Removed: 		ad_free_buttons.append(_btn(ex, "무료 1연", func(): _show_summon(Ads.free_pull(game, s))))
# Removed: 		sumlv_btns.append(_btn(ex, "", func():
# Removed: 			var n0: int = game.item_tickets.size()
# Removed: 			var lv0: int = int(game.sumlv[s])
# Removed: 			game.sumlv_up(s)
# Removed: 			if int(game.sumlv[s]) > lv0 and int(game.sumlv[s]) % Items.TICKET_EVERY == 0 and not Items.SYS.has(s):
				# Removed: battle_view.flash("소환 Lv%d 보상 — 다이아 %s!" % [int(game.sumlv[s]), NumFmt.korean(Items.sumlv_gems(int(game.sumlv[s])))])
# Removed: 				battle_view.flash("소환 Lv%d   다이아 +%s" % [int(game.sumlv[s]), NumFmt.korean(Items.sumlv_gems(int(game.sumlv[s])))])   # Modified: C-24 — 글 줄임
# Removed: 			if game.item_tickets.size() > n0:
# Removed: 				var t: Array = game.item_tickets[-1]
# Removed: 				battle_view.flash("%s 종류 %s 획득!" % [PlayerGame.SYSTEM_NAMES[s], "선택권" if t[2] else "랜덤권"])
# Removed: 			_refresh()))
# Removed: 		sumlv_btns[-1].size_flags_horizontal = Control.SIZE_EXPAND_FILL
# Removed: 		wish_btns.append(_btn(ex, "", func(): game.wish_cycle(s); _refresh()))
	# Removed(보존): 이전 시스템별 줄 / 소원 줄 / 소환 레벨 줄 / 무료 1연 줄 레이아웃 → 위 카드로 대체
# Removed: 	cards.move_child(cards.get_child(Companions.SYS), 0)   # Added: C-25 — 핵심 뽑기인 동료를 맨 위로, 지금 나오는 가장 높은 등급의 얼굴 띠
# Removed: 	summon_faces = HBoxContainer.new()
# Removed: 	summon_faces.alignment = BoxContainer.ALIGNMENT_CENTER
# Removed: 	summon_faces.add_theme_constant_override("separation", 8)
# Removed: 	var sf_box: Node = cards.get_child(0).get_child(0)
# Removed: 	sf_box.add_child(summon_faces)
# Removed: 	sf_box.move_child(summon_faces, 0)
	# Modified: C-40 — 카드 다섯 장이 세로로 쌓여 종류마다 버튼이 일곱 개이던 것 → 위에서 종류를 고르고 배너 하나를 크게 (장르 공통)
	Codex._ensure()
	Companions._ensure()
	var seg := _segments(cards, SUMMON_ORDER.map(func(k): return PlayerGame.SYSTEM_NAMES[k]))
	summon_tabs = seg[0]
	for s in range(Formulas.SYSTEM_COUNT):
		var tb: Button = summon_tabs[SUMMON_ORDER.find(s)]
		# Removed: tb.icon = UiTheme.icon("res://assets/icons/sys_%d.png" % s, 28)
		tb.icon = UiTheme.icon("res://assets/icons/sys_%d.png" % s, 28)
		tb.pressed.connect(func(): ad_system = s)   # Added: C-52
		tb.custom_minimum_size.y = 52
		var dot := Panel.new()
		dot.add_theme_stylebox_override("panel", UiTheme.dot_box())   # Modified: C-427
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
		var l := Label.new()
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(l)
		# Removed: summon_rows.append(l)
		summon_rows.append(l)
		l.visible = false   # Modified: C-95 — "최고 UR · 동료 35/40명" 은 동료·도감 화면에 있음
		var parts: Array = []
		for k in range(2):   # 소환 레벨 줄, 확정 줄
			var hb := HBoxContainer.new()
			hb.add_theme_constant_override("separation", 10)
			cv.add_child(hb)
			var t := Label.new()
			t.custom_minimum_size.x = 116
			t.add_theme_color_override("font_color", UiTheme.GOLD)
			# Removed: hb.add_child(t)
			var tv := VBoxContainer.new()   # Modified: C-254 — 소환 레벨이 무엇을 올리는지 어디에도 없던 것 → 레벨 아래에 추가 소환 비율
			tv.alignment = BoxContainer.ALIGNMENT_CENTER
			tv.add_theme_constant_override("separation", -4)
			hb.add_child(tv)
			tv.add_child(t)
			if k == 0:
				var ex := Label.new()
				ex.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (15)
				ex.add_theme_color_override("font_color", Color("7dff8a"))
				tv.add_child(ex)
				sumlv_ex.append(ex)
			parts.append_array(_bar(hb) + [t])
			# Removed: if k == 0:   # Added: C-374
			if k == 0:   # Added: P-15 — 다음 다이아 보상이 몇 레벨인지 막대 오른쪽 끝에
				var nr := HBoxContainer.new()
				nr.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 6)
				nr.grow_horizontal = Control.GROW_DIRECTION_BEGIN
				nr.grow_vertical = Control.GROW_DIRECTION_BOTH
				nr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				nr.add_theme_constant_override("separation", 2)
				# Removed: parts[0].add_child(nr)
				hb.add_child(nr)   # Modified: C-489 — 막대가 많이 차면 글이 금색 위에 겹치던 것 → 막대와 단추 사이
				nr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				for q in range(3):   # Lv 5, 다이아, 500
					var nx: Control = TextureRect.new() if q == 1 else Label.new()
					if q == 1:
						nx.texture = UiTheme.icon("res://assets/icons/cur_gem.png", 18)
						nx.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
					else:
						nx.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
						nx.add_theme_constant_override("outline_size", 5)
					nx.mouse_filter = Control.MOUSE_FILTER_IGNORE
					nr.add_child(nx)
				parts[0].set_meta("next", nr)
				# Removed: parts[1].offset_right = -96   # Added: C-466 — 숫자가 길어지면 다음 보상 글과 겹치던 것
			if false:   # Modified: C-400 — 소환 레벨은 조각이 아니라 소환 횟수로 오름 / C-374 — [강화] 탭의 각성과 같은 조각을 쓰는데 그냥 진행도처럼 보이던 것
				var fp := _pic(parts[0], UiTheme.icon("res://assets/icons/sys_%d.png" % s, 28), 28)
				fp.position = Vector2(8, 1)
			var b := _btn(hb, "레벨 업" if k == 0 else "등급 변경", (func():
				var n0: int = game.item_tickets.size()
				var lv0: int = int(game.sumlv[s])
				# Removed: game.sumlv_up(s)
				if game.sumlv_up(s):   # Modified: C-254 — 눌러도 소리도 반응도 없던 것
					_sfx("enhance")
					# Removed: _boost(sumlv_btns[s].get_parent(), "추가 소환 +%.1f%%" % (game.sumlv_bonus(s) * 100.0))
					_boost(sumlv_btns[s].get_parent(), "+1")   # Modified: C-317 — 막대 숫자와 겹치던 긴 글 (비율은 레벨 아래에 있음)
				# Removed: if int(game.sumlv[s]) > lv0 and int(game.sumlv[s]) % Items.TICKET_EVERY == 0 and not Items.SYS.has(s):
					# Removed: battle_view.flash("소환 Lv%d   다이아 +%s" % [int(game.sumlv[s]), NumFmt.korean(Items.sumlv_gems(int(game.sumlv[s])))])
				# Removed: if game.item_tickets.size() > n0:
					# Removed: var tk: Array = game.item_tickets[-1]
					# Removed: battle_view.flash("%s 종류 %s 획득!" % [PlayerGame.SYSTEM_NAMES[s], "선택권" if tk[2] else "랜덤권"])
				if int(game.sumlv[s]) > lv0 and int(game.sumlv[s]) % Items.TICKET_EVERY == 0 and not Items.SYS.has(s):   # Modified: C-130 — 글 → 보상 창
					_gain_popup("소환 Lv%d" % int(game.sumlv[s]), [[["cur_gem"], Items.sumlv_gems(int(game.sumlv[s]))]])
				if game.item_tickets.size() > n0:
					_gain_popup("소환 Lv%d" % int(game.sumlv[s]), [[["sys_%d" % s], "선택권" if game.item_tickets[-1][2] else "랜덤권", Codex.rarity_of_grade(int(game.item_tickets[-1][1]))]])   # Modified: C-576
				_refresh()) if k == 0 else (func(): game.wish_cycle(s); _refresh()))
			b.custom_minimum_size = Vector2(120, 48)
			(sumlv_btns if k == 0 else wish_btns).append(b)
		summon_bars.append(parts + [dot])
		var pr := HBoxContainer.new()
		pr.add_theme_constant_override("separation", 8)
		cv.add_child(pr)
		ad_free_buttons.append(_btn(pr, "", func():   # 무료가 있으면 무료 1회, 다 쓰면 다이아 1회
			# Removed: _show_summon(Ads.free_pull(game, s) if Ads.free_pull_ready(game, s) else game.summon(s, 1))))
			var fs := range(Formulas.SYSTEM_COUNT).filter(func(k): return Ads.free_pull_ready(game, k))   # Added: C-385 — 매일 다섯 탭을 돌며 하나씩 받던 무료 소환 → 한 번에
			if fs.size() > 1 and fs.has(s):
				_show_summon_all(SUMMON_ORDER.filter(func(k): return fs.has(k)).map(func(k): return Ads.free_pull(game, k)))
				return
			_show_summon(Ads.free_pull(game, s) if fs.has(s) else game.summon(s, 1))))
		for n in [10, 100]:
			# Removed: var gb := _btn(pr, "%d회\n다이아 %s" % [n, NumFmt.korean(float(n * PlayerGame.PULL_GEMS))], func(): _show_summon(game.summon(s, n)))
			var gb := _btn(pr, "%d회\n%s" % [n, NumFmt.korean(float(n * PlayerGame.PULL_GEMS))], func(): _show_summon(game.summon(s, n)))   # Modified: C-215 — 값은 글 대신 다이아 그림
			gb.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26)
			# Removed: pull_btns.append([gb, n])
			pull_btns.append([gb, n, s])   # Modified: C-245 — 종류 추가
		# Removed: _btn(pr, "최대", func(): _show_summon_all_one(s))
		pull_btns.append([_btn(pr, "최대", func(): _show_summon_all_one(s)), 1, s])   # Modified: C-245 — 다이아가 없으면 옆 단추들처럼 꺼짐
		pull_btns[-1][0].set_meta("all", "최대\n")   # Added: C-264
		for b in pr.get_children():
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.y = 68
	v.move_child(nwc.get_parent(), cards.get_index())   # Added: C-19 — 다음 월드 예고가 소환 카드를 밀어내던 것 → 카드 아래로
	# Removed: var adrow2 := HFlowContainer.new()
	var adt := Label.new()   # Modified: C-30 — "[광고] …(긴 설명) n회 남음" 글 버튼 → 그림 칸
	adt.text = "광고 보상"
	adt.add_theme_color_override("font_color", UiTheme.GOLD)
	adt.add_theme_font_size_override("font_size", 18)
	v.add_child(adt)
	ad_buttons["head"] = adt   # Added: C-75
	var adrow2 := GridContainer.new()
	# Removed: adrow2.columns = 3
	adrow2.columns = 2   # Modified: C-75
	v.add_child(adrow2)
	# Removed: for k in Ads.SURFACES:
	for k in ["gold", "atk", "gem", "summon"]:   # Modified: C-75 — 9칸 → 4칸 (다이아 셋은 하나로, 출석·던전·탑·원정 광고는 그 화면에 이미 있음)
		# Removed: ad_buttons[k] = _btn(adrow2, "", func(): _claim("광고 보상", func(): Ads.watch(game, k, ad_system)))   # Modified: C-30
		ad_buttons[k] = _btn(adrow2, "", func():   # Modified: C-75
			if k == "summon":   # 뽑은 것이 아무 데도 안 보이던 것
				if Ads.watch(game, k, ad_system):
					_show_summon(Ads.last_pull)
			else:
				_claim("광고 보상", func(): Ads.watch(game, Ads.gem_key(game) if k == "gem" else k, ad_system)))
		var ab: Button = ad_buttons[k]
		# Removed: ab.icon = UiTheme.icon("res://assets/icons/%s.png" % AD_LOOK[k][1], 36)
		ab.icon = UiTheme.icon("res://assets/icons/%s.png" % AD_LOOK["gem_box" if k == "gem" else k][1], 36)   # Modified: C-75
		ab.custom_minimum_size.y = 60
		ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (15)
		ab.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))
	# Removed: ad_sys_pick = OptionButton.new()
	# Removed: ad_sys_pick.custom_minimum_size.y = BTN_MIN_H   # Added: UI-5 — 고르기 칸도 누르기 쉬운 높이
	# Removed: for nm in PlayerGame.SYSTEM_NAMES:
		# Removed: ad_sys_pick.add_item(nm)
	# Removed: ad_sys_pick.item_selected.connect(func(i): ad_system = i)
	# Removed: adrow2.add_child(ad_sys_pick)
	var tkrow := HBoxContainer.new()   # Modified: C-30 — 시스템 고르기는 그것을 쓰는 선택권 옆에
	# Removed: v.add_child(tkrow)
	v.add_child(tkrow)
	tkrow.add_theme_constant_override("separation", 10)
	var tkl := Label.new()   # Added: C-52
	tkl.text = "등급 선택권"
	tkl.custom_minimum_size.x = 116
	tkl.add_theme_color_override("font_color", UiTheme.GOLD)
	tkrow.add_child(tkl)
	mile_bar = _bar(tkrow)
	# Removed: tkrow.add_child(ad_sys_pick)
	# Removed: ticket_btn = _btn(v, "", func(): game.use_grade_ticket(ad_system); _refresh())
	ticket_btn = _btn(tkrow, "", func():   # Modified: 루프 20회차 — 받은 아이템을 결과 창으로
		# Removed: if game.use_grade_ticket(ad_system):
		# Removed: _sfx("summon")
		# Removed: _summon_popup(game.last_ticket)
		_use_ticket(ad_system))   # Modified: C-295   # Added: 등급 선택권 (위 드롭다운의 시스템)
	# Removed: _btn(v, "다이아 전부 5종 균등 최대 소환", func(): _show_summon_all(game.summon_all_max()))
	# Removed: ticket_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ticket_btn.custom_minimum_size = Vector2(120, 48)   # Modified: C-52
	var allrow := HBoxContainer.new()
	v.add_child(allrow)
	# Removed: _btn(allrow, "5종 균등 소환", func(): _show_summon_all(game.summon_all_max())).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Removed: _btn(allrow, "5종 균등 소환", _ask_summon_five).size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Modified: C-229 — 묻지 않고 다이아를 다 쓰던 것
	pull_btns.append([_btn(allrow, "5종 균등 소환", _ask_summon_five), 1, 0])   # Modified: C-245
	pull_btns[-1][0].set_meta("all", "5종 균등 소환  ")   # Added: C-264 — 다이아를 모두 쓰는 단추에는 횟수를 보여 줌
	pull_btns[-1][0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Removed: _btn(v, "★5까지 (5종 모두)", func(): _star5_all())   # Added: 최고 등급이 ★5가 될 때까지 (10 문서 5장)
	# Removed: _btn(allrow, "5종 ★5까지", func(): _star5_all()).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summon_result = Label.new()
	summon_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(summon_result)
	var rates := Label.new()
	rates.name = "rates"
	# Removed: v.add_child(rates)
	v.add_child(rates)
	rates.visible = false   # Added: C-52 — 화면 맨 아래 글 → [확률] 창
	_btn(allrow, "확률", _odds_popup).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn(allrow, "기록", _pull_log_popup).size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Added: C-532
	summon_result.visible = false   # Added: C-52 — 맨 아래에 찍혀 안 보이던 결과 글 → 알림·창
	v.move_child(tkrow, cards.get_index() + 1)
	v.move_child(allrow, cards.get_index() + 2)


func _show_summon_all_one(s: int) -> void:   # Added: 카드의 최대 버튼
	var n := int(game.gems / PlayerGame.PULL_GEMS)
	if n < SUMMON_CONFIRM_N:   # Added: 루프 14회차 — 장르 공통: 큰 소비는 확인 창 (실수로 다이아 전부 소모 방지)
		_show_summon(game.summon_max(s))
		return
	_ask_spend("%s 소환" % PlayerGame.SYSTEM_NAMES[s], n, func(): _show_summon(game.summon_max(s)))   # Modified: C-229 — 확인 창을 5종 균등 소환과 함께 씀
	# Removed: var dlg := ConfirmationDialog.new()
	# Removed: dlg.title = "소환 확인"
	# Removed: # Removed: dlg.dialog_text = "%s 소환 %s회 — 다이아 %s개를 모두 씁니다.\n계속할까요?" % [PlayerGame.SYSTEM_NAMES[s], NumFmt.korean(n), NumFmt.korean(n * PlayerGame.PULL_GEMS)]
	# Removed: dlg.dialog_text = "%s 소환 %s회\n다이아 %s개를 모두 사용합니다." % [PlayerGame.SYSTEM_NAMES[s], NumFmt.korean(n), NumFmt.korean(n * PlayerGame.PULL_GEMS)]   # Modified: C-24 — 글 줄임
	# Removed: dlg.ok_button_text = "소환"
	# Removed: dlg.cancel_button_text = "취소"
	# Removed: dlg.confirmed.connect(func(): _show_summon(game.summon_max(s)))
	# Removed: dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	# Removed: add_child(dlg)
	# Removed: dlg.popup_centered()


func _ask_summon_five() -> void:   # Added: C-229
	var n := int(game.gems / PlayerGame.PULL_GEMS)
	if n < 1:
		battle_view.flash("다이아가 부족합니다")
	elif n < SUMMON_CONFIRM_N:
		_show_summon_all(game.summon_all_max())
	else:
		_ask_spend("5종 균등 소환", n, func(): _show_summon_all(game.summon_all_max()))


func _ask_spend(what: String, n: int, go: Callable) -> void:   # Added: C-229 — 다이아를 모두 쓰기 전에 확인
	var dlg := ConfirmationDialog.new()
	# Removed: dlg.title = "소환 확인"
	dlg.title = what   # Modified: C-306
	# Removed: dlg.dialog_text = "%s %s회\n다이아 %s개를 모두 사용합니다." % [what, NumFmt.korean(n), NumFmt.korean(n * PlayerGame.PULL_GEMS)]
	var l := Label.new()   # Modified: C-306 — 작은 창의 긴 문장 → 큰 횟수와 버튼의 다이아 값
	l.text = "%s회" % NumFmt.korean(n)
	l.custom_minimum_size = Vector2(380, 96)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 40)
	dlg.add_child(l)
	# Removed: dlg.ok_button_text = "소환"
	dlg.ok_button_text = "소환  %s" % NumFmt.korean(n * PlayerGame.PULL_GEMS)   # Modified: C-306
	dlg.get_ok_button().icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26)   # Added: C-306
	_mid_icon(dlg.get_ok_button())   # Added: C-370
	dlg.cancel_button_text = "취소"
	dlg.confirmed.connect(go)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


const SUMMON_CONFIRM_N := 100   # Added: 이 횟수 이상이면 최대 소환 전에 확인


func _star5_all() -> void:
	var lines: Array = []
	var short := 0.0
	for s in range(Formulas.SYSTEM_COUNT):
		var r := game.summon_star5(s)
		if r.has("short"):
			short += r["short"]
		elif r.has("n"):
			lines.append(_summon_text(r))
	if short > 0.0:
		# Removed: lines.append("다이아가 %s개 부족합니다. 상점의 다이아 패키지를 확인하세요." % NumFmt.korean(short))   # Modified: V₩ 표기 삭제
		lines.append("다이아가 %s개 부족합니다." % NumFmt.korean(short))   # Modified: V₩ 표기 삭제   # Modified: C-24 — 글 줄임
	summon_result.text = "\n".join(lines) if lines.size() > 0 else "이미 모두 ★5입니다."
	_refresh()


func _got_state(b: Button, is_c: bool, id: String, tag: String, later := 0.0) -> void:   # Added: C-448 — 소환 결과 칸: 겹친 카드가 다음 강화를 얼마나 채웠는지 (later = 이 칸 뒤에 나온 같은 카드 수)
	var have := maxf((Companions.shards(game, id) if is_c else Codex.shards(game, id)) - later, 0.0)
	var need := maxf(Companions.star_need(game, id) if is_c else Codex.need(game, id), 1.0)
	_tile_state(b, tag, have >= need, have / need)


func _star_btn(v: Control, sys: Array, cells: Array) -> void:   # Added: C-449 — 소환 결과에서 바로 별 강화 (종류마다 제 화면에 가서 누르던 것). cells = [칸, 동료인지, id]
	var n := 0
	for s in sys:
		n += (Companions.all if s == Companions.SYS else Codex.list(s)).filter(func(x): return Companions.owned(game, x["id"]) and Companions.shards(game, x["id"]) >= Companions.star_need(game, x["id"]) if s == Companions.SYS else Codex.can_up(game, x["id"])).size()
	if n == 0:
		return
	var b := _btn(v, "별 강화 %d" % n, func(): pass)
	b.custom_minimum_size = Vector2(220, 56)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 23)
	_cp_btn(b, func():   # Modified: C-450 — 오른 전투력을 적는 부분은 _cp_btn 으로
		for s in sys:
			if s != Companions.SYS:
				Codex.upgrade_all(game, s)
				continue
			for c in Companions.all:
				while Companions.star_up(game, c["id"]):
					pass
		for c in cells:
			_got_state(c[0], c[1], c[2], (c[0].get_node("tag") as Label).text))


func _cp_btn(b: Button, go: Callable) -> void:   # Added: C-450 — 누르면 go 를 하고 단추 자리에 오른 전투력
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
	# Removed: summon_result.text = _summon_text(r) if not r.is_empty() else "다이아가 부족합니다."
	if r.is_empty():   # Modified: C-52
		battle_view.flash("다이아가 부족합니다")
	if not r.is_empty():
		_sfx("summon")   # Added
		_summon_popup(r)   # Added: 소환 결과 창
	_refresh()


# Added: 소환 결과 창 — 등급별 장수를 등급 색 카드로, 이번 최고 등급은 크게 + 테두리 강조 (보편적인 가챠 결과 화면)
const GRADE_COLORS := [Color("9aa0a6"), Color("6ccf6c"), Color("4aa3ff"), Color("b36bff"), Color("ffb02e"), Color("ff5c5c"), Color("ff7ad9"), Color("ff3fb0"),
		Color("5ef0ff"), Color("00d0ff"), Color("ffe14d"), Color("fff07a"), Color("ffffff"), Color("e0e0ff"), Color("c8a2ff")]


# Added: 월드 개방 신규 캐릭터 공개 — 이번 월드에서 새로 열린 등급의 시스템별 이름 5종을 카드로, [소환하러 가기]
func _world_view(world: int) -> void:   # Added: C-334 — 도감에서 누른 월드
	var dlg := AcceptDialog.new()
	dlg.title = "월드 %d  %s" % [world, WorldData.world_name(world)]
	dlg.ok_button_text = "닫기"
	var vb := VBoxContainer.new()
	dlg.add_child(vb)
	var bg := UiTheme.backdrop(world)
	# Removed: var pics: Array = BattleView.world_mons(world).map(func(m): return [UiTheme.sprite("mon_%s_%d" % [m, world]), BattleView.MON_NAMES.get(m, m)])
	var pics: Array = BattleView.world_mons(world).map(func(m): return [UiTheme.sprite("mon_%s_%d" % [m, world]), BattleView.mon_name(m, world)])   # Modified: C-394
	var boss := [UiTheme.sprite("boss_%d" % world), WorldData.boss_name(world * Formulas.STAGES)]
	# Removed: _pop_scene(vb, Vector2(620, 520), func(ci: Control, sz: Vector2):
	_pop_scene(vb, Vector2(620, 600), func(ci: Control, sz: Vector2):   # Modified: C-575 — 이름 아래 레벨과 처치 수
		var t := Time.get_ticks_msec() / 1000.0
		var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
		ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.85), bs), false)
		_world_mon(ci, boss, Vector2(sz.x * 0.5, 280), Vector2(330, 260), t, 26, UiTheme.GOLD, world * 4 - 1)
		for i in range(3):
			_world_mon(ci, pics[i], Vector2(sz.x * (0.18 + 0.32 * i), 514), Vector2(150, 120), t + i + 1.0, 20, Color.WHITE, world * 4 - 4 + i)
		ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0))
	add_child(dlg)
	dlg.popup_centered()
	dlg.visibility_changed.connect(func():
		if not dlg.visible:
			dlg.queue_free())


func _world_mon(ci: CanvasItem, m: Array, foot: Vector2, box: Vector2, t: float, fs: int, col: Color, mi: int) -> void:   # Added: C-334 — 발밑에 이름   # Modified: C-575 — mi 도감 번호
	var tx: Texture2D = m[0]
	var d := tx.get_size() * minf(box.x / tx.get_width(), box.y / tx.get_height())
	d.y *= 1.0 + 0.02 * sin(t * 2.4)
	ci.draw_texture_rect(tx, Rect2(foot - Vector2(d.x / 2.0, d.y), Vector2(-d.x, d.y)), false)
	var w := get_theme_default_font().get_string_size(m[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_pic_text(ci, foot + Vector2(-w / 2.0, fs + 6.0), m[1], fs, col)
	var ml := Codex.mon_lv(game, mi)   # Added: C-575
	var mn := Codex.mon_need(mi, ml)
	var mt := "Lv %d   %s" % [ml, "최대" if mn == 0 else "%d / %d" % [game.mon_kills[mi], mn]]
	var bar := Rect2(foot + Vector2(-84, fs + 14.0), Vector2(168, 26))
	ci.draw_rect(bar, Color(0.05, 0.06, 0.14, 0.9))
	ci.draw_rect(Rect2(bar.position, Vector2(bar.size.x * (1.0 if mn == 0 else clampf(float(game.mon_kills[mi]) / mn, 0.0, 1.0)), bar.size.y)), Color("c98a1e"))
	ci.draw_rect(bar, UiTheme.GOLD, false, 1.0)
	_pic_text(ci, bar.position + Vector2((bar.size.x - get_theme_default_font().get_string_size(mt, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x) / 2.0, 19), mt, 17, Color.WHITE)


func _world_reveal(world: int) -> AcceptDialog:
	var k := Formulas.max_grade(world)
	var cr := Codex.rarity_of_grade(k)
	var fresh := world < 2 or Codex.rarity_of_grade(Formulas.max_grade(world - 1)) != cr   # Added: C-88 — 앞 월드와 같은 등급이면 새 카드가 아님 (월드 3 에서 월드 2 와 같은 아홉 장을 또 보여 주던 것)
	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "월드 %d 개방 — 소환 최고 [%s] 등급!" % [world, _gname(k)]   # Modified: 루프 18회차 — N~EX 이름
	# Removed: dlg.title = "월드 %d 개방!  [%s] 등급 등장" % [world, _gname(k)]   # Modified: 루프 18회차 — N~EX 이름   # Modified: C-24 — 글 줄임
	dlg.title = "월드 %d 개방!  %s 등급 등장" % [world, _gname(k)]   # Modified: C-254 — 대괄호 뺌
	dlg.ok_button_text = "소환"   # Modified: C-546
	if not fresh:   # Added: C-88
		dlg.title = "월드 %d 개방!" % world
		dlg.ok_button_text = "확인"
	var rvb := VBoxContainer.new()   # Added: 위에 월드 그림 띠(하늘 + 보스 + 이름), 아래에 등급 카드 줄
	dlg.add_child(rvb)
	var sky := TextureRect.new()
	# Removed: sky.texture = load("res://assets/pixel/sky_%d.png" % world) / sky.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sky.texture = UiTheme.backdrop(world)   # Modified: 그래픽 개편 — 매끈한 그림
	sky.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Removed: sky.stretch_mode = TextureRect.STRETCH_SCALE
	sky.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED   # Modified: C-88 — 눌려 보이던 것
	sky.clip_contents = true
	# Removed: sky.custom_minimum_size = Vector2(0, 120)
	sky.custom_minimum_size = Vector2(660, 170 if fresh else 270)   # Modified: C-88
	rvb.add_child(sky)
	var bimg := TextureRect.new()
	# Removed: bimg.texture = load("res://assets/pixel/boss_%d.png" % world) / bimg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bimg.texture = UiTheme.sprite("boss_%d" % world)   # Modified: 그래픽 개편 — 매끈한 그림
	bimg.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
	bimg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bimg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bimg.flip_h = true   # 전투 화면처럼 왼쪽(이름 쪽)을 봄
	bimg.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	bimg.offset_left = -190 if fresh else -290   # Modified: C-88
	bimg.offset_top = 8
	bimg.offset_bottom = -4
	bimg.offset_right = -20
	sky.add_child(bimg)
	var wl := Label.new()
	wl.text = WorldData.world_name(world)
	wl.position = Vector2(20, 16)   # Modified: C-88 — 이름과 몬스터가 겹치던 것
	wl.add_theme_font_size_override("font_size", 30)
	wl.add_theme_color_override("font_color", Color.WHITE)
	wl.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.08))
	wl.add_theme_constant_override("outline_size", 8)
	sky.add_child(wl)
	var rmr := HBoxContainer.new()   # Added: 이 월드에서 만날 몬스터 3종 (이름 아래)
	rmr.position = Vector2(20, 84 if fresh else 164)   # Modified: C-88
	rmr.add_theme_constant_override("separation", 6)
	sky.add_child(rmr)
	for mn in BattleView.world_mons(world):
		var rmt := TextureRect.new()
		# Removed: rmt.texture = load("res://assets/pixel/mon_%s_%d.png" % [mn, world]) / rmt.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rmt.texture = UiTheme.sprite("mon_%s_%d" % [mn, world])   # Modified: 그래픽 개편 — 매끈한 그림
		rmt.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
		rmt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rmt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rmt.flip_h = true
		rmt.custom_minimum_size = Vector2(76, 76) if fresh else Vector2(96, 96)   # Modified: C-88
		# Removed: rmt.tooltip_text = BattleView.MON_NAMES.get(mn, mn)   # Added: 마우스를 올리면 몬스터 이름
		rmt.tooltip_text = BattleView.mon_name(mn, world)   # Added: 마우스를 올리면 몬스터 이름   # Modified: C-394
		rmt.mouse_filter = Control.MOUSE_FILTER_PASS   # Added: 툴팁이 뜨게
		rmr.add_child(rmt)
	# var row := HBoxContainer.new()   # Removed
	var row := HFlowContainer.new()   # Modified: HBox → HFlow (세로 화면 — 시스템 카드 5장이 창 밖으로 잘리던 것, 넘치면 다음 줄)
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.custom_minimum_size.x = 660   # Added: 흐름 줄은 최소 폭이 없어 창이 카드 한 장 폭으로 쪼그라듦 — 세로 화면 폭에 맞춰 고정 (3+2장)
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 6)
	rvb.add_child(row)   # Modified: dlg → rvb (그림 띠 아래)
# Removed: 	for s in range(Formulas.SYSTEM_COUNT):
# Removed: 		var pc := PanelContainer.new()
# Removed: 		var st := UiTheme.tex("card_white", 8, 6)
# Removed: 		st.modulate_color = GRADE_COLORS[k].darkened(0.35)
# Removed: 		pc.add_theme_stylebox_override("panel", st)
# Removed: 		pc.custom_minimum_size = Vector2(212, 150)   # Modified: C-15 — 150 → 212, 4장+1장으로 남던 것을 3장+2장으로
# Removed: 		row.add_child(pc)
# Removed: 		var cv := VBoxContainer.new()
# Removed: 		pc.add_child(cv)
# Removed: 		var ic := TextureRect.new()
# Removed: 		ic.texture = UiTheme.icon("res://assets/icons/sys_%d.png" % s)   # Modified: 그래픽 개편
# Removed: 		ic.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
# Removed: 		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
# Removed: 		cv.add_child(ic)
# Removed: 		var cr := Codex.rarity_of_grade(k)   # Added: 장비·유물은 도감 등급 — 새 등급이 열릴 때만 그 아이템들
# Removed: 		if s == Companions.SYS:   # Added: 동료 — 이 등급 동료 얼굴
# Removed: 			var crow := HFlowContainer.new()
# Removed: 			crow.alignment = FlowContainer.ALIGNMENT_CENTER
# Removed: 			cv.add_child(crow)
# Removed: 			for cc in Companions.all:
# Removed: 				if cc["rarity"] == cr:
# Removed: 					var cft := TextureRect.new()
# Removed: 					cft.texture = _comp_face(game, cc["id"])
# Removed: 					cft.custom_minimum_size = Vector2(36, 32)
# Removed: 					cft.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
# Removed: 					cft.tooltip_text = cc["name"]
# Removed: 					cft.mouse_filter = Control.MOUSE_FILTER_PASS
# Removed: 					crow.add_child(cft)
# Removed: 		elif Codex.SYS.has(s):
# Removed: 			var irow2 := HFlowContainer.new()
# Removed: 			irow2.alignment = FlowContainer.ALIGNMENT_CENTER
# Removed: 			cv.add_child(irow2)
# Removed: 			for cit in Codex.list(s):
# Removed: 				if cit["rarity"] == cr:
# Removed: 					var ct := TextureRect.new()
# Removed: 					ct.texture = UiTheme.icon(Codex.icon(cit["id"]))   # Modified: 그래픽 개편
# Removed: 					ct.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
# Removed: 					ct.tooltip_text = cit["name"]
# Removed: 					ct.mouse_filter = Control.MOUSE_FILTER_PASS
# Removed: 					irow2.add_child(ct)
		# Removed: if Items.SLOTS.has(s):
# Removed: 		elif Items.SYS.has(s):   # Modified: 동료·펫만 / Added: 새로 열린 5종의 실제 그림 (등급 단계 테두리)
# Removed: 			var irow := HBoxContainer.new()
# Removed: 			irow.alignment = BoxContainer.ALIGNMENT_CENTER
# Removed: 			irow.add_theme_constant_override("separation", 1)
# Removed: 			cv.add_child(irow)
# Removed: 			for v in range(Items.VARIANTS):
# Removed: 				var it := TextureRect.new()
# Removed: 				it.texture = UiTheme.icon(Items.icon(s, k, v))   # Modified: 그래픽 개편
# Removed: 				it.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
# Removed: 				it.tooltip_text = Items.name_of(s, k, v)
# Removed: 				irow.add_child(it)
# Removed: 		var l := Label.new()
# Removed: 		l.text = "NEW %s\n%s" % [PlayerGame.SYSTEM_NAMES[s], "\n".join(Roster.names(s, k))]
# Removed: 		if Codex.SYS.has(s) or s == Companions.SYS:   # Added: 장비·유물·동료 — 도감 등급 안내
			# Removed: l.text = "%s\n%s 등급 %s" % [PlayerGame.SYSTEM_NAMES[s], Codex.rarities[cr]["name"], "개방!" if int(Codex.rarities[cr]["min_grade"]) == k else "확률 상승"]
# Removed: 			l.text = PlayerGame.SYSTEM_NAMES[s]   # Modified: C-32 — 등급은 창 제목에 있음 (같은 글이 다섯 번 나오던 것)
# Removed: 		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# Removed: 		l.add_theme_font_size_override("font_size", 14)   # Modified: 출시 폴리싱 — 13 → 14
# Removed: 		l.add_theme_color_override("font_color", Color.WHITE)
# Removed: 		cv.add_child(l)
	# Modified: C-45 — 작은 그림이 흩어진 자주색 카드 다섯 장 → 새 동료 다섯을 크게, 나머지는 종류마다 하나씩
	for x in Companions.all.filter(func(q): return q["rarity"] == cr).slice(0, 5):
		_face_tile(row, Companions.SYS, x)
	for s in [0, 1, 3, 4]:
		var xs: Array = Codex.list(s).filter(func(q): return q["rarity"] == cr)
		if not xs.is_empty():
			_face_tile(row, s, xs[0])
	for b in row.get_children():   # 창 위에 상세 창이 겹치지 않게 보기만
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.visible = fresh   # Added: C-88
	dlg.confirmed.connect(func(): if fresh: _open_page("소환"))   # Modified: C-88
	if WorldOpen.active(game):   # Added: 같이 시작한 7일 월드 오픈 이벤트로 바로 가기 ([일일] 맨 아래라 잘 안 보임)
		# Removed: dlg.add_button("월드 오픈 이벤트 (7일) ▶", true, "wopen")
		dlg.add_button("월드 미션", true, "wopen")   # Modified: C-45
		dlg.custom_action.connect(func(_a):
			dlg.hide()
			# Removed: _open_page("일일")
			_open_page("이벤트")   # Modified: C-45 — 월드 미션은 이벤트 화면에 있음 (엉뚱한 화면이 열리던 것)
			# Removed: _show_wopen.call_deferred())
			)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()
	return dlg


func _show_wopen() -> void:   # Added: [일일] 화면을 월드 오픈 이벤트 위치까지 내림
	var p := wopen_label.get_parent()
	while p != null and not p is ScrollContainer:
		p = p.get_parent()
	if p != null:
		await get_tree().process_frame   # Added: 화면이 막 열려 배치가 끝난 뒤에 위치 계산
		# Removed: p.ensure_control_visible(wopen_label) — 아래 끝으로 내려가 제목이 안 보임
		p.scroll_vertical += int(wopen_label.global_position.y - p.global_position.y)   # Modified: 이벤트 제목을 맨 위로


func _summon_popup(r: Dictionary) -> void:
	if Codex.SYS.has(int(r["system"])) or int(r["system"]) == Companions.SYS:   # Added: 장비·유물·동료는 도감 등급(N~EX)으로 보여 줌
		_codex_summon_popup(r)
		return
	var got: Array = r["got"]
	var top := -1
	for k in range(got.size()):
		if got[k] > 0:
			top = k
	var dlg := AcceptDialog.new()
	# Removed: dlg.title = "소환 결과 — %s %s회" % [PlayerGame.SYSTEM_NAMES[r["system"]], _cnt(r["n"])]   # Modified: 작은 수는 정수로
	dlg.title = "%s 소환 %s회" % [PlayerGame.SYSTEM_NAMES[r["system"]], _cnt(r["n"])]   # Modified: 작은 수는 정수로   # Modified: C-24 — 글 줄임
	if r.has("ticket"):   # Added: 루프 22회차 — 등급 선택권 결과는 제목도 선택권으로
		# Removed: dlg.title = "등급 선택권 사용 — %s" % PlayerGame.SYSTEM_NAMES[r["system"]]
		# Removed: dlg.title = "등급 선택권 (%s)" % PlayerGame.SYSTEM_NAMES[r["system"]]   # Modified: C-24 — 글 줄임
		dlg.title = "%s 등급 선택권" % PlayerGame.SYSTEM_NAMES[r["system"]]   # Modified: C-306
	dlg.ok_button_text = "확인"
	var flow := HFlowContainer.new()
	flow.custom_minimum_size = Vector2(560, 0)
	flow.alignment = FlowContainer.ALIGNMENT_CENTER   # Added: 카드가 2~3장이면 왼쪽에 몰리고 오른쪽이 비던 것 → 가운데
	dlg.add_child(flow)
	var cards: Array = []   # Added: 카드 차례 등장 연출용 [카드, 등급]
	for k in range(got.size() - 1, -1, -1):
		if got[k] <= 0:
			continue
		var big := k == top
		var pc := PanelContainer.new()
		var gst := UiTheme.tex("card_white", 8, 6)   # Modified: 무채색 픽셀 카드에 등급 색을 곱함
		gst.modulate_color = GRADE_COLORS[k].darkened(0.15)
		pc.add_theme_stylebox_override("panel", gst)
		pc.custom_minimum_size = Vector2(150 if big else 104, 84 if big else 64)
		var l := Label.new()
		l.text = "%s\n%s장" % [PlayerGame.GRADE_NAMES[k], _cnt(got[k])]   # Modified: 작은 수는 정수로 ("4.00장" → "4장")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 20 if big else 15)
		l.add_theme_color_override("font_color", Color.WHITE)   # Modified: 색 카드 위라 흰 글자 + 테마 외곽선
		if float(game.holdings[r["system"]][k]) <= float(got[k]):   # Added: 이 시스템에서 처음 얻은 등급이면 NEW! (상용 공통)
			l.text = "NEW!\n" + l.text
			l.add_theme_color_override("font_color", Color(1.0, 0.95, 0.4))
		# Removed: pc.add_child(l)
		if big and Items.SLOTS.has(int(r["system"])):   # Added: 최고 등급 카드에 그 등급 5종 그림 (가진 것 밝게, 없는 것 그림자)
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
				it.texture = UiTheme.icon(Items.icon(si2, k if own else 0, v))   # Modified: 그래픽 개편
				it.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
				it.modulate = Color.WHITE if own else Color(0, 0, 0, 0.7)
				it.tooltip_text = Items.name_of(si2, k, v) if own else "???"
				irow.add_child(it)
			pc.custom_minimum_size.y = 120
		else:
			pc.add_child(l)
		flow.add_child(pc)
		pc.modulate.a = 0.0   # Added: 처음엔 숨김
		cards.push_front([pc, k])
	add_child(dlg)
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	if game.gems >= PlayerGame.PULL_GEMS and not r.has("ticket"):   # Added: [다시 소환] — 같은 시스템·같은 횟수로 바로 한 번 더 (다이아가 모자라면 되는 만큼, 상용 공통)   # Modified: 루프 21회차 — 등급 선택권 결과엔 다이아 소환 버튼 안 붙임
		dlg.add_button("다시 소환 (%s회)" % _cnt(r["n"]), true, "again")
		dlg.custom_action.connect(func(_a):
			dlg.queue_free()
			_show_summon(game.summon(int(r["system"]), int(r["n"]))))
	dlg.popup_centered()
	# Added: 낮은 등급부터 한 장씩 나타나고, 최고 등급은 마지막에 하얗게 번쩍이며 등장 (상용 가챠 연출)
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


func _gname(k: int) -> String:   # Added: 루프 18회차 — 옛 15단계 등급 번호 → 도감 등급 이름(N~EX)
	return str(Codex.rarities[Codex.rarity_of_grade(k)]["name"])


func _cnt(x: float) -> String:   # Added: 개수 표시 — NumFmt.count 와 같음 (중복이라 위임)
	# return str(int(x)) if x < 10000.0 else NumFmt.korean(x)   # Removed: NumFmt.count 에 이미 있음
	return NumFmt.count(x)


func _show_summon_all(rs: Array) -> void:
	var lines: Array = []
	for r in rs:
		if not r.is_empty():
			# Removed: lines.append(_summon_text(r))
			# Removed: lines.append([UiTheme.icon("res://assets/icons/sys_%d.png" % int(r["system"]), 36), _summon_text(r), "", Color.WHITE])   # Modified: C-52
			lines.append(r)   # Modified: C-75
	# Removed: summon_result.text = "\n".join(lines) if lines.size() > 0 else "다이아가 부족합니다."
	if lines.is_empty():   # Modified: C-52
		battle_view.flash("다이아가 부족합니다")
	else:
		_sfx("summon")
		# Removed: _rows_popup("소환 결과", lines)
		_all_popup(lines)   # Modified: C-75 — 등급별 장수 글 → 종류마다 가장 좋은 것 다섯 장
	_refresh()


func _pity_text(s: int, sep := "      ") -> String:   # Added: BM — "SR 확정까지 37회"
	var out := []
	for i in range(PlayerGame.PITY.size()):
		if game.pity_left(s, i) >= 0:
			out.append("%s 확정까지 %d회" % [Codex.rarities[PlayerGame.PITY[i][0]]["name"], game.pity_left(s, i)])
	return sep.join(out)


func _all_popup(rs: Array) -> void:   # Added: C-75 — 5종 소환 결과: 종류마다 한 줄, 높은 등급부터 그림 다섯
	Codex._ensure()
	if summon_cut and _top_win() == self:   # Added: BM — 한 번에 뽑아도 등급이 올라가는 연출
		var best := 0
		for r in rs:
			for k in range(r["got"].size()):
				if r["got"][k] > 0:
					best = maxi(best, Codex.rarity_of_grade(k))
		await _summon_burst(Codex.rarities[best]["color"], best)
		await _new_cuts(rs)   # Added: C-452 — 다섯 종류를 한 번에 뽑으면 동료도 등장 장면이 없던 것
	var dlg := AcceptDialog.new()
	dlg.title = "소환 %s회" % _cnt(rs.reduce(func(a, r): return a + float(r["n"]), 0.0))
	dlg.ok_button_text = "확인"
	var v := VBoxContainer.new()
	# Removed: dlg.add_child(v)
	_stage_dlg(dlg, v, dlg.title, Color("ffd75e"))   # Modified: C-138
	var cells: Array = []   # Added: C-449
	# Removed: var one: HBoxContainer = null   # Added: C-385 — 종류마다 한 장뿐이면(무료 소환) 빈 줄 다섯 대신 한 줄에 크게
	# Removed: if rs.all(func(q): return q.get("gain", {}).size() <= 1):
	# Removed: 	one = HBoxContainer.new()
	# Removed: 	one.alignment = BoxContainer.ALIGNMENT_CENTER
	var one: HFlowContainer = null   # Modified: C-577 — 추가 소환이 한 장만 붙어도 다섯 줄로 돌아가 거의 비던 것 → 열다섯 장까지는 이어서 크게
	if rs.reduce(func(a, q): return a + mini(q.get("gain", {}).size(), 5), 0) <= 15:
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
		# Removed: var hb := HBoxContainer.new()
		var hb: Container = one if one != null else HBoxContainer.new()   # Modified: C-577 / C-385
		if one == null:
			_card(v).add_child(hb)
		var im := TextureRect.new()
		im.texture = UiTheme.icon("res://assets/icons/sys_%d.png" % si, 44)
		im.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		im.custom_minimum_size.x = 56
		im.visible = one == null   # Added: C-385
		hb.add_child(im)
		for id in ids.slice(0, 5):
			var b := _btn(hb, "", func(): _comp_detail(id) if is_c else _codex_detail(id))
			b.icon = _comp_face(game, id) if is_c else UiTheme.icon(Codex.icon(id), 60 if one == null else 96)
			_tile(b, Vector2(116, 92) if one == null else Vector2(130, 160), 60 if one == null else 96)   # Modified: C-138 — 화면 폭에 맞춤
			_tile_look(b, Codex.rarities[rar.call(id)]["color"], true)
			_rar_mark(b, rar.call(id))   # Added: C-576
			# Removed: _tile_state(b, ("NEW x%s" if r.get("new_items", []).has(id) else "x%s") % _cnt(gain[id]), false, -1.0)
			# Removed: _tile_state(b, _n_tag(float(gain[id]), r.get("new_items", []).has(id)), false, -1.0)   # Modified: C-229
			_got_state(b, is_c, id, _n_tag(float(gain[id]), r.get("new_items", []).has(id)))   # Modified: C-448
			cells.append([b, is_c, id])   # Added: C-449
			# Removed: b.text = Codex.rarities[rar.call(id)]["name"]
			b.text = _comp_short(id) if is_c else Codex.item(id)["name"]   # Modified: C-264 — "N, N, N, N" 만 반복되던 것 → 이름 (등급은 칸 색)
			b.add_theme_color_override("font_color", Color.WHITE)
	_star_btn(v, rs.map(func(q): return int(q["system"])), cells)   # Added: C-449
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	# Removed: dlg.popup_centered()
	dlg.popup(Rect2i(Vector2i(global_position), dlg.min_size))   # Modified: C-138


func _pull_log_popup() -> void:   # Added: C-532 — 최근 소환에서 얻은 것 (장르 공통)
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
		el.text = "기록이 없습니다"   # Modified: C-612 — 다른 화면과 같은 말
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
			# Removed: hb.add_child(c)
			var rbx := PanelContainer.new()   # Modified: C-576 — 등급 상자
			var rcl: Color = Codex.rarities[int(it[1])]["color"]
			var rst := UiTheme.box(_deep(rcl, 0.55), rcl, 8, 3)
			rst.set_content_margin_all(5)
			rbx.add_theme_stylebox_override("panel", rst)
			hb.add_child(rbx)
			rbx.add_child(c)
			_pic(c, _comp_face(game, it[0]) if comp else UiTheme.icon(Codex.icon(it[0]), 44), 44).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			var gl := Label.new()
			gl.text = Codex.rarities[int(it[1])]["name"] + (" x%s" % _cnt(it[2]) if int(it[2]) > 1 else "")
			gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			gl.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
			gl.add_theme_color_override("font_color", Codex.rarities[int(it[1])]["color"])
			c.add_child(gl)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _odds_popup(world := 0) -> void:   # Modified: C-524 — 글 세 줄뿐이던 것 → 등급마다 나오는 것들의 그림, ◀ ▶ 로 월드별 확률   # Added: C-52
	var at := [world if world > 0 else game.pool_world()]
	var dlg := AcceptDialog.new()
	dlg.title = "%s 소환 확률" % PlayerGame.SYSTEM_NAMES[ad_system]
	dlg.ok_button_text = "닫기"
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 600
	v.add_theme_constant_override("separation", 6)
	dlg.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var rows: Array = []   # 등급마다 [줄, 확률 글]
	var wl := Label.new()
	var ar: Array = []
	var show := func():
		var rr := Info.rarity_rates(at[0])
		wl.text = "월드 %d" % at[0]
		wl.add_theme_color_override("font_color", UiTheme.GOLD if at[0] == game.pool_world() else Color.WHITE)
		for q in rows:
			var on: bool = rr[q[2]] > 0.0
			q[0].modulate = Color.WHITE if on else Color(0.5, 0.5, 0.58)
			q[1].text = Info.rate_txt(rr[q[2]]) if on else "월드 %d 개방" % q[3]
		ar[0].disabled = at[0] <= 1
		ar[1].disabled = at[0] >= Formulas.WORLDS
	ar.append(_btn(head, "◀", func(): at[0] -= 1; show.call()))
	wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wl.add_theme_font_size_override("font_size", 24)
	head.add_child(wl)
	ar.append(_btn(head, "▶", func(): at[0] += 1; show.call()))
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
	var fl := Label.new()   # Added: C-632 — 어디에도 없던 확률: 같은 등급끼리, 동료를 뽑을 때 함께 나오는 전용 장비
	fl.text = "같은 등급은 같은 확률"
	if comp:
		fl.text += "\n전용 장비   " + "   ".join(range(Companions.GEAR_RATE.size()).filter(func(r): return Companions.GEAR_RATE[r] > 0.0).map(func(r): return "%s %d%%" % [Codex.rarities[r]["name"], roundi(Companions.GEAR_RATE[r] * 100.0)]))
	fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(fl)
	show.call()
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


# Removed: func _odds_popup() -> void:   # Added: C-52
# Removed: 	var rr := Info.rarity_rates(game.pool_world())
# Removed: 	var rows: Array = []
# Removed: 	for ri in range(rr.size() - 1, -1, -1):
# Removed: 		if rr[ri] > 0.0:
# Removed: 			# Removed: rows.append([null, Codex.rarities[ri]["name"], String.num(rr[ri] * 100.0, 4) + "%", Codex.rarities[ri]["color"]])
# Removed: 			# Removed: rows.append([null, Codex.rarities[ri]["name"], String.num(rr[ri] * 100.0, 2 if rr[ri] >= 0.01 else 4) + "%", Codex.rarities[ri]["color"]])   # Modified: C-229 — "91.0002%"
# Removed: 			rows.append([null, Codex.rarities[ri]["name"], Info.rate_txt(rr[ri]), Codex.rarities[ri]["color"]])   # Modified: C-505
# Removed: 	_rows_popup("소환 확률", rows)


func _rows_popup(title: String, rows: Array) -> void:   # Added: C-52 — 줄마다 [그림, 왼쪽 글, 오른쪽 글, 색]
	var dlg := AcceptDialog.new()
	dlg.title = title
	# Removed: dlg.ok_button_text = "확인"
	dlg.ok_button_text = "닫기"   # Modified: C-284 — 보기만 하는 창이라 오른쪽 위 X 하나로
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 480
	dlg.add_child(v)
	_rows(v, rows)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


func _rows(v: VBoxContainer, rows: Array) -> void:   # Added: C-55 — 창 안의 표 줄 (환생 창도 같이 씀)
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


func _summon_text(r: Dictionary) -> String:
	var parts: Array = []
	for k in range(r["got"].size()):
		if r["got"][k] > 0:
			parts.append("%s %s" % [PlayerGame.GRADE_NAMES[k], NumFmt.korean(r["got"][k])])
	if Codex.SYS.has(int(r["system"])) or int(r["system"]) == Companions.SYS:   # Added: 장비·유물·동료는 도감 등급으로 묶어 표시
		var by := {}
		for k in range(r["got"].size()):
			if r["got"][k] > 0:
				var cr := Codex.rarity_of_grade(k)
				by[cr] = float(by.get(cr, 0.0)) + float(r["got"][k])
		parts.clear()
		for cr in range(Codex.rarities.size() - 1, -1, -1):
			if by.has(cr):
				parts.append("%s %s" % [Codex.rarities[cr]["name"], NumFmt.korean(by[cr])])
		if not r.get("new_items", []).is_empty():
			parts.append("NEW %d종" % r["new_items"].size())
	return "%s %s회: %s" % [PlayerGame.SYSTEM_NAMES[r["system"]], NumFmt.korean(r["n"]), ", ".join(parts)]


# ── 성장 탭 ──
# Added: G-11 — 줄 비용을 위쪽 배수(x10·x100·최대)만큼
func _grow_cost_text(gm, i: int) -> String:
	if grow_mult == 1:
		return NumFmt.korean(ceilf(gm.stat_cost(i)))   # Modified: C-502 — 첫날 "96.7" 골드
	var r: Array = gm.stat_cost_n(i, grow_mult)
	if int(r[1]) == 0:
		return NumFmt.korean(ceilf(gm.stat_cost(i)))   # Modified: C-502 — 첫날 "96.7" 골드
	return "%s (%d회)" % [NumFmt.korean(ceilf(r[0])), int(r[1])]


var grow_cards: Array = []   # Added: C-147


func _charge(b: Button, frac: float) -> void:   # Added: C-444 — 골드가 모자란 단추 아래에 모이는 막대 (다 꺼진 화면이 멈춘 듯 보이던 것)
	if not b.has_meta("chg"):
		b.draw.connect(func():
			var w: float = (b.size.x - 20.0) * float(b.get_meta("chg"))
			if b.disabled and w >= 1.0:
				b.draw_rect(Rect2(10, b.size.y - 9, w, 4), UiTheme.GOLD))
	elif absf(float(b.get_meta("chg")) - frac) < 0.002:
		return
	b.set_meta("chg", frac)
	b.queue_redraw()


func _build_growth() -> void:
	var v := VBoxContainer.new()
	v.name = "성장"
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL   # Added: C-125
	tabs.add_child(v)
	# Removed: 직업 선택 줄 삭제 (스토리상 용사는 하나)
	var mrow := HBoxContainer.new()   # Added: G-10 — 장르 공통: 위쪽 배수 토글 하나 + 줄마다 강화 버튼 하나
	mrow.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(mrow)
	for m in [1, 10, 100, 1000000]:
		var mb := _btn(mrow, "최대" if m == 1000000 else "x%d" % m, func():
			grow_mult = m
			for b in grow_mult_btns:
				b.button_pressed = b.get_meta("m") == m)
		mb.toggle_mode = true
		_flat(mb)   # Added: C-39
		mb.button_pressed = m == 1
		mb.set_meta("m", m)
		mb.custom_minimum_size.x = 76
		grow_mult_btns.append(mb)
	for i in range(4):
		var row := HBoxContainer.new()
		var gc := _card(v)   # Modified: 능력치 줄을 카드로
		gc.add_child(row)
		gc.get_parent().size_flags_vertical = Control.SIZE_EXPAND_FILL   # Added: C-125 — 승급 줄이 없는 초반에 아래가 비지 않게 나눠 채움
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var sip := "res://assets/icons/stat_%d.png" % i   # Added: 능력치 아이콘
		if ResourceLoader.exists(sip):
			var sic := TextureRect.new()
			sic.texture = UiTheme.icon(sip)   # Modified: 그래픽 개편
			sic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE   # Modified: C-39 — 그림 26 → 48
			sic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			# Removed: sic.custom_minimum_size = Vector2(52, 48)
			sic.custom_minimum_size = Vector2(46, 44)
			sic.texture_filter = UiTheme.FILTER
			# Removed: row.add_child(sic)
			var swell := PanelContainer.new()   # Added: C-427 — 아이콘을 금속 테 칸에
			swell.add_theme_stylebox_override("panel", UiTheme.tex("slot", 5, 4))
			swell.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			swell.add_child(sic)
			row.add_child(swell)
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 18)   # Added: C-39
		# Removed: l.custom_minimum_size = Vector2(440, 0)
		var lv := VBoxContainer.new()   # Modified: C-55 — 이름·레벨 / 오르는 양을 두 글로
		lv.custom_minimum_size = Vector2(300, 0)
		lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lv.alignment = BoxContainer.ALIGNMENT_CENTER
		lv.add_theme_constant_override("separation", 0)
		# Removed: l.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Added: 전체 화면 메뉴 — 버튼들을 줄 오른쪽 끝에 가지런히 (글 길이에 따라 들쭉날쭉하던 것)
		
		# Removed: row.add_child(l)
		row.add_child(lv)
		# Removed: lv.add_child(l)
		var lh := HBoxContainer.new()   # Modified: C-354 — 이름 줄에 섞여 줄 전체가 노랗던 "추천" → 다른 화면의 장착·편성과 같은 딱지
		lh.add_theme_constant_override("separation", 10)
		lv.add_child(lh)
		lh.add_child(l)
		var lt := Label.new()
		lt.text = "추천"
		lt.visible = false
		lt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lt.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
		lt.add_theme_color_override("font_color", Color(0.1, 0.07, 0.02))
		lt.add_theme_constant_override("outline_size", 0)
		var lsb := UiTheme.box(UiTheme.GOLD, Color(0, 0, 0, 0), 5, 0)
		lsb.set_content_margin_all(1)
		lsb.content_margin_left = 5
		lsb.content_margin_right = 5
		lt.add_theme_stylebox_override("normal", lsb)
		lh.add_child(lt)
		stat_tags.append(lt)
		var lg := Label.new()
		lg.add_theme_font_size_override("font_size", 17)
		lg.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
		# Removed: lv.add_child(lg)
		var lgr := HBoxContainer.new()   # Modified: C-439 — "Lv 1900 돌파 +10%" 글 → 100레벨 막대
		lgr.add_theme_constant_override("separation", 10)
		lv.add_child(lgr)
		lgr.add_child(lg)
		if i < 2:
			var bb := HBoxContainer.new()
			bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lgr.add_child(bb)
			var bp := ProgressBar.new()
			bp.show_percentage = false
			bp.custom_minimum_size.y = 16
			bp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bb.add_child(bp)
			var bl := Label.new()
			bl.text = "+%d%%" % roundi((Formulas.STAT_BREAK - 1.0) * 100.0)
			bl.add_theme_font_size_override("font_size", 16)
			bl.add_theme_color_override("font_color", UiTheme.GOLD)
			bb.add_child(bl)
			stat_brks.append([bb, bp, _bar_text(bp)])
		stat_gains.append(lg)
		stat_rows.append(l)
		# _hold_repeat(_btn(row, "+1", func(): _flash_if(l, game.upgrade_stat(i, 1)); _refresh()))   # Modified: 꾹 누르면 연속 강화 · 강화되면 줄 번쩍   # Removed: G-10
		# _hold_repeat(_btn(row, "+10", func(): _flash_if(l, game.upgrade_stat(i, 10)); _refresh()))   # Removed: G-10
		# _btn(row, "최대", func(): _flash_if(l, game.upgrade_stat(i, 1000000)); _refresh())   # Removed: G-10
		grow_cards.append(gc.get_parent())   # Added: C-147
		stat_btns.append(_btn(row, "⬆ 강화", func():
			var st0: Array = Array(game.stats).duplicate()
			_flash_if(l, game.upgrade_stat(i, grow_mult))
			_boost_diff(grow_cards, st0, Array(game.stats))   # Added: C-147
			_refresh()))   # Modified: C-9 — 비용을 버튼에 적으려고 보관
		_hold_repeat(stat_btns[i])   # Added: G-10 — 위쪽 배수만큼, 꾹 누르면 연속
		for gb in row.get_children():   # Added: 강화 버튼을 넓고 크게 (누르기 쉽게)
			if gb is Button:
				# Removed: gb.custom_minimum_size = Vector2(160, 60)   # Modified: C-9 — 두 줄 글(강화 / 비용)   # Modified: G-10 — 버튼 하나라 넓게   # Modified: UI-4 — 높이 0/40 이라 47px 로 1px 모자람 → 48
				gb.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # Added: C-125
				gb.custom_minimum_size = Vector2(160, 54)   # Modified: C-55 — 승급 줄까지 한 화면에
	# Removed: _btn(v, "일괄 강화", func(): game.upgrade_all(); _refresh())
	var uah := HBoxContainer.new()   # Added: 루프 57회차 — 일괄 강화 + 자동 강화 토글
	v.add_child(uah)
	var uab := _btn(uah, "일괄 강화", func():
		var st0: Array = Array(game.stats).duplicate()
		game.upgrade_all()
		_boost_diff(grow_cards, st0, Array(game.stats))   # Modified: C-147
		_refresh())
	uab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Removed: uab.custom_minimum_size.y = 56   # Added: C-39
	uab.custom_minimum_size.y = 50   # Modified: C-55
	# Removed: grow_all_btn = uab
	grow_all_btn = uab
	# Removed: C-388 — 1.5초마다 누르면 방치 수입의 24배라 방치보다 누르는 것이 나았음 (골드는 빠른 사냥으로)
	# Removed: tapgold_btn = _btn(uah, "", func(): Training.tap(game); _refresh())   # Modified: C-42 — 일괄 메뉴에서 옮김
	# Removed: tapgold_btn.icon = UiTheme.icon("res://assets/icons/cur_gold.png", 28)
	# Removed: tapgold_btn.custom_minimum_size = Vector2(200, 56)
	# Removed: tapgold_btn.custom_minimum_size = Vector2(200, 50)   # Modified: C-55
	var uat := CheckButton.new()
	stat_auto_chk = uat   # Added: C-518
	uat.text = "자동 강화"
	for st in ["normal", "hover", "pressed", "hover_pressed"]:   # Added: C-39
		uat.add_theme_stylebox_override(st, UiTheme.tex("tab_off"))
	uat.button_pressed = game.stat_auto
	uat.toggled.connect(func(on): game.stat_auto = on)
	mrow.add_child(uat)   # Modified: C-39 — 배수 줄 왼쪽 빈 곳으로 (Removed: uah.add_child(uat))
	mrow.move_child(uat, 0)
	var msp := Control.new()
	msp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mrow.add_child(msp)
	mrow.move_child(msp, 1)
	# Removed: var row2 := HBoxContainer.new()
	# Removed: v.add_child(row2)
	# Removed: _btn(row2, "승급 던전 입장", func(): game.run_dungeon(); _refresh())
	# Removed: _btn(row2, "승급 던전 입장", func(): _claim("승급 던전", func(): game.run_dungeon(), func():   # Modified: C-35 — 눌러도 아무 표시가 없던 것 → 전투 장면과 보상 창
	# Removed: battle_view.contest(7, ["boss_%d" % game.pool_world()], "승급 던전", 0, 1, "", "클리어!")))
	# Removed: _btn(row2, "입장권 구매 (₩5,500)", func(): _checkout("승급 던전 입장권", PlayerGame.STONE_TICKET_WON, "입장권 1장 (승급석)", func(): game.buy_ticket()))   # Modified: 결제창(0원) 경유
	# Removed: growth_info = Label.new()
	# Removed: row2.add_child(growth_info)   # Modified: C-39 — 던전 버튼과 한 줄로
	var row2 := HBoxContainer.new()   # Modified: C-55 — 버튼 둘 + "승급 52단 증표 1718 / 2650" → 다음 승급까지 막대와 버튼 하나
	row2.add_theme_constant_override("separation", 10)
	_card(v).add_child(row2)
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
	grow_dg_btn = _btn(row2, "", func():   # 오늘 횟수가 남으면 승급 던전, 없으면 입장권
		if game.stones_spare() > 0 and not game.can_promote():   # Added: C-473
			_claim("승급석 교환", func(): game.swap_stones())
			return
		if game.can_promote():   # Added: C-87 — 재료가 다 찼는데 카드에는 유료 입장권만 보이던 것
			btn_promote.pressed.emit()
		elif game.dungeon_available():
			_claim("승급 던전", func(): game.run_dungeon(), func(): battle_view.contest(7, ["boss_%d" % game.pool_world()], "승급 던전", 0, 1, "", "클리어!"))
		else:
			# Removed: _checkout("승급 던전 입장권", PlayerGame.STONE_TICKET_WON, "입장권 1장 (승급석)", func(): game.buy_ticket()))
			_checkout("승급 던전 입장권", PlayerGame.STONE_TICKET_WON, "", func(): game.buy_ticket(); _gain_popup("승급 던전 입장권", [[["tab_던전"], "입장권 1"]]), "", [["tab_던전", "입장권 1"]]))   # Modified: C-192
	grow_dg_btn.custom_minimum_size = Vector2(160, 54)





# ── 상점 탭 ──
# Removed: const SHOP_TABS := {"추천": ["일일", "추천"], "다이아": ["다이아", "정기"], "성장": ["메뉴", "성장"], "영구": ["영구"]}   # Modified: C-216 — 반쯤 빈 재화 탭을 성장에 합침
# Added: C-414 — 닫힌 한정 패키지의 단추 글 (여는 조건)
const LIM_WHEN := {"lim_world": "월드 개방", "lim_hero": "SSR 동료 획득·별", "lim_gear": "SSR 획득·별", "pkg_tier": "승급", "pkg_stage": "스테이지 돌파", "lim_rebirth": "환생"}
# Modified: C-414 — 추천 탭 아래 절반이 비던 것 → 열린 한정 패키지와 시즌 상품 둘도 보임
# Modified: C-595 — 상품이 다섯, 셋뿐이라 화면이 비던 시즌 · 월드 탭을 하나로
const SHOP_TABS := {"추천": ["일일", "한정", "시즌", "추천"], "한정": ["한정"], "일간": ["일간"], "주간": ["주간"], "월간": ["월간"], "시즌·월드": ["시즌", "월드"], "동료": ["동료"], "각성": ["각성"], "다이아": ["다이아", "영구"]}   # Modified: BM — 파는 주기와 쓰임으로 나눔
# Removed: const SHOP_TABS := {"추천": ["일일", "추천"], "재화": ["메뉴"], "다이아": ["다이아", "정기"], "성장": ["성장"], "영구": ["영구"]}   # Added: C-156 — 탭 여덟 → 다섯 (반쯤 빈 칸끼리 합침)
const SHOP_NAME := {"메뉴": "재화"}   # Added: C-59 — "메뉴" 로는 무엇을 파는지 알 수 없어서


func _soon_day(t: String) -> int:   # Added: C-259 — "내일"·"3일 뒤" → 날 수, 승급·월드처럼 날이 없으면 맨 뒤
	return 1 if t == "내일" else int(t) if t.contains("일 뒤") else 999


var shop_ban: Control   # Added: C-143


func _shop_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-143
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
	var r := Rect2(sz.x * 0.42, sz.y - 98.0, sz.x * 0.55, 84)
	ci.draw_style_box(UiTheme.box(Color(0.07, 0.07, 0.18, 0.85), UiTheme.GOLD, 12, 2), r)
	# Removed: _pic_text(ci, r.position + Vector2(16, 36), "VIP %d" % lv, 28, UiTheme.GOLD)
	# Removed: _pic_text(ci, r.position + Vector2(16, 36 if lv < 15 else 54), "VIP %d" % lv if lv < 15 else "VIP 15  MAX", 28 if lv < 15 else 34, UiTheme.GOLD)
	_pic_text(ci, r.position + Vector2(16, 36 if lv < 15 else 54), "VIP %d" % lv, 28 if lv < 15 else 34, UiTheme.GOLD)   # Modified: C-493 — 최고 단계면 칸 아래 절반이 비던 것
	if lv < 15:
		var a := PlayerGame.vip_threshold(lv) if lv > 0 else 0.0
		var b := PlayerGame.vip_threshold(lv + 1)
		var bar := Rect2(r.position + Vector2(16, 50), Vector2(r.size.x - 32, 18))
		ci.draw_style_box(UiTheme.box(Color(0.02, 0.02, 0.08), Color(0, 0, 0, 0), 9), bar)
		var vf := clampf((game.spent_total - a) / (b - a), 0.0, 1.0)   # Added: C-176
		bar.size.x = maxf(18.0, bar.size.x * clampf((game.spent_total - a) / (b - a), 0.0, 1.0))
		if vf > 0.0:   # Added: C-176 — 0원인데 조금 찬 것처럼 보이던 것
			# Removed: ci.draw_style_box(UiTheme.box(UiTheme.GOLD, Color(0, 0, 0, 0), 9), bar)
			ci.draw_style_box(UiTheme.box(UiTheme.BAR, Color(0, 0, 0, 0), 9), bar)   # Modified: C-367
		var t := "VIP %d까지 ₩%s" % [lv + 1, NumFmt.korean(b - game.spent_total)]
		_pic_text(ci, Vector2(r.end.x - 16 - get_theme_default_font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x, r.position.y + 34), t, 17, Color.WHITE)
	else:   # Added: C-513 — 다 채우면 칸의 반이 비던 것 → 받고 있는 혜택 셋
		var vx := r.position.x + 142.0
		var vw := (r.end.x - vx - 8.0) / 3.0
		for q in [["cur_gold", "+%d%%" % roundi(game.vip_sum("gold") * 100.0)], ["tab_소환", "+%d%%" % roundi(game.vip_sum("summon") * 100.0)], ["../art/chest", "+%d시간" % int(game.vip_sum("idle"))]]:
			ci.draw_texture_rect(UiTheme.icon("res://assets/icons/%s.png" % q[0]), Rect2(vx + vw / 2.0 - 20.0, r.position.y + 9.0, 40, 40), false)
			_pic_text(ci, Vector2(vx + (vw - get_theme_default_font().get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x) / 2.0, r.position.y + 70.0), q[1], 17, Color.WHITE)
			vx += vw
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _build_shop() -> void:
	var v := VBoxContainer.new()
	v.name = "상점"
	tabs.add_child(v)
	var sban := Control.new()   # Added: C-143 — 상점 주인과 VIP 진행도 (크게 볼 때만)
	sban.name = "ShopBanner"
	sban.clip_contents = true
	sban.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sban.set_meta("small", 0)
	# Removed: sban.set_meta("big", 180)
	sban.set_meta("big", 140)   # Modified: C-268 — 추천 상품 세 번째가 잘리던 것
	sban.draw.connect(func(): _shop_draw(sban, sban.size))
	banner_pics.append(sban)
	v.add_child(sban)
	shop_ban = sban
	var stb := HBoxContainer.new()   # Added: G-18 — 장르 공통: 상점 맨 위 분류 탭 (누르면 그 분류만)
	stb.add_theme_constant_override("separation", 2)
	# Removed: v.add_child(stb)
	page_area.add_child(stb)   # Modified: C-236 — 긴 목록을 내리면 탭이 사라지던 것 → 목록 위에 고정
	page_area.move_child(stb, tabs.get_index())
	stb.visible = false
	# Removed: for tn in ["전체", "일일"] + Packages.CATS:
		# Removed: var tk: String = "" if tn == "전체" else tn
		# Removed: # Removed: var tbn := _btn(stb, tn, func():
		# Removed: var tbn := _btn(stb, SHOP_NAME.get(tn, tn), func():   # Modified: C-59
			# Removed: shop_tab = tk
			# Removed: for b in shop_tab_btns:
				# Removed: b.button_pressed = b.get_meta("k") == shop_tab
			# Removed: _refresh())
	for tn in SHOP_TABS:   # Modified: C-156
		var tbn := _btn(stb, tn, func(): _shop_go(tn))
		tbn.toggle_mode = true
		_flat(tbn)   # Added: C-39
		# Removed: tbn.button_pressed = tk == ""
		# Removed: tbn.set_meta("k", tk)
		tbn.button_pressed = tn == shop_tab
		tbn.set_meta("k", tn)
		tbn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbn.add_theme_font_size_override("font_size", 16)   # Modified: C-131 — 14
		shop_tab_btns.append(tbn)
	var dsl := Label.new()   # Added: 일일 상점 (매일 초기화 — 무료 상자 + 다이아 특가)
	# Removed: dsl.text = "■ 일일 상점  (매일 초기화)"
	dsl.text = "일일 상점"   # Modified: C-24 — 글 줄임
	dsl.add_theme_color_override("font_color", UiTheme.GOLD)
	dsl.add_theme_font_size_override("font_size", 18)
	# Removed: v.add_child(dsl)
	var dsh := HBoxContainer.new()   # Modified: C-387 — 제목 오른쪽에 [모두 구매] (길드 상점과 같게)
	v.add_child(dsh)
	dsl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dsh.add_child(dsl)
	dshop_all = _btn(dsh, "", func():   # Added: C-387 — 매일 여섯 칸을 하나씩 사고 창도 여섯 번 닫던 것
		_sfx("click")
		_claim("일일 상점", func():
			for k in range(Daily.SHOP.size()):
				Daily.shop_buy(game, k), Callable(), Daily.shop_cost(game)))
	dshop_all.custom_minimum_size = Vector2(196, 48)   # Modified: C-433 — 누르는 자리 48 (40)
	dshop_lbl = dsl   # Added: 루프 63회차
	# Removed: var dsf := HFlowContainer.new()
	# Removed: dsf.add_theme_constant_override("h_separation", 6)
	# Removed: dsf.add_theme_constant_override("v_separation", 6)
	# Removed: v.add_child(dsf)
	# Removed: for di in range(Daily.SHOP.size()):
	# Removed: 	var dix := di
	# Removed: 	var db := _btn(dsf, "", func():
	# Removed: 		if Daily.shop_buy(game, dix):
	# Removed: 			_sfx("click")
	# Removed: 			battle_view.flash("일일 상점: %s" % Daily.shop_item(game, dix)[0])   # Modified: 루프 25회차
	# Removed: 		_refresh())
	# Removed: 	db.custom_minimum_size = Vector2(216, 60)   # Modified: C-30
	# Removed: 	db.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))
	# Removed: 	dshop_btns.append(db)
	var dsf := _grid3(v)   # Modified: C-97 — 글 단추(폭이 모자라면 두 칸으로 밀림) → 그림, 이름, 값 카드
	for di in range(Daily.SHOP.size()):
		var it: Array = Daily.SHOP[di]
		var cv := _card(dsf)
		(cv.get_parent() as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var free: bool = it[2] is String
		var ic := TextureRect.new()
		# Removed: ic.texture = UiTheme.icon("res://assets/icons/%s.png" % ("gem_pack_2" if free else "mat_%d" % it[2]), 110)
		ic.texture = UiTheme.icon("res://assets/icons/%s.png" % (_gem_art(float(it[3])) if free else "mat_%d" % it[2]), 110)   # Modified: C-368 — 받는 창과 같은 그림 /   # Modified: C-143 — 크게 볼 때 그림도 크게
		ic.custom_minimum_size.y = 78
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.set_meta("small", 78)
		# Removed: ic.set_meta("big", 104)
		# Removed: banner_pics.append(ic)
		# Removed: ic.set_meta("big", 84)   # Modified: C-156 — 아래 추천 상품까지 한 화면에
		# Removed: ic.set_meta("big", 76)
		ic.set_meta("big", 68)   # Modified: C-387 — 제목 줄이 [모두 구매] 만큼 높아짐 / C-268 / C-156 — 아래 추천 상품까지 한 화면에
		banner_pics.append(ic)
		cv.add_child(ic)
		var nl := Label.new()
		nl.text = "다이아 %d" % int(it[3]) if free else str(it[0])
		dshop_names.append(nl)   # Added: C-440
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.add_theme_font_size_override("font_size", 18)
		cv.add_child(nl)
		var db := _btn(cv, "", func():
			# Removed: if Daily.shop_buy(game, di):
				# Removed: _sfx("click")
				# Removed: battle_view.flash(nl.text)
			# Removed: _refresh())
			_sfx("click")
			_claim("일일 상점", func(): Daily.shop_buy(game, di)))   # Modified: C-131 — 글 → 보상 창
		db.custom_minimum_size.y = 48
		db.icon = null if free else UiTheme.icon("res://assets/icons/cur_gem.png", 26)
		db.set_meta("pic", ic)
		dshop_btns.append(db)
	dshop_box = dsf
	var pyc := _card(v)   # Added: C-529 — 월간 누적 결제: 이번 30일 동안 산 만큼 차는 보상 칸
	pay_card = pyc.get_parent()
	pay_label = Label.new()
	pay_label.add_theme_color_override("font_color", UiTheme.GOLD)
	pyc.add_child(pay_label)
	var pyr := HBoxContainer.new()
	pyc.add_child(pyr)
	for pi in range(Packages.PAY.size()):
		var pyb := _btn(pyr, "", func(): _claim("누적 결제 보상", func(): Packages.pay_claim(game)))
		_reward_tile(pyb, 100)
		pay_btns.append(pyb)
	# Added: 재설계 — 분류별 패키지 목록 (구매는 결제창, 결제 0원, 기간 한도)
	for cat in Packages.CATS:
		var hl := Label.new()
		# Removed: hl.text = cat   # Modified: C-30
		hl.text = SHOP_NAME.get(cat, cat)   # Modified: C-59
		hl.add_theme_color_override("font_color", UiTheme.GOLD)
		hl.add_theme_font_size_override("font_size", 18)
		v.add_child(hl)
		pkg_heads[cat] = hl
		if cat == "다이아":   # Added: C-80 — 똑같은 줄 넷 → 그림이 큰 카드 넷
			# Removed: var gh := HBoxContainer.new()
			# Removed: gh.add_theme_constant_override("separation", 6)
			# Removed: v.add_child(gh)
			# Removed: var gh := _grid3(v)   # Modified: C-131 — 좁은 다섯 칸 → 세 칸씩 크게
			# Removed: for gid in Packages.ids(cat):
				# Removed: _gem_card(gh, gid)
			# Removed: continue
			var gids := Packages.ids(cat)   # Modified: C-156 — 셋, 둘로 나눠 빈칸이 없게
			for part in [gids.slice(0, 3), gids.slice(3)]:
				var gh := HBoxContainer.new()
				gh.add_theme_constant_override("separation", 6)
				v.add_child(gh)
				for gid in part:
					_gem_card(gh, gid)
			continue
		if cat != "추천":   # Added: C-156 — 똑같은 줄 → 그림이 큰 두 칸 카드
			# Removed: var g2 := _grid3(v)
			# Removed: g2.columns = 2
			var g2: Container = _grid3(v) if cat != "영구" else HFlowContainer.new()   # Modified: C-278 — 영구 상품은 마지막 줄도 폭을 꽉 채우게
			if g2 is GridContainer:
				g2.columns = 2
				g2.sort_children.connect(func():   # Added: C-368 — 홀수로 끝나면 마지막 카드를 넓게 (오른쪽이 비던 것)
					var vis := g2.get_children().filter(func(x): return x.visible)
					var half: float = (g2.size.x - 6.0) / 2.0   # Added: C-592 — 맨 아래 넓은 카드의 최소 폭이 왼쪽 줄을 밀어 두 칸 폭이 다르던 것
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
				if id == "cos_week":   # Added: C-489 — 입은 모습이 보이게 늘 맨 위 넓은 칸
					gp = VBoxContainer.new()
					g2.get_parent().add_child(gp)
					g2.get_parent().move_child(gp, g2.get_index())
				pkg_rows[id] = _pkg_tile(gp, id, Packages.EXTRA.get(id, {}).size() < 2 and not Packages.SUB.has(id), func(): _buy_package(id))   # Modified: C-436 — 구성품이 셋인 월정액은 작은 칸으로
				pkg_cat[id] = cat
			var svb := _card(g2)   # Added: C-226 — 상품이 홀수면 빈칸에 다음 입고
			svb.alignment = BoxContainer.ALIGNMENT_CENTER
			var sci := TextureRect.new()   # Added: C-259 — 글자뿐이라 비어 보이던 칸
			sci.texture = UiTheme.icon("res://assets/art/chest.png", 84)
			sci.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			sci.modulate = Color(0.5, 0.52, 0.75, 0.8)
			svb.add_child(sci)
			var scl := Label.new()
			scl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			scl.add_theme_color_override("font_color", Color("9aa3cc"))
			svb.add_child(scl)
			var sl := Label.new()   # Added: C-205
			sl.set_meta("cell", scl)   # Added: C-226
			sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sl.add_theme_color_override("font_color", Color("9aa3cc"))
			v.add_child(sl)
			pkg_soon[cat] = sl
			continue
		for id in Packages.ids(cat):
			var prow := HBoxContainer.new()
			var pc := _card(v)
			pc.add_child(prow)
			if cat == "추천":   # Added: C-59 — 추천 상품은 금색 틀로 눈에 띄게
				var psb := UiTheme.box(Color("3a2a5c"), UiTheme.GOLD, 12, 2)
				for sd in 4:
					psb.set_content_margin(sd, 12 if sd % 2 == 0 else 8)
				pc.get_parent().add_theme_stylebox_override("panel", psb)
				var rc: Control = pc.get_parent()   # Added: C-131 — 추천 상품 뒤에 월드 그림
				rc.draw.connect(func():
					var bg := UiTheme.backdrop({"today_deal": 4, "pkg_tier": 2, "pkg_world": game.pool_world()}.get(id, 8))
					rc.set_meta("bg", bg)
					if bg != null:
						var ts := bg.get_size()
						var hh := ts.x * (rc.size.y - 6.0) / (rc.size.x - 6.0)
						rc.draw_texture_rect_region(bg, Rect2(Vector2(3, 3), rc.size - Vector2(6, 6)), Rect2(0, ts.y * 0.42, ts.x, hh), Color(0.6, 0.5, 0.75, 0.75)))
			# Removed: C-22 — 모든 상품이 같은 다이아 그림이던 것 → 구성품 그림 칸
			# var pip := "res://assets/icons/cur_gem.png"   # Added: 패키지 아이콘 (메뉴 패키지는 종류 아이콘, 나머지는 다이아)
			# var psys := {"sys_equip": 0, "sys_skill": 1, "sys_comp": 2, "sys_pet": 3, "sys_relic": 4}
			# if psys.has(id):
				# pip = "res://assets/icons/sys_%d.png" % psys[id]
			# if ResourceLoader.exists(pip):
				# var pic := TextureRect.new()
				# pic.texture = UiTheme.icon(pip)   # Modified: 그래픽 개편
				# pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
				# prow.add_child(pic)
			_pkg_slots(prow, id, cat == "추천")   # Modified: C-80 — 추천은 크게   # Modified: C-22
			var pl := Label.new()
			pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # Added: 세로 화면 — 상품 설명이 길면 줄바꿈 (글은 갱신 때 채워져 _fit_portrait 가 못 잡음)
			prow.add_child(pl)
			var bdg := _pkg_value(prow, id)   # Added: C-70
			prow.add_theme_constant_override("separation", 12)   # Added: C-131
			var pb := _btn(prow, "₩" + _won(Packages.price(game, id)), func(): _buy_package(id))
			pb.custom_minimum_size = Vector2(150, 48)   # Modified: UI-4 — 높이 0/40 이라 47px 로 1px 모자람 → 48
			if cat == "추천":   # Added: C-80
				pb.custom_minimum_size = Vector2(160, 64)
				pb.add_theme_font_size_override("font_size", 20)
				pl.add_theme_font_size_override("font_size", 19)
				pl.add_theme_constant_override("outline_size", 6)
			pb.set_meta("badge", bdg)   # Added: C-131
			pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			prow.size_flags_vertical = Control.SIZE_EXPAND_FILL
			pkg_rows[id] = [pc.get_parent(), pl, pb]   # 카드 바깥 틀까지 숨김
			pkg_cat[id] = cat   # Added: G-18
	for id in []:   # Modified: 옛 다이아 줄 → 위 패키지 목록으로 이동 (반복 대상 비움)
		var row := HBoxContainer.new()
		_card(v).add_child(row)   # Modified: 상품 줄을 카드로
		var p: Dictionary = game.products.get(id, {"name": id, "price": 0.0, "diamonds": 0.0})
		var l := Label.new()
		l.text = "%s  V₩%s → 다이아 %s" % [p["name"], NumFmt.korean(p["price"]), NumFmt.korean(p["diamonds"])]
		l.custom_minimum_size = Vector2(520, 0)
		row.add_child(l)
		_btn(row, "구매", func(): game.buy(id, 1); _refresh())
		_btn(row, "최대", func(): game.buy(id, game.max_affordable(id)); _refresh())
	for id in []:   # Modified: 옛 영구 상품 버튼 → 패키지 목록 '영구'로 이동
		var p2: Dictionary = game.products.get(id, {"name": id, "price": 0.0})
		var b := _btn(v, "%s  V₩%s" % [p2["name"], NumFmt.korean(p2["price"])], func(): game.buy(id); _refresh())
		shop_buttons[id] = b
	# Removed: btn_demon = _btn(v, "마왕의 상점 패키지 ₩99,000 (아무 효과 없음, 10월드 한정 1회)", func(): _checkout("마왕의 상점 패키지", PlayerGame.DEMON_WON, "아무 효과 없음", func(): game.buy_demon()))   # Modified: 결제창(0원) 경유
	# Removed: btn_demon = _btn(v, "마왕의 상점 패키지 ₩99,000 (아무 효과 없음)", func(): _checkout("마왕의 상점 패키지", PlayerGame.DEMON_WON, "아무 효과 없음", func(): game.buy_demon()))   # Modified: 결제창(0원) 경유   # Modified: C-24 — 글 줄임
	# Removed: btn_demon = _btn(v, "마왕의 상점 패키지 ₩99,000", func(): _checkout("마왕의 상점 패키지", PlayerGame.DEMON_WON, "아무 효과 없음", func(): game.buy_demon()))   # Modified: C-46 — 효과 없음은 결제창에 적힘
	btn_demon = _btn(v, "마왕의 상점 패키지 ₩99,000", func(): _checkout("마왕의 상점 패키지", PlayerGame.DEMON_WON, "아무 효과 없음", func(): game.buy_demon(); _gain_popup("마왕의 상점 패키지", [[["cur_gem"], "0"]]), "", [["cur_gem", "0"]]))   # Modified: C-192 / C-46 — 효과 없음은 결제창에서
	# Removed: _btn(v, "골드 상자: 골드 능력치 상한까지 채우기 (₩1,100)", func(): _checkout("골드 상자", PlayerGame.GOLD_BOX_WON, "골드 능력치 상한까지 채우기", func(): game.buy_gold_box()))
	# Removed: _btn(v, "골드 상자: 골드 능력치를 승급 단계 기준 레벨까지 (₩1,100)", func(): _checkout("골드 상자", PlayerGame.GOLD_BOX_WON, "골드 능력치를 승급 단계 기준 레벨(100 x 단계)까지 채우기", func(): game.buy_gold_box()))   # Modified: 능력치 무제한 — 상한 대신 기준 레벨
	# Removed: _btn(v, "골드 상자 ₩1,100", func(): _checkout("골드 상자", PlayerGame.GOLD_BOX_WON, "골드 능력치 레벨 충전", func(): game.buy_gold_box()))   # Modified: 능력치 무제한 — 상한 대신 기준 레벨   # Modified: C-24 — 글 줄임
	# Removed: gold_box_btn = _btn(v, "", func(): _checkout("골드 상자", PlayerGame.GOLD_BOX_WON, "골드 능력치 레벨 충전", func(): game.buy_gold_box()))   # Modified: C-46 — 재고도 버튼 안에
	var gbr := HBoxContainer.new()   # Modified: C-70 — 혼자 긴 버튼이던 것 → 다른 상품과 같은 카드
	_card(v).add_child(gbr)
	# Removed: _pic(gbr, UiTheme.icon("res://assets/icons/cur_gold.png", 48), 66)
	_pic(gbr, UiTheme.icon("res://assets/icons/cur_gold.png", 48), 56)   # Modified: C-300 — 한 화면에 들어오게
	var gbl := Label.new()
	gbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gbr.add_child(gbl)
	# Removed: gold_box_btn = _btn(gbr, "₩" + _won(PlayerGame.GOLD_BOX_WON), func(): _checkout("골드 상자", PlayerGame.GOLD_BOX_WON, "골드 능력치 레벨 충전", func(): game.buy_gold_box()))
	gold_box_btn = _btn(gbr, "₩" + _won(PlayerGame.GOLD_BOX_WON), _buy_gold_box)   # Modified: C-192
	gold_box_btn.custom_minimum_size = Vector2(150, 48)
	gold_box_btn.set_meta("l", gbl)
	# Removed: gold_box_btn.icon = UiTheme.icon("res://assets/icons/cur_gold.png", 26)
	# (C-70: 그림은 카드 왼쪽에)
	shop_info = Label.new()
	v.add_child(shop_info)
	var note := Label.new()
	# Removed: note.text = "표시 가격은 정가이며, 결제창에서는 0원으로 결제됩니다. (기간 한도는 게임 일차 기준)"   # Modified: 재설계
	note.text = "모든 상품은 0원에 결제됩니다."   # Modified: 재설계   # Modified: C-24 — 글 줄임
	# Removed: v.add_child(note)
	v.add_child(note)
	note.visible = false   # Modified: C-46 — 결제창에 0원이 보임
	shop_info.visible = false   # Modified: C-46 — 골드 상자 버튼으로


# Added: 재설계 — 공통 결제창. 정가를 보여 주고 결제 금액은 Packages.CHECKOUT_MULT 배(0원)
# Removed: func _checkout(title: String, list_price: float, what: String, on_paid: Callable) -> void:
# Removed: func _checkout(title: String, list_price: float, what: String, on_paid: Callable, id := "") -> void:   # Modified: C-59 — id: 패키지면 구성품을 그림 칸으로
func _checkout(title: String, list_price: float, what: String, on_paid: Callable, id := "", pics := []) -> void:   # Modified: C-191 — pics: 패스처럼 패키지가 아닌 상품의 구성 그림 / C-59 — id: 패키지면 구성품을 그림 칸으로
	var dlg := ConfirmationDialog.new()
	dlg.title = "결제"
	var pay := Packages.pay_amount(list_price)
	# Removed: dlg.dialog_text = "%s\n구성: %s\n\n정가          ₩%s\n할인          -₩%s\n────────────────\n결제 금액     %s원" % [title, what, _won(list_price), _won(list_price - pay), _won(pay)]
	var cv := VBoxContainer.new()   # Modified: C-45 — 글 여섯 줄 → 상품 카드 + 큰 결제 금액
	cv.add_theme_constant_override("separation", 10)
	dlg.add_child(cv)
	# Removed: var ic := _card(cv)
	# Removed: for t in [[title, 20, UiTheme.GOLD], [what, 16, UiTheme.TEXT]]:
		# Removed: if t[0] == "":   # Added: C-59
			# Removed: continue
		# Removed: var tl := Label.new()
		# Removed: tl.text = t[0]
		# Removed: tl.custom_minimum_size.x = 420
		# Removed: tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Removed: tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Removed: tl.add_theme_font_size_override("font_size", t[1])
		# Removed: tl.add_theme_color_override("font_color", t[2])
		# Removed: ic.add_child(tl)
	# Removed: if id != "":   # Added: C-59
		# Removed: _pkg_pics(ic, id)
	# Removed: _pop_scene(cv, Vector2(460, 230), func(ci, sz): _pay_draw(ci, sz, title, _pkg_items(id, true) if id != "" else [], id))   # Modified: C-157 — 작은 칸과 글 → 상품이 크게 보이는 장면
	_pop_scene(cv, Vector2(460, 230), func(ci, sz): _pay_draw(ci, sz, title, _pkg_items(id, true) if id != "" else pics, id))   # Modified: C-191 / C-157 — 작은 칸과 글 → 상품 그림
	if what != "":
		var tl := Label.new()
		tl.text = what
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(tl)
	# Removed: for t in [["정가", "₩" + _won(list_price), 16, UiTheme.TEXT_DIM], ["할인", "-₩" + _won(list_price - pay), 16, UiTheme.TEXT_DIM], ["결제 금액", _won(pay) + "원", 24, UiTheme.GOLD]]:
	for t in [["정가", "₩" + _won(list_price), 18, UiTheme.TEXT_DIM], ["결제 금액", _won(pay) + "원", 28, UiTheme.GOLD]]:   # Modified: C-157 — 할인 줄은 정가에 그은 줄로
		var th := HBoxContainer.new()
		cv.add_child(th)
		for q in range(2):
			var tl := Label.new()
			tl.text = t[q]
			tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL if q == 0 else Control.SIZE_SHRINK_END
			tl.add_theme_font_size_override("font_size", t[2])
			tl.add_theme_color_override("font_color", t[3])
			th.add_child(tl)
			if q == 1 and t[0] == "정가" and pay < list_price:   # Added: C-157
				tl.draw.connect(func(): tl.draw_line(Vector2(-3, tl.size.y * 0.55), Vector2(tl.size.x + 3, tl.size.y * 0.55), Color("ff6a5a"), 3.0))
	dlg.ok_button_text = "%s원 결제하기" % _won(pay)
	dlg.cancel_button_text = "취소"
	add_child(dlg)
	dlg.confirmed.connect(func():
		dlg.hide()   # Added: 결제창을 먼저 닫아야 보상 창을 띄울 수 있음 (단독 창 하나만)
		Packages.cover(game, list_price)
		on_paid.call()
		_sfx("click")
		# Removed: battle_view.flash("결제 완료!  " + title)   # C-322 — 바로 뜨는 보상 창과 같은 알림이 두 번
		_refresh()
		dlg.queue_free())
	dlg.canceled.connect(dlg.queue_free)
	dlg.popup_centered()


static func _won(x: float) -> String:   # Added: 결제 금액 표기 — 천 단위 쉼표 (33,000), 0 이면 "0"
	var t := str(int(roundf(x)))
	var out := ""
	while t.length() > 3:
		out = "," + t.right(3) + out
		t = t.left(t.length() - 3)
	return t + out


# Added: 장르 공통 — 상황에 맞는 한정 패키지 팝업 (승급 직후·새 월드·같은 보스에 막힘)
# Removed: const OFFERS := [["pkg_tier", "승급 축하! 승급 단마다 한 번 열리는 한정 패키지"], ["pkg_world", "새 월드 도착! 월드마다 한 번 열리는 진입 패키지"], ["wall_support", "보스에 막혔나요? 오늘 하루 한정 성장 지원"]]
# Removed: const OFFERS := [["pkg_tier", "승급 축하 패키지"], ["pkg_world", "새 월드 패키지"], ["wall_support", "오늘 하루 한정"]]   # Modified: C-24 — 글 줄임
# Removed: const OFFERS := [["pkg_tier", "한정 패키지"], ["pkg_world", "한정 패키지"], ["wall_support", "오늘 하루 한정"]]   # Modified: C-279 — 제목과 리본에 비슷한 이름이 두 번 나오던 것 / C-24 — 글 줄임
const OFFERS := ["comp_new_1", "season_step_1"]   # Modified: BM — 한정 패키지(Packages.LIMITED) 다음에 띄우는 것
var _offer_ms := -999999   # Added: BM — 자동으로 뜨는 패키지 창 사이 45초


# Added: 지금 열려 있는 창이 있는지 (자동 팝업은 다른 창이 없을 때만)
var _pending_reveal := 0   # Added: 띄우지 못한 월드 개방 공개 창


# Removed: func _modal_open() -> bool:
func _modal_open(cuts := true) -> bool:   # Modified: C-96 — cuts: 등장 장면도 셈
	for w in get_children():
		if cuts and w.has_meta("cut"):   # Added: C-85 — 새 동료 등장 장면 도중에 자동 창이 끼어들던 것
			return true
		if w is Window and w.visible:
			return true
	return false


var _back_shown := false   # Added: C-628 — 복귀 선물이 든 우편을 띄웠는지
var _attend_wait := true   # Modified: C-622 (false) — 저장이 없는 첫 실행에는 켜 주는 곳이 없어 첫날 출석 창이 안 뜨던 것   # Added: C-151
var _modal_ms := -999999   # Added: C-609 — 창이 떠 있던 마지막 때


func _check_offers(gm) -> void:
	if not _ready_done or (gm.ended and not gm.cutscene_seen):   # Modified: P-24
		return
	# Removed: for w in get_children(): if w is Window and w.visible: return
	if _modal_open():   # Modified: 다른 창이 열려 있으면 다음에 (독점 창 중복 오류·창 뒤에 숨는 것 방지)
		_modal_ms = Time.get_ticks_msec()
		return
	if battle_view.in_contest() or battle_view._world_t > 0.0:   # Added: C-610 — 레이드·탑 전투와 환생·새 월드 연출이 끝난 뒤에 (첫 환생 연출을 0.1초 만에 패키지 창이 덮던 것)
		return
	if Time.get_ticks_msec() - _modal_ms < 300:   # Added: C-609 — 닫힌 창에 이어 뜨는 보상 창 뒤에 깔리지 않게
		return
	if page_area.visible and page_title.text != HOME_PAGE:   # Added: C-152 — 소환·장비 화면을 보는 중에 출석·패키지 창이 덮던 것
		return
	# Removed: if _attend_wait and gm.quest_idx > 1:
	if _attend_wait and (gm.quest_idx > 1 or gm.loops > 0):   # Modified: C-609 (_ready 와 같은 조건)   # Added: C-151 — 첫 소환까지 마친 뒤
		_attend_wait = false
		if Daily.attend_ready(gm):
			_attend_popup()
			return
	if not _back_shown and gm.inbox.any(func(m): return m[0] == "복귀 선물"):   # Added: C-628 — 쉬고 온 사람에게 유료 복귀 패키지만 창으로 띄우고 무료 복귀 선물은 우편의 점뿐이던 것 → 우편을 먼저 한 번
		_back_shown = true
		_mail_popup()
		return
	# Removed: if gm.quest_idx < 5 and gm.loops == 0:   # Added: C-151 — 게임을 익히기도 전(53초)에 패키지 창이 뜨던 것
	if (gm.quest_idx < 5 or gm.best < 100) and gm.loops == 0:   # Modified: C-164 — 퀘스트가 빨라져도 패키지 창은 1-100 뒤에   # Added: C-151 — 게임을 익히기도 전(53초)에 패키지 창이 뜨던 것
		return
	if Time.get_ticks_msec() - _offer_ms < 45000:   # Added: BM
		return
	for id: String in Packages.LIMITED.keys() + OFFERS:   # Modified: BM
		var key: String = id + Packages.key_of(gm, id)   # Modified: BM
		if _offered.has(key) or not Packages.can_buy(gm, id):
			continue
		_offered[key] = true
		# Removed: if id == "pkg_world" and gm.g < Formulas.STAGES:   # 첫 월드에서는 띄우지 않음
		if (id == "comp_new_1" and gm.max_g <= Formulas.STAGES) or (id == "season_step_1" and gm.day <= Passes.SEASON_DAYS):   # Modified: BM — 첫 월드·첫 시즌에서는 띄우지 않음
			continue
		var dlg := ConfirmationDialog.new()
		dlg.title = "한정 패키지"
		# Removed: dlg.dialog_text = "%s\n\n%s\n구성: %s\n정가 ₩%s" % [o[1], gm.products[id]["name"], Packages.contents(gm, id), _won(Packages.price(gm, id))]
		# Removed: dlg.dialog_text = "%s\n%s" % [gm.products[id]["name"], Packages.contents(gm, id)]   # Modified: C-24 — 글 줄임
		_offer_ms = Time.get_ticks_msec()   # Added: BM
		dlg.title = "한정 패키지" if Packages.LIMITED.has(id) else "신규 동료" if id == "comp_new_1" else "새 시즌"   # Modified: BM / C-59 — 글 두 줄 → 이름과 구성품 그림
		var ov := VBoxContainer.new()
		ov.custom_minimum_size.x = 380
		ov.add_theme_constant_override("separation", 10)
		dlg.add_child(ov)
		var ol := Label.new()
		ol.text = gm.products[id]["name"]
		ol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ol.add_theme_font_size_override("font_size", 22)
		ol.add_theme_color_override("font_color", UiTheme.GOLD)
		# Removed: ov.add_child(ol)
		ol.free()
		_pop_scene(ov, Vector2(540, 250), func(ci, sz): _offer_draw(ci, sz, _pkg_name(id), id))   # Modified: C-151 — 이름 한 줄 → 상점 주인이 있는 장면
		_pkg_pics(ov, id)
		# Removed: dlg.ok_button_text = "보러 가기"
		dlg.ok_button_text = "₩" + _won(Packages.price(gm, id))   # Modified: C-59
		dlg.cancel_button_text = "다음에"
		add_child(dlg)
		dlg.confirmed.connect(func(): dlg.queue_free(); _buy_package(id))
		dlg.canceled.connect(dlg.queue_free)
		dlg.popup_centered()
		return   # 한 번에 하나만


func _perk_draw(ci: CanvasItem, id: String, foot: Vector2, k: float) -> void:   # Added: C-176 — 영구 상품 그림: 용사가 입은 모습, 배속 화살표, 지운 광고판
	# Removed: if id in ["costume", "wings", "mount"]:
	# C-346 — 왕관·날개 없앰
	# Removed: if id == "costume":   # Added: C-345 — 온몸을 그려 왕관이 거의 안 보이던 것 → 상반신을 크게
	# Removed: 	var hp: Array = BattleView.HERO_PIC["hero"]
	# Removed: 	var hr: Rect2 = battle_view._hero_rect("hero", foot, k * 1.8)
	# Removed: 	hr.position.y = foot.y - hr.size.y * 0.55
	# Removed: 	var htx := UiTheme.sprite("hero")
	# Removed: 	ci.draw_texture_rect_region(htx, Rect2(hr.position, hr.size * Vector2(1, 0.55)), Rect2(Vector2.ZERO, htx.get_size() * Vector2(1, 0.55)))
	# Removed: 	var ct := UiTheme.sprite("cos_crown")
	# Removed: 	var cw: float = hr.size.y * hp[6]
	# Removed: 	var ch := cw * ct.get_height() / ct.get_width()
	# Removed: 	ci.draw_texture_rect(ct, Rect2(hr.position + hr.size * Vector2(hp[2], hp[3]) - Vector2(cw * 0.5, ch * 0.72), Vector2(cw, ch)), false)
	# Removed: 	return
	# Removed: if id == "wings":   # Modified: C-345 / C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
	# Removed: 	battle_view.draw_hero(ci, foot, k, {id: true})
	# Removed: 	return
	var m := foot - Vector2(0, 72.0 * k)
	var tex := UiTheme.icon("res://assets/art/%s.png" % ("perk_speed" if id == "speed2x" else "perk_ad"), roundi(150 * k))   # Modified: C-496 — 평평한 도형 → 다른 상품처럼 입체 그림
	ci.set_meta("perk", tex)
	ci.draw_texture_rect(tex, Rect2(m - tex.get_size() / 2.0, tex.get_size()), false)
	if id == "speed2x":
		_pic_text(ci, m + Vector2(34, 66) * k, "x2", roundi(38 * k), Color.WHITE)
	# Removed: if id == "speed2x":
	# Removed: for d: float in [-46.0, 6.0]:
	# Removed: var tri := PackedVector2Array([m + Vector2(d, -44) * k, m + Vector2(d + 48.0, 0) * k, m + Vector2(d, 44) * k])
	# Removed: ci.draw_colored_polygon(tri, UiTheme.GOLD)
	# Removed: tri.append(tri[0])
	# Removed: ci.draw_polyline(tri, Color("5a3208"), 4.0 * k, true)
	# Removed: _pic_text(ci, m + Vector2(30, 56) * k, "x2", roundi(34 * k), Color.WHITE)
	# Removed: return
	# Removed: ci.draw_style_box(UiTheme.box(Color("f4ecd8"), Color("5a3208"), 10, 4), Rect2(m - Vector2(62, 38) * k, Vector2(124, 76) * k))
	# Removed: var fs := roundi(46 * k)
	# Removed: var w := get_theme_default_font().get_string_size("AD", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	# Removed: ci.draw_string(get_theme_default_font(), m + Vector2(-w / 2.0, 17.0 * k), "AD", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("4a3a5c"))
	# Removed: ci.draw_arc(m, 54.0 * k, 0.0, TAU, 40, Color("e23b30"), 10.0 * k, true)
	# Removed: ci.draw_line(m + Vector2.from_angle(-2.4) * 54.0 * k, m + Vector2.from_angle(0.74) * 54.0 * k, Color("e23b30"), 10.0 * k, true)


func _pay_draw(ci: CanvasItem, sz: Vector2, nm: String, items: Array, id := "") -> void:   # Added: C-157 — 결제창: 배경, 빛살, 큰 구성품(없으면 상점 주인), 리본 이름
	var bg := UiTheme.backdrop(game.pool_world())
	var kept := [bg]
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.5, 0.45, 0.6))
	var t := Time.get_ticks_msec() / 1000.0
	UiTheme.rays(ci, Vector2(sz.x / 2.0, sz.y * 0.4), sz.x * 0.6, Color(1.0, 0.85, 0.4, 0.7), t)
	if id in PlayerGame.ONE_TIME:   # Added: C-176 — 입은 모습
		items = []
		_perk_draw(ci, id, Vector2(sz.x / 2.0, sz.y - 58.0), 1.1)
	elif items.is_empty():
		var npc := UiTheme.sprite("npc_shop")
		kept.append(npc)
		var ns := npc.get_size() * (sz.y - 30.0) / npc.get_height()
		ci.draw_texture_rect(npc, Rect2((sz.x - ns.x) / 2.0, 12, ns.x, ns.y), false)
	var step := minf(150.0, sz.x / maxf(items.size(), 1))
	var bw := minf(128.0, step - 8.0)   # Added: C-599 — 구성품마다 칸
	for i in range(items.size()):
		# Removed: var tex := UiTheme.icon(_art_path(items[i][0]), 112)
		var tex := UiTheme.icon(_art_path(items[i][0]), int(minf(108.0, bw - 12.0)))   # Modified: C-599
		kept.append(tex)
		var x := sz.x / 2.0 + (i - (items.size() - 1) / 2.0) * step
		# Removed: if items[i].size() > 2:   # Added: C-576 — 등급 상자
			# Removed: var rc: Color = Codex.rarities[items[i][2]]["color"]
			# Removed: ci.draw_style_box(UiTheme.box(_deep(rc, 0.55), rc, 10, 4), Rect2(x - 62.0, 12, 124, 124))
		var graded: bool = items[i].size() > 2   # Modified: C-599 — 등급 없는 구성품은 칸이 없고 등급 딱지도 빠져 있던 것 → 제안 창·상점과 같은 칸
		var rc: Color = Codex.rarities[items[i][2]]["color"] if graded else UiTheme.GOLD.darkened(0.35)
		ci.draw_style_box(UiTheme.box(_deep(rc, 0.55) if graded else Color("171b30"), rc, 10, 4 if graded else 2), Rect2(x - bw / 2.0, 14, bw, 148))
		ci.draw_texture_rect(tex, Rect2(Vector2(x, 76.0 + 4.0 * sin(t * 2.4 + i)) - tex.get_size() / 2.0, tex.get_size()), false)
		var w := get_theme_default_font().get_string_size(items[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		_pic_text(ci, Vector2(x - w / 2.0, 152), items[i][1], 22, Color.WHITE)
		if graded:   # Added: C-599
			var rn: String = Codex.rarities[items[i][2]]["name"]
			var rnw := get_theme_default_font().get_string_size(rn, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
			ci.draw_style_box(UiTheme.box(rc, rc, 7, 0), Rect2(x - bw / 2.0 - 4.0, 6, rnw + 14.0, 26))
			ci.draw_string(get_theme_default_font(), Vector2(x - bw / 2.0 + 3.0, 26), rn, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("14162a"))
	ci.set_meta("kept", kept)
	var rw := get_theme_default_font().get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	UiTheme.ribbon(ci, Vector2(sz.x / 2.0, sz.y - 34.0), minf(maxf(240.0, rw + 60.0), sz.x - 50.0), 44.0, Color("b8322c"))
	_mid_text(ci, sz.y - 26.0, sz.x, nm, 24, Color(1.0, 0.92, 0.6))


static func _hms(n: int) -> String:   # Added: BM — 5:59:12
	return "%d:%02d:%02d" % [n / 3600, n / 60 % 60, n % 60]


func _offer_draw(ci: CanvasItem, sz: Vector2, nm: String, id := "") -> void:   # Added: C-151 — 한정 패키지: 월드 배경, 금빛 빛살, 상점 주인, 리본 이름
	var bg := UiTheme.backdrop(game.pool_world())
	# Removed: var tex := UiTheme.sprite("npc_shop")
	var tex: Texture2D = load(Companions.illust(game, Packages.hero_of(game, id))) if id.begins_with("comp_new") or id == "lim_hero" else UiTheme.sprite("npc_shop")   # Modified: BM — 동료 패키지는 그 동료 그림
	ci.set_meta("kept", [bg, tex])
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.5, 0.45, 0.6))
	var t := Time.get_ticks_msec() / 1000.0
	UiTheme.rays(ci, Vector2(sz.x / 2.0, sz.y * 0.42), sz.x * 0.62, Color(1.0, 0.85, 0.4, 0.7), t)
	var ts := tex.get_size() * minf(sz.x * 0.8 / tex.get_width(), (sz.y - 24.0) / tex.get_height()) * Vector2(1.0, 1.0 + 0.008 * sin(t * 2.2))
	ci.draw_texture_rect(tex, Rect2(sz.x / 2.0 - ts.x / 2.0, sz.y - 16.0 - ts.y, ts.x, ts.y), false)
	var w := get_theme_default_font().get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	UiTheme.ribbon(ci, Vector2(sz.x / 2.0, sz.y - 40.0), maxf(260.0, w + 70.0), 48.0, Color("b8322c"))
	_mid_text(ci, sz.y - 31.0, sz.x, nm, 26, Color(1.0, 0.92, 0.6))
	if Packages.LIMITED.has(id):   # Added: BM — 남은 시간
		var lt := _hms(Packages.secs(game, id))
		var lw := get_theme_default_font().get_string_size(lt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		ci.draw_style_box(UiTheme.box(Color("b8322c"), Color("ffe08a"), 10, 2), Rect2(sz.x - lw - 34.0, 10, lw + 24.0, 38))
		_pic_text(ci, Vector2(sz.x - lw - 22.0, 37), lt, 24, Color.WHITE)


static func _short_pct(x: float) -> String:   # Added: C-184 — 8.00 → 8, 4.65 → 4.7, 0.034 → 0.03
	return ("%.0f" % x) if x >= 10.0 else ("%.1f" % x).trim_suffix(".0") if x >= 1.0 else "%.2f" % x


var guide_hand: TextureRect   # Added: C-151 — 첫 퀘스트 다섯 개 동안 누를 곳을 가리키는 손


func _hand_target() -> Button:
	# Removed: if game.quest_idx >= 5 or game.loops > 0 or battle_view.in_contest() or _modal_open():
	if game.loops == 1 and game.traits.is_empty() and not _modal_open():   # Added: C-220 — 첫 환생 뒤 열린 특성 화면에서 첫 포인트 쓸 곳
		for tid in PlayerGame.TRAIT_ORDER:
			if game.can_buy_trait(tid):
				return trait_buttons[tid]
	if game.loops > 0 or battle_view.in_contest() or _modal_open():   # Modified: C-166
		return null
	if game.quest_idx in [5, 6] and (Tutorial.quest_ready(game) or Tutorial.quest_def(game)[0] == "dungeon"):   # Added: C-219 — 첫 던전 소탕까지는 안내 (한 시간 내내 안 끝나던 퀘스트)
		if not Tutorial.quest_ready(game):
			for db in dg_btns:
				if db.is_visible_in_tree() and not db.disabled:
					return db
		return quest_btn
	# Removed: if game.quest_idx >= 5:
	# Removed: if game.quest_idx >= (5 if _at_wall() else 10):   # Modified: C-396 — 둘째 바퀴(5~9번)도 첫 바퀴처럼 안내: 손이 끊겨 "강화 1회"가 몇 분씩 0/1 이던 것 / Added: C-166 — 초반에 다이아를 쥔 채 막히면 [강해지기], 소환 화면에서는 [10회]
	if _at_wall() and game.quest_idx >= 5:   # Modified: C-406 — 첫 환생까지 퀘스트도 안내: 14번 "강화 1회"가 17분부터 첫 환생 뒤까지 0/1 이던 것
		# Removed: if game.best >= 1000 or game.gems < 1000.0 or not _at_wall():
		# Removed: if game.best >= 1000 or (game.gems < 1000.0 and not _gold_rich()) or not _at_wall():   # Modified: C-218 — 골드만 쌓여 있어도
			# Removed: return null
		if not _at_wall():   # Modified: C-220 — 1-1000 뒤로 손이 사라져 다이아 4천을 쥔 채 첫 환생도 못 하던 것 → 첫 환생까지
			return null
		if game.gems < 1000.0 and not _gold_rich():
			return btn_prestige if game.marks_preview() >= 3 else null
		# Removed: for wb in pull_btns:
			# Removed: if wb[1] == 10 and wb[0].is_visible_in_tree():
				# Removed: return wb[0]
		# Removed: return grow_btn
		# 전투 화면이 가려져 [강해지기]가 안 보이면 퀘스트의 [이동]으로
		return _wall_pull(grow_btn if grow_btn.is_visible_in_tree() or Tutorial.quest_page(game) != "성장" else quest_btn)   # Modified: C-218
		# Removed: return null
	if Tutorial.quest_ready(game):
		return quest_btn
	var k: String = Tutorial.quest_def(game)[0]
	if k in ["stage", "kill"]:   # 지켜보는 퀘스트: 막혔을 때만
		# Removed: return quest_btn if _at_wall() else null
		if not _at_wall() and _gold_rich():   # Added: C-218 — 처치를 기다리는 3분 동안 골드 5만이 놀던 것
			return grow_all_btn if grow_all_btn.is_visible_in_tree() else quest_btn
		if not _at_wall() and game.quest_idx >= 5 and game.gems >= 100 * PlayerGame.PULL_GEMS:   # Added: C-606 — 막히지 않으면 소환을 권하지 않아, 첫날 15분 동안 다이아 3만 개를 쥔 채 전투력이 그대로이던 것
			return _wall_pull(menu_btns["소환"])
		return _wall_pull(quest_btn) if _at_wall() else null   # Modified: C-218 — 소환 화면에 와 있어도 [이동]만 가리켜 다이아 3만 개를 쥔 채 제자리를 돌던 것
	# Removed: if k == "grow" and Companions.discovered(game) == 0:
	if k == "grow" and (Companions.discovered(game) == 0 or Tutorial.quest_page(game) == "소환"):   # Modified: C-407   # Added: C-165 — 동료를 뽑으러 온 소환 화면에서 [바로 가기]로 되돌려 보내던 것
		for gb in pull_btns:
			if gb[1] == 10 and gb[0].is_visible_in_tree():
				return gb[0]
	if quest_btn.visible and not (k == "upg" and page_area.visible):
		return quest_btn
	if k == "pulls":   # 지금 보이는 소환 칸의 [10회]
		for sys in range(ad_free_buttons.size()):   # Added: C-482 — 무료가 금색인데 손은 다이아 [10회]를 가리키던 것
			if ad_free_buttons[sys].is_visible_in_tree() and Ads.free_pull_ready(game, sys):
				return ad_free_buttons[sys]
		for pb in pull_btns:
			if pb[1] == 10 and pb[0].is_visible_in_tree():
				return pb[0]
	# Removed: return {"upg": grow_all_btn, "grow": comp_ui.get("up" if Companions.discovered(game) > 0 else "go")}.get(k)   # 동료가 없으면 소환부터
	var to: Button = {"upg": grow_all_btn, "grow": comp_ui.get("up" if Companions.discovered(game) > 0 else "go")}.get(k)   # 동료가 없으면 소환부터
	return null if to != null and to.disabled else to   # Modified: C-354 — 골드가 모일 때까지 꺼진 단추를 가리키지 않게


func _gold_rich() -> bool:   # Added: C-218 — 능력치를 여덟 번쯤 올릴 골드 (한 번 값마다 손이 깜빡이지 않게)
	var i := game.best_stat()
	return i >= 0 and game.gold >= 8.0 * game.stat_cost(i)


func _wall_pull(go: Button) -> Button:   # Added: C-218 — 막혔을 때 소환 화면이면 지금 살 수 있는 가장 큰 소환, 아니면 go
	if grow_dg_btn.is_visible_in_tree() and (game.can_promote() or (game.dungeon_available() and game.best >= (game.tier + 1) * CheatModel.ZONE)):   # Added: C-406 — [강해지기]가 권한 승급 던전에 와도 손이 다시 [강해지기]를 가리켜 맴돌던 것
		return grow_dg_btn
	if dg_all.is_visible_in_tree() and not dg_all.disabled:   # Added: C-518 — [강해지기]가 던전으로 보내 놓고 손은 다시 [강해지기]를 가리켜 맴돌던 것
		return dg_all
	for lb in sumlv_btns:   # Added: C-519 — 소환 확률이 오르는 레벨 업부터
		if lb.is_visible_in_tree() and not lb.disabled:
			return lb
	for sys in range(ad_free_buttons.size()):   # Added: C-219 — 다이아를 모두 한 종류에 쓰던 것 → 무료부터, 그다음은 가장 적게 뽑은 종류의 탭
		if ad_free_buttons[sys].is_visible_in_tree() and game.gems >= 1000.0:
			if Ads.free_pull_ready(game, sys):
				return ad_free_buttons[sys]
			if _weak_system() != sys:
				return summon_tabs[SUMMON_ORDER.find(_weak_system())]
	for n in [100, 10]:
		for pb in pull_btns:
			if pb[1] == n and pb[0].is_visible_in_tree() and game.gems >= n * PlayerGame.PULL_GEMS:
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
		# Removed: guide_hand.texture = UiTheme.icon("res://assets/art/hand.png", 84)
		guide_hand.texture = UiTheme.icon("res://assets/art/hand.png", 64)   # Modified: C-184
		guide_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
		guide_hand.z_index = 30
		guide_hand.rotation = -0.35
		add_child(guide_hand)
	# Removed: guide_hand.visible = b != null and not b.disabled and b.is_visible_in_tree()
	# Removed: guide_hand.visible = b != null and not b.disabled and b.is_visible_in_tree() and not (more_grid.visible and not more_grid.is_ancestor_of(b))   # Modified: C-180 — 더보기 위에 겹치던 것
	guide_hand.visible = not (sleep_layer != null and sleep_layer.visible) and b != null and not b.disabled and b.is_visible_in_tree() and not (more_grid.visible and not more_grid.is_ancestor_of(b))   # Modified: C-291 — 절전 화면 위에 손이 떠 있던 것
	if guide_hand.visible:
		# Removed: guide_hand.global_position = b.global_position + b.size * Vector2(0.62, 0.62) + Vector2(0, 7.0 + 7.0 * sin(Time.get_ticks_msec() * 0.007))
		# Removed: guide_hand.global_position = b.global_position + b.size * Vector2(0.62, 0.86) + Vector2(0, 5.0 + 5.0 * sin(Time.get_ticks_msec() * 0.007))   # Modified: C-184 — 단추 글자를 가리던 것
		guide_hand.global_position = b.global_position + b.size * (Vector2(0.66, 0.3) if b.size.x > 300.0 else Vector2(0.62, 0.86)) + Vector2(0, 5.0 + 5.0 * sin(Time.get_ticks_msec() * 0.007))   # Modified: C-184 — 단추 글자를 가리던 것 / C-597 — 넓은 단추는 글자 오른쪽 안을 짚음: 손이 아래의 잠긴 [모험]을 가리키는 듯 보이던 것
		# Removed: guide_hand.global_position.x = minf(guide_hand.global_position.x, size.x - 104.0)   # 화면 밖으로 잘리지 않게
		guide_hand.global_position.x = minf(guide_hand.global_position.x, global_position.x + size.x - 80.0)   # 화면 밖으로 잘리지 않게   # Modified: C-184
		guide_hand.global_position.y = minf(guide_hand.global_position.y, global_position.y + size.y - 76.0 + 5.0 * sin(Time.get_ticks_msec() * 0.007))   # Added: C-606 — 맨 아래 메뉴를 가리킬 때 화면 밖으로 잘리지 않게
		var side: bool = b == quest_btn   # Added: C-376 — 퀘스트 [받기] 바로 아래의 [X]·[전투 보기]를 가리던 것 → 왼쪽에서 가리킴
		guide_hand.pivot_offset = Vector2(32, 32) if side else Vector2.ZERO
		guide_hand.rotation = 1.4 if side else -0.35
		if side:
			var sx: float = quest_gem.global_position.x - b.global_position.x if quest_gem.visible else 0.0   # Added: C-381 — [이동]일 때 옆의 보상 수를 가리던 것
			guide_hand.position = b.global_position - global_position + Vector2(sx - 68.0 - 5.0 * sin(Time.get_ticks_msec() * 0.007), b.size.y / 2.0 - 32.0)


func _menu_key(title: String) -> String:   # Added: 묶음 안 페이지(던전 등)는 묶음 이름으로
	if Packages.MENU_PKG.has(title):
		return title
	for gnm in GROUPS:
		if GROUPS[gnm].has(title):
			return gnm
	return ""


# Added: C-22 — 패키지 구성품을 [그림 + 수량] 칸으로 (상점 줄·메뉴 패키지 창 공용)
# Removed: const PKG_ART := {"speed2x": "tab_설정", "ad_remove": "tab_이벤트", "costume": "face_hero", "wings": "cos_wings", "mount": "hero_ride"}
# Removed: const PKG_ART := {"speed2x": "tab_설정", "ad_remove": "tab_이벤트", "costume": "face_hero", "wings": "cos_wings"}   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
const PKG_ART := {"speed2x": "tab_설정", "ad_remove": "tab_이벤트"}   # Modified: C-346 — 왕관·날개 없앰

func _pkg_value(parent: Node, id: String) -> Control:   # Added: C-70 — 어느 상품이 이득인지 (장르 공통 "효율 n%" 표시)
	var n := Packages.value(game, id)
	if n < 150:
		return null
	# Removed: var l := Label.new()
	# Removed: l.text = "효율\n%d%%" % n
	# Removed: l.custom_minimum_size.x = 64
	# Removed: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Removed: l.add_theme_font_size_override("font_size", 16)
	# Removed: l.add_theme_color_override("font_color", UiTheme.GOLD if n >= 300 else Color("7dff8a"))
	# Removed: parent.add_child(l)
	var pc := PanelContainer.new()   # Modified: C-131 — 초록 글 → 장르 공통 빨간 할인표
	var sb := UiTheme.box(Color("d8342c") if n >= 300 else Color("e07a1f"), Color("ffe08a"), 10, 2)
	sb.set_content_margin_all(5)
	pc.add_theme_stylebox_override("panel", sb)
	pc.custom_minimum_size.x = 72
	pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -4)
	pc.add_child(v)
	for tx in [["효율", 14], ["%d%%" % n, 22]]:
		var l := Label.new()
		l.text = tx[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", tx[1])
		v.add_child(l)
	return pc


func _grid3(parent: Node) -> GridContainer:   # Added: C-97 — 화면 폭을 똑같이 나누는 세 칸
	var g3 := GridContainer.new()
	g3.columns = 3
	g3.add_theme_constant_override("h_separation", 6)
	g3.add_theme_constant_override("v_separation", 6)
	if parent != null:
		parent.add_child(g3)
	return g3


func _gem_art(n: float) -> String:   # Added: C-80 — 다이아 양에 맞는 그림 (tools/gen_gem_packs.py)
	return "gem_pack_%d" % (1 + [2000.0, 20000.0, 50000.0, 100000.0].filter(func(x): return n >= x).size())   # Modified: P-4 — 다이아 상품 다섯 개가 모두 다른 그림이 되게


func _shop_go(tab: String) -> void:   # Added: C-156 — 상점 탭 고르기
	shop_tab = tab
	(_find_page("상점") as ScrollContainer).scroll_vertical = 0   # Added: C-236 — 앞 탭에서 내린 자리 그대로 열리던 것
	for b in shop_tab_btns:
		b.button_pressed = b.get_meta("k") == tab
	_refresh()


func _pkg_tile(parent: Node, id: String, big: bool, buy: Callable) -> Array:   # Added: C-156 — 배경 위 구성품, 이름·한도, 값 [카드, 글, 버튼]
	var cv := _card(parent)
	var box: Control = cv.get_parent()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var world := 1 + Packages.ids(Packages.CATALOG[id][0]).find(id) % 10
	var pics := HBoxContainer.new()
	# Removed: pics.alignment = BoxContainer.ALIGNMENT_CENTER if big or Packages.value(game, id) < 150 else BoxContainer.ALIGNMENT_BEGIN   # 좁은 카드에서 할인표가 그림을 가리지 않게
	pics.alignment = BoxContainer.ALIGNMENT_CENTER if (big and _pkg_items(id).size() < 2) or Packages.value(game, id) < 150 else BoxContainer.ALIGNMENT_BEGIN   # Modified: C-190 — 구성품이 둘이면 할인표에 가리던 것 / 좁은 카드에서 할인표가 그림을 가리지 않게
	pics.custom_minimum_size.y = 104
	cv.add_child(pics)
	box.set_meta("pics", pics)   # Added: C-183
	# Removed: _pkg_slots(pics, id, big)
	if id in PlayerGame.ONE_TIME:   # Modified: C-176 — 영구 상품은 작은 아이콘 대신 용사가 입은 모습
		pics.custom_minimum_size.y = 150
		pics.set_meta("small", 150)   # Added: C-278 — 크게 볼 때 화면 아래 절반이 비던 것
		pics.set_meta("big", 250)
		banner_pics.append(pics)
	else:
		if id == "cos_week":   # Added: C-489 — 입은 모습을 크게
			pics.custom_minimum_size.y = 150
			pics.alignment = BoxContainer.ALIGNMENT_BEGIN
		_pkg_slots(pics, id, big)
	box.draw.connect(func():
		if not pics.visible:   # Added: C-183 — 다 산 칸은 그림을 접음
			return
		var bg := UiTheme.backdrop(world)
		box.set_meta("bg", bg)
		var r := Rect2(4, 4, box.size.x - 8, pics.position.y + pics.size.y + 8)
		var ts := bg.get_size()
		# Removed: var hh := ts.x * r.size.y / r.size.x
		var ww := minf(ts.x, ts.y * r.size.x / r.size.y)   # Modified: C-176 — 높은 칸에서 배경 밖까지 잘라 줄무늬가 생기던 것
		var hh := ww * r.size.y / r.size.x
		box.draw_texture_rect_region(bg, r, Rect2((ts.x - ww) / 2.0, minf(ts.y * 0.45, ts.y - hh), ww, hh), Color(0.7, 0.65, 0.85))
		if id == "cos_week" and _cos_id() != "":   # Added: C-489
			var ct: Texture2D = load("res://assets/art/comp_%s_cos.png" % _cos_id())
			box.set_meta("cos", ct)
			var cs := ct.get_size()
			var cw := r.size.y * 1.25
			box.draw_texture_rect_region(ct, Rect2(r.end.x - cw - 90.0, r.position.y, cw, r.size.y), Rect2(0, 0, cs.x, cs.x * r.size.y / cw))
		if id in PlayerGame.ONE_TIME:   # Added: C-176
			# Removed: _perk_draw(box, id, Vector2(box.size.x / 2.0, pics.position.y + pics.size.y + 2.0), 0.95))
			_perk_draw(box, id, Vector2(box.size.x / 2.0, pics.position.y + pics.size.y + 2.0), 0.95 * minf(pics.size.y / 150.0, 1.5)))   # Modified: C-278
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cv.add_child(l)
	var pb := _btn(cv, "", buy)
	pb.custom_minimum_size.y = 48
	var bdg := _pkg_value(box, id)
	if bdg != null:
		bdg.size_flags_horizontal = Control.SIZE_SHRINK_END
		bdg.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		bdg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pb.set_meta("badge", bdg)
	return [box, l, pb]


func _gem_card(parent: Node, id: String) -> void:   # Added: C-80 — 그림, 양, 값
	var cv := _card(parent)
	var box: Control = cv.get_parent()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var n: float = game.products[id]["diamonds"] * Packages.GEM_MULT
	var ic := TextureRect.new()
	ic.texture = UiTheme.icon("res://assets/icons/%s.png" % _gem_art(n), 124)   # Modified: C-143 — 크게 볼 때 그림도 크게
	ic.custom_minimum_size.y = 78   # Modified: C-483 (90) — 영구 상품을 다 사면 아랫줄 단추가 잘리던 것
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.set_meta("small", 78)   # Modified: C-483 (90)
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
	pl.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
	pl.add_theme_color_override("font_color", UiTheme.GOLD)
	cv.add_child(pl)
	var pb := _btn(cv, "", func(): _buy_package(id))
	pb.custom_minimum_size.y = 48
	pkg_rows[id] = [box, pl, pb]
	pkg_cat[id] = "다이아"


static func _art_path(n: String) -> String:   # Added: BM — 아이콘 이름이나 그림 경로
	return n if n.begins_with("res://") else "res://assets/icons/%s.png" % n


func _pkg_name(id: String) -> String:   # Added: BM — 시즌 상품은 지금 시즌 이름으로
	if id == "lim_hero":
		return "%s %s 기념" % [_comp_short(Packages.hero_of(game, id)), "별 상승" if Companions.star(game, Packages.hero_of(game, id)) > 0 else "영입"]   # Modified: C-488
	if id == "cos_week" and _cos_id() != "":   # Added: C-489
		return "%s  %s" % [_comp_short(_cos_id()), Companions.info(_cos_id())["costume"]]
	return str(game.products[id]["name"]).replace("시즌", Passes.theme(Passes.season_of(game)))


func _cos_id() -> String:   # Added: C-489 — 코스튬 패키지의 동료 (이번 주에 샀으면 산 것)
	return Packages.last_cos if Packages.last_cos != "" and Packages.left(game, "cos_week") <= 0 else Packages.costume_of(game)


func _pkg_extra(id: String) -> Array:   # Added: BM — 확정 카드, 강화 재료, 신규 동료 [[그림, 글]]
	var ex: Dictionary = Packages.EXTRA.get(id, {})
	var out := []
	if ex.has("pick"):
		out.append(["sys_%d" % Packages.pick_sys(game, id), "확정 %d" % int(ex["pick"][1]), Codex.rarity_of_grade(maxi(game.pool_top() - 1, 0))])   # Modified: C-576 — 주는 등급 (packages.gd 와 같은 식)
	for e in ex.get("enh", []):
		out.append(["sys_%d" % e[0] if e[0] >= 0 else "tab_강화", "%s %d회" % [Enhance.TRACKS[e[1]], e[2]]])
	if ex.has("costume"):   # Added: C-489
		var cid := _cos_id()
		if cid != "":
			out.append(["res://assets/art/face_comp_%s_cos.png" % cid, "코스튬", int(Companions.info(cid)["rarity"])])   # Modified: C-576
	if ex.has("hero"):
		out.append([Companions.face(game, Packages.hero_of(game, id)), "확정 %d" % int(ex["hero"]), int(Companions.info(Packages.hero_of(game, id))["rarity"])])   # Modified: C-576
	return out


func _pkg_items(id: String, big := false) -> Array:   # Added: C-157 — _pkg_slots 에서 떼어 냄 [[그림, 글]]
	var items := []
	var dia: float = game.products[id]["diamonds"] * Packages.GEM_MULT
	if game.is_diamond_product(id) and not game.pkg_buys.has(id):   # Added: C-368 — 2000을 주는데 결제 창에는 1000이던 것
		dia *= 2.0
	if id in PlayerGame.ONE_TIME:
		items.append([PKG_ART[id], "영구"])
	elif dia > 0.0:
		# Removed: items.append([_gem_art(dia) if big else "cur_gem", ("~%s" % NumFmt.korean(dia * 3.0)) if id == "lucky_box" else NumFmt.korean(dia)])
		items.append([_gem_art(dia), ("%s~%s" % [NumFmt.korean(dia * Packages.LUCKY[id][2]), NumFmt.korean(dia * Packages.LUCKY[id][1])]) if Packages.LUCKY.has(id) else NumFmt.korean(dia)])   # Modified: C-357 — 패키지 창에서만 1만도 한 개짜리 그림이던 것
	if id == "pig":   # Added: C-634
		items.append(["res://assets/art/pig.png", NumFmt.korean(floorf(game.pig))])
	if Packages.SUB.has(id):   # Added: P-4
		items.append(["cur_gem", "매일 %s" % NumFmt.korean(Packages.SUB[id])])
		items.append(Packages.SUB_PERK[id])   # Added: C-431
	var ex: Dictionary = Packages.EXTRA.get(id, {})
	if ex.has("gold_h"):
		items.append(["cur_gold", "%d시간" % int(ex["gold_h"])])
	if ex.has("stone_days"):
		# Removed: items.append(["cur_stone", "%d일치" % int(ex["stone_days"])])
		items.append(["cur_stone", str(CheatModel.stone_per_day(game.tier) * int(ex["stone_days"]))])   # Modified: C-379 — "1일치"라 몇 개인지 사고 나서야 알던 것
	# Removed: if ex.has("pick"):
		# Removed: items.append(["sys_%d" % int(ex["pick"][0]), "확정 %d" % int(ex["pick"][1])])
	items += _pkg_extra(id)   # Modified: BM
	if id.begins_with("comp_new_") and not ex.has("hero"):   # Added: BM — 마지막 단계에 나오는 동료를 미리 보여 줌
		items.append([Companions.face(game, Packages.featured(game)), "5단계", int(Companions.info(Packages.featured(game))["rarity"])])   # Modified: C-576
	return items


func _pkg_slots(parent: Node, id: String, big := false) -> void:   # Modified: C-80 — big: 추천 상품은 그림을 크게
	# Removed: var items := []
	# Removed: var dia: float = game.products[id]["diamonds"] * Packages.GEM_MULT
	# Removed: if id in PlayerGame.ONE_TIME:
		# Removed: items.append([PKG_ART[id], "영구"])
	# Removed: elif dia > 0.0:
		# Removed: items.append([_gem_art(dia) if big else "cur_gem", ("~%s" % NumFmt.korean(dia * 3.0)) if id == "lucky_box" else NumFmt.korean(dia)])
	# Removed: var ex: Dictionary = Packages.EXTRA.get(id, {})
	# Removed: if ex.has("gold_h"):
		# Removed: items.append(["cur_gold", "%d시간" % int(ex["gold_h"])])
	# Removed: if ex.has("stone_days"):
		# Removed: items.append(["cur_stone", "%d일치" % int(ex["stone_days"])])
	# Removed: if ex.has("pick"):
		# Removed: items.append(["sys_%d" % int(ex["pick"][0]), "확정 %d" % int(ex["pick"][1])])
	var items := _pkg_items(id, big)   # Modified: C-157
	for it in items:
		var pc := PanelContainer.new()
		var psb := UiTheme.box(Color("171b30"), UiTheme.GOLD.darkened(0.35), 8, 2)
		if items.size() > 2:   # Added: C-561 — 글자를 키운 뒤(C-552) 효율 딱지가 세 번째 구성품을 가리던 것
			psb.content_margin_left = 4
			psb.content_margin_right = 4
		pc.add_theme_stylebox_override("panel", psb)
		pc.custom_minimum_size = Vector2((110 if items.size() != 2 else 100) if big else 80 if items.size() < 3 else 62, 0)   # Modified: C-561 (110, 70)   # Modified: BM — 셋이면 효율 딱지에 안 가리게 / C-80
		pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		parent.add_child(pc)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 0)
		pc.add_child(cv)
		if it.size() > 2:   # Added: C-576
			_rar_mark(pc, it[2])
			(pc.get_theme_stylebox("panel") as StyleBoxFlat).set_content_margin_all(5)
			if str(it[0]).begins_with("sys_"):   # 확정권은 월드가 열리면 등급이 오름
				pc.add_to_group("pkg_pick")
		var ic := TextureRect.new()
		ic.texture = UiTheme.icon(_art_path(it[0]), 72 if id == "pig" else 66 if big else 50)   # Modified: C-131 — 36 / C-80
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		cv.add_child(ic)
		var l := Label.new()
		l.text = it[1]
		if it[0] == "cur_stone":   # Added: C-379 — 승급하면 늘어나므로 다시 적음
			l.set_meta("pkg", id)
			l.add_to_group("pkg_stone")
		if id == "pig":   # Added: C-634 — 소환할 때마다 늘어나므로 다시 적음
			l.add_to_group("pkg_pig")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
		cv.add_child(l)


func _pkg_pics(parent: Node, id: String) -> void:   # Added: C-59 — 구성품 그림 칸을 가운데에 (결제창·한정 패키지 창)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	parent.add_child(h)
	_pkg_slots(h, id)


func _pkg_note(id: String) -> String:   # Added: C-59 — 그림 칸으로 못 보여 주는 것만
	# Removed: if id in PlayerGame.ONE_TIME or id == "lucky_box":
		# Removed: return Packages.contents(game, id)
	# Removed: if id == "lucky_box":   # Modified: C-157
		# Removed: return "10% 확률로 3배"
	if Packages.LUCKY.has(id):   # Modified: BM
		# Removed: return "%d%% 확률로 %d배" % [roundi(Packages.LUCKY[id][0] * 100.0), int(Packages.LUCKY[id][1])]
		var lk: Array = Packages.LUCKY[id]   # Modified: C-634 — 소환 패키지 창이 화면보다 넓어져 두 줄로 / C-632 — 무엇의 몇 배인지, 나머지는 얼마인지 없던 것 → 다이아 양과 확률
		var lb: float = game.products[id]["diamonds"] * Packages.GEM_MULT
		return "%s  %d%%\n%s~%s  %d%%" % [NumFmt.korean(lb * lk[1]), roundi(lk[0] * 100.0), NumFmt.korean(lb * lk[2]), NumFmt.korean(lb * lk[3]), roundi((1.0 - lk[0]) * 100.0)]
	if id == "pig":   # Added: C-634
		return "가득 참" if game.pig >= Packages.PIG_CAP else "%s / %s" % [NumFmt.korean(floorf(game.pig)), NumFmt.korean(Packages.PIG_CAP)]
	if id == "comp_star" or id == "comp_new_5":   # Added: BM — 누구인지
		return Companions.info(Packages.featured(game))["name"]
	if id == "pkg_newbie":   # Added: C-387 — 7일 뒤 사라지는데 남은 날이 없던 것
		return "%d일 남음" % (8 - game.day)
	if id in PlayerGame.ONE_TIME:
		var note := Packages.contents(game, id).trim_prefix(str(game.products[id]["name"])).strip_edges().trim_prefix("(").trim_suffix(")")
		return "" if note == "영구" else note
	# Removed: return "첫 구매 2배!" if game.is_diamond_product(id) and not game.pkg_buys.has(id) else ""
	return "첫 구매 2배" if game.is_diamond_product(id) and not game.pkg_buys.has(id) else ""


func _pkg_owned(gm: PlayerGame, id: String) -> bool:   # Added: C-46
	return id in PlayerGame.ONE_TIME and gm.owned[id]


func _pkg_text(id: String) -> String:   # 이름 / 한도 + 그림으로 못 보여 주는 것
	var note := ""
	# Removed: if id == "lucky_box":   # Added: C-70 — 범위는 그림 칸에 있음
	if Packages.next(id) != "" or Packages.prev(id) != "":   # Added: BM — 단계 상품은 몇 단계까지 있는지
		var last := id
		while Packages.next(last) != "":
			last = Packages.next(last)
		var fnm: String = "\n" + _pkg_note(id) if id == "comp_new_5" else ""
		return "%s\n%s / %s%s" % [_pkg_name(id), id.get_slice("_", id.count("_")), last.get_slice("_", last.count("_")), fnm]
	if Packages.LIMITED.has(id):   # Added: BM
		return "%s\n%s%s" % [_pkg_name(id), _hms(Packages.secs(game, id)), "  ·  %d/%d" % [Packages.left(game, id), Packages.CATALOG[id][1]] if Packages.CATALOG[id][1] > 1 else ""]
	if Packages.LUCKY.has(id) or id in ["comp_star", "pig"]:   # Modified: C-634 / BM
		# Removed: note = "\n10% 확률로 3배"
		# Removed: note = "  ·  10% 확률로 3배"   # Modified: C-300 — 세 줄 → 두 줄
		note = "\n" + _pkg_note(id)   # Modified: BM
	# Removed: elif id in PlayerGame.ONE_TIME:
	elif id in PlayerGame.ONE_TIME or id == "pkg_newbie":   # Modified: C-387 / C-70
		# Removed: note = "\n" + Packages.contents(game, id)
		note = _pkg_note(id)   # Modified: C-156 — "2배속 / 2배속 영구" 처럼 이름이 두 번 / C-157
		note = "\n" + note if note != "" else ""
	elif game.is_diamond_product(id) and not game.pkg_buys.has(id):
		note = "  ·  첫 구매 2배!"
	# Removed: return "%s\n%s 한도 %d/%d%s" % [game.products[id]["name"], Packages.PERIOD_NAME[Packages.CATALOG[id][2]], Packages.left(game, id), Packages.CATALOG[id][1], note]
	if Packages.CATALOG[id][2] == "once":   # Added: C-46 — 한 번 사는 상품은 "계정 한도 0/1" 이 필요 없음
		return str(game.products[id]["name"]) + note
	return "%s\n%s %d/%d%s" % [_pkg_name(id), Packages.PERIOD_NAME[Packages.CATALOG[id][2]], Packages.left(game, id), Packages.CATALOG[id][1], note]   # Modified: C-46 — "한도" 뺌


func _vip_popup() -> void:   # Added: C-189 — VIP 단계마다 선물과 혜택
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
		# Removed: pc.add_theme_stylebox_override("panel", UiTheme.box(Color("6a4a14") if open else Color("2a3350"), UiTheme.GOLD if open or n == lv else Color(1, 1, 1, 0.15), 10, 2))
		pc.add_theme_stylebox_override("panel", UiTheme.box(Color("34407e") if open else Color("2a3350"), UiTheme.GOLD if open or n == lv else Color(1, 1, 1, 0.15), 10, 2))   # Modified: C-289 — 갈색 바탕 → 화면과 같은 남색
		pc.modulate = Color(0.65, 0.65, 0.72) if got else Color.WHITE
		g.add_child(pc)
		var tv := VBoxContainer.new()
		# Removed: tv.alignment = BoxContainer.ALIGNMENT_CENTER
		pc.add_child(tv)   # Modified: C-289 — 혜택이 적힌 칸만 이름이 위로 올라가 줄이 안 맞던 것 → 위에서부터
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
		# Removed: ic.texture = UiTheme.icon("res://assets/icons/cur_gem.png", 34)
		ic.texture = _rw_icon(PlayerGame.VIP_GIFT[n - 1], 38)   # Modified: C-539 — 양에 맞는 다이아 더미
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


func _menu_packages() -> void:   # Added: 이 메뉴용 패키지 창 — 줄마다 구매 버튼 → 결제창
	var key := _menu_key(page_title.text)
	var dlg := AcceptDialog.new()
	dlg.title = "%s 패키지" % (key if key != "" else "추천")
	dlg.ok_button_text = "닫기"
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(620, 0)
	dlg.add_child(vb)
	var pids: Array = Packages.MENU_PKG.get(key, ["today_deal", "daily", "weekly"]).filter(func(q): return Packages.shown(game, q))   # Modified: C-157 — 줄 → 상점과 같은 카드
	pids = pids.filter(func(q): return Packages.can_buy(game, q)) + pids.filter(func(q): return not Packages.can_buy(game, q))   # Added: C-226 — 살 수 있는 것부터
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
		var rp: HBoxContainer = r[0].get_meta("pics")   # Added: C-357 — 좁은 카드에서 효율 딱지가 둘째 구성품을 가리던 것 → 딱지 아래 가운데
		rp.custom_minimum_size.y = 144
		rp.alignment = BoxContainer.ALIGNMENT_CENTER
		for sl in rp.get_children():
			sl.size_flags_vertical = Control.SIZE_SHRINK_END
		r[1].autowrap_mode = TextServer.AUTOWRAP_OFF   # 창 안의 줄바꿈 글은 창을 길게 늘림
		r[1].text = _pkg_text(id)
		var ok := Packages.can_buy(game, id)
		# Removed: r[2].text = "₩" + _won(Packages.price(game, id)) if ok else "보유 중" if id in PlayerGame.ONE_TIME else "구매 완료"
		# Removed: r[2].text = "₩" + _won(Packages.price(game, id)) if ok else "보유 중" if id in PlayerGame.ONE_TIME else Packages.again(game, id)   # Modified: C-183
		r[2].text = "₩" + _won(Packages.price(game, id)) if ok or id == "pig" and Packages.left(game, id) > 0 else "보유 중" if id in PlayerGame.ONE_TIME else Packages.again(game, id).replace("내일", "내일 다시")   # Modified: C-322 — 다른 화면의 다 쓴 단추와 같은 말
		r[2].disabled = not ok
		# Removed: _hl(r[2], ok)
		_hl(r[2], ok and i == 0)   # Modified: C-357 — 셋 다 금색이던 것 (살 수 있는 것이 맨 앞)
		if not ok:
			r[0].modulate = Color(0.75, 0.75, 0.82)
			if r[2].has_meta("badge"):
				r[2].get_meta("badge").visible = false
	# Removed: for id in Packages.MENU_PKG.get(key, ["today_deal", "daily", "weekly"]):
		# Removed: if not Packages.shown(game, id):
			# Removed: continue
		# Removed: # var row := HBoxContainer.new()
		# Removed: # vb.add_child(row)
		# Removed: # var l := Label.new()
		# Removed: # l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: # l.text = "%s\n%s · %s %d/%d" % [game.products[id]["name"], Packages.contents(game, id), Packages.PERIOD_NAME[Packages.CATALOG[id][2]], Packages.left(game, id), Packages.CATALOG[id][1]]
		# Removed: var row := HBoxContainer.new()   # Modified: C-22 — 글만 있던 줄 → 구성품 그림 칸이 있는 카드 (상점 줄과 같은 모양)
		# Removed: row.add_theme_constant_override("separation", 8)
		# Removed: _card(vb).add_child(row)
		# Removed: _pkg_slots(row, id)
		# Removed: var l := Label.new()
		# Removed: l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Removed: l.custom_minimum_size.x = 200
		# Removed: l.text = _pkg_text(id)
		# Removed: row.add_child(l)
		# Removed: row.add_theme_constant_override("separation", 12)   # Added: C-131
		# Removed: if Packages.can_buy(game, id):   # Modified: C-131
			# Removed: _pkg_value(row, id)   # Added: C-70
		# Removed: var b := _btn(row, "₩" + _won(Packages.price(game, id)), func():
			# Removed: dlg.hide()
			# Removed: _buy_package(id))
		# Removed: b.custom_minimum_size = Vector2(150, 48)   # Added: C-22
		# Removed: b.disabled = not Packages.can_buy(game, id)
		# Removed: if b.disabled:
			# Removed: b.text = "보유 중" if id in PlayerGame.ONE_TIME else "구매 완료"   # Modified: C-22
	add_child(dlg)
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	dlg.popup_centered()


func _buy_package(id: String) -> void:   # Added: 패키지 → 결제창 → 구매
	if not Packages.can_buy(game, id):
		return
	# Removed: var nm: String = game.products[id]["name"]
	var nm := _pkg_name(id)   # Modified: BM
	# Removed: _checkout(nm, Packages.price(game, id), Packages.contents(game, id), func():
	_checkout(nm, Packages.price(game, id), _pkg_note(id), func():   # Modified: C-59
		var g0: float = game.gold
		var s0: int = game.stones
		var hero_new: String = Packages.hero_of(game, id) if Packages.EXTRA.get(id, {}).has("hero") and not Companions.owned(game, Packages.hero_of(game, id)) else ""   # Added: BM
		var got := Packages.purchase(game, id)
		var gd := game.gold - g0
		var sd := game.stones - s0
		if Packages.LUCKY.has(id):   # Added: BM — 상자를 여는 연출, 대박이면 무지개까지 올라감
			var big_win: bool = got > game.products[id]["diamonds"] * Packages.LUCKY[id][3] * Packages.GEM_MULT * 1.01
			await _summon_burst(Codex.rarities[5 if big_win else 1]["color"], 5 if big_win else 1, false)
			nm = "대박  %d배" % int(Packages.LUCKY[id][1]) if big_win else nm
		if hero_new != "":   # Added: BM
			await _comp_cut(hero_new)
		if got >= 0.0:
			_reward_popup(nm, got, gd, sd, id), id)   # Modified: 구매 완료 보상 창


func _reward_popup(nm: String, gems: float, gold: float, stones: int, id: String) -> void:   # Modified: C-130 — 구매 완료도 공용 보상 띠로, 빠져 있던 확정권·영구 상품 그림까지
	var items := []
	if gems > 0.0:
		items.append([["cur_gem"], gems])
	if gold > 0.0:
		items.append([["cur_gold"], gold])
	if stones > 0:
		items.append([["cur_stone"], float(stones)])
	# Removed: var ex: Dictionary = Packages.EXTRA.get(id, {})
	# Removed: if ex.has("pick"):
		# Removed: items.append([["sys_%d" % int(ex["pick"][0])], "확정 %d" % int(ex["pick"][1])])
	for e in _pkg_extra(id):   # Modified: BM
		# Removed: items.append([[e[0]], e[1]])
		items.append([[e[0]]] + e.slice(1))   # Modified: C-576 — 등급까지
	if id in PlayerGame.ONE_TIME:
		# Removed: items.append([[PKG_ART[id]], "영구"])
		items.append([["perk", id], "영구"])   # Modified: C-178 — 작은 아이콘 → 입은 모습
	_gain_popup(nm, items)


# Removed: func _reward_popup(nm: String, gems: float, gold: float, stones: int, id: String) -> void:   # Added: 구매 완료 — 받은 것을 아이콘 카드로 (장르 공통 보상 창)
# Removed: 	var dlg := AcceptDialog.new()
# Removed: 	dlg.title = "구매 완료!"
# Removed: 	dlg.ok_button_text = "확인"
# Removed: 	var vb := VBoxContainer.new()
# Removed: 	dlg.add_child(vb)
# Removed: 	var t := Label.new()
# Removed: 	t.text = nm
# Removed: 	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# Removed: 	t.add_theme_color_override("font_color", UiTheme.GOLD)
# Removed: 	t.add_theme_font_size_override("font_size", 20)
# Removed: 	vb.add_child(t)
# Removed: 	var hb := HBoxContainer.new()
# Removed: 	hb.alignment = BoxContainer.ALIGNMENT_CENTER
# Removed: 	hb.add_theme_constant_override("separation", 10)
# Removed: 	vb.add_child(hb)
# Removed: 	var items := []
# Removed: 	if gems > 0.0:
# Removed: 		items.append(["res://assets/icons/cur_gem.png", "다이아", NumFmt.korean(gems)])
# Removed: 	if gold > 0.0:
# Removed: 		items.append(["res://assets/icons/cur_gold.png", "골드", NumFmt.korean(gold)])
# Removed: 	if stones > 0:
# Removed: 		items.append(["res://assets/icons/cur_stone.png", "승급석", str(stones)])
# Removed: 	if items.is_empty():
# Removed: 		items.append(["", Packages.contents(game, id), "영구 적용"])
# Removed: 	for it in items:
# Removed: 		var cv := _card(hb)
# Removed: 		cv.custom_minimum_size = Vector2(130, 0)
# Removed: 		if it[0] != "" and ResourceLoader.exists(it[0]):
# Removed: 			var ic := TextureRect.new()
# Removed: 			ic.texture = UiTheme.icon(it[0])   # Modified: 그래픽 개편
# Removed: 			ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
# Removed: 			ic.custom_minimum_size = Vector2(0, 36)
# Removed: 			cv.add_child(ic)
# Removed: 		for line in [it[1], it[2]]:
# Removed: 			var l := Label.new()
# Removed: 			l.text = line
# Removed: 			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# Removed: 			cv.add_child(l)
# Removed: 	add_child(dlg)
# Removed: 	dlg.confirmed.connect(dlg.queue_free)
# Removed: 	dlg.canceled.connect(dlg.queue_free)
# Removed: 	dlg.popup_centered()


# ── 특성 탭 ──
# Removed: const TRAIT_ICON := {"batch": "tab_강화", "start1": "tab_성장", "auto": "tab_특성", "start2": "tab_성장", "path": "tab_던전", "trial": "tab_업적"}   # Added: C-47
const TRAIT_ICON := {"batch": "tab_강화", "start1": "tab_콘텐츠", "auto": "tab_특성", "start2": "tab_콘텐츠"}   # Modified: C-215 — 성장 화살표 → 지도
# Removed: const TRAIT_ICON := {"batch": "tab_강화", "start1": "tab_성장", "auto": "tab_특성", "start2": "tab_성장"}   # Added: C-47   # Modified: C-211


# C-211 — 길·시련 없앰
# Removed: const PATH_ICON := {"idle": "tab_사냥", "hand": "e26", "walk": "e16", "bare": "face_hero", "solo": "cos_mount", "strong": "boss_10"}   # Added: C-82


# C-211 — 길·시련 없앰
# Removed: func _pic_btn(b: Button, id: String) -> void:   # Added: C-82 — 길·시련: 글자뿐이던 버튼 → 왼쪽 그림 + 글
# Removed: 	b.icon = UiTheme.icon("res://assets/icons/%s.png" % PATH_ICON[id], 52)
# Removed: 	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
# Removed: 	b.custom_minimum_size.y = 72
# Removed: 	b.add_theme_constant_override("h_separation", 12)
# Removed: 	b.add_theme_constant_override("icon_max_width", 52)
# Removed: 	b.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))


# C-211 — 길·시련 없앰
# Removed: const PATH_ART := {"idle": ["bg_1", "cos_mount"], "hand": ["bg_6", "hero_atk"], "walk": ["bg_3", ""], "bare": ["bg_4", "hero"], "solo": ["bg_7", ""], "strong": ["bg_10", "boss_10"]}


# C-211 — 길·시련 없앰
# Removed: func _scene_btn(b: Button, id: String, small: int, big: int, on: Callable) -> void:   # Added: C-145 — 글자 단추 → 배경과 인물이 있는 그림 카드 (글은 단추의 text 를 그대로 그림)
# Removed: 	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color", "font_outline_color"]:
# Removed: 		b.add_theme_color_override(st, Color.TRANSPARENT)
# Removed: 	b.icon = null
# Removed: 	b.set_meta("small", small)
# Removed: 	b.set_meta("big", big)
# Removed: 	b.custom_minimum_size.y = small
# Removed: 	banner_pics.append(b)
# Removed: 	var bg: Texture2D = load("res://assets/art/%s.jpg" % PATH_ART[id][0])
# Removed: 	var pic: Texture2D = UiTheme.sprite(PATH_ART[id][1]) if PATH_ART[id][1] != "" else UiTheme.icon("res://assets/icons/%s.png" % PATH_ICON[id], 128)
# Removed: 	var ov := Control.new()
# Removed: 	ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
# Removed: 	ov.clip_contents = true
# Removed: 	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
# Removed: 	b.add_child(ov)
# Removed: 	b.draw.connect(ov.queue_redraw)
# Removed: 	ov.draw.connect(func():
# Removed: 		var sz := ov.size - Vector2(6, 6)
# Removed: 		var dim := Color(0.5, 0.5, 0.58) if b.disabled else Color.WHITE
# Removed: 		var bh := bg.get_width() * sz.y / sz.x
# Removed: 		ov.draw_texture_rect_region(bg, Rect2(Vector2(3, 3), sz), Rect2(0, maxf(0.0, (bg.get_height() - bh) * 0.8), bg.get_width(), minf(bh, bg.get_height())), dim * Color(0.8, 0.8, 0.85))
# Removed: 		var ph := sz.y - 12.0
# Removed: 		var pw := ph * pic.get_width() / pic.get_height()
# Removed: 		if pw > sz.x * 0.5:
# Removed: 			ph *= sz.x * 0.5 / pw
# Removed: 			pw = sz.x * 0.5
# Removed: 		ov.draw_texture_rect(pic, Rect2(sz.x - pw - 8.0, sz.y - ph, pw, ph), false, dim)
# Removed: 		var ln := b.text.split("\n")
# Removed: 		_pic_text(ov, Vector2(16, sz.y - 36.0), ln[0], 22, UiTheme.GOLD if on.call() else Color("c3c8e6") if b.disabled else Color.WHITE)
# Removed: 		if ln.size() > 1:
# Removed: 			_pic_text(ov, Vector2(16, sz.y - 12.0), ln[1], 16, Color("a9afd4") if b.disabled else Color(0.88, 0.9, 1.0))
# Removed: 		ov.draw_style_box(UiTheme.box(Color.TRANSPARENT, UiTheme.GOLD if on.call() else Color("5a66ad"), 10, 3), Rect2(Vector2.ZERO, ov.size)))


func _trait_banner(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-145 — 배우는 동안: 별하늘 아래 용사와 남은 포인트
	if sz.y < 40.0:
		return
	var bg: Texture2D = load("res://assets/art/season_1.jpg")
	# Removed: var hero := UiTheme.sprite("hero")
	ci.set_meta("tex", [bg])   # Modified: C-239
	# Removed: ci.set_meta("tex", [bg, hero])
	# C-239 — 용사는 아래에서 battle_view.draw_hero 로
	# Removed: var bh := bg.get_width() * sz.y / sz.x
	# Removed: ci.draw_texture_rect_region(bg, Rect2(Vector2.ZERO, sz), Rect2(0, (bg.get_height() - bh) * 0.6, bg.get_width(), bh))
	var rs := sz * minf(bg.get_width() / sz.x, bg.get_height() / sz.y)   # Modified: C-319 — 그림보다 높은 칸이면 양옆을 자름 (위아래가 줄무늬로 늘어나던 것)
	ci.draw_texture_rect_region(bg, Rect2(Vector2.ZERO, sz), Rect2((bg.get_size() - rs) * Vector2(0.5, 0.6), rs))
	# Removed: var hh := sz.y - 16.0
	# Removed: var mt: bool = game.owned.get("mount", false)
	# Removed: var hw := hh * hero.get_width() / hero.get_height()
	# Removed: battle_view.draw_hero(ci, Vector2(sz.x * 0.82, sz.y - 14.0), sz.y * (0.0058 if mt else 0.0078), game.owned)   # Modified: C-239 — 이 화면만 산 외형을 벗은 용사이던 것
	battle_view.draw_hero(ci, Vector2(sz.x * 0.82, sz.y - 14.0), sz.y * 0.0078, game.owned)   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
	# Removed: ci.draw_texture_rect(hero, Rect2(sz.x * 0.72, sz.y - hh, hw, hh), false)
	# Removed: if game.repeat_count >= PlayerGame.REPEAT_MAX and PlayerGame.TRAIT_ORDER.all(func(t): return game.traits.has(t)):   # Added: C-239 — 쓸 곳이 없는 포인트는 안 보임   # P-8 — 반복 특성은 끝없이
		# ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)
		# return
	_pic_text(ci, Vector2(20, 44), "특성 포인트", 20, Color.WHITE)
	_pic_text(ci, Vector2(20, 100), str(game.trait_points()), 52, UiTheme.GOLD)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _trait_lines(tg: Control) -> void:   # Added: C-136 — 특성 나무: 앞 특성을 배우면 이어진 선이 금색
	if (tg as GridContainer).columns != 2:   # Added: C-145 — 다 배워 접은 모양에는 선 없음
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
	# Removed: trait_info = Label.new()
	trait_info = Label.new()
	trait_info.add_theme_color_override("font_color", UiTheme.GOLD)   # Added: C-47
	trait_info.add_theme_font_size_override("font_size", 18)
	v.add_child(trait_info)
	trait_ban = Control.new()   # Added: C-145
	trait_ban.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Removed: trait_ban.set_meta("small", 0)
	trait_ban.set_meta("small", 150)   # Modified: C-220 — 첫 특성을 배우기 전 반쪽 화면 아래가 비던 것
	# Removed: trait_ban.set_meta("big", 170)
	trait_ban.set_meta("big", 250)   # Modified: C-162 — 아래가 비던 것
	trait_ban.draw.connect(func(): _trait_banner(trait_ban, trait_ban.size))
	banner_pics.append(trait_ban)
	v.add_child(trait_ban)
	v.move_child(trait_ban, 0)
	trait_ban.set_meta("ord", 0)   # Added: C-171 — 줄 순서 (0 배우는 중, 1 다 배움, 2 다 배우고 포인트가 남음)
	v.visibility_changed.connect(func(): if not v.is_visible_in_tree() and trait_ban.get_meta("ord") == 2: trait_ban.set_meta("ord", -1))
	# Removed: for id in PlayerGame.TRAIT_ORDER:
	var tg := GridContainer.new()   # Added: C-41 — 두 칸씩 (길·시련이 스크롤 아래로 밀리던 것)
	tg.columns = 2
	tg.add_theme_constant_override("h_separation", 8)
	# Removed: tg.add_theme_constant_override("v_separation", 8)
	tg.add_theme_constant_override("v_separation", 30)   # Modified: C-136 — 앞 특성에서 다음 특성으로 이어지는 선 자리
	tg.draw.connect(func(): _trait_lines(tg))
	tg.sort_children.connect(tg.queue_redraw)
	v.add_child(tg)
	for id in PlayerGame.TRAIT_ORDER:
		# Removed: var row := HBoxContainer.new()   # Modified: C-29 — 버튼+설명 글 → 이름·설명 카드 + 점수 버튼
		var row := BoxContainer.new()   # Modified: C-342 — 크게 볼 때는 세로 카드 (방향은 _refresh 에서)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		# Removed: _card(v).add_child(row)
		var tcv := _card(tg)   # Modified: C-41
		tcv.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tcv.add_child(row)
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		# Removed: var tl := Label.new()
		var tic := TextureRect.new()   # Added: C-47 — 특성 그림
		# Removed: tic.texture = UiTheme.icon("res://assets/icons/%s.png" % TRAIT_ICON[id], 44)
		# Removed: tic.texture = UiTheme.icon("res://assets/icons/%s.png" % TRAIT_ICON[id], 60)   # Modified: C-116 — 작은 글씨 칸 아래 화면 절반이 비어 있던 것 → 크게
		# Removed: tic.texture = UiTheme.icon("res://assets/icons/%s.png" % TRAIT_ICON[id], 104)
		tcv.get_parent().set_meta("row", row)   # Added: C-342
		tic.texture = UiTheme.icon("res://assets/icons/%s.png" % TRAIT_ICON[id], 150)   # Modified: C-342 / C-260 — 크게 볼 때 칸만 크고 그림은 작던 것 (크기는 _refresh 에서)
		tic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tcv.get_parent().set_meta("ic", tic)
		tic.custom_minimum_size = Vector2(64, 64)   # Modified: C-116
		# Removed: tic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		tic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED   # Modified: C-260
		row.add_child(tic)
		# Removed: var tl := Label.new()
		# Removed: tl.text = "%s\n%s" % [PlayerGame.TRAITS[id]["name"], PlayerGame.TRAITS[id]["desc"]]
		# Removed: tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Removed: tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: row.add_child(tl)
		var tlv := VBoxContainer.new()   # Modified: C-116 — 이름은 크게, 설명은 흐리게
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
			if tt[1] == 21:   # Added: C-136
				tcv.get_parent().set_meta("nm", tl)
			else:
				tcv.get_parent().set_meta("ds", tl)   # Added: C-145
		# Removed: var b := _btn(row, "", func(): game.buy_trait(id); _refresh())
		var b := _btn(row, "", func():   # Modified: C-260 — 배워도 소리도 반응도 없던 것
			if game.buy_trait(id):
				if id == "batch":   # Added: C-518 — 첫 환생 뒤 특성을 배우고도 골드 6억이 놀던 것
					game.stat_auto = true
				_sfx("enhance")
				_boost(tcv.get_parent(), "")
			_refresh())
		# Removed: b.custom_minimum_size = Vector2(96, BTN_MIN_H)
		# Removed: b.custom_minimum_size = Vector2(72, BTN_MIN_H)   # Modified: C-41
		b.custom_minimum_size = Vector2(84, 60)   # Modified: C-297
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.set_meta("grid", tg)   # Added: C-58
		b.set_meta("card", tcv.get_parent())   # Added: C-116
		trait_buttons[id] = b
		# Removed: var row := HBoxContainer.new()
		# Removed: v.add_child(row)
		# Removed: var b := _btn(row, "", func(): game.buy_trait(id); _refresh())
		# Removed: b.custom_minimum_size = Vector2(300, BTN_MIN_H)   # Modified: UI-5 — ui_audit 작은 버튼 → 48px
		# Removed: trait_buttons[id] = b
		# Removed: var d := Label.new()
		# Removed: d.text = PlayerGame.TRAITS[id]["desc"]
		# Removed: row.add_child(d)
	# Removed: btn_repeat = _btn(v, "", func(): game.buy_repeat(); _refresh())
	trait_go = _btn(v, "환생   특성 포인트 +1", _prestige_popup)   # Added: C-162 — 점수를 어디서 얻는지 알 수 없던 것
	trait_go.custom_minimum_size.y = 64
	# Removed: _hl(trait_go, true)
	# C-239 — 금색은 _refresh 에서 (막혔을 때만)
	var rrow := HBoxContainer.new()   # Added: C-41 — 화면 폭 버튼 두 줄 → 한 줄에 나란히
	rrow.add_theme_constant_override("separation", 8)
	v.add_child(rrow)
	# Removed: btn_repeat = _btn(rrow, "", func(): game.buy_repeat(); _refresh())
	var rpt := Label.new()   # Added: C-215 — 글 단추 하나 → 이름, 막대, 값 단추
	rpt.text = "전투력"   # Modified: P-8
	rpt.custom_minimum_size.x = 116
	rpt.add_theme_color_override("font_color", UiTheme.GOLD)
	rrow.add_child(rpt)
	repeat_bar = _bar(rrow) + [rpt]
	# Removed: btn_repeat = _btn(rrow, "1점", func(): game.buy_repeat(); _refresh())
	btn_repeat = _btn(rrow, "", func():   # Modified: C-260 — 1점씩 스무 번 누르던 것 → 남은 포인트를 한 번에
		var rn := 0
		while game.buy_repeat():
			rn += 1
		if rn > 0:
			var st1 := int(game.repeat_count) / PlayerGame.REPEAT_STEP   # Added: C-460 — 단계를 넘으면 오른 칸도 번쩍
			for si in range((int(game.repeat_count) - rn) / PlayerGame.REPEAT_STEP, st1):
				_boost(step_cards[si % 3][0], "+%d%%" % roundi(PlayerGame.STEP_PCT[si % 3] * 100.0))
			_sfx("enhance")
			# Removed: _boost(rrow, "+%d%%" % rn)
			_boost(rrow, "")   # Modified: C-319 — 막대 숫자와 겹치던 글 (막대에 같은 값이 있음)
		_refresh())
	# Removed: btn_repeat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Removed: btn_repeat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_repeat.custom_minimum_size.x = 120   # Modified: C-215
	_hold_repeat(btn_repeat)   # Added: C-71
	# Removed: btn_respec = _btn(v, "특성 재배치 (새 월드 진입 때 1회 무료)", func(): game.respec(); _refresh())
	# Removed: btn_respec = _btn(v, "특성 재배치", func(): game.respec(); _refresh())   # Modified: C-29
	# Removed: btn_respec = _btn(rrow, "특성 재배치", func(): game.respec(); _refresh())   # Modified: C-41
	btn_respec = _btn(rrow, "특성 재배치", _respec_popup)   # Modified: C-194 — 한 번 누르면 확인 없이 다 사라지던 것
	btn_respec.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sgr := GridContainer.new()   # Added: C-459 — 다 배운 뒤 단추 하나뿐이던 화면에 10강마다 받는 보상
	sgr.columns = 3
	sgr.add_theme_constant_override("h_separation", 8)
	v.add_child(sgr)
	step_cards = []
	for st in [["보스 피해", "ct_raid"], ["골드 획득", "cur_gold"], ["방치 시간", "../art/chest"]]:
		var scv := _card(sgr)
		scv.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sic := TextureRect.new()
		sic.texture = UiTheme.icon("res://assets/icons/%s.png" % st[1], 64)
		sic.custom_minimum_size = Vector2(56, 56)
		sic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		scv.add_child(sic)
		var sls: Array = [scv.get_parent()]
		for sl in [[st[0], 18, UiTheme.TEXT], ["", 22, Color("7dff8a")], ["", 16, UiTheme.TEXT_DIM]]:
			var slb := Label.new()
			slb.text = sl[0]
			slb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			slb.add_theme_font_size_override("font_size", sl[1])
			slb.add_theme_color_override("font_color", sl[2])
			scv.add_child(slb)
			sls.append(slb)
		step_cards.append(sls)
# Removed: 	var row2 := HBoxContainer.new()
# Removed: 	v.add_child(row2)
# Removed: 	var l := Label.new()
# Removed: 	l.text = "길: "
# Removed: 	row2.add_child(l)
# Removed: 	path_pick = OptionButton.new()
# Removed: 	path_pick.custom_minimum_size.y = BTN_MIN_H   # Added: UI-5 — 고르기 칸도 누르기 쉬운 높이
# Removed: 	path_pick.add_item("선택 안 함")
# Removed: 	path_pick.add_item("방치의 길")
# Removed: 	path_pick.add_item("손의 길")
# Removed: 	path_pick.item_selected.connect(func(i): game.set_path(["", "idle", "hand"][i]); _refresh())
# Removed: 	row2.add_child(path_pick)
	# var trow := HBoxContainer.new()   # Added: 시련 선택 / Removed
	# Removed: var trow := HFlowContainer.new()   # Modified: HBox → HFlow (세로 화면 720 — 넘치면 다음 줄로)
# Removed: 	var trow := GridContainer.new()   # Modified: C-41 — 크기가 제각각이던 시련 버튼 → 두 칸 격자
# Removed: 	trow.columns = 2
# Removed: 	trow.add_theme_constant_override("h_separation", 8)
# Removed: 	v.add_child(trow)
# Removed: 	for tid in PlayerGame.TRIALS:
# Removed: 		var tb := _btn(trow, "%s (%s)" % [PlayerGame.TRIALS[tid]["name"], PlayerGame.TRIALS[tid]["desc"]], func(): game.start_trial(tid); _refresh())
		# Removed: trial_buttons[tid] = tb
# Removed: 		trial_buttons[tid] = tb
# Removed: 		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Added: C-41
	# Removed: _btn(trow, "시련 포기", func(): game.abandon_trial(); _refresh())
# Removed: 	trait_rows["giveup"] = _btn(trow, "시련 포기", func(): game.abandon_trial(); _refresh())
# Removed: 	chk_auto = CheckBox.new()
# Removed: 	chk_auto.text = "자동 환생·승급 켜기"
# Removed: 	chk_auto.button_pressed = true
# Removed: 	chk_auto.toggled.connect(func(on): game.auto_on = on)
# Removed: 	v.add_child(chk_auto)
# Removed: 	var row3 := HBoxContainer.new()
# Removed: 	v.add_child(row3)
# Removed: 	var l2 := Label.new()
	# Removed: l2.text = "자동 환생 기준 압도 비율 미만: "
# Removed: 	l2.text = "자동 환생 압도 비율  "
# Removed: 	row3.add_child(l2)
# Removed: 	ratio_pick = OptionButton.new()
# Removed: 	ratio_pick.custom_minimum_size.y = BTN_MIN_H   # Added: UI-5 — 고르기 칸도 누르기 쉬운 높이
# Removed: 	for r in [2, 4, 8]:
# Removed: 		ratio_pick.add_item("%d" % r)
# Removed: 	ratio_pick.select(1)
# Removed: 	ratio_pick.item_selected.connect(func(i): game.auto_ratio = [2.0, 4.0, 8.0][i])
# Removed: 	row3.add_child(ratio_pick)
	# Modified: C-47 — 설정 창 같던 드롭다운·체크박스 → 제목 + 나란한 버튼
	var hd := func(t: String) -> Label:
		var h := Label.new()
		h.text = t
		h.add_theme_color_override("font_color", UiTheme.GOLD)
		h.add_theme_font_size_override("font_size", 18)
		v.add_child(h)
		return h
	var hrow := func() -> HBoxContainer:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		v.add_child(r)
		return r
	var pick := func(r: Node, t: String, cb: Callable) -> Button:
		var pb := _btn(r, t, cb)
		pb.toggle_mode = true
		_flat(pb)
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return pb
	# Removed: var ph: Label = hd.call("길")
	# C-211 — 길·시련 없앰
	# Removed: var ph: Label = hd.call("길")
	# Removed: path_lbl = ph   # Added: C-71
	# Removed: var prow: HBoxContainer = hrow.call()
	# Removed: for p in [["idle", "방치의 길\n질주 x1.15"], ["hand", "손의 길\n돌발 버프 2배"]]:
	# Removed: 	path_btns[p[0]] = pick.call(prow, p[1], func(): game.set_path(p[0]); _refresh())
		# Removed: _pic_btn(path_btns[p[0]], p[0])   # Added: C-82
		# Removed: _scene_btn(path_btns[p[0]], p[0], 104, 180, func(): return game.path == p[0])   # Modified: C-145
	# Removed: 	_scene_btn(path_btns[p[0]], p[0], 104, 216, func(): return game.path == p[0])   # Modified: C-145, C-210 — 180
	# Removed: var th: Label = hd.call("시련")
	# Removed: trait_th = th   # Added: C-58
	# Removed: var trow := GridContainer.new()
	# Removed: trow.columns = 2
	# Removed: trow.add_theme_constant_override("h_separation", 8)
	# Removed: trow.add_theme_constant_override("v_separation", 8)
	# Removed: v.add_child(trow)
	# Removed: for tid in PlayerGame.TRIALS:
		# Removed: trial_buttons[tid] = _btn(trow, "", func(): game.start_trial(tid); _refresh())
	# Removed: 	trial_buttons[tid] = _btn(trow, "", func(): game.pick_trial(tid); _refresh())   # Modified: C-186
	# Removed: 	trial_buttons[tid].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: _pic_btn(trial_buttons[tid], tid)   # Added: C-82
		# Removed: _scene_btn(trial_buttons[tid], tid, 80, 112, func(): return game.trial == tid or game.trial_next == tid)   # Modified: C-145 / C-186
	# Removed: 	_scene_btn(trial_buttons[tid], tid, 80, 168, func(): return game.trial == tid or game.trial_next == tid)   # Modified: C-145 / C-186, C-210 — 112
	# Removed: trait_rows["giveup"] = _btn(trow, "시련 포기", func(): game.abandon_trial(); _refresh())
	# Removed: var ah: Label = hd.call("자동 환생")
	# Removed: chk_auto = CheckBox.new()
	# Removed: chk_auto.text = "자동 환생·승급"
	# Removed: chk_auto.toggled.connect(func(on): game.auto_on = on)
	# Removed: v.add_child(chk_auto)
	# Removed: chk_auto = _switch(v, "자동 환생·승급", game.auto_on, func(on: bool): game.auto_on = on)   # Modified: C-154 — 체크박스 → 스위치
	var arow: HBoxContainer = hrow.call()
	chk_auto = _switch(arow, "자동 환생·승급", game.auto_on, func(on: bool): game.auto_on = on; _refresh())   # Modified: C-319 — 늦게·보통·빨리가 무엇의 설정인지 모르게 떨어져 있던 것 → 같은 줄
	for r in [[2.0, "늦게"], [4.0, "보통"], [8.0, "빨리"]]:   # 보스를 이만큼 압도하지 못하면 환생: 값이 클수록 일찍
		ratio_btns[r[0]] = pick.call(arow, r[1], func(): game.auto_ratio = r[0]; _refresh())
		ratio_btns[r[0]].size_flags_horizontal = Control.SIZE_FILL   # Added: C-319
		ratio_btns[r[0]].custom_minimum_size = Vector2(88, 50)
	chk_batch_cheat = CheckBox.new()
	chk_batch_cheat.text = "일괄 처리가 치트도 사용 (V₩ 충전·★5까지 구매·골드 상자·영구 상품)"
	chk_batch_cheat.toggled.connect(func(on): game.batch_cheat = on)
	v.add_child(chk_batch_cheat)
	chk_batch_cheat.visible = false   # Added: 재설계 — 치트 없음
	# Removed: _btn(v, "지금 일괄 처리 실행", func(): game.run_batch(); _refresh())
	# Removed: trait_rows["batch"] = [_btn(v, "소환·강화 한 번에", func(): game.run_batch(); _refresh())]   # Modified: C-29 — 가진 특성의 줄만 보임
	# Removed: trait_rows["batch"] = [_btn(v, "소환·강화 한 번에", func(): game.run_batch(); _refresh())]   # Modified: C-29 — 가진 특성의 줄만 보임
	# Removed: var bh: Label = hd.call("소환·강화")   # Modified: C-193 — "자동 환생" 제목 아래 섞여 있던 것
	var brow: HBoxContainer = hrow.call()
	# Removed: chk_batch = _switch(v, "환생·새 월드에서 자동 소환·강화", game.batch_on, func(on: bool): game.batch_on = on)   # Added: C-192
	# Removed: chk_batch = _switch(brow, "환생·새 월드에서 자동으로", game.batch_on, func(on: bool): game.batch_on = on)   # Modified: C-193
	chk_batch = _switch(brow, "환생 때 소환·강화", game.batch_on, func(on: bool): game.batch_on = on)   # Modified: C-518 / C-297 — 제목과 줄이 같은 말을 두 번 하던 것
	chk_batch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn(brow, "지금 하기", _batch_now).custom_minimum_size = Vector2(170, 50)
	# Removed: trait_rows["batch"].append(chk_batch)
	# Removed: trait_rows["batch"] = [bh, brow]   # Modified: C-193
	trait_rows["batch"] = [brow]   # Modified: C-297
	# Removed: trait_rows["path"] = [row2]
	# C-211 — 길·시련 없앰
	# Removed: trait_rows["path"] = [ph, prow]   # Modified: C-47
	# Removed: trait_rows["trial"] = [trow]
	# C-211 — 길·시련 없앰
	# Removed: trait_rows["trial"] = [th, trow]   # Modified: C-47
	# Removed: trait_rows["auto"] = [chk_auto, row3]
	# Removed: trait_rows["auto"] = [ah, chk_auto, arow]   # Modified: C-47
	trait_rows["auto"] = [chk_auto, arow]   # Modified: C-297


# ── 치트 탭 ──
func _build_cheat() -> void:
	var v := VBoxContainer.new()
	v.name = "치트"
	# Removed: tabs.add_child(v)
	v.visible = false   # Modified: C-72 — 보던 화면이 잠기면 엔진이 아무 탭으로나 넘어가 치트 화면이 보이던 것 → 메뉴 화면 묶음에서 뺌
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
	# v.add_child(pass_label)   # Removed: G-22
	var psc := _card(v)   # Added: G-22 — 장르 공통 시즌 패스 머리: 큰 금색 시즌·남은 날 + 포인트 막대 + 작은 설명
	pass_head = Label.new()
	pass_head.add_theme_font_size_override("font_size", 22)
	pass_head.add_theme_color_override("font_color", UiTheme.GOLD)
	psc.add_child(pass_head)
	pass_head.visible = false   # Added: C-111 — 시즌 이름·남은 날은 배너 그림 위에
	var pp := Control.new()   # Added: C-111 — 시즌마다 다른 배너 그림
	pp.custom_minimum_size.y = 180
	pp.clip_contents = true
	pp.draw.connect(func(): _season_draw(pp, pp.size))
	psc.add_child(pp)
	pass_pic = pp
	pp.set_meta("big", 180)   # Added: C-132 — 반쪽 화면에서는 배너가 보상표를 다 밀어내던 것
	pp.set_meta("small", 104)
	banner_pics.append(pp)
	pass_bar = ProgressBar.new()
	# Removed: pass_bar.custom_minimum_size = Vector2(0, 14)
	pass_bar.custom_minimum_size = Vector2(0, 26)   # Modified: C-111 — 점수를 막대 안에
	pass_bar.show_percentage = false   # Added: C-29
	pass_bar.max_value = 2700
	psc.add_child(pass_bar)
	# Removed: psc.add_child(pass_label)
	pass_bar.add_child(pass_label)   # Modified: C-111
	pass_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	pass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pass_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pass_label.add_theme_constant_override("outline_size", 6)   # Added: C-237 — 금색 막대 위의 흰 글자
	pass_label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.1))
	# var r := HBoxContainer.new()   # Removed: 한 줄이 1280 화면보다 넓어 오른쪽이 잘림
	# Removed: hero_btn = _btn(v, "", func(): _claim("이벤트 영웅", func(): Passes.claim_hero(game)))   # Modified: C-29 — 글 버튼 나열 → 단계별 보상표
	hero_row = HBoxContainer.new()   # Modified: C-216 — 두 패스 위에 떠 있던 회색 글 단추 → 시즌 배너 아래 막대, 다 모으면 [받기]
	hero_row.add_theme_constant_override("separation", 10)
	var hic := TextureRect.new()
	# Removed: hic.texture = UiTheme.icon("res://assets/icons/sys_2.png", 34)
	hic.texture = UiTheme.icon("res://assets/icons/stat_0.png", 34)   # Modified: C-332 — 동료를 주는 것처럼 보이던 투구
	hic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero_row.add_child(hic)
	var hnl := Label.new()
	hero_row.add_child(hnl)
	hero_bar = _bar(hero_row) + [hnl]
	# Removed: hero_btn = _btn(hero_row, "받기", func(): _claim("이벤트 영웅", func(): Passes.claim_hero(game)))
	hero_btn = _btn(hero_row, "받기", func(): _claim("시즌 보너스", func(): Passes.claim_hero(game)))   # Modified: C-332 — 영웅은 나오지 않고 전투력만 오름
	hero_btn.custom_minimum_size.x = 120
	# Removed: hero_btn.icon = UiTheme.icon("res://assets/icons/sys_2.png", 34)
	var seg := _segments(v, ["시즌 패스", "성장 패스"])
	var pcd: Node = psc.get_parent()   # Added: C-132 — 시즌 배너는 시즌 패스 칸 안으로 (성장 패스에서는 상관없는 그림이 자리를 차지하던 것)
	v.remove_child(pcd)
	seg[1][0].add_child(pcd)
	pcd.visible = false   # Added: C-399 — 성장 패스 배너와 같은 모양으로: 카드 없이 그림 안에 막대 (_season_draw)
	psc.remove_child(pp)
	seg[1][0].add_child(pp)
	seg[1][0].add_child(hero_row)   # Added: C-216
	_pass_table(seg[1][0], "시즌", seg[0][0])
	hero_row.reparent(pass_ui["시즌"]["all"].get_parent())   # Added: C-422 — 막대만 두 줄이고 보상은 한 줄만 보이던 것 → 구매 단추와 한 줄로
	hero_row.get_parent().move_child(hero_row, 0)
	hero_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var gp := Control.new()   # Added: C-158 — 숫자표만 있던 성장 패스에 머리 배너
	gp.custom_minimum_size.y = 180
	gp.clip_contents = true
	gp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gp.set_meta("big", 180)
	gp.set_meta("small", 104)
	gp.draw.connect(func(): _growth_draw(gp, gp.size))
	gp.visibility_changed.connect(gp.queue_redraw)
	growth_ban = gp   # Added: C-378
	banner_pics.append(gp)
	seg[1][1].add_child(gp)
	_pass_table(seg[1][1], "성장", seg[0][1])
	# Removed: var r := HFlowContainer.new()   # Modified: 넘치면 다음 줄로
	# Removed: v.add_child(r)
	# Removed: hero_btn = _btn(r, "", func(): Passes.claim_hero(game); _refresh())   # Added: 시즌 이벤트 영웅
	# Removed: _btn(r, "시즌 패스 일반 (₩33,000)", func(): _checkout("시즌 패스 (일반)", 33000.0, "시즌 패스 일반 보상 줄", func(): Passes.buy_season(game, false)))   # Modified: 결제창(0원) 경유
	# Removed: _btn(r, "시즌 패스 일반 (₩33,000)", func(): _checkout("시즌 패스 (일반)", 33000.0, "일반 보상", func(): Passes.buy_season(game, false)))   # Modified: 결제창(0원) 경유   # Modified: C-24 — 글 줄임
	# Removed: _btn(r, "슈퍼로 올리기 (+₩66,000)", func(): _checkout("시즌 패스 (슈퍼)", 66000.0, "시즌 패스 슈퍼 보상 줄", func(): Passes.buy_season(game, true)))
	# Removed: _btn(r, "슈퍼로 올리기 (+₩66,000)", func(): _checkout("시즌 패스 (슈퍼)", 66000.0, "슈퍼 보상", func(): Passes.buy_season(game, true)))   # Modified: C-24 — 글 줄임
	# Removed: _btn(r, "열린 시즌 보상 모두 받기", func(): _claim_all_season())
	# Removed: var r2 := HBoxContainer.new()
	# Removed: v.add_child(r2)
	# Removed: _btn(r2, "열린 성장 구간 모두 구매 (구간당 ₩16,500)", func(): _buy_all_growth())
	# Removed: _btn(r2, "열린 성장 보상 모두 받기", func(): _claim_all_growth())
	pass


const PASS_COL := [Color("4a5a7a"), Color("2f6fd6"), Color("8a3fd1")]   # Added: C-237 — 무료·일반·슈퍼
const PASS_GAP := 12   # Added: C-211


func _pass_table(v: VBoxContainer, kind: String, tab: Button) -> void:   # Added: C-29 — [단계 | 무료 | 일반 | 슈퍼] 보상표 (장르 공통 패스 화면)
	var season := kind == "시즌"
	var bar := HBoxContainer.new()
	v.add_child(bar)
	var all_b := _btn(bar, "모두 받기", func(): _claim("%s 패스" % kind, _claim_all_season if season else _claim_all_growth))
	var buy_b := _btn(bar, "", func():
		if not season:
			_buy_all_growth()
		elif game.season_owned == 0:
			# Removed: _checkout("시즌 패스 (일반)", Passes.SEASON_NORMAL_WON, "일반 보상", func(): Passes.buy_season(game, false))
			_pass_checkout(false)   # Modified: C-191
		else:
			# Removed: _checkout("시즌 패스 (슈퍼)", Passes.SEASON_SUPER_WON, "슈퍼 보상", func(): Passes.buy_season(game, true)))
			_pass_checkout(true))   # Modified: C-191
	for b in [all_b, buy_b]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var keys: Array = ["f", "n", "s"] if season else ["f", "n"]
	var hd := HBoxContainer.new()
	hd.add_theme_constant_override("separation", PASS_GAP)   # Added: C-211
	v.add_child(hd)
	for t in ["단계" if season else "승급"] + (["무료", "일반", "슈퍼"] if season else ["무료", "구매"]):
		var hl := Label.new()
		hl.text = t
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Removed: hl.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		# Removed: if hd.get_child_count() == 0:
			# Removed: hl.custom_minimum_size.x = 76
		var hi := hd.get_child_count()   # Modified: C-132 — 회색 글 → 열마다 색 다른 머리 칸
		hl.add_theme_font_size_override("font_size", 18)
		if hi > 0:
			# Removed: hl.add_theme_stylebox_override("normal", UiTheme.box([Color("4a5a7a"), Color("2f6fd6"), Color("8a3fd1")][hi - 1], Color(1, 1, 1, 0.25), 8, 1))
			hl.add_theme_stylebox_override("normal", UiTheme.box(PASS_COL[hi - 1], Color(1, 1, 1, 0.25), 8, 1))   # Modified: C-237
		if hi == 0:
			hl.custom_minimum_size.x = 76
		else:
			hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hd.add_child(hl)
	var gv := VBoxContainer.new()   # Added: C-211 — 가로·세로 간격을 같게
	gv.add_theme_constant_override("separation", PASS_GAP)
	v.add_child(gv)
	var rows: Array = []
	for i in range(Passes.rows(kind).size()):
		var rw: Dictionary = Passes.rows(kind)[i]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", PASS_GAP)   # Added: C-211 — 상자끼리 붙어 있던 것
		# Removed: v.add_child(h)
		gv.add_child(h)   # Modified: C-211
		var nl := Label.new()
		nl.text = str(rw["level"] if season else rw["req"])
		nl.custom_minimum_size.x = 76
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.add_theme_font_size_override("font_size", 22)
		h.add_child(nl)
		var cells: Array = []
		for k in keys:
			var cb := _btn(h, "", func(): _claim("%s 패스" % kind, func(): Passes.claim_season(game, i + 1) if season else Passes.claim_growth(game, i + 1)))
			# Removed: cb.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 30)
			cb.set_meta("ic", Passes.item(game, i + 1, k, [1.0, 1.0])[0] if season else "cur_gem")   # Added: C-209
			cb.draw.connect(func():   # Added: C-216 — 아직 안 산 칸은 왼쪽 위에 자물쇠
				cb.draw_style_box(UiTheme.box(PASS_COL[keys.find(k)].lightened(0.25), Color(0, 0, 0, 0), 3), Rect2(10, 3, cb.size.x - 20, 6))   # Added: C-237 — 머리 줄이 화면 밖이어도 어느 열인지
				if cb.get_meta("lk", false):
					_draw_lock(cb, Vector2(22, 24), 0.9, true))
			# Removed: cb.icon = UiTheme.icon("res://assets/icons/%s.png" % cb.get_meta("ic"), 32)   # Modified: C-209
			if k != "f":   # Added: C-248 — 목록을 내리면 구매 버튼이 안 보임 → 잠긴 칸을 눌러도 결제창 (끌어서 넘긴 것은 빼고)
				cb.gui_input.connect(func(ev: InputEvent):
					if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
						return
					if ev.pressed:
						cb.set_meta("at", ev.global_position)
					elif cb.get_meta("lk", false) and buy_b.visible and ev.global_position.distance_to(cb.get_meta("at", Vector2.INF)) < 12.0:
						buy_b.pressed.emit())
			cb.custom_minimum_size.y = 96   # Modified: C-211 — 가운데 큰 그림, 오른쪽 아래 작은 수량
			cb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			# Removed: for nd in [["amt", 17, Control.PRESET_FULL_RECT, HORIZONTAL_ALIGNMENT_RIGHT, VERTICAL_ALIGNMENT_BOTTOM, Color.WHITE], ["ok", 40, Control.PRESET_FULL_RECT, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER, Color("6fe06f")]]:
			# Removed: var al := Label.new()
			# Removed: al.name = nd[0]
			# Removed: al.add_theme_font_size_override("font_size", nd[1])
			# Removed: al.add_theme_color_override("font_color", nd[5])
			# Removed: al.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.14))
			# Removed: al.add_theme_constant_override("outline_size", 6)
			# Removed: al.horizontal_alignment = nd[3]
			# Removed: al.vertical_alignment = nd[4]
			# Removed: al.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# Removed: cb.add_child(al)
			# Removed: al.set_anchors_and_offsets_preset(nd[2])
			# Removed: al.offset_right = -9.0 if nd[0] == "amt" else 0.0
			# Removed: al.offset_bottom = -4.0 if nd[0] == "amt" else 0.0
			_cell_labels(cb)   # Modified: C-212 — 다른 보상 칸도 같이 쓰게
			# Removed: cb.icon = UiTheme.icon("res://assets/icons/%s.png" % cb.get_meta("ic"), 60)
			cb.set_meta("n", float(rw[{"f": "free", "n": "normal", "s": "super"}[k]]))
			cb.icon = _it_icon([cb.get_meta("ic"), cb.get_meta("n")], 60)   # Modified: C-554 — 무료 100 과 슈퍼 3200 이 같은 그림이던 것
			cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			# Removed: cb.custom_minimum_size.y = 56
			cb.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))
			cb.set_meta("amt", _amt(rw[{"f": "free", "n": "normal", "s": "super"}[k]]))
			cells.append(cb)
		if rw["free"] >= 400.0 and season:   # Added: C-111 — 10단계마다 큰 보상 칸
			nl.add_theme_font_size_override("font_size", 28)
			for cb in cells:
				# Removed: if cb == cells[0]:   # Modified: C-132 — 양이 그대로인 칸까지 큰 그림이던 것
				if cb != cells[0]:   # Modified: C-209
					# Removed: cb.icon = UiTheme.icon("res://assets/icons/%s.png" % cb.get_meta("ic"), 46)
					cb.icon = _it_icon([cb.get_meta("ic"), cb.get_meta("n")], 76)   # Modified: C-554 / C-211
				else:   # C-132 — 양이 그대로인 칸까지 큰 그림이던 것
					# Removed: cb.icon = UiTheme.icon("res://assets/icons/gem_pack_2.png", 46)
					cb.icon = UiTheme.icon("res://assets/icons/gem_pack_2.png", 76)   # Modified: C-211
				# Removed: cb.custom_minimum_size.y = 74
				cb.custom_minimum_size.y = 108   # Modified: C-211
				cb.set_meta("big", true)
		rows.append([h, nl, cells])
	pass_ui[kind] = {"all": all_b, "buy": buy_b, "rows": rows, "keys": keys, "tab": tab}


func _refresh_pass(kind: String) -> void:   # Added: C-29
	var gm := game
	var ui: Dictionary = pass_ui[kind]
	# Removed: var rdy := Passes.ready(gm, kind)
	var rdy := Passes.ready(gm, kind) or (kind == "시즌" and Passes.hero_ready(gm))   # Modified: C-332 — 시즌 보너스가 남았는데 점이 꺼지던 것
	# Removed: ui["tab"].text = "%s 패스%s" % [kind, " ▲" if rdy else ""]
	_dot_on(ui["tab"], rdy)   # Modified: C-111
	ui["all"].disabled = not rdy
	_hl(ui["all"], rdy)
	ui["all"].visible = rdy   # Added: C-73 — 받을 것이 없으면 회색 줄 대신 숨김
	var n := 0   # 살 수 있는 성장 구간 수
	var top := 0   # 마지막으로 도달한 단계
	for lv in range(1, ui["rows"].size() + 1):
		if Passes.reached(gm, kind, lv):
			top = lv
			if kind == "성장" and not gm.growth_bought.has("%d" % lv):
				n += 1
	ui["buy"].visible = gm.season_owned < 2 if kind == "시즌" else n > 0
	ui["buy"].text = ("일반 패스  ₩" + _won(Passes.SEASON_NORMAL_WON) if gm.season_owned == 0 else "슈퍼 패스  ₩" + _won(Passes.SEASON_SUPER_WON)) if kind == "시즌" else "성장 패스 %d구간  ₩%s" % [n, _won(Passes.GROWTH_WON * n)]   # Modified: P-4
	var bs := Passes.base(gm) if kind == "시즌" and pass_pic.is_visible_in_tree() else []   # Added: C-209
	for i in range(ui["rows"].size()):
		var r: Array = ui["rows"][i]
		var st: Array = ui["keys"].map(func(k): return Passes.cell(gm, kind, i + 1, k))
		# Removed: r[0].visible = i >= top - 3 or st.has(1)   # 다 받은 옛 단계는 접음
		r[0].visible = st.has(1) or (i >= top - 3 and st.any(func(q): return q != 2))   # Modified: C-62 — 다 받은 단계는 모두 접음
		_tint(r[1], "font_color", UiTheme.GOLD if i < top else UiTheme.TEXT_DIM)   # Modified: C-527
		for k in range(st.size()):
			var cb: Button = r[2][k]
			# Removed: cb.text = "✔" if st[k] == 2 else cb.get_meta("amt")
			if not bs.is_empty():   # Added: C-209 — 골드·재료 양은 지금 진행에 맞춤
				cb.set_meta("amt", _amt(Passes.item(gm, i + 1, ui["keys"][k], bs)[1]))
			# Removed: cb.text = "✔" if st[k] == 2 else cb.get_meta("amt")
			(cb.get_node("amt") as Label).text = cb.get_meta("amt")   # Modified: C-211
			(cb.get_node("ok") as Label).text = "✔"
			(cb.get_node("ok") as Label).visible = st[k] == 2
			cb.disabled = st[k] != 1
			_hl(cb, st[k] == 1)
			# Removed: cb.modulate.a = 0.55 if kind == "시즌" and k > gm.season_owned else 1.0   # Added: C-111 — 아직 안 산 칸
			var lk: bool = k > 0 and (k > gm.season_owned if kind == "시즌" else not gm.growth_bought.has("%d" % (i + 1)))   # Added: C-216
			if cb.get_meta("lk", false) != lk:
				cb.set_meta("lk", lk)
				cb.queue_redraw()
			cb.modulate.a = 0.75 if kind == "시즌" and lk else 1.0   # Modified: C-216
			_wait_look(cb, st[k] != 1 and st[k] != 2)   # Added: C-73



func _claim_all_season() -> void:
	for lv in range(1, 31):
		Passes.claim_season(game, lv)
	Passes.claim_hero(game)   # Added: C-332
	_refresh()


func _respec_popup() -> void:   # Added: C-194
	var dlg := ConfirmationDialog.new()
	dlg.title = "특성 재배치"
	dlg.dialog_text = "배운 특성을 모두 되돌릴까요?"
	dlg.ok_button_text = "되돌리기"
	dlg.cancel_button_text = "취소"
	dlg.confirmed.connect(func(): game.respec(); _refresh())
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _batch_now() -> void:   # Added: C-193 — 다이아를 다 쓰고도 아무 표시가 없던 것
	var n0 := game.total_pulls
	var c0 := game.cp()
	game.run_batch()
	var items := []
	if game.total_pulls > n0:
		items.append([["tab_소환"], "소환 %s회" % NumFmt.korean(game.total_pulls - n0)])
	if game.cp() > c0 * 1.0001:
		var up := game.cp() / c0
		items.append([["stat_0"], "전투력 x%s" % NumFmt.korean(roundf(up)) if up >= 10.0 else "전투력 +%s%%" % _short_pct((up - 1.0) * 100.0)])
	if items.is_empty():
		battle_view.flash("더 할 것이 없습니다")
	else:
		_gain_popup("소환·강화", items)
	_refresh()


func _buy_gold_box() -> void:   # Added: C-192 — 무엇이 얼마나 오르는지 결제 앞뒤로
	var g := game.gold_box_gain()
	var pics := []
	for i in range(4):
		if g[i] > 0:
			pics.append(["stat_%d" % i, "+%s" % NumFmt.korean(g[i])])
	_checkout("골드 상자", PlayerGame.GOLD_BOX_WON, "능력치 레벨", func(): game.buy_gold_box(); _gain_popup("골드 상자", pics.map(func(q): return [[q[0]], "Lv " + q[1]])), "", pics)


func _pass_checkout(sup: bool) -> void:   # Added: C-191 — 결제창에 무엇을 받는지: 모든 단계의 다이아 합
	# Removed: var sum := 0.0
	# Removed: for r in Passes.rows("시즌"):
	# Removed: sum += r["super" if sup else "normal"]
	var sums := {}   # Modified: C-209 — 종류별 합
	var bs := Passes.base(game)
	for lv in range(1, 31):
		var it := Passes.item(game, lv, "s" if sup else "n", bs)
		var nk: String = "mat_0" if str(it[0]).begins_with("mat_") else it[0]
		sums[nk] = float(sums.get(nk, 0.0)) + it[1]
	var pics := []
	for q in ["cur_gem", "tab_패스", "cur_gold", "mat_0"]:
		pics.append([_gem_art(sums[q]) if q == "cur_gem" else q, _amt(sums[q])])
	# Removed: var nm := "시즌 패스 %s" % ("슈퍼" if sup else "일반")
	var nm := "%s 패스" % ("슈퍼" if sup else "일반")   # Modified: C-367 — 누른 단추와 같은 이름
	# Removed: _checkout(nm, Passes.SEASON_SUPER_WON if sup else Passes.SEASON_NORMAL_WON, "30단계 합계", func(): _pass_paid(nm, func(): Passes.buy_season(game, sup), _claim_all_season), "", [[_gem_art(sum), NumFmt.korean(sum)]])
	_checkout(nm, Passes.SEASON_SUPER_WON if sup else Passes.SEASON_NORMAL_WON, "30단계 합계", func(): _pass_paid(nm, func(): Passes.buy_season(game, sup), _claim_all_season), "", pics)   # Modified: C-209


func _pass_paid(nm: String, buy: Callable, claim: Callable) -> void:   # Added: C-191 — 결제해도 아무 일이 없던 것 → 이미 도달한 단계는 바로 받고 보상 창
	buy.call()
	var p0 := _purse()   # Added: C-209 — 다이아 말고도 받으므로
	# Removed: var g0 := game.gems
	claim.call()
	# Removed: _gain_popup(nm, [[["tab_패스"], "구매 완료"]] + ([[["cur_gem"], game.gems - g0]] if game.gems > g0 else []))
	var p1 := _purse()
	var got := [[["tab_패스"], "구매 완료"]]
	for i in range(p1.size()):
		if p1[i][1] - p0[i][1] > 0.001:
			# Removed: got.append([p1[i][0], "등급 선택권" if p1[i][0][0] == "tab_패스" else p1[i][1] - p0[i][1]])
			got.append([p1[i][0], "+%d%%" % int(p1[i][1] - p0[i][1]) if p1[i][0][0] == "stat_0" else "등급 선택권" if p1[i][0][0] == "tab_패스" else p1[i][1] - p0[i][1]])   # Modified: C-332
	_gain_popup(nm, got)   # Modified: C-209


func _buy_all_growth() -> void:
	var n := 0   # Added: 결제창(0원) 경유 — 열린 미구매 구간 수만큼 정가 표시
	var sum := 0.0   # Added: P-12 — 구간마다 다른 보상의 합
	for lv in range(1, 21):
		if Passes.growth_level_open(game, lv) and not game.growth_bought.has("%d" % lv):
			n += 1
			sum += float(Passes.rows("성장")[lv - 1]["normal"])
	if n > 0:
		# Removed: _checkout("성장 패스 %d구간" % n, Passes.GROWTH_WON * n, "열린 성장 구간 %d개" % n, func(): _buy_all_growth_paid())
		_checkout("성장 패스 %d구간" % n, Passes.GROWTH_WON * n, "", func(): _pass_paid("성장 패스", _buy_all_growth_paid, _claim_all_growth), "", [[_gem_art(sum), NumFmt.korean(sum)]])   # Modified: C-191 / P-12


func _buy_all_growth_paid() -> void:   # Modified: 원래 _buy_all_growth 본문 (결제 뒤 실행)
	for lv in range(1, 21):
		if Passes.growth_level_open(game, lv):
			Passes.buy_growth(game, lv)
	_refresh()


func _claim_all_growth() -> void:
	for lv in range(1, 21):
		Passes.claim_growth(game, lv)
	_refresh()


# ── 리그 탭 (22 문서 3.3) ──
# Removed: C-27
# func _build_league() -> void:
# 	var v := VBoxContainer.new()
# 	v.name = "리그"
# 	tabs.add_child(v)
# 	league_label = Label.new()
# 	league_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# 	# v.add_child(league_label)   # Removed: G-21
# 	var lgc := _card(v)   # Added: G-21 — 장르 공통 리그 머리 카드: 큰 금색 "리그 · 내 순위" + 아래 작은 설명
# 	league_head = Label.new()
# 	league_head.add_theme_font_size_override("font_size", 22)
# 	league_head.add_theme_color_override("font_color", UiTheme.GOLD)
# 	league_head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# 	lgc.add_child(league_head)
# 	lgc.add_child(league_label)
# 	league_box = VBoxContainer.new()   # Added: UI-7
# 	v.add_child(league_box)
# 	# Removed: _btn(v, "리그 입장 (1-300 이후)", func(): League.start(game); _refresh())
# 	league_enter_btn = _btn(v, "리그 입장 (1-300 이후)", func(): League.start(game); _refresh())   # Modified: 루프 34회차 — 입장 후엔 숨김


var lg_ui := {}


# Removed: P-26 — 리그 없앰 (상대가 모두 가짜이고 내 전투력에 맞춰 만들어져 순위에 뜻이 없음)
# func _foe_draw(ci: Control, sz: Vector2, k: int) -> void:   # Added: C-155 — 대전 상대: 나를 마주 보는 모습, 이름, 나보다 세면 빨간 전투력
# 	var foes := League.foes(game)
# 	if foes.is_empty():
# 		return
# 	var f: Array = foes[k]
# 	# Removed: var bg := UiTheme.backdrop(7)
# 	var bg := UiTheme.backdrop(11)   # Modified: C-251
# 	# Removed: var tex := UiTheme.icon(Companions.illust(game, _bot_id(int(f[0]) % League.BOARD_NAMES.size())), 112)
# 	var tex := UiTheme.icon(_bot_pic(int(f[0]) % League.BOARD_NAMES.size()), 112)   # Modified: C-349
# 	ci.set_meta("kept", [bg, tex])
# 	var bw := sz.y * bg.get_width() / bg.get_height()
# 	ci.draw_texture_rect(bg, Rect2((sz.x - bw) * (0.2 + 0.3 * k), 0, bw, sz.y), false, Color(0.5, 0.5, 0.68))
# 	var ts := tex.get_size()
# 	# Removed: ci.draw_texture_rect(tex, Rect2((sz.x - ts.x) / 2.0, 0, -ts.x, ts.y), false)
# 	ci.draw_texture_rect(tex, Rect2(minf((sz.x - ts.x) / 2.0 + 26.0, sz.x - ts.x), 0, -ts.x, ts.y), false)   # Modified: C-225 — 얼굴이 다이아 수량과 겹치던 것
# 	ci.draw_polygon(PackedVector2Array([Vector2(0, sz.y - 62), Vector2(sz.x, sz.y - 62), sz, Vector2(0, sz.y)]), PackedColorArray([Color(0.04, 0.05, 0.14, 0), Color(0.04, 0.05, 0.14, 0), Color(0.04, 0.05, 0.14, 0.95), Color(0.04, 0.05, 0.14, 0.95)]))
# 	var gem := UiTheme.icon("res://assets/icons/cur_gem.png", 24)
# 	ci.set_meta("gem", gem)
# 	ci.draw_texture_rect(gem, Rect2(Vector2(4, 4), gem.get_size()), false)
# 	_pic_text(ci, Vector2(6.0 + gem.get_width(), 23), "+%d" % int(f[3]), 17, UiTheme.GOLD)
# 	_mid_text(ci, sz.y - 28.0, sz.x, str(f[1]).rstrip("0123456789"), 18, Color.WHITE)
# 	_mid_text(ci, sz.y - 8.0, sz.x, NumFmt.cp(f[2]), 17, Color("ff8a7a") if f[2] > League.power(game) else Color("8fe58a"))
#
#
# # Removed: P-26 — 리그 없앰 (상대가 모두 가짜이고 내 전투력에 맞춰 만들어져 순위에 뜻이 없음)
# # func _build_league() -> void:   # Modified: C-27 — 배너 카드
# # 	var v := VBoxContainer.new()
# # 	v.name = "리그"
# # 	tabs.add_child(v)
# # 	# Removed: lg_ui = _banner(v, 7, UiTheme.icon("res://assets/icons/tab_리그.png", 128), "")
# # 	lg_ui = _banner(v, 11, UiTheme.icon("res://assets/icons/tab_리그.png", 128), "")   # Modified: C-251
# # 	lg_ui["root"].get_child(0).modulate = Color(0.6, 0.6, 0.75)   # Added: C-247 — 밝은 하늘에 글이 묻히던 것, 아래 시상대와 같은 색조로
# # 	var lfr := Panel.new()   # Added: C-281 — 다른 화면 머리 배너와 같은 금색 테두리
# # 	lfr.add_theme_stylebox_override("panel", UiTheme.box(Color(0, 0, 0, 0), UiTheme.GOLD, 12, 2))
# # 	lfr.mouse_filter = Control.MOUSE_FILTER_IGNORE
# # 	lg_ui["root"].add_child(lfr)
# # 	league_head = lg_ui["title"]
# # 	league_label = lg_ui["sub"]
# # 	lg_ui["zone"] = Label.new()   # Added: C-213 — 이대로 정산되면 승급·강등인지
# # 	(lg_ui["zone"] as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# # 	lg_ui["side"].add_child(lg_ui["zone"])
# # 	league_enter_btn = _btn(lg_ui["side"], "입장", func(): League.start(game); _refresh())
# # 	# Removed: lg_ui["duel"] = _btn(lg_ui["side"], "대전", func():   # Added: C-110 — 보기만 하던 순위표에서 비슷한 순위의 상대와 겨룸
# # 	# Removed: 	var r := {}
# # 	# Removed: 	_claim("대전 보상", func(): r.merge(League.duel(game)), func():
# # 	# Removed: 		var bn: String = Companions.illust(game, _bot_id(r["bot"])).get_file().get_basename()
# # 	# Removed: 		battle_view.contest(7, [bn], r["name"], 0, 1, "", "승리!" if r["win"] else "패배", r["win"])))
# # 	var fr := HBoxContainer.new()   # Modified: C-155 — 상대를 모르고 누르던 [대전] → 상대 셋 가운데 고름
# # 	fr.add_theme_constant_override("separation", 8)
# # 	v.add_child(fr)
# # 	lg_ui["foes"] = fr
# # 	for k in range(3):
# # 		var fc := _card(fr)
# # 		fc.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
# # 		var pic := Control.new()
# # 		pic.custom_minimum_size.y = 128
# # 		pic.clip_contents = true
# # 		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
# # 		pic.draw.connect(func(): _foe_draw(pic, pic.size, k))
# # 		fc.add_child(pic)
# # 		var fb := _btn(fc, "", func():
# # 			var r := {}
# # 			_claim("승리", func(): r.merge(League.duel(game, k)), func():   # Modified: C-177 — "대전 보상"
# # 				# Removed: var bn: String = Companions.illust(game, _bot_id(r["bot"])).get_file().get_basename()
# # 				var bn: String = _bot_pic(r["bot"]).get_file().get_basename()   # Modified: C-349
# # 				# Removed: battle_view.contest(7, [bn], r["name"], 0, 1, "", "승리!" if r["win"] else "패배", r["win"]), 0.0, r))
# # 				battle_view.contest(11, [bn], r["name"], 0, 1, "", "승리!" if r["win"] else "패배", r["win"]), 0.0, r))   # Modified: C-251
# # 		fb.set_meta("pic", pic)
# # 	league_box = VBoxContainer.new()
# # 	v.add_child(league_box)
#
#
# # Removed: P-26 — 리그 없앰 (상대가 모두 가짜이고 내 전투력에 맞춰 만들어져 순위에 뜻이 없음)
# # func _league_result(r: Array) -> void:   # Added: C-213 — 지난주 정산: 새 리그 메달과 받은 다이아
# # 	var to := int(r[2])
# # 	# Removed: _gain_popup("%s %d위" % [League.NAMES[int(r[0])], int(r[1])], [[["league_%d" % to], League.NAMES[to]], [["cur_gem"], float(r[3])]], to >= int(r[0]))
# # 	var chg := " 승급" if to > int(r[0]) else " 강등" if to < int(r[0]) else " 리그"   # Added: C-314 — 올랐는지 내렸는지 안 보이던 것
# # 	# Removed: _gain_popup("%s %d위" % [League.NAMES[int(r[0])], int(r[1])], [[["league_%d" % to], League.NAMES[to].trim_suffix(" 리그") + " 리그"], [["cur_gem"], float(r[3])]], to >= int(r[0]))   # Modified: C-303 — "다이아"만 적혀 보석으로 읽히던 것
# # 	_gain_popup("%s %d위" % [League.NAMES[int(r[0])], int(r[1])], [[["league_%d" % to], League.NAMES[to].trim_suffix(" 리그") + chg], [["cur_gem"], float(r[3])]], to >= int(r[0]))   # Modified: C-314 / C-303


# ── 업적 탭 ──
const ACH_ICON := {"stage": "icons/stat_0", "world": "icons/tab_콘텐츠", "tier": "icons/cur_stone", "prestige": "icons/tab_특성", "pull": "icons/tab_소환", "normal": "art/face_hero", "ending": "art/boss_10",
	# Removed: "fast": "art/boss_10"
	"fast": "codex/r24", "event": "icons/tab_이벤트", "raid": "icons/ct_raid", "tower": "icons/ct_tower", "trial": "icons/stat_1", "vip15": "icons/tab_패스", "attend": "icons/tab_일일",   # Added: C-48
	"hero": "icons/tab_성장", "comp": "icons/sys_2", "dun": "icons/dg_2", "quest": "icons/tab_리포트"}   # Added: C-506

const ACH_GO := {"stage": "성장", "world": "성장", "tier": "성장", "prestige": "성장", "pull": "소환", "raid": "도전", "tower": "도전", "vip15": "상점", "attend": "일일", "comp": "소환", "dun": "던전"}   # Modified: C-506 / Added: C-238 — 누르면 그 업적을 하러 가는 화면


func _ach_medal(parent: Node, fam: String, n: int, sz: float) -> void:   # Added: C-223 — 둥근 메달 (같은 종류를 깬 만큼 동·은·금)
	var md := PanelContainer.new()
	var rim: Color = [Color("4b4f7d"), Color("c98a52"), Color("cfd8e6"), UiTheme.GOLD][mini(n, 3)]
	md.add_theme_stylebox_override("panel", UiTheme.box(rim.darkened(0.72), rim, int(sz / 2.0), 4))
	md.custom_minimum_size = Vector2(sz, sz)
	md.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	md.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(md)
	var ic := TextureRect.new()
	# Removed: ic.texture = UiTheme.icon("res://assets/%s.png" % ACH_ICON.get(fam, "icons/tab_업적"), int(sz * 0.67))
	var wboss := fam.begins_with("world_")   # Added: C-267 — 월드마다 같은 지도 그림이던 것 → 그 월드 보스
	ic.texture = UiTheme.icon("res://assets/%s.png" % (fam.replace("world_", "art/boss_") if wboss else ACH_ICON.get(fam, "icons/tab_업적")), int(sz * (0.8 if wboss else 0.67)))
	ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	if wboss:   # Added: C-267 — 옆으로 넓은 보스가 메달을 타원으로 늘리지 않게
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	md.add_child(ic)


func _ach_got_fill(gm: PlayerGame) -> void:   # Added: C-223 — 달성하면 화면에서 사라져 모은 것을 볼 수 없던 업적
	var got: Array = Achievements.list(gm).filter(func(q): return gm.ach_done.has(q[0]))
	ach_got.get_parent().get_parent().visible = not got.is_empty()
	# Removed: if ach_got.get_child_count() == got.size():
	if ach_got.get_meta("n", 0) == got.size():   # Modified: C-301 — 메달 수가 달성 수와 달라짐
		return
	ach_got.set_meta("n", got.size())
	for ch in ach_got.get_children():
		ach_got.remove_child(ch)
		ch.queue_free()
	var rank := {}
	var top := {}   # Added: C-301 — 낮은 단계까지 늘어놓아 화면 밖으로 넘치던 것 → 종류마다 가장 높은 메달 하나
	# Removed: for q in got:
	for q in got:   # Modified: C-301
		var qf: String = str(q[0]).split("_")[0]
		rank[qf] = rank.get(qf, 0) + 1
		top[qf] = q
	ach_got.columns = 4 if top.size() in [4, 7, 8] else 5
	for fam in top:
		var q: Array = top[fam]
		# Removed: var fam: String = str(q[0]).split("_")[0]
		# Removed: rank[fam] = rank.get(fam, 0) + 1
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ach_got.add_child(v)
		# Removed: _ach_medal(v, fam, rank[fam], 60)
		# Removed: _ach_medal(v, "ending" if q[0] == "stage_4" else fam, rank[fam], 60)   # Modified: C-258 — 마왕 처치는 마왕 그림
		# Removed: _ach_medal(v, "ending" if q[0] == "stage_4" else str(q[0]) if fam == "world" else fam, rank[fam], 60)   # Modified: C-267 / C-258 — 마왕 처치는 마왕 그림
		_ach_medal(v, "ending" if q[0] == "stage_4" else str(q[0]) if fam == "world" else fam, rank[fam], 72)   # Modified: C-301 — 줄이 줄어든 만큼 크게
		var l := Label.new()
		l.text = str(q[1]).trim_suffix(" 돌파").trim_suffix(" 진입")
		if l.text.length() > 9:   # Added: C-553 — "누적 소환 300만 / 회" 처럼 끝 글자만 다음 줄로 떨어지던 것 → 마지막 낱말에서 줄 바꿈
			l.text = l.text.left(l.text.rfind(" ")) + "\n" + l.text.substr(l.text.rfind(" ") + 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
		v.add_child(l)


func _ach_tile(gm: PlayerGame, a: Array) -> void:   # Added: C-144 — 업적 한 칸: 메달(같은 종류를 깬 만큼 동·은·금), 이름, 진행, 보상
	var fam: String = str(a[0]).split("_")[0]
	var n := 0
	for k in gm.ach_done:
		if str(k).split("_")[0] == fam:
			n += 1
	var v := _card(ach_box)
	(v.get_parent() as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Removed: v.alignment = BoxContainer.ALIGNMENT_CENTER   # C-290 — 막대가 없는 칸만 메달이 아래로 처지던 것 → 위에서부터
	# Removed: var md := PanelContainer.new()
	# Removed: var rim: Color = [Color("4b4f7d"), Color("c98a52"), Color("cfd8e6"), UiTheme.GOLD][mini(n, 3)]
	# Removed: md.add_theme_stylebox_override("panel", UiTheme.box(rim.darkened(0.72), rim, 39, 4))
	# Removed: md.custom_minimum_size = Vector2(78, 78)
	# Removed: md.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	# Removed: md.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Removed: v.add_child(md)
	# Removed: var ic := TextureRect.new()
	# Removed: ic.texture = UiTheme.icon("res://assets/%s.png" % ACH_ICON.get(fam, "icons/tab_업적"), 52)
	# Removed: ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	# Removed: md.add_child(ic)
	# Removed: _ach_medal(v, fam, n, 78)   # Modified: C-223
	# Removed: _ach_medal(v, "ending" if a[0] == "stage_4" else fam, n, 78)   # Modified: C-258 / C-223
	_ach_medal(v, "ending" if a[0] == "stage_4" else str(a[0]) if fam == "world" else fam, n, 68)   # Modified: C-483 (78) — 아래 달성 줄이 조금 잘리던 것 / C-267 / C-258 / C-223
	if ACH_GO.has(fam):   # Added: C-238 — 눌러도 아무 일이 없던 칸
		var gb := Button.new()
		for st in ["normal", "hover", "focus"]:
			gb.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		gb.add_theme_stylebox_override("pressed", UiTheme.box(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), 8))
		gb.mouse_filter = Control.MOUSE_FILTER_PASS   # 칸을 잡고 끌어도 목록이 내려가게
		gb.pressed.connect(func(): _sfx("click"); _go_page(ACH_GO[fam]))
		var gl := Label.new()
		gl.text = "▶"
		gl.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
		gl.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		gl.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		gb.add_child(gl)
		v.get_parent().add_child(gb)
	var nl := Label.new()
	nl.text = a[1]
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.add_theme_font_size_override("font_size", 16)
	nl.clip_text = true
	v.add_child(nl)
	var pb := ProgressBar.new()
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
	pl.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (15)
	pl.add_theme_color_override("font_outline_color", Color("14142b"))
	pl.add_theme_constant_override("outline_size", 6)
	pl.grow_vertical = Control.GROW_DIRECTION_BOTH   # Added: C-633
	pb.add_child(pl)
	# Removed: pb.modulate.a = 1.0 if Achievements.ratio(gm, a[0]) >= 0.0 else 0.0   # 잴 수 없는 업적은 막대 자리만
	pb.visible = Achievements.ratio(gm, a[0]) >= 0.0 or pl.text != ""   # Modified: C-380 — 남은 시간만 있는 업적   # Modified: C-223 — 빈 막대 자리가 가운데에 뚫려 있던 것
	var gc := HBoxContainer.new()
	gc.alignment = BoxContainer.ALIGNMENT_CENTER
	if Achievements.TITLES.has(a[0]):   # Added: C-534 — 이 업적이 주는 칭호
		var tt: Array = Achievements.TITLES[a[0]]
		var tl := Label.new()
		tl.text = tt[0]
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 16)
		tl.add_theme_color_override("font_color", Codex.rarities[tt[2]]["color"])
		v.add_child(tl)
	gc.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END   # Added: C-290 — 보상은 늘 칸 맨 아래
	v.add_child(gc)
	# Removed: _chips(gc, [[["cur_gem"], Achievements.REWARD]], 26)
	_chips(gc, [[["cur_gem"], Achievements.reward(a[0])]], 26)   # Modified: C-211


func _build_ach() -> void:
	var sc := ScrollContainer.new()
	sc.name = "업적"
	tabs.add_child(sc)
	var av := VBoxContainer.new()   # Added: UI-6 — 머리글 + 카드 목록
	av.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(av)
	ach_label = Label.new()
	# ach_label.custom_minimum_size = Vector2(1100, 0)   # Removed: UI-6 — 가로 화면 시절 폭
	ach_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# sc.add_child(ach_label)   # Removed: UI-6
	# Removed: av.add_child(ach_label)
	ach_label.add_theme_color_override("font_color", UiTheme.GOLD)   # Added: C-48
	ach_label.add_theme_font_size_override("font_size", 18)
	# Removed: av.add_child(ach_label)
	var ahr := HBoxContainer.new()   # Modified: C-132 — 글 한 줄 → 트로피와 전체 진행 막대
	ahr.add_theme_constant_override("separation", 14)
	_card(av).add_child(ahr)
	var tbn := _btn(ahr, "칭호", func(): _title_popup())   # Added: C-534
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
	ach_bar = ProgressBar.new()
	ach_bar.show_percentage = false
	ach_bar.custom_minimum_size.y = 18
	amv.add_child(ach_bar)
	# Removed: ach_box = VBoxContainer.new()
	# Removed: av.add_child(ach_box)
	ach_box = _grid3(av)   # Modified: C-144
	var gcv := _card(av)   # Added: C-223
	ach_got = _grid3(gcv)
	ach_got.columns = 5
	ach_got.add_theme_constant_override("v_separation", 12)


# ── 일일 탭 (출석부·미션, 13 문서) ──
func _cell_labels(b: Button, low := 4.0) -> void:   # Added: C-212 — 보상 칸 공통: 오른쪽 아래 작은 수량(amt), 가운데 ✔(ok)
	for nd in [["amt", 17, HORIZONTAL_ALIGNMENT_RIGHT, VERTICAL_ALIGNMENT_BOTTOM, Color.WHITE], ["ok", 40, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER, Color("6fe06f")]]:
		var al := Label.new()
		al.name = nd[0]
		al.add_theme_font_size_override("font_size", nd[1])
		al.add_theme_color_override("font_color", nd[4])
		al.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.14))
		al.add_theme_constant_override("outline_size", 6)
		al.horizontal_alignment = nd[2]
		al.vertical_alignment = nd[3]
		al.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(al)
		al.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		al.offset_right = -9.0 if nd[0] == "amt" else 0.0
		al.offset_bottom = -low if nd[0] == "amt" else 4.0 - low


func _reward_tile(b: Button, h: int) -> void:   # Added: C-29 — 다이아 그림 + 양 + 조건 칸
	# Removed: _tile(b, Vector2(0, h), 34)
	# Removed: b.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 34)
	# Removed: _tile(b, Vector2(0, h), 46)   # Modified: C-212 — 패스 칸처럼 큰 그림 + 작은 수량, 조건은 아래
	_tile(b, Vector2(0, h), 64)   # Modified: C-288 — 넓은 보석 더미 그림이 폭에 걸려 낮아져 글이 위로 밀리던 것 / C-212 — 패스 칸처럼 큰 그림 + 작은 수량, 조건은 아래
	b.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 46)
	_cell_labels(b, 36.0)
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))


func _wait_look(b: Button, on: bool) -> void:   # Added: C-73 — 아직 못 받는 보상 칸은 밝은 그림과 글자로 (받은 칸과 똑같은 회색이던 것)
	if b.get_meta("wait", false) == on:
		return
	b.set_meta("wait", on)
	if on:
		# Removed: b.add_theme_stylebox_override("disabled", UiTheme.tex("tab_off"))
		b.add_theme_stylebox_override("disabled", UiTheme.box(Color("35285c"), UiTheme.GOLD, 10, 2) if b.has_meta("big") else UiTheme.tex("tab_off"))   # Modified: C-111
		b.add_theme_color_override("font_disabled_color", UiTheme.TEXT)
		b.add_theme_color_override("icon_disabled_color", Color.WHITE)
	else:
		b.remove_theme_stylebox_override("disabled")
		b.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)
		b.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))


func _it_icon(it: Array, px: int) -> Texture2D:   # Added: C-463 — [그림, 양] → 그림 (다이아는 많을수록 큰 더미)
	return _rw_icon(it[1], px) if it[0] == "cur_gem" else UiTheme.icon("res://assets/icons/%s.png" % it[0], px)


func _rw_icon(n: float, px: int) -> Texture2D:   # Added: C-112 — 보상 다이아가 많을수록 큰 더미 그림
	return UiTheme.icon("res://assets/icons/%s.png" % ("cur_gem" if n < 500.0 else "gem_pack_2" if n < 2000.0 else "gem_pack_3" if n < 10000.0 else "gem_pack_4" if n < 100000.0 else "gem_pack_5"), px)   # Modified: C-554 — 2000 과 30만이 같은 그림이던 것


func _reward_state(b: Button, amount: float, cond: String, got: bool, can: bool, frac := -1.0, pic := "cur_gem") -> void:   # Modified: C-463 — pic: 다이아가 아닌 보상 그림 / Added: C-29
	# Removed: b.text = "%s\n%s" % [NumFmt.korean(amount), cond]
	# Removed: b.text = "%s\n%s" % [NumFmt.korean(amount), cond]
	b.text = cond   # Modified: C-212
	(b.get_node("amt") as Label).text = _amt(amount)   # Modified: C-500 — 팝업과 같은 반올림 / C-497 — "78.2" 개
	(b.get_node("ok") as Label).text = "✔"
	(b.get_node("ok") as Label).visible = got
	if b.get_meta("amt", -1.0) != amount:   # Added: C-112
		b.set_meta("amt", amount)
		# Removed: b.icon = _rw_icon(amount, 34)
		b.icon = _it_icon([pic, amount], 46)   # Modified: C-463 / C-212
	b.disabled = not can
	_hl(b, can)
	_wait_look(b, not got and not can)
	# Removed: _tile_state(b, "✔" if got else "", false, -1.0 if got else frac)
	_tile_state(b, "", false, -1.0 if got else frac)   # Modified: C-212


# Removed: const MISSION_ICON := {"login": "icons/tab_일일", "upg": "icons/tab_성장", "pulls": "icons/tab_소환", "boss": "art/boss_1", "dungeon": "icons/tab_던전", "events": "icons/tab_이벤트", "qh": "icons/tab_훈련소",
const MISSION_ICON := {"login": "icons/tab_일일", "upg": "icons/tab_성장", "pulls": "icons/tab_소환", "boss": "art/boss_1", "dungeon": "icons/tab_던전", "events": "icons/tab_이벤트", "qh": "icons/tab_사냥",   # Modified: C-288 — 횃불 그림이던 것 → 전투 화면의 빠른 사냥 단추와 같은 그림
	"kill": "icons/stat_0", "exp": "icons/tab_콘텐츠", "raid": "icons/ct_raid", "tower": "icons/ct_tower", "promo": "icons/cur_stone", "boxdays": "icons/tab_업적", "dshop": "icons/tab_상점"}   # Added: C-50 / C-231 — 원정 그림


func _mission_row(box: Node, key: Callable, pts: int) -> Dictionary:   # Added: C-50 — 미션 한 줄: 그림, 이름, 막대(안에 진행 수), 점수, [이동]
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
	bar[0].custom_minimum_size.y = 20
	bar[1].add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
	var pl := Label.new()
	pl.text = "+%d점" % pts
	pl.add_theme_color_override("font_color", UiTheme.GOLD)
	h.add_child(pl)
	var b := _btn(h, "이동", func():
		var pg: String = MISSION_GO.get(key.call(), "")
		if pg == "@qh":
			_qh_popup()
		elif pg != "":
			# Removed: _open_page(pg))
			_go_page(pg))   # Modified: C-230 — 새 게임의 "던전 소탕" 이 잠긴 던전을 그대로 열던 것
	b.custom_minimum_size = Vector2(72, 48)
	return {"card": card.get_parent(), "icon": ic, "name": l, "bar": bar, "go": b, "key": ""}


func _mission_set(r: Dictionary, info: Array, n: int, done: bool) -> void:   # Added: C-50 — 끝난 미션은 숨김 (점수는 위 막대에 보임)
	r["card"].visible = not done
	r["name"].text = info[0]
	r["bar"][0].value = float(mini(n, info[2])) / float(info[2])
	r["bar"][1].text = "%d / %d" % [mini(n, info[2]), info[2]]
	r["go"].disabled = not MISSION_GO.has(info[1])
	r["go"].modulate.a = 1.0 if MISSION_GO.has(info[1]) else 0.0   # 갈 곳이 없어도 자리는 남겨 줄을 맞춤
	var at := _page_lock(MISSION_GO.get(info[1], ""))   # Added: C-230 — 잠긴 곳은 여는 스테이지를 어둡게
	r["go"].text = "이동" if at == "" else at
	r["go"].self_modulate = Color.WHITE if at == "" else Color(0.72, 0.72, 0.82)
	if r["key"] != info[1]:
		r["key"] = info[1]
		r["icon"].texture = UiTheme.icon("res://assets/%s.png" % MISSION_ICON.get(info[1], "icons/tab_일일"), 40)


func _build_daily() -> void:
	var v := VBoxContainer.new()
	v.name = "일일"
	tabs.add_child(v)
	# Removed: var ca := _btn(v, "모두 받기", func(): _claim("보상", func(): Badges.claim_all(game)))   # Modified: C-29 — 글 알림 → 받은 것 창
	var crow := HBoxContainer.new()   # Modified: C-431 — [한 번에 끝내기]와 한 줄로
	v.add_child(crow)
	var ca := _btn(crow, "모두 받기", func(): _claim("보상", func(): Badges.claim_all(game)))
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
	# Removed: var ca := _btn(v, "모두 받기", func():   # Added: 출석·미션 상자·레이스·패스·이벤트 영웅 일괄 수령
	# Removed: var got := Badges.claim_all(game)
	# Removed: battle_view.flash("보상 %d개 받음" % got if got > 0 else "받을 보상이 없습니다")
	# Removed: _refresh())
	ca.custom_minimum_size = Vector2(0, BTN_MIN_H)   # Modified: UI-5 — ui_audit 작은 버튼 → 48px
	# btn_wheel = _btn(v, "", _wheel)   # Removed: F51 룰렛 걷어 냄 (주간 행운 룰렛 버튼이 _wheel 을 부름)
	# Removed: btn_attend = _btn(v, "", func(): Daily.claim_attend(game); _refresh())
	var arow := HBoxContainer.new()   # Modified: C-29 — 출석 버튼 → 7일 칸 (장르 공통 출석판)
	_card(v).add_child(arow)
	for i in range(Daily.ATTEND_CYCLE.size()):
		var at := _btn(arow, "", func(): _claim("출석 보상", func(): Daily.claim_attend(game)))
		_reward_tile(at, 100)   # Modified: C-212 — 92
		if i == Daily.ATTEND_CYCLE.size() - 1:   # Added: C-112 — 마지막 날은 금테
			at.set_meta("big", true)
		attend_tiles.append(at)
	day_pic = Control.new()   # Added: C-112 — [크게] 로 볼 때 맨 위 그림 (작은 화면에서는 자리만 차지해 숨김)
	day_pic.custom_minimum_size.y = 170
	day_pic.clip_contents = true
	var dp := day_pic
	dp.draw.connect(func():
		_team_draw(dp, dp.size)
		dp.draw_rect(Rect2(Vector2.ONE, dp.size - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # Added: C-277
		_left_shade(dp, dp.size, 170.0)   # Added: C-310
		_pic_text(dp, Vector2(16, 42), "%d일차" % game.day, 30, UiTheme.GOLD)
		# Removed: _pic_text(dp, Vector2(16, 72), "출석 %d일" % game.attend_count, 18, UiTheme.TEXT)
		pass)   # Modified: C-209 — 바로 위의 "33일차" 와 같은 뜻
	v.add_child(day_pic)
	v.move_child(day_pic, 0)
	daily_label = Label.new()
	daily_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var dcard := _card(v)   # Modified: 일일 미션 카드
	dcard.add_child(daily_label)
# Removed: 	for i in range(Daily.SLOTS.size()):   # Added: 미션 줄마다 [이동] (상용 공통)
# Removed: 		var mr := HBoxContainer.new()
# Removed: 		dcard.add_child(mr)
# Removed: 		var ml := Label.new()
# Removed: 		ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# mr.add_child(ml)   # Removed: G-16
# Removed: 		var mlc := VBoxContainer.new()   # Added: G-16 — 장르 공통 미션 줄: 이름 아래 진행 막대
# Removed: 		mlc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# Removed: 		mr.add_child(mlc)
# Removed: 		mlc.add_child(ml)
# Removed: 		var mlp := ProgressBar.new()
# Removed: 		mlp.show_percentage = false
# Removed: 		mlp.custom_minimum_size = Vector2(0, 8)
# Removed: 		mlc.add_child(mlp)
# Removed: 		var mb := _btn(mr, "이동 ▶", func():
# Removed: 			var pg: String = MISSION_GO.get(Daily.slot_info(game, i)[1], "")
# Removed: 			if pg == "@qh":   # Added: 루프 17회차 — 빠른 사냥은 창
# Removed: 				_qh_popup()
# Removed: 			elif pg != "":
# Removed: 				_open_page(pg))
# Removed: 		mb.add_theme_font_size_override("font_size", 14)   # Modified: UI-4 — ui_audit 작은 글자/버튼
# Removed: 		mr.custom_minimum_size.y = 48   # Added: [이동] 버튼이 없는 줄도 같은 높이 (줄 간격이 들쭉날쭉하던 것)   # Modified: UI-4 — ui_audit 작은 글자/버튼
# Removed: 		mb.custom_minimum_size = Vector2(72, 48)   # Modified: UI-4 — ui_audit 작은 글자/버튼
# Removed: 		mission_rows.append([ml, mb, mlp])   # Modified: G-16 — 진행 막대
	for i in range(Daily.SLOTS.size()):   # Modified: C-50 — 글과 막대뿐이던 줄 → 그림·막대·점수 카드 (주간과 같은 함수)
		mission_rows.append(_mission_row(dcard, func(): return Daily.slot_info(game, i)[1], 10))
	var row := HBoxContainer.new()
	dcard.add_child(row)
	dcard.move_child(row, 1)   # Added: G-17 — 장르 공통: 포인트 상자 줄은 미션 목록 위 (제목 바로 아래)
	var rowp := ProgressBar.new()   # Added: G-17 — 포인트 막대
	rowp.show_percentage = false
	rowp.custom_minimum_size = Vector2(0, 10)
	rowp.max_value = Daily.CHEST_POINTS[-1]
	dcard.add_child(rowp)
	dcard.move_child(rowp, 1)
	pt_bars.append(rowp)
	for i in range(Daily.CHEST_POINTS.size()):
		chest_buttons.append(_btn(row, "", func(): _claim("일일 상자", func(): Daily.claim_chest(game, i))))
	weekly_label = Label.new()   # Added: 주간 미션
	weekly_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var wcard := _card(v)   # Modified: 주간 미션 카드
	wcard.add_child(weekly_label)
# Removed: 	for i in range(Daily.WSLOTS.size()):   # Added: 주간 미션 줄마다 [이동]
# Removed: 		var wr := HBoxContainer.new()
# Removed: 		wcard.add_child(wr)
# Removed: 		var wml := Label.new()
# Removed: 		wml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# wr.add_child(wml)   # Removed: G-16
# Removed: 		var wmlc := VBoxContainer.new()   # Added: G-16 — 장르 공통 미션 줄: 이름 아래 진행 막대
# Removed: 		wmlc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# Removed: 		wr.add_child(wmlc)
# Removed: 		wmlc.add_child(wml)
# Removed: 		var wmlp := ProgressBar.new()
# Removed: 		wmlp.show_percentage = false
# Removed: 		wmlp.custom_minimum_size = Vector2(0, 8)
# Removed: 		wmlc.add_child(wmlp)
# Removed: 		var wmb := _btn(wr, "이동 ▶", func():
# Removed: 			var pg: String = MISSION_GO.get(Daily.wslot_info(game, i)[1], "")
# Removed: 			if pg == "@qh":   # Added: 루프 17회차 — 빠른 사냥은 창
# Removed: 				_qh_popup()
# Removed: 			elif pg != "":
# Removed: 				_open_page(pg))
# Removed: 		wmb.add_theme_font_size_override("font_size", 14)   # Modified: UI-4 — ui_audit 작은 글자/버튼
# Removed: 		wr.custom_minimum_size.y = 48   # Added: [이동] 버튼이 없는 줄도 같은 높이 (줄 간격이 들쭉날쭉하던 것)   # Modified: UI-4 — ui_audit 작은 글자/버튼
# Removed: 		wmb.custom_minimum_size = Vector2(72, 48)   # Modified: UI-4 — ui_audit 작은 글자/버튼
# Removed: 		wmission_rows.append([wml, wmb, wmlp])   # Modified: G-16 — 진행 막대
	for i in range(Daily.WSLOTS.size()):   # Modified: C-50
		wmission_rows.append(_mission_row(wcard, func(): return Daily.wslot_info(game, i)[1], 15))
	var wrow := HBoxContainer.new()
	wcard.add_child(wrow)
	wcard.move_child(wrow, 1)   # Added: G-17 — 장르 공통: 포인트 상자 줄은 미션 목록 위 (제목 바로 아래)
	var wrowp := ProgressBar.new()   # Added: G-17 — 포인트 막대
	wrowp.show_percentage = false
	wrowp.custom_minimum_size = Vector2(0, 10)
	wrowp.max_value = Daily.WCHEST_POINTS[-1]
	wcard.add_child(wrowp)
	wcard.move_child(wrowp, 1)
	pt_bars.append(wrowp)
	for i in range(Daily.WCHEST_POINTS.size()):
		wchest_buttons.append(_btn(wrow, "", func(): _claim("주간 상자", func(): Daily.claim_wchest(game, i))))
	var evp := VBoxContainer.new()   # Added: G-4 — 주간 이벤트(룰렛·주사위·빙고·월드 오픈·처치 레이스)는 장르 공통 [이벤트] 탭으로 (일일 탭엔 출석·미션만)
	evp.name = "이벤트"
	tabs.add_child(evp)
	v = evp
	# Removed: roulette_btn = _btn(v, "", _wheel)   # Modified: 칸 돌림 연출 창으로
	claim_ev_btn = _btn(v, "모두 받기", func(): _claim("보상", func(): Badges.claim_all(game)))   # Added: C-62 — 이벤트 화면에서도 한 번에
	var ev2 := HBoxContainer.new()   # Added: C-29 — 룰렛·주사위를 그림 칸 둘로
	v.add_child(ev2)
	roulette_btn = _btn(ev2, "", _wheel)
	# roulette_btn = _btn(v, "", func():   # Removed: 결과 글만 바뀌던 방식
	# 	var r := Daily.spin_roulette(game)
	# 	roulette_msg = "" if r < 0.0 else "  → 다이아 +%d" % r
	# 	_refresh())   # Added: 주간 행운 룰렛
	# Removed: dice_btn = _btn(v, "", func(): Daily.roll_dice(game); _refresh())   # Added: 주간 주사위 보드
	# Removed: dice_btn = _btn(ev2, "", func(): _claim("주사위", func(): Daily.roll_dice(game)))
	dice_btn = _btn(ev2, "", _dice)   # Modified: C-91 — "다이아 50" 창만 뜨던 것 → 말판
	# Removed: for it in [[roulette_btn, "ev_wheel"], [dice_btn, "ev_dice"]]:
	bingo_btn = _btn(ev2, "", _bingo)   # Added: C-92
	# Removed: for it in [[roulette_btn, "ev_wheel"], [dice_btn, "ev_dice"], [bingo_btn, "ev_bingo"]]:
		# Removed: # Removed: _tile(it[0], Vector2(300, 88), 60)
		# Removed: _tile(it[0], Vector2(200, 88), 60)
		# Removed: it[0].icon = UiTheme.icon("res://assets/art/%s.png" % it[1], 56)
		# Removed: it[0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: it[0].add_theme_font_size_override("font_size", 18)
		# Removed: it[0].alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Removed: it[0].icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Removed: it[0].vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	# Removed: # Removed: bingo_label = Label.new()   # Added: 주간 빙고 5x5
	# Removed: # Removed: v.add_child(bingo_label)
	# Removed: # Removed: var bcard := _card(v)
	# Removed: # Removed: bcard.add_child(bingo_label)
	# Removed: # Removed: var bgrid := GridContainer.new()
	# Removed: # Removed: bgrid.columns = 5
	# Removed: # Removed: v.add_child(bgrid)
	# Removed: # Removed: bcard.add_child(bgrid)
	# Removed: # Removed: for i in range(25):
	# Removed: # Removed: 	bingo_buttons.append(_btn(bgrid, str(i + 1), func(): _claim("빙고", func(): Daily.open_bingo(game, i))))
	# Removed: # Removed: 	bingo_buttons[-1].icon_alignment = HORIZONTAL_ALIGNMENT_CENTER   # Added: C-8
	# Removed: # Removed: 	bingo_buttons[-1].size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Modified: UI-5 — ui_audit 작은 버튼 → 48px (빙고 칸 37px 폭 → 줄을 채움)
	ev2.add_theme_constant_override("separation", 6)
	for it in [[roulette_btn, "ev_wheel"], [dice_btn, "ev_dice"], [bingo_btn, "ev_bingo"]]:   # Modified: C-158 — 작은 단추 → 움직이는 그림 카드 (이름과 횟수도 그림 위에)
		_tile(it[0], Vector2(200, 104), 60)
		it[0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		it[0].set_meta("big", 190)
		it[0].set_meta("small", 104)
		banner_pics.append(it[0])
		var pic := Control.new()
		pic.clip_contents = true
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		it[0].add_child(pic)
		pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		pic.draw.connect(func(): _ev_draw(pic, pic.size, it[1]))
		pic.create_tween().set_loops().tween_callback(func():
			if pic.is_visible_in_tree():
				pic.queue_redraw()).set_delay(0.05)
	wopen_label = Label.new()   # Added: 월드 오픈 이벤트 (7일)
	wopen_label.custom_minimum_size.y = 170   # Added: C-105 — 작은 글 한 줄 → 월드 그림 띠 (글 위에 덮어 그림)
	wopen_label.clip_contents = true
	# Removed: wopen_label.draw.connect(func(): _wopen_draw(wopen_label, wopen_label.size))
	wopen_label.draw.connect(func(): _wopen_draw(wopen_label, wopen_label.size) if WorldOpen.active(game) else _next_draw(wopen_label, wopen_label.size))   # Modified: C-158
	v.add_child(wopen_label)
	wopen_label.set_meta("big", 170)   # Added: C-132
	wopen_label.set_meta("small", 104)
	banner_pics.append(wopen_label)
# Removed: 	for i in range(WorldOpen.MISSIONS.size()):
# Removed: 		wopen_buttons.append(_btn(v, "", func(): WorldOpen.claim(game, i); _refresh()))
	wopen_box = VBoxContainer.new()   # Modified: C-42 — 긴 글 버튼 7개 → 글 + 막대 + 보상 버튼
	v.add_child(wopen_box)
	for i in range(WorldOpen.MISSIONS.size()):
		var wr := HBoxContainer.new()
		wr.add_theme_constant_override("separation", 12)
		_card(wopen_box).add_child(wr)
		var wic := TextureRect.new()   # Added: C-112 — 일일 미션처럼 줄마다 그림
		wic.texture = UiTheme.icon("res://assets/%s.png" % (MISSION_ICON[["kill", "raid", "boss", "pulls", "dungeon", "promo"][i]] if i < 6 else "icons/tab_업적"), 44)
		wic.custom_minimum_size = Vector2(48, 48)
		wic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		wr.add_child(wic)
		var wv := VBoxContainer.new()
		wv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wr.add_child(wv)
		var wl := Label.new()
		wl.text = WorldOpen.MISSIONS[i][0]
		wv.add_child(wl)
		wopen_bars.append(_bar(wv))
		wopen_bars[-1][0].custom_minimum_size.y = 24
		# Removed: var wgo: String = ["", "raid", "", "pulls", "dungeon", "promo", ""][i]
		# Removed: var wgo: String = ["kill", "raid", "boss", "pulls", "dungeon", "promo", ""][i]
		var wgo := WorldOpen.key(game, i)   # Modified: C-536 (누를 때 다시 물음)
		# Modified: C-344 / C-222 — 일일 미션처럼 할 곳으로
		# Removed: var wg := _btn(wr, "이동", func(): _open_page(MISSION_GO[wgo]))
		var wg := _btn(wr, "이동", func(): _go_page(MISSION_GO[WorldOpen.key(game, i)]))   # Modified: C-230
		wg.custom_minimum_size = Vector2(72, 48)
		wg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		wg.modulate.a = 1.0 if wgo != "" else 0.0   # 갈 곳이 없어도 자리는 남겨 줄을 맞춤
		wg.disabled = wgo == ""
		var wb := _btn(wr, "", func(): _claim("월드 미션", func(): WorldOpen.claim(game, i)))
		wb.set_meta("go", wg)
		# Removed: wb.custom_minimum_size = Vector2(150, 56)
		# Removed: if WorldOpen.MISSIONS[i][1] > 0.0:
		# Removed: wb.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 28)
		wb.custom_minimum_size = Vector2(92, 68)   # Modified: C-212 — 그림과 수량이 양 끝으로 떨어져 있던 것 → 보상 칸
		wb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wb.icon = _rw_icon(WorldOpen.MISSIONS[i][1], 50) if i > 0 else UiTheme.icon("res://assets/icons/tab_패스.png", 50)
		wb.add_theme_color_override("icon_disabled_color", Color(0.62, 0.62, 0.7))
		_cell_labels(wb)
		wopen_buttons.append(wb)
	race_label = Label.new()   # Added: 주간 처치 레이스
	var rcard := _card(v)   # Modified: 카드
	# Removed: v.move_child(rcard.get_parent(), 1)   # Added: C-29 — 날마다 보는 레이스를 빙고 위로
	v.move_child(rcard.get_parent(), 2)   # Modified: C-62 — 순서: 모두 받기, 룰렛·주사위, 월드 오픈, 레이스, 빙고
	# Removed: v.move_child(wopen_label, 1)   # Added: C-42 — 7일 한정 미션을 빙고 아래에서 위로
	v.move_child(wopen_label, 2)   # Modified: C-62 — 맨 위에 [모두 받기]가 생겨 한 칸씩 뒤로
	# Removed: v.move_child(wopen_box, 2)
	v.move_child(wopen_box, 3)   # Modified: C-62
	rcard.add_child(race_label)
	var rrow := HBoxContainer.new()
	rcard.add_child(rrow)
	for i in range(Daily.RACE_KILLS.size()):
		race_buttons.append(_btn(rrow, "", func(): _claim("처치 레이스", func(): Daily.claim_race(game, i))))
	srace_label = Label.new()   # Added: C-530
	rcard.add_child(srace_label)
	var srow := HBoxContainer.new()
	rcard.add_child(srow)
	for i in range(Daily.RACE_PULLS.size()):
		race_buttons.append(_btn(srow, "", func(): _claim("소환 레이스", func(): Daily.claim_race(game, Daily.RACE_KILLS.size() + i))))
	_season_shop(v)   # Added: C-490
	for cb in chest_buttons + wchest_buttons + race_buttons:   # Added: 보상 버튼 줄 글자 줄바꿈 — 한 줄이면 1280 화면보다 넓어져 오른쪽이 잘림
		# Removed: cb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Removed: _reward_tile(cb, 84)   # Modified: C-29
		_reward_tile(cb, 100)   # Modified: C-212
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL


# ── 콘텐츠 탭 (레이드·탑·원정, 26 문서) ──
# Removed: C-27 — 글과 버튼만 있던 옛 콘텐츠 화면
# func _build_contents() -> void:
# 	var v := VBoxContainer.new()
# 	v.name = "콘텐츠"
# 	tabs.add_child(v)
# 	cont_info = Label.new()
# 	cont_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# 	v.add_child(cont_info)
# 	var rbr := HBoxContainer.new()   # Added: 레이드 보스 그림 카드 3장 (열리지 않은 레이드는 어둡게)
# 	rbr.add_theme_constant_override("separation", 8)
# 	v.add_child(rbr)
# 	for ri in range(Unlocks.RAID_NAMES.size()):
# 		var rcv := _card(rbr)
# 		rcv.custom_minimum_size = Vector2(150, 0)
# 		var rim := TextureRect.new()
# 		# Removed: rim.texture = load("res://assets/pixel/raid_boss_%d.png" % ri) / rim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
# 		rim.texture = UiTheme.sprite("raid_boss_%d" % ri)   # Modified: 그래픽 개편 — 매끈한 그림
# 		rim.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
# 		rim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
# 		rim.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
# 		rim.flip_h = true
# 		rim.custom_minimum_size = Vector2(0, 72)
# 		rcv.add_child(rim)
# 		var rnl := Label.new()
# 		rnl.text = Unlocks.RAID_NAMES[ri]
# 		rnl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# 		rcv.add_child(rnl)
# 		raid_cards.append(rcv.get_parent())
# 	var r1 := HBoxContainer.new()
# 	_card(v).add_child(r1)   # Modified: 카드
# 	btn_raid = _btn(r1, "레이드 도전", func(): _cont_msg(Unlocks.run_raid(game), "레이드"))
# 	btn_tower = _btn(r1, "무한의 탑 도전", func():   # Modified: 오늘 횟수를 다 썼으면 광고 보고 1회 더
# 		if game.tower_runs >= Unlocks.TOWER_RUNS and not Ads.watch(game, "tower"):
# 			return
# 		_cont_msg(Unlocks.run_tower(game), "탑"))
# 	for pr in [[btn_raid, "raid"], [btn_tower, "tower"]]:   # Added: 레이드·탑 버튼 아이콘
# 		var cip := "res://assets/icons/ct_%s.png" % pr[1]
# 		if ResourceLoader.exists(cip):
# 			pr[0].icon = UiTheme.icon(cip)   # Modified: 그래픽 개편
# 	for id in Unlocks.TEAMS:
# 		var row := HBoxContainer.new()
# 		_card(v).add_child(row)   # Modified: 카드
# 		if ResourceLoader.exists("res://assets/icons/ct_expe.png"):   # Added: 원정 아이콘
# 			var eic := TextureRect.new()
# 			eic.texture = UiTheme.icon("res://assets/icons/ct_expe.png")   # Modified: 그래픽 개편
# 			eic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
# 			row.add_child(eic)
# 		var l := Label.new()
# 		l.custom_minimum_size = Vector2(420, 0)
# 		row.add_child(l)
# 		team_labels[id] = l
# 		team_hour_btns[id] = []   # Added: 루프 32회차
# 		for h in Unlocks.HOUR_OPTIONS:
# 			# Removed: _btn(row, "%d시간 파견" % h, func(): Unlocks.dispatch(game, id, h); _refresh())
# 			team_hour_btns[id].append(_btn(row, "%d시간 파견" % h, func(): Unlocks.dispatch(game, id, h); _refresh()))
# 		var ti: int = Unlocks.TEAMS.keys().find(id)   # Added: 광고 보고 즉시 완료 (파견 중일 때만 보임)
# 		team_ad_btns[id] = _btn(row, "광고 즉시 완료 ▶", func():
# 			var g0: float = game.gems
# 			if Ads.watch(game, "exp", ti):
# 				battle_view.flash("원정 귀환!  다이아 +%s" % NumFmt.korean(game.gems - g0))
# 			_refresh())
# 	for id in Exchange.ITEMS:   # Added: 교환 상점 (주 한도)
# 		var it: Array = Exchange.ITEMS[id]
# 		var erow := HBoxContainer.new()
# 		_card(v).add_child(erow)   # Modified: 카드
# 		var el := Label.new()
# 		el.custom_minimum_size = Vector2(520, 0)
# 		erow.add_child(el)
# 		shop_labels[id] = el
# 		_btn(erow, "교환 1회", func(): Exchange.buy(game, id, 1); _refresh())
# 		_btn(erow, "최대", func(): Exchange.buy(game, id, 100000); _refresh())
# 	cont_msg = Label.new()
# 	cont_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# 	v.add_child(cont_msg)


func _season_shop(v: Node) -> void:   # Added: C-490 — 이벤트 화면 아래 절반이 비던 것 → 시즌 교환소
	var cv := _card(v)
	sx_pic = Control.new()
	sx_pic.custom_minimum_size.y = 150
	sx_pic.clip_contents = true
	sx_pic.draw.connect(func(): _sx_draw(sx_pic, sx_pic.size))
	cv.add_child(sx_pic)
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
		left.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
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


func _sx_buy(id: String) -> void:   # Added: C-490
	if id != "cos":
		_claim(Passes.theme(game.season_idx) + " 교환소", func(): Passes.shop_buy(game, id))
		return
	var cid := Packages.costume_of(game)
	if Passes.shop_buy(game, id):
		_gain_popup("%s  %s" % [_comp_short(cid), Companions.info(cid)["costume"]], [[["res://assets/art/face_comp_%s_cos.png" % cid], "코스튬", int(Companions.info(cid)["rarity"])]])   # Modified: C-576
		_refresh()


func _sx_draw(ci: Control, sz: Vector2) -> void:   # Added: C-490 — 시즌 배경, 코스튬을 입은 동료, 가진 주화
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
	var w := get_theme_default_font().get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 46.0
	ci.draw_style_box(UiTheme.box(Color(0.05, 0.06, 0.14, 0.85), UiTheme.GOLD, 10, 2), Rect2(sz.x - w - 10.0, 10, w, 34))
	ci.draw_texture_rect(UiTheme.icon("res://assets/art/coin_raid.png", 26), Rect2(sz.x - w - 4.0, 14, 26, 26), false)
	_pic_text(ci, Vector2(sz.x - w + 26.0, 34), n, 20, UiTheme.TEXT)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _refresh_sx(gm: PlayerGame) -> void:   # Added: C-490
	sx_pic.queue_redraw()
	for id in sx_cells:
		var c: Array = sx_cells[id]
		var left := Passes.shop_left(gm, id)
		c[3].disabled = not Passes.shop_can(gm, id)
		if id == "cos":
			c[0].visible = left > 0 and Packages.costume_of(gm) != ""
			_hl(c[3], not c[3].disabled)
			continue
		c[2].text = "%d/%d" % [left, Passes.SHOP[id][1]]
		c[0].modulate = Color(0.75, 0.75, 0.82) if left <= 0 else Color.WHITE
		_chips(c[1], [Passes.shop_item(gm, id)], 40)


# ── C-27: 모험 화면 공통 — 배경 그림이 깔린 배너 카드 + 보상 그림 칩 ──
var quest_at := -1   # Added: C-124 — 전투 화면 쪽 퀘스트 줄의 원래 자리
var banner_pics: Array = []   # Added: C-122 — [크게] 로 볼 때 그림 카드를 키워 빈 아래쪽을 채움


var _warm_n := -30   # Added: C-562 — 켜고 3초 뒤부터
var _warm_keep: Array = []


func _warm() -> void:   # Added: C-562 — 던전(81ms)·동료(85ms) 창을 처음 열 때 멈칫하던 것 → 전투를 보는 동안 0.1초에 하나씩: 월드 배경은 뒤에서 읽고, 동료 얼굴은 미리 줄여 둠
	if _warm_n > 0 and _warm_n <= Formulas.WORLDS and ResourceLoader.load_threaded_get_status("res://assets/art/bg_%d.jpg" % _warm_n) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return   # 느린 휴대폰: 다 읽을 때까지 기다리지 않고 다음 차례에
	_warm_n += 1
	if _warm_n <= 0 or _warm_n > Formulas.WORLDS + 1 + Companions.all.size():
		return
	if _warm_n > 1 and _warm_n <= Formulas.WORLDS + 1:   # 앞에서 부탁한 배경을 받아 둠 (아무도 안 쥐면 다시 버려짐)
		_warm_keep.append(ResourceLoader.load_threaded_get("res://assets/art/bg_%d.jpg" % (_warm_n - 1)))
	if _warm_n <= Formulas.WORLDS:
		ResourceLoader.load_threaded_request("res://assets/art/bg_%d.jpg" % _warm_n)
	elif _warm_n > Formulas.WORLDS + 1:
		_comp_face(game, Companions.all[_warm_n - Formulas.WORLDS - 2]["id"])


func _late_bg(r: TextureRect, world: int) -> void:   # Added: C-523 — 켜자마자 월드 배경 열 장(38MB)을 다 읽던 것 → 그 화면을 처음 볼 때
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
	var im := TextureRect.new()
	# Removed: im.texture = UiTheme.backdrop(bg)
	_late_bg(im, bg)   # Modified: C-523
	im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pc.add_child(im)
	var gr := Gradient.new()   # 오른쪽(글·버튼)으로 갈수록 어둡게
	# Removed: gr.colors = PackedColorArray([Color(0.05, 0.06, 0.14, 0.2), Color(0.05, 0.06, 0.14, 0.8)])
	# Removed: gr.colors = PackedColorArray([Color(0.05, 0.06, 0.14, 0.05), Color(0.05, 0.06, 0.14, 0.52)])   # Modified: C-170 — 배경이 거의 안 보여 모두 끝난 카드 같던 것
	gr.colors = PackedColorArray([Color(0.05, 0.06, 0.14, 0.05), Color(0.05, 0.06, 0.14, 0.72), Color(0.05, 0.06, 0.14, 0.62), Color(0.05, 0.06, 0.14, 0.4)])   # Modified: C-274 — 모래색 배경 위의 노란 이름이 흐리던 것 → 글 뒤만 더 어둡게, 오른쪽 풍경은 밝게
	# Removed: gr.offsets = PackedFloat32Array([0.0, 0.24])
	gr.offsets = PackedFloat32Array([0.0, 0.2, 0.45, 0.75])   # Modified: C-274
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
	pt.set_meta("big", 138 if parent == dg_box else 92)   # Added: C-122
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
	# Removed: return NumFmt.korean(float(v)) if v >= 10.0 or is_equal_approx(v, roundf(v)) else "%.1f" % v
	return NumFmt.korean(roundf(float(v)) if v >= 1.0 and v < 10000.0 else float(v)) if v >= 1.0 or v == 0 else "%.1f" % v   # Modified: C-69 — 없으면 "0.0" 이 아니라 "0" / C-57 — "27.5개" → 정수 (1 미만만 소수)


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
		var pack := HBoxContainer.new()   # Added: C-341 — 여럿이 숫자 하나를 나눠 쓰면 겹쳐서 한 묶음으로 보이게
		pack.add_theme_constant_override("separation", -px / 4)
		hb.add_child(pack)
		for n in it[0]:
			var ic := TextureRect.new()
			ic.texture = UiTheme.icon("res://assets/icons/%s.png" % n, px if it[0].size() == 1 else px * 4 / 5)
			ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			# Removed: hb.add_child(ic)
			pack.add_child(ic)
		var l := Label.new()
		l.text = _amt(it[1])
		hb.add_child(l)


func _tall(b: Dictionary, draw: Callable) -> Dictionary:   # Added: C-142 — 가로 배너를 세로 카드로: 제목·횟수, 큰 그림, 글, 보상, 버튼
	var body: VBoxContainer = b["body"]
	var row: Node = b["pic"].get_parent()
	banner_pics.erase(b["pic"])
	b["root"].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b["root"].custom_minimum_size.x = 300
	var gt: GradientTexture2D = (b["root"].get_child(1) as TextureRect).texture
	gt.fill_to = Vector2(0, 1)
	gt.gradient.colors = PackedColorArray([Color(0.05, 0.06, 0.14, 0.1), Color(0.05, 0.06, 0.14, 0.85)])
	# Removed: gt.gradient.offsets = PackedFloat32Array([0.4, 0.75])
	gt.gradient.offsets = PackedFloat32Array([0.36, 0.58])   # Modified: C-255 — 이름이 배경의 붉은 문 빛과 섞이던 것
	var pic := Control.new()
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.custom_minimum_size.y = 80   # Modified: C-492 (110) — 아래 원정대의 파견 단추가 반쯤 잘리던 것
	pic.set_meta("small", 80)   # Modified: C-492 (110)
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
	b["pic"] = pic
	row.queue_free()
	return b


func _disc(ci: CanvasItem, at: Vector2, r: Vector2, col: Color, rim: Color) -> void:   # Added: C-285 — 발판·바닥 그림자: 눌러 그린 원은 가장자리가 도트처럼 각져서 타원을 바로 그림
	var pts := PackedVector2Array()
	for i in range(49):
		pts.append(at + Vector2.from_angle(TAU * i / 48.0) * r)
	ci.draw_colored_polygon(pts.slice(0, 48), col)
	ci.draw_polyline(pts, rim, 2.0, true)


func _raid_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-142
	var t := UiTheme.sprite("raid_boss_%d" % int(ci.get_meta("boss", 0)))
	ci.set_meta("tex", t)
	var h := minf(sz.y + 6.0, sz.x * t.get_height() / t.get_width())
	var w := h * t.get_width() / t.get_height()
	# Removed: ci.draw_set_transform(Vector2(sz.x / 2.0, sz.y - 4.0), 0.0, Vector2(1.0, 0.2))
	# Removed: ci.draw_circle(Vector2.ZERO, w * 0.45, Color(0, 0, 0, 0.45))
	# Removed: ci.draw_set_transform(Vector2.ZERO)
	_disc(ci, Vector2(sz.x / 2.0, sz.y - 4.0), Vector2(w * 0.45, w * 0.09), Color(0, 0, 0, 0.45), Color(0, 0, 0, 0.22))   # Modified: C-285
	ci.draw_texture_rect(t, Rect2((sz.x - w) / 2.0, sz.y - h, -w, h), false)


func _team_cast(id: String) -> Array:   # Added: C-154 — 원정 팀에 나올 그림: 전투에 안 나간 동료를 높은 등급부터 셋씩, 펫 팀은 데리고 다니지 않는 펫 둘
	if id == "pet":
		var ps: Array = Codex.list(3).map(func(q): return q["id"]).filter(func(q): return Codex.copies(game, q) > 0 and q != Codex.pet(game))
		ps.reverse()   # 등급이 높은 순
		return ps.slice(0, 2).map(func(q): return UiTheme.icon(Codex.icon(q), 60))
	var ids: Array = Companions.all.map(func(q): return q["id"]).filter(func(q): return Companions.owned(game, q) and not Companions.party(game).has(q))
	ids.sort_custom(func(a, b): return [Companions.info(a)["rarity"], a] > [Companions.info(b)["rarity"], b])
	var k: int = ["t1", "t2", "t3"].find(id)
	return ids.slice(k * 3, k * 3 + 3).map(func(q): return UiTheme.icon(Companions.illust(game, q), 66))


func _team_scene(ci: Control, sz: Vector2, id: String) -> void:   # Added: C-154 — 파견 중이면 배경이 흐르고 걸음, 쉬는 중이면 제자리, 잠긴 팀은 그림자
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


func _tower_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-142 — 층층이 쌓인 탑: 아래는 용사가 선 층, 위는 다음 상대
	var f := game.tower_floor
	var one := sz.y < 150.0   # Added: C-590 — 접힌 화면에서는 두 층이 납작해져 못 알아보던 것 → 다음 층 하나에서 용사와 상대가 마주 섬
	var fh := sz.y * (1.0 if one else 0.5)   # Modified: C-590
	var x0 := sz.x * 0.12
	var w := sz.x * 0.76
	# Removed: for i in range(3):
	for i: int in ([1] if one else [0, 1, 2]):   # Modified: C-590
		# Removed: var base := sz.y - 2.0 - fh * i
		var base := sz.y - 2.0 - (0.0 if one else fh * i)   # Modified: C-590
		var r := Rect2(x0, base - fh, w, fh)
		# Removed: ci.draw_rect(r, Color(0.2, 0.16, 0.34, 0.92) if i != 1 else Color(0.36, 0.14, 0.24, 0.92))
		# Removed: for px: float in [x0 - 8.0, x0 + w - 4.0]:
		# Removed: ci.draw_rect(Rect2(px, base - fh, 12, fh), Color(0.36, 0.32, 0.48))
		# Removed: ci.draw_rect(Rect2(x0 - 14.0, base - 6.0, w + 28.0, 7), Color(0.56, 0.5, 0.7))
		var bg := UiTheme.backdrop(((f + i - 1) / 10) % 10 + 1 if f + i > 0 else 1)   # Modified: C-255 — 단색 막대로 그린 탑 → 층마다 그 월드의 풍경, 벽돌 기둥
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
			var mh := (fh - 8.0) * (0.72 if one else 0.95)   # Modified: C-590
			var mw := mh * m.get_width() / m.get_height()
			if not one and mw > w * 0.72:   # Added: C-595 — 긴 화면에서 폭이 넓은 상대가 탑 기둥 밖으로 나가던 것
				mh *= w * 0.72 / mw
				mw = w * 0.72
			if one:   # Added: C-590
				battle_view.draw_hero(ci, Vector2(x0 + w * 0.42, base - 5.0), mh / 105.0, {})
			ci.draw_texture_rect(m, Rect2(x0 + w * (0.76 if one else 0.62) - mw / 2.0, base - 5.0 - mh, -mw, mh), false, Color.WHITE if f < Unlocks.tower_max_floor(game) else Color(0.12, 0.08, 0.18))   # 아직 못 가는 층은 그림자만
		elif i == 0:
			battle_view.draw_hero(ci, Vector2(x0 + w * 0.6, base - 5.0), fh * 0.95 / 105.0, {})
		if i < 2:
			_pic_text(ci, Vector2(x0 + 14.0, base - fh * (0.78 if one else 0.5) + 6.0), "%d층" % (f + i), 18, UiTheme.GOLD if i == 0 else Color.WHITE)


func _lock(b: Dictionary, stage: int) -> void:   # 잠긴 배너: 그림은 어둡게, 여는 곳만 적음
	b["pic"].modulate = Color(0.15, 0.15, 0.2)
	b["sub"].text = "%s 개방" % Formulas.label(stage)
	b["chips"].visible = false
	b["side"].visible = false


func _event_press(i: int) -> void:   # Added: C-188 — 돌발 이벤트: 고블린은 알림만, 보스는 전투 장면, 상인은 보상 창
	match game.event.get("id", ""):
		"goblin":
			if game.event_act(i) and game.event.is_empty():
				battle_view.toast("보물 고블린   다이아 +100")
				_sfx("reward")   # Modified: C-614 ("enhance")
		"intruder":
			var wd := Formulas.world_of(game.g)
			_claim("보스 난입", func(): game.event_act(i), func(): battle_view.contest(wd, ["boss_%d" % wd], "보스 난입", 0, 1, "", "승리!"))
		_:
			_claim("떠돌이 상인", func(): game.event_act(i))
	_refresh()


func _purse() -> Array:   # 받은 것을 셈하려고 앞뒤로 찍는 가진 것
	# Removed: var a := [[["cur_stone"], game.stones], [["cur_gem"], game.gems], [["cur_gold"], game.gold], [["rune"], game.runes], [["coin_raid"], game.raid_coins], [["coin_exp"], game.exp_coins], [["coin_guild"], float(Guild.coin(game))], [["stat_0"], float(game.dg_stat)]]
	# Removed: var a := [[["cur_stone"], game.stones], [["cur_gem"], game.gems], [["cur_gold"], game.gold], [["rune"], game.runes], [["coin_raid"], game.raid_coins], [["coin_exp"], game.exp_coins], [["coin_guild"], float(Guild.coin(game))], [["stat_0"], float(game.dg_stat) + 2.0 * mini(game.hero_count, 5)]]   # Modified: C-332 — 시즌 보너스 전투력도 보상 창에
	var a := [[["cur_stone"], game.stones], [["cur_gem"], game.gems], [["cur_gold"], game.gold], [["rune"], game.runes], [["stat_0"], float(game.dg_stat) + (Passes.HERO_MULT - 1.0) * 100.0 * game.hero_count]]   # Modified: P-25 — 길드 뺌, 시즌 보너스 +50%   # Modified: C-336 — 길드 레벨 전투력도
	a.push_front([["tab_패스"], float(game.grade_tickets())])   # Added: C-187 — 등급 선택권은 받아도 보상 창에 안 나오던 것
	for i in range(Formulas.SYSTEM_COUNT):
		a.append([["mat_%d" % i], float(game.mats[i])])
	for i in range(Formulas.SYSTEM_COUNT):
		a.append([["sys_%d" % i], float(game.frag[i])])
	return a


func _gains(b: Array, paid := 0.0) -> Array:   # Added: C-641 — b 를 찍은 뒤로 늘어난 것 (_claim 에서 떼어 냄)
	var a := _purse()
	var got: Array = []
	for i in range(a.size()):
		var d: float = a[i][1] - b[i][1] + (paid if a[i][0][0] == "cur_gem" else 0.0)
		if d > 0.001:
			# Removed: got.append([a[i][0], "+%d%%" % int(d) if a[i][0][0] == "stat_0" else d])
			got.append([a[i][0], "+%d%%" % int(d) if a[i][0][0] == "stat_0" else "등급 선택권" + (" %d" % int(d) if d > 1.0 else "") if a[i][0][0] == "tab_패스" else d])   # Modified: C-187
	return got


# 버튼을 누르면 fn 을 하고, 늘어난 것을 보상 창으로 (장르 공통 — 예전에는 아무 표시가 없거나 화면 맨 아래에 글로만 나왔음)
# Removed: func _claim(title: String, fn: Callable) -> void:
# Removed: func _claim(title: String, fn: Callable, show := Callable()) -> void:   # Modified: C-35 — show: 보상 창 전에 보여 줄 전투 장면
func _claim(title: String, fn: Callable, show := Callable(), paid := 0.0, res := {}) -> void:   # Modified: C-177 — res: fn 이 채운 결과 (win 이 false 면 패배 창)   # Modified: C-93 — paid: 입장료로 낸 다이아 (보상 창에서 빼고 보이던 것) / C-35 — show: 보상 창 전에 보여 줄 전투 장면
	if battle_view.in_contest():
		return
	var b := _purse()
	var att0 := game.attend_count   # Added: C-430
	fn.call()
	var more := _gains(b, paid)   # Modified: C-641 — 아래 반복문을 함수로 (등장 장면 전에 셈)
	var got: Array = []
	if Packages.pay_hero != "":   # Added: C-529 — 누적 결제 마지막 칸의 신규 동료
		var phid: String = Packages.pay_hero
		Packages.pay_hero = ""
		await _comp_cut(phid)
		got.append([[Companions.face(game, phid)], Companions.info(phid)["name"], int(Companions.info(phid)["rarity"])])   # Modified: C-576
	if att0 < 7 and game.attend_count >= 7:   # Added: C-430 — 첫 7일 출석의 SSR 동료 (출석 창·칸·모두 받기 어디서 받든)
		await _comp_cut(Daily.ATTEND_HERO)
		got.append([[Companions.face(game, Daily.ATTEND_HERO)], Companions.info(Daily.ATTEND_HERO)["name"], int(Companions.info(Daily.ATTEND_HERO)["rarity"])])   # Modified: C-576
	got.append_array(more)
	# Removed: _refresh()
	if not got.is_empty() and show.is_valid():   # Added: C-35
		show.call()
	_refresh()   # Modified: C-296 — 전투 장면을 켠 다음에 (보상이 먼저 보이지 않게)
	if not got.is_empty() and show.is_valid():
		if battle_view.in_contest():
			await battle_view.contest_done
	if not got.is_empty():
		# Removed: _gain_popup(title, got)
		var win: bool = res.get("win", true)
		# Removed: _gain_popup(title if win else "패배", got, win)   # Modified: C-177 — 져도 이긴 것처럼 축하하던 것
		_gain_popup(res.get("title", title) if win else "패배", got, win)   # Modified: C-318 — 도달한 층·단계를 제목에 / C-177 — 져도 이긴 것처럼 축하하던 것


# Removed: P-25 — 길드 없앰 (길드원이 모두 가짜이고 할 일이 단추 누르기뿐이라)
# func _guild_claim(title: String, fn: Callable, show := Callable()) -> void:   # Added: C-336 — 길드 레벨이 오르면 보상 창 제목에
# 	var r := {}
# 	var was := Guild.lv(game)
# 	_claim(title, func():
# 		fn.call()
# 		if Guild.lv(game) > was:
# 			r["title"] = "길드 Lv %d" % Guild.lv(game), show, 0.0, r)


func _gain_cards(box: Node, items: Array, h := 52) -> void:   # Modified: C-129 — h 그림 높이
#   # Added: C-32 — _gain_popup 에서 떼어 냄
	var g := GridContainer.new()
	# Removed: g.columns = 3 if items.size() in [5, 6, 9] else mini(items.size(), 4)   # Modified: C-150 — 아랫줄이 왼쪽에 쏠리지 않게
	g.columns = 5 if items.size() > 12 else 3 if items.size() in [5, 6, 9] else mini(items.size(), 4)   # Modified: C-178 — 모두 소탕 13칸의 마지막 칸이 홀로 남던 것 / C-150 — 아랫줄이 왼쪽에 쏠리지 않게
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	g.sort_children.connect(func():   # Added: C-307 — 덜 찬 마지막 줄이 왼쪽에 쏠리던 것 → 가운데
		var r := g.get_child_count() % g.columns
		for k in range(g.get_child_count() - r, g.get_child_count()):
			var last: Control = g.get_child(k)
			last.position.x += (g.columns - r) * (last.size.x + 8.0) / 2.0)
	box.add_child(g)
	for it in items:
		var cv := _card(g)
		cv.custom_minimum_size = Vector2(minf(h * 2, 680.0 / g.columns - 32.0), 0)   # Modified: C-620 (h * 2) — 방치 보상이 네 종류면 창이 화면보다 넓어 X 와 마지막 칸이 잘리던 것
		if it.size() > 2:   # Added: C-576 — [그림, 양, 등급]
			_rar_mark(cv.get_parent(), it[2])
		if it[0][0] == "perk":   # Added: C-178 — 영구 상품
			var pk := Control.new()
			pk.custom_minimum_size = Vector2(220, 190)
			pk.draw.connect(func(): _perk_draw(pk, it[0][1], Vector2(110, 186), 1.2))
			cv.add_child(pk)
			continue
		var ic := TextureRect.new()
		# Removed: ic.texture = UiTheme.icon("res://assets/icons/%s.png" % it[0][0], h)
		var art: String = _gem_art(float(it[1])) if it[0][0] == "cur_gem" and not it[1] is String else it[0][0]   # Added: C-311 — 8만 다이아도 한 알로 보이던 것 → 양에 맞는 그림
		ic.texture = UiTheme.icon(_art_path(art), h)   # Modified: C-311
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		cv.add_child(ic)
		var l := Label.new()
		l.text = _amt(it[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 18 if h < 60 else 22)
		cv.add_child(l)


func _gain_popup(title: String, items: Array, win := true) -> void:   # Modified: C-129 — 작은 상자와 [확인] → 화면을 가로지르는 띠, 하나씩 튀어나오는 보상, 아무 데나 누르면 닫힘
	if not is_inside_tree():   # Added: C-579 — 연출이 뜬 채 게임을 끄면 닫히면서 다음 창을 열려다 오류가 나던 것
		return
	_sfx("reward" if win else "fail")   # Added: C-451
	var vlv := game.vip_level()   # Added: C-190 — 결제로 VIP 단계가 오르면 같은 띠에
	if _vip_seen >= 0 and vlv > _vip_seen:
		items = items + [[["tab_업적"], "VIP %d" % vlv]]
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
	var host := area   # Added: C-424 — 넓은 창: 창은 양옆까지 덮고(어디를 눌러도 닫힘) 내용은 게임 자리에
	area = Control.new()
	area.position.x = global_position.x
	host.add_child(area)
	if _top_win() != self:   # Added: C-130 — 우편함·룰렛 위에 뜰 때 뒤 창이 비치던 것
		var bk := ColorRect.new()
		bk.color = Color(0, 0, 0, 0.75)
		bk.position = Vector2(-20 - global_position.x, -20)   # Modified: C-424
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
	var edge := UiTheme.GOLD if win else Color("8d97b8")   # Added: C-177 — 패배는 빛살 없이 회색
	var gl := gt.duplicate()   # 띠 위아래 금색 선
	gl.gradient = Gradient.new()
	gl.gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	# Removed: gl.gradient.colors = PackedColorArray([Color(UiTheme.GOLD, 0.0), UiTheme.GOLD, Color(UiTheme.GOLD, 0.0)])
	gl.gradient.colors = PackedColorArray([Color(edge, 0.0), edge, Color(edge, 0.0)])   # Modified: C-177
	var lines: Array = []
	for i in range(2):
		var ln := TextureRect.new()
		ln.texture = gl
		ln.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		area.add_child(ln)
		lines.append(ln)
	var crest := Control.new()   # Added: C-150 — 제목 뒤의 빛살과 리본
	area.add_child(crest)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 26)   # Modified: C-150 — 14
	area.add_child(v)
	var hd := Label.new()
	hd.text = title
	hd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hd.add_theme_font_size_override("font_size", 34)
	# Removed: hd.add_theme_color_override("font_color", UiTheme.GOLD)
	hd.add_theme_color_override("font_color", UiTheme.GOLD if win else Color.WHITE)   # Modified: C-177
	hd.add_theme_constant_override("outline_size", 10)
	v.add_child(hd)
	var tw0 := maxf(300.0, get_theme_default_font().get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 90.0)
	crest.draw.connect(func():
		var q := minf((Time.get_ticks_msec() - int(crest.get_meta("t0"))) / 180.0, 1.0)
		var at := v.position + hd.position + hd.size / 2.0
		# Removed: UiTheme.rays(crest, at, 340.0 * q, Color(1.0, 0.85, 0.4, 0.55), Time.get_ticks_msec() / 1000.0)
		if win:   # Modified: C-177
			UiTheme.rays(crest, at, 340.0 * q, Color(1.0, 0.85, 0.4, 0.55), Time.get_ticks_msec() / 1000.0)
		# Removed: UiTheme.ribbon(crest, at, tw0 * lerpf(0.4, 1.0, q), 62.0, Color("b8322c"), q))
		UiTheme.ribbon(crest, at, tw0 * lerpf(0.4, 1.0, q), 62.0, Color("b8322c") if win else Color("4a5270"), q))   # Modified: C-177
	crest.set_meta("t0", Time.get_ticks_msec())
	crest.create_tween().set_loops().tween_callback(crest.queue_redraw).set_delay(0.03)
	# Removed: _gain_cards(v, items, 76 if items.size() < 4 else 60)
	# Removed: _gain_cards(v, items, 76 if items.size() < 4 else 52 if items.size() > 12 else 60)   # Modified: C-178
	_gain_cards(v, items, 116 if items.size() == 1 else 76 if items.size() < 4 else 52 if items.size() > 12 else 60)   # Modified: C-311 — 보상이 하나면 크게 / C-178
	var hint := Label.new()
	hint.text = "화면을 눌러 닫기"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	v.add_child(hint)
	for n in area.find_children("*", "Control", true, false):
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mb: Button = null   # Added: C-450 — 받은 재료로 바로 강화 (화면 다섯 곳을 돌며 누르던 것)
	if items.any(func(q): return str(q[0][0]).begins_with("mat_") or str(q[0][0]).begins_with("sys_")) and range(Formulas.SYSTEM_COUNT).any(func(s): return Enhance.mat_ready(game, s)):
		mb = _btn(v, "재료로 강화", func(): pass)
		v.move_child(mb, hint.get_index())
		mb.custom_minimum_size = Vector2(270, 64)
		mb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		mb.add_theme_font_size_override("font_size", 23)
		_hl(mb, true)
		_cp_btn(mb, func(): Enhance.mats_all(game); _hl(mb, false))
	var born := Time.get_ticks_msec()
	dlg.window_input.connect(func(ev):
		if mb != null and not mb.disabled and ev is InputEventMouse and mb.get_global_rect().has_point(ev.position):   # Added: C-450
			return
		if ev is InputEventMouseButton and ev.pressed and Time.get_ticks_msec() - born > 250:   # 연타로 보기도 전에 닫히지 않게
			dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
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
		if not cd.has_meta("rar"):   # Added: C-576 — 등급 상자는 그대로
			cd.add_theme_stylebox_override("panel", UiTheme.box(Color("2c3c80"), Color("d9b45a"), 12, 2))   # Added: C-150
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


# Removed: func _gain_popup(title: String, items: Array) -> void:
# Removed: 	var dlg := AcceptDialog.new()
# Removed: 	dlg.title = title
# Removed: 	dlg.ok_button_text = "확인"
# Removed: 	_gain_cards(dlg, items)   # Modified: C-32 — 접속 보상·빠른 사냥 창과 같이 씀
	# Removed: add_child(dlg)
# Removed: 	_top_win().add_child(dlg)   # Modified: C-85 — 던전이 끝날 때 다른 창이 떠 있으면 겹침 오류가 나던 것
# Removed: 	dlg.confirmed.connect(dlg.queue_free)
# Removed: 	dlg.canceled.connect(dlg.queue_free)
# Removed: 	dlg.popup_centered()


# ── 도전 탭 (레이드·탑·원정·채굴·교환소) — C-27 ──
var ct := {}   # 배너와 버튼
# Removed: const EX_ICON := {"raid_tickets": "cur_gem", "raid_gold": "cur_gold", "exp_tickets": "cur_gem", "exp_petrelic": "cur_gem"}   # P-25
# Removed: const EX_GEMS := {"raid_tickets": 300.0, "exp_tickets": 200.0, "exp_petrelic": 500.0}   # Exchange.buy 와 같은 양   # P-25


func _build_contents() -> void:   # Modified: C-27
	var v := VBoxContainer.new()
	v.name = "도전"
	tabs.add_child(v)
	# Removed: ct["raid"] = _banner(v, 9, UiTheme.sprite("raid_boss_0"), "")
	# Removed: ct["raid"]["pic"].flip_h = true
	var duo := HBoxContainer.new()   # Added: C-142 — 레이드와 탑은 세로 그림 카드 둘로 나란히
	duo.add_theme_constant_override("separation", 8)
	v.add_child(duo)
	ct["raid"] = _tall(_banner(duo, 9, null, ""), _raid_draw)
	btn_raid = _btn(ct["raid"]["side"], "", func():
		# Removed: var lv0: Array = game.raid_best.duplicate()
		# (C-35: 신기록 여부는 run_raid 결과의 first 로 봄)
		# Removed: _claim("레이드 %s" % ["신기록!", "완료"][int(lv0 == game.raid_best)], func(): Unlocks.run_raid(game)))
		var r := {}   # Modified: C-35 — 제목을 싸우기 전에 정해 "신기록!" 이 한 번도 안 나오던 것
		# Removed: var fee := maxf(Unlocks.raid_cost(game), 0.0)   # Added: C-93
		var rn := Unlocks.raid_batch(game)   # Added: C-386 — 같은 싸움을 하루 네 번 따로 누르던 것 → 무료 2회, 유료 2회씩 이어서
		var fee := maxf(Unlocks.raid_cost(game), 0.0) * rn   # Modified: C-386
		# Removed: _claim("레이드 보상", func(): r.merge(Unlocks.run_raid(game)), func():
		# Removed: _claim("레이드 보상", func(): r.merge(Unlocks.run_raid(game)); r["title"] = "레이드 %d단계" % r.get("level", 0), func():   # Modified: C-318
		_claim("레이드 보상", func():   # Modified: C-386
			for i in range(rn):
				r.merge(Unlocks.run_raid(game))
			r["title"] = "레이드 %d단계" % r.get("level", 0), func():   # Modified: C-318 — 보상 창 제목에 단계
			# Removed: battle_view.contest(9, ["raid_boss_%d" % r["boss"]], Unlocks.RAID_NAMES[r["boss"]], 0, r["level"], "단계", "신기록!" if r["first"] > 0 else "%d단계" % r["level"]), fee if game.gems >= fee else 0.0))   # Modified: C-93
			battle_view.contest(9, ["raid_boss_%d" % r["boss"]], Unlocks.RAID_NAMES[r["boss"]], 0, r["level"], "단계", "신기록!" if r["first"] > 0 else "%d단계" % r["level"]), fee if game.gems >= fee else 0.0, r))   # Modified: C-318 / C-93
	# Removed: ct["tower"] = _banner(v, 10, UiTheme.icon("res://assets/icons/ct_tower.png", 128), "무한의 탑")
	ct["tower"] = _tall(_banner(duo, 10, null, "무한의 탑"), _tower_draw)   # Modified: C-142
	btn_tower = _btn(ct["tower"]["side"], "", func():
		if game.tower_runs >= Unlocks.TOWER_RUNS and not Ads.watch(game, "tower"):
			return
		# Removed: _claim("무한의 탑", func(): Unlocks.run_tower(game)))
		var f0 := game.tower_floor
		var tr := {}   # Added: C-318
		# Removed: _claim("무한의 탑", func(): Unlocks.run_tower(game), func():   # Modified: C-35 — 층을 오르는 전투 장면
		_claim("무한의 탑", func(): Unlocks.run_tower(game); tr["title"] = "무한의 탑 %d층" % game.tower_floor, func():   # Modified: C-318 — 보상 창 제목에 층 / C-35 — 층을 오르는 전투 장면
			var tw := (f0 / 10) % 10 + 1
			var ms := BattleView.world_mons(tw).map(func(m): return "mon_%s_%d" % [m, tw])
			# Removed: battle_view.contest(10, ms + ["boss_%d" % tw], "무한의 탑", f0, game.tower_floor, "층", "%d층 돌파!" % game.tower_floor)))
			battle_view.contest(10, ms + ["boss_%d" % tw], "무한의 탑", f0, game.tower_floor, "층", "%d층 돌파!" % game.tower_floor), 0.0, tr))   # Modified: C-318
	# Removed: var e := _banner(v, 3, UiTheme.icon("res://assets/icons/ct_expe.png", 128), "원정대")
	var e := _banner(v, 3, UiTheme.icon("res://assets/icons/tab_콘텐츠.png", 128), "원정대")   # Modified: C-231 — 곡괭이는 채굴장으로
	ct["exp"] = e
	# Removed: e["ad"] = _btn(e["side"], "광고 ▶\n즉시 완료", func(): _claim("원정 완료", func(): Ads.watch(game, "exp", -1)))
	e["ad"] = _btn(e["side"], "광고 ▶\n즉시 완료", func(): _claim("원정 완료", func():
		Ads.watch(game, "exp", -1)
		game.exp_news = 0.0))   # Modified: C-182 — 보상 창이 뜨니 알림은 뺌
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 6)
	e["body"].add_child(slots)
	e["slots"] = slots
	for id in Unlocks.TEAMS:
		var cv := _card(slots)
		cv.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tp := Control.new()   # Added: C-154 — 글자뿐이던 팀 칸에 그 팀 동료·펫이 걸어가는 장면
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
		var pb := ProgressBar.new()
		pb.show_percentage = false
		pb.custom_minimum_size.y = 10
		pb.max_value = 1.0
		cv.add_child(pb)
		e[id] = pb
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 6)
	e["body"].add_child(hrow)
	e["body"].move_child(hrow, slots.get_index())   # Added: C-74 — 파견 버튼이 화면 아래로 밀려 안 보이던 것
	e["hrow"] = hrow
	for h in Unlocks.HOUR_OPTIONS:   # 게임 시계 1시간 = 실제 1분
		var hb := _btn(hrow, "%d분 파견" % h, func():
			for id in Unlocks.idle_teams(game):
				Unlocks.dispatch(game, id, h)
			_refresh())
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Removed: ct["mine"] = _banner(v, 4, UiTheme.icon("res://assets/icons/mat_4.png", 128), "채굴장")
	# Removed: ct["mine"] = _banner(v, 4, UiTheme.icon("res://assets/icons/ct_expe.png", 128), "채굴장")   # Modified: C-231   # P-26 — 채굴장 없앰 (할 일이 없고 접속 선물과 같은 일)
	# var mb := ProgressBar.new()
	# mb.show_percentage = false
	# mb.custom_minimum_size.y = 12
	# mb.max_value = 8.0
	# ct["mine"]["side"].add_child(mb)
	# ct["mine"]["bar"] = mb
	# Removed: var sh := HBoxContainer.new()   # P-25 — 교환소 없앰
	# sh.add_theme_constant_override("separation", 16)
	# v.add_child(sh)
	# ct["shop_head"] = sh
	# var sl := Label.new()
	# sl.text = "교환소"
	# sl.add_theme_font_size_override("font_size", 20)
	# sl.add_theme_color_override("font_color", UiTheme.GOLD)
	# sh.add_child(sl)
	# ct["coins"] = HBoxContainer.new()
	# ct["coins"].add_theme_constant_override("separation", 14)
	# sh.add_child(ct["coins"])
	# var grid := GridContainer.new()
	# grid.columns = 2
	# v.add_child(grid)
	# ct["shop"] = grid
	# for id in Exchange.ITEMS:
		# var it: Array = Exchange.ITEMS[id]
		# var cv := _card(grid)
		# cv.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# var top := HBoxContainer.new()
		# cv.add_child(top)
		# var cb := HBoxContainer.new()
		# cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# top.add_child(cb)
		# var el := Label.new()
		# el.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		# top.add_child(el)
		# shop_labels[id] = el
		# var br := HBoxContainer.new()
		# cv.add_child(br)
		# var b1 := _btn(br, NumFmt.korean(it[2]), func(): _claim("교환", func(): Exchange.buy(game, id, 1)))
		# b1.icon = UiTheme.icon("res://assets/icons/coin_%s.png" % it[0], 24)
		# b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# var b2 := _btn(br, "최대", func(): _claim("교환", func(): Exchange.buy(game, id, 100000)))
		# ct["ex_" + id] = [cb, b1, b2, cv.get_parent()]


func _refresh_contents() -> void:   # Added: C-27
	var gm := game
	var kinds := {"raid": Unlocks.RAID_UNLOCK[0], "exp": Unlocks.TEAMS["t1"][1], "tower": Unlocks.TOWER_UNLOCK[0]}
	var locked_seen := false
	for k in kinds:   # 여는 순서대로 — 잠긴 것은 바로 다음 것 하나만 보임
		var b: Dictionary = ct[k]
		b["open"] = gm.best >= kinds[k]
		b["root"].visible = b["open"] or not locked_seen
		if b["open"]:
			b["pic"].modulate = Color.WHITE
			b["chips"].visible = true
			b["side"].visible = true
			# Removed: _chips(b["chips"], Unlocks.rewards(gm, k))
			# Removed: _chips(b["chips"], Unlocks.rewards(gm, k, Unlocks.raid_batch(gm) if k == "raid" else 1))   # Modified: C-386
			_chips(b["chips"], Unlocks.rewards(gm, k, (Unlocks.RAID_FREE if Unlocks.raid_cost(gm) < 0.0 else Unlocks.raid_batch(gm)) if k == "raid" else 1))   # Modified: C-405 — 다 쓴 뒤 1회분으로 줄어 보이던 것 (내일 받을 양) / C-386
		else:
			locked_seen = true
			_lock(b, kinds[k])
	var rs := Unlocks.raid_unlocked(gm)
	var boss: int = rs[-1] if not rs.is_empty() else 0
	ct["raid"]["title"].text = Unlocks.RAID_NAMES[boss]
	# Removed: ct["raid"]["pic"].texture = UiTheme.sprite("raid_boss_%d" % boss)
	ct["raid"]["pic"].set_meta("boss", boss)   # Modified: C-142
	var rpc: Control = ct["raid"]["pic"]   # Added: C-164 — 레이드만 열린 동안은 그림을 크게 (아래가 비던 것)
	# Removed: rpc.set_meta("big", 126 if ct["tower"]["open"] or ct["exp"]["open"] else 420)
	rpc.set_meta("big", (400 if ct["exp"]["open"] else 600) + _spare_h() * 0.9)   # Modified: C-498   # Modified: P-26 — 채굴장 자리까지   # Modified: C-265 — 다 열려도 아래가 조금 비던 것
	var tpc: Control = ct["tower"]["pic"]
	tpc.set_meta("big", 400 + _spare_h() * 0.9)   # Modified: C-498   # Modified: P-26
	for dp in [rpc, tpc]:   # Added: C-498 — 반쪽 화면도 긴 휴대폰이면 그림을 키움
		dp.set_meta("small", 80 + _spare_h() * 0.45)
	tpc.custom_minimum_size.y = tpc.get_meta("big" if page_big else "small")
	rpc.custom_minimum_size.y = rpc.get_meta("big" if page_big else "small")
	ct["raid"]["pic"].queue_redraw()
	ct["tower"]["pic"].queue_redraw()
	if ct["raid"]["open"]:
		# Removed: var rlv := Unlocks.raid_level(Unlocks.raid_damage_mult(gm))
		var rlv := Unlocks.raid_lv(gm)   # Modified: C-74
		# Removed: ct["raid"]["sub"].text = "레이드 %d단계" % rlv if rlv > 0 else "레이드   필요 전투력 %s" % NumFmt.cp(Unlocks.raid_req(gm))   # Modified: C-113 — NumFmt.cp
		ct["raid"]["sub"].text = "레이드 %d단계" % maxi(rlv, 1)   # Modified: C-341 — 모자란 전투력은 꺼진 단추에 적음
		var cost := Unlocks.raid_cost(gm)
		ct["raid"]["cnt"].text = "%d / %d" % [Unlocks.RAID_FREE + Unlocks.RAID_PAID - gm.raid_runs, Unlocks.RAID_FREE + Unlocks.RAID_PAID]
		# Removed: btn_raid.text = "입장" if cost == 0.0 else ("%d" % int(cost) if cost > 0.0 else "내일 다시")
		# Removed: btn_raid.text = "입장" if cost == 0.0 else ("입장   %d" % int(cost) if cost > 0.0 else "내일 다시")
		var rn := Unlocks.raid_batch(gm)   # Added: C-386
		var go := "입장" if rn < 2 else "%d회 입장" % rn
		btn_raid.text = go if cost == 0.0 else ("%s   %d" % [go, int(cost) * rn] if cost > 0.0 else "내일 다시")   # Modified: C-386   # Modified: C-207 — 값만 적혀 무엇을 하는 단추인지 모르던 것
		btn_raid.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26) if cost > 0.0 else null   # 3회째부터 다이아가 드는 것이 버튼에 안 보였음
		_mid_icon(btn_raid)   # Added: C-370
		if rlv == 0 and cost >= 0.0:   # Added: C-341
			btn_raid.text = "필요 전투력 %s" % NumFmt.cp(Unlocks.raid_req(gm))
			btn_raid.icon = null
		btn_raid.disabled = cost < 0.0 or gm.gems < cost or rlv == 0
		_hl(btn_raid, Unlocks.raid_ready(gm))
	if ct["tower"]["open"]:
		var can := Unlocks.tower_can(gm)
		var ad: bool = Ads.left(gm, "tower") > 0
		# Removed: ct["tower"]["sub"].text = "%d층" % gm.tower_floor if can or gm.tower_floor >= Unlocks.tower_max_floor(gm) else "다음 전투력 %s" % NumFmt.cp(Unlocks.tower_floor_req(gm.tower_floor + 1))   # Modified: C-214 / C-113 — NumFmt.cp
		ct["tower"]["sub"].text = "%d층" % gm.tower_floor   # Modified: C-341
		if gm.tower_floor >= Unlocks.tower_max_floor(gm) and Unlocks.tower_sections(gm) < 3:   # Added: C-67 — 도전 버튼이 왜 꺼졌는지
			# Removed: ct["tower"]["sub"].text = "%d층   %s 개방" % [gm.tower_floor, Formulas.label(Unlocks.TOWER_UNLOCK[Unlocks.tower_sections(gm)])]
			# Removed: ct["tower"]["sub"].text = "%s 개방" % Formulas.label(Unlocks.TOWER_UNLOCK[Unlocks.tower_sections(gm)])   # Modified: C-214 — 층은 바로 위 그림에 있음
			pass   # Modified: C-341 — 여는 곳은 꺼진 단추에 적음
		ct["tower"]["cnt"].text = "%d / %d" % ([Ads.left(gm, "tower"), Ads.SURFACES["tower"][1]] if ad else [maxi(Unlocks.TOWER_RUNS - gm.tower_runs, 0), Unlocks.TOWER_RUNS])   # Modified: C-375 — 광고로 더 할 수 있는데 0 / 5 이던 것 (던전과 같게)
		# Removed: ct["tower"]["cnt"].text = "%d / %d" % [maxi(Unlocks.TOWER_RUNS - gm.tower_runs, 0), Unlocks.TOWER_RUNS]
		if gm.tower_floor >= Unlocks.tower_max_floor(gm) and Unlocks.tower_sections(gm) < 3:   # Added: C-285 — 다음 구간이 열려야 하는데 횟수를 다 쓴 것처럼 보이던 것
			ct["tower"]["cnt"].text = ""
		# Removed: btn_tower.text = "광고 ▶" if ad and can else "도전"
		var shut: bool = gm.tower_floor >= Unlocks.tower_max_floor(gm) and Unlocks.tower_sections(gm) < 3
		# Removed: btn_tower.text = "%s 개방" % Formulas.label(Unlocks.TOWER_UNLOCK[Unlocks.tower_sections(gm)]) if shut else "광고 ▶" if ad and can else "도전" if can or gm.tower_floor >= Unlocks.tower_max_floor(gm) else "필요 전투력 %s" % NumFmt.cp(Unlocks.tower_floor_req(gm.tower_floor + 1))   # Modified: C-341 — 왜 꺼졌는지 단추에 바로
		btn_tower.text = "%s 개방" % Formulas.label(Unlocks.TOWER_UNLOCK[Unlocks.tower_sections(gm)]) if shut else "광고 ▶" if ad and can and not Ads.skip(gm) else "도전" if can or gm.tower_floor >= Unlocks.tower_max_floor(gm) else "필요 전투력 %s" % NumFmt.cp(Unlocks.tower_floor_req(gm.tower_floor + 1))   # Modified: C-341 — 왜 꺼졌는지 단추에 바로   # Modified: C-364 — 광고 제거를 사도 "광고"가 남던 것
		if can and gm.tower_runs >= Unlocks.TOWER_RUNS and not ad:   # Added: C-375 — 횟수를 다 써도 꺼진 "도전"이던 것
			btn_tower.text = "내일 다시"
		btn_tower.disabled = not can or (gm.tower_runs >= Unlocks.TOWER_RUNS and not ad)
		_hl(btn_tower, can and gm.tower_runs < Unlocks.TOWER_RUNS)
	var e: Dictionary = ct["exp"]
	e["slots"].visible = e["open"]
	# Removed: e["hrow"].visible = e["open"]
	e["hrow"].visible = e["open"] and not Unlocks.idle_teams(gm).is_empty()   # Modified: C-74 — 보낼 팀이 있을 때만
	if e["open"]:
		e["sub"].text = ""
		e["ad"].visible = Ads.left(gm, "exp") > 0
		e["ad"].text = ("즉시 완료\n%d / %d" if Ads.skip(gm) else "광고 ▶ 즉시 완료\n%d / %d") % [Ads.left(gm, "exp"), Ads.SURFACES["exp"][1]]   # Modified: C-375 — 하루 횟수가 안 보이던 것
		# Removed: e["ad"].text = "즉시 완료" if Ads.skip(gm) else "광고 ▶\n즉시 완료"   # Added: C-364
		var idle := Unlocks.idle_teams(gm)
		for hb in e["hrow"].get_children():
			hb.disabled = idle.is_empty()
			# Removed: _hl(hb, not hb.disabled)   # Added: C-74
			var hrs: int = Unlocks.HOUR_OPTIONS[hb.get_index()]
			_hl(hb, hrs == 8 and not hb.disabled)   # Modified: C-182 — 셋 다 금색이던 것 → 카드의 보상과 같은 8분만
			var hsum := 0.0
			for tid in idle:
				hsum += Unlocks.exp_reward(gm, tid, hrs) * Unlocks.TICKET_GEMS
			# Removed: hb.text = "%d분   %s" % [hrs, NumFmt.korean(roundf(hsum))]   # 받을 다이아
			# Removed: hb.text = "%d분 파견   %s" % [hrs, NumFmt.korean(roundf(hsum))]   # Modified: C-207 / 받을 다이아
			hb.text = "%d분 파견  +%s" % [hrs, NumFmt.korean(roundf(hsum))]   # Modified: C-307 — 다이아 그림 옆 숫자가 내는 값처럼 읽히던 것 / 받을 다이아
			hb.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 24)
			_mid_icon(hb)   # Added: C-370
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
				# Removed: team_labels[id].text = "%s\n%d분" % [nm, ceili(left)]
				team_labels[id].text = "%s  %d분" % [nm, ceili(left)]   # Modified: C-154 — 그림이 있어 한 줄로
			else:
				e[id].value = 0.0
				# Removed: team_labels[id].text = "%s\n%s" % [nm, "대기" if op else Formulas.label(t[1]) + " 개방"]
				team_labels[id].text = "%s  대기" % nm if op else Formulas.label(t[1]) + " 개방"   # Modified: C-154
			team_labels[id].modulate.a = 1.0 if op else 0.5
	# Removed: if ct["mine"]["open"]:   # P-26
		# ct["mine"]["sub"].text = ""
		# ct["mine"]["bar"].value = fmod(gm.exp_clock, 8.0)
		# ct["mine"]["cnt"].text = "%d분" % ceili(8.0 - fmod(gm.exp_clock, 8.0))
	# Removed: var coins: Array = []   # P-25 — 교환소 없앰
	# for k in [["raid", "raid"], ["exp", "exp"]]:
		# if ct[k[0]]["open"]:
			# coins.append([["coin_" + k[1]], floorf(Exchange.coins(gm, k[1]))])
	# _chips(ct["coins"], coins)
	# ct["shop_head"].visible = not coins.is_empty()
	for k in kinds:
		ct[k]["sub"].visible = ct[k]["sub"].text != ""
	# Removed: for id in Exchange.ITEMS:   # P-25 — 교환소 없앰
		# var it: Array = Exchange.ITEMS[id]
		# var x: Array = ct["ex_" + id]
		# x[3].visible = ct[it[0]]["open"]
		# _chips(x[0], [[[EX_ICON[id]], EX_GEMS[id] if EX_GEMS.has(id) else Daily.gold_hours(gm, 1.0)]], 30)
		# shop_labels[id].text = "%d / %d" % [Exchange.left(gm, id), it[3]]
		# var no: bool = Exchange.left(gm, id) <= 0 or Exchange.coins(gm, it[0]) < it[2]
		# x[1].disabled = no
		# # Removed: x[2].disabled = no
		# var have := floorf(Exchange.coins(gm, it[0]))   # Added: C-207 — 모자라면 모은 만큼, [최대]는 둘 이상 살 수 있을 때만
		# x[1].text = "%d일 뒤" % Daily.week_days_left(gm) if Exchange.left(gm, id) <= 0 else NumFmt.korean(it[2]) if not no else "%s / %s" % [NumFmt.korean(have), NumFmt.korean(it[2])]
		# x[1].icon = null if Exchange.left(gm, id) <= 0 else UiTheme.icon("res://assets/icons/coin_%s.png" % it[0], 24)   # Added: C-329 — 매진이면 "3일 뒤" 옆에 코인이 남던 것
		# x[2].visible = not no and Exchange.left(gm, id) >= 2 and have >= it[2] * 2.0
	# (ct["shop"] as GridContainer).columns = 3 if ct["exp"]["open"] else 2   # Added: C-207 — 세 가지를 한 줄로


# Removed: C-27 — 결과는 보상 창(_claim)으로
# func _cont_msg(r: Dictionary, what: String) -> void:
# 	if r.is_empty():
# 		# Removed: cont_msg.text = "%s: 지금은 도전할 수 없습니다 (미해금, 횟수 소진, 또는 다이아 부족)." % what
# 		cont_msg.text = "%s: 지금은 도전할 수 없습니다." % what   # Modified: C-24 — 글 줄임
# 	elif what == "레이드":
# 		cont_msg.text = "%s %d단계 · 소환권 %.1f장%s" % [Unlocks.RAID_NAMES[r["boss"]], r["level"], r["tickets"], " · 첫 돌파 다이아 %d" % (r["first"] * 100) if r["first"] > 0 else ""]
# 	else:
# 		cont_msg.text = "탑 %d층 도달 (+%d층)" % [r["floor"], r["floors"]]
# 	_refresh()


# Added: VBox 탭을 같은 이름·같은 위치의 스크롤 컨테이너로 감쌈 (탭 이름·순서 유지)
# Added: 세로 화면 맞춤 — 넓은 글(최소 폭 300 넘음)은 줄바꿈하고 남는 폭을 채움. 아이템 칸 등 나중에 만드는 글은 _open_page 에서 다시 부름
# ponytail: 버튼이 많은 넓은 줄은 줄바꿈하지 않음(가로 스크롤로 보임) — 줄별로 HFlowContainer 로 바꾸면 해결
func _fit_portrait(n: Node) -> void:
	for c in n.get_children():
		if c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF and c.get_combined_minimum_size().x > 300:
			c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c.custom_minimum_size.x = 0
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if c is Control and c.custom_minimum_size.x > 620:   # Added: 가로 화면 기준 고정 최소 폭(예: 1100) → 세로 화면 폭 안으로 / Modified: 660 → 620 (패널 여백·스크롤바 빼면 660 은 살짝 넘침)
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
		# sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED   # Removed
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO   # Modified: 세로 화면 — 화면보다 넓은 줄이 화면 전체를 넓히지 않고 옆으로 스크롤
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.visible = true   # 탭 컨테이너가 직계 자식일 때 숨겨 둔 값을 되돌림
		sc.add_child(c)
		tabs.add_child(sc)
		tabs.move_child(sc, idx)


# ── 정보 탭 (확률 공개·가상 화폐 고지) ──
var info_label: Label
var info_box: VBoxContainer   # Added: G-19


func _build_info() -> void:
	var sc := ScrollContainer.new()
	sc.name = "정보"
	tabs.add_child(sc)
	info_label = Label.new()
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.custom_minimum_size = Vector2(1100, 0)
	# sc.add_child(info_label)   # Removed: G-19
	info_box = VBoxContainer.new()   # Added: G-19 — 글 덩어리 → "■ 제목"마다 카드 (장르 공통 도움말 형태). info_label 은 숨긴 원문 보관용
	info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(info_box)
	info_label.visible = false
	info_box.add_child(info_label)


# ── 훈련소 탭 (training.gd) ──
var tr_box: VBoxContainer
var tr_info: Label
var tr_rows: Array = []   # [라벨, 버튼+1, 버튼+10]


func _build_training() -> void:
	tr_box = VBoxContainer.new()
	tr_box.name = "훈련소"
	tabs.add_child(tr_box)
	tr_info = Label.new()
	tr_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tr_box.add_child(tr_info)
	# Removed: C-388 — _btn(tr_box, "골드 모으기 (탭, 쿨다운 1.5초)", func(): Training.tap(game))
	for i in range(Training.NODES.size()):
		var row := HBoxContainer.new()
		tr_box.add_child(row)
		var l := Label.new()
		l.custom_minimum_size = Vector2(430, 0)
		row.add_child(l)
		var b1 := _btn(row, "", func(): Training.buy(game, i))
		var b10 := _btn(row, "+10", func(): for _k in range(10): Training.buy(game, i))
		tr_rows.append([l, b1, b10])
	_refresh_training()


func _refresh_training() -> void:
	var gm := game
	# Removed: tr_info.text = "골드 %s (스테이지 클리어당 %s)   |   훈련 비용은 현재 진행도의 골드 수입에 비례해 오르므로 골드는 늘 모자랍니다. 위로 갈수록 한 번에 받는 골드가 훨씬 커집니다." % [NumFmt.korean(gm.gold), NumFmt.korean(Training.income(gm.g) * gm.gold_mult())]
	tr_info.text = "골드 %s (스테이지 클리어당 %s)" % [NumFmt.korean(gm.gold), NumFmt.korean(Training.income(gm.g) * gm.gold_mult())]   # Modified: C-24 — 글 줄임
	for i in range(Training.NODES.size()):
		var n: Array = Training.NODES[i]
		var shown: String = ("%.1f시간" % (n[2] * Training.lv(gm, i))) if n[1] == 3 else "+%.1f%%" % (n[2] * Training.lv(gm, i) * 100.0)
		tr_rows[i][0].text = "%s %d/%d  (%s %s)" % [n[0], Training.lv(gm, i), n[3], Training.KIND_NAMES[n[1]], shown]
		tr_rows[i][1].text = "훈련 (골드 %s)" % NumFmt.korean(Training.cost(gm, i))
		tr_rows[i][1].disabled = not Training.can_buy(gm, i)
		tr_rows[i][2].disabled = not Training.can_buy(gm, i)


func _page_note(txt: String) -> void:   # Added: C-544 — 메뉴 제목 옆 알림, 2초 뒤 지움
	page_toast.text = txt
	get_tree().create_timer(2.0).timeout.connect(func():
		if page_toast.text == txt:
			page_toast.text = "")


# Added: 강화 한 단계마다 확실한 체감 — 전투 화면 번쩍임 + 전투력 변화 표시
var _enh_t := 0   # Added: C-605


func _enhance_buy(si: int, t: int) -> void:
	var held := Time.get_ticks_msec() - _enh_t < 500   # Added: C-605 — "승급 필요" 칸을 누르면 승급이 있는 화면으로. 누르고 있다가 상한에 닿은 것이면 그대로
	_enh_t = Time.get_ticks_msec()
	if Enhance.wait_tier(game, si, t):
		if not held:
			_open_page("성장")
		return
	var before := game.cp()
	if Enhance.buy(game, si, t):
		var after := game.cp()
		_sfx("enhance")   # Added
		_page_note("%s +%.2f%%" % [Enhance.TRACKS[t], (after / before - 1.0) * 100.0])   # Added: 페이지가 열려 있을 때의 알림   # Modified: C-544 — 메뉴를 닫을 때까지 남아 있던 것
		_boost(enh_btns[si][t], "+1")   # Added: C-147 — 아래 긴 글 대신
		# Removed: battle_view.flash("강화 성공!  %s %s → %s  (+%.2f%%)" % [Enhance.TRACKS[t], NumFmt.korean(before), NumFmt.korean(after), (after / before - 1.0) * 100.0])


# ── 던전 탭 (dungeons.gd) ──
var dg_box: VBoxContainer
var dg_info: Label
var dg_btns: Array = []
var dg_rewards: Array = []   # Added: 던전 1회 보상 글
var dg_cards: Array = []


var dg_all: Button   # Added: C-27
var stat_auto_chk: CheckButton   # Added: C-518 — 성장 화면의 [자동 강화]
var dg_keys: Array = []   # Added: G-12 — 던전 열쇠 n/3
# Removed: C-27
# func _build_dungeons() -> void:
# 	dg_box = VBoxContainer.new()
# 	dg_box.name = "던전"
# 	tabs.add_child(dg_box)
# 	dg_info = Label.new()
# 	dg_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# 	dg_box.add_child(dg_info)
# 	for i in range(Dungeons.NAMES.size()):   # Modified: 3 → 전체 던전
# 		# var dc := _card(dg_box)   # Modified: 던전마다 카드 (이름 / 설명 / 소탕 버튼)   # Removed: G-12
# 		var dcv := _card(dg_box)   # Modified: G-12 — 장르 공통 던전 카드: 왼쪽 정보 | 오른쪽 열쇠 n/3 + [소탕]
# 		dg_cards.append(dcv.get_parent())
# 		var drow := HBoxContainer.new()
# 		dcv.add_child(drow)
# 		var dc := VBoxContainer.new()
# 		dc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# 		drow.add_child(dc)
# 		var dr := VBoxContainer.new()
# 		dr.custom_minimum_size.x = 190
# 		dr.alignment = BoxContainer.ALIGNMENT_CENTER
# 		drow.add_child(dr)
# 		var dk := Label.new()
# 		dk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
# 		dk.add_theme_font_size_override("font_size", 18)
# 		dr.add_child(dk)
# 		dg_keys.append(dk)
# 		var dn := Label.new()
# 		dn.text = Dungeons.NAMES[i]
# 		dn.add_theme_font_size_override("font_size", 18)
# 		dn.add_theme_color_override("font_color", UiTheme.GOLD)
# 		# Removed: dc.add_child(dn)
# 		var dh := HBoxContainer.new()   # Added: 던전 아이콘 + 이름
# 		dc.add_child(dh)
# 		var dip := "res://assets/icons/dg_%d.png" % i
# 		if ResourceLoader.exists(dip):
# 			var dic := TextureRect.new()
# 			dic.texture = UiTheme.icon(dip)   # Modified: 그래픽 개편
# 			dic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
# 			dh.add_child(dic)
# 		dn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
# 		dh.add_child(dn)
# 		var dd := Label.new()
# 		# Removed: dd.text = Dungeons.DESC[i]
# 		dd.visible = false   # Modified: C-24 — 글 줄임
# 		dd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# 		dd.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
# 		dc.add_child(dd)
# 		var drw := Label.new()   # Added: 루프 4회차 — 1회 보상 미리 보기
# 		drw.add_theme_color_override("font_color", UiTheme.GOLD)
# 		drw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
# 		dc.add_child(drw)
# 		dg_rewards.append(drw)
# 		dg_btns.append(_btn(dr, "", func():   # Modified: 횟수를 다 썼으면 광고 보고 1회 더   # Modified: G-12 — 오른쪽 칸
# 			if Dungeons.left(game, i) > 0:
# 				# Removed: Dungeons.run(game, i)
# 				while Dungeons.left(game, i) > 0 and Dungeons.run(game, i):   # Modified: 루프 64회차 — 남은 횟수를 한 번에 소탕
# 					pass
# 			else:
# 				Ads.watch(game, "dungeon", i)
# 			_refresh()))
# 	# Removed: _btn(dg_box, "전부 소탕", func(): Dungeons.sweep_all(game))
# 	_btn(dg_box, "전부 소탕", func(): Dungeons.sweep_all(game); _refresh())   # Modified: 루프 64회차 — 누른 뒤 화면 갱신 누락
# 	_refresh_dungeons()


const DG_BG := [3, 6, 7, 2, 8]   # 던전마다 어울리는 월드 배경 (황금 사막·화산 대장간·신전·숲·묘지)
var dg_ui: Array = []


func _build_dungeons() -> void:   # Modified: C-27 — 배경 그림 배너 카드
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
	# Removed: dg_all.custom_minimum_size.x = 150
	dg_all.custom_minimum_size.x = 150
	dg_info.custom_minimum_size.y = 48   # Added: C-206 — 단추가 사라져도 카드가 밀리지 않게
	dg_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for i in range(Dungeons.NAMES.size()):
		var b := _banner(dg_box, DG_BG[i], UiTheme.icon("res://assets/icons/dg_%d.png" % i, 128), Dungeons.NAMES[i])
		dg_ui.append(b)
		dg_btns.append(_btn(b["side"], "", func(): _claim(Dungeons.NAMES[i], func():
			if Dungeons.left(game, i) > 0:
				while Dungeons.run(game, i):
					pass
			else:
				Ads.watch(game, "dungeon", i))))
	_refresh_dungeons()


# Removed: C-27
# func _refresh_dungeons() -> void:
# 	var gm := game
# 	# Removed: dg_info.text = "소탕 레벨 %d (일반 진행 최고 스테이지 / 100). 하루 %d회씩, 하루가 지나면 초기화·자동 소탕. 스탯 던전 누적 %d / %d" % [Dungeons.max_level(gm), Dungeons.DAILY, gm.dg_stat, Dungeons.STAT_CAP]
# 	dg_info.text = "소탕 Lv.%d" % Dungeons.max_level(gm)   # Modified: C-24 — 글 줄임
# 	for i in range(Dungeons.NAMES.size()):   # Modified: 3 → 전체 던전
# 		dg_cards[i].visible = gm.max_g >= Dungeons.OPEN[i]   # Added: 개방 전에는 숨김 (카드째)
# 		var dg_ad := Dungeons.ad_target(gm, i) == i and Ads.left(gm, "dungeon") > 0   # Added: 광고 추가 소탕 가능
# 		dg_btns[i].text = ("광고 보고 1회 더 ▶ (오늘 %d번 남음)" % Ads.left(gm, "dungeon")) if dg_ad else "소탕 Lv.%d  (남은 %d회 모두)" % [Dungeons.max_level(gm), Dungeons.left(gm, i)]   # Modified: 루프 64회차
# 		dg_btns[i].disabled = not (Dungeons.can_run(gm, i) or dg_ad)   # Modified
# 		# Removed: dg_keys[i].text = "🔑 %d / %d" % [Dungeons.left(gm, i), Dungeons.DAILY]   # Added: G-12
# 		dg_keys[i].text = "%d / %d" % [Dungeons.left(gm, i), Dungeons.DAILY]   # Added: G-12   # Modified: C-24 — 글 줄임
# 		dg_keys[i].add_theme_color_override("font_color", UiTheme.GOLD if Dungeons.left(gm, i) > 0 else UiTheme.TEXT_DIM)
# 		dg_btns[i].text = ("광고 1회 ▶\n오늘 %d번" % Ads.left(gm, "dungeon")) if dg_ad else ("소탕 Lv.%d" % Dungeons.max_level(gm))   # Modified: G-12 — 좁은 오른쪽 칸에 맞게 (남은 횟수는 열쇠 글로)
# 		# Removed: dg_rewards[i].text = Dungeons.reward_text(gm, i) if Dungeons.max_level(gm) >= 1 else "소탕은 스테이지 100 돌파 후"   # Added
# 		dg_rewards[i].text = Dungeons.reward_text(gm, i) if Dungeons.max_level(gm) >= 1 else "1-100부터"   # Added   # Modified: C-24 — 글 줄임


func _refresh_dungeons() -> void:   # Modified: C-27
	var gm := game
	var ok := Dungeons.max_level(gm) >= 1
	# Removed: dg_info.text = "소탕 Lv.%d" % Dungeons.max_level(gm) if ok else "1-100 개방"
	var any_ad := range(Dungeons.NAMES.size()).any(func(k): return Dungeons.ad_target(gm, k) == k)   # Added: C-206 — 던전이 함께 쓰는 광고 횟수는 머리에 한 번만
	# Removed: dg_info.text = "소탕 Lv.%d%s" % [Dungeons.max_level(gm), "   광고 %d / %d" % [Ads.left(gm, "dungeon"), Ads.SURFACES["dungeon"][1]] if any_ad else ""] if ok else "1-100 개방"
	dg_info.text = "소탕 Lv.%d%s" % [Dungeons.max_level(gm), "   %s %d / %d" % ["추가" if Ads.skip(gm) else "광고", Ads.left(gm, "dungeon"), Ads.SURFACES["dungeon"][1]] if any_ad else ""] if ok else "1-100 개방"   # Modified: C-364 — 광고 제거를 사도 "광고"가 남던 것
	var next_dg := range(Dungeons.OPEN.size()).filter(func(k): return gm.max_g < Dungeons.OPEN[k])   # Added: C-206 — 다음에 열릴 던전 하나는 미리 보임
	var any := false
	for i in range(Dungeons.NAMES.size()):
		var b: Dictionary = dg_ui[i]
		var left := Dungeons.left(gm, i)
		var can := Dungeons.can_run(gm, i)
		any = any or can
		# Removed: b["root"].visible = gm.max_g >= Dungeons.OPEN[i]
		# Removed: var capped: bool = i == 2 and int(gm.dg_stat) >= Dungeons.STAT_CAP   # P-11
		var locked: bool = gm.max_g < Dungeons.OPEN[i]
		b["root"].visible = not locked or i == next_dg[0]   # Modified: P-11 / Modified: C-206 — 다 끝낸 스탯 던전은 숨김
		# Removed: b["sub"].visible = i == 2
		b["sub"].visible = i == 2 or locked   # Modified: C-206
		if i == 2:
			# Removed: b["sub"].text = "누적 +%d%% / %d%%" % [int(gm.dg_stat), Dungeons.STAT_CAP]
			# Removed: b["sub"].text = "전투력 +%d%% / %d%%" % [int(gm.dg_stat), Dungeons.STAT_CAP]   # Modified: C-206
			var dcm := Dungeons.cp_mult(gm)   # Added: C-475 — 200일차에 "누적 +12566595%" → "x12.6만"
			b["sub"].text = "전투력 +%d%%   누적 %s" % [maxi(left, 1), "x" + NumFmt.korean(dcm) if dcm >= 100.0 else "+%d%%" % roundi((dcm - 1.0) * 100.0)]   # Modified: P-11 / Modified: C-329 — "+0% / 40%" 는 받는 양이 0 처럼 읽힘
		# Removed: b["chips"].visible = ok
		# Removed: b["chips"].visible = ok and (i != 2 or int(gm.dg_stat) < Dungeons.STAT_CAP)   # Modified: C-170 — 다 모은 뒤에도 "+1%" 가 남던 것
		b["chips"].visible = ok and i != 2   # Modified: C-206 — 스탯 던전은 위의 글로 충분
		# Removed: _chips(b["chips"], Dungeons.rewards(gm, i))
		_chips(b["chips"], Dungeons.rewards(gm, i).map(func(r): return [r[0], r[1] * maxi(left, 1) if r[1] is float else r[1]]))   # Modified: C-329 — [소탕]은 남은 횟수를 한 번에 쓰는데 1회 몫만 적혀 있던 것
		var ad := Dungeons.ad_target(gm, i) == i and Ads.left(gm, "dungeon") > 0
		# Removed: b["cnt"].text = "%d / %d" % [left, Dungeons.DAILY]
		b["cnt"].text = "%d / %d" % ([Ads.left(gm, "dungeon"), Ads.SURFACES["dungeon"][1]] if ad else [left, Dungeons.daily(gm)])   # Modified: C-431 / C-170 — 광고로 바뀌면 남은 광고 횟수
		# Removed: b["cnt"].visible = i != 2 or int(gm.dg_stat) < Dungeons.STAT_CAP   # Added: C-74 — 끝까지 모은 뒤에도 "3 / 3" 이 남던 것
		b["cnt"].visible = not ad   # Modified: C-206 — 같은 "5 / 5" 가 카드마다 되풀이되던 것
		# Removed: dg_btns[i].text = "광고 ▶" if ad else ("완료" if i == 2 and int(gm.dg_stat) >= Dungeons.STAT_CAP else "소탕")
		# Removed: dg_btns[i].text = "광고 ▶" if ad else "내일 다시" if left <= 0 else "소탕"   # Modified: C-329 — 다른 화면과 같은 글 (다 모은 스탯 던전은 숨김)
		dg_btns[i].text = ("소탕" if Ads.skip(gm) else "광고 ▶") if ad else "내일 다시" if left <= 0 else "소탕"   # Modified: C-329 — 다른 화면과 같은 글 (다 모은 스탯 던전은 숨김)   # Modified: C-364 — 광고 제거를 사도 "광고"가 남던 것
		dg_btns[i].disabled = not (can or ad)
		# Removed: _hl(dg_btns[i], can)
		_hl(dg_btns[i], false)   # Modified: C-235 — 금색은 위의 [모두 소탕] 하나만
		# Removed: b["root"].modulate = Color.WHITE if can or ad else Color(0.55, 0.55, 0.62)   # Added: C-170 — 오늘 끝난 던전만 어둡게
		b["root"].modulate = Color.WHITE if can or ad or locked else Color(0.55, 0.55, 0.62)   # Modified: C-206 / C-170 — 오늘 끝난 던전만 어둡게
		b["side"].visible = true   # Added: C-206
		b["pic"].modulate = Color.WHITE
		if locked:
			_lock(b, Dungeons.OPEN[i])
	# Removed: dg_all.disabled = not any
	var shown: int = dg_ui.filter(func(q): return q["root"].visible).size()   # Added: C-224 — 던전이 다섯보다 적으면 크게 볼 때 아래가 비던 것 → 카드와 그림을 키움
	for b in dg_ui:
		b["pic"].set_meta("big", (138 if shown >= 5 else 184) + _spare_h() * 0.9 / maxf(shown, 4.0))   # Modified: C-498   # Modified: C-483 (186)
		b["pic"].custom_minimum_size = Vector2(100 if shown >= 5 or not page_big else 150, b["pic"].get_meta("big") if page_big else 92)
	dg_all.visible = any   # Modified: C-206 — 하루 종일 눌리지 않던 단추
	_hl(dg_all, any)


# ── 옵션 탭 (options.gd) ──
var opt_box: VBoxContainer
var opt_info: Label
var opt_head: Label   # Added: G-23 — 룬 보유 큰 글
# Removed: var opt_excl: Array = []   # P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
var opt_runes: Array = []   # Added: C-28
var opt_many := false   # Added: C-486 — 재설정을 한 번에 100회
var opt_many_btns: Array = []
var opt_xlbl: Array = []   # Added: C-175 — 전용 장비 이름과 효과
var opt_slots: Array = []   # [시스템][칸] = [버튼, 체크박스]


func _build_options() -> void:
	opt_box = VBoxContainer.new()
	opt_box.name = "옵션"
	tabs.add_child(opt_box)
	opt_info = Label.new()
	opt_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# opt_box.add_child(opt_info)   # Removed: G-23
	var ohc := _card(opt_box)   # Added: G-23 — 머리 카드: 큰 금색 룬 보유 + 아래 작은 설명
	opt_head = Label.new()
	opt_head.add_theme_font_size_override("font_size", 22)
	opt_head.add_theme_color_override("font_color", UiTheme.GOLD)
	ohc.add_child(opt_head)
	ohc.add_child(opt_info)
	for si in range(Formulas.SYSTEM_COUNT):
		var row0 := HBoxContainer.new()   # Modified: C-28 — 전용 장비 한 줄 + 옵션 칸마다 한 줄
		row0.add_theme_constant_override("separation", 14)
		# Removed: opt_box.add_child(row0)
		var xw := VBoxContainer.new()   # Modified: C-175 — 전용 장비만 버튼 통째라 옆 줄과 모양이 다르던 것 → 그림, 이름, 효과, 룬, 버튼 한 줄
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
		opt_xlbl.append(xl)
		var mb := _btn(row0, "100회", func():   # Added: C-486 — 룬이 수만 개인데 한 번에 10개씩만 쓰던 것
			opt_many = not opt_many
			_refresh())
		mb.custom_minimum_size.x = 84
		opt_many_btns.append(mb)
		var rc := HBoxContainer.new()
		row0.add_child(rc)
		opt_runes.append(rc)
		# Removed: var xb := _btn(row0, "", func(): Options.excl_buy(game, si); _refresh())
		# Removed: var xb := _btn(row0, "", func():   # Modified: C-392 — 강화해도 숫자만 조용히 바뀌던 것   # P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
			# if Options.excl_buy(game, si):
				# _sfx("enhance")
				# _boost(xcv.get_parent(), "+1")
			# _refresh())
		# # Removed: xb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# xb.custom_minimum_size.x = 210   # Modified: C-175
		# # Removed: xb.custom_minimum_size.y = 64
		# xb.custom_minimum_size.y = 56   # Modified: C-175
		# xb.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)
		# opt_excl.append(xb)
		# # Removed: xb.icon = UiTheme.icon("res://assets/icons/sys_%d.png" % si, 44)   # Added: C-61
		# xb.add_theme_font_size_override("font_size", 16)   # Modified: C-175
		# xb.add_theme_color_override("icon_normal_color", Color.WHITE)
		# xb.add_theme_color_override("icon_disabled_color", Color.WHITE)
		# Removed: var rc := HBoxContainer.new()
		# Removed: rc.custom_minimum_size.x = 96
		# Removed: row0.add_child(rc)
		# Removed: opt_runes.append(rc)
		var rows := VBoxContainer.new()
		opt_box.add_child(rows)
		var sl: Array = []
		for i in range(3):
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 8)
			_card(rows).add_child(h)
			h.set_meta("on", -1)   # Added: C-137
			var oic := TextureRect.new()   # Added: C-61 — 옵션 그림 + 등급
			oic.custom_minimum_size = Vector2(40, 40)
			oic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			h.add_child(oic)
			var otl := Label.new()
			otl.custom_minimum_size.x = 52   # Modified: C-538 — 44, "UR+" 가 들어가게
			h.add_child(otl)
			var ol := Label.new()
			ol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ol.vertical_alignment = VERTICAL_ALIGNMENT_CENTER   # Added: C-175
			ol.add_theme_font_size_override("font_size", 18)
			h.add_child(ol)
			# Removed: var cb := CheckBox.new()
			# Removed: cb.text = "잠금"
			# Removed: cb.toggled.connect(func(on): game.opt_locks[si][i] = on)
			# Removed: h.add_child(cb)
			var cb := _btn(h, "", func(): _refresh())   # Modified: C-168 — "잠금" 체크 상자 → 자물쇠 단추 (잠기면 금색, 풀리면 고리가 열림)
			cb.toggle_mode = true
			cb.toggled.connect(func(on): game.opt_locks[si][i] = on)
			_flat(cb)   # Added: C-241 — 잠근 상태가 화면에서 가장 큰 금색 단추로 보이던 것
			# Removed: cb.custom_minimum_size.x = 56
			cb.custom_minimum_size.x = 48   # Modified: C-287
			cb.draw.connect(func(): _draw_lock(cb, cb.size / 2.0 + Vector2(0, 2), 1.3, cb.button_pressed))
			# Removed: var rb := _btn(h, "", func(): Options.reroll(game, si, i); _refresh())
			var rb := _btn(h, "", func():   # Modified: C-309 — 전설이 나와도 아무 반응이 없던 것
				var ot0: int = int(game.opts[si][i][1]) if game.opts[si][i].size() == 2 else 0   # Modified: P-28 — 등급이 오를 때마다
				# Removed: if Options.reroll(game, si, i) and int(game.opts[si][i][1]) > ot0:
				if (Options.reroll_many(game, si, i, Options.batch_n(game)) if opt_many else Options.reroll(game, si, i)) and int(game.opts[si][i][1]) > ot0:   # Modified: C-486
					_sfx("enhance")
					_boost(h.get_parent(), Options.TIER_NAMES[int(game.opts[si][i][1])])
				_refresh())
			rb.icon = UiTheme.icon("res://assets/icons/rune.png", 24)
			# Removed: rb.custom_minimum_size.x = 130
			rb.custom_minimum_size.x = 210   # Modified: P-28 /   # Modified: C-287 — 연마 단추가 함께 있으면 줄이 옆으로 넘치던 것
			# Removed: var pb := _btn(h, "", func(): _sfx("enhance" if Options.polish(game, si, i) else "click"); _refresh())
			# Removed: var pb := _btn(h, "", func():   # Modified: C-392 — 룬만 줄고 성공했는지 실패했는지 보이지 않던 것   # P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)
				# if Options.polish(game, si, i):
					# _sfx("enhance")
					# _boost(h.get_parent(), Options.TIER_NAMES[int(game.opts[si][i][1])])
				# else:
					# _sfx("click")
					# battle_view.flash("연마 실패")
				# _refresh())
			# pb.icon = rb.icon
			# # Removed: pb.custom_minimum_size.x = 150
			# pb.custom_minimum_size.x = 112   # Modified: C-287
			# Removed: sl.append([rb, cb, pb, ol])
			sl.append([rb, cb, null, ol, oic, otl])   # Modified: P-28 /   # Modified: C-61
		opt_slots.append(sl)
		# Removed: opt_rows.append([row0, rows])
		opt_rows.append([xw, rows])   # Modified: C-175
		# Removed: var row0 := HBoxContainer.new()   # Modified: 전용 장비 줄 / 옵션 줄 분리
		# Removed: opt_box.add_child(row0)
		# Removed: opt_excl.append(_btn(row0, "", func(): Options.excl_buy(game, si)))
		# Removed: var row := HFlowContainer.new()   # Modified: HBox → HFlow (세로 화면 720 — 넘치면 다음 줄로)
		# Removed: opt_box.add_child(row)
		# Removed: var sl: Array = []
		# Removed: for i in range(3):
		# Removed: var b := _btn(row, "", func(): Options.reroll(game, si, i))
		# Removed: var c := CheckBox.new()
		# Removed: c.text = "잠금"
		# Removed: c.toggled.connect(func(on): game.opt_locks[si][i] = on)
		# Removed: row.add_child(c)
		# Removed: var pb := _btn(row, "", func(): Options.polish(game, si, i))   # Added: 연마 버튼
		# Removed: sl.append([b, c, pb])
		# Removed: opt_slots.append(sl)
		# Removed: opt_rows.append([row0, row])   # Added: 시스템 페이지로 이동할 노드
	_refresh_options()


func _refresh_options() -> void:
	var gm := game
	# Removed: " | " 로 이어 붙인 한 줄 (P61)
	# Removed: opt_info.text = "룬 %s (일일 상자·레이드·분해)\n옵션 칸은 초월 단계 %s 에서 열림, 재설정 비용은 잠근 칸이 많을수록 증가\n전투력 옵션 합 +%d%%, 골드 +%d%%, 재료 +%d%%, 오프라인 +%.1f시간" % [NumFmt.korean(gm.runes), "/".join(Options.SLOT_NEED.map(func(n): return str(n))), roundi((Options.atk_mult(gm) - 1.0) * 100.0), int(Options._sum(gm, 1) * 100.0), int(Options._sum(gm, 2) * 100.0), Options.offline_hours(gm)] + "\n" + Sets.text(gm)   # Modified: 세트 단계 표시 · 룬 / 칸 / 옵션 합 한 줄씩
	opt_info.text = "룬 %s\n전투력 +%s · 골드 +%d%% · 재료 +%d%% · 오프라인 +%.1f시간" % [NumFmt.korean(gm.runes), NumFmt.pct((Options.atk_mult(gm) - 1.0) * 100.0), int(Options._sum(gm, 1) * 100.0), int(Options._sum(gm, 2) * 100.0), Options.offline_hours(gm)]   # Modified: 세트 단계 표시 · 룬 / 칸 / 옵션 합 한 줄씩   # Modified: C-24 — 글 줄임
	var ohl: PackedStringArray = opt_info.text.split("\n", true, 1)   # Added: G-23 — 첫 줄 "룬 n (출처)"을 큰 글로
	opt_head.text = ohl[0]
	opt_info.text = ohl[1] if ohl.size() > 1 else ""
	# Removed: const TIER_COL := [Color("c8cede"), Color("6fb4ff"), Color("c58bff"), Color("ffc83d")]
	# Removed: const TIER_COL := [Color("c8cede"), Color("6fb4ff"), Color("c58bff"), Color("ffc83d"), GRADE_COLORS[5], GRADE_COLORS[6], Color("ff9a3c"), Color("6fffd0")]   # Modified: C-515 (EX) / C-486
	var TIER_COL := Options.TIER_RARITY.map(func(r): return Codex.rarities[r]["color"])   # Modified: C-538 — 도감과 같은 색 (UR 과 영웅이 거의 같은 색이던 것)
	for si in range(Formulas.SYSTEM_COUNT):   # Modified: C-28
		_hl(opt_many_btns[si], opt_many)   # Added: C-486
		opt_many_btns[si].visible = gm.runes >= 200.0 or opt_many
		if not opt_xlbl[si].is_visible_in_tree() and opt_xlbl[si].text != "":   # Modified: P-27
			continue
		_chips(opt_runes[si], [[["rune"], floorf(gm.runes)]])
		# Removed: var lv := Options.excl_lv(gm, si)   # P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
		# var eb: Button = opt_excl[si]
		# # Removed: var enm: String = Options.EXCL_NAMES[si] + (" +%d" % lv if lv > 0 else "")
		# var enm: String = Options.EXCL_NAMES[si] + (" +%d   전투력 +%d%%" % [lv, roundi((Options.excl_mult(gm, si) - 1.0) * 100.0)] if lv > 0 else "")   # Modified: C-61 — 무엇이 좋아지는지
		# if lv >= Options.EXCL_MAX:
			# # Removed: eb.text = enm + "  최대"
			# # Removed: eb.text = enm + "   최대"
			# eb.text = "최대"   # Modified: C-175
			# # Removed: if not eb.has_theme_stylebox_override("disabled"):   # Added: C-61 — 다 올린 것이 못 쓰는 버튼처럼 회색이던 것
			# # Removed: eb.add_theme_stylebox_override("disabled", UiTheme.box(Color("3a2a5c"), UiTheme.GOLD, 12, 2))
			# # Removed: eb.add_theme_color_override("font_disabled_color", UiTheme.GOLD)
		# elif not Options.excl_open(gm, si):
			# # Removed: eb.text = "%s   %s부터" % [enm, _gname(Options.EXCL_GRADE)]
			# eb.text = "%s부터" % _gname(Options.EXCL_GRADE)   # Modified: C-175
		# else:
			# var xc := Options.excl_cost(gm, si)
			# # Removed: eb.text = "%s %s\n조각 %s · %s룬 %s" % [enm, "강화" if lv > 0 else "제작", NumFmt.korean(xc[0]), "%s %s · " % [Enhance.MAT_NAMES[si], NumFmt.korean(xc[1])] if xc[1] > 0.0 else "", NumFmt.korean(xc[2])]
			# eb.text = "%s\n조각 %s · %s룬 %s" % ["강화" if lv > 0 else "제작", NumFmt.korean(xc[0]), "%s %s · " % [Enhance.MAT_NAMES[si], NumFmt.korean(xc[1])] if xc[1] > 0.0 else "", NumFmt.korean(xc[2])]   # Modified: C-175 — 이름은 왼쪽에
			# if gm.frag[si] < xc[0] or gm.mats[si] < xc[1] or gm.runes < xc[2]:   # Added: C-392 — 왜 꺼져 있는지
				# eb.text = "%s\n%s 부족" % ["강화" if lv > 0 else "제작", "조각 %s" % NumFmt.korean(xc[0]) if gm.frag[si] < xc[0] else "%s %s" % [Enhance.MAT_NAMES[si], NumFmt.korean(xc[1])] if gm.mats[si] < xc[1] else "룬 %s" % NumFmt.korean(xc[2])]
		# eb.disabled = not Options.excl_can(gm, si)
		# _maxed(eb, lv >= Options.EXCL_MAX)   # Added: C-252
		opt_xlbl[si].text = "%s 옵션" % PlayerGame.SYSTEM_NAMES[si]   # Modified: P-27 /   # Added: C-175
		# Removed: _hl(eb, not eb.disabled)   # P-27 — 시스템 전용 장비 없앰 (동료 전용 무기와 이름이 같고, 각성·초월과 같은 재료로 전투력을 올림)
		for i in range(3):
			var o: Array = gm.opts[si][i]
			var open := Options.slot_open(gm, si, i)
			var rb: Button = opt_slots[si][i][0]
			# Removed: var pb: Button = opt_slots[si][i][2]   # P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)
			var ol: Label = opt_slots[si][i][3]
			for w in [rb, opt_slots[si][i][1]]:
				w.visible = open
			opt_slots[si][i][1].visible = open and o.size() == 2
			opt_slots[si][i][1].set_pressed_no_signal(gm.opt_locks[si][i])
			# Removed: pb.visible = open and o.size() == 2 and int(o[1]) < 3   # P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)
			if not open:
				ol.text = "초월 %d 개방" % Options.SLOT_NEED[i]
			elif o.size() == 2:
				ol.text = "%s +%s" % [Options.TYPES[int(o[0])], ("%.1f시간" % Options.VALUE[3][int(o[1])]) if int(o[0]) == 3 else "%d%%" % roundi(Options.VALUE[int(o[0])][int(o[1])] * 100.0)]
				if page_big and int(o[1]) < Options.RANK_UP.size():   # Added: C-563
					ol.text += "\n확정까지 %s회" % NumFmt.korean(Options.up_left(gm, si, i))
			else:
				ol.text = "비어 있음"
			var oic: TextureRect = opt_slots[si][i][4]   # Added: C-61
			var otl: Label = opt_slots[si][i][5]
			oic.visible = open and o.size() == 2
			otl.visible = oic.visible
			if oic.visible:
				# Removed: oic.texture = UiTheme.icon("res://assets/icons/%s.png" % ["stat_0", "cur_gold", "mat_%d" % si, "tab_일일"][int(o[0])], 36)
				oic.texture = UiTheme.icon("res://assets/icons/%s.png" % ["stat_0", "cur_gold", "mat_%d" % si, "tab_사냥"][int(o[0])], 58 if page_big else 36)   # Modified: C-287 — 오프라인 시간이 달력 그림이던 것 → 모래시계, 큰 화면에서는 크게
				otl.text = Options.TIER_NAMES[int(o[1])]
				otl.add_theme_color_override("font_color", TIER_COL[int(o[1])])
			# Removed: ol.add_theme_color_override("font_color", TIER_COL[int(o[1])] if open and o.size() == 2 else UiTheme.TEXT_DIM)
			ol.add_theme_color_override("font_color", UiTheme.TEXT if open and o.size() == 2 else UiTheme.TEXT_DIM)   # Modified: C-61 — 등급 색은 등급 글자에
			var tier: int = int(o[1]) if open and o.size() == 2 else -1   # Added: C-137 — 줄 바탕과 테두리도 등급 색
			var oh: Control = ol.get_parent()
			if oh.get_meta("on") != tier:
				oh.set_meta("on", tier)
				var opc: Control = oh.get_parent().get_parent()
				opc.remove_theme_stylebox_override("panel")
				var osb: StyleBox = UiTheme.tex("panel_light", 12, 8)
				if tier >= 0:
					# Removed: osb = UiTheme.box((TIER_COL[tier] as Color).darkened(0.72), TIER_COL[tier], 10, 2)
					osb = UiTheme.box(Color("34407e"), TIER_COL[tier], 10, 2)   # Modified: C-261 — 전설 줄의 올리브색 바탕 → 화면과 같은 남색, 등급은 테두리와 글자로
					osb.set_content_margin_all(8)
				opc.add_theme_stylebox_override("panel", osb)
			# Removed: rb.text = "재설정 %d" % int(Options.reroll_cost(gm, si))
			var rup: String = "" if o.size() < 2 or int(o[1]) >= Options.RANK_UP.size() else ("\n" if page_big else "   ") + "등급업 %s%%" % String.num(Options.RANK_UP[int(o[1])] * 100.0, 2).trim_suffix(".0")   # Modified: C-486 (소수 한 자리) / Added: P-28
			rb.text = "재설정 %d%s" % [int(Options.reroll_cost(gm, si)) * (Options.batch_n(gm) if opt_many and o.size() == 2 and int(o[1]) < Options.RANK_UP.size() else 1), rup]   # Modified: C-486     # Modified: P-28 /   # Modified: C-287 — 큰 화면에서는 두 줄로
			rb.disabled = gm.opt_locks[si][i] or gm.runes < Options.reroll_cost(gm, si)
			rb.custom_minimum_size.x = 150 if page_big else 252   # Added: C-486 — 글 길이에 따라 자물쇠가 줄마다 어긋나던 것
			if not rb.has_meta("ic"):   # Added: C-355 — 잠근 줄의 재설정이 값만 적힌 채 꺼져 룬이 모자란 것처럼 보이던 것
				rb.set_meta("ic", rb.icon)
			rb.icon = null if gm.opt_locks[si][i] else rb.get_meta("ic")
			if gm.opt_locks[si][i]:
				rb.text = "잠김" + rup
			elif open and o.size() < 2:   # Added: C-392 — 빈 칸을 처음 채우는 단추도 "재설정"이던 것
				rb.text = rb.text.replace("재설정", "부여")
			_hl(rb, open and o.size() < 2 and not rb.disabled)   # Added: C-392
			# Removed: if pb.visible:   # P-28 — 연마 없앰 (재설정 한 번이 등급까지 올림)
				# # Removed: pb.text = "연마 %d%% %d" % [roundi(Options.POLISH_RATE[int(o[1])] * 100.0), int(Options.polish_cost(gm, si, i))]
				# pb.text = "연마 %d%%%s%d" % [roundi(Options.POLISH_RATE[int(o[1])] * 100.0), "\n" if page_big else " ", int(Options.polish_cost(gm, si, i))]   # Modified: C-287
				# pb.disabled = not Options.polish_can(gm, si, i)
	# Removed: for si in range(Formulas.SYSTEM_COUNT):
	# Removed: var lv := Options.excl_lv(gm, si)
	# Removed: var eb: Button = opt_excl[si]
	# Removed: if lv >= Options.EXCL_MAX:
	# Removed: eb.text = "%s +%d (최대)" % [Options.EXCL_NAMES[si], lv]
	# Removed: elif not Options.excl_open(gm, si):
	# Removed: eb.text = "%s (%s 등급 보유 시 제작)" % [Options.EXCL_NAMES[si], _gname(Options.EXCL_GRADE)]   # Modified: 루프 18회차 — N~EX 이름
	# Removed: else:
	# Removed: var c := Options.excl_cost(gm, si)
	# Removed: eb.text = "%s %s (조각 %s%s, 룬 %s)" % [Options.EXCL_NAMES[si], "제작" if lv == 0 else "+%d → +%d" % [lv, lv + 1], NumFmt.korean(c[0]), (", %s %s" % [Enhance.MAT_NAMES[si], NumFmt.korean(c[1])]) if c[1] > 0.0 else "", NumFmt.korean(c[2])]
	# Removed: eb.disabled = not Options.excl_can(gm, si)
	# Removed: for i in range(3):
	# Removed: var b: Button = opt_slots[si][i][0]
	# Removed: var o: Array = gm.opts[si][i]
	# Removed: if not Options.slot_open(gm, si, i):
	# Removed: b.text = "초월 %d 필요" % Options.SLOT_NEED[i]
	# Removed: b.disabled = true
	# Removed: else:
	# Removed: b.text = ("[%s] %s +%s" % [Options.TIER_NAMES[int(o[1])], Options.TYPES[int(o[0])], ("%.1f시간" % Options.VALUE[3][int(o[1])]) if int(o[0]) == 3 else "%d%%" % int(Options.VALUE[int(o[0])][int(o[1])] * 100.0)]) if o.size() == 2 else "비어 있음"
	# Removed: b.text += " (룬 %d)" % int(Options.reroll_cost(gm, si))
	# Removed: b.disabled = gm.opt_locks[si][i] or gm.runes < Options.reroll_cost(gm, si)
	# Removed: var pb: Button = opt_slots[si][i][2]
	# Removed: pb.text = "연마" if not Options.polish_can(gm, si, i) else "연마 %d%% (룬 %d)" % [int(Options.POLISH_RATE[int(gm.opts[si][i][1])] * 100.0), int(Options.polish_cost(gm, si, i))]
	# Removed: pb.disabled = not Options.polish_can(gm, si, i)


# ── 강화 탭 (enhance.gd) ──
var enh_box: VBoxContainer
var enh_labels: Array = []
var enh_cards: Array = []   # Added: 시스템별 강화 카드 (시스템 페이지로 이동)
var opt_rows: Array = []   # Added: 시스템별 옵션 줄 [전용장비 줄, 옵션 줄]
var enh_btns: Array = []
var enh_chips: Array = []   # Added: C-28
var enh_all: Array = []
var enh_info: Label
# Removed: # Removed: var evo_btn: Button   # P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
# Removed: var evo_btn: Button   # P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
var enh_spare: Array = []   # Added: C-42 — [합성, 분해]


func _build_enhance() -> void:
	enh_box = VBoxContainer.new()
	enh_box.name = "강화"
	tabs.add_child(enh_box)
	enh_info = Label.new()
	enh_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	enh_box.add_child(enh_info)
	var act := HFlowContainer.new()   # Modified: 상단 동작 버튼을 한 줄로 모음
	enh_box.add_child(act)
	# Removed: _btn(act, "잉여 분해 (5종)", func(): for si in range(Formulas.SYSTEM_COUNT): Enhance.melt(game, si))
# Removed: 	_btn(act, "잉여 분해 (5종)", func():   # Modified: 루프 77회차 — 결과 알림 + 화면 갱신 (누락)
# Removed: 		var mg := 0
# Removed: 		for si in range(Formulas.SYSTEM_COUNT):
# Removed: 			mg += Enhance.melt(game, si)
		# Removed: battle_view.flash("잉여 분해: 재화 +%d" % mg if mg > 0 else "분해할 잉여가 없습니다")
# Removed: 		battle_view.flash("잉여 분해: 재화 +%s" % NumFmt.korean(float(mg)) if mg > 0 else "분해할 잉여가 없습니다")   # Modified: 루프 85회차 — 큰 수 만·억·조
# Removed: 		_refresh())
	# Removed: _btn(act, "합성 (%d장→상위 1장, 5종)" % Enhance.SYNTH_N, func(): for si in range(Formulas.SYSTEM_COUNT): Enhance.synth(game, si))   # Added
# Removed: 	_btn(act, "합성 (%d장→상위 1장, 5종)" % Enhance.SYNTH_N, func():   # Modified: 루프 77회차 — 결과 알림 + 화면 갱신 (누락)
# Removed: 		var sm := 0
# Removed: 		for si in range(Formulas.SYSTEM_COUNT):
# Removed: 			sm += Enhance.synth(game, si)
		# Removed: battle_view.flash("합성: 상위 %d장" % sm if sm > 0 else "합성할 잉여가 없습니다")
# Removed: 		battle_view.flash("합성: 상위 %s장" % NumFmt.korean(float(sm)) if sm > 0 else "합성할 잉여가 없습니다")   # Modified: 루프 85회차 — 큰 수 만·억·조
# Removed: 		_refresh())
	# Removed: evo_btn = _btn(act, "", func(): Enhance.evo_buy(game))   # Added: 펫 진화
# Removed: 	evo_btn = _btn(act, "", func(): Enhance.evo_buy(game); _refresh())   # Modified: 루프 77회차 — 화면 갱신 누락
	# Modified: C-42 — 분해·합성·펫 진화는 종류마다 [강화] 화면 안으로
	# 루프 77회차에 "골드 1 수준·전투 탭과 중복"이라 보고 지웠으나 틀림 — 1회 = 최고 스테이지 수입 15판분, 전투 탭은 공격만(골드 없음)
	# Removed: _btn(act, "골드 모으기 (탭)", func(): Training.tap(game))   # Modified: 탭 골드는 강화 탭으로 이동 / 루프 80회차 — 되살림
	# Removed: tapgold_btn = _btn(act, "골드 모으기", func(): Training.tap(game))   # Modified: 루프 81회차 — 받는 양을 글자에 (아래 갱신)
	# Modified: C-42 — 성장 화면으로
	# Modified: 시스템별 줄 → 카드형 (아이콘·이름·배율·재화·4트랙 버튼)
	var ecards := HBoxContainer.new()
	ecards.add_theme_constant_override("separation", 8)
	enh_box.add_child(ecards)
	for si in range(Formulas.SYSTEM_COUNT):
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UiTheme.tex("panel_light", 12, 8))   # Modified: 픽셀 틀
		ecards.add_child(card)
		enh_cards.append(card)
		var cv := VBoxContainer.new()
		card.add_child(cv)
		var head := HBoxContainer.new()   # Modified: C-28 — 글 줄과 긴 버튼 → 재료 그림 + 2x2 강화 칸
		head.add_theme_constant_override("separation", 14)
		cv.add_child(head)
		var hic := TextureRect.new()   # Added: C-61 — 무엇의 배율인지 그림으로
		hic.texture = UiTheme.icon("res://assets/icons/sys_%d.png" % si, 44)
		hic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		head.add_child(hic)
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 20)
		l.add_theme_color_override("font_color", UiTheme.GOLD)
		head.add_child(l)
		enh_labels.append(l)
		var chips := HBoxContainer.new()
		chips.add_theme_constant_override("separation", 14)
		chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chips.alignment = BoxContainer.ALIGNMENT_END
		head.add_child(chips)
		enh_chips.append(chips)
		var tg := GridContainer.new()
		tg.columns = 2
		cv.add_child(tg)
		var bl: Array = []
		for t in range(Enhance.TRACKS.size()):   # Modified: P-27
			var tb := _btn(tg, "", func(): _enhance_buy(si, t))
			_tile(tb, Vector2(290, 84), 52)
			tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tb.add_theme_font_size_override("font_size", 17)
			tb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			tb.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			tb.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
			tb.icon = UiTheme.icon("res://assets/icons/%s.png" % _enh_icon(si, t), 46)
			tb.add_theme_color_override("icon_normal_color", Color.WHITE)
			tb.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)   # 못 사도 드는 양은 읽히게
			tb.add_theme_color_override("icon_disabled_color", Color(0.75, 0.75, 0.8))
			_hold_repeat(tb)
			var gl := Label.new()   # Added: C-61 — 올리면 얼마나 세지는지
			gl.name = "gain"
			gl.set_anchors_preset(Control.PRESET_FULL_RECT)
			gl.offset_right = -14.0
			gl.offset_bottom = -10.0
			gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			gl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			gl.add_theme_font_size_override("font_size", 18)
			gl.add_theme_color_override("font_color", Color("7dff8a"))
			gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tb.add_child(gl)
			bl.append(tb)
		enh_btns.append(bl)
		# Removed: enh_all.append(_btn(cv, "모두 강화", func():
		var mrow := HBoxContainer.new()   # Added: C-42 — 남는 장수 쓰는 버튼
		mrow.add_theme_constant_override("separation", 8)
		enh_all.append(_btn(tg, "모두 강화", func():
			if not Enhance.any(game, si) and si in [1, 2] and Enhance.swap_gain(game) >= 1.0:   # Added: C-574 — 쓸 곳 없이 쌓인 재료가 있으면 먼저 교환
				_claim("재료 교환", func(): Enhance.swap(game))
				return
			if not Enhance.any(game, si):   # Added: C-437 — 재료가 없을 때는 얻는 곳으로
				_open_page("던전")
				return
			var e0: Array = range(Enhance.TRACKS.size()).map(func(t): return Enhance.lvl(game, si, t))
			if Enhance.all(game, si) > 0:
				_sfx("enhance")
				_boost_diff(bl, e0, range(Enhance.TRACKS.size()).map(func(t): return Enhance.lvl(game, si, t)))   # Added: C-147
			_refresh()))
		enh_all[-1].size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Added: P-27 — 돌파가 있던 넷째 칸으로
		cv.add_child(mrow)
		var syb := _btn(mrow, "합성", func():
			var sm := Enhance.synth(game, si)
			battle_view.flash("합성  상위 %s장" % NumFmt.korean(float(sm)))
			_sfx("enhance")
			_refresh())
		var mlb := _btn(mrow, "분해", func():
			# Removed: var mg := Enhance.melt(game, si)
			# Removed: battle_view.flash("분해  조각 +%s" % NumFmt.korean(float(mg)))
			# Removed: _refresh())
			_claim("분해", func():
				if Enhance.melt(game, si) == 0:
					battle_view.flash("분해할 것이 없습니다")))   # Modified: C-130 — 글 → 보상 창
		# Removed: if si == 3:   # P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
			# # Removed: evo_btn = _btn(mrow, "", func(): _sfx("enhance" if Enhance.evo_buy(game) else "click"); _refresh())
			# evo_btn = _btn(mrow, "", func():   # Modified: C-366 — 다른 강화처럼 빛나고 +1 이 떠오름
				# if Enhance.evo_buy(game):
					# _sfx("enhance")
					# _boost(evo_btn, "+1")
				# _refresh())
			# evo_btn.draw.connect(func():   # Added: C-298 — 재료를 글 대신 그림과 수로
				# if not evo_btn.text.ends_with("\n "):
					# return
				# var ef := evo_btn.get_theme_font("font")
				# var ec := Enhance.evo_cost(game)
				# var es := [NumFmt.korean(ec[0]), NumFmt.korean(ec[1])]
				# var ew: Array = es.map(func(t): return ef.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x)
				# var ex: float = (evo_btn.size.x - ew[0] - ew[1] - 72.0) / 2.0
				# var ecol := Color(1, 1, 1, 0.45 if evo_btn.disabled else 1.0)
				# for k in range(2):
					# evo_btn.draw_texture_rect(UiTheme.icon("res://assets/icons/%s.png" % _enh_icon(3, k + 1), 24), Rect2(ex, evo_btn.size.y / 2.0 - 2.0, 24, 24), false, ecol)
					# _pic_text(evo_btn, Vector2(ex + 28.0, evo_btn.size.y / 2.0 + 16.0), es[k], 18, ecol)
					# ex += ew[k] + 44.0)
		for mb in mrow.get_children():
			mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			# Removed: mb.custom_minimum_size.y = 56
			mb.custom_minimum_size.y = 56   # Modified: P-27   # Modified: C-384 — [펫 진화]는 두 줄 글이 위아래 테두리에 붙던 것
		enh_spare.append([syb, mlb])
		# Removed: var head := HBoxContainer.new()
		# Removed: cv.add_child(head)
		# Removed: var ic := TextureRect.new()
		# Removed: ic.texture = UiTheme.icon("res://assets/icons/sys_%d.png" % si)   # Modified: 그래픽 개편
		# Removed: ic.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
		# Removed: ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		# Removed: head.add_child(ic)
		# Removed: var nm := Label.new()
		# Removed: nm.text = PlayerGame.SYSTEM_NAMES[si]
		# Removed: nm.add_theme_font_size_override("font_size", 20)
		# Removed: nm.add_theme_color_override("font_color", UiTheme.GOLD)
		# Removed: head.add_child(nm)
		# Removed: var l := Label.new()
		# Removed: l.custom_minimum_size = Vector2(0, 54)
		# Removed: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Removed: cv.add_child(l)
		# Removed: enh_labels.append(l)
		# Removed: var bl: Array = []
		# Removed: for t in range(4):
		# Removed: bl.append(_btn(cv, "", func(): _enhance_buy(si, t)))   # Modified: 강화 성공 연출
		# Removed: bl[t].clip_text = true
		# Removed: enh_btns.append(bl)
	_refresh_enhance()   # Added: 첫 화면부터 글자가 보이게


func _enh_icon(si: int, t: int) -> String:   # 강화 종류마다 드는 재료 그림
	return ["cur_gold", "sys_%d" % si, "mat_%d" % si][t]   # Modified: P-27


func _seg_dot(titles: Array, si: int, on: bool) -> void:   # 위 버튼에 ▲ (할 수 있는 강화가 있음)
	if si < titles.size():
		var b: Button = titles[si]
		# Removed: b.text = b.text.trim_suffix(" ▲") + (" ▲" if on else "")
		_dot_on(b, on)   # Modified: C-111


func _refresh_enhance() -> void:
	var gm := game
	var cur := ["골드", "조각", "", ""]
	# Removed: " | " 로 이어 붙인 한 줄
	# Removed: if tapgold_btn:   # Added: 루프 81회차
		# Removed: tapgold_btn.text = "골드 모으기 +%s (1.5초마다)" % NumFmt.korean(Training.income(maxi(gm.max_g, 1)) * Training.TAP_STAGES * gm.gold_mult())
		# Removed: tapgold_btn.text = "골드 모으기 +%s" % NumFmt.korean(Training.income(maxi(gm.max_g, 1)) * Training.TAP_STAGES * gm.gold_mult())   # Modified: C-24 — 글 줄임
	# Removed: enh_info.text = "강화 5종 합계 전투력 x%s (강화 카드는 장비·스킬·동료·펫·유물 메뉴에 있음)\n재료: 레벨=골드 · 각성=조각 · 초월=시스템 재화(%s) · 돌파=콘텐츠 코인" % [NumFmt.korean(Enhance.total_mult(gm)), ", ".join(Enhance.MAT_SRC)]   # Modified: 합계·재료 두 줄로   # Modified: 루프 78회차 — 무엇의 합계인지·카드 위치 안내
	enh_info.text = "강화 전투력 x%s" % NumFmt.korean(Enhance.total_mult(gm))   # Modified: 합계·재료 두 줄로   # Modified: 루프 78회차 — 무엇의 합계인지·카드 위치 안내   # Modified: C-24 — 글 줄임
	# Removed: var ec := Enhance.evo_cost(gm)   # P-27 — 펫 진화 없앰 (펫에만 있는 세 번짜리 단추)
	# # Removed: evo_btn.text = "펫 진화 %d/%d" % [Enhance.evo_lv(gm), Enhance.EVO_GRADE.size()] + ("" if Enhance.evo_lv(gm) >= Enhance.EVO_GRADE.size() else " (펫 %s 등급 보유, 펫 조각 %s, 펫 먹이 %s)" % [_gname(Enhance.EVO_GRADE[Enhance.evo_lv(gm)]), NumFmt.korean(ec[0]), NumFmt.korean(ec[1])])
	# # Removed: evo_btn.text = "펫 진화 %d/%d" % [Enhance.evo_lv(gm), Enhance.EVO_GRADE.size()] + ("" if Enhance.evo_lv(gm) >= Enhance.EVO_GRADE.size() else "  [%s] · 조각 %s · 먹이 %s" % [_gname(Enhance.EVO_GRADE[Enhance.evo_lv(gm)]), NumFmt.korean(ec[0]), NumFmt.korean(ec[1])])   # Modified: C-24 — 글 줄임
	# var evn := Enhance.evo_lv(gm)   # Modified: C-42 — 긴 한 줄 → 두 줄
	# # Removed: evo_btn.text = "펫 진화 %d/%d" % [evn, Enhance.EVO_GRADE.size()] + ("" if evn >= Enhance.EVO_GRADE.size() else "\n조각 %s · 먹이 %s" % [NumFmt.korean(ec[0]), NumFmt.korean(ec[1])])
	# # Removed: evo_btn.text = "펫 진화 %d/%d" % [evn, Enhance.EVO_GRADE.size()] + ("" if evn >= Enhance.EVO_GRADE.size() else "\n ")   # Modified: C-298 — 둘째 줄은 그림으로 그림
	# evo_btn.text = "펫 진화 %d/%d" % [evn, Enhance.EVO_GRADE.size()] + ("" if evn >= Enhance.EVO_GRADE.size() else "   +%.1f%%\n " % ((pow(Enhance.EVO_MULT, Enhance.W[3]) - 1.0) * 100.0))   # Modified: C-366 — 얼마나 오르는지
	# if Enhance.evo_need(gm) >= 0:   # Added: C-241
		# evo_btn.text = "펫 진화 %d/%d\n%s 펫 필요" % [evn, Enhance.EVO_GRADE.size(), Codex.rarities[Enhance.evo_need(gm)]["name"]]
	# _hl(evo_btn, Enhance.evo_can(gm))
	# evo_btn.disabled = not Enhance.evo_can(gm)
	# _maxed(evo_btn, evn >= Enhance.EVO_GRADE.size())   # Added: C-252
	for si in range(Formulas.SYSTEM_COUNT):   # Modified: C-28
		if enh_labels[si].is_visible_in_tree() or enh_labels[si].text == "":
			# Removed: enh_labels[si].text = "x%s" % NumFmt.korean(Enhance.mult(gm, si)) if Enhance.mult(gm, si) >= 100.0 else "x%.2f" % Enhance.mult(gm, si)
			# Removed: enh_labels[si].text = "전투력 " + ("x%s" % NumFmt.korean(Enhance.mult(gm, si)) if Enhance.mult(gm, si) >= 100.0 else "x%.2f" % Enhance.mult(gm, si))   # Modified: C-61
			var esm := Enhance.shown_mult(gm, si)
			enh_labels[si].text = "전투력 " + ("x%s" % NumFmt.korean(esm) if esm >= 100.0 else "x%.2f" % esm)   # Modified: C-366 / C-61
			_chips(enh_chips[si], [1, 2].map(func(t): return [[_enh_icon(si, t)], floorf(Enhance.have(gm, si, t))]))
			for t in range(Enhance.TRACKS.size()):   # Modified: P-27
				var b: Button = enh_btns[si][t]
				var n := Enhance.lvl(gm, si, t)
				var done: bool = n >= Enhance.cap(gm, t)
				var can := Enhance.can_buy(gm, si, t)
				# Removed: b.text = "%s %d/%d\n%s" % [Enhance.TRACKS[t], n, Enhance.cap(gm, t), "최대" if done else NumFmt.korean(Enhance.cost(gm, si, t))]
				var more := ""   # Added: C-472 — 상한이 더 열리는데도 "최대"로 끝난 것처럼 보이던 것
				# Removed: if done and t == 0 and Enhance.cap(gm, 0) < Enhance.LV_CAP_MAX:
				var wtier: bool = Enhance.wait_tier(gm, si, t)   # Added: C-605
				if wtier:
					more = "승급 필요"
				elif done and t > 0 and Enhance.cap_stage(gm) > 0:
					more = Formulas.label(Enhance.cap_stage(gm)) + " 돌파"
				b.text = "%s %d/%d\n%s" % [Enhance.TRACKS[t], n, Enhance.cap(gm, t), more if more != "" else "최대" if done else NumFmt.korean(ceilf(Enhance.cost(gm, si, t)))]   # Modified: C-544 — 재료가 "36.5" 처럼 소수로 보이던 것
				# Removed: b.disabled = not can
				b.disabled = not can and not wtier   # Modified: C-605
				_maxed(b, done and more == "")   # Modified: C-472 / C-252
				(b.get_node("gain") as Label).text = "" if done else "+%.1f%%" % (Enhance.gain(gm, si, t) * 100.0)   # Added: C-61
				_tile_state(b, "", can, -1.0 if done else Enhance.have(gm, si, t) / Enhance.cost(gm, si, t))
			# Removed: enh_all[si].disabled = not Enhance.any(gm, si)
			# Removed: enh_all[si].disabled = not Enhance.any(gm, si)
			var get_mat: bool = not Enhance.any(gm, si) and Dungeons.can_run(gm, 1) and range(Enhance.TRACKS.size()).any(func(t): return Enhance.lvl(gm, si, t) < Enhance.cap(gm, t))   # Added: C-437 — 단추가 모두 꺼지기만 하고 재료를 어디서 얻는지 알 수 없던 것 → 던전 횟수가 남았으면 바로 보냄
			var swp574: bool = si in [1, 2] and not Enhance.any(gm, si) and Enhance.swap_gain(gm) >= 1.0   # Added: C-574
			# Removed: enh_all[si].text = "재료 얻기" if get_mat else "모두 강화"
			# Removed: enh_all[si].disabled = not get_mat and not Enhance.any(gm, si)
			enh_all[si].text = "재료 교환\n+%s" % NumFmt.korean(Enhance.swap_gain(gm)) if swp574 else "재료 얻기" if get_mat else "모두 강화"   # Modified: C-574
			enh_all[si].disabled = not get_mat and not swp574 and not Enhance.any(gm, si)
			var spare := [0, 0]   # Added: C-42 — [합성할 수 있는지, 분해할 수 있는지]
			for k in range(Formulas.GRADE_COUNT):
				var ex: int = int(gm.holdings[si][k]) - Formulas.STAR_COPIES[-1]
				spare[0] += int(ex >= Enhance.SYNTH_N and k < gm.pool_top())
				spare[1] += int(ex > 0)
			for q in range(2):
				enh_spare[si][q].disabled = spare[q] == 0
				if enh_spare[si][q].visible != (spare[q] > 0):   # Added: C-419 — 배치를 먼저 정한 뒤 이 줄이 켜져 다음 갱신까지 아래가 잘리던 것
					_refresh_stage.call_deferred()
				enh_spare[si][q].visible = spare[q] > 0   # Added: C-227 — 남는 장수가 없으면 늘 꺼진 단추 둘이 자리만 차지하던 것
			_hl(enh_all[si], Enhance.any(gm, si))
		# Removed: _seg_dot(enh_titles, si, Enhance.any(gm, si))
		_seg_dot(enh_titles, si, Enhance.mat_ready(gm, si))   # Modified: C-241 — 골드만 있으면 늘 떠 있던 것
	# Removed: for si in range(Formulas.SYSTEM_COUNT):
	# Removed: enh_labels[si].text = "x%.2f   조각 %s\n%s %s" % [Enhance.mult(gm, si), NumFmt.korean(gm.frag[si]), Enhance.MAT_NAMES[si], NumFmt.korean(gm.mats[si])]   # Modified: 카드형 두 줄
	# Removed: for t in range(4):
	# Removed: var b: Button = enh_btns[si][t]
	# Removed: var done: bool = Enhance.lvl(gm, si, t) >= Enhance.cap(gm, t)
	# Removed: b.text = "%s %d/%d" % [Enhance.TRACKS[t], Enhance.lvl(gm, si, t), Enhance.cap(gm, t)] + ("" if done else " (%s %s)" % [cur[t] if t < 2 else (Enhance.MAT_NAMES[si] if t == 2 else Enhance.COIN_NAMES[si]), NumFmt.korean(Enhance.cost(gm, si, t))])
	# Removed: b.disabled = not Enhance.can_buy(gm, si, t)


# ── 보유 탭 (장비·유물 등 이름 목록) ──
var owned_label: Label
var _owned_t := 0.0


func _build_owned() -> void:
	var sc := ScrollContainer.new()
	sc.name = "보유"
	tabs.add_child(sc)
	owned_label = Label.new()
	owned_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	owned_label.custom_minimum_size = Vector2(1100, 0)
	sc.add_child(owned_label)


# ── 도감 탭 (구역·월드 보스) ──
func _build_codex() -> void:
	var sc := ScrollContainer.new()
	sc.name = "도감"
	tabs.add_child(sc)
	var cvb := VBoxContainer.new()   # Added: 아이템 도감 요약 + 기존 구역 보스 도감
	sc.add_child(cvb)
	# Removed: item_codex_label = Label.new()
	# Removed: item_codex_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Removed: item_codex_label.custom_minimum_size = Vector2(1100, 0)
	# Removed: item_codex_label.add_theme_color_override("font_color", UiTheme.GOLD)
	# Removed: cvb.add_child(item_codex_label)
	item_codex_label = _bar(cvb)[1]   # Modified: C-312 — 작은 글 한 줄 → 업적 화면처럼 모은 만큼 차는 막대
	cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Added: C-81 — 월드 카드 오른쪽이 비던 것
	var ctr := HBoxContainer.new()   # Added: C-81 — 작은 숫자 줄 → 종류별 칸 (막대는 모은 비율, 누르면 그 화면)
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
	# var cgo := HBoxContainer.new()   # Added: 시스템별 아이템 목록(도감)으로 바로 가기 / Removed
	var cgo := HFlowContainer.new()   # Modified: HBox → HFlow (세로 화면 — 도감 바로 가기 버튼 6개가 화면 밖으로 잘리던 것)
	cvb.add_child(cgo)
	codex_btn = _btn(cgo, "", func():   # Added: 도감 달성 보상
		# Removed: var cg := Items.codex_claim(game)
		# Removed: if cg > 0.0:
			# Removed: battle_view.flash("도감 달성 보상  다이아 +%s" % NumFmt.korean(cg))
			# Removed: _sfx("enhance")
		# Removed: _refresh())
		_claim("도감 보상", func(): Items.codex_claim(game)))   # Modified: C-130 — 글 → 보상 창
	# Removed: codex_btn.custom_minimum_size = Vector2(300, 52)   # Added: C-81
	codex_btn.custom_minimum_size = Vector2(300, 52)   # Added: C-81
	codex_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Added: C-104 — 왼쪽에 치우쳐 있던 것
	for gs in Items.SYS:
		var gname: String = PlayerGame.SYSTEM_NAMES[gs]
		# Removed: _btn(cgo, "%s 도감 ▶" % gname, func(): _open_page(gname))
		var gb := _btn(cgo, "%s 도감 ▶" % gname, func(): _open_page(gname))
		if ResourceLoader.exists("res://assets/icons/sys_%d.png" % gs):   # Added: 종류 아이콘
			gb.icon = UiTheme.icon("res://assets/icons/sys_%d.png" % gs)   # Modified: 그래픽 개편
	# var wsr := HBoxContainer.new()   # Removed
	# Removed: var wsr := HFlowContainer.new()   # Modified: HBox → HFlow (세로 화면 720 — 넘치면 다음 줄로) /   # Added: 월드 지도 그림 줄 — 월드 10곳 하늘+보스 칸 (잠김은 어둡게, 지금 월드는 금 테두리)
	var wsr := GridContainer.new()   # Modified: C-41 — 작은 칸 10개 → 두 칸씩 큰 그림 카드 (아래가 비어 있던 것)
	mon_label = Label.new()   # Added: C-575
	mon_label.add_theme_font_size_override("font_size", 20)
	mon_label.add_theme_color_override("font_color", UiTheme.GOLD)
	cvb.add_child(mon_label)
	wsr.columns = 2
	wsr.add_theme_constant_override("h_separation", 4)   # Modified: HFlow 는 h_separation·v_separation
	wsr.add_theme_constant_override("v_separation", 4)
	cvb.add_child(wsr)
	for w in range(1, Formulas.WORLDS + 1):
		var wp := PanelContainer.new()
		# Removed: wp.tooltip_text = "월드 %d  %s" % [w, WorldData.world_name(w)]
		# Removed: wp.tooltip_text = "월드 %d  %s\n몬스터: %s" % [w, WorldData.world_name(w), " · ".join(BattleView.world_mons(w).map(func(m): return BattleView.MON_NAMES.get(m, m)))]   # Modified: 그 월드 몬스터 3종 이름도
		wp.tooltip_text = "월드 %d  %s\n몬스터: %s" % [w, WorldData.world_name(w), " · ".join(BattleView.world_mons(w).map(func(m): return BattleView.mon_name(m, w)))]   # Modified: 그 월드 몬스터 3종 이름도   # Modified: C-394
		wsr.add_child(wp)
		var wsk := TextureRect.new()
		# Removed: wsk.texture = load("res://assets/pixel/sky_%d.png" % w) / wsk.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# Removed: wsk.texture = UiTheme.backdrop(w)   # Modified: 그래픽 개편 — 매끈한 그림
		_late_bg(wsk, w)   # Modified: C-523
		wsk.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
		wsk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		# Removed: wsk.stretch_mode = TextureRect.STRETCH_SCALE
		wsk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED   # Modified: C-41
		wsk.clip_contents = true
		# Removed: wsk.custom_minimum_size = Vector2(104, 64)
		# Removed: wsk.custom_minimum_size = Vector2(0, 118)   # Modified: C-81   # Modified: C-41
		wsk.custom_minimum_size = Vector2(0, 126)   # Modified: C-267 — 아래가 조금 비던 것 / C-81 / C-41
		wp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wp.add_child(wsk)
		var wbo := TextureRect.new()
		# Removed: wbo.texture = load("res://assets/pixel/boss_%d.png" % w) / wbo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		wbo.texture = UiTheme.sprite("boss_%d" % w)   # Modified: 그래픽 개편 — 매끈한 그림
		wbo.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
		wbo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		wbo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		wbo.flip_h = true
		wbo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		# Removed: wbo.offset_top = 14
		wbo.offset_top = 6   # Modified: C-41
		# Removed: wbo.offset_left = 40
		# Removed: wbo.offset_left = 52   # Modified: 몬스터 3종(x 2~50)과 겹치지 않게 — 폭 넓은 보스(슬라임 킹 등)가 세 번째 몬스터를 가리던 것
		wbo.offset_left = 180   # Modified: C-41
		wsk.add_child(wbo)
		var wgl := Label.new()   # Added: G-20 — 칸 오른쪽 위에 그 월드의 소환 최고 등급 (글 목록 대신)
		wgl.text = Codex.rarities[Codex.rarity_of_grade(Formulas.max_grade(w))]["name"]
		wgl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		# Removed: wgl.position = Vector2(50, 0)
		wgl.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)   # Modified: C-41
		wgl.offset_right = -8
		# Removed: wgl.size = Vector2(50, 20)
		pass
		# Removed: wgl.add_theme_color_override("font_color", UiTheme.GOLD)
		wgl.add_theme_color_override("font_color", Codex.rarities[Codex.rarity_of_grade(Formulas.max_grade(w))]["color"].lightened(0.3))   # Modified: C-279 — 등급마다 다른 화면과 같은 색
		wgl.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.08))
		# Removed: wgl.add_theme_constant_override("outline_size", 5)
		wgl.add_theme_constant_override("outline_size", 9)   # Modified: C-279 — 밝은 하늘에서도 읽히게
		wgl.add_theme_font_size_override("font_size", 18)
		wsk.add_child(wgl)
		var wnl := Label.new()
		# Removed: wnl.text = str(w)
		wnl.text = "%d  %s" % [w, WorldData.world_name(w)]   # Modified: C-41
		# Removed: wnl.position = Vector2(4, 0)
		wnl.position = Vector2(8, 2)   # Modified: C-41
		wnl.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.08))
		# Removed: wnl.add_theme_constant_override("outline_size", 5)
		wnl.add_theme_constant_override("outline_size", 9)   # Modified: C-279
		wnl.add_theme_font_size_override("font_size", 18)
		wsk.add_child(wnl)
		wp.set_meta("title", wnl)   # Added: C-410
		var wmr := HBoxContainer.new()   # Added: 그 월드 몬스터 3종 (하늘 칸 왼쪽 아래, 용사 쪽을 보게 좌우 반전)
		wmr.add_theme_constant_override("separation", 0)
		# Removed: wmr.position = Vector2(2, 38)
		wmr.position = Vector2(6, 58)   # Modified: C-81   # Modified: C-41
		wsk.add_child(wmr)
		for mn in BattleView.world_mons(w):
			var wmt := TextureRect.new()
			# Removed: wmt.texture = load("res://assets/pixel/mon_%s_%d.png" % [mn, w]) / wmt.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			wmt.texture = UiTheme.sprite("mon_%s_%d" % [mn, w])   # Modified: 그래픽 개편 — 매끈한 그림
			wmt.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
			wmt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			wmt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			wmt.flip_h = true
			# Removed: wmt.custom_minimum_size = Vector2(16, 22)
			wmt.custom_minimum_size = Vector2(54, 54)   # Modified: C-81   # Modified: C-41
			# Removed: wmt.tooltip_text = BattleView.MON_NAMES.get(mn, mn)   # Added: 마우스를 올리면 몬스터 이름
			wmt.tooltip_text = BattleView.mon_name(mn, w)   # Added: 마우스를 올리면 몬스터 이름   # Modified: C-394
			wmt.set_meta("mon", mn)   # Added: 잠김 여부에 따라 툴팁을 다시 쓰려고 몬스터 키 보관
			wmt.mouse_filter = Control.MOUSE_FILTER_PASS   # Added: 툴팁이 뜨게 (칸 툴팁은 그 밖 영역에서)
			wmr.add_child(wmt)
		var wmb := ProgressBar.new()   # Added: C-578 — 몬스터 도감이 얼마나 찼는지 (월드를 하나씩 열어 봐야 알던 것)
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
		var wgo := Button.new()   # Added: C-334 — 누르면 큰 그림과 몬스터 이름 (이름이 마우스 설명글에만 있던 것)
		wgo.flat = true
		wgo.focus_mode = Control.FOCUS_NONE
		wgo.pressed.connect(_world_view.bind(w))
		wp.add_child(wgo)
		wp.set_meta("go", wgo)
		world_cells.append(wp)
	codex_label = Label.new()
	codex_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	codex_label.custom_minimum_size = Vector2(1100, 0)
	# sc.add_child(codex_label)   # Removed: 아래 VBox 안으로
	cvb.add_child(codex_label)
	codex_label.visible = false   # Added: C-160 — 맨 아래 덩그러니 남던 글


# ── 리포트 탭 ──
func _build_report() -> void:
	var v := VBoxContainer.new()
	v.name = "리포트"
	tabs.add_child(v)
	report_label = Label.new()
	report_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# v.add_child(report_label)   # Removed: G-24 — 글 덩어리 → 머리 + 항목 표 (원문은 숨겨 보관)
	report_pic = Control.new()   # Added: C-104 — 숫자뿐이던 기록 화면에 내 용사와 동료·펫
	report_pic.custom_minimum_size.y = 260
	report_pic.set_meta("small", 200)   # Added: C-146
	# Removed: report_pic.set_meta("big", 360)
	report_pic.set_meta("big", 520)   # Modified: C-160 — 아래가 비던 것
	banner_pics.append(report_pic)
	report_pic.clip_contents = true
	report_pic.draw.connect(func():
		_team_draw(report_pic, report_pic.size)
		report_pic.draw_rect(Rect2(Vector2.ONE, report_pic.size - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # Added: C-277
		_pic_text(report_pic, Vector2(16, 36), Formulas.label(game.g), 28, UiTheme.GOLD)
		_pic_text(report_pic, Vector2(16, 64), "전투력 %s" % NumFmt.cp(game.cp() * game.ad_buff()), 20, UiTheme.TEXT))   # Modified: C-113 — NumFmt.cp
	v.add_child(report_pic)
	var rpc := _card(v)   # Added: G-24 — 장르 공통 기록 화면: 큰 결과 + "항목 | 값" 표
	report_head = Label.new()
	report_head.add_theme_font_size_override("font_size", 22)
	report_head.add_theme_color_override("font_color", UiTheme.GOLD)
	rpc.add_child(report_head)
	report_grid = GridContainer.new()
	# Removed: report_grid.columns = 2
	report_grid.columns = 3   # Modified: C-48 — 표 열한 줄 → 그림 칸
	# Removed: report_grid.add_theme_constant_override("h_separation", 12)
	report_grid.add_theme_constant_override("h_separation", 8)
	report_grid.add_theme_constant_override("v_separation", 8)
	rpc.add_child(report_grid)
	report_label.visible = false
	rpc.add_child(report_label)
	var rb := HBoxContainer.new()
	v.add_child(rb)
	# Removed: _btn(rb, "공유 이미지 저장 (1200x675)", func(): save_card())
	_btn(rb, "공유 이미지 저장", func(): save_card()).size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Modified: C-48, C-146
	card_msg = Label.new()
	rb.add_child(card_msg)
	card_msg.visible = false   # Added: C-369 — 빈 줄이 자리를 차지하던 것 (알림은 화면 이름 옆)


func _left_shade(ci: CanvasItem, sz: Vector2, w := 340.0) -> void:   # Added: C-310 — 배너 왼쪽 글자 뒤를 어둡게 (밝은 벚꽃 위의 금색 글이 안 읽히던 것)
	var a := Color(0.04, 0.05, 0.16, 0.75)
	ci.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, sz.y), Vector2(0, sz.y)]), PackedColorArray([a, Color(a, 0.0), Color(a, 0.0), a]))


func _pic_text(ci: CanvasItem, at: Vector2, t: String, fs: int, col: Color) -> void:   # Added: C-104 — 테두리 있는 글
	var ft := get_theme_default_font()
	ci.draw_string_outline(ft, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(6, fs / 4), Color(0.03, 0.03, 0.1, col.a))   # Modified: C-147 — 글이 옅어지면 테두리도
	ci.draw_string(ft, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _ev_draw(ci: CanvasItem, sz: Vector2, art: String) -> void:   # Added: C-158 — 룰렛은 돌고, 주사위는 튀고, 빙고는 흔들림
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
	# Removed: _mid_text(ci, sz.y - 10.0, sz.x, "%s  %d회" % [["룰렛", "주사위", "빙고"][k], left], 19, UiTheme.GOLD if left > 0 else UiTheme.TEXT_DIM)
	_mid_text(ci, sz.y - 10.0, sz.x, ["룰렛", "주사위", "빙고"][k] + "  " + _left_text("%d회", left), 19, UiTheme.GOLD if left > 0 else UiTheme.TEXT_DIM)   # Modified: C-293 — 다 쓰면 "0회" → 내일 다시


func _next_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-158 — 월드 이벤트가 없을 때: 다음 월드 예고 (그림자 몬스터, 미션 보상 합, 남은 길)
	var w := clampi(maxi(game.wopen_world, 1) + 1, 2, Formulas.WORLDS)
	var bg := UiTheme.backdrop(w)
	var kept := [bg]
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.85), bs), false, Color(0.45, 0.45, 0.62))
	var x := sz.x - 8.0
	for m in ["boss_%d" % w] + BattleView.world_mons(w).map(func(q): return "mon_%s_%d" % [q, w]):
		var tx := UiTheme.sprite(m)
		kept.append(tx)
		var h := (0.72 if m.begins_with("boss") else 0.36) * sz.y
		var mw := h * tx.get_width() / tx.get_height()
		x -= mw
		if x > sz.x * 0.2:
			ci.draw_texture_rect(tx, Rect2(x, sz.y - h - 40.0, -mw, h), false, Color(0.04, 0.04, 0.12, 0.92))
	var gem := UiTheme.icon("res://assets/icons/cur_gem.png", 30)
	kept.append(gem)
	ci.set_meta("kept", kept)
	var big := sz.y > 140.0   # 반쪽 화면에서는 글을 당겨 막대와 겹치지 않게
	_pic_text(ci, Vector2(16, 34 if big else 26), "%d-1 개방" % w, 20 if big else 17, UiTheme.TEXT)   # Modified: C-573 — "열림" → 다른 화면과 같은 "개방"
	_pic_text(ci, Vector2(16, 76 if big else 58), WorldData.world_name(w), 32 if big else 25, UiTheme.GOLD)
	if big:
		var sum := 0.0
		for m in WorldOpen.MISSIONS:
			sum += m[1]
		ci.draw_texture_rect(gem, Rect2(Vector2(16, 92), gem.get_size()), false)
		_pic_text(ci, Vector2(22 + gem.get_width(), 116), NumFmt.korean(sum), 22, Color.WHITE)
	_draw_bar(ci, Rect2(14, sz.y - 30.0, sz.x - 28.0, 20), game.max_g, (w - 1) * Formulas.STAGES)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # Added: C-277 — 다른 배너와 같은 금색 테두리


func _draw_bar(ci: CanvasItem, r: Rect2, a: float, b: float, txt := "") -> void:   # Modified: C-399 — txt: 막대 글을 바꿀 때 /   # Added: C-158 — 배너 위 진행 막대
	ci.draw_style_box(UiTheme.box(Color(0.03, 0.03, 0.1, 0.9), Color(0, 0, 0, 0), 9), r)
	var f := r
	f.size.x = maxf(r.size.y, r.size.x * clampf(a / b, 0.0, 1.0))
	if a > 0.0:   # Added: C-248 — 0인데 조금 찬 것처럼 보이던 것
		# Removed: ci.draw_style_box(UiTheme.box(UiTheme.GOLD.darkened(0.08), Color(0, 0, 0, 0), 9), f)
		ci.draw_style_box(UiTheme.box(UiTheme.BAR, Color(0, 0, 0, 0), 9), f)   # Modified: C-367 — 다른 진행 막대와 같은 색 (흰 숫자가 흐리던 것)
	# Removed: var t := "%d / %d" % [int(a), int(b)]
	var t := txt if txt != "" else "%d / %d" % [int(a), int(b)]   # Modified: C-399
	_pic_text(ci, r.position + Vector2((r.size.x - get_theme_default_font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x) / 2.0, r.size.y - 4.0), t, 16, Color.WHITE)


func _growth_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-158 — 성장 패스 배너: 승급 단, 용사, 다음 보상까지
	var bg := UiTheme.backdrop(2)
	ci.set_meta("bg", bg)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.75), bs), false, Color(0.8, 0.75, 0.95))
	battle_view.draw_hero(ci, Vector2(sz.x - 120.0, sz.y - 38.0), minf(0.95, sz.y / 190.0), game.owned)
	var big := sz.y > 140.0
	_left_shade(ci, sz)   # Added: C-310
	_pic_text(ci, Vector2(16, 34 if big else 26), "성장 패스", 20 if big else 17, UiTheme.TEXT)
	_pic_text(ci, Vector2(16, 74 if big else 58), "승급 %d단" % game.tier, 34 if big else 25, UiTheme.GOLD)
	for rw in Passes.rows("성장"):
		if game.tier < rw["req"]:
			_draw_bar(ci, Rect2(14, sz.y - 30.0, sz.x - 28.0, 20), game.tier, rw["req"])
			break
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # Added: C-277 — 다른 배너와 같은 금색 테두리


func _sevent_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-536 — 시즌 이벤트 띠: 시즌 배경 앞의 용사
	var bg: Texture2D = load("res://assets/art/season_%d.jpg" % (game.season_idx % Passes.THEMES.size()))
	ci.set_meta("bg", bg)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.75), bs), false)
	battle_view.draw_hero(ci, Vector2(sz.x - 120.0, sz.y - 14.0), minf(0.95, sz.y / 180.0), game.owned)
	_left_shade(ci, sz)
	_pic_text(ci, Vector2(16, 36), "시즌 이벤트  ·  %d일 남음" % maxi(WorldOpen.DAYS - (game.day - game.wopen_day), 0), 20, UiTheme.TEXT)
	_pic_text(ci, Vector2(16, 78), Passes.theme(game.season_idx), 32, UiTheme.GOLD)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _wopen_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-105 — 월드 오픈 이벤트 띠: 배경 앞 몬스터와 보스, 이름, 남은 날
	if game.wopen_season > 0:   # Added: C-536
		_sevent_draw(ci, sz)
		return
	var w := clampi(game.wopen_world, 1, Formulas.WORLDS)
	var bg := UiTheme.backdrop(w)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.85), bs), false, Color(0.85, 0.85, 0.92))
	var x := sz.x - 8.0
	for m in ["boss_%d" % w] + BattleView.world_mons(w).map(func(q): return "mon_%s_%d" % [q, w]):
		var t := UiTheme.sprite(m)
		# Removed: var h := (150.0 if m.begins_with("boss") else 76.0) * minf(1.0, sz.y / 170.0)   # Modified: C-132
		var h := (150.0 if m.begins_with("boss") else 76.0) * minf(1.5, sz.y / 170.0)   # Modified: C-299 — 그림이 커지면 몬스터도 크게
		var mw := h * t.get_width() / t.get_height()
		x -= mw
		ci.draw_texture_rect(t, Rect2(x, sz.y - h - 8.0, -mw, h), false)   # 너비가 음수면 좌우 반전 (왼쪽을 봄)
	# Removed: _pic_text(ci, Vector2(16, 40), "월드 %d 오픈" % w, 20, UiTheme.TEXT)
	_left_shade(ci, sz)   # Added: C-310
	_pic_text(ci, Vector2(16, 36), "%s  ·  %d일 남음" % ["월드 %d 오픈" % w if w > 1 else "신규 용사 이벤트", maxi(WorldOpen.DAYS - (game.day - game.wopen_day), 0)], 20, UiTheme.TEXT)   # Modified: C-535 / C-132
	_pic_text(ci, Vector2(16, 78), WorldData.world_name(w), 32, UiTheme.GOLD)
	# Removed: _pic_text(ci, Vector2(16, 108), "%d일 남음" % maxi(WorldOpen.DAYS - (game.day - game.wopen_day), 0), 18, UiTheme.TEXT)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # Added: C-277 — 다른 배너와 같은 금색 테두리


func _season_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-111 — 시즌 패스 배너: 시즌 배경 앞의 용사, 이름, 남은 날
	var bg: Texture2D = load("res://assets/art/season_%d.jpg" % (game.season_idx % Passes.THEMES.size()))
	ci.set_meta("bg", bg)   # 그림을 놓으면 화면에 나오기 전에 풀려 하얗게 보임
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.75), bs), false)
	# Removed: battle_view.draw_hero(ci, Vector2(sz.x - 120.0, sz.y - 12.0), 1.0, game.owned)
	# Removed: _pic_text(ci, Vector2(16, 36), "시즌 %d" % (game.season_idx + 1), 20, UiTheme.TEXT)
	# Removed: battle_view.draw_hero(ci, Vector2(sz.x - 120.0, sz.y - 12.0), minf(1.0, sz.y / 180.0), game.owned)   # Modified: C-132 — 낮은 배너
	battle_view.draw_hero(ci, Vector2(sz.x - 120.0, sz.y - 38.0), minf(0.95, sz.y / 190.0), game.owned)   # Modified: C-399 — 막대 위에 섬
	_left_shade(ci, sz)   # Added: C-310
	# Removed: _pic_text(ci, Vector2(16, 36), "시즌 %d  ·  %d일 남음" % [game.season_idx + 1, Passes.SEASON_DAYS - (game.day - 1) % Passes.SEASON_DAYS], 20, UiTheme.TEXT)
	# Removed: _pic_text(ci, Vector2(16, 76), Passes.theme(game.season_idx), 34, UiTheme.GOLD)
	var big := sz.y > 140.0   # Modified: C-399 — 성장 패스 배너와 같은 크기와 자리
	_pic_text(ci, Vector2(16, 34 if big else 26), "시즌 %d  ·  %d일 남음" % [game.season_idx + 1, Passes.SEASON_DAYS - (game.day - 1) % Passes.SEASON_DAYS], 20 if big else 17, UiTheme.TEXT)
	_pic_text(ci, Vector2(16, 74 if big else 58), Passes.theme(game.season_idx), 34 if big else 25, UiTheme.GOLD)
	var pst := Passes.season_step(game)
	_draw_bar(ci, Rect2(14, sz.y - 30.0, sz.x - 28.0, 20), pst[1], pst[2], "%d단계   %d / %d" % pst if pst[0] < 30 else "30단계")
	# Removed: _pic_text(ci, Vector2(16, sz.y - 18), "%d일 남음" % (Passes.SEASON_DAYS - (game.day - 1) % Passes.SEASON_DAYS), 18, UiTheme.TEXT)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # Added: C-277 — 다른 배너와 같은 금색 테두리


func _doll_place(box: Control) -> void:   # Added: C-134 — 착용 칸 자리: 낮으면 한 줄, 높으면 양옆 세 칸씩
	var big := box.size.y > 200.0
	var n := eq_slots.size()
	var w := 124.0 if big else (box.size.x - 4.0 * (n - 1)) / maxi(n, 1)
	for k in range(n):
		var b: Button = eq_slots[k]
		b.size = Vector2(w, 154.0)   # Modified: C-457 (138)
		b.position = Vector2(12.0 if k < 3 else box.size.x - w - 12.0, 10.0 + (k % 3) * 158.0) if big else Vector2(k * (w + 4.0), 0.0)
	box.queue_redraw()


func _doll_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-134
	if sz.y <= 200.0:
		return
	# Removed: var bg := UiTheme.backdrop(game.pool_world())
	# Removed: ci.set_meta("bg", bg)
	# Removed: var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	# Removed: ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.55, 0.55, 0.7))
	# Removed: var foot := Vector2(sz.x / 2.0, sz.y - 40.0)
	# Removed: ci.draw_set_transform(foot, 0.0, Vector2(1.0, 0.25))
	# Removed: ci.draw_circle(Vector2.ZERO, 120.0, Color(1.0, 0.85, 0.4, 0.22))
	# Removed: ci.draw_arc(Vector2.ZERO, 120.0, 0.0, TAU, 48, Color(1.0, 0.85, 0.4, 0.8), 4.0)
	# Removed: ci.draw_set_transform(Vector2.ZERO)
	# Removed: battle_view.draw_hero(ci, foot, 2.3, game.owned)
	# Removed: ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)
	_stage_draw(ci, sz, sz.x / 2.0, 2.3)   # Modified: C-135 — 스킬·유물 화면과 함께 씀


# Removed: func _stage_draw(ci: CanvasItem, sz: Vector2, x: float, k: float) -> void:   # Added: C-135 — 월드 배경, 금빛 발판, 그 위의 용사
func _stage_draw(ci: CanvasItem, sz: Vector2, x: float, k: float, world := 0) -> void:   # Modified: C-167 — world: 0 이면 지금 소환 월드   # Added: C-135 — 월드 배경, 금빛 발판, 그 위의 용사
	# Removed: var bg := UiTheme.backdrop(game.pool_world())
	var bg := UiTheme.backdrop(world if world > 0 else game.pool_world())   # Modified: C-167
	ci.set_meta("bg", bg)
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.55, 0.55, 0.7))
	var foot := Vector2(x, sz.y - 17.0 * k)
	# Removed: ci.draw_set_transform(foot, 0.0, Vector2(1.0, 0.25))
	# Removed: ci.draw_circle(Vector2.ZERO, 52.0 * k, Color(1.0, 0.85, 0.4, 0.22))
	# Removed: ci.draw_arc(Vector2.ZERO, 52.0 * k, 0.0, TAU, 48, Color(1.0, 0.85, 0.4, 0.8), 4.0)
	# Removed: ci.draw_set_transform(Vector2.ZERO)
	_disc(ci, foot, Vector2(52.0, 13.0) * k, Color(1.0, 0.85, 0.4, 0.22), Color(1.0, 0.85, 0.4, 0.8))   # Modified: C-285
	battle_view.draw_hero(ci, foot, k, game.owned)
	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)


func _skill_place(box: Control) -> void:   # Added: C-135 — 장착 스킬 칸 자리
	var x0 := 214.0 if box.size.y > 200.0 else 0.0
	var n := sk_slots.size()
	var w := (box.size.x - x0 - (12.0 if x0 > 0.0 else 0.0) - 6.0 * (n - 1)) / maxi(n, 1)
	for k in range(n):
		sk_slots[k].size = Vector2(w, 154.0)
		sk_slots[k].position = Vector2(x0 + k * (w + 6.0), (box.size.y - 154.0) / 2.0)
	box.queue_redraw()


func _relic_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-135
	if sz.y < 100.0:
		return
	# Removed: _stage_draw(ci, sz, sz.x / 2.0, 1.5)
	var low := sz.y < 200.0   # Added: C-167 — 기본 크기: 한 줄로
	# Removed: _stage_draw(ci, sz, sz.x / 2.0, (0.75 if game.owned.get("mount", false) else 1.0) if low else 1.5)   # Modified: C-167
	_stage_draw(ci, sz, sz.x / 2.0, 1.0 if low else 1.5)   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
	var own := Codex.list(4).filter(func(x): return Codex.copies(game, x["id"]) > 0)
	own.sort_custom(func(a, b): return [a["rarity"], Codex.lv(game, a["id"])] > [b["rarity"], Codex.lv(game, b["id"])])
	own += Codex.list(4).filter(func(x): return Codex.copies(game, x["id"]) == 0)   # Added: C-167 — 모자란 자리는 아직 없는 유물의 그림자
	var kept: Array = []   # 그림이 그려질 때까지 붙잡아 둠
	for i in range(mini(own.size(), 6)):
		var side := -1.0 if i % 2 == 0 else 1.0
		var r := i / 2
		# Removed: var at := Vector2(sz.x / 2.0 + side * (118.0 + r * 66.0), [150.0, 82.0, 176.0][r])
		var at := Vector2(sz.x / 2.0 + side * (108.0 + r * 78.0), sz.y * 0.52) if low else Vector2(sz.x / 2.0 + side * (118.0 + r * 66.0), [150.0, 82.0, 176.0][r])   # Modified: C-167
		var has := Codex.copies(game, own[i]["id"]) > 0
		var col := Codex.color(own[i]["id"])
		for g in range(4):
			# Removed: ci.draw_circle(at, 52.0 - g * 9.0, Color(col.r, col.g, col.b, 0.13))
			ci.draw_circle(at, 52.0 - g * 9.0, Color(col.r, col.g, col.b, 0.13 if has else 0.0))   # Modified: C-167
		var t := UiTheme.icon(Codex.icon(own[i]["id"]), 78)
		kept.append(t)
		# Removed: ci.draw_texture(t, at - t.get_size() / 2.0)
		ci.draw_texture(t, at - t.get_size() / 2.0, Color.WHITE if has else Color(0.1, 0.12, 0.24, 0.85))   # Modified: C-167
	ci.set_meta("kept", kept)


# Removed: P-25 — 길드 없앰 (길드원이 모두 가짜이고 할 일이 단추 누르기뿐이라)
# func _guild_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-133 — 길드 배너: 성 앞에 선 길드원과 용사, 이름, 효과
# 	var bg := UiTheme.backdrop(1)
# 	ci.set_meta("bg", bg)
# 	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
# 	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.8), bs), false, Color(0.75, 0.75, 0.9))
# 	# Removed: var u := sz.y / 170.0
# 	var u := minf(sz.y / 170.0, sz.x / 420.0)   # Modified: C-160 — 큰 그림에서 길드원이 밖으로 나가지 않게
# 	for k in range(4):
# 		# Removed: var t := UiTheme.icon(Companions.illust(game, _bot_id(k)), roundi(118.0 * u))
# 		var t := UiTheme.icon(_bot_pic(k), roundi(118.0 * u))   # Modified: C-349
# 		ci.draw_texture(t, Vector2(sz.x - (330.0 - k * 58.0) * u - 30.0 - t.get_width() / 2.0, sz.y - 10.0 * u - t.get_height()))
# 	# Removed: battle_view.draw_hero(ci, Vector2(sz.x - 62.0 * u - 14.0, sz.y - 8.0 * u), u, game.owned)
# 	var foot := game.owned.duplicate()   # Modified: C-292 — 탈것 때문에 길드원보다 작던 용사 → 걸어서 섬
# 	# Removed: foot["mount"] = false
# 	battle_view.draw_hero(ci, Vector2(sz.x - 62.0 * u - 14.0, sz.y - 8.0 * u), u * 1.2, foot)
# 	if not Guild.is_open(game):   # Added: C-160
# 		ci.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.03, 0.03, 0.12, 0.6))
# 		_pic_text(ci, Vector2(16, 44), "길드", 32, UiTheme.GOLD)
# 		_pic_text(ci, Vector2(16, 76), "%s 개방" % Formulas.label(Guild.OPEN_STAGE), 18, UiTheme.TEXT)
# 		ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # Added: C-277 — 다른 배너와 같은 금색 테두리
# 		return
# 	# Removed: _pic_text(ci, Vector2(16, 44), Guild.NAME, 32, UiTheme.GOLD)
# 	var ty := minf(76.0, sz.y - 14.0)   # Added: C-281 — 반쪽 화면에서 아래 글이 테두리에 닿던 것
# 	_pic_text(ci, Vector2(16, ty - 32.0), Guild.NAME, 32, UiTheme.GOLD)   # Modified: C-281
# 	# Removed: _pic_text(ci, Vector2(16, 76), "Lv %d  ·  전투력 +%d%%" % [Guild.lv(game), roundi((Guild.cp_mult(game) - 1.0) * 100.0)], 18, UiTheme.TEXT)
# 	# Removed: _pic_text(ci, Vector2(16, ty), "Lv %d  ·  전투력 +%d%%" % [Guild.lv(game), roundi((Guild.cp_mult(game) - 1.0) * 100.0)], 18, UiTheme.TEXT)   # Modified: C-281
# 	# Removed: _pic_text(ci, Vector2(16, ty), "Lv %d   전투력 +%d%%" % [Guild.lv(game), roundi((Guild.cp_mult(game) - 1.0) * 100.0)], 18, UiTheme.TEXT)   # Modified: C-292 / C-281
# 	var gup := roundi((Guild.cp_mult(game) - 1.0) * 100.0)   # Added: C-349 — 레벨 1 에서 "전투력 +0%" 가 붙던 것
# 	_pic_text(ci, Vector2(16, ty), "Lv %d" % Guild.lv(game) + ("   전투력 +%d%%" % gup if gup > 0 else ""), 18, UiTheme.TEXT)   # Modified: C-349
# 	ci.draw_rect(Rect2(Vector2.ONE, sz - Vector2(2, 2)), UiTheme.GOLD, false, 2.0)   # Added: C-277 — 다른 배너와 같은 금색 테두리


func _chip_lit(b: Button, on: bool) -> void:   # Added: C-199 — 전투 화면 칩: 켜져 있으면 금색 테두리와 글자
	if int(b.get_meta("lit", -1)) == int(on):
		return
	b.set_meta("lit", int(on))
	UiTheme.overlay(b, false)
	if on:
		for st in ["normal", "hover", "pressed"]:
			var sb := UiTheme.box(Color(0.32, 0.2, 0.03, 0.85), UiTheme.GOLD, 12, 2)
			sb.set_content_margin_all(6)
			b.add_theme_stylebox_override(st, sb)
	for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(cn, UiTheme.GOLD if on else Color.WHITE)


func _dot_on(b: Control, on: bool) -> void:   # Added: C-111 — 단추 오른쪽 위 빨간 점 (글자 "▲" 대신)
	var d := b.get_node_or_null("dot") as Panel
	if d == null:
		if not on:
			return
		d = mail_dot.duplicate()
		d.name = "dot"
		b.add_child(d)
	# Removed: d.position = Vector2(b.size.x - 13.0, 1.0)
	var ds := mail_dot.size   # Modified: C-158 — 단추 크기가 정해지기 전에 재면 가운데로 밀림 → 오른쪽 위에 고정
	d.anchor_left = 1.0
	d.anchor_right = 1.0
	d.anchor_top = 0.0
	d.anchor_bottom = 0.0
	d.offset_left = -13.0
	d.offset_right = ds.x - 13.0
	d.offset_top = 1.0
	d.offset_bottom = 1.0 + ds.y
	d.visible = on


func _team_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-104 — 배경 앞에 선 동료·용사·펫 (리포트, 공유 이미지)
	var bg := UiTheme.backdrop(game.pool_world())
	var bs := bg.get_size() * maxf(sz.x / bg.get_width(), sz.y / bg.get_height())
	ci.draw_texture_rect(bg, Rect2((sz - bs) * Vector2(0.5, 0.85), bs), false, Color(0.78, 0.78, 0.88))
	# Removed: var u := sz.y / 260.0
	var team: Array = Companions.party(game) + ["hero"]
	var pet := Codex.pet(game)
	if pet != "":
		team.append("pet")
	# Removed: var u := minf(sz.y / 260.0, sz.x / (team.size() * 112.0 + 30.0))   # Modified: C-146 — 세로로 긴 그림에서 양 끝이 잘리지 않게
	var u := minf(sz.y / (200.0 if sz.x > sz.y * 4.5 else 260.0), sz.x / (team.size() * 112.0 + 30.0))   # Modified: C-310 — 낮은 배너에서 사람이 너무 작던 것 / C-146 — 세로로 긴 그림에서 양 끝이 잘리지 않게
	for k in range(team.size()):
		var foot := Vector2(sz.x * 0.5 + (k - (team.size() - 1) / 2.0) * 112.0 * u, sz.y - 20.0 * u)
		ci.draw_set_transform(foot, 0.0, Vector2(1.0, 0.25))
		ci.draw_circle(Vector2.ZERO, 46.0 * u, Color(0, 0, 0, 0.35))
		ci.draw_set_transform(Vector2.ZERO)
		if team[k] == "hero":
			battle_view.draw_hero(ci, foot, 1.25 * u, game.owned)
			continue
		var h := (96.0 if team[k] == "pet" else 158.0) * u
		var t := UiTheme.icon(Codex.icon(pet) if team[k] == "pet" else Companions.illust(game, team[k]), roundi(h))
		var w := h * t.get_width() / t.get_height()
		ci.draw_texture_rect(t, Rect2(foot - Vector2(w / 2.0, h), Vector2(w, h)), false)


func _card_draw(ci: CanvasItem) -> void:   # Added: C-104 — 공유 이미지 1200x675
	_team_draw(ci, Vector2(1200, 520))
	_pic_text(ci, Vector2(40, 72), "돈무한 용사 키우기", 44, UiTheme.GOLD)   # Modified: 게임 이름 확정 (2026-12-26)
	ci.draw_rect(Rect2(0, 520, 1200, 155), Color("141a3c"))
	ci.draw_rect(Rect2(0, 518, 1200, 4), UiTheme.GOLD)
	var cells := [["최고 기록", Formulas.label(game.best)], ["전투력", NumFmt.cp(game.cp() * game.ad_buff())], ["소환", "%s회" % NumFmt.korean(game.total_pulls)], ["패키지 정가", "₩" + NumFmt.korean(game.spent_total)], ["실제 결제", "0원"]]   # Modified: C-113 — NumFmt.cp
	for k in range(cells.size()):
		_pic_text(ci, Vector2(40 + k * 232, 570), cells[k][0], 24, UiTheme.TEXT_DIM)
		_pic_text(ci, Vector2(40 + k * 232, 624), cells[k][1], 38, UiTheme.TEXT)


# Added: 리포트 첫 장 공유 이미지 (16 문서 2.2). user://report_card.png 로 저장하고 클립보드에 경로 복사. 실제 결제·외부 링크 없음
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
	# Removed: lb.text = "\n".join(game.card_lines())
	lb.visible = false   # Modified: C-104 — 회색 바탕의 글 다섯 줄 → 내 용사 그림
	var pic := Control.new()
	pic.size = Vector2(1200, 675)
	pic.draw.connect(func(): _card_draw(pic))
	vp.add_child(pic)
	vp.add_child(lb)
	add_child(vp)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	# Removed: var path := ProjectSettings.globalize_path("user://report_card.png")
	# Removed: var ok := img != null and img.save_png(path) == OK
	var fn := "돈무한용사_%d일차.png" % game.day   # Modified: C-607 — 게임 안쪽 폴더라 휴대폰에서 찾을 수 없던 것 → 사진 폴더, 못 쓰면 예전 자리
	var in_pic := img != null and img.save_png(OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join(fn)) == OK
	var ok := in_pic or (img != null and img.save_png("user://" + fn) == OK)
	vp.queue_free()
	# Removed: DisplayServer.clipboard_set(path)
	# Removed: card_msg.text = "저장했습니다: %s" % path if ok else "저장에 실패했습니다."
	# Removed: battle_view.on_hidden_flash.call("저장했습니다 (경로 복사됨)" if ok else "저장에 실패했습니다")   # Modified: C-369
	battle_view.on_hidden_flash.call("사진 폴더에 저장했습니다" if in_pic else "저장했습니다" if ok else "저장에 실패했습니다")   # Modified: C-607
	# Removed: card_msg.text = "저장했습니다 (경로 복사됨)" if ok else "저장에 실패했습니다."   # Modified: C-104 — 긴 경로가 화면 밖으로 나가던 것


# ── 설정 탭 ──
func _switch(parent: Node, txt: String, on: bool, f: Callable) -> CheckButton:   # Added: C-153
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


func _profile_draw(ci: CanvasItem, sz: Vector2) -> void:   # Added: C-153 — 설정 맨 위: 월드 배경, 용사, 이름·VIP
	# Removed: _stage_draw(ci, sz, 118.0, 1.0 if game.owned.get("mount", false) else 1.35)
	_stage_draw(ci, sz, 118.0, 1.35)   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
	_pic_text(ci, Vector2(232, 76), game.nick, 34, Color.WHITE)
	# Removed: _pic_text(ci, Vector2(232, 116), "Lv.%d   VIP %d" % [game.hero_level()[0], game.vip_level()], 24, UiTheme.GOLD)
	_pic_text(ci, Vector2(232, 116), "Lv.%d%s" % [game.hero_level()[0], "   VIP %d" % game.vip_level() if game.vip_level() > 0 else ""], 24, UiTheme.GOLD)   # Modified: C-217 — VIP 0 은 숨김
	_pic_text(ci, Vector2(232, 148), "%d일차" % game.day, 20, Color(0.85, 0.9, 1.0))


func _build_settings() -> void:
	_load_vol()   # Added: 음량 막대가 저장된 값으로 시작하도록 (설정 화면이 BGM 시작보다 먼저 만들어짐)
	var v := VBoxContainer.new()
	v.name = "설정"
	tabs.add_child(v)
	# Removed: _btn(v, "쿠폰 입력", _coupon)   # Added
	_pop_scene(v, Vector2(0, 190), func(ci, sz): _profile_draw(ci, sz))   # Added: C-153 — 맨 위 용사 소개
	var rnb := _btn(v.get_child(0), "이름 변경", _rename)
	rnb.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 14)
	rnb.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	rnb.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var rpb := _btn(v.get_child(0), "리포트", func(): _open_page("리포트"))   # Added: C-607 — 플레이 시간 · 소환 수 · 공유 그림이 있는 기록 화면이 엔딩 뒤에만 열리던 것
	rpb.custom_minimum_size.x = rnb.get_combined_minimum_size().x
	rpb.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 14)
	rpb.offset_top -= 56.0
	rpb.offset_bottom -= 56.0
	rpb.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	rpb.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# Removed: var snd := _card(v)   # Added: C-41 — 순서 없이 섞여 있던 항목을 소리 / 게임 / 저장 세 칸으로
	# Removed: var opt := _card(v)
	# Removed: var sav := _card(v)
	# Removed: var cb := CheckBox.new()
	# Removed: cb.text = "날이 바뀌면 승급 던전 입장권 자동 구매 (0원 결제)"   # Modified: 하루 종료(치트) 문구 삭제
	# Removed: cb.text = "승급 던전 입장권 자동 구매"   # Modified: 하루 종료(치트) 문구 삭제   # Modified: C-24 — 글 줄임
	# Removed: cb.button_pressed = game.auto_tickets
	# Removed: cb.toggled.connect(func(on): game.auto_tickets = on)
	# Removed: v.add_child(cb)
	# Removed: opt.add_child(cb)   # Modified: C-41
	# Removed: var ce := CheckBox.new()
	# Removed: ce.text = "돌발 이벤트 제한 시간 2배 (접근성)"
	# Removed: ce.text = "돌발 이벤트 제한 시간 2배"   # Modified: C-24 — 글 줄임
	# Removed: ce.toggled.connect(func(on): game.event_time_mult = 2.0 if on else 1.0)
	# Removed: v.add_child(ce)
	# Removed: opt.add_child(ce)   # Modified: C-41
	var snd := _card(v)   # Modified: C-153 — 체크박스 목록 → 소리 / 화면 / 게임 카드와 스위치
	var scr := _card(v)
	var opt := _card(v)
	var sgr := GridContainer.new()
	sgr.columns = 2
	sgr.add_theme_constant_override("h_separation", 8)
	sgr.add_theme_constant_override("v_separation", 8)
	scr.add_child(sgr)
	for vo in [["dmg", "피해 숫자"], ["shake", "화면 흔들림"], ["fx", "이펙트"], ["fps30", "30프레임"], ["sleep", "자동 절전"], ["buzz", "진동"]]:   # Modified: C-553 / C-549
		if vo[0] == "buzz" and not OS.has_feature("mobile"):
			continue
		_switch(sgr, vo[1], view_opt[vo[0]], func(on: bool):
			view_opt[vo[0]] = on
			_cfg_save("view", vo[0], on)
			_fps())
	full_cb = _switch(sgr, "전체 화면", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, _set_full)
	full_cb.visible = not OS.has_feature("mobile")   # Added: C-553 — 휴대폰은 늘 전체 화면이라 그 자리에 진동
	# Removed: var s1 := _switch(opt, "승급 입장권 자동 구매", game.auto_tickets, func(on: bool): game.auto_tickets = on)   # P-28 — 입장권 자동 구매는 없앰, 이벤트 시간은 모두 2배로
	# var s2 := _switch(opt, "돌발 이벤트 시간 2배", game.event_time_mult > 1.0, func(on: bool): game.event_time_mult = 2.0 if on else 1.0)
	# v.visibility_changed.connect(func():   # 이 화면은 불러오기 전에 만들어져서 저장된 값이 안 보이던 것
		# s1.set_pressed_no_signal(game.auto_tickets)
		# s2.set_pressed_no_signal(game.event_time_mult > 1.0))
	var row := HBoxContainer.new()
	# Removed: row.visible = OS.is_debug_build()   — 시간 배율은 콘텐츠로 남김 (사용자 결정)
	# Removed: v.add_child(row)
	opt.add_child(row)   # Modified: C-41
	var l := Label.new()
	# Removed: l.text = "시간 배율: "   # Modified: 콘텐츠로 남기므로 "(개발용)" 제거
	l.text = "시간 배율"   # Modified: C-41
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var tsg := ButtonGroup.new()   # Added: 지금 고른 배율 버튼이 눌린 채로 보이게 (하나만 선택)
	for m in [1.0, 10.0, 100.0]:
		var tb := _btn(row, "x%d" % int(m), func(): time_scale = m; _cfg_save("game", "time_scale", m))   # Modified: 버튼을 받아 선택 표시, 고른 배율은 설정 파일에 저장
		tb.custom_minimum_size.x = 64   # Added: G-25 — ui_audit 작은 버튼 (x1 은 37px 폭)
		tb.toggle_mode = true
		tb.button_group = tsg
		tb.button_pressed = is_equal_approx(time_scale, m)
		_flat(tb)   # Added: C-239 — 고른 칸 모양을 다른 화면과 같게
	# Removed: row.visible = OS.is_debug_build()   — 시간 배율은 콘텐츠로 남김 (사용자 결정)
	var srow := HBoxContainer.new()
	# Removed: v.add_child(srow)
	# Removed: sav.add_child(srow)
	# Removed: v.add_child(srow)   # C-410 — 맨 아래 정보 칸으로
	srow.add_theme_constant_override("separation", 8)
	_btn(srow, "지금 저장", func(): battle_view.on_hidden_flash.call("저장했습니다" if _save() else "저장에 실패했습니다"))   # Modified: C-369 — 글이 계속 남고 아래를 밀어 스크롤이 생기던 것 → 화면 이름 옆에 잠깐
	# Removed: _btn(srow, "지금 저장", func(): save_label.text = "저장했습니다." if _save() else "저장에 실패했습니다.")   # Modified: _save 경유
	# C-250 — 60초마다 자동 저장이라 쓸 일이 없고, 누르면 확인 없이 방금 얻은 것이 사라지던 것
	# Removed: _btn(srow, "불러오기", func(): save_label.text = "불러왔습니다." if game.load_from(SAVE_PATH) else "저장 파일이 없습니다."; _refresh())
	# Removed: 끄기 체크박스 2개 → 음량 막대로 교체 (0이면 끔, 저장됨)
	# var mute_cb := CheckBox.new()   # Added: 효과음 음소거
	# mute_cb.text = "효과음 끄기"
	# mute_cb.toggled.connect(func(on: bool): sfx_mute = on)
	# v.add_child(mute_cb)
	# var bgm_cb := CheckBox.new()   # Added: 배경 음악 끄기
	# bgm_cb.text = "배경 음악 끄기"
	# bgm_cb.toggled.connect(func(on: bool): bgm.stream_paused = on)
	# v.add_child(bgm_cb)
	# Removed: full_cb = CheckBox.new()   # Added: 전체 화면 (F11)
	# Removed: full_cb.text = "전체 화면 (F11)"
	# Removed: full_cb.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	# Removed: full_cb.toggled.connect(func(on: bool): _set_full(on))
	# Removed: v.add_child(full_cb)
	# Removed: opt.add_child(full_cb)   # Modified: C-41
	for vk in [["bgm", "배경 음악"], ["sfx", "효과음"]]:   # Added: 음량 막대 (상용 공통)
		var key: String = vk[0]
		var vrow := HBoxContainer.new()
		# Removed: v.add_child(vrow)
		snd.add_child(vrow)   # Modified: C-41
		var vi := TextureRect.new()   # Added: C-153
		vi.texture = UiTheme.icon("res://assets/art/set_%s.png" % ("note" if key == "bgm" else "speaker"), 32)
		vi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		vrow.add_child(vi)
		var vl := Label.new()
		vl.text = vk[1]
		vl.custom_minimum_size = Vector2(110, 0)
		vrow.add_child(vl)
		var sl := HSlider.new()
		sl.min_value = 0.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = float(vol[key])
		# Removed: sl.custom_minimum_size = Vector2(260, 24)
		sl.custom_minimum_size = Vector2(260, 36)   # Modified: C-41
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vrow.add_child(sl)
		var pl := Label.new()
		pl.text = "%d%%" % int(round(sl.value * 100.0)) if sl.value > 0.0 else "끔"
		# Removed: vrow.add_child(pl)
		pl.custom_minimum_size.x = 56   # Added: C-41 — 글 길이에 따라 막대 폭이 흔들리지 않게
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vrow.add_child(pl)
		sl.value_changed.connect(func(x: float):
			pl.text = "%d%%" % int(round(x * 100.0)) if x > 0.0 else "끔"
			_set_vol(key, x))
		sl.drag_ended.connect(func(_changed: bool):   # Added: 효과음 막대를 놓으면 그 음량으로 한 번 들려줌
			if key == "sfx":
				_sfx("hit"))
	if not OS.has_feature("mobile"):   # Added: C-619 — 휴대폰은 앱이 뒤로 가면 저절로 멈춤
		_switch(snd, "다른 창을 볼 때 음소거", view_opt["bgmute"], func(on: bool):
			view_opt["bgmute"] = on
			_cfg_save("view", "bgmute", on))
	save_label = Label.new()
	# Removed: srow.add_child(save_label)
	# Removed: sav.add_child(save_label)
	v.add_child(save_label)   # Modified: C-153
	save_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	save_label.visible = false   # 빈 줄이 남지 않게, 저장·불러오기를 누른 뒤에만
	for b in srow.get_children():
		pass   # Removed: b.pressed.connect(func(): save_label.show())   # C-369
	# Removed: _btn(srow, "쿠폰 입력", _coupon)   # P-25
	var bot_btn := _btn(v, "봇 관전 모드 (개발용)", func(): _save(); get_tree().change_scene_to_file("res://scenes/main.tscn"))
	bot_btn.visible = OS.is_debug_build()   # Modified: 개발용 버튼은 출시 빌드에서 숨김
	# Modified: 새 게임은 두 번 눌러야 시작 (자동 저장이 곧 덮어쓰므로 실수 방지)
	# Removed: 출시 폴리싱 3 — 두 번 누르기(버튼 글자가 긴 문장으로 바뀜) → 확인 창
	# var new_btn: Button
	# new_btn = _btn(v, "새 게임", func():
	# 	if new_btn.text == "새 게임":
	# 		new_btn.text = "정말 새로 시작할까요? 한 번 더 누르면 시작합니다 (60초 안에 자동 저장이 덮어씁니다)"
	# 	else:
	# 		new_btn.text = "새 게임"
	# 		game = PlayerGame.new()
	# 		_refresh())
	# Removed: _btn(v, "새 게임", func():   # Added: 출시 폴리싱 3 — 진행을 모두 지우는 동작은 확인 창으로 (장르 공통)
	var ngb := _btn(srow, "새 게임", func():   # Modified: C-41
		var nd := ConfirmationDialog.new()
		nd.title = "새 게임"
		nd.set_meta("warn", true)   # Added: C-239
		# Removed: nd.dialog_text = "지금까지의 진행이 모두 지워지고 처음부터 시작합니다.\n되돌릴 수 없습니다. 정말 새로 시작할까요?"
		nd.dialog_text = "모든 진행이 지워지고 되돌릴 수 없습니다.\n새로 시작할까요?"   # Modified: C-24 — 글 줄임
		nd.ok_button_text = "새로 시작"
		nd.cancel_button_text = "취소"
		nd.confirmed.connect(func():
			game = PlayerGame.new()
			if _save():   # Modified: C-622 — 보여 준 패키지·NEW·출석 차례·강화 배수가 지난 게임 것으로 남던 것 → 처음 켠 것처럼 다시 엶
				_ready_done = false
				get_tree().reload_current_scene()
				return
			_close_page()
			_refresh())
		nd.visibility_changed.connect(func(): if not nd.visible: nd.queue_free())
		add_child(nd)
		nd.popup_centered())
	# Removed: var about := _card(v)   # Added: R-3·R-5 — 버전·크레딧·고지 (출시 공통)
	_flat(ngb)   # Added: C-41 — 지우는 동작은 어둡게
	for b in srow.get_children():
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Removed: for bi in range(4):   # Added: C-153
	# Removed: C-410 — 저장과 새 게임이 같은 크기의 큰 칸이던 것
	# for bi in range(2):   # Modified: P-25 / C-250 — 저장, 쿠폰, 새 게임
	# 	var sb: Button = srow.get_child(bi)
	# 	_tile(sb, Vector2(0, 104), 52)
	# 	# Removed: sb.icon = UiTheme.icon("res://assets/art/%s.png" % ["set_save", "set_load", "tab_패스", "set_new"][bi], 52)
	# 	sb.icon = UiTheme.icon("res://assets/art/%s.png" % ["set_save", "set_new"][bi], 52)   # Modified: C-250
	# 	_tile_state(sb, "", false, -1.0)
	# 	_tile_look(sb, Color("39406080"), false)
	# 	sb.add_theme_font_size_override("font_size", 16)
	var about := _card(v)
	var ah := Label.new()
	ah.text = "돈무한 용사 키우기  v%s" % ProjectSettings.get_setting("application/config/version", "")   # Modified: 게임 이름 확정 (2026-12-26)
	ah.add_theme_font_size_override("font_size", 18)
	ah.add_theme_color_override("font_color", UiTheme.GOLD)
	about.add_child(ah)
	var ab := Label.new()
	ab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ab.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	# Removed: ab.text = "실제 결제 없음 — 상점 가격은 표시용이며 결제 금액은 항상 0원입니다.\n인터넷 연결 없음 — 모든 기록은 이 기기에만 저장됩니다.\n글꼴: Noto Sans KR (SIL Open Font License 1.1)\n엔진: Godot Engine (MIT License)"
	# Removed: ab.text = "실제 결제는 없습니다. 기록은 이 기기에만 저장됩니다.\n글꼴: Noto Sans KR (SIL Open Font License 1.1)\n엔진: Godot Engine (MIT License)"   # Modified: C-24 — 글 줄임
	# Removed: ab.text = "실제 결제는 없습니다. 기록은 이 기기에만 저장됩니다."   # Modified: C-410 — 글꼴·엔진 이름은 라이선스 창에 있음
	ab.text = "실제 결제는 없습니다. 기록은 이 기기에만 저장되니, 기기를 바꿀 때는 이전 코드로 옮겨 주세요."   # Modified: C-603
	about.add_child(ab)
	# Removed: var lic := Label.new()   # Added: R-5 — MIT·OFL 은 라이선스 전문을 함께 배포해야 함 → 눌러서 펼치기
	# Removed: lic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Removed: lic.visible = false
	# Removed: var lb := _btn(about, "라이선스 전문 보기", func():
	# Removed: 	if lic.text == "":
	# Removed: 		lic.text = "■ Godot Engine\n" + Engine.get_license_text() + "\n\n■ Noto Sans KR\n" + FileAccess.get_file_as_string("res://assets/fonts/NotoSansKR_LICENSE.txt")
	# Removed: 	lic.visible = not lic.visible)
	# Removed: lb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	# Removed: about.add_child(lic)
	about.add_child(srow)   # Modified: C-410
	var lb := _btn(srow, "라이선스", _license_popup)   # Modified: C-217 — 화면 맨 아래에 펼쳐져 눌러도 달라진 것이 안 보이던 것 → 창
	# Removed: lb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Modified: C-410 — 저장, 라이선스, 새 게임 한 줄
	_flat(lb)
	srow.move_child(ngb, -1)
	var mrow := HBoxContainer.new()   # Added: C-603 — 기기 옮기기
	mrow.add_theme_constant_override("separation", 8)
	about.add_child(mrow)
	_btn(mrow, "이전 코드 복사", func():
		DisplayServer.clipboard_set(game.to_code())
		battle_view.on_hidden_flash.call("이전 코드를 복사했습니다"))
	_btn(mrow, "이전 코드 붙여넣기", func(): _move_in(DisplayServer.clipboard_get()))
	for b: Button in mrow.get_children():
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_flat(b)


func _move_in(code: String) -> void:   # Added: C-603
	# Removed: var p := PlayerGame.from_code(code)
	# Removed: if p == null:
	var data := PlayerGame.from_code(code)   # Modified: C-604
	if data.is_empty():
		battle_view.on_hidden_flash.call("복사한 이전 코드가 없습니다")
		return
	var p := PlayerGame.new()
	p.from_dict(data)
	var d := ConfirmationDialog.new()
	d.title = "기록 옮기기"
	d.set_meta("warn", true)
	d.dialog_text = "%s   %d일차   %s\n\n지금 기록을 지우고 이 기록으로 바꿀까요?" % [p.nick, p.day, Formulas.label(p.best)]
	d.ok_button_text = "바꾸기"
	d.cancel_button_text = "취소"
	d.confirmed.connect(func():
		# Removed: game = p
		# Removed: _save()
		# Removed: get_tree().reload_current_scene())
		if game.save_to(SAVE_PATH, data):   # Modified: C-604 — 다시 열 때 평소처럼 지난 시간을 정산
			_ready_done = false   # 다시 열기 전에 옛 기록이 덮지 않게
			get_tree().reload_current_scene()
		else:
			battle_view.on_hidden_flash.call("저장에 실패했습니다"))
	d.visibility_changed.connect(func(): if not d.visible: d.queue_free())
	add_child(d)
	d.popup_centered()


func _license_popup() -> void:   # Added: C-217 — MIT·OFL 은 라이선스 전문을 함께 배포해야 함
	var dlg := AcceptDialog.new()
	dlg.title = "라이선스"
	dlg.get_ok_button().hide()
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(620, 860)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dlg.add_child(sc)
	var l := Label.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 16)
	# Removed: l.text = "Godot Engine\n\n" + Engine.get_license_text() + "\n\nNoto Sans KR\n\n" + FileAccess.get_file_as_string("res://assets/fonts/NotoSansKR_LICENSE.txt")
	var lic := "Godot Engine\n\n" + Engine.get_license_text() + "\n\nNoto Sans KR\n\n" + FileAccess.get_file_as_string("res://assets/fonts/NotoSansKR_LICENSE.txt")
	l.text = RegEx.create_from_string("([^\\n-][^\\n]{44,})\\n(?=[^\\n-])").sub(lic, "$1 ", true)   # Modified: C-312 — 원문의 줄바꿈과 창 너비가 어긋나 한 단어짜리 줄이 생기던 것
	sc.add_child(l)
	dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
	_top_win().add_child(dlg)
	dlg.popup_centered()


# Added: C-464 — 위쪽 재화가 툭툭 끊겨 바뀌던 것 → 새 값까지 굴러감. 다이아·승급석은 늘 때 그림과 글자가 번쩍임 (골드는 늘 오르므로 안 함)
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


# Added: C-512 — 켜 둔 채 컴퓨터·휴대폰이 잠들면 깨어난 뒤 17분어치만 진행되고 나머지는 사라지던 것 (접속 선물은 거꾸로 잠든 시간까지 셈)
# → 껐다 켠 것과 같게: 지난 날 정산, 방치 보상 창, 출석
var _seen_unix := 0.0
var _woke_wait := false   # 같은 보상 창이 두 번 뜨지 않게


func _woke(now: float) -> bool:
	var away := now - _seen_unix if _seen_unix > 0.0 else 0.0
	# Removed: _seen_unix = now
	_seen_unix = clampf(maxf(_seen_unix, game._seen_at), now, now + 86400.0)   # Modified: C-600
	game._seen_at = _seen_unix
	if away < PlayerGame.OFFLINE_MIN_SEC or not _ready_done:
		return false
	var was := _purse()
	var today := PlayerGame.local_day(now)
	if _utc_day >= 0 and today > _utc_day:
		game.real_days_passed(today - _utc_day)
	_utc_day = maxi(_utc_day, today)
	game.offline_reward(away)
	if _sleeping():
		_sleep_start = [0.0, 0.0, 0]   # Added: C-630 — 아래 방치 보상 창이 대신함
		sleep_layer.visible = false
		_fps()
	_woke_popup(_swept(was))
	return true


func _woke_popup(swept: Array) -> void:
	if _woke_wait:
		return
	_woke_wait = true
	while _modal_open() or battle_view.in_contest():   # 떠 있던 창을 닫은 뒤에
		await get_tree().create_timer(0.3).timeout
	_woke_wait = false
	if game.offline_gold <= 0.0:   # 떠 있던 창이 앞선 방치 보상이라 [2배]로 함께 받음
		return
	# Removed: var od := _offline_popup(swept)
	# Removed: if Daily.attend_ready(game) and not _attend_wait:
	# Removed: 	od.visibility_changed.connect(func(): if not od.visible: _attend_popup.call_deferred(), CONNECT_ONE_SHOT)
	_offline_popup(swept)
	_attend_wait = _attend_wait or Daily.attend_ready(game)   # Modified: C-609 — 위와 같은 이유


func _day_later(n: int) -> void:   # Added: C-641 — 다른 창이 떠 있을 때 자정이 지나면 소탕 보상이 말없이 들어오던 것 → 그 창을 닫은 뒤에 보여 줌
	var b := _purse()
	game.real_days_passed(n)
	var got := _gains(b)
	while _modal_open() or battle_view.in_contest():
		await get_tree().create_timer(0.3).timeout
	if not got.is_empty():
		_gain_popup("던전 소탕", got)


func _process(delta: float) -> void:
	if _woke(Time.get_unix_time_from_system()):   # Added: C-512
		return
	_roll_tick(delta)   # Added: C-464
	# Removed: dim.visible = _modal_open()   # Added: C-15
	dim.visible = _modal_open(false)   # Modified: C-96 — 동료 등장 장면 위까지 어두운 막이 덮이던 것   # Added: C-15
	var left := delta * time_scale
	var n := 0
	while left > 0.0 and n < 4000:
		var d := minf(left, GameLoop.DT_MAX)
		game.step(d)
		left -= d
		n += 1
	_autosave += delta
	_hand_tick()   # Added: C-151
	_sleep_tick()   # Added: C-549
	if _ready_done:   # Added: 접속 선물 — 실제 화면 시간
		Daily.online_tick(game, delta)
		_first_prestige_tick(delta)   # Added: C-21
	if quest_btn != null:   # Added: 퀘스트 보상을 받을 수 있으면 [보상 받기]가 금색으로 깜빡임
		# Removed: quest_btn.modulate = Color.WHITE.lerp(UiTheme.GOLD, 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)) if Tutorial.quest_ready(game) else Color.WHITE   # Modified: 비활성 대신 받을 수 있을 때만
		_hl(quest_btn, Tutorial.quest_ready(game))
		quest_btn.modulate = Color.WHITE * (1.05 + 0.07 * sin(Time.get_ticks_msec() * 0.008)) if Tutorial.quest_ready(game) else Color.WHITE
	if _autosave >= 60.0 and _ready_done:   # Modified: _ready 가 중간에 실패하면(불러오기 전) 빈 게임으로 세이브를 덮어쓰던 문제 방지
		_autosave = 0.0
		if not _save() and get_tree().get_script() == null:   # Modified: C-621 — 저장에 실패해도 말이 없던 것
			battle_view.on_hidden_flash.call("저장에 실패했습니다")
	_tick += delta
	if _tick > 0.1:
		_tick = 0.0
		var utc_day := PlayerGame.local_day(Time.get_unix_time_from_system())   # Modified: C-469 — 기기 시간 자정 / Added: 켜 둔 채 날이 바뀌면 일일 초기화 (이전엔 다음 실행 때만)
		if _utc_day < 0:
			# Removed: _utc_day = utc_day
			_utc_day = maxi(utc_day, game._seen_day)   # Modified: C-600
		elif utc_day > _utc_day and _ready_done:
			# Removed: game.real_days_passed(utc_day - _utc_day)
			# Removed: if _modal_open() or battle_view.in_contest() or (sleep_layer != null and sleep_layer.visible):
			if sleep_layer != null and sleep_layer.visible:   # Modified: C-641 — 절전 중에 받은 것은 절전 보상 창이 보여 줌
				game.real_days_passed(utc_day - _utc_day)
			elif _modal_open() or battle_view.in_contest():
				_day_later(utc_day - _utc_day)
			else:
				_claim("던전 소탕", func(): game.real_days_passed(utc_day - _utc_day))   # Modified: C-408 — 켜 둔 채 날이 바뀌면 받은 것을 보여 줌
			_utc_day = utc_day
			_attend_wait = _attend_wait or Daily.attend_ready(game)   # Added: C-610 — 켜 둔 채 자정을 넘기면 출석 창이 안 뜨던 것
		if sleep_layer != null and sleep_layer.visible:   # Added: 절전 중엔 무거운 화면 갱신 대신 요약 글만
			_sleep_text()
		else:
			_ticking = true   # Added: C-426
			_tick_n += 1
			_refresh()
			_ticking = false
			_warm()   # Added: C-562


# Added: 탭 점진 공개 — 초반엔 핵심 탭만 보이고 진행하며 열림 (조건: [탭 이름, 최고 스테이지, 일차])
# const TAB_OPEN := [["던전", 100, 0], ["강화", 100, 0], ["도감", 50, 0], ["리그", 300, 0], ["콘텐츠", 1000, 0], ["옵션", 2000, 0], ["패스", 0, 3], ["업적", 0, 2], ["리포트", 0, 5]]   # Removed: G-5
# Modified: G-5 — 장르 공통 점진 해금: 처음엔 성장·장비·스킬·동료·소환·상점만, 펫·유물·길드·이벤트·특성은 진행에 따라 (환생하면 모두 열림)
const TAB_LOOP := {"특성": 1, "이벤트": 2, "업적": 3, "패스": 3}   # Added: C-608 — 날짜가 안 됐어도 환생하면 열림. 1일차에 시작하는 신규 용사 이벤트(7일)가 첫날 내내 안 보이던 것
const TAB_OPEN := [["던전", 100, 0], ["강화", 100, 0], ["도감", 50, 0], ["펫", 200, 0], ["유물", 500, 0], ["도전", 1000, 0], ["옵션", 2000, 0], ["특성", 3000, 0], ["이벤트", 0, 2], ["패스", 0, 3], ["업적", 0, 2], ["리포트", 1 << 30, 0]]   # Modified: P-25 — 기록 화면은 엔딩을 본 뒤에만


# Added: 탭 아이콘 (assets/icons/tab_<이름>.png, tools/gen_icons.py 로 생성)
func _apply_tab_icons() -> void:
	for i in range(tabs.get_tab_count()):
		var nm: String = tabs.get_tab_title(i)
		var path := "res://assets/icons/tab_%s.png" % GROUP_ICON.get(nm, nm)
		if ResourceLoader.exists(path):
			tabs.set_tab_icon(i, UiTheme.icon(path))   # Modified: 그래픽 개편


# Added: 메인 화면 메뉴 버튼 격자 — 누르면 해당 페이지가 열림
# const MENU_ORDER := [..., "일괄", "치트", "설정"]   # Removed: 재설계 — 치트 메뉴 없음
# const MENU_ORDER := ["장비", "스킬", "동료", "펫", "유물", "소환", "성장", "상점", "특성", "모험", "미션", "기록", "일괄", "설정"]   # Removed
# Removed: const MENU_ORDER := ["성장", "장비", "스킬", "동료", "펫", "유물", "소환", "모험", "상점", "특성", "미션", "기록", "일괄", "설정"]
# const MENU_ORDER := ["성장", "장비", "스킬", "동료", "펫", "유물", "소환", "모험", "상점", "특성", "미션", "기록", "길드", "일괄", "설정"]   # Removed: G-1
# Removed: const MENU_ORDER := ["성장", "장비·유물", "스킬", "동료·펫", "소환", "모험", "상점", "특성", "미션", "기록", "길드", "일괄", "설정"]   # Modified: G-1 — 하단 10칸 → 8칸   # Modified: 길드 추가 / Modified: 세로 화면 장르 표준 — 기본 탭(성장)을 맨 왼쪽, 상점은 [더보기] 바로 옆 오른쪽
const MENU_ORDER := ["성장", "장비·유물", "스킬", "동료·펫", "소환", "모험", "상점", "특성", "미션", "도감", "설정"]   # Modified: P-25   # Modified: C-42 — 거의 빈 "일괄" 메뉴 제거 (버튼은 쓰는 화면으로)


# const MENU_MORE := ["특성", "미션", "기록", "일괄", "치트", "설정"]   # Removed: 재설계 — 치트 메뉴 없음
# Removed: const MENU_MORE := ["특성", "미션", "기록", "일괄", "설정"]
# Removed: const MENU_MORE := ["특성", "미션", "기록", "길드", "일괄", "설정"]   # Modified: 길드 추가 / Added: [더보기] 안에 들어가는 메뉴 (하단 바는 핵심 메뉴만)
const MENU_MORE := ["특성", "미션", "도감", "설정"]   # Modified: P-25 — 길드 없앰, 도감 하나만 남은 "기록" 은 바로 도감으로
var more_grid: GridContainer   # Added: 더보기 격자 (하단 바 바로 위, 평소 숨김)
var more_btn: Button
var more_dot: Panel


func _build_menu() -> void:
	more_grid = GridContainer.new()   # Added
	more_grid.columns = MENU_MORE.size()
	more_grid.add_theme_constant_override("h_separation", 4)
	more_grid.visible = false
	# Removed: main_area.get_parent().add_child(more_grid)
	add_child(more_grid)   # Modified: C-180 — 줄이 끼어들어 위 화면이 밀리고 잘리던 것 → 위에 덮임
	more_grid.draw.connect(func(): more_grid.draw_style_box(UiTheme.box(Color(0.07, 0.08, 0.2, 0.97), UiTheme.GOLD, 10, 2), Rect2(Vector2.ZERO, more_grid.size).grow(8)))
	var grid := GridContainer.new()
	grid.columns = MENU_ORDER.size() - MENU_MORE.size() + 1   # Modified: 15칸 → 핵심 9칸 + [더보기] (보편적인 방치형 RPG 하단 탭)
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	main_area.get_parent().add_child(grid)   # Modified: 메인 화면 안 → 루트 맨 아래 (페이지가 열려도 항상 보임)
	for nm in MENU_ORDER:
		if _find_page(nm) == null:
			continue
		var in_more: bool = MENU_MORE.has(nm)   # Added
		var b := Button.new()
		b.text = nm
		b.custom_minimum_size = Vector2(0, 64)   # Modified: 76 → 64 (한 줄 내비 바)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.expand_icon = false
		b.add_theme_font_size_override("font_size", 16)   # Modified: 16 → 14   # C-552 (14)
		var path := "res://assets/icons/tab_%s.png" % GROUP_ICON.get(nm, nm)   # Modified: 묶음 아이콘
		var sidx := PlayerGame.SYSTEM_NAMES.find(GROUP_ICON.get(nm, nm))   # Modified: G-1 — 장비·유물 묶음은 장비 아이콘
		if sidx >= 0:
			path = "res://assets/icons/sys_%d.png" % sidx   # Added: 시스템 페이지는 시스템 아이콘
		if ResourceLoader.exists(path):
			# Removed: var img: Image = (load(path) as Texture2D).get_image()
			# Removed: img.resize(32, 32, Image.INTERPOLATE_NEAREST)   # Modified: 48 → 32
			# Removed: b.icon = ImageTexture.create_from_image(img)
			b.icon = UiTheme.icon(path, 54)   # Modified: C-427 (46)   # Modified: 그래픽 개편 — 매끈한 아이콘, 32 → 38
		# Removed: b.pressed.connect(func(): _close_page() if page_area.visible and page_title.text == nm else _open_page(nm))   # Modified: 열린 메뉴를 다시 누르면 닫힘
		b.pressed.connect(func():   # Modified: C-161 — 잠긴 메뉴는 여는 곳만 알려 줌
			if b.get_meta("lock", "") != "":
				_say_locked(nm, b.get_meta("lock"))   # Modified: C-230
				# Removed: var lt := "%s  %s 개방" % [nm, b.get_meta("lock")]
				# Removed: if battle_view.is_visible_in_tree():
				# Removed: battle_view.toast(lt)
				# Removed: else:
				# Removed: battle_view.on_hidden_flash.call(lt)
				return
			_close_page() if page_area.visible and page_title.text == nm else _open_page(nm))   # Modified: 열린 메뉴를 다시 누르면 닫힘
		(more_grid if in_more else grid).add_child(b)   # Modified: 더보기 메뉴는 위쪽 격자로
		if in_more:
			b.custom_minimum_size = Vector2(0, 52)
		menu_btns[nm] = b
		if not in_more:   # Added: C-441
			b.tooltip_text = OS.get_keycode_string(MENU_KEYS[MENU_ORDER.find(nm)])
		var dot := Panel.new()   # Added: 빨간 점 (오른쪽 위)
		var sb := UiTheme.dot_box()   # Modified: C-427
		# Removed: sb.bg_color = Color(0.95, 0.2, 0.2); sb.set_corner_radius_all(7)
		dot.add_theme_stylebox_override("panel", sb)
		dot.size = Vector2(14, 14)
		dot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		dot.position = Vector2(-20, 6)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.visible = false
		b.add_child(dot)
		menu_dots[nm] = dot
		# Removed: if nm in PlayerGame.SYSTEM_NAMES or nm == "소환" or GROUP_ICON.get(nm, "") in PlayerGame.SYSTEM_NAMES:   # Modified: G-1 — 묶음도 FREE   # Added: 무료 소환 FREE 딱지 (왼쪽 위, 노란 바탕)
		if nm == "소환":   # Modified: C-19 — 하단 메뉴 5곳에 붙던 FREE 를 소환 하나로 (무료 1연이 소환 화면에 모임)
			var ft := Label.new()
			ft.text = "FREE"
			ft.add_theme_font_size_override("font_size", 16)   # Modified: C-425 — 11   # C-552 (14)
			ft.add_theme_color_override("font_color", Color(0.15, 0.08, 0.0))
			ft.add_theme_constant_override("outline_size", 0)   # Added: 테마 글자 외곽선이 작은 글자를 뭉개서 끔
			var fsb := StyleBoxFlat.new()
			fsb.bg_color = Color(1.0, 0.85, 0.2)
			fsb.set_corner_radius_all(3)
			fsb.content_margin_left = 3
			fsb.content_margin_right = 3
			ft.add_theme_stylebox_override("normal", fsb)
			# ft.position = Vector2(4, 4)   # Removed
			ft.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ft.visible = false
			b.add_child(ft)
			ft.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)   # Modified: 아이콘을 가리지 않게 오른쪽 위 모서리에 걸쳐 (빨간 점 자리 — P149 로 둘이 같이 안 뜸)
			ft.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			ft.position += Vector2(2, -9)   # Modified: C-425 — -6
			menu_free[nm] = ft
	more_btn = Button.new()   # Added: [더보기] — 누르면 위쪽에 나머지 메뉴 격자가 열림
	more_btn.text = "더보기"
	more_btn.custom_minimum_size = Vector2(0, 64)
	more_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	more_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	more_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	more_btn.add_theme_font_size_override("font_size", 16)   # Modified: C-552 (14)
	if ResourceLoader.exists("res://assets/icons/tab_정보.png"):
		# Removed: var mi: Image = (load("res://assets/icons/tab_정보.png") as Texture2D).get_image()
		# Removed: mi.resize(32, 32, Image.INTERPOLATE_NEAREST)
		# Removed: more_btn.icon = ImageTexture.create_from_image(mi)
		# Removed: more_btn.icon = UiTheme.icon("res://assets/icons/tab_정보.png", 46)   # Modified: 그래픽 개편
		more_btn.icon = UiTheme.icon("res://assets/art/tab_더보기.png", 54)   # Modified: C-427 (46)   # Modified: C-71
	# more_btn.pressed.connect(func(): more_grid.visible = not more_grid.visible)   # Removed
	more_btn.pressed.connect(func():
		# Removed: more_grid.visible = not more_grid.visible
		_more_show(not more_grid.visible)   # Modified: C-180
		# more_btn.modulate = UiTheme.GOLD if more_grid.visible or _more_hl else Color.WHITE   # Added: 격자가 열려 있는 동안 [더보기]도 선택된 탭처럼 금색 / Removed
		# Removed: _set_tab_on(more_btn, more_grid.visible or _more_hl)   # Modified: 금색 테두리 강조
		# Removed: if not page_area.visible:   # Added: 더보기 격자를 펼치면 소식 칸을 접어 그 자리를 씀 (전투 화면이 줄어 왼쪽 칩 열이 잘리던 것)
		if false:   # Modified: C-43 — 소식 칸은 이제 늘 숨김
			msg_box.visible = not more_grid.visible)
	more_btn.pressed.connect(_sfx.bind("click"))
	grid.add_child(more_btn)
	more_dot = menu_dots[MENU_MORE[0]].duplicate()
	more_dot.visible = false
	more_btn.add_child(more_dot)


func _page_lock(nm: String) -> String:   # Added: C-230 — 아직 안 열린 화면이면 여는 곳("1-100"), 열렸으면 ""
	if _tab_hidden.get(nm, false):
		for t in TAB_OPEN:
			if t[0] == nm:
				# Removed: return Formulas.label(t[1]) if t[1] > 0 else "%d일차" % t[2]
				return Formulas.label(t[1]) if t[1] > 0 else "환생 %d회" % TAB_LOOP[nm]   # Modified: C-608
	return ""


func _say_locked(nm: String, at: String) -> void:   # Added: C-230 — 잠긴 메뉴와 미션 [이동] 이 함께 씀
	var lt := "%s  %s 개방" % [nm, at]
	if battle_view.is_visible_in_tree():
		battle_view.toast(lt)
	else:
		battle_view.on_hidden_flash.call(lt)


func _go_page(nm: String) -> void:   # Added: C-230 — 미션에서 이동: 잠긴 화면은 열지 않음
	if nm == "@battle":   # Added: C-344 — 전투를 크게
		_open_page(HOME_PAGE)
		_close_page()
		return
	var at := _page_lock(nm)
	if at != "":
		_say_locked(nm, at)
	else:
		_open_page(nm)


func _open_page(nm: String) -> void:
	if nm == "상점" and shop_tab != "추천" and shop_ban != null:   # Added: C-156 — 열 때는 늘 첫 탭부터 (무료 상자)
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
				break
		tabs.current_tab = tabs.get_tab_idx_from_control(c)
	else:
		tabs.current_tab = tabs.get_tab_idx_from_control(c)
	page_title.text = nm
	if c is ScrollContainer:   # Added: C-66 — 전에 내려 둔 자리에서 열려 무엇을 보는 화면인지 모르던 것
		(c as ScrollContainer).scroll_vertical = 0
	page_icon.texture = null   # Added: 열린 메뉴(또는 그 페이지를 품은 묶음) 버튼의 아이콘
	for m in menu_btns:
		if m == nm or GROUPS.get(m, []).has(nm):
			page_icon.texture = menu_btns[m].icon
	var own_ic := PlayerGame.SYSTEM_NAMES.find(nm)   # Added: 그래픽 개편 — 묶음 그림 대신 그 화면 자기 그림 (유물·이벤트·업적·패스 등)
	var own_path := "res://assets/icons/sys_%d.png" % own_ic if own_ic >= 0 else "res://assets/icons/tab_%s.png" % ("콘텐츠" if nm == "도전" else nm)   # Modified: C-27 — 화면 이름만 바꾸고 그림 파일 이름은 그대로
	if ResourceLoader.exists(own_path):
		page_icon.texture = UiTheme.icon(own_path, 46)
	page_toast.text = ""
	# Removed: pkg_head_btn.visible = nm != "상점"   # Added: 상점 페이지는 이미 패키지 목록
	# Removed: pkg_head_btn.visible = not nm in ["상점", "설정", "기록", "도감", "리포트"]   # Modified: C-81 — 살 것과 상관없는 화면에서는 숨김
	pkg_head_btn.visible = not nm in ["설정", "기록", "도감", "리포트"]   # Modified: C-189
	# main_area.visible = false   # Removed: 전투 화면은 위에 계속 보이고, 페이지는 아래 패널로 열림
	# main_area.visible = false   # Removed: 전체 화면 전환(P148) — 세로 화면 장르 표준(사용자 결정 2026-12-20)에서는 전투 화면이 위에 늘 보이고 메뉴는 아래 패널
	page_area.visible = true
	_layout_page(true)
	_refresh()
	_fit_portrait(c)   # Added: 새로 만든 글도 세로 화면 폭에 맞춤


# Added: PC 키보드 단축키 — Esc: 열린 메뉴 닫기 (팝업은 창이 스스로 Esc 처리), 1·2·3: 스킬 (상용 PC 방치형 공통)
# Added: 실제 세이브 쓰기는 모두 여기로. 점검·캡처 스크립트(SceneTree 를 스크립트로 띄운 실행)에선 쓰지 않음
# — 점검 중 실제 세이브를 덮어쓴 사고(2026-12-19 03:22) 재발 방지. 정식 실행은 SceneTree 에 스크립트가 없음
const OWNER_PATH := "user://owner"   # Added: C-621 — 게임을 둘 켜면 먼저 켠 창이 1분마다 옛 기록으로 덮어 나중 창의 진행이 사라지던 것 → 나중에 켠 창만 저장하고 먼저 켠 창은 닫힘
var _owner_id := ""


func _own(path := OWNER_PATH) -> void:   # Added: C-621
	_owner_id = "%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:   # 표식을 못 남기면 확인하지 않음
		_owner_id = ""
		return
	f.store_string(_owner_id)


func _taken(path := OWNER_PATH) -> bool:   # Added: C-621 — 다른 창이 나중에 켜졌는지
	if _owner_id == "" or not FileAccess.file_exists(path):
		return false
	var now := FileAccess.get_file_as_string(path)
	return now != "" and now != _owner_id


func _save() -> bool:
	if get_tree().get_script() != null:
		return false
	if _taken():   # Added: C-621
		get_tree().quit()
		return false
	return game.save_to(SAVE_PATH)


var _away := false   # Added: C-619 — 다른 창을 보는 중


func _mute() -> bool:   # Added: C-619 — PC 에서 다른 창을 보는 동안에도 소리가 계속 나던 것. 소스에서 띄운 실행은 늘 음소거 (R-4)
	var off: bool = _away and view_opt["bgmute"]
	AudioServer.set_bus_mute(0, off or not OS.has_feature("template"))
	return off


# Added: 창을 닫거나 다른 창으로 넘어갈 때 저장 (자동 저장 60초 사이의 진행·구매를 잃지 않게)
func _notification(what: int) -> void:
	if (what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED) and _ready_done and game != null:
		_autosave = 0.0
		_save()   # Modified: _save 경유
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:   # Added: 출시 폴리싱 — 창이 뒤로 가면 초당 10프레임만 (방치형은 켜 둔 채 다른 일을 함 → CPU·GPU·배터리 절약, 계산은 delta 로 그대로)
		Engine.max_fps = 10
		_away = true   # Added: C-619
		_mute()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_away = false   # Added: C-619
		_mute()
		if _taken():   # Added: C-621
			get_tree().quit()
		# Removed: Engine.max_fps = 0
		_fps()   # Modified: C-153
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:   # Added: 출시 폴리싱 — 폰 뒤로 가기 = ESC (열린 메뉴 닫기, 첫 화면이면 저장 후 종료)   # Modified: C-526 — _go_back 으로
		_go_back()
		# Removed: if _sleeping():   # Added: C-324 — 절전 중 뒤로 가기는 해제만
		# Removed: sleep_layer.visible = false
		# Removed: elif page_area.visible:
		# Removed: _close_page()
		# Removed: else:
		# Removed: if _ready_done:
		# Removed: _save()
		# Removed: get_tree().quit()


func _go_back() -> void:   # Added: C-526 — 창이 열린 채 뒤로 가기를 누르면 창은 두고 게임이 꺼지던 것 → 맨 위 것부터 하나씩, 끝에는 묻고 종료
	if _sleeping():
		sleep_layer.visible = false
		return
	var w := _top_win()
	if w != self:
		w.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)   # 창의 X 를 누른 것과 같음
	elif _modal_open():   # 소환 연출 중
		return
	elif more_grid != null and more_grid.visible:
		_more_show(false)
	elif page_area.visible:
		_close_page()
	else:
		var dlg := ConfirmationDialog.new()
		dlg.title = "게임 종료"
		dlg.dialog_text = "게임을 종료할까요?"
		dlg.ok_button_text = "종료"
		dlg.cancel_button_text = "취소"
		dlg.confirmed.connect(func():
			if _ready_done:
				_save()
			get_tree().quit())
		dlg.visibility_changed.connect(func(): if not dlg.visible: dlg.queue_free())
		add_child(dlg)
		dlg.popup_centered()


func _more_show(on: bool) -> void:   # Added: C-180 — 더보기 격자를 하단 탭 바로 위에 띄움
	more_grid.visible = on
	_set_tab_on(more_btn, on or _more_hl)
	if on:
		var bar: Control = more_btn.get_parent()
		move_child(more_grid, -1)
		more_grid.size = Vector2(bar.size.x - 16.0, 0)
		more_grid.global_position = bar.global_position + Vector2(8, -more_grid.get_combined_minimum_size().y - 14.0)


func _input(ev: InputEvent) -> void:   # Added: C-180 — 바깥을 누르면 더보기를 접음 (누른 것은 그대로 전달)
	# Added: C-441 — Space 는 퀘스트 [받기]·[이동]. 단추보다 먼저 받아야 방금 누른 [소환] 같은 단추가 다시 눌리지 않음
	if ev is InputEventKey and ev.keycode == KEY_SPACE and not _modal_open() and not _sleeping() and not get_viewport().gui_get_focus_owner() is LineEdit:
		if ev.pressed and not ev.echo and quest_btn.is_visible_in_tree():
			quest_btn.pressed.emit()
		get_viewport().set_input_as_handled()
		return
	if more_grid != null and more_grid.visible and ev is InputEventMouseButton and ev.pressed:
		var at: Vector2 = get_global_transform_with_canvas().affine_inverse() * ev.position
		if not more_grid.get_global_rect().grow(8).has_point(at) and not more_btn.get_global_rect().has_point(at):
			_more_show(false)


const MENU_KEYS := [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_T, KEY_Y, KEY_U, KEY_I]   # Added: C-441 — PC 단축키: 왼쪽부터 차례로


func _unhandled_input(ev: InputEvent) -> void:
	if not (ev is InputEventKey and ev.pressed and not ev.echo):
		return
	var kc: int = ev.keycode
	if kc == KEY_F11 or (kc == KEY_ENTER and ev.alt_pressed):   # Added: 전체 화면 전환
		_set_full(DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif _sleeping():   # Added: C-324 — 절전 중 아무 키나 누르면 해제 (뒤에 가려진 메뉴가 닫히던 것)
		sleep_layer.visible = false
	# Removed: elif kc == KEY_ESCAPE and page_area.visible:
		# Removed: _close_page()
	elif kc == KEY_ESCAPE:   # Modified: C-526 — 휴대폰 뒤로 가기와 같게
		_go_back()
	elif kc >= KEY_1 and kc < KEY_1 + skill_btns.size() and not skill_btns[kc - KEY_1].disabled:
		skill_btns[kc - KEY_1].pressed.emit()
	elif kc >= KEY_4 and kc < KEY_4 + comp_sk_btns.size() and comp_sk_btns[kc - KEY_4].is_visible_in_tree() and not comp_sk_btns[kc - KEY_4].disabled:   # Added: C-441 — 동료 스킬
		comp_sk_btns[kc - KEY_4].pressed.emit()
	elif MENU_KEYS.has(kc) and not _modal_open():   # Added: C-441 — 아래 메뉴 여덟 칸
		var mk: int = MENU_KEYS.find(kc)
		(more_btn if mk == MENU_KEYS.size() - 1 else menu_btns[MENU_ORDER[mk]]).pressed.emit()
	else:
		return
	get_viewport().set_input_as_handled()


func _close_page() -> void:
	if page_title.text != HOME_PAGE and _find_page(HOME_PAGE) != null:   # Added: 닫으면 빈 화면 대신 기본 탭(성장)으로
		_open_page(HOME_PAGE)
		return
	page_area.visible = false
	main_area.visible = true
	_layout_page(false)


# Added: 아래 패널이 열리면 전투 화면은 고정 높이로 줄이고 안내 글은 숨김, 닫히면 전투 화면이 남는 공간을 차지
const BATTLE_H_PAGE := 230.0
static func battle_h(h: float) -> float:   # Added: C-598 — 긴 휴대폰에서 메뉴만 길어져 줄이 휑하던 것 → 남는 높이를 전투와 나눔 (600 부터는 '전투 보기' 배치라 그 아래까지)
	return clampf(BATTLE_H_PORTRAIT + (h - 1280.0) * 0.3, BATTLE_H_PORTRAIT, 598.0)


const BATTLE_H_PORTRAIT := 470.0   # Added: 세로 화면(720x1280) 전투 화면 높이 — 화면의 약 37%


func _title_popup() -> void:   # Added: C-533 — 칭호 목록: 가진 것부터, 누르면 바꿔 닮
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
		# Removed: _card(v).add_child(hb)
		var tcv := _card(v)
		tcv.add_child(hb)
		if id == worn:   # Added: C-635 — 지금 단 칭호가 다른 줄과 똑같아 보이던 것 → 금색 테두리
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
		n.add_theme_color_override("font_color", Codex.rarities[t[2]]["color"] if has else UiTheme.TEXT_DIM)
		c.add_child(n)
		if not has:   # 가진 칭호의 조건은 다시 적지 않음
			var q := Label.new()
			q.text = cond[id]
			q.add_theme_font_size_override("font_size", 16)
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


func _show_cp_detail() -> void:   # Added: 항목별 배율 (모두 곱하면 기본 전투력)
	# Removed: 비판 평가 C-16 — 배율 글 목록(아래 막대 표로 바꿈)
	# var lines: Array = []
	# var hidden := 0   # Added: 루프 24회차 — 효과 없는 x1 행은 숨기고 개수만 표시
	# for it in game.cp_breakdown():
		# if it[0] != "기본" and absf(float(it[1]) - 1.0) < 0.005:
			# hidden += 1
			# continue
		# lines.append("%s   %s" % [it[0], ("x" + NumFmt.korean(it[1])) if it[0] != "기본" else NumFmt.korean(it[1])])
	# if hidden > 0:   # Added: 루프 24회차
		# lines.append("(아직 효과 없는 항목 %d개 숨김)" % hidden)
	# lines.append("")
	# lines.append("기본 전투력   %s" % NumFmt.korean(game.cp()))
	# lines.append("버프 (광고 x%s · 이벤트 x%s · 스킬 x%s)" % [NumFmt.korean(game.ad_buff()), NumFmt.korean(game.event_cp_mult()), NumFmt.korean(game.skill_mult())])
	# lines.append("권장 전투력   %s   (현재 x%s)" % [NumFmt.korean(game.req()), NumFmt.korean(game.ratio())])
	var dlg := AcceptDialog.new()
	dlg.title = "캐릭터 정보"   # Modified: 전투력 상세 → 캐릭터 정보 (장착 슬롯 + 배율)
	# dlg.dialog_text = "\n".join(lines)   # Removed: 아래 라벨로 옮김
	dlg.ok_button_text = "닫기"
	# Modified: C-77 — 가운데 용사(산 외형 그대로), 양옆에 장착한 장비·유물·스킬·펫 그림, 아래에 파티 동료. 전투력 구성 막대는 뺌
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	dlg.add_child(vb)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	vb.add_child(top)
	var cols: Array = []
	for ci in range(3):
		var col: Control = VBoxContainer.new() if ci != 1 else _hero_pic(Vector2(330, 320), 2.8)   # Modified: C-493 (280x270, 1.68)
		top.add_child(col)
		cols.append(col)
	# Removed: for sl in [[0, 0], [0, 4], [2, 1], [2, 3]]:
	# Removed: var id := _best_item(sl[1])
	# Removed: _char_slot(dlg, cols[sl[0]], sl[1], UiTheme.icon(Codex.icon(id), 76) if id != "" else null, str(Codex.item(id)["name"]) if id != "" else "", Codex.color(id) if id != "" else Color.WHITE)
	for ek in range(6):   # Modified: C-493 — 여섯 칸 가운데 하나만 보이던 것 → 용사 양옆에 장비 세 칸씩 (장비 화면과 같은 차례)
		_char_slot(dlg, cols[0 if ek < 3 else 2], 0, Codex.worn(game, ek), ek)
	var ttb := _btn(vb, "칭호", func():   # Added: C-533
		dlg.hide()
		dlg.queue_free()
		_title_popup.call_deferred())
	var ttn := Achievements.title(game)
	if ttn != "":
		ttb.text = Achievements.TITLES[ttn][0]
		# Removed: ttb.add_theme_color_override("font_color", Codex.rarities[Achievements.TITLES[ttn][2]]["color"])
		var ttc: Color = Codex.rarities[Achievements.TITLES[ttn][2]]["color"]   # Modified: C-539 — 파란 단추 위 보라·파랑 글자가 안 읽히던 것 → 어두운 바탕에 등급 색 테두리
		for tk in ["font_color", "font_hover_color", "font_pressed_color"]:
			ttb.add_theme_color_override(tk, ttc.lightened(0.15))
		for tk in ["normal", "hover", "pressed"]:
			ttb.add_theme_stylebox_override(tk, UiTheme.box(Color("141a3c"), ttc, 10, 2))
	ttb.custom_minimum_size = Vector2(240, 48)
	ttb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var cpl := Label.new()
	cpl.text = "전투력 %s" % NumFmt.cp(game.cp() * game.ad_buff())   # Modified: C-64 — 위쪽 전투력과 다른 값이던 것   # Modified: C-113 — NumFmt.cp
	cpl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cpl.add_theme_font_size_override("font_size", 28)
	cpl.add_theme_color_override("font_color", UiTheme.GOLD)
	vb.add_child(cpl)
	var stg := GridContainer.new()
	stg.columns = 2
	vb.add_child(stg)
	var stv: Array = ["공격력  Lv %s" % NumFmt.korean(game.stats[0]), "체력  Lv %s" % NumFmt.korean(game.stats[1]), "치명 확률  %s" % PlayerGame.crit_text(game.stats[2]), "치명 피해  +%s%%" % NumFmt.korean(float(game.stats[3]))]
	for sti in range(4):
		var stb := PanelContainer.new()
		stb.add_theme_stylebox_override("panel", UiTheme.box(Color(0.05, 0.07, 0.16, 0.6), Color(0, 0, 0, 0), 8, 0))
		stb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stg.add_child(stb)
		var srw := HBoxContainer.new()
		srw.add_theme_constant_override("separation", 8)
		stb.add_child(srw)
		var sic := TextureRect.new()
		sic.texture = UiTheme.icon("res://assets/icons/stat_%d.png" % sti, 28)
		sic.custom_minimum_size = Vector2(40, 34)
		sic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		srw.add_child(sic)
		var stt := Label.new()
		stt.text = stv[sti]
		srw.add_child(stt)
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.add_theme_constant_override("separation", 6)   # Modified: C-493 (10)
	vb.add_child(prow)
	for ski in range(3):   # Added: C-493 — 스킬도 셋 가운데 하나만 보이던 것
		_char_slot(dlg, prow, 1, game.active_skill(ski), ski)
	var pty := Companions.party(game)
	for pi in range(3):
		var pid: String = pty[pi] if pi < pty.size() else ""
		# Removed: _char_slot(dlg, prow, Companions.SYS, _comp_face(game, pid) if pid != "" else null, str(Companions.info(pid)["name"]) if pid != "" else "", Companions.color(pid) if pid != "" else Color.WHITE)
		_char_slot(dlg, prow, Companions.SYS, pid)   # Modified: C-493
	_char_slot(dlg, prow, 3, _best_item(3))   # Modified: C-493 — 위쪽 칸에서 옮김 (유물은 장착하는 것이 아니라 뺌)
	# Removed: var vb := VBoxContainer.new()   # Added: 장착 슬롯 5칸 — 시스템별 최고 등급을 등급 색 카드로 (상용 캐릭터 창)
	# Removed: dlg.add_child(vb)
	# Removed: var ill := TextureRect.new()   # Added: 용사 일러스트 (assets/hero/hero_illust.png — 진짜 그림으로 교체 가능)
	# Removed: ill.texture = load("res://assets/hero/hero_illust.png")
	# Removed: ill.texture = UiTheme.sprite("hero")   # Modified: 그래픽 개편
	# Removed: ill.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
	# Removed: ill.custom_minimum_size = Vector2(230, 220)   # Modified: C-16 — 가운데 혼자 → 왼쪽, 오른쪽에 요약
	# Removed: ill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Removed: ill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Removed: vb.add_child(ill)
	# Removed: var top := HBoxContainer.new()   # Added: C-16 — 왼쪽 용사, 오른쪽 전투력·능력치
	# Removed: top.add_theme_constant_override("separation", 16)
	# Removed: vb.add_child(top)
	# Removed: top.add_child(ill)
	# Removed: var sv := VBoxContainer.new()
	# Removed: sv.alignment = BoxContainer.ALIGNMENT_CENTER
	# Removed: sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Removed: top.add_child(sv)
	# Removed: var cpl := Label.new()
	# Removed: cpl.text = "전투력 %s" % NumFmt.korean(game.cp())
	# Removed: cpl.text = "전투력 %s" % NumFmt.korean(game.cp() * game.ad_buff())   # Modified: C-64 — 위쪽 전투력과 다른 값이던 것
	# Removed: cpl.add_theme_font_size_override("font_size", 28)
	# Removed: cpl.add_theme_color_override("font_color", UiTheme.GOLD)
	# Removed: sv.add_child(cpl)
	# Removed: var rql := Label.new()
	# Removed: rql.text = "이 스테이지 권장 %s" % NumFmt.korean(game.req())
	# Removed: rql.add_theme_color_override("font_color", Color("7be07b") if game.ratio() >= 1.0 else Color("ff7a7a"))
	# Removed: sv.add_child(rql)
	# Removed: rql.visible = game.ratio() < 1.0   # Added: C-64 — 모자랄 때만 (충분할 때는 권장이 더 높아 보여 헷갈림)
	# Removed: var stv: Array = ["공격력  Lv %s" % NumFmt.korean(game.stats[0]), "체력  Lv %s" % NumFmt.korean(game.stats[1]), "치명 확률  %s" % PlayerGame.crit_text(game.stats[2]), "치명 피해  +%s%%" % NumFmt.korean(float(game.stats[3]))]
	# Removed: for sti in range(4):
		# Removed: var srw := HBoxContainer.new()
		# Removed: srw.add_theme_constant_override("separation", 8)
		# Removed: sv.add_child(srw)
		# Removed: var sic := TextureRect.new()
		# Removed: sic.texture = UiTheme.icon("res://assets/icons/stat_%d.png" % sti, 28)
		# Removed: sic.custom_minimum_size = Vector2(32, 28)
		# Removed: sic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		# Removed: srw.add_child(sic)
		# Removed: var stt := Label.new()
		# Removed: stt.text = stv[sti]
		# Removed: srw.add_child(stt)
	# Removed: var slots := HBoxContainer.new()
	# Removed: slots.add_theme_constant_override("separation", 6)
	# Removed: vb.add_child(slots)
	# Removed: for si in range(PlayerGame.SYSTEM_NAMES.size()):
		# Removed: var bk := -1
		# Removed: for kk in range(Formulas.GRADE_COUNT):
			# Removed: if game.holdings[si][kk] > 0:
				# Removed: bk = kk
		# Removed: var pc := PanelContainer.new()
		# Removed: var st := UiTheme.tex("card_white", 8, 6)
		# Removed: st.modulate_color = GRADE_COLORS[bk].darkened(0.25) if bk >= 0 else Color("2a3350")
		# Removed: pc.add_theme_stylebox_override("panel", st)
		# Removed: pc.custom_minimum_size = Vector2(108, 96)
		# Removed: var cv := VBoxContainer.new()
		# Removed: cv.alignment = BoxContainer.ALIGNMENT_CENTER
		# Removed: pc.add_child(cv)
		# Removed: var ipath := "res://assets/icons/sys_%d.png" % si
		# Removed: if ResourceLoader.exists(ipath):
			# Removed: var ic := TextureRect.new()
			# Removed: ic.texture = UiTheme.icon(ipath)   # Modified: 그래픽 개편
			# Removed: ic.custom_minimum_size = Vector2(32, 32)
			# Removed: ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			# Removed: ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			# Removed: cv.add_child(ic)
		# Removed: var sl := Label.new()
		# Removed: sl.text = "%s\n%s" % [PlayerGame.SYSTEM_NAMES[si], PlayerGame.GRADE_NAMES[bk] if bk >= 0 else "비어 있음"]
		# Removed: if (Codex.SYS.has(si) or si == Companions.SYS) and bk >= 0:   # Modified: 루프 11회차 — 동료도 N~EX ("고급" 옛 이름 정리)   # Added: 장비·유물은 도감 등급 이름·색
			# Removed: sl.text = "%s\n%s" % [PlayerGame.SYSTEM_NAMES[si], Codex.rarities[Codex.rarity_of_grade(bk)]["name"]]
			# Removed: st.modulate_color = Codex.rarities[Codex.rarity_of_grade(bk)]["color"].darkened(0.3)
		# Removed: sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Removed: sl.add_theme_color_override("font_color", Color.WHITE)
		# Removed: cv.add_child(sl)
		# Removed: slots.add_child(pc)
	# Removed: var ft := Label.new()   # Added: 편성 요약 — 시스템별 편성 아이템 그림 + 효과 합계 (누르면 그 시스템 화면)
	# Removed: ft.text = "편성  (전투력 x%s · 골드 획득 x%s · 도감 x%s%s)" % [NumFmt.korean(Items._mult(game, 0)), NumFmt.korean(Items._mult(game, 1)), NumFmt.korean(Items.codex_mult(game)), (" · 파티 시너지 +%d%%" % int(Items.SYNERGY_PCT * 100.0) if Items.synergy(game) else "") + (" · 오프라인 x%s" % NumFmt.korean(Items.offline_mult(game)) if Items.offline_mult(game) > 1.0 else "") + (" · 보스 피해 x%s" % NumFmt.korean(Items.boss_mult(game)) if Items.boss_mult(game) > 1.0 else "")]   # Modified: 시너지·오프라인
	# Removed: ft.text = "편성  전투력 x%s · 골드 x%s · 도감 x%s%s" % [NumFmt.korean(Items._mult(game, 0)), NumFmt.korean(Items._mult(game, 1)), NumFmt.korean(Items.codex_mult(game)), (" · 파티 시너지 +%d%%" % int(Items.SYNERGY_PCT * 100.0) if Items.synergy(game) else "") + (" · 오프라인 x%s" % NumFmt.korean(Items.offline_mult(game)) if Items.offline_mult(game) > 1.0 else "") + (" · 보스 피해 x%s" % NumFmt.korean(Items.boss_mult(game)) if Items.boss_mult(game) > 1.0 else "")]   # Modified: 시너지·오프라인   # Modified: C-24 — 글 줄임
	# Removed: ft.add_theme_color_override("font_color", UiTheme.GOLD)
	# Removed: ft.visible = not Items.SYS.is_empty()   # Added: 개별 아이템 편성이 없으면 숨김 (펫까지 도감으로)
	# Removed: vb.add_child(ft)
	# Removed: var frow := HBoxContainer.new()
	# Removed: vb.add_child(frow)
	# Removed: for fs in Items.SYS:
		# Removed: var fsn: String = PlayerGame.SYSTEM_NAMES[fs]
		# Removed: var team := Items.team(game, fs)
		# Removed: for fi in range(Items.SLOTS[fs]):
			# Removed: var fb := _btn(frow, "", func(): dlg.hide(); _open_page(fsn))
			# Removed: fb.custom_minimum_size = Vector2(52, 52)
			# Removed: fb.tooltip_text = fsn
			# Removed: if fi < team.size():
				# Removed: var fkv: PackedStringArray = str(team[fi]).split("_")
				# Removed: fb.icon = load("res://assets/icons/item_%d_%s.png" % [fs, fkv[1]])
				# Removed: fb.icon = UiTheme.icon(Items.icon(fs, int(fkv[0]), int(fkv[1])))   # Modified: 등급 단계별 그림   # Modified: 그래픽 개편
				# Removed: fb.expand_icon = true
				# Removed: fb.modulate = GRADE_COLORS[int(fkv[0])].lightened(0.7)   # 그림이 어두워지지 않게 연하게
				# Removed: fb.tooltip_text = "%s · %s" % [fsn, Items.name_of(fs, int(fkv[0]), int(fkv[1]))]
			# Removed: else:
				# Removed: fb.text = "+"
				# Removed: fb.modulate = Color(0.6, 0.6, 0.7)
		# Removed: if fs != Items.SYS[-1]: (빈 상수 배열이라 구문 오류 — 펫까지 도감으로 옮겨 Items.SYS 가 비었음)
		# Removed: frow.add_child(VSeparator.new())   # Modified
	# Removed: var stl := Label.new()   # Added: 루프 12회차 — 장르 공통 능력치 요약 (배율 목록 위)
	# Removed: var st: Array = game.stats
	# Removed: var esum := {}
	# Removed: for cs in Codex.SYS:
		# Removed: for it in Codex.list(cs):
			# Removed: if Codex.copies(game, it["id"]) > 0:
				# Removed: esum[it["effect"]] = float(esum.get(it["effect"], 0.0)) + Codex.value(game, it["id"])
	# Removed: var eparts: Array = []
	# Removed: for e in range(Codex.EFFECT_NAMES.size()):
		# Removed: if esum.has(e):
			# Removed: eparts.append("%s +%.1f%%" % [Codex.EFFECT_NAMES[e], float(esum[e]) * 100.0])
	# Removed: stl.text = "전투력 %s\n공격력 Lv%s · 체력 Lv%s · 치명 확률 %.1f%% · 치명 피해 +%s%%\n도감 효과: %s" % [NumFmt.korean(game.cp()), NumFmt.korean(st[0]), NumFmt.korean(st[1]), 0.1 * float(st[2]), NumFmt.korean(float(st[3])), ", ".join(eparts) if not eparts.is_empty() else "없음"]
	# Removed: stl.text = "도감 효과: " + (", ".join(eparts) if not eparts.is_empty() else "없음")   # Modified: C-16 — 전투력·능력치는 위 요약으로
	# Removed: stl.text = "  ".join(eparts)   # Modified: C-16 — 전투력·능력치는 위 요약으로   # Modified: C-24 — 글 줄임
	# Removed: stl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Removed: stl.custom_minimum_size = Vector2(564, 0)   # Added: C-15 — 폭이 없으면 한 글자씩 줄바꿈한 높이로 창이 커져 [닫기]가 화면 밖으로 나가던 버그
	# Removed: stl.add_theme_color_override("font_color", UiTheme.GOLD)
	# Removed: vb.add_child(stl)
	# Removed: vb.add_child(stl)
	# Removed: stl.visible = false   # Modified: C-45 — 숫자가 너무 많음: 큰 항목 여섯 개만
	# Removed: var dh := Label.new()
	# Removed: dh.text = "전투력 계산 (곱하는 배율)"
	# Removed: dh.text = "어디서 강해졌나 (모두 곱한 값이 전투력)"   # Modified: C-16
	# Removed: dh.text = "전투력 구성"   # Modified: C-16   # Modified: C-24 — 글 줄임
	# Removed: dh.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	# Removed: vb.add_child(dh)
	# Removed: var dl := Label.new() / dl.text = "\n".join(lines) / vb.add_child(dl)
	# Removed: var rows: Array = game.cp_breakdown().filter(func(x): return x[0] != "기본" and float(x[1]) > 1.005)   # Added: C-16 — 효과 없는 x1 은 숨김
	# Removed: rows.sort_custom(func(x, y): return float(x[1]) > float(y[1]))
	# Removed: dh.visible = not rows.is_empty()   # 막 시작한 게임은 아직 배율이 없음
	# Removed: rows = rows.slice(0, 6)   # Added: C-45
	# Removed: dh.visible = not rows.is_empty()
	# Removed: var bg := GridContainer.new()
	# Removed: bg.columns = 2
	# Removed: bg.add_theme_constant_override("h_separation", 20)
	# Removed: bg.add_theme_constant_override("v_separation", 8)
	# Removed: vb.add_child(bg)
	# Removed: for r in rows:   # 막대 = 전투력에 보탠 몫 (곱셈이라 로그로 비교, 가장 큰 항목이 꽉 참)
		# Removed: var rv := VBoxContainer.new()
		# Removed: rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: rv.add_theme_constant_override("separation", 2)
		# Removed: bg.add_child(rv)
		# Removed: var rh := HBoxContainer.new()
		# Removed: rv.add_child(rh)
		# Removed: var rn := Label.new()
		# Removed: rn.text = r[0]
		# Removed: rn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: rh.add_child(rn)
		# Removed: var rx := Label.new()
		# Removed: rx.text = "x" + NumFmt.korean(r[1])
		# Removed: rx.add_theme_color_override("font_color", UiTheme.GOLD)
		# Removed: rh.add_child(rx)
		# Removed: var rb := ProgressBar.new()
		# Removed: rb.show_percentage = false
		# Removed: rb.custom_minimum_size = Vector2(0, 8)
		# Removed: rb.max_value = log(float(rows[0][1]))
		# Removed: rb.step = 0.0001
		# Removed: rb.value = log(float(r[1]))
		# Removed: rv.add_child(rb)
	# Removed: var bfl := Label.new()
	# Removed: bfl.text = "지금 걸린 버프: 광고 x%s · 이벤트 x%s · 스킬 x%s" % [NumFmt.korean(game.ad_buff()), NumFmt.korean(game.event_cp_mult()), NumFmt.korean(game.skill_mult())]
	# Removed: bfl.text = "버프  광고 x%s · 이벤트 x%s · 스킬 x%s" % [NumFmt.korean(game.ad_buff()), NumFmt.korean(game.event_cp_mult()), NumFmt.korean(game.skill_mult())]   # Modified: C-24 — 글 줄임
	# Removed: bfl.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	# Removed: vb.add_child(bfl)
	# Removed: vb.add_child(bfl)
	# Removed: bfl.visible = false   # Modified: C-45
	add_child(dlg)
	dlg.confirmed.connect(dlg.queue_free)
	dlg.canceled.connect(dlg.queue_free)
	dlg.popup_centered()


func _hero_pic(sz: Vector2, k: float) -> Control:   # Added: C-77 — 산 외형을 입은 용사
	var hc := Control.new()
	hc.custom_minimum_size = sz
	hc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hc.draw.connect(func(): battle_view.draw_hero(hc, Vector2(hc.size.x * 0.5, hc.size.y - 6.0), k, game.owned))
	return hc


func _best_item(sys: int) -> String:   # Added: C-77 — 그 종류에서 쓰고 있는 것 (전투 화면과 같은 기준: 등급 → 강화)
	var best := ""
	for it in Codex.list(sys):
		if Codex.copies(game, it["id"]) > 0 and (best == "" or [it["rarity"], Codex.lv(game, it["id"])] > [Codex.item(best)["rarity"], Codex.lv(game, best)]):
			best = it["id"]
	return best


# Removed: func _char_slot(dlg: Window, parent: Node, sys: int, ic: Texture2D, nm: String, col: Color) -> void:   # Added: C-77 — 캐릭터 정보의 장착 칸, 누르면 그 화면으로
# Removed: 	var sb := Button.new()
# Removed: 	_tile(sb, Vector2(132, 130), 76)
# Removed: 	sb.text = nm if nm != "" else "비어 있음"
# Removed: 	sb.icon = ic if ic != null else UiTheme.icon("res://assets/icons/sys_%d.png" % sys, 60)
# Removed: 	_tile_look(sb, col, ic != null)
# Removed: 	_tile_state(sb, PlayerGame.SYSTEM_NAMES[sys], false, -1.0)
# Removed: 	sb.modulate = Color.WHITE if ic != null else Color(0.6, 0.6, 0.7)
# Removed: 	sb.pressed.connect(func():
# Removed: 		dlg.hide()
# Removed: 		dlg.queue_free()
# Removed: 		_open_page(PlayerGame.SYSTEM_NAMES[sys]))
# Removed: 	parent.add_child(sb)
func _char_slot(dlg: Window, parent: Node, sys: int, id: String, k := 0) -> void:   # Modified: C-493 — 이름 대신 그림과 별, k 는 칸 번호 / Added: C-77 — 캐릭터 정보의 장착 칸, 누르면 그 화면으로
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
	if id == "":   # 빈 칸: 장비는 부위 그림자, 스킬은 기본 스킬, 나머지는 메뉴 그림
		if sys == 0:
			_ghost(sb, Codex.icon(Codex.items.filter(func(x): return int(x["system"]) == 0 and EQ_SLOTS[k][1].has(x["shape"]))[0]["id"]), 74)
		elif sys == 1:
			_base_skill_tile(sb, k)
		else:
			_ghost(sb, "res://assets/icons/sys_%d.png" % sys, 48)
	sb.pressed.connect(func():
		dlg.hide()
		dlg.queue_free()
		_open_page(PlayerGame.SYSTEM_NAMES[sys]))
	parent.add_child(sb)


func _layout_page(open: bool) -> void:
	# Removed: 가로 화면용 — 열리면 전투 화면을 BATTLE_H_PAGE 로 낮추고 왼쪽 칩을 숨기던 것
	# main_area.size_flags_vertical = Control.SIZE_FILL if open else Control.SIZE_EXPAND_FILL
	# battle_view.custom_minimum_size.y = BATTLE_H_PAGE if open else 300.0
	# battle_view.size_flags_vertical = Control.SIZE_FILL if open else Control.SIZE_EXPAND_FILL
	# for c in side_extra: c.visible = not open
	# Modified: 세로 화면 장르 표준 — 전투 화면은 열림·닫힘과 상관없이 같은 높이(BATTLE_H_PORTRAIT), 그 아래를 메뉴 패널(열림) 또는 퀘스트·소식(닫힘)이 채움
	main_area.size_flags_vertical = Control.SIZE_FILL if open else Control.SIZE_EXPAND_FILL
	# Removed: battle_view.custom_minimum_size.y = BATTLE_H_PORTRAIT
	battle_view.custom_minimum_size.y = battle_h(size.y)   # Modified: C-598
	# Removed: var big := open and page_big and page_title.text != HOME_PAGE   # Added: C-78
	var full: bool = page_title.text == "소환"   # Added: C-119 — 소환은 언제나 화면 가득
	var big := open and (page_big or full) and page_title.text != HOME_PAGE
	main_area.visible = not big
	if quest_card != null and (quest_card.get_parent() == page_area) != big:   # Added: C-124 — 크게 볼 때도 퀘스트 진행도와 [받기] 는 탭 바 위에 남김
		if quest_at < 0:
			quest_at = quest_card.get_index()
		for qc in [quest_card, event_card]:
			qc.reparent(page_area if big else main_area)
		if not big:
			main_area.move_child(quest_card, quest_at)
			main_area.move_child(event_card, quest_at + 1)
	banner_pics = banner_pics.filter(func(q): return is_instance_valid(q))   # Added: C-634 — 닫힌 패키지 창의 그림이 남아 오류가 나던 것
	for bp in banner_pics:   # Added: C-122
		bp.custom_minimum_size.y = bp.get_meta("big") if big else bp.get_meta("small", 92)   # Modified: C-132 — small
	# Removed: page_big_btn.visible = page_title.text != HOME_PAGE
	page_big_btn.visible = page_title.text != HOME_PAGE and not full   # Modified: C-119
	# Removed: page_big_btn.text = "작게" if page_big else "크게"
	page_big_btn.text = ""   # Modified: C-204
	page_big_btn.icon = UiTheme.icon("res://assets/art/%s.png" % ("ui_down" if page_big else "ui_up"), 24)
	page_big_btn.tooltip_text = "작게" if page_big else "크게"
	# Removed: battle_view.size_flags_vertical = Control.SIZE_FILL
	battle_view.size_flags_vertical = Control.SIZE_FILL if open else Control.SIZE_EXPAND_FILL   # Modified: C-43 — 메뉴를 닫으면 아래 절반이 빈 상자이던 것 → 전투를 크게
	# hint.visible = not open   # Removed
	hint.visible = not open or page_title.text == HOME_PAGE   # Modified: 기본 탭(성장)에서도 안내 글 (소식 칸이 빈 띠로 남던 것)
	# msg_box.visible = not open   # Added / Removed
# Removed: 	msg_box.visible = not open or page_title.text == HOME_PAGE   # Modified: 기본 탭(성장)일 땐 소식 칸도 보임 (안내·공지)
	# Removed: msg_box.visible = not open   # Modified: C-39 — 퀘스트 줄과 겹치는 얇은 목표 줄
	msg_box.visible = false   # Modified: C-43
	msg_box.size_flags_vertical = Control.SIZE_FILL if open else Control.SIZE_EXPAND_FILL   # Added
	# Removed: page_close_btn.visible = page_title.text != HOME_PAGE   # Added
	# Removed: page_close_btn.text = "전투 보기" if page_title.text == HOME_PAGE else "✕ 닫기"   # Modified: C-44 — 전투를 크게 보는 버튼 (성장을 한 번 더 눌러야만 하던 것)
	page_close_btn.text = "전투 보기" if page_title.text == HOME_PAGE else ""   # Modified: C-204 / C-44
	page_close_btn.icon = null if page_title.text == HOME_PAGE else UiTheme.icon("res://assets/art/ui_close.png", 24)
	page_close_btn.tooltip_text = "" if page_title.text == HOME_PAGE else "닫기"
	if gift_btn != null:
		gift_btn.visible = not open and Daily.gift_wait(game) >= 0.0
	if more_grid != null:   # Added: 페이지를 열면 더보기 격자는 접고, 더보기 안 메뉴면 [더보기]를 강조
		more_grid.visible = false
		var in_more := false
		for m in MENU_MORE:
			if page_title.text == m or GROUPS.get(m, []).has(page_title.text):
				in_more = true
		# more_btn.modulate = UiTheme.GOLD if open and in_more else Color.WHITE   # Removed
		_set_tab_on(more_btn, open and in_more)   # Modified: 금색 테두리 강조
		_more_hl = open and in_more   # Added: 격자를 접을 때 돌아갈 강조 상태
	for nm in menu_btns:   # 열린 메뉴 버튼 강조
		# menu_btns[nm].modulate = UiTheme.GOLD if open and (page_title.text == nm or GROUPS.get(nm, []).has(page_title.text)) else Color.WHITE   # Modified: 묶음 안 페이지면 묶음 버튼 강조 / Removed
		_set_tab_on(menu_btns[nm], open and (page_title.text == nm or GROUPS.get(nm, []).has(page_title.text)))   # Modified: 버튼 전체 금색 물들이기 → 금색 테두리 + 금색 글자 (아이콘 색은 그대로)


func _set_tab_on(b: Button, on: bool) -> void:   # Added: 선택된 탭 강조 — 금색 테두리 틀 + 금색 글자 (아이콘을 물들이지 않음)
# Removed: 	var fr: Panel = b.get_node_or_null("SelFrame")
# Removed: 	if fr == null:
# Removed: 		if not on:
# Removed: 			return
# Removed: 		fr = Panel.new()
# Removed: 		fr.name = "SelFrame"
# Removed: 		var sb := StyleBoxFlat.new()
# Removed: 		sb.bg_color = Color(1.0, 0.85, 0.3, 0.12)
# Removed: 		sb.border_color = UiTheme.GOLD
# Removed: 		sb.set_border_width_all(3)
# Removed: 		sb.set_corner_radius_all(4)
# Removed: 		fr.add_theme_stylebox_override("panel", sb)
# Removed: 		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
# Removed: 		fr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
# Removed: 		b.add_child(fr)
# Removed: 		b.move_child(fr, 0)
# Removed: 	fr.visible = on
# Removed: 	if on:
# Removed: 		b.add_theme_color_override("font_color", UiTheme.GOLD)
# Removed: 	else:
# Removed: 		b.remove_theme_color_override("font_color")
	# Modified: C-39 — 메뉴·나누기 버튼이 강화 버튼과 똑같은 파란색이라 구분이 안 되던 것 → 짙은 탭, 고른 것만 금색 테두리
	if b.get_meta("tab_on", -1) == int(on):
		return
	b.set_meta("tab_on", int(on))
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, UiTheme.tex("tab_on" if on else "tab_off"))
	b.add_theme_color_override("font_color", UiTheme.GOLD if on else Color("c3cbf0"))


func _flat(b: Button) -> void:   # Added: C-39 — 켜고 끄는 고르기 버튼: 꺼지면 짙은 칸, 켜지면 금색
	for st in ["normal", "hover"]:
		b.add_theme_stylebox_override(st, UiTheme.tex("tab_off"))
	for st in ["pressed", "hover_pressed"]:   # Added: C-204 — 고른 칸도 탭과 같은 모양 (금색은 눌러야 할 단추에만)
		b.add_theme_stylebox_override(st, UiTheme.tex("tab_on"))
	for fcn in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(fcn, UiTheme.GOLD)


var _more_hl := false   # Added: 지금 열린 페이지가 더보기 안 메뉴인지 (금색 강조 복원용)
var _tab_hidden := {}   # Added: 메뉴 이름 → 지난번 숨김 여부 (개방 알림용)


func _apply_tab_open(gm) -> void:
	for t in TAB_OPEN:
		var c := _find_page(t[0])
		if c == null:
			continue
		# Removed: var hide: bool = not (gm.best >= t[1] and gm.day >= t[2]) and not gm.ended and gm.loops == 0
		# Removed: var hide: bool = not (gm.best >= t[1] and gm.day >= t[2]) and not gm.ended and not (t[0] == "특성" and gm.loops > 0)
		var hide: bool = not (gm.best >= t[1] and gm.day >= t[2]) and not gm.ended and not (TAB_LOOP.has(t[0]) and gm.loops >= TAB_LOOP[t[0]])   # Modified: C-608   # Modified: C-31 — 첫 환생에 남은 메뉴가 한꺼번에 열려 특성 안내가 묻히던 것 → 특성만
		var ptc := c.get_parent() as TabContainer   # Modified: 묶음 안의 탭도 지원
		var pcur := ptc.current_tab   # Added: C-274
		ptc.set_tab_hidden(ptc.get_tab_idx_from_control(c), hide)
		if not hide and ptc.current_tab != pcur:   # Added: C-274 — 잠긴 길드 화면을 보는 중에 열리면 엔진이 다음 탭(스킬)으로 넘기던 것
			ptc.current_tab = pcur
		if side_btns.has(t[0]):   # Added: G-6 — 아직 안 열린 탭의 왼쪽 빠른 아이콘도 숨김
			side_btns[t[0]].visible = not hide
		if _tab_hidden.get(t[0], false) and not hide and _ready_done:   # Added: 숨겨졌던 메뉴가 열리는 순간 배너 + 다음 개방 목표 (상용 공통)
			# Removed: var nxt := ""
			# Removed: var nb := 1 << 30
			# Removed: for t2 in TAB_OPEN:   # 아직 안 열린 스테이지 조건 중 가장 가까운 것
			# Removed: 	if gm.best < t2[1] and t2[1] < nb:
			# Removed: 		nb = t2[1]
			# Removed: 		nxt = "   (다음: [%s] %s 달성 시)" % [t2[0], Formulas.label(t2[1])]
			# Removed: battle_view.banner("새 메뉴 개방!  [%s]%s" % [t[0], nxt])
			battle_view.banner("%s 개방" % t[0])   # Modified: C-31 — 글 줄임
			_sfx("enhance")
		var was: bool = _tab_hidden.get(t[0], true)
		_tab_hidden[t[0]] = hide
		if hide and not was and page_area.visible and page_title.text == t[0]:   # Added: C-72 — 보던 메뉴가 잠기면(새 게임·불러오기) 닫음
			_close_page.call_deferred()
		if t[0] == "강화":
			for si in range(enh_cards.size()):
				enh_cards[si].visible = not hide
				enh_titles[si].visible = not hide
		if t[0] == "옵션":
			for si in range(opt_rows.size()):
				opt_titles[si].visible = not hide
				for r in opt_rows[si]:
					r.visible = not hide
		if menu_btns.has(t[0]):
			# Removed: menu_btns[t[0]].visible = not hide   # Added: 메뉴 버튼도 같은 조건으로 점진 공개
			_menu_lock(t[0], t[1] if hide else 0)   # Modified: C-161 — 숨김 → 자물쇠
	for g in GROUPS:   # Added: 묶음 버튼은 안의 페이지가 하나라도 열리면 보임
		var gc := tabs.get_node_or_null(g) as TabContainer
		if gc != null and menu_btns.has(g):
			# Removed: var any_open := false
			var open_n := 0   # Modified: C-51
			for i in range(gc.get_tab_count()):
				if not gc.is_tab_hidden(i):
					# Removed: any_open = true
					open_n += 1
			# Removed: menu_btns[g].visible = any_open
			# Removed: menu_btns[g].visible = open_n > 0
			_menu_lock(g, 0 if open_n > 0 else TAB_OPEN.filter(func(x): return x[0] == GROUPS[g][0])[0][1])   # Modified: C-161 — 숨김 → 자물쇠 (탭 자리가 밀리지 않게)
			gc.tabs_visible = open_n > 1   # Added: C-51 — 하나뿐인 탭 줄은 숨김
	for si in range(enh_titles.size()):   # Added: C-51 — [도감] 하나만 남은 나누기 줄도 숨김
		enh_titles[si].get_parent().visible = enh_titles[si].visible or opt_titles[si].visible
		for tb: Button in [enh_titles[si], opt_titles[si]]:   # Added: C-175 — 옵션 탭을 연 채 [새 게임] 하면 탭만 숨고 화면이 비던 것 → 첫 탭으로
			if not tb.visible and tb.get_meta("on_seg", false):
				(tb.get_parent().get_child(0) as Button).pressed.emit()
	for mg: GridContainer in [more_btn.get_parent(), more_grid]:   # Added: 비판 평가 C-13 — 아직 안 열린 메뉴만큼 오른쪽이 비던 것 (격자는 빈 열도 자리를 차지함)
		mg.columns = maxi(1, mg.get_children().filter(func(x): return x.visible).size())


func _draw_lock(ci: CanvasItem, m: Vector2, z: float, shut: bool) -> void:   # Added: C-168 — 자물쇠 (z: 크기, shut: 잠김)
	var hinge := m + (Vector2(0, -5) if shut else Vector2(8, -7)) * z
	for o: Array in [[Color(0.05, 0.05, 0.14), 3.0], [UiTheme.GOLD if shut else Color("9aa3c0"), 0.0]]:   # 테두리 먼저
		ci.draw_arc(hinge, 6.0 * z, PI, TAU, 12, o[0], 3.5 * z + o[1] * 2.0, true)
		ci.draw_rect(Rect2(m - Vector2(9, 5) * z, Vector2(18, 14) * z).grow(o[1]), o[0])
	ci.draw_circle(m + Vector2(0, 2) * z, 2.5 * z, Color(0.05, 0.05, 0.14))


func _menu_lock(nm: String, stage: int) -> void:   # Added: C-161 — 아직 안 열린 메뉴: 어둡게 + 자물쇠 (stage 0 이면 열림)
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
			# Removed: var m := Vector2(k.size.x / 2.0 + 16.0, k.size.y * 0.42)
			# Removed: for o: Array in [[Color(0.05, 0.05, 0.14), 3.0], [UiTheme.GOLD, 0.0]]:   # 테두리 먼저
			# Removed: k.draw_arc(m - Vector2(0, 5), 6.0, PI, TAU, 12, o[0], 3.5 + o[1] * 2.0, true)
			# Removed: k.draw_rect(Rect2(m - Vector2(9, 5), Vector2(18, 14)).grow(o[1]), o[0])
			# Removed: k.draw_circle(m + Vector2(0, 2), 2.5, Color(0.05, 0.05, 0.14)))
			_draw_lock(k, Vector2(k.size.x / 2.0 + 16.0, k.size.y * 0.42), 1.0, true))   # Modified: C-168 — 옵션 잠금과 함께 씀
		b.add_child(k)
	k.visible = stage > 0


var _icons_done := false   # Added: 탭 아이콘은 첫 갱신에서 한 번만 적용 (탭이 모두 만들어진 뒤)
var _seen_dg := -1   # Added: 새 던전 개방 알림용 (개방된 던전 수)
var _ready_done := false   # Added: _ready 완료 여부 (자동 저장 보호)
var _last_cp := -1.0   # Added: 전투력 상승 알림용 직전 기본 전투력
var _seen_world := -1   # Added: 마지막으로 확인한 소환 풀 월드 (개방 알림용)


var _ticking := false   # Added: C-426 — 0.1초마다 도는 자동 갱신인지
var _tick_n := 0
var _badge := {}


func _due(k: int) -> bool:   # Added: C-426 — 무거운 묶음은 자동 갱신 다섯 번에 한 번씩 번갈아 (누른 때는 늘 전부)
	return not _ticking or _tick_n % 5 == k


func _refresh_ach(gm: PlayerGame) -> void:   # Added: C-527 — _refresh 에서 떼어 냄
	var al: Array = []
	var al_done: Array = []   # Added: 달성한 업적은 아래로 (남은 업적이 먼저 보이게)
	var apr_seen := {}   # Added: 루프 40회차
	for a in Achievements.list(gm):
		# Removed: al.append("%s %s" % ["✔" if gm.ach_done.has(a[0]) else "·", a[1]])
		if gm.ach_done.has(a[0]):
			al_done.append("✔ %s" % a[1])   # Modified
		else:
			# Removed: al.append("· %s" % a[1])
			var apr := Achievements.progress(gm, a[0])   # Modified: 루프 40회차 — 미달성 업적에 지금 진행 표시
			var afam: String = str(a[0]).split("_")[0]   # 같은 종류(stage·world·tier…)는 첫 미달성 줄에만
			# Removed: if apr != "" and apr_seen.has(afam): apr = ""
			if apr_seen.has(afam):   # Modified: 루프 66회차 — 같은 종류의 뒷단계는 줄로 쓰지 않고 개수만 (장르 공통 연속 업적)
				apr_seen[afam][1] += 1
				continue
			apr_seen[afam] = [al.size(), 0]
			# Removed: al.append("· %s%s" % [a[1], "  (%s)" % apr if apr != "" else ""])
			al.append("· %s%s" % [a[1], "   %s" % apr if apr != "" else ""])   # Modified: C-24 — 글 줄임
	for af in apr_seen:   # Added: 루프 66회차
		if apr_seen[af][1] > 0:
			# Removed: al[apr_seen[af][0]] += "  · 뒤로 %d단계" % apr_seen[af][1]
			pass   # Modified: C-24 — 글 줄임
	var ach_total := Achievements.list(gm).size()   # Added: 루프 66회차 — 줄 수가 아니라 전체 업적 수
	al.append_array(al_done)
	# ach_label.text = "달성 %d / %d (업적마다 칭호 + 다이아 100)%s\n%s" % [gm.ach_done.size(), ach_total, ("   방금 달성: " + ", ".join(gm.last_ach)) if gm.last_ach.size() > 0 else "", "\n".join(al)]   # Modified: 루프 66회차 — 분모를 전체 업적 수로   # Removed: UI-6 — 356자 글 덩어리
	# Removed: ach_label.text = "달성 %d / %d (업적마다 칭호 + 다이아 100)%s" % [gm.ach_done.size(), ach_total, ("   방금 달성: " + ", ".join(gm.last_ach)) if gm.last_ach.size() > 0 else ""]   # Modified: UI-6 — 머리글만, 목록은 카드
	# Removed: ach_label.text = "달성 %d / %d" % [gm.ach_done.size(), ach_total]   # Modified: UI-6 — 머리글만, 목록은 카드   # Modified: C-24 — 글 줄임
	ach_label.text = "달성 %d / %d" % [Achievements.got(gm), ach_total]   # Modified: C-258
	ach_bar.max_value = ach_total   # Added: C-132
	# Removed: ach_bar.value = gm.ach_done.size()
	ach_bar.value = Achievements.got(gm)   # Modified: C-258
	_ach_got_fill(gm)   # Added: C-223
	if "\n".join(al) != ach_sig:   # Added: UI-6 — 바뀔 때만 다시 그림 (refresh 0.1초마다)
		ach_sig = "\n".join(al)
		for ch in ach_box.get_children():
			ch.queue_free()
		var ach_rows: Array = Achievements.list(gm)   # Added: C-62 — 종류마다 다음 단계만 골라, 거의 다 된 것부터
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
		for a in ach_rows:   # Modified: C-62 / C-29 — 글 줄 → 이름·진행 막대·보상 그림 (끝난 것은 접고 머리글 개수로)
			if not apr_seen.has(str(a[0]).split("_")[0]) or gm.ach_done.has(a[0]):
				continue
			apr_seen.erase(str(a[0]).split("_")[0])
			_ach_tile(gm, a)   # Modified: C-144 — 얇은 줄 → 메달 카드
			# Removed: var h := HBoxContainer.new()
			# Removed: h.add_theme_constant_override("separation", 12)
			# Removed: _card(ach_box).add_child(h)
			# Removed: var ai := TextureRect.new()
			# Removed: # Removed: ai.texture = UiTheme.icon("res://assets/icons/tab_업적.png", 44)
			# Removed: ai.texture = UiTheme.icon("res://assets/%s.png" % ACH_ICON.get(str(a[0]).split("_")[0], "icons/tab_업적"), 44)   # Modified: C-48 — 모두 같은 트로피 → 종류별 그림
			# Removed: ai.custom_minimum_size.x = 52
			# Removed: ai.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			# Removed: h.add_child(ai)
			# Removed: var mid := VBoxContainer.new()
			# Removed: mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			# Removed: mid.alignment = BoxContainer.ALIGNMENT_CENTER
			# Removed: h.add_child(mid)
			# Removed: var top := HBoxContainer.new()
			# Removed: mid.add_child(top)
			# Removed: var nl := Label.new()
			# Removed: nl.text = a[1]
			# Removed: nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			# Removed: top.add_child(nl)
			# Removed: var pl := Label.new()
			# Removed: pl.text = Achievements.progress(gm, a[0]).trim_prefix("지금 ")
			# Removed: pl.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
			# Removed: top.add_child(pl)
			# Removed: var rt := Achievements.ratio(gm, a[0])
			# Removed: if rt >= 0.0:
			# Removed: var pb := ProgressBar.new()
			# Removed: pb.show_percentage = false
			# Removed: pb.max_value = 1.0
			# Removed: pb.step = 0.001
			# Removed: pb.value = rt
			# Removed: pb.custom_minimum_size.y = 10
			# Removed: mid.add_child(pb)
			# Removed: var gc := HBoxContainer.new()
			# Removed: gc.custom_minimum_size.x = 76
			# Removed: h.add_child(gc)
			# Removed: _chips(gc, [[["cur_gem"], Achievements.REWARD]], 30)
		# Removed: for ln in al:
		# Removed: var cl := Label.new()
		# Removed: cl.text = str(ln).substr(2)
		# Removed: cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Removed: var done := str(ln).begins_with("✔")
		# Removed: cl.add_theme_color_override("font_color", UiTheme.TEXT_DIM if done else Color(1, 0.86, 0.4))
		# Removed: if done:
		# Removed: cl.text = "✔ " + cl.text
		# Removed: _card(ach_box).add_child(cl)


func _refresh() -> void:
	if not is_inside_tree():   # Added: C-579 — 연출이 뜬 채 게임을 끄면 닫히면서 다음 창을 열려다 오류가 나던 것
		return
	if not _ticking:   # Added: C-636 — 소환·구매 직후 게임이 강제로 꺼지면 최대 60초치가 사라지던 것 → 누른 뒤 2초 안에 저장
		_autosave = maxf(_autosave, 58.0)
	var gm := game
	_bgm_world(Formulas.world_of(gm.g))   # Added: C-456
	var dg_open := 0
	for o in Dungeons.OPEN:
		if gm.max_g >= o:
			dg_open += 1
	if _seen_dg >= 0 and dg_open > _seen_dg:   # Added: 새 던전 개방 배너
		# Removed: battle_view.banner("새 던전 개방!  [%s]  — [모험] 메뉴의 던전에서 소탕하세요" % Dungeons.NAMES[dg_open - 1])
		battle_view.banner("새 던전 개방!  %s" % Dungeons.NAMES[dg_open - 1])   # Modified: C-24 — 글 줄임
	_seen_dg = dg_open
	if _seen_world < 0:
		_seen_world = gm.pool_world()
	elif gm.pool_world() > _seen_world:   # Added: 월드 개방 → 신규 소환 등급 알림
		_seen_world = gm.pool_world()
		_sfx("world")   # Added
		_buzz(120)   # Added: C-553
		# Removed: battle_view.banner("월드 %d 개방!  소환 최고 [%s] 등급 · 소환 레벨 상한 %d" % [_seen_world, _gname(gm.pool_top()), gm.sumlv_cap()])   # Modified: 루프 18회차 — N~EX 이름
		# Removed: battle_view.banner("월드 %d 개방!  [%s] 등급 등장" % [_seen_world, _gname(gm.pool_top())])   # Modified: 루프 18회차 — N~EX 이름   # Modified: C-24 — 글 줄임
		pass   # Modified: 루프 18회차 — N~EX 이름   # Modified: C-24 — 글 줄임   # Modified: C-24 — 글 줄임
		if _ready_done:   # Added: 신규 캐릭터 공개 창 (성공 방치형 공통 — 새 지역 = 새 동료 소개)
			# Removed: _world_reveal(_seen_world)
			_pending_reveal = _seen_world   # Modified: 다른 창이 열려 있으면 닫힌 뒤에 띄움
	if _pending_reveal > 0 and not _modal_open():
		_world_reveal(_pending_reveal)
		_pending_reveal = 0
	if _due(0):   # Modified: C-426
		_apply_tab_open(gm)
	if not _ticking or _tick_n % 2 == 1:   # Added: C-501 — 0.1초마다 몰리던 일을 두 번에 나눔
		_refresh_stage()   # Added: C-121
	if side_bg.visible:   # Added: C-424
		side_bg.texture = UiTheme.backdrop(gm.pool_world())
	var cpn := gm.cp()   # Added: 기본 전투력이 0.5% 이상 오르면 알림 (버프·환생 하락은 제외)
	if _last_cp > 0.0 and cpn > _last_cp * 1.005:
		battle_view.cp_up((cpn / _last_cp - 1.0) * 100.0)
	_last_cp = cpn
	var auto_sys: Array = []   # Added: 이번에 자동 편성한 시스템 (알림 한 줄로)
	for ns in Items.SYS:   # Added: 새 아이템 발견 알림 (처음 갱신 때는 기준만 잡음)
		var newl: Array = []
		var seen: Dictionary = _seen_items.get(ns, {})
		for nk in range(Formulas.GRADE_COUNT):
			for nv in range(Items.VARIANTS):
				if Items.count(gm, ns, nk, nv) > 0 and not seen.has(Items.key(nk, nv)):
					seen[Items.key(nk, nv)] = true
					newl.append(Items.name_of(ns, nk, nv))
		if not gm.formation.has(str(ns)) and not seen.is_empty():   # Added: 처음 얻은 시스템은 자동 편성 (한 번도 편성한 적 없을 때만 — 직접 비운 편성은 그대로)
			Items.auto_form(gm, ns)
			auto_sys.append(PlayerGame.SYSTEM_NAMES[ns])
		if _seen_items.has(ns) and not newl.is_empty():
			# Removed: battle_view.toast("도감 [%s] 새로 발견!  %s%s" % [PlayerGame.SYSTEM_NAMES[ns], newl[-1], " 외 %d종" % (newl.size() - 1) if newl.size() > 1 else ""])
			battle_view.toast("NEW [%s]  %s%s" % [PlayerGame.SYSTEM_NAMES[ns], newl[-1], " 외 %d종" % (newl.size() - 1) if newl.size() > 1 else ""])   # Modified: C-24 — 글 줄임
		_seen_items[ns] = seen
	if not auto_sys.is_empty():
		# Removed: battle_view.toast("도감 [%s] %s 자동 편성 완료" % [auto_sys[0], "·".join(auto_sys)])
		battle_view.toast("도감 [%s] 자동 편성" % auto_sys[0])   # Modified: C-53 — 글 줄임
	_refresh_extras(gm)   # Added: 우편함·빠른 사냥·일일 상점·길드
	if _due(1):   # Added: C-426
		_badge = Badges.menus(gm)
		for bi in range(enh_titles.size()):   # Added: C-537 — 첫 탭(도감·편성)의 점
			_dot_on(enh_titles[bi].get_parent().get_child(0), _badge.has(PlayerGame.SYSTEM_NAMES[bi] + "_0"))
	# Removed: var badge := Badges.menus(gm)
	var badge := _badge   # Added: 받을 보상이 있는 메뉴에 빨간 점
	for nm in menu_dots:
		# Removed: menu_dots[nm].visible = badge.has(nm)
		menu_dots[nm].visible = badge.has(nm) and menu_btns[nm].get_meta("lock", "") == ""   # Modified: C-161
		for sub in GROUPS.get(nm, []):   # Added: G-1 — 묶음 안 메뉴에 점이 있으면 묶음 버튼에도
			# Removed: if badge.has(sub):
			if badge.has(sub) and not _tab_hidden.get(sub, false):   # Modified: C-241 — 아직 안 열린 탭은 뺌
				menu_dots[nm].visible = true
	var any_free := false   # Added: FREE 딱지 — 시스템별 무료 소환, [소환]은 하나라도 있으면
	for si in range(PlayerGame.SYSTEM_NAMES.size()):
		var fr: bool = Ads.free_pull_ready(gm, si)
		any_free = any_free or fr
		if menu_free.has(PlayerGame.SYSTEM_NAMES[si]):
			menu_free[PlayerGame.SYSTEM_NAMES[si]].visible = fr
	if menu_free.has("소환"):
		menu_free["소환"].visible = any_free
	for g in GROUPS:   # Added: G-1 — 묶음 안 시스템이 무료 소환 가능하면 묶음 버튼에 FREE
		if menu_free.has(g):
			var gf := false
			for sub in GROUPS[g]:
				var gsi := PlayerGame.SYSTEM_NAMES.find(sub)
				if gsi >= 0 and Ads.free_pull_ready(gm, gsi):
					gf = true
			menu_free[g].visible = gf
	for nm in menu_free:   # Added: FREE 딱지가 보이면 빨간 점은 숨김 (같은 알림 두 번 — 하단 버튼 줄이 표시투성이였음)
		if menu_free[nm].visible and menu_dots.has(nm):
			menu_dots[nm].visible = false
	var md := false   # Added: 더보기 안 메뉴에 점이 있으면 [더보기]에도 점
	for m in MENU_MORE:
		# Removed: md = md or badge.has(m)
		md = md or menu_dots[m].visible   # Modified: C-321 — 묶음 안쪽 점까지, 잠긴 메뉴는 뺌
	more_dot.visible = md
	# Removed: side_dots["일일"].visible = badge.has("미션")   # Added: 왼쪽 빠른 아이콘 점
	side_dots["일일"].visible = badge.has("일일")   # Modified: C-57 — 그 화면에 받을 것이 있을 때만
	_tab_dots(badge)
	# Removed: side_dots["패스"].visible = Passes.hero_ready(gm)
	side_dots["패스"].visible = badge.has("패스")   # Modified: C-57 — 영웅 보상만 보던 것
	# side_dots["업적"].visible = false
	# Removed: side_dots["이벤트"].visible = false   # Modified: G-4
	side_dots["이벤트"].visible = badge.has("이벤트")   # Modified: C-57 — 늘 꺼져 있던 것
	# Removed: speed_btn.text = ("▶▶ x2" if gm.speed_on else "▶ x1") if gm.owned["speed2x"] else "x2 구매"   # Modified: "▶ x1 (x2 구매)" 는 오른쪽 줄에 너무 김
	speed_btn.text = ("x2" if gm.speed_on else "x1") if gm.owned["speed2x"] else "구매"   # Modified: C-199 — 화살표는 그림으로
	_chip_lit(speed_btn, gm.owned["speed2x"] and gm.speed_on)   # Added: C-199
	if not _icons_done:
		_icons_done = true
		_apply_tab_icons()
	# Removed: btn_demon.disabled = gm.demon_bought or gm.max_g <= 9 * Formulas.STAGES
	btn_demon.visible = not gm.demon_bought and gm.max_g > 9 * Formulas.STAGES and shop_tab == "추천"   # Modified: C-46 — 못 사는 동안은 숨김
	# top.text = "VIP %d   " ... # Removed: 재화 칩으로 분리
	# top.text = "VIP %d  |  %d일차  환생 %d회" % [gm.vip_level(), gm.day, gm.loops]   # Removed: 프로필 두 줄로 나눔
	var hl: Array = gm.hero_level()   # Added: 용사 레벨·경험치
	# Removed: profile_name.text = "%s Lv.%d   VIP %d" % [gm.nick, hl[0], gm.vip_level()]   # Modified: 닉네임
	profile_name.text = "%s Lv.%d%s" % [gm.nick, hl[0], "   VIP %d" % gm.vip_level() if gm.vip_level() > 0 else ""]   # Modified: C-203 — 0 은 숨김 / 닉네임
	profile_name.add_theme_font_size_override("font_size", 15 if gm.nick.length() > 5 else 18)   # Added: C-552 — 여덟 글자 이름에 VIP 까지 붙으면 윗줄이 넘침
	# profile_name.text = "용사 Lv.%d   VIP %d" % [hl[0], gm.vip_level()]   # Removed   # Modified: 치트 이름 삭제, 레벨 표시
	exp_bar.value = hl[1]
	if _seen_level >= 0 and hl[0] > _seen_level:
		battle_view.flash("LEVEL UP!  Lv.%d" % hl[0])   # 레벨 업은 잦아서 작은 효과로
		# _sfx("enhance")   # Removed: 켜자마자·자주 울려서 시끄러움 (사용자 지적)
	_seen_level = hl[0]
	# Removed: top.text = "%d일차 · 환생 %d회 · 승급 %d단" % [gm.day, gm.loops, gm.tier]   # Added
	top.text = "%d일차%s%s" % [gm.day, " · 환생 %d회" % gm.loops if gm.loops > 0 else "", " · 승급 %d단" % gm.tier if gm.tier > 0 else ""]   # Modified: C-203 — 0 은 숨김
	# Removed: chip_gold.text = NumFmt.korean(gm.gold)
	_roll_to(chip_gold, gm.gold)   # Modified: C-464
	# Removed: gold_rate.text = "+%s/분" % NumFmt.korean(gm.gold_per_min())   # Added
	gold_rate.text = "+%s/분" % NumFmt.korean(gm.gold_per_min())   # Added
	if _vip_seen < 0:   # Added: C-190
		_vip_seen = gm.vip_level()
	gold_rate.visible = gm.best >= 100 or gm.loops > 0   # Added: C-184 — 첫 3분은 나아갈수록 줄어들기만 하는 숫자라 뺌
	# Removed: chip_gem.text = NumFmt.korean(floorf(gm.gems))   # Modified: C-117 — "96.2"
	# Removed: if not battle_view.in_contest():
	if not battle_view.in_contest() and not _gem_hold:   # Modified: C-304 — 룰렛·주사위가 멈추기 전에도 / C-296 — 싸움이 끝나기 전에 보상 다이아가 먼저 오르던 것
		# Removed: chip_gem.text = NumFmt.korean(floorf(gm.gems))
		_roll_to(chip_gem, gm.gems)   # Modified: C-464
	# Removed: chip_stone.text = NumFmt.korean(gm.stones)
	_roll_to(chip_stone, gm.stones)   # Modified: C-464
	# Added: C-552 — 긴 이름·VIP·큰 숫자가 겹치면 윗줄이 넘쳐 화면 전체가 오른쪽으로 밀려 잘리던 것 → 그때만 분당 골드를 숨김 (20 은 깜빡임 방지)
	if gold_rate.visible and (safe_root.get_child(0) as Control).get_combined_minimum_size().x > size.x - 24.0 - (20.0 if _rate_hid else 0.0):
		gold_rate.visible = false
	_rate_hid = not gold_rate.visible
	chip_won.text = NumFmt.korean(gm.won)
	var r := gm.ratio()
	var next_boss := (gm.g + CheatModel.BOSS_EVERY - 1) / CheatModel.BOSS_EVERY * CheatModel.BOSS_EVERY   # Added: 다음(또는 현재) 보스 이름
	# Removed: world_label.text = "%s  |  다음 보스: %s (%s)" % [WorldData.world_name(Formulas.world_of(gm.g)), ...]
	world_label.text = "%s  |  다음 보스: %s (%s)" % [WorldData.world_name(Formulas.world_of(gm.g)), WorldData.boss_name(next_boss), Formulas.label(next_boss)]   # Modified: 엔딩 뒤 월드 11·"11-50" 대신 마지막 월드
	# Removed: line_label.text = gm.last_boss_line
	line_label.text = ""   # Modified: C-24 — 글 줄임
	# Removed: ticker_label.text = "\n".join(gm.ticker_log.slice(maxi(0, gm.ticker_log.size() - 2)))
	ticker_label.text = ""   # Modified: C-24 — 글 줄임
	ticker_label.visible = ticker_label.text != "" and not page_area.visible   # Added: 비어 있으면 줄 숨김 (세로 공간 절약)   # Modified: 아래 패널이 열려 있으면 숨김
	line_label.visible = line_label.text != "" and not page_area.visible
	_tint(ticker_label, "font_color", UiTheme.TEXT_DIM)   # Modified: C-527
	_tint(line_label, "font_color", UiTheme.TEXT_DIM)   # Modified: C-527
	if _cur() == info_box.get_parent():   # Added: 정보 탭은 보고 있을 때만 갱신   # Modified: G-19 — 글은 카드 상자 안
		var itx := Info.text(gm)
		if itx != info_label.text:   # Added: G-19 — 글이 바뀔 때만 카드 다시
			info_label.text = itx
			for c in info_box.get_children():
				if c != info_label:
					c.queue_free()
			for blk in itx.split("\n\n", false):
				var ln: PackedStringArray = blk.strip_edges().split("\n", true, 1)
				var ic := _card(info_box)
				var it := Label.new()
				it.text = ln[0].trim_prefix("■").strip_edges()
				_tint(it, "font_color", UiTheme.GOLD)   # Modified: C-527
				it.add_theme_font_size_override("font_size", 18)
				ic.add_child(it)
				# Removed: if ln.size() > 1:
				if ln.size() > 1:
					var rates := HBoxContainer.new()   # Added: C-42 — "N: 91%" 글 줄 → 등급 색 칸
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
						# Removed: rl.add_theme_stylebox_override("normal", UiTheme.box(Color(rk[0]["color"]).darkened(0.68), rk[0]["color"], 8, 2))
						rl.add_theme_stylebox_override("normal", UiTheme.box(_deep(Color(rk[0]["color"])), rk[0]["color"], 8, 2))   # Modified: C-221
						rates.add_child(rl)
					ln[1] = "\n".join(rest)
					var ib := Label.new()
					ib.text = ln[1]
					ib.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					ib.custom_minimum_size.x = 600
					ic.add_child(ib)
	for si in range(Formulas.SYSTEM_COUNT):   # Added: 시스템 페이지 갱신
		if _cur() == _find_page(PlayerGame.SYSTEM_NAMES[si]):   # Modified: G-1 — 묶음 안으로 옮겨진 페이지도 찾게   # (래핑 후 탭 노드는 스크롤 컨테이너)
			_refresh_enhance()
			_refresh_options()
			if item_ui.has(si):   # Added: 개별 아이템
				_refresh_items(si)
			if codex_ui.has(si):   # Added: 장비·유물 도감
				_refresh_codex(si)
			if si == Companions.SYS and not comp_ui.is_empty():   # Added: 동료
				_refresh_comp()
			sys_info[si].text = summon_rows[si].text.replace("\n", "   ")
			var parts: Array = []
			for k in range(Formulas.GRADE_COUNT - 1, -1, -1):
				if game.holdings[si][k] > 0:
					parts.append("%s %s장" % [PlayerGame.GRADE_NAMES[k], NumFmt.count(game.holdings[si][k])])
			sys_hold[si].text = "보유: " + (" · ".join(parts) if parts.size() > 0 else "없음")
			if Codex.SYS.has(si) or si == Companions.SYS:   # Added: 장비·유물(·동료)은 도감 등급별 발견 수 (위 도감 머리글과 겹치지 않게 짧게)
				sys_hold[si].text = "소환 등급 확률: N ~ %s 까지 등장" % Codex.rarities[Codex.rarity_of_grade(game.pool_top())]["name"]
	if _cur() == dg_box.get_parent():
		_refresh_dungeons()
	if _cur() == opt_box.get_parent():
		_refresh_options()   # Added: 옵션 탭은 보고 있을 때만 갱신
	if _cur() == enh_box.get_parent():
		_refresh_enhance()   # Added: 강화 탭은 보고 있을 때만 갱신
	# Removed: if _cur() == owned_label.get_parent():   # Added: 보유 탭은 보고 있을 때만 갱신 (C-8)
	# Removed: 	owned_label.text = Roster.owned_text(gm)
	if _cur() != null and _cur().name == "도감":   # Added: 아이템 도감 요약 (발견 수·보너스)
		var ic: Array = []
		var tot := 0
		for cs in Codex.SYS:   # Modified: 도감(장비·펫·유물) + 동료
			var dn := Codex.discovered(gm, cs)
			tot += dn
			ic.append("%s %d/%d" % [PlayerGame.SYSTEM_NAMES[cs], dn, Codex.list(cs).size()])
		tot += Companions.discovered(gm)
		ic.append("동료 %d/%d" % [Companions.discovered(gm), Companions.all.size()])
		var cr := Items.codex_ready(gm)   # Added: 도감 달성 보상 버튼
		var cn := 0   # Modified: P-9 — 끝없이 이어지는 단계
		while gm.codex_claimed.has(cn):
			cn += 1
		codex_btn.disabled = cr < 0
		# Removed: codex_btn.modulate = UiTheme.GOLD.lightened(0.4) if cr >= 0 else Color.WHITE
		_hl(codex_btn, cr >= 0)
		var cgsum := 0.0   # 받을 수 있는 단계 합계
		# Removed: for ci in range(Items.CODEX_GOALS.size()):
		# Removed: if not gm.codex_claimed.has(ci) and Items.discovered_all(gm) >= Items.CODEX_GOALS[ci]:
		# Removed: cgsum += Items.CODEX_GEMS[ci]
		# Removed: codex_btn.text = "도감 보상 받기! (다이아 %d)" % int(cgsum) if cr >= 0 else ("다음 도감 보상: %d종 (다이아 %d)" % [Items.CODEX_GOALS[cn], Items.CODEX_GEMS[cn]] if cn >= 0 else "도감 보상 모두 받음")
		# Removed: codex_btn.text = "도감 보상   다이아 %d" % int(cgsum) if cr >= 0 else ("%d종 달성   다이아 %d" % [Items.CODEX_GOALS[cn], Items.CODEX_GEMS[cn]] if cn >= 0 else "도감 보상 모두 받음")   # Modified: C-24 — 글 줄임
		# Removed: codex_btn.text = "도감 보상  %s" % NumFmt.korean(cgsum) if cr >= 0 else ("%d종 달성  %s" % [Items.CODEX_GOALS[cn], NumFmt.korean(Items.CODEX_GEMS[cn])] if cn >= 0 else "도감 보상 모두 받음")   # Modified: C-370 — _mid_icon 이 그림을 값 앞에
		# Removed: codex_btn.text = "%s   도감 보상" % NumFmt.korean(cgsum) if cr >= 0 else ("%s   %d종 달성" % [NumFmt.korean(Items.CODEX_GEMS[cn]), Items.CODEX_GOALS[cn]] if cn >= 0 else "도감 보상 모두 받음")   # Modified: C-369 — 다이아 그림 바로 옆에 수량
		# Removed: codex_btn.text = "도감 보상   %s" % NumFmt.korean(cgsum) if cr >= 0 else ("%d종 달성   %d" % [Items.CODEX_GOALS[cn], Items.CODEX_GEMS[cn]] if cn >= 0 else "도감 보상 모두 받음")   # Modified: C-217 — 다이아는 그림으로
		var cgi := 0   # Modified: P-9
		var cgp := Items.codex_score(gm)
		while Items.codex_goal(cgi) <= cgp:
			if not gm.codex_claimed.has(cgi):
				cgsum += Items.codex_gems(cgi)
			cgi += 1
		# Removed: codex_btn.text = "도감 보상  %s" % NumFmt.korean(cgsum) if cr >= 0 else "%d / %d점  %s" % [cgp, Items.codex_goal(cn), NumFmt.korean(Items.codex_gems(cn))]
		codex_btn.text = "도감 보상  %s" % NumFmt.korean(cgsum) if cr >= 0 else "다음 보상  %s" % NumFmt.korean(Items.codex_gems(cn))   # Modified: C-410 — 점수는 위 막대에
		codex_btn.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26) if cr >= 0 or cn >= 0 else null
		_mid_icon(codex_btn)   # Added: C-370
		# Removed: item_codex_label.text = "■ 아이템 도감  발견 ... (1종당 전투력 ...)" (옛 개별 아이템 도감)
		# Removed: item_codex_label.text = "■ 도감  발견 %d/%d  ·  %s\n  아이템마다 고유 효과 · 중복은 조각 → 색 별 강화 (각 메뉴에서)" % [tot, Codex.items.size() + Companions.all.size(), " · ".join(ic)]   # Modified
		# Removed: item_codex_label.text = "도감 %d/%d  ·  %s" % [tot, Codex.items.size() + Companions.all.size(), " · ".join(ic)]   # Modified   # Modified: C-24 — 글 줄임
		# Removed: item_codex_label.text = "도감 %d/%d" % [tot, Codex.items.size() + Companions.all.size()]   # Modified: C-30 — 글 나열 → 그림 + 수
		item_codex_label.text = "도감 점수  %d / %d" % [cgp, Items.codex_goal(cgi)]   # Modified: C-410 — 막대는 종류 수, 보상은 점수라 서로 어긋나던 것 (종류 수는 아래 칸에 있음)
		# Removed: (item_codex_label.get_parent() as ProgressBar).value = float(tot) / (Codex.items.size() + Companions.all.size())   # Added: C-312
		(item_codex_label.get_parent() as ProgressBar).value = float(cgp) / Items.codex_goal(cgi)   # Modified: C-410
		mon_label.text = "몬스터 도감   전투력 +%.1f%%" % ((Codex.mon_mult(gm) - 1.0) * 100.0)   # Added: C-575
		for wi in range(world_cells.size()):   # Added: C-578
			var wmb: ProgressBar = world_cells[wi].get_meta("mbar")
			wmb.value = range(wi * 4, wi * 4 + 4).reduce(func(a, i): return a + Codex.mon_lv(gm, i), 0)
			wmb.visible = gm.max_g > wi * Formulas.STAGES
		for cs in codex_tiles:   # Added: C-81
			var cf: int = Companions.discovered(gm) if cs == Companions.SYS else Codex.discovered(gm, cs)
			var ca: int = Companions.all.size() if cs == Companions.SYS else Codex.list(cs).size()
			codex_tiles[cs].text = "%s\n%d/%d" % [PlayerGame.SYSTEM_NAMES[cs], cf, ca]
			_tile_state(codex_tiles[cs], "", false, float(cf) / ca)
		# Removed: C-81 — 위 칸으로
		# if not item_codex_label.has_meta("chips"):
		# 	var chb := HBoxContainer.new()
		# 	chb.add_theme_constant_override("separation", 16)
		# 	item_codex_label.add_sibling(chb)
		# 	item_codex_label.set_meta("chips", chb)
		# _chips(item_codex_label.get_meta("chips"), Codex.SYS.map(func(x): return [["sys_%d" % x], "%d/%d" % [Codex.discovered(gm, x), Codex.list(x).size()]]) + [[["sys_%d" % Companions.SYS], "%d/%d" % [Companions.discovered(gm), Companions.all.size()]]])
		# Removed: item_codex_label.text += "\n  등급 세트 %d/%d  (한 시스템에서 같은 등급 5종 모두 → 세트당 전투력 +%.1f%%, 위 배율에 포함)" % [Items.sets(gm), Items.SYS.size() * Formulas.GRADE_COUNT, Items.SET_PCT * 100.0]   # Added: 등급 세트
	if gm.best != _codex_best or gm.pool_world() != _codex_world:   # Modified: 월드가 열려도 지도 갱신
		_codex_best = gm.best
		_codex_world = gm.pool_world()   # Added
		var cl: Array = []
		for z in WorldData.codex(gm.best):
			# Removed: cl.append("%s %d구역 · %s%s: %s" % [z["world_name"], z["zone"], z["name"], " (월드 보스)" if z["kind"] == "월드 보스" else "", z["line"]])
			cl.append(z["name"])   # Modified: C-24 — 글 줄임
		# Removed: codex_label.text = "\n".join(cl) if cl.size() > 0 else "아직 구역 보스를 처치하지 못했습니다."
		codex_label.text = "처치한 보스 %d" % cl.size()   # Modified: C-24 — 글 줄임
		# var wm: Array = ["■ 월드 지도"]   # Added: 월드 지도 (성공 방치형 공통 — 지나온 월드·지금 위치·잠긴 월드와 열리는 등급)   # Removed: G-20 — 그림 칸으로 대체
		# for w in range(1, Formulas.WORLDS + 1):
		# 	var mark := "✅" if w < gm.pool_world() else ("▶" if w == gm.pool_world() else "🔒")
		# 	# Removed: wm.append(... PlayerGame.GRADE_NAMES[Formulas.max_grade(w)] ...)   (옛 15등급 이름 "[LR+] 등급")
		# 	wm.append("  %s 월드 %d  %s  — 소환 %s 까지%s" % [mark, w, WorldData.world_name(w), Codex.rarities[Codex.rarity_of_grade(Formulas.max_grade(w))]["name"], "  (지금 여기)" if w == gm.pool_world() else ""])   # Modified: 루프 18회차 — 도감 등급 N~EX 로 통일
		# codex_label.text = "\n".join(wm) + "\n\n■ 처치한 구역 보스\n" + codex_label.text   # Removed: G-20 — 월드 목록 글은 위 그림 칸과 겹침 (등급은 칸 안으로)
		# Removed: codex_label.text = "■ 처치한 구역 보스\n" + codex_label.text   # Modified: G-20
		# Removed: codex_label.text = "처치한 구역 보스\n" + codex_label.text   # Modified: G-20   # Modified: C-24 — 글 줄임
		pass   # Modified: G-20   # Modified: C-24 — 글 줄임   # Modified: C-24 — 글 줄임
		for wi in range(world_cells.size()):   # Added: 그림 칸 상태 — 지나온/지금/잠김
			var wcp: PanelContainer = world_cells[wi]
			wcp.get_meta("go").disabled = wi + 1 > gm.pool_world()   # Added: C-334
			var wst := StyleBoxFlat.new()
			wst.bg_color = Color(0, 0, 0, 0)
			wst.set_border_width_all(3 if wi + 1 == gm.pool_world() else 1)
			wst.border_color = UiTheme.GOLD if wi + 1 == gm.pool_world() else Color(0.1, 0.1, 0.15)
			wcp.add_theme_stylebox_override("panel", wst)
			# Removed: wcp.modulate = Color.WHITE if wi + 1 <= gm.pool_world() else Color(0.38, 0.38, 0.45)   # Modified: C-41 — 이름이 읽히게
			var wopen: bool = wi + 1 <= gm.pool_world()   # Added: C-410 — 안 열린 월드는 몬스터를 그림자로, 이름은 ???
			wcp.modulate = Color.WHITE if wopen else Color(0.55, 0.55, 0.65)   # Modified: C-410
			wcp.get_meta("title").text = "%d  %s" % [wi + 1, WorldData.world_name(wi + 1) if wopen else "???"]
			wcp.tooltip_text = "월드 %d  %s" % [wi + 1, WorldData.world_name(wi + 1) if wopen else "???"]
			# Removed: wcp.tooltip_text = "월드 %d  %s\n몬스터: %s" % [wi + 1, WorldData.world_name(wi + 1), " · ".join(BattleView.world_mons(wi + 1).map(func(m): return BattleView.MON_NAMES.get(m, m))) if wi + 1 <= gm.pool_world() else "???"]   # Added: 잠긴 월드는 몬스터 이름을 ??? 로 (발견하는 재미)
			# Removed: wcp.tooltip_text = "월드 %d  %s\n몬스터: %s" % [wi + 1, WorldData.world_name(wi + 1), " · ".join(BattleView.world_mons(wi + 1).map(func(m): return BattleView.mon_name(m, wi + 1))) if wi + 1 <= gm.pool_world() else "???"]   # Added: 잠긴 월드는 몬스터 이름을 ??? 로 (발견하는 재미)   # Modified: C-394
			for wmt in wcp.find_children("*", "TextureRect", true, false):
				if wmt != wcp.get_child(0): wmt.self_modulate = Color.WHITE if wopen else Color(0.02, 0.02, 0.06)   # Added: C-410
				# Removed: wmt.tooltip_text = BattleView.MON_NAMES.get(wmt.get_meta("mon", ""), "") if wi + 1 <= gm.pool_world() else "???"   # Added: 몬스터 그림 툴팁도 잠기면 ???
				wmt.tooltip_text = BattleView.mon_name(wmt.get_meta("mon", ""), wi + 1) if wi + 1 <= gm.pool_world() else "???"   # Added: 몬스터 그림 툴팁도 잠기면 ???   # Modified: C-394
	battle.text = "%s %s   전투력 %s / 권장 %s   (x%s)" % [Formulas.label(gm.g), "[보스]" if gm.is_boss() else "", NumFmt.cp(gm.cp() * gm.ad_buff()), NumFmt.cp(gm.req()), NumFmt.korean(r)]   # Modified: C-113 — NumFmt.cp
	var allies := []   # Added: 함께 싸우는 동료·펫 — 시스템별 최고 등급과 등급 색 (없으면 -1)
	for si in [2, 3, 0]:   # Modified: 0(장비) 추가 — 용사 장비 오라 색 (allies[2])
		var bk := -1
		for kk in range(Formulas.GRADE_COUNT):
			if gm.holdings[si][kk] > 0:
				bk = kk
		allies.append([bk, GRADE_COLORS[bk] if bk >= 0 else Color.WHITE, PlayerGame.GRADE_NAMES[bk] if bk >= 0 else ""])
	var worn_i := Codex.list(0).rfind_custom(func(it): return Codex.copies(gm, it["id"]) > 0)   # Added: C-586 — 용사 빛은 옛 12단계 색(분홍) 대신 가진 장비의 가장 높은 등급 색
	allies[2] = [int(Codex.list(0)[worn_i]["rarity"]), Codex.color(Codex.list(0)[worn_i]["id"]), ""] if worn_i >= 0 else [-1, Color.WHITE, ""]
	var team := []   # Added: 편성한 동료·펫 [그림 경로, 등급 색, 펫인지]
	# Removed: if gm.trial != "solo":   # Added: 편성한 동료 — 일러스트 기반 도트로 함께 싸움
	if true:   # Added: 편성한 동료 — 일러스트 기반 도트로 함께 싸움   # Modified: C-211
		# Removed: for cid in Companions.party(gm): team.append([Companions.sprite(gm, cid), Companions.color(cid), false, 1.55])
		var line_up := Companions.party(gm)   # Modified: C-25 — 딜러·지원 → 힐러 → 탱커 순으로 세움 (탱커가 맨 앞, 힐러가 맨 뒤), 스킬 중이면 역할 색으로 빛남
		for want in [["딜러", "지원"], ["힐러"], ["탱커"]]:
			for cid in line_up:
				if want.has(Companions.role_name(cid)):
					# Removed: team.append([Companions.sprite(gm, cid), Companions.color(cid), false, 1.55, BattleView.ROLE_COLORS[Companions.role_name(cid)] if Companions.active_left(gm, cid) > 0.0 else null])
					team.append([Companions.sprite(gm, cid), Companions.color(cid), false, 2.1, BattleView.ROLE_COLORS[Companions.role_name(cid)] if Companions.active_left(gm, cid) > 0.0 else null, Companions.info(cid)["fx"]])   # Modified: C-453 — 공격 이펙트 / C-340 — 어른 비율 그림에 맞춰 크게
	for cc in gm.comp_casts:   # Added: 동료 스킬 발동 알림
		# Removed: battle_view.skill_pop(cc)
		battle_view.comp_fx(Companions.role_name(cc), _comp_face(gm, cc), str(Companions.info(cc)["skill"]), str(Companions.info(cc)["fx"]).get_slice(" ", 0))   # Modified: C-453 / C-34 — 작은 글자 → 초상화 띠 + 역할별 이펙트
	gm.comp_casts.clear()
	# Removed: for ts in [2, 3]:
	# Removed: if gm.trial != "solo":   # Added: 펫 — 도감에서 가장 좋은 펫(등급 → 강화)이 용사를 따라다님
	if true:   # Added: 펫 — 도감에서 가장 좋은 펫(등급 → 강화)이 용사를 따라다님   # Modified: C-211
		# Removed: var pbest := ""
		# Removed: for pit in Codex.list(3):
		# Removed: 	if Codex.copies(gm, pit["id"]) > 0 and (pbest == "" or [pit["rarity"], Codex.lv(gm, pit["id"])] > [Codex.item(pbest)["rarity"], Codex.lv(gm, pbest)]):
		# Removed: 		pbest = pit["id"]
		var pbest := Codex.pet(gm)   # Modified: C-102 — 고른 펫
		if pbest != "":
			team.append([Codex.icon(pbest), Codex.color(pbest), true])
	# Removed: for ts in [3]:   # Modified: 펫만 (동료는 위)
	for ts in []:   # Modified: 펫은 위 도감 펫
		for tk in Items.team(gm, ts):
			var tkv: PackedStringArray = str(tk).split("_")
			# Removed: if Items.count(gm, ts, int(tkv[0]), int(tkv[1])) > 0 and not (gm.trial == "solo"):
			if Items.count(gm, ts, int(tkv[0]), int(tkv[1])) > 0:   # Modified: C-211
				team.append([Items.icon(ts, int(tkv[0]), int(tkv[1])), GRADE_COLORS[int(tkv[0])], ts == 3])
	var gear := []   # Added: 편성한 장비·유물 그림 — 용사 주위를 떠다님
	for gs in [0, 4]:   # Modified: 펫은 따라다니는 쪽(team) / Added: 장비·유물 도감에서 가장 좋은 것(등급 → 강화) 하나씩
		var gbest := ""
		for git in Codex.list(gs):
			if Codex.copies(gm, git["id"]) > 0 and (gbest == "" or [git["rarity"], Codex.lv(gm, git["id"])] > [Codex.item(gbest)["rarity"], Codex.lv(gm, gbest)]):
				gbest = git["id"]
		if gbest != "":
			gear.append(Codex.icon(gbest))
	for gs in []:   # Modified: 장비·유물 편성은 도감으로 바뀜 (옛: [0, 4])
		for gk in Items.team(gm, gs):
			var gkv: PackedStringArray = str(gk).split("_")
			if Items.count(gm, gs, int(gkv[0]), int(gkv[1])) > 0:
				gear.append(Items.icon(gs, int(gkv[0]), int(gkv[1])))
	# Modified: boss_mult 추가 (보스 피해 펫 표시)
	var fin := gm.finale_sec()   # Added: C-478 — 마지막 전투 35초 동안 마왕의 체력과 시간이 멈춰 있던 것
	var ttl := Achievements.title(gm)   # Added: C-533
	battle_view.update_state({"title": Achievements.TITLES[ttl][0] if ttl != "" else "", "title_col": Codex.rarities[Achievements.TITLES[ttl][2]]["color"] if ttl != "" else Color.WHITE, "nick": gm.nick, "allies": allies, "team": team, "gear": gear, "g": gm.g, "boss": gm.is_boss(), "boss_mult": Codex.boss_mult(gm), "blocked": gm.blocked, "boss_dmg": fin / 35.0 if fin > 0.0 else gm.boss_dmg if gm.boss_g == gm.g else 0.0, "boss_t": fin if fin > 0.0 else gm.boss_t if gm.boss_g == gm.g else 0.0, "boss_lim": gm.boss_limit(), "boss_fails": gm.boss_fails, "boss_left": gm.boss_last[1], "boss_gem": gm.boss_gem, "ratio": gm.ratio(), "dash": r >= CheatModel.DASH_RATIO, "world": Formulas.world_of(mini(gm.g, Formulas.TOTAL)),   # Modified: 엔딩 뒤(g = TOTAL+1)도 마지막 월드로 그림 (월드 11 그림 없음)
			# Removed: "buff": "각성 %d초" % int(gm.buff_cp_left) if gm.buff_cp_left > 0.0 else "질풍 %d초" % int(gm.buff_dash_left) if gm.buff_dash_left > 0.0 else "",   # Added: C-188 — 줄이 새로 생겨 화면이 밀리던 것 → 전투 화면 왼쪽 위
			"buff": "",   # Modified: C-203 — 진행 막대와 겹치던 글 → 오른쪽 열의 칩 (_ev_chips)
			"goblin": gm.event.get("id", "") == "goblin",   # Added: C-188
			"top_world": Formulas.world_of(maxi(gm.max_g, 1)),   # Added: C-446
			# C-211 — 길·시련 없앰
			# Removed: "trial": PlayerGame.TRIALS[gm.trial]["name"] if gm.trial != "" else "",   # Added: C-186
			"stage": Formulas.label(gm.g), "owned": gm.owned, "wall": _at_wall(), "boss_name": WorldData.boss_name(next_boss).trim_prefix(WorldData.world_name(Formulas.world_of(next_boss)) + " "), "world_name": WorldData.world_name(Formulas.world_of(gm.g)), "progress": float(gm.g % CheatModel.BOSS_EVERY) / CheatModel.BOSS_EVERY, "castle": clampf(float(gm.max_g) / Formulas.TOTAL, 0.0, 1.0),   # Added: 마왕성까지의 전체 진행도, 보스 이름(경고·게이지) / Modified: stage·world_name·boss_name 은 엔딩 뒤 "11-1"·"보스" 대신 "10-5000"·마왕
			# Removed: "cp_val": gm.cp() * gm.ad_buff() * gm.skill_mult(),   # Added: 전투력 롤링용 숫자
			"cp_val": gm.cp() * gm.ad_buff(),   # Modified: C-63 — 몇 초짜리 스킬 버프까지 곱해 6배씩 출렁이던 것
			"ts": time_scale,   # Added: 시간 배율 표시용
			"ended": gm.ended and not gm.cutscene_seen,   # Modified: P-24 — 엔딩 화면을 닫을 때까지만   # Added: 엔딩 띠 표시용
			"boss_kind": str(WorldData.zone_info(gm.g).get("kind", "")) if gm.is_boss() else "",   # Added: 구역/월드 보스 구분 연출용
			"cp": NumFmt.cp(gm.cp() * gm.ad_buff()), "dmg_avg": gm.cp() * gm.ad_buff() * gm.skill_mult() * 0.1 * NumFmt.CP_SHOW, "stats": gm.stats})   # Modified: C-23 — 글자("dmg") 대신 평균 피해와 능력치   # Modified: 방치형 구도 전투 화면에 정보 전달, 액티브 스킬 배율 반영   # Modified: C-113 — NumFmt.cp
	bar.max_value = CheatModel.BOSS_EVERY
	bar.value = gm.g % CheatModel.BOSS_EVERY
	var sp := Passes.season_points(gm)
	var done_lv := 0
	for rw in Passes.rows("시즌"):
		if sp >= rw["req"]:
			done_lv += 1
	var gl := 0
	for lv in range(1, 21):
		if Passes.growth_level_open(gm, lv):
			gl += 1
	# Removed: hero_btn.text = "이벤트 영웅 받기 (시즌 포인트 %d 이상, 받은 수 %d명, 전투력 x%.2f)" % [Passes.HERO_POINTS, gm.hero_count, Passes.hero_mult(gm)]
	# Removed: hero_btn.text = "이벤트 영웅  %d점 · %d명 · 전투력 x%.2f" % [Passes.HERO_POINTS, gm.hero_count, Passes.hero_mult(gm)]   # Modified: C-24 — 글 줄임
	# Removed: hero_btn.text = "이벤트 영웅   %s   전투력 x%.2f" % ["받음" if gm.hero_season == gm.season_idx else "%d점" % Passes.HERO_POINTS, Passes.hero_mult(gm)]   # Modified: C-29
	# Removed: hero_btn.text = "이벤트 영웅   %s%s" % ["전투력 +2%   " if gm.hero_count < 5 else "", "받기" if Passes.hero_ready(gm) else "%d / %d" % [mini(sp, Passes.HERO_POINTS), Passes.HERO_POINTS]]   # Modified: C-209 — "500점 전투력 x1.00" 이 무슨 뜻인지 모르던 것
	# Removed: hero_bar[2].text = "이벤트 영웅%s" % ("  전투력 +2%" if gm.hero_count < 5 else "")   # Modified: C-216
	hero_bar[2].text = "전투력 +%d%%" % roundi((Passes.HERO_MULT - 1.0) * 100.0)   # Modified: P-10 / C-332
	hero_bar[0].value = float(sp) / Passes.HERO_POINTS
	hero_bar[1].text = "%d / %d" % [mini(sp, Passes.HERO_POINTS), Passes.HERO_POINTS]
	_hl(hero_btn, Passes.hero_ready(gm))
	# Removed: hero_btn.visible = gm.hero_season != gm.season_idx   # Added: C-62 — 받은 뒤엔 자리만 차지하던 회색 줄
	# Removed: hero_row.visible = gm.hero_season != gm.season_idx   # Modified: C-216
	# Removed: hero_row.visible = gm.hero_season != gm.season_idx   # Modified: C-332 / C-216
	if _due(4):   # Modified: C-426
		hero_row.visible = gm.hero_season != gm.season_idx and not (Passes.ready(gm, "시즌") or Passes.hero_ready(gm))   # Modified: C-422 — 받을 것이 있으면 그 자리에 [모두 받기]
	# Removed: hero_btn.visible = Passes.hero_ready(gm)
	hero_btn.visible = false   # Modified: C-399 — 바로 아래 [모두 받기]가 같이 받음 (금색 단추 둘이 겹치던 것)
	# Removed: if hero_btn.is_visible_in_tree():
	# Removed: if pass_head.is_visible_in_tree():   # Modified: C-62 — 영웅 줄은 받은 뒤 숨으므로 머리글로 판단
	# Removed: if pass_bar.is_visible_in_tree():   # Modified: C-111
	if pass_ui["시즌"]["tab"].is_visible_in_tree():   # Modified: C-210 — 막대가 시즌 칸 안에 있어 성장 패스를 보는 동안 표가 멈춰 있던 것
		for pk in ["시즌", "성장"]:   # Modified: C-527 — 두 패스의 칸 120개를 0.1초마다 다 고치던 것 → 0.5초마다, 번갈아
			if _due(2 if pk == "시즌" else 3):
				_refresh_pass(pk)
		if growth_ban.get_meta("tier", -1) != gm.tier:   # Added: C-378 — 패스를 연 채 자동 승급하면 표만 바뀌고 배너의 단수는 그대로이던 것
			growth_ban.set_meta("tier", gm.tier)
			growth_ban.queue_redraw()
	hero_btn.disabled = not Passes.hero_ready(gm)
	# Removed: pass_label.text = ("시즌 %d [%s] (종료까지 %d일)  시즌 포인트 %d / 2700 → %d단계  |  패스: %s  |  받은 보상 %d개\n성장 패스: 승급 %d단 → %d/20 구간 열림, 구매한 구간 %d개, 받은 보상 %d개\n(시즌 포인트는 일일·주간 미션 포인트가 쌓입니다. 패스는 결제창에서 0원)") % [gm.season_idx + 1, Passes.theme(gm.season_idx), Passes.SEASON_DAYS - (gm.day - 1) % Passes.SEASON_DAYS, sp, done_lv, ["없음", "일반", "슈퍼"][gm.season_owned], gm.season_claimed.size(), gm.tier, gl, gm.growth_bought.size(), gm.growth_claimed.size()] + ("\n" + gm.season_msg if gm.season_msg != "" else "")   # Modified: 시즌 테마·전환 글   # Modified: 루프 49회차 — "28일 주기" 대신 남은 날, 끝 빈 줄 제거
	# Removed: pass_label.text = "시즌 %d [%s]  %d일 남음 · %d / 2700 · 패스 %s" % [gm.season_idx + 1, Passes.theme(gm.season_idx), Passes.SEASON_DAYS - (gm.day - 1) % Passes.SEASON_DAYS, sp, ["없음", "일반", "슈퍼"][gm.season_owned]] + ("\n" + gm.season_msg if gm.season_msg != "" else "")   # Modified: C-24 — 글 줄임
	pass_label.text = "시즌 %d %s  %d일 남음 · %d / 2700점" % [gm.season_idx + 1, Passes.theme(gm.season_idx), Passes.SEASON_DAYS - (gm.day - 1) % Passes.SEASON_DAYS, sp]   # Modified: C-29
	var psp: PackedStringArray = pass_label.text.split("  ", false, 1)   # Added: G-22 — "시즌 n [테마] (종료까지 n일)"만 큰 글로
	pass_head.text = psp[0]
	# Removed: pass_label.text = psp[1] if psp.size() > 1 else ""
	# Removed: pass_label.text = "%d / 2700" % sp   # Modified: C-111
	var pst := Passes.season_step(gm)   # Modified: C-237 — 전체 점수(580 / 2700) → 다음 단계까지
	pass_label.text = "%d단계   %d / %d" % pst if pst[0] < 30 else "30단계"
	if pass_pic.get_meta("sig", "") != str([gm.season_idx, gm.day, gm.owned, pst]):   # 바뀔 때만 다시 그림
		pass_pic.set_meta("sig", str([gm.season_idx, gm.day, gm.owned, pst]))
		pass_pic.queue_redraw()
	# Removed: pass_bar.value = sp
	pass_bar.max_value = pst[2]   # Modified: C-237
	pass_bar.value = pst[1]
	var srows: Array = Passes.rows("시즌")   # Added: 루프 41회차 — 다음 단계 보상 미리보기 (장르 패스는 보상 칸을 보여 줌)
	if done_lv < srows.size():
		var nr: Dictionary = srows[done_lv]
		# Removed: pass_label.text += "\n다음 %d단계 (%d)   무료 %s · 일반 +%s · 슈퍼 +%s" % [done_lv + 1, nr["req"], NumFmt.korean(nr["free"]), NumFmt.korean(nr["normal"]), NumFmt.korean(nr["super"])]
		pass   # Modified: C-29 — 보상표가 보여 줌
	# Removed: if gm.league_tier < 0 and League.unlocked(gm) and league_label.is_visible_in_tree():   # Added: C-163 — 띠 하나와 [입장] 뿐이던 빈 화면 → 열면 바로 참가   # P-26 — 리그 없앰 (상대가 모두 가짜이고 내 전투력에 맞춰 만들어져 순위에 뜻이 없음)
		# League.start(gm)
	# if not gm.league_result.is_empty() and league_label.is_visible_in_tree() and not battle_view.in_contest():   # Added: C-213 — 정산 결과가 어디에도 안 나오던 것
		# _league_result.call_deferred(gm.league_result)
		# gm.league_result = []
	# league_box.visible = gm.league_tier >= 0   # Added: C-116 — 게임을 초기화하면 지난 시상대가 남던 것
	# league_enter_btn.visible = gm.league_tier < 0   # Added: 루프 34회차 — 이미 입장했으면 숨김
	# # Removed: league_enter_btn.disabled = not League.unlocked(gm)
	# league_enter_btn.disabled = not League.unlocked(gm)
	# # Removed: lg_ui["duel"].visible = gm.league_tier >= 0   # Added: C-110
	# # Removed: lg_ui["duel"].disabled = League.duel_left(gm) <= 0
	# # Removed: _hl(lg_ui["duel"], League.duel_left(gm) > 0)
	# # Removed: var foes := League.foes(gm)   # Modified: C-155
	# var foes := League.foes(gm)   # Modified: C-155
	# lg_ui["foes"].visible = not foes.is_empty()
	# var bf := League.best_foe(gm)   # Added: C-235
	# for k in range(foes.size()):
		# var fb: Button = lg_ui["foes"].get_child(k).find_children("*", "Button", true, false)[0]
		# # Removed: fb.text = "대전"   # 다이아 숫자만 적으면 내는 값으로 읽힘 → 보상은 그림 위에 +n
		# fb.text = "대전" if League.duel_left(gm) > 0 else "내일 다시"   # Modified: C-314 — 하루 횟수를 다 쓰면 다른 화면처럼 / 다이아 숫자만 적으면 내는 값으로 읽힘 → 보상은 그림 위에 +n
		# fb.disabled = League.duel_left(gm) <= 0
		# # Removed: _hl(fb, not fb.disabled)
		# _hl(fb, not fb.disabled and k == bf)   # Modified: C-235 — 셋 다 금색이던 것 → 가장 나은 상대만
		# (fb.get_meta("pic") as Control).queue_redraw()
	# if gm.league_tier < 0:
		# # Removed: league_label.text = "1-300에 닿으면 브론즈 리그에 입장할 수 있습니다. 이 리그의 다른 참가자는 모두 봇입니다."
		# # Removed: league_label.text = "1-300부터 입장. 상대는 모두 봇입니다."   # Modified: C-24 — 글 줄임
		# # Removed: league_head.text = "리그 입장 전"   # Added: G-21
		# league_head.text = "리그"   # Modified: C-27
		# league_label.text = "" if League.unlocked(gm) else "1-300 개방"
		# lg_ui["cnt"].text = ""
		# lg_ui["zone"].text = ""   # Added: C-213
	# else:
		# var rk := League.rank(gm)
		# # Removed: var rv := League.rival_power(gm)
		# # Modified: 루프 33회차 — "라이벌 [봇]까지 x없음 (1위)" 처럼 뜻이 깨지던 줄 정리
		# # Removed: league_label.text = "%s 리그  내 순위 %d / 100%s   (1~10위 승급, 91위 이하 강등. 정산까지 %d일)\n%s   |   정산 %d회 · 승급 %d회 · 1위 %d회\n%s" % [League.NAMES[gm.league_tier], rk + 0, " (강등 위험!)" if rk >= 91 and gm.league_tier > 0 else "", Daily.week_days_left(gm), (("바로 위 라이벌까지 전투력 x%s" % NumFmt.korean(rv / League.power(gm))) if rv > 0.0 else "앞선 라이벌 없음 (1위)") + ("\n이 순위 정산 보상: 소환권 %d · 다이아 %s" % [int(League.reward_for(rk, gm.league_tier)[0]), NumFmt.korean(League.reward_for(rk, gm.league_tier)[1])]), gm.league_settles, gm.league_up, gm.league_firsts, gm.last_settle + "\n" + "\n".join(League.rival_lines(gm))]   # Modified: 치트 5인방 상태 추가 / Modified: 루프 47회차 — 정산 보상 미리보기
		# # Removed: league_label.text = "%s 리그  내 순위 %d / 100%s   (10위까지 승급 · 정산 %d일 전)\n%s   |   정산 %d회 · 승급 %d회 · 1위 %d회\n%s" % [League.NAMES[gm.league_tier], rk + 0, " (강등 위험!)" if rk >= 91 and gm.league_tier > 0 else "", Daily.week_days_left(gm), (("다음 순위까지 x%s" % NumFmt.korean(rv / League.power(gm))) if rv > 0.0 else "1위") + ("\n정산 보상  소환권 %d · 다이아 %s" % [int(League.reward_for(rk, gm.league_tier)[0]), NumFmt.korean(League.reward_for(rk, gm.league_tier)[1])]), gm.league_settles, gm.league_up, gm.league_firsts, gm.last_settle + "\n" + "\n".join(League.rival_lines(gm))]   # Modified: 치트 5인방 상태 추가 / Modified: 루프 47회차 — 정산 보상 미리보기   # Modified: C-24 — 글 줄임
		# var lrw := League.reward_for(rk, gm.league_tier)   # Modified: C-27 — 보상은 그림으로 (소환권은 정산 때 다이아 100씩으로 들어옴)
		# _chips(lg_ui["chips"], [[["cur_gem"], float(lrw[0]) * Unlocks.TICKET_GEMS + float(lrw[1])]])
		# # Removed: league_head.text = "%s 리그" % League.NAMES[gm.league_tier].replace(" 리그", "")
		# league_head.text = "%s 리그  %d위" % [League.NAMES[gm.league_tier].replace(" 리그", ""), rk]   # Modified: C-110
		# # Removed: league_label.text = "다음 순위까지 x%s" % NumFmt.korean(rv / League.power(gm)) if rv > 0.0 else ""
		# # Removed: league_label.text = "정산 %d일 전" % Daily.week_days_left(gm) + ("   다음 순위 x%s" % NumFmt.korean(rv / League.power(gm)) if rv > 0.0 else "")   # Modified: C-110
		# # Removed: var gap_r := rv / League.power(gm)   # Added: C-208 — "다음 순위 x1.02" → "5위까지 전투력 +2%"
		# # Modified: C-371 — 상대도 내 성장의 90% 만큼 따라 커서(League.pace) "+4.7%" 라던 순위가 실제로는 +58% 였음 → 틀린 수를 빼고 승급 기준
		# league_label.text = "정산 %d일 전" % Daily.week_days_left(gm) + ("   10위까지 승급" if rk > 10 and gm.league_tier < 7 else "")
		# # Removed: league_label.text = "정산 %d일 전" % Daily.week_days_left(gm) + ("   %d위까지 전투력 %s" % [rk - 1, "x" + NumFmt.korean(gap_r) if gap_r >= 10.0 else "+%s%%" % _short_pct((gap_r - 1.0) * 100.0)] if rv > 0.0 else "")
		# # Removed: lg_ui["cnt"].text = "%d위\n정산 %d일 전" % [rk, Daily.week_days_left(gm)]
		# # Removed: lg_ui["cnt"].text = "%d / %d" % [League.duel_left(gm), League.DUEL_N]   # Modified: C-110 — 다른 배너처럼 남은 횟수
		# lg_ui["cnt"].text = "대전  %d / %d" % [League.duel_left(gm), League.DUEL_N]   # Modified: C-208 / C-110
		# # Removed: league_label.text = "%s 리그  내 순위 %d / 100%s   (정산 %d일 전)\n%s\n%s" % [League.NAMES[gm.league_tier], rk + 0, " (강등 위험!)" if rk >= 91 and gm.league_tier > 0 else "", Daily.week_days_left(gm), (("다음 순위까지 x%s" % NumFmt.korean(rv / League.power(gm))) if rv > 0.0 else "1위") + ("\n정산 보상  소환권 %d · 다이아 %s" % [int(League.reward_for(rk, gm.league_tier)[0]), NumFmt.korean(League.reward_for(rk, gm.league_tier)[1])]), gm.last_settle]   # Modified: 치트 5인방 상태 추가 / Modified: 루프 47회차 — 정산 보상 미리보기   # Modified: C-24 — 글 줄임   # Modified: C-24 — 글 줄임
		# # Removed: var lgl: PackedStringArray = league_label.text.split("\n", true, 1)   # Added: G-21 — 첫 줄의 "리그 · 순위"만 큰 글로
		# # Removed: var lgp: PackedStringArray = lgl[0].split("   (", true, 1)
		# # Removed: league_head.text = lgp[0]
		# # Removed: league_label.text = ("(" + lgp[1] + "\n" if lgp.size() > 1 else "") + (lgl[1] if lgl.size() > 1 else "")
		# # Removed: var lb_lines: Array = ["\n■ 순위표"]   # Added: 루프 70회차 — 1~3위 + 내 앞뒤
		# var zup := rk <= 10 and gm.league_tier < 7   # Added: C-213
		# lg_ui["zone"].text = "승급권" if zup else "강등권" if rk >= 91 and gm.league_tier in range(1, 7) else ""
		# lg_ui["zone"].add_theme_color_override("font_color", Color("8fe58a") if zup else Color("ff8a7a"))
		# lg_ui["pic"].texture = UiTheme.icon("res://assets/icons/league_%d.png" % gm.league_tier, 128)
		# var lb_lines: Array = ["\n순위표"]   # Added: 루프 70회차 — 1~3위 + 내 앞뒤   # Modified: C-24 — 글 줄임
		# var lb_prev := 0
		# for lbr in League.board(gm):
			# if lbr[0] - lb_prev > 1:
				# lb_lines.append("   …")
			# lb_prev = lbr[0]
			# lb_lines.append("%s%d위  %s  전투력 %s" % ["▶ " if lbr[3] else "   ", lbr[0], lbr[1], NumFmt.cp(lbr[2])])   # Modified: C-113 — NumFmt.cp
		# # league_label.text += "\n" + "\n".join(lb_lines)   # Removed: UI-7 — 글 덩어리
		# var lsig := str(League.board(gm))   # Added: UI-7 — 순위표 카드 (바뀔 때만 다시 그림)
		# if lsig != league_sig:
			# league_sig = lsig
			# for ch in league_box.get_children():
				# ch.queue_free()
			# _podium(league_box, League.board(gm).slice(0, 3))   # Added: C-98
			# var lprev := 3   # Modified: C-98 — 0 → 3
			# for lbr in League.board(gm).slice(3):   # Modified: C-98 — 1~3위는 시상대에
				# # Removed: C-314 — 1~3위는 시상대에 따로 있어 "…" 줄이 필요 없고, 그 높이만큼 마지막 줄이 잘리던 것
				# # if lbr[0] - lprev > 1:
				# # 	var gap := Label.new()
				# # 	gap.text = "   …"
				# # 	league_box.add_child(gap)
				# lprev = lbr[0]
# # Removed: 				var row := HBoxContainer.new()
# # Removed: 				_card(league_box).add_child(row)
# # Removed: 				for cell in [["%d위" % lbr[0], 72], [str(lbr[1]), 0], ["전투력 " + NumFmt.korean(lbr[2]), 0]]:
# # Removed: 					var cl := Label.new()
# # Removed: 					cl.text = cell[0]
# # Removed: 					cl.custom_minimum_size.x = cell[1]
# # Removed: 					if cell[1] == 0:
# # Removed: 						cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
# # Removed: 					if lbr[3]:
# # Removed: 						cl.add_theme_color_override("font_color", Color(1, 0.86, 0.4))
# # Removed: 					elif lbr[0] <= 3:
# # Removed: 						cl.add_theme_color_override("font_color", [Color("ffd75e"), Color("d8e0ea"), Color("e0a070")][lbr[0] - 1])
# # Removed: 					row.add_child(cl)
				# _rank_row(league_box, str(lbr[0]), League.BOARD_NAMES.find(str(lbr[1]).rstrip("0123456789")), str(lbr[1]), "", NumFmt.cp(lbr[2]), lbr[3])   # Modified: C-47   # Modified: C-113 — NumFmt.cp
	if ach_box.is_visible_in_tree() or ach_sig == "":   # Modified: C-528 — 누를 때도 볼 때만 (옛 조건: not _ticking or 보임) / C-527 — 안 보일 때도 0.1초마다 업적 76개를 다섯 번 세던 것
		_refresh_ach(gm)
	var ar := Daily.attend_reward(gm)
	# btn_wheel.text = "🎡 행운 룰렛 돌리기 (오늘 무료 1회)" if Daily.wheel_ready(gm) else "🎡 행운 룰렛: 내일 다시"   # Removed: F51 걷어 냄
	# btn_wheel.disabled = not Daily.wheel_ready(gm)   # Removed
	# Removed: btn_attend.text = "출석 보상 받기 (누적 %d일째: %s %s)" % [gm.attend_count + 1, ar[0], NumFmt.korean(ar[1])] if Daily.attend_ready(gm) else "오늘 출석 완료 (누적 %d일)" % gm.attend_count
	# Removed: btn_attend.text = "출석 %d일째   %s %s" % [gm.attend_count + 1, ar[0], NumFmt.korean(ar[1])] if Daily.attend_ready(gm) else "출석 완료 (%d일)" % gm.attend_count   # Modified: C-24 — 글 줄임
	var a_in := gm.attend_count % 7 if Daily.attend_ready(gm) else (gm.attend_count - 1) % 7 + 1   # Modified: C-29 — 이번 7일 중 받은 칸 수
	day_pic.visible = page_big   # Added: C-112
	var dsig := str([gm.day, gm.attend_count, Companions.party(gm), gm.pool_world(), gm.owned])
	if day_pic.get_meta("sig", "") != dsig:   # 바뀔 때만 다시 그림
		day_pic.set_meta("sig", dsig)
		day_pic.queue_redraw()
	for i in range(attend_tiles.size() if not _ticking or attend_tiles[0].is_visible_in_tree() else 0):   # Modified: C-480 — 출석판을 보고 있지 않을 때도 다시 쓰던 것
		# Removed: var ac: Array = Daily.ATTEND_CYCLE[i]
		# Removed: _reward_state(attend_tiles[i], ac[1] * (100.0 if ac[0] == "소환권" else 1.0), "%d일" % (i + 1), i < a_in, i == a_in and Daily.attend_ready(gm))
		# Removed: _reward_state(attend_tiles[i], ac[1] * (100.0 if ac[0] == "소환권" else 1.0) * (2.0 if i == a_in and Ads.skip(gm) and Ads.left(gm, "attend") > 0 else 1.0), "%d일" % (i + 1), i < a_in, i == a_in and Daily.attend_ready(gm))
		var ait := Daily.attend_item(gm, i)   # Added: C-463
		_reward_state(attend_tiles[i], ait[1], "%d일" % (i + 1), i < a_in, i == a_in and Daily.attend_ready(gm), -1.0, ait[0])   # Modified: C-364 — 오늘 받을 2배 그대로
	var hero7 := gm.attend_count < 7 or (gm.attend_count == 7 and not Daily.attend_ready(gm))   # Added: C-430 — 첫 주의 마지막 칸은 SSR 동료 얼굴
	if hero7:
		# Removed: attend_tiles[-1].icon = _comp_face(gm, Daily.ATTEND_HERO)
		attend_tiles[-1].icon = UiTheme.icon(Companions.face(gm, Daily.ATTEND_HERO), 46)   # Modified: C-492 — 이 칸만 높아져 나머지 칸의 수량이 날짜를 덮던 것
		attend_tiles[-1].set_meta("amt", -1.0)
		(attend_tiles[-1].get_node("amt") as Label).text = ""   # Modified: C-576 — "SSR" 은 등급 딱지로
	_rar_mark(attend_tiles[-1], int(Companions.info(Daily.ATTEND_HERO)["rarity"]) if hero7 else -1)   # Added: C-576
	var any_r: bool = _badge.has("미션")   # Modified: C-426 — 위에서 이미 계산함
	# Removed: var any_r := Badges.mission(gm)
	claim_all_btn.disabled = not any_r
	_hl(claim_all_btn, any_r)
	claim_all_btn.visible = any_r   # Added: C-73
	if _due(1):   # Added: C-431 — 첫날은 하나씩 해 보게 숨김
		var sub := Packages.subbed(gm, "monthly")
		chore_btn.visible = gm.day >= 2 and Badges.chores_left(gm) and (sub or Packages.can_buy(gm, "monthly"))
		if not chore_btn.has_meta("sub") or chore_btn.get_meta("sub") != sub:
			chore_btn.set_meta("sub", sub)
			chore_btn.queue_redraw()
		_hl(chore_btn, sub)
	(chore_btn.get_parent() as Control).visible = any_r or chore_btn.visible
	day_pic.custom_minimum_size.y = 114 if any_r or chore_btn.visible else 170   # Added: C-266 — [모두 받기]가 있을 때 맨 아래 주간 보상이 잘리던 것
	if _due(4):   # Modified: C-480 (1 — 빨간 점과 같은 차례에 몰리던 것) / C-426
		claim_ev_btn.visible = Badges.mission_tabs(gm).has("이벤트")   # Added: C-62
	_hl(claim_ev_btn, claim_ev_btn.visible)
	# Removed: btn_attend.disabled = not Daily.attend_ready(gm)
	pass
	# Removed: var dl: Array = ["일일 미션 %d/100 포인트" % Daily.points(gm)]
	var dl: Array = ["일일 미션  %d / 100" % Daily.points(gm)]   # Modified: C-29
# Removed: 	for i in range(Daily.SLOTS.size()):
# Removed: 		var si := Daily.slot_info(gm, i)
		# dl.append("%s %s (%d/%d)" % ["✔" if Daily.slot_done(gm, i) else "·", si[0], mini(Daily.count(gm, si[1]), si[2]), si[2]])   # Removed: 줄마다 [이동] 버튼이 붙은 mission_rows 로
		# Removed: mission_rows[i][0].text = "%s %s (%d/%d)  +10점" % ["✔" if Daily.slot_done(gm, i) else "·", si[0], mini(Daily.count(gm, si[1]), si[2]), si[2]]   # Modified: 루프 36회차 — 미션마다 포인트 표시   # Added
# Removed: 		mission_rows[i][0].text = "%s   %d/%d" % [si[0], mini(Daily.count(gm, si[1]), si[2]), si[2]]   # Modified: C-29
# Removed: 		mission_rows[i][0].add_theme_color_override("font_color", UiTheme.TEXT_DIM if Daily.slot_done(gm, i) else UiTheme.TEXT)
# Removed: 		mission_rows[i][1].visible = MISSION_GO.has(si[1]) and not Daily.slot_done(gm, i)   # Added: 갈 곳이 있고 아직이면
# Removed: 		mission_rows[i][2].max_value = si[2]   # Added: G-16
# Removed: 		mission_rows[i][2].value = mini(Daily.count(gm, si[1]), si[2])
	# Removed: if mission_rows.size() > 0:   # Added: 루프 71회차 — 끝난 미션은 아래로 (남은 미션이 먼저)
	# Removed: var mrs: Array = mission_rows.map(func(r): return r[0].get_parent())
	# Removed: var mbase: int = mrs.map(func(n): return n.get_index()).min()
	# Removed: var mord: Array = []
	# Removed: for i in range(mrs.size()):
	# Removed: if not Daily.slot_done(gm, i):
	# Removed: mord.append(mrs[i])
	# Removed: for i in range(mrs.size()):
	# Removed: if Daily.slot_done(gm, i):
	# Removed: mord.append(mrs[i])
	# Removed: for k in range(mord.size()):
	# Removed: if mord[k].get_index() != mbase + k:
	# Removed: mord[k].get_parent().move_child(mord[k], mbase + k)
# Removed: 	_sink_done(mission_rows, func(i): return Daily.slot_done(gm, i))   # Modified: 루프 72회차 — 일일·주간 공용 함수로
	for i in range(Daily.SLOTS.size()):   # Modified: C-50
		var si := Daily.slot_info(gm, i)
		_mission_set(mission_rows[i], si, Daily.count(gm, si[1]), Daily.slot_done(gm, i))
	var left_day := PlayerGame.day_left()   # Modified: C-469 — 자정까지   # Added: 일일 초기화까지 남은 시간 (저장 기준과 같은 UTC 날짜 경계)
	# Removed: dl.push_front("⏰ 초기화까지 %d시간 %02d분" % [left_day / 3600, left_day % 3600 / 60])
	# Removed: dl.push_front("초기화  %d:%02d" % [left_day / 3600, left_day % 3600 / 60])   # Modified: C-24 — 글 줄임
	# Removed: dl[0] += "    %d:%02d 뒤 초기화" % [left_day / 3600, left_day % 3600 / 60]   # Modified: C-29
	dl[0] += "    %s 뒤 초기화" % PlayerGame.fmt_time(maxf(left_day, 60.0))   # Modified: C-356
	daily_label.text = "\n".join(dl)
	# Removed: var wl: Array = ["주간 미션 %d/120 포인트 (게임 날짜 7일마다 초기화)" % Daily.wpoints(gm)]
	# Removed: var wl: Array = ["주간 미션 %d/120 포인트 (초기화까지 %d일)" % [Daily.wpoints(gm), Daily.week_days_left(gm)]]   # Modified: 루프 48회차 — 남은 날 표시
	# Removed: var wl: Array = ["주간 미션 %d/120   %d일 남음" % [Daily.wpoints(gm), Daily.week_days_left(gm)]]   # Modified: 루프 48회차 — 남은 날 표시   # Modified: C-24 — 글 줄임
	var wl: Array = ["주간 미션  %d / 120    %d일 남음" % [Daily.wpoints(gm), Daily.week_days_left(gm)]]   # Modified: C-29
# Removed: 	for i in range(Daily.WSLOTS.size()):
# Removed: 		var wi := Daily.wslot_info(gm, i)
		# wl.append("%s %s (%d/%d)" % ["✔" if Daily.wslot_done(gm, i) else "·", wi[0], mini(Daily.wcount(gm, wi[1]), wi[2]), wi[2]])   # Removed: 줄마다 [이동] 붙은 wmission_rows 로
		# Removed: wmission_rows[i][0].text = "%s %s (%d/%d)  +15점" % ["✔" if Daily.wslot_done(gm, i) else "·", wi[0], mini(Daily.wcount(gm, wi[1]), wi[2]), wi[2]]   # Modified: 루프 36회차   # Added
# Removed: 		wmission_rows[i][0].text = "%s   %d/%d" % [wi[0], mini(Daily.wcount(gm, wi[1]), wi[2]), wi[2]]   # Modified: C-29
# Removed: 		wmission_rows[i][0].add_theme_color_override("font_color", UiTheme.TEXT_DIM if Daily.wslot_done(gm, i) else UiTheme.TEXT)
# Removed: 		wmission_rows[i][1].visible = MISSION_GO.has(wi[1]) and not Daily.wslot_done(gm, i)   # Added
# Removed: 		wmission_rows[i][2].max_value = wi[2]   # Added: G-16
# Removed: 		wmission_rows[i][2].value = mini(Daily.wcount(gm, wi[1]), wi[2])
# Removed: 	_sink_done(wmission_rows, func(i): return Daily.wslot_done(gm, i))   # Added: 루프 72회차 — 끝난 주간 미션도 아래로
	for i in range(Daily.WSLOTS.size()):   # Modified: C-50
		var wi := Daily.wslot_info(gm, i)
		_mission_set(wmission_rows[i], wi, Daily.wcount(gm, wi[1]), Daily.wslot_done(gm, i))
	weekly_label.text = "\n".join(wl)
	for i in range(Daily.WCHEST_POINTS.size()):
		# Modified: 루프 37회차 — 좁은 버튼에서 "(다이\n아 500)"처럼 끊기지 않게 두 줄로
		# Removed: wchest_buttons[i].text = "%d점 상자%s\n다이아 %d" % [Daily.WCHEST_POINTS[i], " ✔" if gm.weekly_chests.has(i) else "", Daily.WCHEST_GEMS[i]]
		_reward_state(wchest_buttons[i], Daily.WCHEST_GEMS[i], "%d점" % Daily.WCHEST_POINTS[i], gm.weekly_chests.has(i), not gm.weekly_chests.has(i) and Daily.wpoints(gm) >= Daily.WCHEST_POINTS[i])   # Modified: C-29
		# Removed: wchest_buttons[i].disabled = gm.weekly_chests.has(i) or Daily.wpoints(gm) < Daily.WCHEST_POINTS[i]
		pass
	# Removed: roulette_btn.text = "행운 룰렛 돌리기 (오늘 %d회 남음, 이번 주 %d/%d)%s" % [Daily.roulette_left(gm), Daily.wcount(gm, "spin"), Daily.ROULETTE_GOAL, roulette_msg]
	# Removed: roulette_btn.text = "룰렛 돌리기 (%d)%s" % [Daily.roulette_left(gm), roulette_msg]   # Modified: C-24 — 글 줄임
	# Removed: roulette_btn.text = "룰렛\n%d회" % Daily.roulette_left(gm)   # Modified: C-29
	_hl(roulette_btn, Daily.roulette_left(gm) > 0)
	_tile_state(roulette_btn, "", false, -1.0)
	# Removed: roulette_btn.disabled = Daily.roulette_left(gm) <= 0   # C-159 — 다 써도 상자까지 얼마나 남았는지 볼 수 있게
	# Removed: dice_btn.text = "주사위 던지기 (오늘 %d개 남음, 보드 %d/%d칸)" % [Daily.dice_left(gm), Daily.dice_pos(gm), Daily.DICE_TILES]
	# Removed: dice_btn.text = "주사위 던지기 (%d)   %d/%d칸" % [Daily.dice_left(gm), Daily.dice_pos(gm), Daily.DICE_TILES]   # Modified: C-24 — 글 줄임
	# Removed: dice_btn.text = "주사위  %d/%d칸\n%d회" % [Daily.dice_pos(gm), Daily.DICE_TILES, Daily.dice_left(gm)]   # Modified: C-29
	# Removed: dice_btn.text = "주사위\n%d회" % Daily.dice_left(gm)   # Modified: C-92 — 칸 수는 말판에서
	_hl(dice_btn, Daily.dice_left(gm) > 0)
	_tile_state(dice_btn, "", false, -1.0)
	# Removed: dice_btn.disabled = Daily.dice_left(gm) <= 0
	# Removed: bingo_btn.text = "빙고\n%d회" % Daily.bingo_left(gm)   # Modified: C-92 — 다 써도 판은 열어 볼 수 있게 (주사위도)
	_hl(bingo_btn, Daily.bingo_left(gm) > 0)
	_tile_state(bingo_btn, "", false, -1.0)
	# Removed: bingo_label.text = "빙고 (오늘 칸 %d개 더 열 수 있음, 완성 줄 %d/12)" % [Daily.bingo_left(gm), Daily.bingo_lines(Daily.bingo_cells(gm))]
	# Removed: bingo_label.text = "빙고 (%d)   %d/12줄" % [Daily.bingo_left(gm), Daily.bingo_lines(Daily.bingo_cells(gm))]   # Modified: C-24 — 글 줄임
	# Removed: bingo_label.text = "빙고  %d/12줄    %d회" % [Daily.bingo_lines(Daily.bingo_cells(gm)), Daily.bingo_left(gm)]   # Modified: C-29
	# Removed: for i in range(25):
		# Removed: bingo_buttons[i].text = "✔" if Daily.bingo_cells(gm).has(i) else str(i + 1)
	# Removed: 	bingo_buttons[i].text = "✔" if Daily.bingo_cells(gm).has(i) else ""   # Modified: 비판 평가 C-8 — 숫자 격자 → 선물 상자 그림 칸
	# Removed: 	bingo_buttons[i].icon = null if Daily.bingo_cells(gm).has(i) else UiTheme.icon("res://assets/icons/tab_이벤트.png", 34)
	# Removed: 	bingo_buttons[i].disabled = Daily.bingo_cells(gm).has(i) or Daily.bingo_left(gm) <= 0
	# Removed: wopen_label.text = "월드 오픈 이벤트: %d월드, %d일 남음" % [gm.wopen_world, maxi(WorldOpen.DAYS - (gm.day - gm.wopen_day), 0)] if WorldOpen.active(gm) else "월드 오픈 이벤트: 진행 중이 아님 (새 월드에 처음 들어가면 7일 동안 열림)"
	# Removed: wopen_label.text = "월드 %d 오픈   %d일 남음" % [gm.wopen_world, maxi(WorldOpen.DAYS - (gm.day - gm.wopen_day), 0)] if WorldOpen.active(gm) else "진행 중인 이벤트가 없습니다"   # Modified: C-24 — 글 줄임
	# Removed: wopen_label.visible = WorldOpen.active(gm)   # Modified: C-29 — 없는 이벤트는 글도 숨김
	# Removed: wopen_label.visible = WorldOpen.active(gm)
	# Removed: wopen_box.visible = wopen_label.visible   # Modified: C-42
	wopen_box.visible = WorldOpen.active(gm)   # Modified: C-158 — 없을 때는 다음 월드 예고
	wopen_label.visible = wopen_box.visible or gm.wopen_world < Formulas.WORLDS
	# Removed: wopen_label.set_meta("big", 170 if wopen_box.visible else 330)
	# Removed: wopen_label.set_meta("big", 170 if wopen_box.visible else 470)   # Modified: C-162 — 330
	wopen_label.set_meta("big", 170)   # Modified: C-490 — 빈 아래쪽을 메우려고 536 까지 키우던 것 → 아래에 시즌 교환소가 생김
	# Removed: wopen_label.set_meta("big", clampi(88 * gm.wopen_claimed.size() - (114 if claim_ev_btn.visible else 62), 170, 536) if wopen_box.visible else 536)   # Modified: C-483 (540)   # Modified: C-299 — 받은 줄이 빠진 만큼 그림을 키움
	wopen_label.custom_minimum_size.y = wopen_label.get_meta("big" if page_big else "small")
	if page_big:   # Added: C-499 — 월드 이벤트가 없을 때 긴 휴대폰 아래가 비던 것
		var eh := 0.0 if wopen_box.visible else _spare_h()
		sx_pic.custom_minimum_size.y = 150.0 + eh * 0.5
		for eb in [roulette_btn, dice_btn, bingo_btn]:
			eb.set_meta("big", 190.0 + eh * 0.25)
			eb.custom_minimum_size.y = eb.get_meta("big")
	wopen_label.queue_redraw()
	# Removed: wopen_label.text = "월드 %d 오픈   %d일 남음" % [gm.wopen_world, maxi(WorldOpen.DAYS - (gm.day - gm.wopen_day), 0)]
	for i in range(WorldOpen.MISSIONS.size() if not _ticking or wopen_box.is_visible_in_tree() else 0):   # Modified: C-480
# Removed: 		wopen_buttons[i].visible = WorldOpen.active(gm)
# Removed: 		wopen_buttons[i].text = "%s%s (다이아 %d)" % ["✔ " if gm.wopen_claimed.has(i) else "", WorldOpen.MISSIONS[i][0], WorldOpen.MISSIONS[i][1]]
# Removed: 		wopen_buttons[i].disabled = gm.wopen_claimed.has(i) or not WorldOpen.done(gm, i)
		var wp: Array = WorldOpen.prog(gm, i)   # Modified: C-42
		var got: bool = gm.wopen_claimed.has(i)
		wopen_buttons[i].get_parent().get_parent().get_parent().visible = not got   # Added: C-299 — 일일 미션처럼 받은 줄은 숨김 (끝난 줄 때문에 스크롤이 길던 것)
		wopen_bars[i][0].value = float(wp[0]) / wp[1]
		(wopen_bars[i][0].get_parent().get_child(0) as Label).text = WorldOpen.title(gm, i)   # Added: C-535 — 첫 월드는 목표가 다름
		if i == 5:   # Added: C-536 — 시즌 이벤트는 승급 대신 빠른 사냥
			(wopen_buttons[i].get_parent().get_child(0) as TextureRect).texture = UiTheme.icon("res://assets/%s.png" % MISSION_ICON[WorldOpen.key(gm, i)], 44)
		wopen_bars[i][1].text = "%d / %d" % wp
		# Removed: wopen_buttons[i].text = "✔" if got else ("등급 선택권" if i == 0 else ("칭호" if i == 6 else NumFmt.korean(WorldOpen.MISSIONS[i][1])))
		# Removed: wopen_buttons[i].text = "✔" if got else ("등급 선택권" if i == 0 else NumFmt.korean(WorldOpen.MISSIONS[i][1]))   # Modified: C-187
		(wopen_buttons[i].get_node("amt") as Label).text = NumFmt.korean(WorldOpen.MISSIONS[i][1]) if i > 0 else "1"   # Modified: C-212
		(wopen_buttons[i].get_node("ok") as Label).text = "✔"
		(wopen_buttons[i].get_node("ok") as Label).visible = got
		wopen_buttons[i].disabled = got or not WorldOpen.done(gm, i)
		(wopen_buttons[i].get_meta("go") as Button).visible = not got and not WorldOpen.done(gm, i)   # Added: C-222
		# Removed: _hl(wopen_buttons[i], not wopen_buttons[i].disabled)
		_hl(wopen_buttons[i], not wopen_buttons[i].disabled)
		_wait_look(wopen_buttons[i], not got and wopen_buttons[i].disabled)   # Added: C-212
	var word := range(wopen_buttons.size())   # Added: C-249 — 다 받은 줄이 위를 차지하던 것 → 받을 것, 하는 중, 받은 것 차례로
	word.sort_custom(func(x, y):
		var rx := 2 if gm.wopen_claimed.has(x) else 0 if WorldOpen.done(gm, x) else 1
		var ry := 2 if gm.wopen_claimed.has(y) else 0 if WorldOpen.done(gm, y) else 1
		return rx * 10 + x < ry * 10 + y)
	for k in range(word.size()):
		var wrow_: Node = wopen_buttons[word[k]].get_parent().get_parent().get_parent()
		if wrow_.get_index() != k:
			wopen_box.move_child(wrow_, k)
	var rcp: Node = race_label.get_parent().get_parent()   # Added: C-266 — 월드 미션을 다 받으면 처치 레이스를 위로
	var evo: Array = [rcp, wopen_box] if gm.wopen_claimed.size() >= WorldOpen.MISSIONS.size() else [wopen_box, rcp]
	if evo[0].get_index() > evo[1].get_index():
		rcp.get_parent().move_child(evo[0], evo[1].get_index())
	# Removed: ticket_btn.text = "등급 선택권 사용 (보유 %d장, 마일리지 %d/1000)" % [gm.grade_tickets(), gm.mileage % 1000]
	# Removed: ticket_btn.text = "등급 선택권 %d장   마일리지 %d/1000" % [gm.grade_tickets(), gm.mileage % 1000]   # Modified: C-24 — 글 줄임
	ticket_btn.text = "사용 %d" % gm.grade_tickets() if gm.grade_tickets() > 0 else "사용"   # Modified: C-52
	mile_bar[0].value = (gm.mileage % 1000) / 1000.0
	mile_bar[1].text = "%d / 1000" % (gm.mileage % 1000)
	_hl(ticket_btn, gm.grade_tickets() > 0)
	ticket_btn.disabled = gm.grade_tickets() <= 0
		# Removed: ad_buttons[k].text = "[광고] %s %d회 남음" % [Ads.SURFACES[k][0], maxi(Ads.left(gm, k), 0)]
		# Removed: ad_buttons[k].disabled = Ads.left(gm, k) <= 0
	# Removed: for k in Ads.SURFACES:
	# Removed: ad_buttons[k].text = "%s\n%d회" % [AD_LOOK[k][0], maxi(Ads.left(gm, k), 0)]   # Modified: C-30
	# Removed: ad_buttons[k].visible = Ads.left(gm, k) > 0   # Modified: C-52 — 못 보는 광고는 숨김
	var gk := Ads.gem_key(gm)   # Modified: C-75 — 광고 4칸
	for k in ["gold", "atk", "gem", "summon"]:
		var an := Ads.gem_left(gm) if k == "gem" else Ads.left(gm, k)
		# Removed: ad_buttons[k].text = "%s\n%d회" % [AD_LOOK[gk if k == "gem" and gk != "" else ("gem_box" if k == "gem" else k)][0], maxi(an, 0)]
		var am: int = Ads.SURFACES["gem_box" if k == "gem" else k][1]
		ad_buttons[k].text = "%s\n%s" % [AD_LOOK[gk if k == "gem" and gk != "" else ("gem_box" if k == "gem" else k)][0], "적용 중" if Ads.full(gm, k) else "%d/%d" % [maxi(an, 0), am]]   # Modified: C-339 — "10회 소환 5회" 처럼 무엇의 횟수인지 모르던 것 → 5/5
		ad_buttons[k].disabled = Ads.full(gm, k)   # Added: C-339
		ad_buttons[k].visible = an > 0
	var dry: bool = gm.gems < PlayerGame.PULL_GEMS and not range(5).any(func(s): return Ads.free_pull_ready(gm, s))   # Added: C-352 — 다이아가 떨어지면 소환 단추가 모두 꺼지고 다음에 누를 것이 안 보이던 것
	for k in ["summon", "gem"]:
		_hl(ad_buttons[k], dry and ad_buttons[k].visible)
		dry = dry and not ad_buttons[k].visible
	ad_buttons["head"].visible = Ads.total_used(gm) < Ads.DAILY_TOTAL and ["gold", "atk", "gem", "summon"].any(func(k): return ad_buttons[k].visible)
	ad_buttons["head"].text = "무료 보상" if Ads.skip(gm) else "광고 보상"   # Added: C-364
	var gw := Daily.gift_wait(gm)   # Added: 접속 선물 칩 갱신
	gift_btn.visible = gw >= 0.0 and not page_area.visible   # Modified: 메뉴 화면이 열려 있으면 숨김
	# Removed: gift_btn.text = "🎁 받기!" if gw == 0.0 else "🎁 %d:%02d" % [int(gw / 60.0), int(gw) % 60]
	gift_btn.text = "받기" if gw == 0.0 else "%d:%02d" % [int(gw / 60.0), int(gw) % 60]   # Modified: C-24 — 글 줄임
	# Removed: gift_btn.modulate = Color(1.3, 1.2, 0.6) if gw == 0.0 else Color(0.8, 0.8, 0.8)
	_chip_lit(gift_btn, gw == 0.0)   # Modified: C-199 — 흐린 색은 못 누르는 단추로 보임
	_dot_on(gift_btn, gw == 0.0)
	for bk in buff_btns:   # Added: 버프 칩 갱신
		var left_s: float = gm.ad_gold_left if bk == "gold" else gm.ad_atk_left
		var nm: String = "골드x2" if bk == "gold" else "공격x1.5"
		# Removed: buff_btns[bk].text = ("%s %d:%02d" % [nm, int(left_s / 60.0), int(left_s) % 60]) if left_s > 0.0 else nm + " ▶"
		# Removed: buff_btns[bk].text = "%d:%02d" % [int(left_s / 60.0), int(left_s) % 60] if left_s > 0.0 else nm.trim_prefix("골드").trim_prefix("공격").strip_edges()   # Modified: C-43 — 그림 + 배수
		buff_btns[bk].text = (("%d분" % int(left_s / 60.0)) if left_s >= 600.0 else "%d:%02d" % [int(left_s / 60.0), int(left_s) % 60]) if left_s > 0.0 else nm.trim_prefix("골드").trim_prefix("공격").strip_edges()   # Modified: C-199 — 두 시간까지 쌓이면 칩이 넓어지던 것
		# Removed: buff_btns[bk].modulate = Color(1, 1, 1) if left_s > 0.0 else Color(0.7, 0.7, 0.7)
		# Removed: _chip_lit(buff_btns[bk], left_s > 0.0)   # Modified: C-199 — 켜짐: 금색, 켤 수 있음: 흰색, 오늘 횟수 끝: 흐림
		_chip_lit(buff_btns[bk], left_s > 0.0 or (bk == "atk" and Ads.skip(gm)))   # Modified: C-199 — 켜짐: 금색, 켤 수 있음: 흰색, 오늘 횟수 끝: 흐림   # Modified: C-364 — 광고 제거를 사면 늘 켜짐
		# Removed: buff_btns[bk].modulate.a = 0.5 if left_s <= 0.0 and Ads.left(gm, bk) <= 0 else 1.0
		buff_btns[bk].modulate.a = 0.5 if left_s <= 0.0 and Ads.left(gm, bk) <= 0 and not Ads.full(gm, bk) else 1.0   # Modified: C-364
		# Removed: buff_btns[bk].disabled = left_s <= 0.0 and Ads.left(gm, bk) <= 0
		buff_btns[bk].disabled = left_s <= 0.0 and Ads.left(gm, bk) <= 0 and not Ads.full(gm, bk)   # Modified: C-364
	var pn := 100 if gm.gems >= 100.0 * PlayerGame.PULL_GEMS and (gm.quest_idx > 1 or gm.loops > 0) else 10   # Modified: C-482 — 첫 소환 퀘스트에서는 손이 가리키는 10회   # Added: C-30 — 지금 할 수 있는 가장 큰 묶음을 금색으로
	for pb in pull_btns:
		pb[0].disabled = gm.gems < pb[1] * PlayerGame.PULL_GEMS
		if pb[0].has_meta("all"):   # Added: C-264
			pb[0].text = pb[0].get_meta("all") + NumFmt.count(floorf(gm.gems / PlayerGame.PULL_GEMS)) + "회" if not pb[0].disabled else pb[0].get_meta("all").strip_edges()
		# Removed: _hl(pb[0], pb[1] == pn and not pb[0].disabled)
		if pb[0].get_meta("all", "") == "최대\n" and gm.gems < 1000.0 and not Tutorial.quest_ready(gm) and Tutorial.quest_page(gm) == "소환":   # Added: C-407 — 다이아 500~999 로 "소환 5회" 를 하러 왔는데 누를 금색 단추가 없던 것
			_hl(pb[0], not pb[0].disabled and not Ads.free_pull_ready(gm, pb[2]))
			continue
		_hl(pb[0], pb[1] == pn and not pb[0].disabled and not Ads.free_pull_ready(gm, pb[2]))   # Modified: C-245 — 무료가 남아 있으면 무료만 금색
	for s in range(ad_free_buttons.size()):
		# Removed: ad_free_buttons[s].text = "%s 무료 1연%s" % [PlayerGame.SYSTEM_NAMES[s], "" if Ads.free_pull_ready(gm, s) else " ✔"]
# Removed: 		ad_free_buttons[s].text = "무료 1회" if Ads.free_pull_ready(gm, s) else "무료 받음"   # Modified: C-19 — 카드에 이름이 이미 있음
# Removed: 		_hl(ad_free_buttons[s], Ads.free_pull_ready(gm, s))   # Added: C-19 — 받을 수 있으면 금색
# Removed: 		ad_free_buttons[s].disabled = not Ads.free_pull_ready(gm, s)
		var fr0: bool = Ads.free_pull_ready(gm, s)   # Modified: C-40 — 무료를 다 쓰면 같은 자리가 다이아 1회
		# Removed: ad_free_buttons[s].text = "무료\n1회" if fr0 else "1회\n다이아 %d" % int(PlayerGame.PULL_GEMS)
		# Removed: ad_free_buttons[s].text = "무료\n1회" if fr0 else "1회\n%d" % int(PlayerGame.PULL_GEMS)   # Modified: C-215
		ad_free_buttons[s].text = "무료\n%d회" % range(Formulas.SYSTEM_COUNT).filter(func(k): return Ads.free_pull_ready(gm, k)).size() if fr0 else "1회\n%d" % int(PlayerGame.PULL_GEMS)   # Modified: C-215
		ad_free_buttons[s].icon = null if fr0 else UiTheme.icon("res://assets/icons/cur_gem.png", 26)
		_hl(ad_free_buttons[s], fr0)
		ad_free_buttons[s].disabled = not fr0 and gm.gems < PlayerGame.PULL_GEMS
		# Removed: summon_bars[s][6].visible = fr0
		summon_bars[s][6].visible = fr0 or gm.sumlv_ready(s)   # Modified: C-328
	# Removed: race_label.text = "처치 레이스 (이번 주 스테이지 처치 %d)" % Daily.wcount(gm, "kill")   # Added
	# Removed: race_label.text = "처치 레이스   %d" % Daily.wcount(gm, "kill")   # Modified: C-29
	if sx_pic.is_visible_in_tree() or not _ticking:   # Added: C-490
		_refresh_sx(gm)
	race_label.text = "처치 레이스   %s" % NumFmt.korean(Daily.wcount(gm, "kill"))   # Modified: C-222
	srace_label.text = "소환 레이스   %s" % NumFmt.korean(Daily.wcount(gm, "pulls"))   # Added: C-530
	for i in range(race_buttons.size()):   # Modified: C-530
		# Removed: race_buttons[i].text = "%d (다이아 %d)%s" % [Daily.RACE_KILLS[i], Daily.RACE_GEMS[i], " ✔" if gm.race_claimed.has(i) else ""]
		# Removed: _reward_state(race_buttons[i], Daily.RACE_GEMS[i], NumFmt.korean(Daily.RACE_KILLS[i]) + "킬", gm.race_claimed.has(i), not gm.race_claimed.has(i) and Daily.wcount(gm, "kill") >= Daily.RACE_KILLS[i], float(Daily.wcount(gm, "kill")) / Daily.RACE_KILLS[i])   # Modified: C-29
		var rr := Daily.race_row(i)   # Modified: C-530 — 처치 칸과 소환 칸을 같이
		_reward_state(race_buttons[i], rr[2], NumFmt.korean(rr[1]) + ("킬" if rr[0] == "kill" else "회"), gm.race_claimed.has(i), Daily.race_can(gm, i), float(Daily.wcount(gm, rr[0])) / rr[1])
		# Removed: race_buttons[i].disabled = gm.race_claimed.has(i) or Daily.wcount(gm, "kill") < Daily.RACE_KILLS[i]
		pass
	for i in range(Daily.CHEST_POINTS.size()):
		# Modified: 루프 37회차 — 좁은 버튼에서 "(다이\n아 500)"처럼 끊기지 않게 두 줄로
		# Removed: chest_buttons[i].text = "%d점 상자%s\n다이아 %d" % [Daily.CHEST_POINTS[i], " ✔" if gm.daily_chests.has(i) else "", Daily.CHEST_GEMS[i]]
		_reward_state(chest_buttons[i], Daily.CHEST_GEMS[i], "%d점" % Daily.CHEST_POINTS[i], gm.daily_chests.has(i), not gm.daily_chests.has(i) and Daily.points(gm) >= Daily.CHEST_POINTS[i])   # Modified: C-29
		# Removed: chest_buttons[i].disabled = gm.daily_chests.has(i) or Daily.points(gm) < Daily.CHEST_POINTS[i]
		pass
	pt_bars[0].value = Daily.points(gm)   # Added: G-17
	pt_bars[1].value = Daily.wpoints(gm)
	# C-211 — 길·시련 없앰
	# Removed: for tid in trial_buttons:
		# Removed: trial_buttons[tid].disabled = not gm.can_start_trial()
		# Removed: trial_buttons[tid].disabled = not gm.can_start_trial() and gm.trial != tid   # Modified: C-82 — 진행 중인 시련이 흐리게 보이던 것
	# Removed: 	trial_buttons[tid].disabled = false   # Modified: C-186 — 언제든 골라 두면 다음 환생부터
		# Removed: _hl(trial_buttons[tid], gm.trial == tid)   # Added: C-82
	# Removed: 	_hl(trial_buttons[tid], gm.trial == tid or gm.trial_next == tid)   # Modified: C-186
		# Removed: trial_buttons[tid].text = "%s (%s)%s%s" % [PlayerGame.TRIALS[tid]["name"], PlayerGame.TRIALS[tid]["desc"], " ✔" if gm.trials_done.has(tid) else "", " [진행 중]" if gm.trial == tid else ""]
		# Removed: trial_buttons[tid].text = "%s%s\n%s" % [PlayerGame.TRIALS[tid]["name"], "  진행 중" if gm.trial == tid else "  ✔" if gm.trials_done.has(tid) else "", PlayerGame.TRIALS[tid]["desc"]]   # Modified: C-47
	# Removed: 	trial_buttons[tid].text = "%s%s\n%s" % [PlayerGame.TRIALS[tid]["name"], "  진행 중" if gm.trial == tid else "  다음 환생" if gm.trial_next == tid else "  ✔" if gm.trials_done.has(tid) else "", PlayerGame.TRIALS[tid]["desc"] if gm.trial != tid else "목표 " + Formulas.label(gm.trial_goal())]   # Modified: C-47 / C-186
	if _cur() == ct["exp"]["root"].get_parent().get_parent():   # Added: C-27 — 도전 탭은 보고 있을 때만 갱신
		_refresh_contents()
	# Removed: C-27
	# for id in Exchange.ITEMS:
	# var it: Array = Exchange.ITEMS[id]
	# # Removed: shop_labels[id].text = "[%s 코인 %s] %s = %d코인 (이번 주 남은 %d회)" % ["레이드" if it[0] == "raid" else "원정", NumFmt.korean(Exchange.coins(gm, it[0])), it[1], it[2], Exchange.left(gm, id)]
	# shop_labels[id].text = "[%s 코인 %s] %s   %d코인 (%d회)" % ["레이드" if it[0] == "raid" else "원정", NumFmt.korean(Exchange.coins(gm, it[0])), it[1], it[2], Exchange.left(gm, id)]   # Modified: C-24 — 글 줄임
	# var open_raids := Unlocks.raid_unlocked(gm)
	# for rci in range(raid_cards.size()):   # Added: 열린 레이드만 밝게
	# raid_cards[rci].modulate = Color.WHITE if open_raids.has(rci) else Color(0.3, 0.3, 0.35)
	# # Removed: 한 줄에 " | " 로 이어 붙인 안내문
	# cont_info.text = "[레이드] %s\n[탑] %s\n[원정] 채굴 %s" % [   # Modified: 콘텐츠마다 한 줄씩
	# # Removed: "/".join(...) if open_raids.size() > 0 else "1-1000에서 열림", NumFmt.korean(Unlocks.raid_damage_mult(gm)), Unlocks.raid_level(...), gm.raid_runs, Unlocks.RAID_FREE + Unlocks.RAID_PAID,
	# # Removed: ("%s   이번 피해 배수 x%s → %d단계 · 입장 %d/%d회 (3회째부터 다이아 500)" % ["/".join(open_raids.map(func(i): return Unlocks.RAID_NAMES[i])), NumFmt.korean(Unlocks.raid_damage_mult(gm)), Unlocks.raid_level(Unlocks.raid_damage_mult(gm)), gm.raid_runs, Unlocks.RAID_FREE + Unlocks.RAID_PAID]) if open_raids.size() > 0 else "1-1000에서 열림",   # Modified: 루프 44회차 — 잠김이면 수치 숨김
	# ("%s   %d단계 · %d/%d" % ["/".join(open_raids.map(func(i): return Unlocks.RAID_NAMES[i])), Unlocks.raid_level(Unlocks.raid_damage_mult(gm)), gm.raid_runs, Unlocks.RAID_FREE + Unlocks.RAID_PAID]) if open_raids.size() > 0 else "1-1000부터",   # Modified: 루프 44회차 — 잠김이면 수치 숨김   # Modified: C-24 — 글 줄임
	# # Removed: Unlocks.tower_sections(gm), gm.tower_floor, gm.tower_runs, Unlocks.TOWER_RUNS,
	# # Removed: ("%d구간 열림, 현재 %d층 · 도전 %d/%d회" % [Unlocks.tower_sections(gm), gm.tower_floor, gm.tower_runs, Unlocks.TOWER_RUNS]) if Unlocks.tower_sections(gm) > 0 else "1-3000에서 열림",   # Modified: 루프 43회차 — 잠김이면 여는 곳 표시
	# ("%d층 · %d/%d" % [gm.tower_floor, gm.tower_runs, Unlocks.TOWER_RUNS]) if Unlocks.tower_sections(gm) > 0 else "1-3000부터",   # Modified: 루프 43회차 — 잠김이면 여는 곳 표시   # Modified: C-24 — 글 줄임
	# # Removed: gm.exp_clock, "열림" if ... else "2-1에서 열림"]   ("시계 0.2시간"은 뜻을 알 수 없음)
	# # Removed: ("열림 · 다음 보석 100까지 %d분" % ceili(8.0 - fmod(gm.exp_clock, 8.0))) if gm.best >= Unlocks.MINE_UNLOCK else "2-1에서 열림"]   # Modified: 루프 45회차 — 게임 시계 1시간 = 실제 1분
	# ("보석 100까지 %d분" % ceili(8.0 - fmod(gm.exp_clock, 8.0))) if gm.best >= Unlocks.MINE_UNLOCK else "2-1부터"]   # Modified: 루프 45회차 — 게임 시계 1시간 = 실제 1분   # Modified: C-24 — 글 줄임
	# if open_raids.is_empty() or Unlocks.tower_sections(gm) == 0 or gm.best < Unlocks.MINE_UNLOCK:   # Added: 루프 69회차 — 잠긴 콘텐츠가 있으면 지금 기록을 같이 (열림 조건과 비교용)
	# cont_info.text = "지금 최고 %s\n%s" % [Formulas.label(gm.best), cont_info.text]
	# btn_raid.disabled = open_raids.is_empty()
	# # Removed: btn_raid.text = "레이드 도전" if not open_raids.is_empty() else "레이드 (1-1000에서 열림)"   # Added: 루프 44회차 — 잠김 표시
	# btn_raid.text = "레이드 도전" if not open_raids.is_empty() else "레이드 (1-1000부터)"   # Added: 루프 44회차 — 잠김 표시   # Modified: C-24 — 글 줄임
	# var tw_ad := Ads.left(gm, "tower") > 0   # Added: 광고 추가 도전 가능
	# # Removed: btn_tower.text = ("탑 광고 보고 1회 더 ▶ (%d)" % Ads.left(gm, "tower")) if tw_ad else ("무한의 탑 도전 (남은 %d회)" % maxi(Unlocks.TOWER_RUNS - gm.tower_runs, 0) if Unlocks.tower_sections(gm) > 0 else "무한의 탑 (1-3000에서 열림)")   # Added / Modified: 루프 43회차 — 잠김 표시
	# btn_tower.text = ("탑 광고 보고 1회 더 ▶ (%d)" % Ads.left(gm, "tower")) if tw_ad else ("무한의 탑 도전 (%d)" % maxi(Unlocks.TOWER_RUNS - gm.tower_runs, 0) if Unlocks.tower_sections(gm) > 0 else "무한의 탑 (1-3000부터)")   # Added / Modified: 루프 43회차 — 잠김 표시   # Modified: C-24 — 글 줄임
	# btn_tower.disabled = Unlocks.tower_sections(gm) == 0 or (gm.tower_runs >= Unlocks.TOWER_RUNS and not tw_ad)   # Modified: 횟수·광고 모두 없으면 끔
	# for id in Unlocks.TEAMS:
	# var t: Array = Unlocks.TEAMS[id]
	# # Removed: var st := "대기 (8시간 기준 소환권 %.1f장)" % Unlocks.exp_reward(gm, id, 8) if Unlocks.team_open(gm, id) else "잠김 (%s에서 열림)" % Formulas.label(t[1])
	# var st := "8시간   소환권 %.1f장" % Unlocks.exp_reward(gm, id, 8) if Unlocks.team_open(gm, id) else "%s부터" % Formulas.label(t[1])   # Modified: C-24 — 글 줄임
	# if gm.exp_teams.has(id):
	# st = "파견 중 (남은 %.1f시간)" % gm.exp_teams[id]["left"]
	# # team_labels[id].text = "%s: %s" % [t[0], st]   # Removed
	# team_labels[id].text = "%s\n%s" % [t[0], st]   # Modified: 1줄 팀 이름, 2줄 상태 (세로 화면에서 "열 / 림" 처럼 끊기던 것)
	# team_ad_btns[id].visible = gm.exp_teams.has(id) and Ads.left(gm, "exp") > 0   # Added
	# for hb in team_hour_btns[id]:   # Added: 루프 32회차 — 잠긴 팀·파견 중인 팀은 파견 버튼 숨김
	# hb.visible = Unlocks.team_open(gm, id) and not gm.exp_teams.has(id)
	# Removed: finale_box.visible = gm.finale_phase >= 1 and gm.finale_phase <= 4
	finale_box.visible = gm.g == Formulas.TOTAL and gm.finale_phase >= 1 and gm.finale_phase <= 4 and gm.ratio() >= 1.0   # Modified: C-52 — 버프가 끝나 연출이 멈추면 멈춘 채 남던 것
	# Removed: finale_label.text = "%s (%d초)" % [gm.finale_text(), int(gm.finale_left)]
	finale_label.text = gm.finale_text()   # Modified: C-52 — 남은 시간은 막대로
	finale_bar.value = gm.finale_left / PlayerGame.FINALE_LEFT
	if gm.demon_paid > _finale_hit and finale_box.visible:
		battle_view.flash("맞았다!")
	_finale_hit = gm.demon_paid
	# Removed: finale_box.get_child(1).visible = gm.finale_phase <= 3
	finale_btn.visible = gm.finale_phase <= 3   # Modified: C-52
	finale_bar.visible = finale_btn.visible
	mail_box.visible = false   # Modified: 운영팀 메일(치트 충전 해명)은 게임 밖 요소 — 표시 안 함 (옛 조건: gm.mail_pending())
	mail_label.text = gm.mail_text() + "  "
	btn_block.visible = gm.mails_seen >= 3
	# Removed: cut_box.visible = gm.ended and not gm.cutscene_seen
	cut_box.visible = false   # Modified: C-51 — 성장 화면 위 글 네 줄 → 전용 엔딩 화면
	if gm.ended and not gm.cutscene_seen and ending_layer == null:
		_ending_on()
	cut_label.text = "\n".join(gm.cutscene_lines())
	var sig := "%s|%s|%s" % [gm.event.get("id", ""), gm.event_prompt(), str(gm.event_options())]
	if sig != _event_sig:   # 내용이 바뀔 때만 버튼을 다시 만든다 (클릭이 씹히지 않게)
		_event_sig = sig
		for c in event_box.get_children():
			c.queue_free()
		if not gm.event.is_empty():
			var eid: String = gm.event["id"]   # Added: C-169 — 글뿐이던 이벤트 줄에 누가 왔는지 그림
			_pic(event_box, {"goblin": UiTheme.sprite("mon_goblin_1"), "intruder": UiTheme.sprite("boss_%d" % Formulas.world_of(gm.g)), "merchant": UiTheme.sprite("npc_shop")}.get(eid, UiTheme.icon("res://assets/icons/%s.png" % ("tab_상점" if eid == "fairy" else "tab_던전"), 48)), 48)
			var pl := Label.new()
			event_box.set_meta("lab", pl)   # Added: C-169
			# Removed: pl.text = gm.event_prompt() + "  "
			pl.text = gm.event_prompt()
			pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # Added: C-30 — 길어도 화면 폭 안
			pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_tint(pl, "font_color", UiTheme.GOLD)   # Modified: C-527
			# Removed: event_box.add_child(pl)
			var evc := VBoxContainer.new()   # Modified: C-202 — 퀘스트 줄처럼 글 아래에 남은 시간 막대
			evc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			evc.alignment = BoxContainer.ALIGNMENT_CENTER
			evc.add_theme_constant_override("separation", 2)
			event_box.add_child(evc)
			evc.add_child(pl)
			var evp := ProgressBar.new()
			evp.show_percentage = false
			evp.custom_minimum_size.y = 20
			# Removed: evp.add_theme_stylebox_override("fill", UiTheme.box(Color("d2662e"), Color(0, 0, 0, 0), 6))
			evp.add_theme_stylebox_override("fill", UiTheme.bar_fill(Color("d2662e"), 6))   # Modified: C-326
			evp.add_theme_stylebox_override("background", UiTheme.box(Color(0.05, 0.05, 0.12), Color(0, 0, 0, 0), 6))
			evc.add_child(evp)
			event_box.set_meta("bar", evp)
			event_box.set_meta("sec", _bar_text(evp))
			var opts := gm.event_options()
			for i in range(opts.size()):
				# Removed: _btn(event_box, opts[i], func(): game.event_act(i); _refresh())
				# Removed: _btn(event_box, opts[i], func(): game.event_act(i); _refresh()).custom_minimum_size.x = 52   # Modified: C-30
				# Removed: _btn(event_box, opts[i], func(): _event_press(i)).custom_minimum_size.x = 52   # Modified: C-188
				var evb := _btn(event_box, opts[i], func(): _event_press(i))   # Modified: C-202 — 받을 것의 그림, 금색
				evb.custom_minimum_size.x = 84
				_hl(evb, true)
				if eid in ["goblin", "intruder", "merchant"]:
					evb.icon = UiTheme.icon("res://assets/icons/%s.png" % ("cur_gold" if i == 1 else "cur_gem"), 24)
					_mid_icon(evb)   # Added: C-395 — "[그림] 받기100" → 다른 단추처럼 "받기 [그림] 100"
	event_card.custom_minimum_size.y = maxf(event_card.custom_minimum_size.y, quest_card.size.y)   # Added: C-30 — 같은 높이로 바꿔 끼움
	event_card.visible = not gm.event.is_empty()
	quest_card.visible = not event_card.visible
	# Removed: if not gm.event.is_empty() and event_box.get_child_count() > 0:
	if not gm.event.is_empty() and event_box.has_meta("lab"):   # Modified: C-169 — 첫 칸은 이제 그림
		# Removed: event_box.get_child(0).text = "%s   %d초" % [gm.event_prompt(), int(gm.event["left"])]
		# Removed: event_box.get_meta("lab").text = "%s   %d초" % [gm.event_prompt(), int(gm.event["left"])]   # Modified: C-169
		event_box.get_meta("lab").text = gm.event_prompt()   # Modified: C-202 / C-169
		event_box.get_meta("sec").text = "%d초" % int(gm.event["left"])
		event_box.get_meta("bar").value = float(gm.event["left"]) / (float(PlayerGame.EVENT_TIME[gm.event["id"]])) * 100.0
	for k in range(2):   # Added: C-203
		var bl: float = [gm.buff_cp_left, gm.buff_dash_left][k]
		_ev_chips[k].visible = bl > 0.0
		_ev_chips[k].text = "%d초" % ceili(bl)
	buff_label.text = "%s%s" % ["  전투 각성 %d초" % int(gm.buff_cp_left) if gm.buff_cp_left > 0.0 else "", "  질풍 %d초" % int(gm.buff_dash_left) if gm.buff_dash_left > 0.0 else ""]
	report_label.text = "\n".join(gm.report_lines())
	if report_grid.is_visible_in_tree():   # Added: G-24 — 보일 때만 표 갱신 (줄 수가 같으면 글만 바꿈)
		# Removed: var rl: Array = gm.report_lines()
		# Removed: report_head.text = str(rl[1]).replace("결과: ", "원정 결과 · ")
		# Removed: var rows: Array = rl.slice(2)
		# Removed: if report_grid.get_child_count() != rows.size() * 2:
		# Removed: for c in report_grid.get_children():
		# Removed: c.queue_free()
		# Removed: for _r in rows:
		# Removed: var rk := Label.new()
		# Removed: rk.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		# Removed: report_grid.add_child(rk)
		# Removed: var rv := Label.new()
		# Removed: rv.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Removed: rv.custom_minimum_size.x = 360   # Modified: G-24 — 430 은 카드 오른쪽 밖으로 잘림
		# Removed: rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Removed: report_grid.add_child(rv)
		# Removed: for k in range(rows.size()):
		# Removed: var kv: PackedStringArray = str(rows[k]).split(": ", true, 1)
		# Removed: report_grid.get_child(k * 2).text = kv[0] if kv.size() > 1 else ""
		# Removed: report_grid.get_child(k * 2 + 1).text = kv[1] if kv.size() > 1 else kv[0]
		# Removed: report_label.visible = gm.ended   # Modified: C-48 — 긴 기록 글은 엔딩 뒤에만
		report_label.visible = false   # Modified: C-51 — 칸과 같은 내용이라 뺌
		# Removed: report_head.text = "%d일차   %s" % [gm.day, "마왕 처치" if gm.ended else Formulas.label(gm.g)]
		report_head.text = "%d일차%s" % [gm.day, "   마왕 처치" if gm.ended else ""]   # Modified: C-104 — 스테이지는 위 그림에
		# Removed: var tiles := [["icons/tab_일일", "플레이", PlayerGame.fmt_time(gm.play_sec)], ["icons/tab_소환", "소환", "%s회" % NumFmt.korean(gm.total_pulls)], ["icons/tab_특성", "환생", "%d회" % gm.loops],
		var tiles := [["codex/r24", "플레이", PlayerGame.fmt_time(gm.play_sec)], ["icons/tab_소환", "소환", "%s회" % NumFmt.korean(gm.total_pulls)], ["icons/tab_특성", "환생", "%d회" % gm.loops],   # Modified: C-290 — 플레이 시간에 달력 → 모래시계
			["icons/cur_stone", "승급", "%d단" % gm.tier], ["icons/tab_업적", "업적", "%d개" % Achievements.got(gm)], 
			["icons/ct_raid", "레이드", "%d회" % gm.raid_total], ["icons/ct_tower", "무한의 탑", "%d층" % gm.tower_floor], ["icons/tab_콘텐츠", "원정", "%d회" % gm.exp_total],   # Modified: C-231 — 원정 그림
			["icons/tab_이벤트", "돌발 이벤트", "%d회" % gm.ev_done], ["icons/tab_패스", "VIP", str(gm.vip_level())], ["icons/tab_상점", "패키지 정가", "₩" + NumFmt.korean(gm.spent_total)]]
		if report_grid.get_meta("sig", "") != str(tiles):
			report_grid.set_meta("sig", str(tiles))
			report_pic.queue_redraw()   # Added: C-104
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
					_tint(tl, "font_color", UiTheme.TEXT_DIM if q == 0 else UiTheme.TEXT)   # Modified: C-527
					tv.add_child(tl)
	if gm.ended and not gm.cutscene_seen:   # Modified: P-24
		# Removed: hint.text = "마왕 처치! [기록] 메뉴의 리포트에서 원정 기록을 확인하세요."   # Modified: 리포트 연결
		hint.text = "마왕 처치!"   # Modified: 리포트 연결   # Modified: C-24 — 글 줄임
	elif _at_wall():   # Modified: C-21 — gm.blocked 는 스킬이 켜질 때마다 꺼져 화면이 오르내렸음
		hint.text = "보스에 막혔습니다. 소환·강화·승급으로 전투력을 올리거나, 기록을 넘겼다면 환생하세요."
		# Modified: 배수를 %.1f 로 찍어 격차가 크면 수십 자리가 되어 화면 폭을 밀어내던 것 → 다른 숫자처럼 줄여 씀
		# Removed: hint.text = "보스에 막혔습니다 — 필요 전투력 %s (지금 %s, x%s 부족)" % [NumFmt.korean(gm.req()), NumFmt.korean(gm.cp()), NumFmt.korean(gm.req() / maxf(gm.cp(), 1.0))]   # Modified: 루프 10회차 — 장르 공통: 부족한 양 + 지금 할 수 있는 성장 추천
		hint.text = "필요 전투력 %s" % NumFmt.cp(gm.req())   # Modified: 루프 10회차 — 장르 공통: 부족한 양 + 지금 할 수 있는 성장 추천   # Modified: C-24 — 글 줄임   # Modified: C-113 — NumFmt.cp
		if gm.ratio() >= 1.0:   # Added: C-21 — 스킬 버프까지 넣은 값
			# Removed: hint.text = "보스 도전 중 — 스킬이 켜져 있는 동안 필요 전투력을 넘었습니다"
			hint.text = "보스 도전 중"   # Modified: C-24 — 글 줄임
		var todo: Array = []
		if gm.gold >= gm.stat_cost(0):
			todo.append("[성장] 능력치 강화")
		# Removed: for cs in Codex.SYS:   # C-480 — 보여 주지 않는 글(C-24)을 만들려고 0.1초마다 도감을 다 훑던 것
		# Removed: 	if Codex.list(cs).any(func(it): return Codex.can_up(gm, it["id"])):
		# Removed: 		todo.append("[%s] 일괄 강화" % PlayerGame.SYSTEM_NAMES[cs])
		if gm.gems >= PlayerGame.PULL_GEMS * 10:
			todo.append("[소환] 10회")
		if Daily.qh_cost(gm) == 0.0:
			todo.append("[빠른 사냥] 무료")
		if not gm.inbox.is_empty():
			todo.append("[우편] 받기")
		# Removed: hint.text += "\n추천: " + (" · ".join(todo.slice(0, 4)) if not todo.is_empty() else "환생해 증표로 영구 강화")
		pass   # Modified: C-24 — 글 줄임
		var bp := Items.boss_pet(gm)   # Added: 보스 피해 펫 추천
		if bp != "":
			var bv := bp.split("_")
			# Removed: hint.text += "\n[펫] %s(보스 피해)를 편성하면 보스전이 쉬워집니다." % Items.name_of(3, int(bv[0]), int(bv[1]))
			pass   # Modified: C-24 — 글 줄임
	elif r >= CheatModel.DASH_RATIO:
		# hint.text = "질주 중!"   # Removed: G-2
		hint.text = ""   # Modified: G-2 — 장르 메인 화면엔 상태 설명 글이 없음 (전투 화면이 보여 줌)
	else:
		# hint.text = "자동 전투 중"   # Removed: G-2
		hint.text = ""   # Modified: G-2
	# if gm.offline_msg != "":   # Removed: G-2 — 오프라인 보상은 이미 팝업 카드로 보여 줌 (소식 칸에 계속 남던 줄)
	# 	hint.text += "\n" + gm.offline_msg
	if gm.last_ach.size() > 0 and gm.last_ach != _last_ach_seen:   # Added: 업적 달성 알림 띠
		for an in gm.last_ach:
			# Removed: battle_view.toast("업적 달성!  %s  (다이아 +%d)" % [an, Achievements.REWARD])
			# Removed: battle_view.toast("%s   다이아 +%d" % [an, Achievements.REWARD])   # Modified: C-24 — 글 줄임
			# Removed: battle_view.toast("%s   다이아 +%d" % [an, Achievements.reward(Achievements.list(gm).filter(func(q): return q[1] == an)[0][0])])   # Modified: C-24 — 글 줄임 / C-211
			var aid: String = Achievements.list(gm).filter(func(q): return q[1] == an)[0][0]   # Modified: C-534 — 칭호를 얻으면 칭호도
			battle_view.toast("%s   다이아 +%d%s" % [an, Achievements.reward(aid), "   칭호 " + Achievements.TITLES[aid][0] if Achievements.TITLES.has(aid) else ""])
		_sfx("enhance")
	_last_ach_seen = gm.last_ach
	var mr: bool = _badge.has("미션")   # Modified: C-426 — 같은 계산을 두 번 하던 것
	# Removed: var mr: bool = Badges.menus(gm).has("미션")   # Added: 미션 보상이 새로 생기면 알림 띠
	# C-211 — 길·시련 없앰
	# Removed: if gm.trial_news != "":   # Added: C-186
		# Removed: battle_view.toast("시련 완료   특성 포인트 +1")
	# Removed: 	battle_view.toast("시련 완료   다이아 +%s" % NumFmt.korean(PlayerGame.TRIAL_GEMS) if gm.traits_capped() else "시련 완료   특성 포인트 +1")   # Modified: C-194
	# Removed: 	gm.trial_news = ""
	if gm.rebirth_news > 0:   # Added: C-359 — 자동 환생이 말없이 일어나 전투력이 갑자기 떨어져 보이던 것
		battle_view.rebirth("증표 +%d" % gm.rebirth_news)
		gm.rebirth_news = 0
	var calm := not _modal_open() and Time.get_ticks_msec() - _modal_ms > 600   # Added: C-629 — 켤 때 줄지어 뜨는 창 사이의 틈에 알림이 나와 다음 창 뒤에 깔리지 않게
	if gm.promo_news and calm:   # Added: C-629 — 자동 환생·소환은 알리는데 자동 승급만 말없이 되던 것 (쉬고 오면 받은 승급석이 사라져 보임)
		battle_view.toast("승급 %d단" % gm.tier)
		battle_view.power_up()
		_sfx("promote")
		gm.promo_news = false
	if gm.batch_news > 0:   # Added: C-192 — 다이아가 말없이 줄어들던 것
		battle_view.toast("자동 소환 %s회" % NumFmt.korean(gm.batch_news))
		gm.batch_news = 0
	# Removed: if gm.exp_news > 0.0:
	if gm.exp_news > 0.0 and calm:   # Modified: C-397 — 방치 보상 창 뒤에서 사라지지 않게 / Added: C-182 — 원정이 끝나도 아무 표시가 없던 것
		battle_view.toast("원정 완료   다이아 +%s" % NumFmt.korean(roundf(gm.exp_news)))
		gm.exp_news = 0.0
	if gm.idle_news > 0.0 and calm:   # Added: C-624
		battle_view.toast("방치 보상   다이아 +%s" % NumFmt.korean(gm.idle_news))
		gm.idle_news = 0.0
	if mr and not _mission_ready and _ready_done:
		# Removed: battle_view.toast("미션 완료!  [미션]에서 보상을 받으세요")   # Modified: 버튼 이름 맞춤
		battle_view.toast("미션 완료")   # Modified: C-53 — 글 줄임 (누르면 미션 화면)
	_mission_ready = mr
	grow_btn.visible = _at_wall()   # Added: 막혔을 때만
	# Removed: boss_btn.get_parent().visible = gm.blocked   # Added: G-3
	var bb: Control = boss_btn.get_parent()
	# Removed: bb.visible = _at_wall() and battle_view._fail_t <= 0.0   # Modified: C-4 — "도전 실패" 띠가 떠 있는 동안은 숨김 (같은 자리)
	# Removed: bb.visible = _at_wall() and battle_view._fail_t <= 0.0 and not battle_view.in_contest()   # Modified: C-35 (C-4: "도전 실패" 띠가 떠 있는 동안은 숨김)
	bb.visible = _at_wall() and battle_view._fail_t <= 0.0 and not battle_view.in_contest() and battle_view._world_t <= 0.0   # Modified: C-297 — 새 월드 이름 위에 단추가 겹치던 것
	bb.offset_top = minf(98.0, battle_view.size.y - 86.0 - BTN_MIN_H)   # 페이지가 열려 전투 띠가 낮아지면 예전처럼 바닥 기준   # Modified: C-12 — 172 → 98, 키 큰 보스의 이름·체력 막대 위로
	bb.offset_bottom = bb.offset_top
	boss_btn.disabled = gm.boss_auto or not gm.farming   # 자동 도전이면 저절로 다시 도전
	# Removed: boss_btn.text = "⚔ 자동 도전 중" if gm.boss_auto else "⚔ 보스 도전"
	# Removed: boss_btn.text = "자동 도전 중" if gm.boss_auto else "보스 도전"   # Modified: C-24 — 글 줄임
	boss_btn.visible = not gm.boss_auto   # Modified: C-35 — "자동 도전 중" 과 [자동 도전] 토글이 나란히 같은 말을 하던 것
	boss_auto_btn.set_pressed_no_signal(gm.boss_auto)
	if gm.blocked:
		# Removed: grow_btn.modulate = Color(1, 1, 1, 0.75 + 0.25 * sin(Time.get_ticks_msec() / 200.0))
		grow_btn.modulate = Color.WHITE * (1.05 + 0.07 * sin(Time.get_ticks_msec() / 200.0))   # Modified: C-30 — 흐려져서 못 누르는 버튼처럼 보이던 것
	skill_auto_btn.set_pressed_no_signal(gm.skill_auto)   # Added: 스킬 버튼 쿨다운 표시
	for i in range(skill_btns.size()):
		# Removed: var sn: String = PlayerGame.SKILLS[i][0]
		# Removed: var sn: String = gm.skill_name(i)   # Modified: 도감 스킬 이름   # C-547 — 쓰는 곳이 없어짐
		# Removed: if gm.active_skill(i) != "":   # Added: 루프 4회차 — 버튼엔 짧게 "SSR 베기" (긴 이름은 잘려 구분이 안 됨), 전체 이름은 툴팁
			# sn = "%s %s" % [Codex.rarity_name(gm.active_skill(i)), ["베기", "낙뢰", "회오리"][i]]   # Removed: 버튼 폭에 "SR"만 남고 잘림
			# Removed: sn = ["베기", "낙뢰", "회전"][i]   # Modified: 이름만(두 글자, "회오리"는 잘림), 등급은 글자색으로
			# Removed: sn = ["베기", "낙뢰", "회전", "찌르기", "폭발"][PlayerGame.SKILL_SHAPES.find(Codex.item(gm.active_skill(i))["shape"])]   # Modified: C-103
			# Removed: skill_btns[i].add_theme_color_override("font_color", Codex.rarities[int(Codex.item(gm.active_skill(i))["rarity"])]["color"].lightened(0.3))   # C-426 — 아래로 (바뀔 때만)
		var sid := gm.active_skill(i)   # Added: 도감 스킬 아이콘·설명
		# Removed: if i == 0 and not eq_slots.is_empty() and eq_slots[0][1].is_visible_in_tree():   # Added: G-14 — 장비 착용 칸 (보일 때만)
			# Removed: for k in range(EQ_SLOTS.size()):
				# Removed: var eb := ""
				# Removed: for it in Codex.list(0):
					# Removed: if EQ_SLOTS[k][1].has(it["shape"]) and Codex.copies(gm, it["id"]) > 0 and (eb == "" or [it["rarity"], Codex.lv(gm, it["id"])] > [Codex.item(eb)["rarity"], Codex.lv(gm, eb)]):
						# Removed: eb = it["id"]
				# Removed: eq_slots[k][0].texture = UiTheme.icon(Codex.icon(eb)) if eb != "" else null   # Modified: 그래픽 개편
				# Removed: eq_slots[k][1].text = "%s\n%s" % [EQ_SLOTS[k][0], Codex.rarity_name(eb) if eb != "" else "없음"]
				# Removed: eq_slots[k][1].add_theme_color_override("font_color", Codex.color(eb) if eb != "" else UiTheme.TEXT_DIM)
		# Removed: if i < sk_slots.size() and sk_slots[i][1].is_visible_in_tree():   # Added: G-13 — 장착 스킬 칸 (보일 때만)
			# Removed: sk_slots[i][0].texture = UiTheme.icon(Codex.icon(sid)) if sid != "" else UiTheme.icon("res://assets/icons/skill_%d.png" % i)   # Modified: 그래픽 개편
			# Removed: sk_slots[i][1].text = "장착 %d\n%s\nx%.2f · %d초" % [i + 1, gm.skill_name(i), gm.skill_power(i), int(PlayerGame.SKILLS[i][3])]
		if i == 0 and eq_slots[0].is_visible_in_tree():   # Modified: C-60
			# Removed: eq_slots[0].get_parent().queue_redraw()   # Added: C-134 — 날개·탈것을 사면 바로 보이게
			for k in range(EQ_SLOTS.size()):
				# Removed: _eq_tile(eq_slots[k], _eq_id(0, k), EQ_SLOTS[k][0])
				var eqid := _eq_id(0, k)   # Modified: C-457 — 장착 효과를 칸에
				_eq_tile(eq_slots[k], eqid, EQ_SLOTS[k][0] if eqid == "" else "%s\n+%.0f%%" % [EQ_SLOTS[k][0], Codex.equip_value(gm, eqid) * 100.0])
				if _eq_id(0, k) == "":   # Added: C-101 — 빈 칸은 무엇을 끼우는 자리인지 실루엣으로
					_ghost(eq_slots[k], Codex.icon(Codex.items.filter(func(x): return int(x["system"]) == 0 and EQ_SLOTS[k][1].has(x["shape"]))[0]["id"]), 74)
		if sk_slots[i].is_visible_in_tree():
			if i == 0:   # Added: C-135
				sk_slots[0].get_parent().queue_redraw()
			_eq_tile(sk_slots[i], sid, "%s\nx%.2f · %d초" % [gm.skill_name(i), gm.skill_power(i), gm.skill_wait(i)])
			if sid == "":
				# Removed: sk_slots[i].icon = UiTheme.icon("res://assets/icons/skill_%d.png" % i)
				_base_skill_tile(sk_slots[i], i)   # Modified: C-234
		if skill_btns[i].get_meta("sid", "-") != sid:
			skill_btns[i].set_meta("sid", sid)
			if sid != "":   # Modified: C-426 — 0.1초마다 색을 다시 넣어 단추를 새로 그리던 것
				_tint(skill_btns[i], "font_color", Codex.rarities[int(Codex.item(gm.active_skill(i))["rarity"])]["color"].lightened(0.3))   # Modified: C-527
			# Removed: skill_btns[i].icon = UiTheme.icon(Codex.icon(sid), 32) if sid != "" else UiTheme.icon("res://assets/icons/skill_%d.png" % i, 32)   # Modified: 그래픽 개편
			skill_btns[i].icon = UiTheme.icon(Codex.icon(sid), 56) if sid != "" else UiTheme.icon("res://assets/icons/skill_%d.png" % i, 50)   # Modified: C-43
			_skill_slot_col(skill_btns[i], Codex.rarities[int(Codex.item(sid)["rarity"])]["color"] if sid != "" else Color("5f74c8"))   # Added: C-200
			skill_btns[i].expand_icon = false   # 도감 아이콘은 32px 그대로 (확대하면 글자에 밀려 사라짐)
		# Removed: skill_btns[i].tooltip_text = "%s — %d초간 전투력 x%.2f (쿨타임 %d초) · 단축키 %d\n스킬 도감에서 더 좋은 %s 스킬을 얻거나 강화하면 위력이 오릅니다" % [gm.skill_name(i), int(PlayerGame.SKILLS[i][2]), gm.skill_power(i), int(PlayerGame.SKILLS[i][3]), i + 1, ["베기", "낙뢰", "회오리"][i]]
		if _due(1): skill_btns[i].tooltip_text = "%s   %d초간 전투력 x%.2f (쿨타임 %d초)" % [gm.skill_name(i), int(PlayerGame.SKILLS[i][2]), gm.skill_power(i), gm.skill_wait(i)]   # Modified: C-24 — 글 줄임
		var on: bool = gm.skill_left[i] > 0.0   # Added: 발동 순간 감지 → 스킬 연출 (손으로·자동 모두)
		if on and not _skill_on.get(i, false):
			# Removed: battle_view.skill_fx(i, sn)
			battle_view.skill_fx(PlayerGame.SKILL_SHAPES.find(Codex.item(sid)["shape"]) if sid != "" else i, gm.skill_name(i), Codex.icon(sid) if sid != "" else "", int(Codex.item(sid)["rarity"]) if sid != "" else 0)   # Modified: C-548 — 등급   # Modified: C-547 — 줄임말(sn)이라 30가지 스킬이 모두 "베기!" "낙뢰!" 들로만 뜨던 것 → 제 이름   # Modified: C-103
			_sfx("summon")
		_skill_on[i] = on
		# Removed: skill_btns[i].text = sn + ("\n발동 %.0f초" % gm.skill_left[i] if gm.skill_left[i] > 0.0 else ("\n%.0f초" % ceilf(gm.skill_cd[i]) if gm.skill_cd[i] > 0.0 else "\n준비"))
		# Removed: skill_btns[i].text = sn + ("\n%.0f초" % (gm.skill_left[i] if on else ceilf(gm.skill_cd[i])) if on or gm.skill_cd[i] > 0.0 else "\n준비")
		_skill_slot_set(skill_btns[i], gm.skill_left[i], gm.skill_cd[i], gm.skill_wait(i))   # Modified: C-455 / C-43
		# Removed: skill_btns[i].add_theme_color_override("font_disabled_color", Color("7dff9a") if on else Color("8f98c0"))   # Modified: C-34 — "발동 16초" 는 칸에서 잘림 → 쓰는 중이면 초록 숫자
		pass
		# Removed: skill_btns[i].disabled = gm.skill_cd[i] > 0.0
		pass
	# Removed: var cpid: Array = Companions.party(gm) if gm.trial != "solo" else []   # Added: 편성 동료 스킬 버튼 갱신
	var cpid: Array = Companions.party(gm)   # Added: 편성 동료 스킬 버튼 갱신   # Modified: C-211
	for ci in range(comp_sk_btns.size()):
		var cb: Button = comp_sk_btns[ci]
		cb.visible = ci < cpid.size()
		if not cb.visible:
			continue
		var cid: String = cpid[ci]
		var cinf := Companions.info(cid)
		if cb.get_meta("cid", "") != cid:
			cb.set_meta("cid", cid)
			# Removed: var cimg: Image = load(Companions.sprite(gm, cid)).get_image()   # 도트(25x38)를 버튼 높이에 맞춰 키움 (최근접)
			# Removed: cimg.resize(cimg.get_width() * 40 / cimg.get_height(), 40, Image.INTERPOLATE_NEAREST)
			# Removed: cb.icon = ImageTexture.create_from_image(cimg)
			# Removed: cb.icon = UiTheme.icon(Companions.face(gm, cid), 40)   # Modified: 그래픽 개편 — 얼굴 초상화
			cb.icon = UiTheme.icon(Companions.face(gm, cid), 54)   # Modified: C-43
			_skill_slot_col(cb, Codex.rarities[int(cinf["rarity"])]["color"])   # Added: C-200
		var cleft := Companions.active_left(gm, cid)
		var ccd: float = float(gm.comp_cd.get(cid, 0.0))
		# Removed: cb.text = "발동\n%.0f초" % cleft if cleft > 0.0 else ("%.0f초" % ceilf(ccd) if ccd > 0.0 else "준비")
		# Removed: cb.text = "%.0f초" % (cleft if cleft > 0.0 else ceilf(ccd)) if cleft > 0.0 or ccd > 0.0 else ""   # 준비되면 밝은 버튼 자체가 표시 ("준비" 는 칸에서 잘림)
		_skill_slot_set(cb, cleft, ccd, Companions.skill_cd(gm, cid))   # Modified: C-43
		_tint(cb, "font_disabled_color", Color("7dff9a") if cleft > 0.0 else Color("8f98c0"))   # Modified: C-34   # C-527
		# Removed: cb.disabled = ccd > 0.0
		pass
		_tint(cb, "font_color", Companions.color(cid).lightened(0.3))   # Modified: C-527
		# Removed: cb.tooltip_text = "%s · %s — %d초간 %s +%.0f%% (쿨타임 %d초)\nAUTO 를 끄면 직접 눌러 씁니다" % [cinf["name"], cinf["skill"], int(Companions.SKILL_DUR), Companions.SKILL_NAMES[int(cinf["skill_type"])], Companions.skill_value(gm, cid) * 100.0, int(Companions.skill_cd(cid))]
# Removed: cb.tooltip_text = "%s · %s   %d초간 %s +%.0f%% (쿨타임 %d초)" % [cinf["name"], cinf["skill"], int(Companions.SKILL_DUR), Companions.SKILL_NAMES[int(cinf["skill_type"])], Companions.skill_value(gm, cid) * 100.0, int(Companions.skill_cd(cid))]   # Modified: C-24 — 글 줄임
		if _due(1): cb.tooltip_text = Companions.describe(gm, cid)   # Modified: C-25
	var qq := Tutorial.quest(gm)   # Added: 가이드 퀘스트 줄
	# Removed: quest_label.text = "퀘스트 %d  ·  %s  (%s / %s)" % [gm.quest_idx + 1, qq[0], NumFmt.korean(qq[1]), NumFmt.korean(qq[2])]
	quest_label.text = "퀘스트 %d   %s" % [gm.quest_idx + 1, qq[0]]   # Modified: C-439 — 번호 / C-202
	if quest_pips.get_meta("i", -1) != gm.quest_idx:   # Added: C-439
		quest_pips.set_meta("i", gm.quest_idx)
		quest_pips.queue_redraw()
	(quest_gem.get_meta("n") as Label).text = str(int(Tutorial.quest_gems(gm)))   # Added: C-439
	if Tutorial.quest_def(gm)[0] == "stage" and qq[1] >= qq[2] - 50:   # Added: C-476 — "4.39만 / 4.39만"으로 늘 꽉 차 보이던 것 → 이번 50스테이지에서 얼마나 왔는지
		qq = [qq[0], qq[1] - qq[2] + 50, 50]
	quest_num.text = "%s / %s" % [NumFmt.korean(qq[1]), NumFmt.korean(qq[2])]
	if Tutorial.quest_def(gm)[0] == "stage" and qq[2] > 50:   # Added: C-590 — "3-4000 돌파"에 "1.29만 / 1.4만"으로 나와 지금 스테이지와 이어지지 않던 것
		quest_num.text = Formulas.label(int(qq[1]))
	quest_gem.visible = not Tutorial.quest_ready(gm)
	quest_prog.value = clampf(float(qq[1]) / maxf(float(qq[2]), 1.0), 0.0, 1.0) * 100.0   # Added
	# quest_btn.disabled = not Tutorial.quest_ready(gm)   # Removed: 아직이면 [바로 가기 ▶]
	# Removed: quest_btn.text = "보상 받기" if Tutorial.quest_ready(gm) else "바로 가기 ▶"   # Added
	# Removed: quest_btn.text = "받기  %d" % int(Tutorial.QUEST_GEMS) if Tutorial.quest_ready(gm) else "바로 가기 ▶"   # Modified: C-72 — 무엇을 받는지
	quest_btn.text = "받기  %d" % int(Tutorial.quest_gems(gm)) if Tutorial.quest_ready(gm) else "이동"   # Modified: C-202 / C-72 — 무엇을 받는지
	quest_btn.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 24) if Tutorial.quest_ready(gm) else null
	_mid_icon(quest_btn)   # Added: C-370
	quest_btn.visible = Tutorial.quest_ready(gm) or not page_area.visible or page_title.text == HOME_PAGE or page_title.text != Tutorial.quest_page(gm)   # Added: C-124 — 이미 그 화면이면 눌러도 그대로인 [바로 가기] 숨김
	_tint(quest_label, "font_color", UiTheme.GOLD if Tutorial.quest_ready(gm) else UiTheme.TEXT)   # Modified   # C-527
	var tut := Tutorial.next_step(gm)   # Added: 튜토리얼 안내 한 줄
	if tut != "":
		hint.text += ("\n" if hint.text != "" else "") + tut   # Modified: G-2 — 빈 첫 줄 없이
	btn_prestige.disabled = not gm.can_prestige()
	# Removed: btn_prestige.text = "환생 (증표 +%d)" % gm.marks_preview() if gm.can_prestige() else "환생 (기록을 넘겨야 함)"
	# Removed: btn_prestige.text = "환생 (증표 +%d)" % gm.marks_preview() if gm.can_prestige() else "환생"   # Modified: C-24 — 글 줄임
	# Removed: btn_prestige.text = "환생 (증표 +%d)" % gm.marks_preview() if gm.marks_preview() > 0 else "환생"   # Modified: C-195 / C-24 — 글 줄임
	btn_prestige.text = "환생  " + _rebirth_x() if gm.marks_preview() > 0 else "환생"   # Modified: C-232 — "증표 +109" 로는 얼마나 좋은지 모르던 것
	btn_promote.disabled = not gm.can_promote()
	# Removed: btn_promote.text = "승급 %d → %d단 (승급석 %d)" % [gm.tier, gm.tier + 1, gm.stone_need()]
	# Removed: btn_promote.text = "승급 %d → %d단 (승급석 %s / %d)" % [gm.tier, gm.tier + 1, NumFmt.korean(float(gm.stones)), gm.stone_need()]   # Modified: 루프 59회차 — 보유 / 필요
# Removed: 	btn_promote.text = "승급 %d → %d단 (승급석 %s)" % [gm.tier, gm.promote_target(), NumFmt.korean(float(gm.stones))]   # Modified: 루프 60회차 — 한 번에 오를 수 있는 단계까지
	btn_promote.text = "승급 %d단" % gm.promote_target()   # Modified: C-39 — 제목 줄에 들어가게
	# Added: 장르 공통 — 늘 떠 있는 회색 버튼 대신, 할 수 있을 때만 금색으로 나타남 (조건 안내는 퀘스트·메시지 상자)
	var on_home := not page_area.visible or page_title.text == HOME_PAGE   # Added: G-8 — 승급·환생은 성장 화면(또는 메인)에서만 (다른 메뉴마다 위에 떠 있던 줄)
	btn_promote.visible = not btn_promote.disabled and on_home   # Modified: G-8
# Removed: 	promo_row.visible = btn_promote.visible or (_at_wall() and gm.marks_preview() >= 3 or gm.loops > 0 or gm.best >= 3000) and gm.can_prestige() and on_home or buff_label.text != ""   # Added: G-8 — 보일 것이 없으면 빈 줄도 숨김   # Modified: C-30 — 이벤트는 따로
	# Removed: promo_row.visible = buff_label.text != ""   # Modified: C-39
	promo_row.visible = false   # Modified: C-188
	# btn_prestige.visible = not btn_prestige.disabled   # Removed: G-5
	btn_prestige.visible = not btn_prestige.disabled and (_at_wall() and gm.marks_preview() >= 3 or gm.loops > 0 or gm.best >= 3000) and on_home   # Modified: G-8   # Modified: G-5 — 장르 공통: 환생은 벽에 막혔을 때 나타남 (첫 화면부터 보이던 것)
	# Removed: btn_promote.modulate = UiTheme.GOLD.lightened(0.4)
	_hl(btn_promote, true)
	# Removed: btn_prestige.modulate = UiTheme.GOLD.lightened(0.4)
	# Removed: _hl(btn_prestige, true)
	_hl(btn_prestige, gm.marks_preview() > 0 and _at_wall())   # Modified: C-195 — 기록을 한 칸만 넘어도 금색이라 일찍 환생하게 떠밀던 것
	for s in range(Formulas.SYSTEM_COUNT if _due(3) else 0):   # Modified: C-426
		var best_k := -1
		for k in range(Formulas.GRADE_COUNT):
			if gm.holdings[s][k] > 0:
				best_k = k
		var txt := "아직 없음"   # Modified: 카드 제목에 시스템 이름이 있어 생략
		if best_k >= 0:
			var n: int = gm.holdings[s][best_k]
			txt = "%s  ★%d  (%s장)\n배율 x%s" % [PlayerGame.GRADE_NAMES[best_k], mini(4, PlayerGame._floor_log2(n)) + 1, NumFmt.count(n), NumFmt.korean(gm.system_mult(s) * gm.complete_mult(s))]   # Modified: 카드형 두 줄
		if gm.pool_world() >= 2 and gm.holdings[s][gm.pool_top()] == 0:   # Added: 월드 개방으로 새로 열린 최고 등급을 아직 못 뽑았으면 NEW (첫 소환 전까지)
			# Removed: txt += "\n🆕 NEW [%s] 등장!" % PlayerGame.GRADE_NAMES[gm.pool_top()]
			txt += "\nNEW [%s]" % PlayerGame.GRADE_NAMES[gm.pool_top()]   # Modified: C-24 — 글 줄임
		if Codex.SYS.has(s):   # Added: 장비·유물은 도감 등급(N~EX)으로
			var cbest := -1
			for cit in Codex.list(s):
				if Codex.copies(gm, cit["id"]) > 0:
					cbest = maxi(cbest, int(cit["rarity"]))
			# Modified: 루프 30회차 — "도감" 빼서 "종" 한 글자만 다음 줄로 넘어가던 것 방지
			txt = "아직 없음" if cbest < 0 else "최고 %s · %d/%d종\n배율 x%s" % [Codex.rarities[cbest]["name"], Codex.discovered(gm, s), Codex.list(s).size(), NumFmt.korean(gm.system_mult(s) * gm.complete_mult(s) * Codex.cp_mult(gm) if s == 0 else gm.system_mult(s) * gm.complete_mult(s))]
			var top_r := Codex.rarity_of_grade(gm.pool_top())
			if gm.pool_world() >= 2 and int(Codex.rarities[top_r]["min_grade"]) == gm.pool_top() and gm.holdings[s][gm.pool_top()] == 0:
				# Removed: txt += "\n🆕 NEW [%s] 등급 등장!" % Codex.rarities[top_r]["name"]
				txt += "\nNEW [%s]" % Codex.rarities[top_r]["name"]   # Modified: C-24 — 글 줄임
		if s == Companions.SYS:   # Added: 동료 — 최고 등급·보유 수
			var cb := -1
			for cc in Companions.all:
				if Companions.owned(gm, cc["id"]):
					cb = maxi(cb, int(cc["rarity"]))
			txt = "아직 없음" if cb < 0 else "최고 %s · 동료 %d/%d명\n배율 x%s" % [Codex.rarities[cb]["name"], Companions.discovered(gm), Companions.all.size(), NumFmt.korean(gm.system_mult(s) * gm.complete_mult(s) * Companions.cp_mult(gm))]
		if Codex.SYS.has(s) or s == Companions.SYS:   # Added: 루프 8회차 — 내부 "배율 x113" 대신 장르 공통 천장(확정까지 남은 횟수)
			# Removed: var wleft := gm.wish_need(s) - int(gm.wish_gauge[s])
			pass   # C-215
# Removed: 			txt = txt.replace(txt.get_slice("\n", 1), "%s 확정까지 %s회" % [Codex.rarities[Codex.rarity_of_grade(gm.wish_grade(s))]["name"], NumFmt.korean(wleft)]) if txt.contains("\n") else txt
			txt = txt.replace("\n" + txt.get_slice("\n", 1), "") if txt.contains("\n") else txt   # Modified: C-40 — "UR 확정까지 11.6만회" → 아래 막대
			_refresh_summon_faces(s)
			if gm.wish_covered(s):   # Added: C-412 — 옛 저장에서 쓸모없는 등급을 골라 둔 때
				gm.wish[s] = 0
			wish_btns[s].get_parent().visible = gm.first_ten(s) or not gm.wish_covered(s)   # Added: C-412 — "SSR 확정까지 920회" 아래에 더 늦은 "SSR 확정 80 / 3920" 이 또 있던 것
			# Removed: wish_btns[s].visible = not gm.wish_covered(s)
			var w0: int = int(gm.wish[s])   # Modified: C-545 — 고를 등급이 하나뿐이면 [등급 변경] 을 숨김
			gm.wish_cycle(s)
			wish_btns[s].visible = not gm.wish_covered(s) and int(gm.wish[s]) != w0
			gm.wish[s] = w0
			var wr := float(gm.wish_gauge[s]) / maxf(float(gm.wish_need(s)), 1.0)
			summon_bars[s][3].value = wr
			# Removed: summon_bars[s][4].text = "%d회 남음" % wleft if wleft < 10000 else "%.1f%%" % (wr * 100.0)
			summon_bars[s][4].text = "%s / %s" % [NumFmt.korean(floorf(gm.wish_gauge[s])), NumFmt.korean(ceilf(gm.wish_need(s)))]   # Modified: C-502 — "41.4 / 577" / C-215 — 19.8% 가 뽑힐 확률처럼 읽히던 것 → 위 소환 레벨 줄과 같은 꼴
			var wrr: Dictionary = Codex.rarities[Codex.rarity_of_grade(gm.wish_grade(s))]
			summon_bars[s][5].text = "%s%s 확정" % [wrr["name"], "+".repeat(gm.wish_grade(s) - int(wrr["min_grade"]))]   # Modified: C-89 — 이름은 같은 SR 인데 확정 횟수만 세 배로 늘어 보이던 것 → 더 센 SR 은 SR+
			if gm.first_ten(s):   # Added: C-152
				summon_bars[s][3].value = 1.0
				summon_bars[s][4].text = "SR 1명 확정"
				summon_bars[s][5].text = "첫 10회"
		summon_rows[s].text = txt
		_tint(summon_rows[s], "font_color", UiTheme.GOLD if txt.contains("NEW [") else UiTheme.TEXT)   # Added   # C-527
		# Removed: sumlv_btns[s].text = "소환 Lv %d/%d (조각 %s)" % [gm.sumlv[s], gm.sumlv_cap(), NumFmt.korean(gm.sumlv_cost(s))]   # Added: 소환 레벨 표시
		# Removed: sumlv_btns[s].text = "소환 Lv %d/%d (조각 %s/%s)" % [gm.sumlv[s], gm.sumlv_cap(), NumFmt.korean(float(gm.frag[s])), NumFmt.korean(gm.sumlv_cost(s))]   # Modified: 루프 61회차 — 보유/필요
# Removed: 		sumlv_btns[s].text = "소환 Lv %d    %s / %s" % [gm.sumlv[s], NumFmt.korean(float(gm.frag[s])), NumFmt.korean(gm.sumlv_cost(s))]   # Modified: C-30
		var smx: bool = int(gm.sumlv[s]) >= gm.sumlv_cap()   # Modified: C-40 — 긴 버튼 글 → 레벨 글 + 막대 + [레벨 업]
		# Removed: summon_bars[s][0].value = 1.0 if smx else float(gm.frag[s]) / maxf(gm.sumlv_cost(s), 1.0)
		# Removed: summon_bars[s][1].text = "최대" if smx else "%s / %s" % [NumFmt.korean(float(gm.frag[s])), NumFmt.korean(gm.sumlv_cost(s))]
		summon_bars[s][0].value = 1.0 if smx else float(gm.sum_exp[s]) / maxf(gm.sumlv_cost(s), 1.0)   # Modified: C-400
		summon_bars[s][1].text = "최대" if smx else "%s / %s" % [NumFmt.korean(floorf(gm.sum_exp[s])), NumFmt.korean(ceilf(gm.sumlv_cost(s)))]
		summon_bars[s][2].text = "소환 Lv %d" % gm.sumlv[s]
		sumlv_ex[s].text = "추가 +%.1f%%" % (gm.sumlv_bonus(s) * 100.0)   # Added: C-254
		# Removed: sumlv_ex[s].visible = int(gm.sumlv[s]) > 0
		sumlv_ex[s].visible = gm.sumlv_bonus(s) > 0.0   # Modified: C-443
		summon_bars[s][0].get_meta("next").visible = not smx   # Added: P-15
		# Removed: sumlv_btns[s].disabled = smx or float(gm.frag[s]) < gm.sumlv_cost(s)
		sumlv_btns[s].disabled = not gm.sumlv_ready(s)   # Modified: C-400
		# Removed: _hl(sumlv_btns[s], int(gm.sumlv[s]) < gm.sumlv_cap() and gm.frag[s] >= gm.sumlv_cost(s))
		_hl(sumlv_btns[s], gm.sumlv_ready(s))   # Modified: C-328
		if int(gm.sumlv[s]) < gm.sumlv_cap():   # Modified: 루프 9회차 — 스킬 포함 모든 시스템 (Removed: Items.SLOTS.has(s) and)   # Added: 다음 종류 선택권·랜덤권 단계
			var nl: int = (int(gm.sumlv[s]) / Items.TICKET_EVERY + 1) * Items.TICKET_EVERY
			var nr: HBoxContainer = summon_bars[s][0].get_meta("next")   # Added: P-15
			nr.get_child(0).text = "Lv %d" % nl
			nr.get_child(2).text = NumFmt.korean(Items.sumlv_gems(nl))
			if nl <= gm.sumlv_cap():
				# Removed: sumlv_btns[s].text += " · Lv%d %s" % [nl, "선택권" if nl % Items.PICK_EVERY == 0 else "랜덤권"]
				pass   # Modified: C-30
				# Removed: sumlv_btns[s].text += " · Lv%d %s" % [nl, ("선택권" if nl % Items.PICK_EVERY == 0 else "랜덤권") if Items.SYS.has(s) else "다이아 %s" % NumFmt.korean(Items.sumlv_gems(nl))]   # Modified: 루프 9회차 — 옛 편성 은퇴 → 다이아
		wish_btns[s].text = "소원 %s (%d/%d)" % [PlayerGame.GRADE_NAMES[gm.wish_grade(s)], gm.wish_gauge[s], gm.wish_need(s)]   # Added: 소원 목록 표시
		if Codex.SYS.has(s) or s == Companions.SYS:   # Added: 루프 8회차 — 도감 시스템은 N~EX 이름으로 (옛 15등급 "영웅·전설" 표기 정리)
			# Removed: wish_btns[s].text = "확정 %s (%s/%s)" % [Codex.rarities[Codex.rarity_of_grade(gm.wish_grade(s))]["name"], NumFmt.korean(gm.wish_gauge[s]), NumFmt.korean(gm.wish_need(s))]
# Removed: 			wish_btns[s].text = "확정 등급 %s ▶" % Codex.rarities[Codex.rarity_of_grade(gm.wish_grade(s))]["name"]   # Modified: C-19 — 남은 횟수는 같은 카드 왼쪽에 있음, 누르면 등급이 바뀐다는 표시
			wish_btns[s].text = "등급 변경"   # Modified: C-40
	var sbest := gm.best_stat()   # Modified: C-77 — [일괄 강화]와 같은 기준, 살 수 있는 것만 추천
	# Removed: var sbest := -1   # Added: 일괄 강화가 먼저 고를 능력치(1레벨에 전투력이 가장 많이 오름)를 추천 표시
	# Removed: var sbg := 0.0
	# Removed: for si in range(4):
	# Removed: if gm.stats[si] >= gm.level_cap(si):
	# Removed: continue
	# Removed: var st: Array = gm.stats.duplicate()
	# Removed: st[si] += 1
	# Removed: var sg := PlayerGame.gold_part(st)   # Modified: / stat_cost 제거 — upgrade_all 과 같은 기준(1레벨 증가폭)으로 맞춤
	# Removed: if sg > sbg:
	# Removed: sbg = sg
	# Removed: sbest = si
	grow_all_btn.disabled = sbest < 0   # Added: C-354 — 살 것이 없는데 눌리는 색이던 것
	grow_all_btn.text = "일괄 강화" if sbest >= 0 else "승급 필요" if gm.stat_wait_tier(0) and gm.stat_wait_tier(1) else "골드 부족"   # Modified: C-481 / Added: C-376 — 왜 꺼졌는지 단추에 바로
	_charge(grow_all_btn, clampf(gm.gold / range(4).map(func(i): return gm.stat_cost(i)).min(), 0.0, 1.0))   # Added: C-444
	for i in range(4 if not _ticking or _tick_n % 2 == 0 and stat_rows[0].is_visible_in_tree() else 0):   # Modified: C-501 — 성장 화면이 보일 때만, 두 번에 한 번
		# Removed: stat_rows[i].text = "%s  Lv %d / %d   다음 %s 골드" % [...]
		var snx: Array = gm.stats.duplicate()   # Added: 다음 1레벨이 골드 능력치 배율(전투력)을 몇 % 올리는지
		# Removed: snx[i] += 1
		snx[i] += 1 if grow_mult == 1 else maxi(1, int(gm.stat_cost_n(i, grow_mult)[1]))   # Modified: C-33 — 고른 배수만큼 올렸을 때
		var sgain := (PlayerGame.gold_part(snx) / PlayerGame.gold_part(gm.stats) - 1.0) * 100.0
		# Removed: 위 한 줄 표시 (세로 화면에서 아무 데서나 줄바꿈)
		# Modified: 루프 28회차 — 치명 행이 0% 일 때 레벨당 효과(확률 +0.1%, 피해 +1%)와 짝 능력치를 안내
		# Removed: stat_rows[i].text = "%s  Lv %d%s\n%s" % [PlayerGame.STAT_NAMES[i], gm.stats[i], "" if gm.level_cap(i) >= PlayerGame.STAT_UNLIMITED else " / %d" % gm.level_cap(i), ("%s" % [("전투력 +%.2f%%" % sgain if sgain >= 0.005 else ("치명 확률 +0.1% (피해와 함께)" if i == 2 else "치명 피해 +1% (확률과 함께)"))]) if gm.stats[i] < gm.level_cap(i) else "최대 레벨"]   # Modified: 무제한 능력치는 상한 숫자 생략 / Modified: 세로 화면 — 1줄 이름·레벨, 2줄 비용·증가율로 고정   # Modified: 증가율 표시 (치명은 두 능력치의 곱이라 한쪽이 0이면 0%)
		var sn: int = snx[i] - gm.stats[i]   # Added: C-83
		# Removed: stat_rows[i].text = "%s  Lv %d%s\n%s" % [PlayerGame.STAT_NAMES[i], gm.stats[i], "" if gm.level_cap(i) >= PlayerGame.STAT_UNLIMITED else " / %d" % gm.level_cap(i), ("%s" % [(("전투력 +%.2f%%" if sgain < 10.0 else "전투력 +%.0f%%") % sgain if sgain >= 0.005 else ("치명 확률 +%.1f%%" % (0.1 * sn) if i == 2 else "치명 피해 +%d%%" % sn))]) if gm.stats[i] < gm.level_cap(i) else "최대 레벨"]   # Modified: 무제한 능력치는 상한 숫자 생략 / Modified: 세로 화면 — 1줄 이름·레벨, 2줄 비용·증가율로 고정   # Modified: 증가율 표시 (치명은 두 능력치의 곱이라 한쪽이 0이면 0%)   # Modified: C-24 — 글 줄임   # Modified: C-83 — 45회를 올려도 1회분만 보이던 것   # Modified: C-113
		# Removed: ... if sgain >= (0.1 if i >= 2 else 0.005) else ...   (아래 줄에서 기준만 바꿈)
		stat_rows[i].text = "%s  Lv %d%s\n%s" % [PlayerGame.STAT_NAMES[i], gm.stats[i], "" if gm.level_cap(i) >= PlayerGame.STAT_UNLIMITED else " / %d" % gm.level_cap(i), ("%s" % [("전투력 +%s%%" % _short_pct(sgain) if sgain >= (0.1 if i >= 2 and mini(gm.stats[2], gm.stats[3]) < 100 else 0.005) else ("치명 확률 +%.1f%%" % (0.1 * sn) if i == 2 else "치명 피해 +%d%%" % sn))]) if gm.stats[i] < gm.level_cap(i) else "최대 레벨"]   # Modified: 무제한 능력치는 상한 숫자 생략 / Modified: 세로 화면 — 1줄 이름·레벨, 2줄 비용·증가율로 고정   # Modified: 증가율 표시 (치명은 두 능력치의 곱이라 한쪽이 0이면 0%)   # Modified: C-24 — 글 줄임   # Modified: C-83 — 45회를 올려도 1회분만 보이던 것   # Modified: C-113 / C-184   # Modified: C-365 — 후반에 살 수 있는 횟수에 따라 "전투력 +1.6%"와 "치명 확률 +0.1%"를 오가던 것
		if i == 2 and gm.stats[2] > 0:   # Added: C-23 — 지금 확률과 다중 치명
			stat_rows[i].text = stat_rows[i].text.replace("\n", "   %s\n" % PlayerGame.crit_text(gm.stats[2]))   # Modified: C-114 — 증가율 뒤에 붙어 뜻이 안 보이던 것 → 이름 줄로
		# Removed: if i == sbest:   # Added: 추천 줄은 금색 + ★
		elif i == 3 and gm.stats[3] > 0:   # Added: C-507 — 치명 확률만 지금 값이 보이던 것
			stat_rows[i].text = stat_rows[i].text.replace("\n", "   +%s%%\n" % NumFmt.korean(float(gm.stats[3])))
			# stat_rows[i].text = "★ " + stat_rows[i].text + "  추천"   # Removed
			# Removed: stat_rows[i].text = "★ " + stat_rows[i].text.replace("\n", "  추천\n")   # Modified: 추천 표시는 첫 줄(이름·레벨) 끝에
			# Removed: stat_rows[i].text = stat_rows[i].text.replace("\n", "  추천\n")   # Modified: C-55 — 별 뺌
		stat_tags[i].visible = i == sbest   # Modified: C-354
		# Removed: stat_rows[i].add_theme_color_override("font_color", UiTheme.GOLD if i == sbest else UiTheme.TEXT)
		# Removed: stat_rows[i].add_theme_color_override("font_color", UiTheme.GOLD if i == sbest else UiTheme.TEXT)
		stat_gains[i].text = stat_rows[i].text.get_slice("\n", 1)   # Added: C-55
		var brk: int = (mini(gm.stats[0], gm.stats[1]) / 100 + 1) * 100   # Added: C-434 — 공격력과 체력이 함께 100레벨을 넘을 때마다 있던 보너스가 어디에도 안 보이던 것
		if i < 2:   # Modified: C-439
			var bon: bool = gm.stats[i] < brk and brk <= gm.level_cap(i)
			stat_brks[i][0].visible = bon
			stat_brks[i][1].value = maxi(0, gm.stats[i] - brk + 100)
			stat_brks[i][2].text = "%d / 100" % maxi(0, gm.stats[i] - brk + 100)
			# Removed: stat_gains[i].text += "   Lv %d 돌파 +%d%%" % [brk, roundi((Formulas.STAT_BREAK - 1.0) * 100.0)]
		stat_rows[i].text = stat_rows[i].text.get_slice("\n", 0)
		var smax: bool = gm.stats[i] >= gm.level_cap(i)   # Added: C-9 — 장르 공통: 비용은 버튼 안에, 골드가 모자라면 회색
		stat_btns[i].text = "최대" if smax else "강화\n%s" % _grow_cost_text(gm, i)
		stat_btns[i].icon = null if smax else UiTheme.icon("res://assets/icons/cur_gold.png", 26)
		stat_btns[i].disabled = smax or gm.gold < gm.stat_cost(i)
		if gm.stat_wait_tier(i):   # Added: C-481 — 승급해야 오르는데 몇백 일 치 골드 값이 적혀 있던 것
			stat_btns[i].text = "승급 필요"
			stat_btns[i].icon = null
		_charge(stat_btns[i], 0.0 if smax or gm.stat_wait_tier(i) else clampf(gm.gold / gm.stat_cost(i), 0.0, 1.0))   # Added: C-444
	# Removed: growth_info.text = "승급 %d단   증표 %d / %d   던전 %d/%d회 사용   입장권 %d/2" % [gm.tier, gm.marks, Formulas.mark_cap(gm.tier), gm.dungeon_runs, 1 + gm.ticket_runs, gm.ticket_runs]
	# Removed: growth_info.visible = gm.tier > 0 or gm.stones > 0 or gm.blocked or gm.best >= 1000   # Added: C-30 — 처음부터 보이던 승급 던전·유료 입장권은 벽을 만난 뒤에
	# Removed: growth_info.visible = gm.can_promote() or gm.tier > 0 or gm.stones > 0 or _at_wall() or gm.best >= 1000   # Modified: C-84 — 막힌 동안 승급 카드가 나왔다 사라졌다 하던 것   # Modified: C-87 — 승급할 수 있으면 늘 보임
	var spare := gm.stones_spare()   # Added: C-473
	growth_info.visible = spare > 0 or gm.tier < CheatModel.MAX_TIER and (gm.can_promote() or gm.tier > 0 or gm.stones > 0 or gm.best >= CheatModel.ZONE)   # Modified: P-24 — 100단을 다 오르면 승급 칸을 뺌   # Modified: C-179 — 1-500 전에는 승급할 수 없는데 막힌 화면에서 금색으로 권하던 것 / C-84
# Removed: 	growth_info.get_parent().get_child(growth_info.get_index() - 1).visible = growth_info.visible
	# Removed: growth_info.get_parent().visible = growth_info.visible   # Modified: C-39
	grow_dg_btn.get_parent().get_parent().get_parent().visible = growth_info.visible   # Modified: C-55
	# Removed: _hl(grow_all_btn, stat_btns.any(func(b): return not b.disabled))   # Added: C-39 — 올릴 것이 있으면 금색
	_hl(grow_all_btn, stat_btns.any(func(b): return not b.disabled))
	# Removed: C-388 — tapgold_btn.text = "골드 모으기\n+%s" % NumFmt.korean(Training.income(maxi(gm.max_g, 1)) * Training.TAP_STAGES * gm.gold_mult())   # Modified: C-42
	# Removed: growth_info.text = "승급 %d단   증표 %d / %d" % [gm.tier, gm.marks, Formulas.mark_cap(gm.tier)]   # Modified: C-24 — 글 줄임
	growth_info.text = "승급 %d단" % gm.tier   # Modified: C-55 — 증표는 환생 창에서
	var gst := (gm.tier + 1) * CheatModel.ZONE
	var gfar: bool = gm.best < gst   # 승급석이 있어도 기록이 모자라면 못 오름 → 모자란 쪽을 보여 줌
	# Removed: stone_bar[0].value = (float(gm.best) / gst) if gfar and gm.stones >= gm.stone_need() else clampf(float(gm.stones) / maxf(gm.stone_need(), 1.0), 0.0, 1.0)
	stone_bar[0].value = clampf(1.0 - float(gst - gm.best) / CheatModel.ZONE, 0.0, 1.0) if gfar and gm.stones >= gm.stone_need() else clampf(float(gm.stones) / maxf(gm.stone_need(), 1.0), 0.0, 1.0)   # Modified: C-402 — 꽉 찬 막대에 "돌파" 라 이미 넘은 것처럼 읽히던 것 → 이번 승급 구간의 진행
	# Removed: stone_bar[1].text = ("%s 돌파" % Formulas.label(gst)) if gfar and gm.stones >= gm.stone_need() else "%s / %s" % [NumFmt.korean(gm.stones), NumFmt.korean(gm.stone_need())]
	stone_bar[1].text = ("%s / %s" % [Formulas.label(gm.best), Formulas.label(gst)]) if gfar and gm.stones >= gm.stone_need() else "%s / %s" % [NumFmt.korean(gm.stones), NumFmt.korean(gm.stone_need())]   # Modified: C-402 — 꽉 찬 막대에 "돌파" 라 이미 넘은 것처럼 읽히던 것 → 이번 승급 구간의 진행
	var gdg: bool = gm.dungeon_available()
	var gtk: bool = not gdg and gm.ticket_runs < PlayerGame.TICKETS_PER_DAY
	# Removed: grow_dg_btn.text = "승급 던전" if not gtk else "입장권\n₩5,500"
	grow_dg_btn.text = "승급 던전" if gdg else "입장권\n₩" + _won(PlayerGame.STONE_TICKET_WON) if gtk else "내일 다시"   # Modified: C-232 — 왜 꺼졌는지 (레이드와 같은 말)
	grow_dg_btn.disabled = not gdg and not gtk
	if gfar and gm.stones >= gm.stone_need() and not gdg:   # Added: C-330 — 모자란 것은 스테이지인데 유료 입장권이나 "내일 다시"가 나오던 것
		grow_dg_btn.text = "승급 %d단" % (gm.tier + 1)
		grow_dg_btn.disabled = true
	if gm.can_promote():   # Added: C-87
		grow_dg_btn.text = "승급 %d단" % gm.promote_target()
		grow_dg_btn.disabled = false
	elif spare > 0:   # Added: C-473
		grow_dg_btn.text = "교환 +%s" % NumFmt.korean(spare)
		grow_dg_btn.disabled = false
		if gm.tier >= CheatModel.MAX_TIER:
			stone_bar[0].value = 1.0
			stone_bar[1].text = "최대"
	grow_dg_btn.icon = UiTheme.icon("res://assets/icons/cur_gem.png", 26) if spare > 0 and not gm.can_promote() else null   # Added: C-473
	_hl(grow_dg_btn, (gdg and gm.stones < gm.stone_need()) or gm.can_promote() or spare > 0)   # Modified: C-440 — 승급석이 남아도 금색이던 것 / C-87
	btn_promote.visible = btn_promote.visible and not growth_info.visible   # Added: C-87 — 카드에 있으면 머리의 버튼은 뺌
	# Removed: _check_offers(gm)   # Added: 조건부 한정 패키지 팝업
	if _ticking:   # Modified: C-611 — 보상을 받는 순간의 갱신이 보상 창보다 먼저 패키지 창을 열던 것 → 저절로 도는 갱신에서만
		_check_offers(gm)
	if _due(2):   # Added: C-426 — 상점은 따로 떼어 번갈아
		_refresh_shop(gm)
	_refresh_rest(gm)


func _refresh_shop(gm: PlayerGame) -> void:   # Added: C-426 — _refresh 의 상점 부분
	for cat in pkg_heads:   # Added: G-18 — 분류 탭: 고른 분류 제목만
		# Removed: pkg_heads[cat].visible = shop_tab == "" or shop_tab == cat
		var has: bool = Packages.ids(cat).any(func(id): return Packages.shown(gm, id) and not _pkg_owned(gm, id))   # Added: C-46 — 다 가진 분류는 제목·탭도 숨김
		# Removed: pkg_heads[cat].visible = has and (shop_tab == "" or shop_tab == cat)
		# Removed: pkg_heads[cat].visible = has and (shop_tab == cat or (shop_tab == "" and Packages.ids(cat).any(func(id): return Packages.can_buy(gm, id))))   # Modified: C-59
		# Removed: for b in shop_tab_btns:
			# Removed: if b.get_meta("k") == cat:
				# Removed: b.visible = has or shop_tab == cat
		# Removed: if shop_tab == cat:   # Added: C-131 — 고른 탭과 똑같은 제목이 바로 아래 또 나오던 것
			# Removed: pkg_heads[cat].visible = false
	# Removed: dshop_lbl.visible = shop_tab == "" or shop_tab == "일일"
		var secs: Array = SHOP_TABS[shop_tab]   # Modified: C-156 — 두 분류가 한 탭에 있을 때만 제목
		# Removed: pkg_heads[cat].visible = has and cat in secs and secs.size() > 1
		var buy: bool = cat in ["일일", "추천"] or Packages.ids(cat).any(func(id): return Packages.can_buy(gm, id))   # Added: C-513 — 추천 탭에서 다 산 시즌이 제목과 입고일만 남던 것
		pkg_heads[cat].visible = has and buy and cat in secs and secs.size() > 1 and shop_tab == "추천"   # Modified: C-300 — 탭 이름과 겹치는 소제목을 빼 한 화면에
		for b in shop_tab_btns:
			if cat == SHOP_TABS[b.get_meta("k")][-1]:
				b.visible = has or cat == "한정" or SHOP_TABS[b.get_meta("k")].size() > 1 or shop_tab == b.get_meta("k")   # Modified: BM — 한정 메뉴는 늘 보임
				if not has and cat != "한정" and SHOP_TABS[shop_tab] == [cat]:   # Modified: BM /   # Added: C-176 — 마지막 상품을 사면 빈 탭에 남던 것
					_shop_go.call_deferred("추천")
	dshop_lbl.visible = shop_tab == "추천"
	(dshop_lbl.get_parent() as Control).visible = dshop_lbl.visible   # Added: C-387
	# Removed: _dot_on(shop_tab_btns[0], Badges.shop_ready(gm))   # Added: C-322 — 하단 상점의 점이 어느 탭 때문인지
	_dot_on(shop_tab_btns[0], not Daily.shop_bought(gm, 0) or Packages.is_new(gm, "추천"))   # Modified: C-421 — 본 상품은 뺌
	# Removed: _dot_on(shop_tab_btns[0], not Daily.shop_bought(gm, 0) or Packages.ids("추천").any(func(id): return Packages.can_buy(gm, id)))   # Modified: BM — 한정은 한정 탭에
	# Removed: dshop_btns[0].get_parent().visible = dshop_lbl.visible
	dshop_box.visible = dshop_lbl.visible   # Modified: C-97
	shop_ban.queue_redraw()   # Added: C-143
	shop_tab_btns[0].get_parent().visible = page_title.text == "상점"   # Added: C-236
	# Removed: pkg_head_btn.text = "VIP %d" % gm.vip_level() if page_title.text == "상점" else "패키지"   # Added: C-189
	pkg_head_btn.text = "패키지" if page_title.text != "상점" else "VIP %d" % gm.vip_level() if gm.vip_level() > 0 else "VIP"   # Modified: C-205 / C-189
	# Removed: _dot_on(pkg_head_btn, page_title.text == "상점" and gm.vip_level() > gm.vip_gift)
	var vg: bool = page_title.text == "상점" and gm.vip_level() > gm.vip_gift
	_dot_on(pkg_head_btn, vg)
	_hl(pkg_head_btn, vg)   # Modified: C-204 — 어느 메뉴에서나 금색이라 눌러야 할 단추와 헷갈리던 것
	var feat := Packages.featured(gm) + str([gm.limits.get("lim_hero", []), gm.limits.get("lim_gear", []), _cos_id(), gm.pool_top()])   # Modified: C-576 — 확정권 등급 / Added: BM — 월드가 열려 신규 동료가 바뀌면 그림도
	if feat != _feat:
		_feat = feat
		for pk in get_tree().get_nodes_in_group("pkg_pick"):   # Added: C-576
			_rar_mark(pk, Codex.rarity_of_grade(maxi(gm.pool_top() - 1, 0)))
			(pk.get_theme_stylebox("panel") as StyleBoxFlat).set_content_margin_all(5)
		for id in pkg_rows:
			if id.begins_with("comp_new_") or id in ["comp_star", "lim_hero", "lim_gear", "cos_week"]:
				var fp: Control = pkg_rows[id][0].get_meta("pics")
				for ch in fp.get_children():
					fp.remove_child(ch)
					ch.queue_free()
				_pkg_slots(fp, id)
	# Removed: if not _ticking or shop_tab_btns[0].is_visible_in_tree():   # Added: C-447 — 상점을 보고 있지 않을 때도 상품 줄을 모두 다시 쓰던 것 (열 때는 전부 갱신)
	_refresh_pay(gm)   # Added: C-529
	if shop_tab_btns[0].is_visible_in_tree() or not shop_tab_btns[0].has_meta("drawn"):   # Modified: C-528 — 다른 화면에서 단추를 누를 때마다 안 보이는 상품 줄을 모두 다시 써 9~20ms 멈추던 것 (처음 한 번은 채워 둠)
		shop_tab_btns[0].set_meta("drawn", true)
		_refresh_pkgs(gm)
	_refresh_shop_side(gm)


func _refresh_pkgs(gm: PlayerGame) -> void:   # Added: C-447 — _refresh_shop 의 상품 줄
	var bare: bool = shop_tab != "추천" and not pkg_rows.keys().any(func(id): return pkg_cat[id] in SHOP_TABS[shop_tab] and Packages.can_buy(gm, id))   # Added: C-477 — 다 산 탭이 글 한 줄뿐이던 것 → 품절 상품을 어둡게
	for id in pkg_rows:   # Added: 패키지 줄 — 이름·구성·남은 횟수, 조건 안 맞으면 숨김
		var cat: Array = Packages.CATALOG[id]
		var row: Array = pkg_rows[id]
		# row[0].visible = Packages.shown(gm, id)   # Removed: G-18
		# Removed: row[0].visible = Packages.shown(gm, id) and (shop_tab == "" or shop_tab == pkg_cat[id])   # Modified: G-18 — 분류 탭
		# Removed: row[0].visible = Packages.shown(gm, id) and not _pkg_owned(gm, id) and (shop_tab == "" or shop_tab == pkg_cat[id])   # Modified: C-46 — 이미 가진 영구 상품은 숨김
		row[0].visible = Packages.shown(gm, id) and not _pkg_owned(gm, id) and pkg_cat[id] in SHOP_TABS[shop_tab]   # Modified: C-156
		# Removed: 한 줄 표시 (세로 화면에서 "선택권 1 / 장" 처럼 아무 데서나 끊김)
		# Removed: row[1].text = "%s   ·   %s 한도 %d/%d\n%s" % [gm.products[id]["name"], Packages.PERIOD_NAME[cat[2]], Packages.left(gm, id), cat[1], Packages.contents(gm, id)]   # Modified: 1줄 이름·한도, 2줄 구성
		row[1].text = _pkg_text(id).replace("\n", "   ") if pkg_cat[id] == "월드" or id == "cos_week" else _pkg_text(id)   # Modified: C-483 — 셋째 상품의 단추가 잘리던 것 → 이름과 한도를 한 줄로 / C-22 — 구성은 그림 칸이 보여 줌
		if pkg_cat[id] == "다이아":   # Added: C-80
			row[1].text = "첫 구매 2배" if not gm.pkg_buys.has(id) else ""
		row[2].disabled = not Packages.can_buy(gm, id)
		# Removed: if shop_tab == "" and row[2].disabled:   # Added: C-59 — [전체]에는 살 수 있는 것만 (다 산 줄이 절반이던 것)
			# Removed: row[0].visible = false
		row[0].modulate = Color(0.75, 0.75, 0.82) if row[2].disabled and Packages.left(gm, id) <= 0 else Color.WHITE   # Added: C-156 — 다 산 상품은 어둡게
		if pkg_cat[id] != "추천":
			row[0].get_parent().visible = pkg_cat[id] in SHOP_TABS[shop_tab]   # Added: C-156 — 빈 상자가 벌려 놓던 틈
		if pkg_cat[id] == "추천" or Packages.next(id) != "" or Packages.prev(id) != "":   # Modified: BM — 단계 상품도 금색 단추
			_hl(row[2], not row[2].disabled)
			# Removed: row[0].custom_minimum_size.y = 170 if page_big and shop_tab == "추천" else 0   # Added: C-131 — 세 줄뿐이라 크게 볼 때 아래가 비던 것
		if row[2].has_meta("badge") and row[2].get_meta("badge") != null:   # Added: C-131 — 다 산 상품은 할인표를 뺌
			row[2].get_meta("badge").visible = not row[2].disabled
		# Removed: row[2].text = "구매 완료" if row[2].disabled and Packages.left(gm, id) <= 0 else "₩" + _won(Packages.price(gm, id))
		var sold: bool = row[2].disabled and Packages.left(gm, id) <= 0
		# Removed: row[2].text = Packages.again(gm, id) if sold else "₩" + _won(Packages.price(gm, id))   # Modified: C-183 — "구매 완료" → 다시 살 수 있는 날
		row[2].text = Packages.again(gm, id).replace("내일", "내일 다시") if sold else "₩" + _won(Packages.price(gm, id))   # Modified: C-322 — 다른 화면의 다 쓴 단추와 같은 말
		# Removed: if row[0].has_meta("pics"):   # Added: C-183 — 다 산 칸은 이름과 날짜만 작게
		# Removed: 	var mates := Packages.ids(pkg_cat[id]).filter(func(x): return Packages.shown(gm, x) and not _pkg_owned(gm, x))
		# Removed: 	var open_n: int = mates.filter(func(x): return Packages.can_buy(gm, x)).size()
		# Removed: 	var pair: bool = open_n % 2 == 1 and mates.filter(func(x): return not Packages.can_buy(gm, x)).find(id) == 0   # 살 수 있는 칸 옆자리는 높이가 같으니 그림을 남김
		# Removed: 	(row[0].get_meta("pics") as Control).visible = not sold or pair
		# Removed: 	if sold:
		# Removed: 		row[1].text = str(gm.products[id]["name"])
		if sold and pkg_soon.has(pkg_cat[id]):   # Modified: C-205 — 다 산 칸이 화면 절반을 차지하던 것 → 숨기고 날짜만 한 줄 (pkg_soon)
			row[0].visible = row[0].visible and bare   # Modified: C-477 (false)
		if LIM_WHEN.has(id) and Packages.secs(gm, id) <= 0:   # Added: C-414 — 한정 탭이 글 한 줄뿐이던 것 → 아직 닫힌 패키지를 어둡게
			row[0].visible = shop_tab == "한정"
			row[0].modulate = Color(0.75, 0.75, 0.82)
			row[1].text = _pkg_name(id)
			row[2].text = LIM_WHEN[id]
		if id in PlayerGame.ONE_TIME and gm.owned[id]:   # Added: C-22 — 이미 가진 영구 상품에 가격이 보이던 것
			row[2].text = "보유 중"
	for cat in pkg_heads:   # Added: C-38 — 다 산 상품은 분류 맨 아래로 (살 수 있는 것이 사이에 묻히던 것)
		# Removed: var pks := Packages.ids(cat)
		var pstep := func(id: String) -> bool: return Packages.next(id) != "" or Packages.prev(id) != ""   # Added: BM — 단계 상품을 맨 앞에
		var pks: Array = Packages.ids(cat).filter(pstep) + Packages.ids(cat).filter(func(id): return not pstep.call(id))
		# Removed: if not pks.is_empty():
		pks = pks.filter(func(id): return id != "cos_week")   # Added: C-489 — 격자 밖 맨 위 칸이라 순서를 안 옮김
		if not pks.is_empty() and cat != "다이아":   # Modified: C-156 — 다이아는 늘 양 순서
			_pack((pks.filter(func(id): return not pkg_rows[id][2].disabled) + pks.filter(func(id): return pkg_rows[id][2].disabled)).map(func(id): return pkg_rows[id][0]))
	for cat in pkg_soon:   # Added: C-205
		var ids := Packages.ids(cat).filter(func(id): return Packages.shown(gm, id) and not _pkg_owned(gm, id))
		var open_ids := ids.filter(func(id): return Packages.can_buy(gm, id) and id != "cos_week")   # Modified: C-489 — 격자에 놓인 것만 셈
		var when := {}
		for id in ids:
			if not id in open_ids and id != "cos_week":   # Modified: C-489
				when[Packages.again(gm, id)] = int(when.get(Packages.again(gm, id), 0)) + 1
		# Removed: pkg_soon[cat].text = "다음 입고   " + " · ".join(when.keys().map(func(k): return "%s %d개" % [k, when[k]]))
		var wk := when.keys()   # Modified: C-259 — 날짜마다 몇 개인지까지 적던 것 → 가장 빠른 때 하나
		wk.sort_custom(func(x, y): return _soon_day(x) < _soon_day(y))
		pkg_soon[cat].text = "다음 입고   " + ("" if wk.is_empty() else str(wk[0]))
		# Removed: pkg_soon[cat].visible = cat in SHOP_TABS[shop_tab] and not when.is_empty()
		var odd: bool = open_ids.size() > 1 and open_ids.size() % 2 == 1   # Added: C-226
		var cell: Label = pkg_soon[cat].get_meta("cell")
		# Removed: cell.text = pkg_soon[cat].text.replace("다음 입고   ", "다음 입고\n\n").replace(" · ", "\n")
		cell.text = pkg_soon[cat].text.replace("다음 입고   ", "다음 입고\n")   # Modified: C-259
		cell.get_parent().get_parent().visible = odd and cat in SHOP_TABS[shop_tab] and not when.is_empty()
		cell.get_parent().get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pkg_soon[cat].visible = cat in SHOP_TABS[shop_tab] and not when.is_empty() and not odd and not bare and (shop_tab != "추천" or not open_ids.is_empty())   # Modified: C-226
		# Removed: (pkg_rows[Packages.ids(cat)[0]][0].get_parent() as GridContainer).columns = 1 if open_ids.size() == 1 else 2
		var sgp := pkg_rows[Packages.ids(cat)[0]][0].get_parent() as GridContainer   # Modified: C-278 — 영구 상품은 격자가 아님
		if sgp != null:
			sgp.columns = 1 if open_ids.size() == 1 else 2
	var said := []   # Added: C-289 — 한 탭에 같은 입고 날짜가 두 번 적히던 것 → 칸이 있으면 줄은 숨김
	for cat in pkg_soon:
		if pkg_soon[cat].get_meta("cell").get_parent().get_parent().visible:
			said.append(pkg_soon[cat].text)
	var soon_l: Label = null   # Added: C-379 — 상품 사이마다 "다음 입고"가 끼던 것 → 가장 빠른 날 하나만 맨 아래에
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
	# Removed: if shop_tab == "한정" and page_title.text == "상점":   # Added: BM — 열린 것이 없을 때
		# Removed: pkg_soon["한정"].visible = Packages.lim_open(gm).is_empty()
		# Removed: pkg_soon["한정"].text = "\n\n월드 개방, 새 동료 영입, 승급 때 열립니다"
		# Removed: pkg_soon["한정"].get_meta("cell").get_parent().get_parent().visible = false
	for cat in ["한정", "시즌"]:   # Added: C-414
		if cat == "한정" or shop_tab == "추천":
			pkg_soon[cat].visible = false
			pkg_soon[cat].get_meta("cell").get_parent().get_parent().visible = false
	(pkg_rows["lim_hero"][0].get_parent() as GridContainer).columns = 2
	if shop_tab == "추천":   # 시즌은 앞의 둘만
		var sn := 0
		for ch in pkg_rows["season_step_1"][0].get_parent().get_children():
			sn += int(ch.visible)
			ch.visible = ch.visible and sn <= 2
	# Removed: _dot_on(shop_tab_btns[1], not Packages.lim_open(gm).is_empty())
	if shop_tab in ["추천", "한정"] and shop_tab_btns[0].is_visible_in_tree():   # Added: C-421 — 열어 본 탭의 상품은 본 것으로
		gm.shop_seen[shop_tab] = Packages.offers(gm, shop_tab)


func _refresh_pay(gm: PlayerGame) -> void:   # Added: C-529
	var won := Packages.paid_month(gm)
	for b in shop_tab_btns:
		if b.get_meta("k") == "월간":
			_dot_on(b, Packages.pay_ready(gm))
	pay_card.visible = shop_tab == "월간" or shop_tab == "추천" and gm.spent_total <= 0.0   # 아직 아무것도 안 샀으면 첫 화면에서 첫 결제 보상을 보임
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
			if hid != "" and pay_btns[i].get_meta("hero", "") != hid:   # 월드가 열려 신규 동료가 바뀌면 얼굴도
				pay_btns[i].set_meta("hero", hid)
				pay_btns[i].icon = UiTheme.icon(Companions.face(gm, hid), 50)
				_rar_mark(pay_btns[i], int(Companions.info(hid)["rarity"]))   # Added: C-576


func _refresh_shop_side(gm: PlayerGame) -> void:   # Added: C-447 — _refresh_shop 의 나머지
	_dot_on(shop_tab_btns[1], Packages.is_new(gm, "한정"))   # Modified: C-421
	var lo := Packages.lim_open(gm)
	lim_btn.visible = not lo.is_empty()
	if not lo.is_empty():
		lim_btn.text = _hms(Packages.secs(gm, lo[0]))
	for pl in get_tree().get_nodes_in_group("pity"):   # Added: BM
		pl.text = _pity_text(pl.get_meta("s"), "\n")
	for gl in get_tree().get_nodes_in_group("pkg_pig"):   # Added: C-634
		gl.text = NumFmt.korean(floorf(gm.pig))
	for sl in get_tree().get_nodes_in_group("pkg_stone"):   # Added: C-379
		sl.text = str(CheatModel.stone_per_day(gm.tier) * int(Packages.EXTRA[sl.get_meta("pkg")]["stone_days"]))
	var perm := PlayerGame.ONE_TIME.filter(func(q): return pkg_rows.has(q) and not _pkg_owned(gm, q))   # Added: C-190 — 영구 상품이 홀수면 세 칸씩 (하나만 남아 화면 밖으로 잘리던 것)
	# Removed: if not perm.is_empty():
		# Removed: (pkg_rows[perm[0]][0].get_parent() as GridContainer).columns = 3 if perm.size() in [3, 5] else 2
	for q in perm:   # Modified: C-278 — 다섯이면 셋 + 넓은 둘, 셋이면 셋, 나머지는 둘씩
		# Removed: pkg_rows[q][0].custom_minimum_size.x = 205.0 if perm.size() in [3, 5] else 300.0
		pkg_rows[q][0].custom_minimum_size.x = 600.0 if page_big else 300.0   # Modified: C-346 — 둘만 남아, 크게 볼 때는 한 줄에 하나씩


func _refresh_rest(gm: PlayerGame) -> void:   # Added: C-426 — _refresh 의 나머지
	for id in shop_buttons:
		shop_buttons[id].disabled = gm.owned[id]
	# Removed: shop_info.text = "골드 상자 재고 %d   구매한 패키지 정가 합계 ₩%s (실제 결제 0원)" % [gm.gold_box_stock, NumFmt.korean(gm.spent_total)]   # Modified: V₩ 표기 삭제
	# Removed: shop_info.text = "골드 상자 %d개" % gm.gold_box_stock   # Modified: V₩ 표기 삭제   # Modified: C-24 — 글 줄임
	# Removed: gold_box_btn.text = "골드 상자  ₩1,100   재고 %d" % gm.gold_box_stock   # Modified: C-46
	# Removed: (gold_box_btn.get_meta("l") as Label).text = "골드 상자\n능력치 레벨 충전  %d개" % gm.gold_box_stock   # Modified: C-70
	var gbg: int = gm.gold_box_gain().reduce(func(a, b): return a + b, 0)   # Added: C-268 — "능력치 레벨 충전 1개" → 실제로 오르는 만큼
	(gold_box_btn.get_meta("l") as Label).text = "골드 상자\n능력치 레벨 +%s" % NumFmt.korean(gbg)
	# Removed: gold_box_btn.disabled = gm.gold_box_stock <= 0
	gold_box_btn.disabled = gm.gold_box_stock <= 0 or gm.gold_box_gain().max() <= 0   # Modified: C-192 — 오를 것이 없는데 팔던 것
	# Removed: gold_box_btn.visible = shop_tab == "" or shop_tab == "성장"
	# Removed: gold_box_btn.get_parent().get_parent().get_parent().visible = shop_tab == "성장" or (shop_tab == "" and not gold_box_btn.disabled)   # Modified: C-70 — 카드째
	# Removed: gold_box_btn.get_parent().get_parent().get_parent().visible = shop_tab == "성장"   # Modified: C-156
	gold_box_btn.get_parent().get_parent().get_parent().visible = shop_tab == "일간" and gm.gold_box_stock > 0 and gbg > 0   # Modified: C-268 — 살 수 없으면 숨김 / C-156
	cheat_info.text = "충전 합계 V₩ %s   흘려보낸 날 %d일   (V₩는 가상 화폐입니다)" % [NumFmt.korean(gm.charged_total), gm.days_skipped]
	# Removed: trait_info.text = "특성 포인트 %d (환생 %d회 중 %d점 사용)   반복 노드 %d/%d" % [gm.trait_points(), gm.trait_points_earned, gm.trait_points_earned - gm.trait_points(), gm.repeat_count, PlayerGame.REPEAT_MAX]
	# Removed: trait_info.text = "특성 포인트 %d" % gm.trait_points()   # Modified: C-24 — 글 줄임
	# Removed: trait_info.text = "특성 포인트 %d" % gm.trait_points()   # Modified: C-24 — 글 줄임
	# Removed: trait_info.text = "환생 증표" if gm.repeat_count >= PlayerGame.REPEAT_MAX else "특성 포인트 %d" % gm.trait_points()   # Modified: C-194 — 쓸 곳이 없으면 숫자를 뺌
	trait_info.text = "특성 포인트 %d" % gm.trait_points()   # Modified: C-215 — 이름은 막대에 있음
	var tall: bool = PlayerGame.TRAIT_ORDER.all(func(t): return gm.traits.has(t))   # Added: C-58 — 다 배운 뒤엔 길·시련·자동 환생을 위로
	# Removed: var tgr: GridContainer = trait_buttons[PlayerGame.TRAIT_ORDER[0]].get_meta("grid")   # Added: C-145 — 다 배운 나무는 세 칸으로 접음
	var tgr: GridContainer = trait_buttons[PlayerGame.TRAIT_ORDER[0]].get_meta("grid")   # Added: C-145
	var fold := tall and not page_big   # Added: C-211 — 다 배웠고 반쪽 화면이면 나무를 접음
	# C-211 — 길·시련 없앰
	# Removed: tgr.columns = 3 if tall else 2
	# Removed: tgr.visible = not tall   # Added: C-210 — 다 배운 뒤엔 누를 수 없는 이름표 여섯 칸뿐이라 뺌
	# Removed: tgr.add_theme_constant_override("v_separation", 8 if tall else 30)
	tgr.visible = not fold   # Modified: C-211
	# Removed: trait_ban.visible = not tall and page_big
	# Removed: trait_ban.visible = page_big   # Modified: C-211
	# Removed: trait_ban.visible = page_big or gm.traits.is_empty()   # Modified: C-220 — 첫 특성을 배우기 전에는 반쪽 화면에도
	trait_ban.visible = page_big or gm.traits.is_empty() or PlayerGame.TRAIT_ORDER.all(func(t): return gm.traits.has(t))   # Modified: C-275 — 다 배우면 반쪽 화면 아래가 비던 것 / C-220 — 첫 특성을 배우기 전에는 반쪽 화면에도
	if not page_big:   # Added: C-319 — 다 배운 뒤 반쪽 화면 아래가 비던 것
		trait_ban.custom_minimum_size.y = 150.0   # Modified: C-459 — 320 (다 배웠을 때) → 단계 보상 자리
	trait_ban.queue_redraw()
	trait_go.visible = not tall and gm.can_prestige() and not PlayerGame.TRAIT_ORDER.any(func(t): return gm.can_buy_trait(t))   # Added: C-162
	_hl(trait_go, gm.marks_preview() > 0 and _at_wall())   # Added: C-239 — 성장 화면의 [환생]과 같은 기준 (첫날부터 금색이던 것)
	if page_big:   # Added: C-402 — 자동 줄 두 개와 [환생]이 함께 나올 때만 그림을 줄여 한 화면에
		trait_ban.custom_minimum_size.y = (190.0 if tall or (trait_go.visible and gm.traits.has("auto")) else 250.0) + _spare_h() * 0.4   # Modified: C-499   # Modified: C-459
	# Removed: trait_info.visible = not trait_ban.visible
	trait_info.visible = not trait_ban.visible   # Modified: P-8   # Modified: C-215
	# C-211 — 길·시련 없앰
	# Removed: var tbox: Array = [trait_ban, trait_info, trait_buttons[PlayerGame.TRAIT_ORDER[0]].get_meta("grid"), btn_repeat.get_parent()]
	# Removed: if tall != (trait_info.get_index() > 1):   # Modified: C-145
	# Removed: for ti in range(4):
	# Removed: trait_info.get_parent().move_child(tbox[ti], -1 if tall else ti)
	# Removed: var ord := 0   # Modified: C-171 — 포인트가 남으면 쓰는 단추를 맨 위로 (작은 화면에서 아래로 숨던 것). 연타 중 자리가 바뀌지 않게 닫을 때까지 그대로
	# Removed: if tall:
	# Removed: 	ord = 2 if gm.repeat_available() or trait_ban.get_meta("ord") == 2 else 1
	# Removed: if ord != trait_ban.get_meta("ord"):
	# Removed: 	trait_ban.set_meta("ord", ord)
	# Removed: 	for ti in range(4):
	# Removed: 		trait_info.get_parent().move_child(tbox[ti], -1 if tall else ti)
	# Removed: 	if ord == 2:
	# Removed: 		trait_info.get_parent().move_child(trait_info, 0)
	# Removed: 		trait_info.get_parent().move_child(tbox[3], 1)
	# Removed: trait_th.text = "시련" if gm.can_start_trial() or gm.trial != "" else "시련   환생한 직후 시작"   # Added: C-58 — 왜 못 누르는지
	# Removed: trait_th.text = "시련   특성 포인트 +1"   # Modified: C-186
	# C-211 — 길·시련 없앰
	# Removed: trait_th.text = "시련   다이아 +%s" % NumFmt.korean(PlayerGame.TRIAL_GEMS) if gm.traits_capped() else "시련   특성 포인트 +1"   # Modified: C-194
	for id in (PlayerGame.TRAIT_ORDER if _due(4) else []):   # Modified: C-426
		var tb: Button = trait_buttons[id]
		# Removed: tb.text = "%s (%d점)%s" % [PlayerGame.TRAITS[id]["name"], PlayerGame.TRAITS[id]["cost"], "  ✔" if gm.traits.has(id) else ""]
		# Removed: tb.text = "✔" if gm.traits.has(id) else "%d점" % PlayerGame.TRAITS[id]["cost"]   # Modified: C-29
		tb.text = "✔" if gm.traits.has(id) else "배우기\n%d점" % PlayerGame.TRAITS[id]["cost"]   # Modified: C-297 — 값만 적혀 무엇을 하는 단추인지 모르던 것
		_hl(tb, gm.can_buy_trait(id))
		for w in trait_rows.get(id, []):
			w.visible = gm.traits.has(id)
		tb.disabled = not gm.can_buy_trait(id)
		var tcd: Control = tb.get_meta("card")   # Added: C-116 — 다 배우기 전에는 크게, 앞 특성을 안 배운 칸은 흐리게
		# Removed: tcd.custom_minimum_size.y = 0.0 if tall else 112.0
		# Removed: tcd.custom_minimum_size.y = 104.0 if not tall else 92.0 if page_big else 0.0   # Modified: C-136
		# Removed: tcd.custom_minimum_size.y = 0.0 if tall else 132.0 if page_big else 104.0   # Modified: C-145
		# Removed: tcd.custom_minimum_size.y = 0.0 if tall else 168.0 if page_big else 104.0   # Modified: C-145, C-162 — 132
		# Removed: tcd.custom_minimum_size.y = 104.0 if not page_big else 168.0 if tall else 230.0   # Modified: C-145, C-162, C-211
		# Removed: tcd.custom_minimum_size.y = 104.0 if not page_big else 200.0 if tall else 290.0   # Modified: C-260 — 아래가 비던 것
		# Removed: tcd.custom_minimum_size.y = 104.0 if not page_big else 230.0 if tall or gm.traits.has("auto") else 290.0   # Modified: C-297 — 제목 두 줄이 빠진 자리, 자동 환생만 배웠을 때 설정이 화면 밖으로 밀리던 것
		# Removed: tcd.custom_minimum_size.y = (104.0 if trait_ban.visible or tall or gm.traits.has("auto") else 140.0) if not page_big else 254.0 if tall or gm.traits.has("auto") else 290.0   # Modified: C-319 — 자동 환생이 한 줄로 줄어든 자리 / C-297   # Modified: C-376 — 몇 개만 배운 반쪽 화면 아래가 비던 것
		tcd.custom_minimum_size.y = (104.0 if trait_ban.visible or tall or gm.traits.has("auto") else 140.0) if not page_big else 186.0 if tall else 254.0 if gm.traits.has("auto") or (trait_go.visible and not gm.traits.is_empty()) else 290.0   # Modified: C-319 — 자동 환생이 한 줄로 줄어든 자리 / C-297   # Modified: C-376 — 몇 개만 배운 반쪽 화면 아래가 비던 것 / C-402 — [환생]이 나오면 맨 아래 줄이 잘리던 것
		if page_big:   # Added: C-499 — 긴 휴대폰에서 아래가 비던 것
			tcd.custom_minimum_size.y += _spare_h() * 0.25
		# Removed: (tcd.get_meta("ic") as Control).custom_minimum_size = Vector2(104, 104) if page_big else Vector2(64, 64)
		# Removed: var tics := 104.0 if gm.traits.has(id) else 84.0
		var tics := 92.0 if tall else 140.0 if gm.traits.has(id) else 120.0   # Modified: C-459 — 단계 보상이 들어갈 자리 /  # Modified: C-342 — 세로 카드라 더 크게
		(tcd.get_meta("row") as BoxContainer).vertical = page_big   # Added: C-342 — 넓은 칸 왼쪽에 작은 그림과 글만 몰려 있던 것
		for tk in ["nm", "ds"]:
			var tkl := tcd.get_meta(tk) as Label
			tkl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if page_big else HORIZONTAL_ALIGNMENT_LEFT
			tkl.add_theme_font_size_override("font_size", (26 if tk == "nm" else 19) if page_big else (21 if tk == "nm" else 16))
		tb.custom_minimum_size.x = 170.0 if page_big else 84.0
		tb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tb.text = tb.text.replace("\n", "  ") if page_big else tb.text
		# C-275 — 단추가 있는 칸은 설명이 한 줄에 들어가게 그림을 조금 작게
		(tcd.get_meta("ic") as Control).custom_minimum_size = Vector2(tics, tics) if page_big else Vector2(64, 64)   # Modified: C-275
		# Removed: (tcd.get_meta("ds") as Label).visible = not tall
		(tcd.get_meta("ds") as Label).visible = true   # Modified: C-211
		var learned: bool = gm.traits.has(id)   # Added: C-136 — 배운 특성은 금색 테두리와 이름, 단추 없음
		tb.visible = not learned
		var dst: String = PlayerGame.TRAITS[id]["desc"]   # Added: C-260 — 큰 그림과 단추 사이에서 낱말 가운데가 끊기지 않게
		# Removed: (tcd.get_meta("ds") as Label).text = dst if learned or not page_big else dst.substr(0, dst.rfind(" ")) + "\n" + dst.substr(dst.rfind(" ") + 1)
		(tcd.get_meta("ds") as Label).text = dst   # Modified: C-275 — 글을 줄여 나눌 필요가 없음
		if tcd.get_meta("on", false) != learned:
			tcd.set_meta("on", learned)
			(tcd.get_meta("nm") as Label).add_theme_color_override("font_color", UiTheme.GOLD if learned else UiTheme.TEXT)
			tcd.remove_theme_stylebox_override("panel")
			if learned:
				# Removed: var lsb := UiTheme.box(Color("4a3f1c"), UiTheme.GOLD, 10, 2)
				var lsb := UiTheme.box(Color("34407e"), UiTheme.GOLD, 10, 2)   # Modified: C-154 — 올리브색 바탕 → 화면과 같은 남색
				lsb.set_content_margin_all(8)
				tcd.add_theme_stylebox_override("panel", lsb)
			(tb.get_meta("grid") as Control).queue_redraw()
		tcd.modulate.a = 1.0 if gm.traits.has(id) or PlayerGame.TRAITS[id]["req"].all(func(q): return gm.traits.has(q)) else 0.55
	# Removed: btn_repeat.text = "반복 노드: 증표 +1%% (1점, 현재 +%d%%)" % gm.repeat_count
	# Removed: btn_repeat.text = "증표 +1%% (1점)   현재 +%d%%" % gm.repeat_count   # Modified: C-24 — 글 줄임
	# Removed: btn_repeat.text = "환생 증표 +1%%   %d / %d" % [gm.repeat_count, PlayerGame.REPEAT_MAX]   # Modified: C-71 — 어디까지 올릴 수 있는지
	# Removed: btn_repeat.text = "환생 증표 +%d%% / %d%%" % [gm.repeat_count, PlayerGame.REPEAT_MAX]   # Modified: C-194 — 지금 얼마인지
	# Removed: repeat_bar[0].value = 1.0
	var stp := int(gm.repeat_count) / PlayerGame.REPEAT_STEP   # Added: C-459 — 막대는 다음 단계까지
	repeat_bar[0].value = float(int(gm.repeat_count) % PlayerGame.REPEAT_STEP) / PlayerGame.REPEAT_STEP
	repeat_bar[2].text = "강화 Lv %d" % gm.repeat_count
	(step_cards[0][0].get_parent() as Control).visible = tall
	for si in range(3):
		var snx := (stp + 1 + posmod(si - stp, 3)) * PlayerGame.REPEAT_STEP
		step_cards[si][2].text = "+%d%%" % roundi(gm.step_bonus(si) * 100.0)
		step_cards[si][3].text = "Lv %d  +%d%%" % [snx, roundi(PlayerGame.STEP_PCT[si] * 100.0)]
		step_cards[si][3].add_theme_color_override("font_color", UiTheme.GOLD if stp % 3 == si else UiTheme.TEXT_DIM)
	# P-8 — 끝이 없음   # Modified: C-215
	# Removed: repeat_bar[1].text = "+%d%% / %d%%" % [gm.repeat_count, PlayerGame.REPEAT_MAX]   # P-8 — 반복 특성은 끝없이
	var rmx := pow(PlayerGame.REPEAT_MULT, gm.repeat_count)   # Added: P-8
	repeat_bar[1].text = "x%.2f" % rmx if rmx < 100.0 else "x" + NumFmt.korean(rmx)
	repeat_bar[0].visible = tall
	repeat_bar[2].visible = tall
	_hl(btn_repeat, gm.repeat_available())   # Added: C-71 — 남은 포인트를 쓸 곳
	btn_repeat.disabled = not gm.repeat_available()
	# Removed: btn_repeat.text = "%d점" % maxi(mini(gm.trait_points(), PlayerGame.REPEAT_MAX - gm.repeat_count), 1)   # Added: C-260
	btn_repeat.text = "강화  %d점" % maxi(gm.trait_points(), 1)   # Modified: C-286 — 값만 적혀 무엇을 하는 단추인지 모르던 것 / C-260
	# Removed: btn_repeat.visible = tall   # Added: C-116 — 다 배운 뒤에만 쓰는 버튼
	btn_repeat.visible = tall   # Modified: P-8 /   # Modified: C-215 — 다 올리면 단추 없음
	# Removed: btn_respec.disabled = not gm.respec_free
	# Removed: btn_respec.visible = gm.respec_free and not gm.traits.is_empty()   # Modified: C-29 — 할 수 있을 때만. C-136 — 배운 것이 없으면 무료 기회만 쓰이던 것
	btn_respec.visible = gm.respec_free and not gm.traits.is_empty() and gm.trait_points_earned < PlayerGame.trait_total()   # Modified: C-194 — 다 배울 수 있으면 되돌릴 까닭이 없음
	# C-211 — 길·시련 없앰
	# Removed: trait_rows["giveup"].visible = gm.trial != ""
	# Removed: path_pick.disabled = not gm.traits.has("path")
	# C-211 — 길·시련 없앰
	# Removed: path_lbl.text = "길   하나를 고르세요" if gm.path == "" else "길"   # Added: C-71
	# Removed: for pth in path_btns:   # Modified: C-47
	# Removed: 	path_btns[pth].set_pressed_no_signal(gm.path == pth)
	for rb in ratio_btns:
		ratio_btns[rb].set_pressed_no_signal(is_equal_approx(gm.auto_ratio, rb))
		ratio_btns[rb].disabled = not gm.auto_on   # Added: C-319 — 꺼져 있으면 흐리게
	chk_batch.set_pressed_no_signal(gm.batch_on)   # Added: C-192
	stat_auto_chk.set_pressed_no_signal(gm.stat_auto)   # Added: C-518
	chk_auto.set_pressed_no_signal(gm.auto_on)   # 불러온 값이 화면에 안 맞던 것
	# Removed: path_pick.select(["", "idle", "hand"].find(gm.path))
	pass
	var rates := tabs.get_node("소환/소환/rates") as Label
	var rt := Formulas.grade_rates(gm.pool_world())
	var ps: Array = []
	for k in range(rt.size()):
		# Removed: ps.append("%s%s %.4f%%" % ["🆕" if k == gm.pool_top() and gm.pool_world() >= 2 else "", PlayerGame.GRADE_NAMES[k], rt[k] * 100.0])   # Modified: 이번 월드에서 새로 열린 등급 표시
		ps.append("%s%s %.4f%%" % ["NEW " if k == gm.pool_top() and gm.pool_world() >= 2 else "", PlayerGame.GRADE_NAMES[k], rt[k] * 100.0])   # Modified: 이번 월드에서 새로 열린 등급 표시   # Modified: C-24 — 글 줄임
	rates.text = "확률 (월드 %d 풀): %s" % [gm.pool_world(), ", ".join(ps)]
	var rr := Info.rarity_rates(gm.pool_world())   # Modified: 루프 19회차 — N~EX 등급별로 묶어 표시 (위 15단계 목록 대체)
	ps = []
	for ri in range(rr.size()):   # (r 은 위에서 이미 쓰임)
		if rr[ri] > 0.0:
			ps.append("%s %.3f%%" % [Codex.rarities[ri]["name"], rr[ri] * 100.0])
	rates.text = "확률 (월드 %d): %s" % [gm.pool_world(), ", ".join(ps)]
	var nw := gm.pool_world() + 1   # Added: 다음 월드 예고
	if nw <= Formulas.WORLDS and Formulas.max_grade(nw) > gm.pool_top():
		# Removed: var nk := Formulas.max_grade(nw)
		# Removed: next_world_label.text = "🔒 다음 업데이트 — 월드 %d [%s] (%s 도달 시 개방 · 진행 %d%%)\n소환 최고 등급 → [%s] (장비·스킬·동료·펫·유물 모두)" % [nw, WorldData.world_name(nw), Formulas.label((nw - 1) * Formulas.STAGES + 1), clampi(int(100.0 * float(gm.max_g - (nw - 2) * Formulas.STAGES) / Formulas.STAGES), 0, 99), _gname(nk)]   # Modified: 루프 18회차 — 옛 15등급·옛 이름표(Roster) 대신 N~EX   # Modified: 다음 월드까지 진행률
		# Removed: next_world_label.text = "월드 %d  %s\n[%s] 등급 등장" % [nw, WorldData.world_name(nw), _gname(nk)]   # Modified: 루프 18회차 — 옛 15등급·옛 이름표(Roster) 대신 N~EX   # Modified: 다음 월드까지 진행률   # Modified: C-24 — 글 줄임
		var gww := nw   # Modified: C-221 — 이미 나오는 SSR 을 월드 3 의 새 등급이라 적던 것 → 다음 새 등급이 열리는 월드
		while gww <= Formulas.WORLDS and _gname(Formulas.max_grade(gww)) == _gname(gm.pool_top()):
			gww += 1
		next_world_label.text = "월드 %d  %s" % [nw, WorldData.world_name(nw)]
		if gww <= Formulas.WORLDS:
			# Removed: next_world_label.text += "\n[%s] 등급 등장" % _gname(Formulas.max_grade(gww)) if gww == nw else "\n월드 %d  [%s] 등급 등장" % [gww, _gname(Formulas.max_grade(gww))]
			next_world_label.text += "\n%s 등급 등장" % _gname(Formulas.max_grade(gww)) if gww == nw else "\n월드 %d  %s 등급 등장" % [gww, _gname(Formulas.max_grade(gww))]   # Modified: C-254 — 대괄호 뺌
		# Removed: next_world_label.text += "\n등장 몬스터: %s" % " · ".join(BattleView.world_mons(nw).map(func(m): return BattleView.MON_NAMES.get(m, m)))   # Added: 다음 월드에서 만날 몬스터 예고
		pass   # Added: 다음 월드에서 만날 몬스터 예고   # Modified: C-24 — 글 줄임
		if next_world_mons_w != nw:   # Added: 몬스터 그림 (월드가 바뀔 때만 다시 만듦)
			next_world_mons_w = nw
			for c in next_world_mons.get_children():
				c.queue_free()
			for mn in BattleView.world_mons(nw):
				var nmt := TextureRect.new()
				# Removed: nmt.texture = load("res://assets/pixel/mon_%s_%d.png" % [mn, nw]) / nmt.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				nmt.texture = UiTheme.sprite("mon_%s_%d" % [mn, nw])   # Modified: 그래픽 개편 — 매끈한 그림
				nmt.texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편
				nmt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				nmt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				nmt.flip_h = true
				nmt.custom_minimum_size = Vector2(36, 36)
				# Removed: nmt.tooltip_text = BattleView.MON_NAMES.get(mn, mn)
				nmt.tooltip_text = BattleView.mon_name(mn, nw)   # Modified: C-394
				next_world_mons.add_child(nmt)
		next_world_mons.visible = true   # Added
	else:
		# Removed: next_world_label.text = "모든 월드의 캐릭터가 열렸습니다."
		pass   # Modified: C-52 — 다 열리면 카드째 숨김
		next_world_mons.visible = false   # Added: 다 열리면 그림 줄 숨김
	next_world_label.get_parent().get_parent().get_parent().visible = next_world_mons.visible   # Added: C-52
