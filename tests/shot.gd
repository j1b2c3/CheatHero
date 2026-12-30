# 화면 캡처 — 메뉴를 하나씩 열어 PNG 로 저장하고 끝냄. 창은 서브 모니터에 띄움 (저장과 설정은 game_ui 가 점검 스크립트 실행 때 거부함)
# 실행: godot --path . --script tests/shot.gd -- <저장할 폴더> [en] [메뉴 이름 ...]   (메뉴를 안 적으면 전투 화면과 메뉴 전부)
extends SceneTree

const SETTLE := 40   # 화면이 자리 잡을 때까지 기다릴 프레임

var _s: Node
var _dir := ""
var _want: Array = []
var _pages: Array = []
var _f := 0
var _i := -1
var _bad := 0


func _initialize() -> void:
	var args := Array(OS.get_cmdline_user_args()).filter(func(a): return a != "en")
	if args.is_empty() or DisplayServer.get_name() == "headless":
		print("shot: 저장할 폴더를 적고 --headless 없이 실행")
		quit(1)
		return
	_dir = args[0]
	_want = args.slice(1)
	DirAccess.make_dir_recursive_absolute(_dir)
	for i in range(DisplayServer.get_screen_count()):
		if i != DisplayServer.get_primary_screen():
			root.current_screen = i
			break
	var ur := DisplayServer.screen_get_usable_rect(root.current_screen)
	root.size = Vector2i(720, 1280) if ur.size.y >= 1280 else Vector2i(540, 960)
	root.position = ur.position
	_s = load("res://scenes/game.tscn").instantiate()
	root.add_child(_s)


func _process(_dt: float) -> bool:
	if _s == null:
		return false
	_f += 1
	_s._attend_wait = false   # 저절로 뜨는 출석 · 패키지 창이 끼어들지 않게
	_s._offer_ms = 1 << 40
	if _f % SETTLE != 0:
		return false
	if _i < 0:
		_pages = _want if not _want.is_empty() else ["전투"] + Array(_s.MENU_ORDER)
	else:
		var path := _dir.path_join("%02d_%s.png" % [_i, _pages[_i]])
		if root.get_texture().get_image().save_png(path) != OK:
			_bad += 1
			print("FAIL 저장 못 함 ", path)
	_i += 1
	if _i >= _pages.size():
		print("shot: %d장, %d fail → %s" % [_pages.size(), _bad, _dir])
		quit(1 if _bad > 0 else 0)
	elif _pages[_i] == "전투":
		_s._close_page()
	elif _s._find_page(_pages[_i]) != null:
		_s._open_page(_pages[_i])
	else:
		_bad += 1
		print("FAIL 없는 메뉴 ", _pages[_i])
	return false
