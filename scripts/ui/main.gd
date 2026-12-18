# Added: 관전용 임시 화면. 실제 게임 루프 위에서 치트 봇이 엔딩까지 플레이하는 모습을 배속으로 보여 준다.
#        플레이어 조작 UI(전투·소환·상점·치트 탭)는 수직 슬라이스 단계에서 이 자리를 대체한다.
extends Control

const SPEEDS := [1, 10, 100, 1000, 10000]
const STYLE_NAMES := {"idle": "방치", "casual": "보통", "event": "이벤트 모두 처리"}

var state: GameState
var speed := 100
var paused := false
var carry := 0.0
var info: Label
var style_pick: OptionButton


func _ready() -> void:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	add_child(box)
	var title := Label.new()
	title.text = "치트용사 키우기 (가제) — 치트 봇 관전 모드"
	title.add_theme_font_size_override("font_size", 28)
	box.add_child(title)
	info = Label.new()
	info.add_theme_font_size_override("font_size", 22)
	info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(info)
	var row := HBoxContainer.new()
	box.add_child(row)
	for sp in SPEEDS:
		var b := Button.new()
		b.text = "x%d" % sp
		b.pressed.connect(func(): speed = sp)
		row.add_child(b)
	var pause := Button.new()
	pause.text = "일시정지"
	pause.pressed.connect(func(): paused = not paused)
	row.add_child(pause)
	style_pick = OptionButton.new()
	for k in STYLE_NAMES:
		style_pick.add_item(STYLE_NAMES[k])
		style_pick.set_item_metadata(style_pick.item_count - 1, k)
	style_pick.select(1)
	style_pick.item_selected.connect(func(_i): _restart())
	row.add_child(style_pick)
	var restart := Button.new()
	restart.text = "처음부터"
	restart.pressed.connect(_restart)
	row.add_child(restart)
	# Added: 플레이어 화면으로 돌아가는 버튼
	var back := Button.new()
	back.text = "플레이 화면으로"
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/game.tscn"))
	row.add_child(back)
	_restart()


func _restart() -> void:
	state = GameState.new(style_pick.get_item_metadata(style_pick.selected))
	carry = 0.0


func _process(delta: float) -> void:
	if not paused and not state.ended:
		carry += delta * speed
		var n := mini(int(carry / GameLoop.DT_MAX), 4000)   # 한 프레임에 처리할 게임 프레임 상한
		carry -= n * GameLoop.DT_MAX
		for _i in range(n):
			CheatBot.tick(state)
			GameLoop.step(state, GameLoop.DT_MAX)
			if state.ended:
				break
	_refresh()


func _refresh() -> void:
	var s := state
	var m := int(s.t / 60.0)
	var status := "엔딩! 마왕 처치" if s.ended else ("연출·조작 중" if s.busy > 0.0 else ("보스에 막힘" if s.wall != "" else "진행 중"))
	info.text = "\n".join([
		"스테이지    %s   (최고 %s)" % [Formulas.label(s.g), Formulas.label(maxi(s.best_ever, 1))],
		"압도 비율   x%s   (전투력 %s / 권장 %s)" % [_fmt(s.ratio()), _fmt(s.ratio() * Formulas.req_cp(s.g)), _fmt(Formulas.req_cp(s.g))],
		"회차        %d   증표 %d   승급 %d단   뽑기 풀 %d월드" % [s.loops.size() + 1, s.marks, s.tier, s.world],
		"게임 일수   %.0f일   (승급석 하루 종료 반영)" % maxf(s.days, 7.0),
		"실제 시간   %d시간 %02d분" % [m / 60, m % 60],
		"상태        " + status,
		"속도        x%d%s" % [speed, "  (일시정지)" if paused else ""],
	])


# 큰 수 표기: 지수가 크면 과학 표기
func _fmt(v: float) -> String:
	if v < 1000.0:
		return "%.2f" % v
	var e := int(floor(log(v) / log(10.0)))   # Modified: GDScript 문자열 서식은 %e 를 지원하지 않아 직접 계산
	return "%.2fe%d" % [v / pow(10.0, e), e]
