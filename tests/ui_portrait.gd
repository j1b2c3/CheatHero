# 세로 화면(720x1280) 메뉴 폭 검사 — 메뉴를 하나씩 실제로 열고, 보이는 칸 중 페이지 폭보다 넓은 것이 있으면 실패
# 실행: godot --headless --path . --script tests/ui_portrait.gd   (저장은 game_ui 가 점검 스크립트 실행 때 거부함)
extends SceneTree


class ErrLog extends Logger:
	var n := 0
	func _log_error(_fn: String, _file: String, _line: int, code: String, why: String, _ed: bool, type: int, _bt: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			n += 1
			if n <= 3:
				print("FAIL 엔진 오류: %s %s" % [code, why])


var _err := ErrLog.new()

var _s: Node
var _f := 0
var _pages: Array = []
var _i := -1
var _wait := 0
var fails := 0
var _wide_pops: Array = []   # 같은 팝업은 한 번만 보고


func _initialize() -> void:
	OS.add_logger(_err)
	_s = load("res://scenes/game.tscn").instantiate()
	root.add_child(_s)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP   # P185 expand 이후 헤드리스 창이 가로라 화면이 1280 폭으로 늘어남 — 검사는 720x1280 기준으로 고정
	root.size = Vector2i(720, 1280)


func _process(_dt: float) -> bool:
	_f += 1
	for w in root.find_children("*", "Window", true, false):   # 출석·오프라인 팝업은 이 검사와 무관
		if w.visible:
			if w.size.x > root.content_scale_size.x and not _wide_pops.has(w.title):   # 팝업 창도 화면 폭(720) 안이어야 함
				_wide_pops.append(w.title)
				fails += 1
				print("WIDE [팝업] %d > %d  %s" % [w.size.x, root.content_scale_size.x, w.title])
			w.hide()
	if _f < 30:
		_s._attend_wait = false   # 저절로 뜨는 출석 · 패키지 창이 검사 도중에 끼어들지 않게 (차례는 ui_popup 이 봄)
		_s._offer_ms = 1 << 40
		if _f == 10:
			_s._open_page("장비")
			_s.enh_titles[0].get_parent().get_child(0).pressed.emit()   # 할 일이 있으면 [강화]가 열리므로 [목록]으로
		elif _f == 28:
			_check_drag()
			_s._close_page()
		return false
	if _pages.is_empty():
		var bgs := range(1, 11).filter(func(w): return ResourceLoader.has_cached("res://assets/art/bg_%d.jpg" % w))   # 켤 때 읽는 월드 배경은 지금 월드와 그 언저리만
		if bgs.size() > 2:
			fails += 1
			print("FAIL backdrops loaded at start ", bgs)
		_check_contest()
		_check_quest()
		_check_lock()
		_check_opts()
		_check_mon()
		_check_doll()
		_check_window()   # 실제 실행 때만 도는 창 맞춤 코드 확인 (P164 가 실행 때만 멈췄던 일)
		for nm in _s.MENU_ORDER + ["미션", "설정"]:
			_pages.append(nm)
			for sub in _s.GROUPS.get(nm, []):
				if not _pages.has(sub):
					_pages.append(sub)
		_check_badges()
	if _wait > 0:
		_wait -= 1
		return false
	if _i >= 0:
		_check_page(_label(_pages[_i]))
		if _pages[_i] is String:   # 메뉴 안 하위 탭(예: 미션의 일일/업적/패스)도 하나씩 — 처음 열 때 다음 순서로 끼워 넣음
			var at := _i + 1
			for tc in _s.page_area.find_children("*", "TabContainer", true, false):
				if tc == _s.tabs or not (tc as Control).is_visible_in_tree():
					continue
				for t in range(1, tc.get_tab_count()):
					_pages.insert(at, [_pages[_i], tc, t])
					at += 1
	_i += 1
	if _i >= _pages.size():
		_check_outside()   # 메뉴 칸 바깥(엔딩 컷신 줄처럼 평소 숨겨진 것 포함) — 세로 배치가 잡힌 뒤 마지막에
		for id in PlayerGame.EVENT_TIME:   # 돌발 이벤트 줄 + 환생 버튼이 같이 떠도 화면 폭 안 (고블린 때 오른쪽이 잘렸음)
			for ch in _s.event_box.get_children():
				ch.free()
			_s._event_sig = ""
			_s.game.event = _s.game._new_event(id)
			_s._refresh()
			_s.btn_prestige.text = "환생  x9999만"
			_s.btn_prestige.visible = true
			_check_outside()
		_s.game.event = {}
		_s._close_page()   # 켜 둔 채 이벤트·패스가 열려도 우편과 겹치지 않음
		for sk in ["이벤트", "패스"]:
			_s.side_btns[sk].visible = false
		_s._layout_page(false)
		_s._refresh()
		var sbn: int = _s.side_btns.values().filter(func(q): return q.visible).size()
		if sbn != 3 or _s._side_cols[1].offset_top < _s._side_cols[0].offset_top + _s._side_cols[0].get_combined_minimum_size().y:
			fails += 1
			print("FAIL side column overlap ", sbn, " ", _s._side_cols[1].offset_top)
		fails += _err.n
		_s._open_page("성장")   # 메뉴를 열면 오른쪽 아이콘은 초상화와 AUTO 사이. 한정 상자까지 다 떠도 겹치지 않음
		_s._refresh()
		_s.lim_btn.visible = true
		_s.lim_btn.text = "23:59:59"
		var rcl: float = _s.battle_view.size.x + _s._side_cols[1].offset_right - _s._side_cols[1].get_combined_minimum_size().x
		var skr: float = _s.comp_sk_btns[0].get_parent().position.x + Companions.SLOTS * 70.0 - 4.0
		if rcl < skr - 2.0 or -_s._side_cols[1].offset_right < _s.skill_auto_btn.get_combined_minimum_size().x + 10.0:
			fails += 1
			print("FAIL battle icon row ", rcl, " ", skr)
		if _s._find_page("치트") != null:   # 치트 화면은 메뉴에서 열릴 수 없어야 함
			fails += 1
			print("FAIL 치트 화면이 메뉴 화면 묶음에 있음")
		print("ui_portrait: %d pages/tabs, %d fail (page width %d)" % [_pages.size(), fails, int(_s.page_area.size.x)])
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
	for bl in _s.find_children("*", "Label", true, false):   # 막대 위 글이 막대 가운데에 있는지
		if bl.get_parent() is ProgressBar and bl.is_visible_in_tree() and absf(bl.get_global_rect().get_center().y - bl.get_parent().get_global_rect().get_center().y) > 1.0:
			fails += 1
			print("FAIL %s: 막대 글 '%s' 이 막대 가운데에서 벗어남" % [nm, bl.text])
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
	if nm == "상점":   # 상점 탭마다 카드 줄이 스크롤 칸보다 넓지 않은지 (월정액 구성품이 셋이 되며 옆으로 넘쳤는데 못 잡았음)
		var sc := _s._find_page("상점") as ScrollContainer
		for b in _s.shop_tab_btns:
			_s._shop_go(b.get_meta("k"))
			var cw := (sc.get_child(0) as Control).get_combined_minimum_size().x
			if cw > sc.size.x - 8.0:
				fails += 1
				print("WIDE [상점 %s] %d > %d" % [b.get_meta("k"), int(cw), int(sc.size.x - 8.0)])
		_s._shop_go("추천")


func _check_badges() -> void:   # 효율 딱지가 구성품 칸을 가리지 않는지 (배치가 잡혀야 해서 탭마다 몇 프레임 기다림)
	_wait = 9999
	_s._open_page("상점")
	var big0: bool = _s.page_big
	_s.page_big = true
	_s._layout_page(true)
	var seen := 0
	var bhs: Array = [1000.0, 1280.0, 1480.0, 1600.0, 1700.0].map(func(bh): return snappedf(_s.battle_h(bh), 1.0))
	if bhs != [410.0, 410.0, 470.0, 506.0, 536.0]:
		fails += 1
		print("FAIL 전투 높이 ", bhs)
	for k in _s.SHOP_TABS:
		_s._shop_go(k)
		_s._refresh()
		for i in range(3):
			await process_frame
		for id in _s.pkg_rows:
			var box: Control = _s.pkg_rows[id][0]
			var bdg = _s.pkg_rows[id][2].get_meta("badge") if _s.pkg_rows[id][2].has_meta("badge") else null
			if bdg == null or not bdg.is_visible_in_tree() or not box.has_meta("pics") or box.get_meta("pics").get_child_count() == 0:
				continue
			seen += 1
			var ov: float = box.get_meta("pics").get_child(-1).get_global_rect().end.x - bdg.get_global_rect().position.x
			if ov > 0.0:
				fails += 1
				print("FAIL badge covers [%s] %s %d" % [k, id, int(ov)])
	if seen < 20:
		fails += 1
		print("FAIL badge seen ", seen)
	_s.page_big = big0
	_s._layout_page(true)
	_s._shop_go("추천")
	_wait = 3


# 메뉴 칸 바깥 줄 — 보이든 숨겨졌든 최소 폭이 화면 폭을 넘으면 실패 (팝업 창 안은 제외)
func _check_outside() -> void:
	var limit: float = _s.page_area.size.x
	for c in _s.find_children("*", "Control", true, false):
		if c == _s.page_area or _s.page_area.is_ancestor_of(c):
			continue
		var p: Node = c
		var inwin := false
		while p != null:
			if p is Window and p != root:
				inwin = true
			p = p.get_parent()
		if inwin:
			continue
		var w: float = c.get_combined_minimum_size().x
		if w > limit:
			fails += 1
			print("WIDE [바깥] %d > %d  %s %s" % [int(w), int(limit), c.get_class(), (str(c.text).left(30) if "text" in c else c.name)])


# 창 맞춤 — 쓰는 함수가 있는지(실제 실행에서만 부르는 줄이라 점검에서 안 잡혔음) + 계산
func _check_window() -> void:
	if not (Engine.is_embedded_in_editor() is bool):
		fails += 1
		print("FAIL Engine.is_embedded_in_editor")
	var got: Rect2i = _s.window_rect(Rect2i(0, 0, 2560, 1400))
	if got != Rect2i(926, 70, 708, 1260):
		fails += 1
		print("FAIL window_rect %s" % got)
	var two := [Rect2i(0, 0, 1920, 1040), Rect2i(-1920, 0, 1920, 1040)]   # 기억한 창 자리: 왼쪽 모니터에 둔 창은 그 모니터가 있을 때만
	var on_left := Rect2i(-900, 60, 351, 624)
	var oks := [_s.rect_ok(on_left, two), _s.rect_ok(on_left, two.slice(0, 1)), _s.rect_ok(Rect2i(100, 60, 351, 1200), two), _s.rect_ok(Rect2i(), two)]
	if oks != [true, false, false, false] or _s.window_rect(two[0], 0.6).size != Vector2i(351, 624):
		fails += 1
		print("FAIL rect_ok %s" % [oks])


# 레이드·탑에서 싸우는 동안 메뉴를 접고, 끝나면 보던 메뉴로 돌아옴
func _check_mon() -> void:   # 세 대 맞으면 쓰러지고 다음 몬스터로 넘어가는지
	var b = _s.battle_view
	b._mons = range(5).map(func(_i): return [1.0, 1.0, 1.0, 0.0])
	b._mon_mid = range(5).map(func(_i): return Vector2.ONE)
	b._aim = 0
	b._hit_mon(); b._hit_mon()
	var alive: bool = b._mons[0][3] <= 0.0 and b._aim == 0
	b._hit_mon()
	if not alive or b._mons[0][3] <= 0.0 or b._aim != 1:
		fails += 1
		print("FAIL monster hit")
	var was: Vector2 = b.size   # 뒷줄을 노리다 화면이 작아져도 앞줄로 돌아오는지
	b._aim = 4
	b.size = Vector2(696, 400)
	b._hit_mon()
	if b._aim >= b._mon_n():
		fails += 1
		print("FAIL mon aim ", b._aim)
	b.size = was


func _check_doll() -> void:
	for t in [["장비", _s.eq_slots, _s._doll_place]]:
		_s._open_page(t[0])
		_s._refresh()   # 그림과 글이 채워진 실제 칸 높이로
		var box: Control = t[1][0].get_parent()
		var was := box.size
		for h in [float(box.get_meta("small")), float(box.get_meta("big"))]:
			box.size = Vector2(640, h)
			t[2].call(box)
			var area := Rect2(Vector2.ZERO, box.size).grow(0.5)
			for i in range(t[1].size()):
				var r: Rect2 = t[1][i].get_rect()
				var ok := area.encloses(r)
				for j in range(i):
					ok = ok and not r.grow(-0.5).intersects(t[1][j].get_rect())
				if not ok:
					fails += 1
					print("FAIL %s slot %d h %d %s" % [t[0], i, h, r])
		box.size = was
	for si in _s.codex_ui:   # 도감 카드에 직접 그리는 이름과 효과가 가장 작은 글자로도 잘리지 않는지
		_s._refresh_codex(si)
		for c in _s.codex_ui[si]["cells"]:
			var cv: Array = c[0].get_node("art").get_meta("v")
			for ln in Array(str(cv[2]).split("\n")) + [cv[3]]:
				var lw: float = _s.get_theme_default_font().get_string_size(Lang.s(ln), HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
				if lw > 92.0:   # 한 줄에 여섯 개일 때의 칸 안쪽 폭
					fails += 1
					print("FAIL card text %s %s %d" % [c[1], Lang.s(ln), lw])


func _check_drag() -> void:   # 목록 안의 칸을 마우스로 잡고 끌면 목록이 내려가고 칸은 안 눌림
	var dsc: ScrollContainer = _s.tabs.find_children("*", "ScrollContainer", true, false).filter(func(q): return q.is_visible_in_tree())[0]
	var dbt: Button = dsc.find_children("*", "Button", true, false).filter(func(q): return q.is_visible_in_tree() and q.has_node("art") and dsc.get_global_rect().encloses(q.get_global_rect()))[0]
	var dps := [0]
	dbt.pressed.connect(func(): dps[0] += 1)
	var dat: Vector2 = root.get_final_transform() * dbt.get_global_rect().get_center()
	for di in range(8):   # 누르고, 여섯 번 움직이고, 뗌
		var de: InputEventMouse = InputEventMouseMotion.new() if di in range(1, 7) else InputEventMouseButton.new()
		de.position = dat - Vector2(0, 20.0 * mini(di, 6))
		if de is InputEventMouseMotion:
			de.relative = Vector2(0, -20)
			de.button_mask = MOUSE_BUTTON_MASK_LEFT
		else:
			de.button_index = MOUSE_BUTTON_LEFT
			de.pressed = di == 0
		Input.parse_input_event(de)
		Input.flush_buffered_events()
	if dsc.scroll_vertical < 50 or dps[0] != 0:
		fails += 1
		print("FAIL 목록 끌기 ", dsc.scroll_vertical, " 눌림 ", dps[0])
	dsc.scroll_vertical = 0


func _check_quest() -> void:   # 크게 볼 때 퀘스트 줄이 따라왔다가 제자리로 돌아가는지
	_s._open_page("성장")
	var at: int = _s.quest_card.get_index()
	_s._open_page("소환")
	var up: bool = _s.quest_card.is_visible_in_tree() and _s.quest_card.get_parent() == _s.page_area
	_s._open_page("성장")
	if not up or _s.quest_card.get_parent() != _s.main_area or _s.quest_card.get_index() != at:
		fails += 1
		print("FAIL quest row")


func _check_lock() -> void:   # 잠긴 메뉴는 보이되 열리지 않고, 조건을 채우면 열리는지
	var keep: PlayerGame = _s.game
	_s.game = PlayerGame.new()
	_s._apply_tab_open(_s.game)
	_s._close_page()
	var b: Button = _s.menu_btns["모험"]
	b.pressed.emit()
	var shut: bool = b.visible and b.get_meta("lock") == "1-100" and _s.page_title.text != "던전"
	_s._refresh()   # "던전 소탕" 미션의 [이동] 도 잠긴 던전을 열지 않음
	var tb0: bool = _s.game.blocked   # 특성 화면의 [환생]은 막혔을 때만 금색
	var tf0: bool = _s.game.farming
	_s.game.farming = false
	_s.game.farming = false
	_s._refresh()
	var tg0: bool = _s.trait_go.get_meta("hl", false)
	_s.game.farming = true
	_s._refresh()
	if tg0 or _s.trait_go.get_meta("hl", false) != (_s.game.marks_preview() > 0):
		fails += 1
		print("FAIL trait go gold")
	_s.game.blocked = tb0
	_s.game.farming = tf0
	_s._open_page("업적")   # 업적 칸을 누르면 그 업적을 하러 가는 화면으로
	_s._refresh()
	var ab: Array = _s.ach_box.find_children("*", "Button", true, false)
	for abt in ab:
		if _s.page_title.text == "업적":
			abt.pressed.emit()
	if ab.size() < 5 or not _s.page_title.text in _s.ACH_GO.values():
		fails += 1
		print("FAIL ach tile ", ab.size(), " ", _s.page_title.text)
	_s._open_page("패스")   # 잠긴 유료 칸을 누르면 결제창, 끌어서 넘기면 안 열림
	_s._refresh_pass("시즌")
	var pcell: Button = _s.pass_ui["시즌"]["rows"][20][2][1]
	for far in [60.0, 0.0]:
		for dn in [true, false]:
			var me := InputEventMouseButton.new()
			me.button_index = MOUSE_BUTTON_LEFT
			me.pressed = dn
			me.global_position = Vector2(100, 100 if dn else 100 + far)
			pcell.gui_input.emit(me)
		var pays: Array = _s.find_children("*", "Window", true, false).filter(func(q): return q.visible and q.title == "결제")
		if pays.size() != (0 if far > 0.0 else 1):
			fails += 1
			print("FAIL pass cell ", far, " ", pays.size())
		for q in pays:
			q.hide()
	_s.game.wopen_world = 2   # 월드 미션은 받을 것, 하는 중, 받은 것 차례
	_s.game.wopen_day = _s.game.day
	_s.game.wopen_claimed = [0]
	_s.game.wprog = {"kill": 1500, "dungeon": 40}
	_s._open_page("이벤트")
	_s._refresh()
	var word: Array = range(7).map(func(k): return _s.wopen_buttons[k].get_parent().get_parent().get_parent().get_index())
	if word != [6, 1, 2, 3, 0, 4, 5]:
		fails += 1
		print("FAIL wopen order ", word)
	_s.page_toast.text = "긴 알림 ".repeat(40)   # 긴 알림이 화면을 옆으로 밀어내지 않음
	if _s.page_area.get_combined_minimum_size().x > 720.0:
		fails += 1
		print("FAIL long toast ", _s.page_area.get_combined_minimum_size().x)
	_s.page_toast.text = ""
	_s._open_page("상점")   # 상점 탭 줄은 목록 밖에 고정되고, 탭을 바꾸면 맨 위부터, 다른 화면에선 안 보임
	var sbar: Control = _s.shop_tab_btns[0].get_parent()
	var ssc: ScrollContainer = _s._find_page("상점")
	ssc.scroll_vertical = 40
	_s._shop_go("일간")
	var pin: bool = sbar.is_visible_in_tree() and not ssc.is_ancestor_of(sbar) and ssc.scroll_vertical == 0
	_s._open_page("유물")
	if not pin or sbar.visible:
		fails += 1
		print("FAIL shop tabs ", pin, " ", sbar.visible)
	_s._close_page()
	var dm: Array = _s.mission_rows.filter(func(q): return q["key"] == "dungeon")
	if dm.size() == 1:
		dm[0]["go"].pressed.emit()
	if dm.size() != 1 or dm[0]["go"].text != "1-100" or _s.page_title.text == "던전":
		fails += 1
		print("FAIL mission lock ", dm.size(), " ", _s.page_title.text)
	var tlp: Array = []   # 첫날에도 환생하면 이벤트(2회) · 업적·패스(3회)가 차례로 열림
	for tln in range(4):
		_s.game.loops = tln
		_s._apply_tab_open(_s.game)
		tlp.append(["특성", "이벤트", "업적", "패스"].filter(func(q): return not _s._tab_hidden[q]).size())
	_s.game.loops = 1
	_s._apply_tab_open(_s.game)
	if tlp != [0, 1, 2, 4] or _s._page_lock("이벤트") != "환생 2회" or _s.side_btns["이벤트"].visible:
		fails += 1
		print("FAIL menus open by rebirth ", tlp, " ", _s._page_lock("이벤트"))
	_s.game.loops = 0
	_s.game.best = 100
	_s._apply_tab_open(_s.game)
	b.pressed.emit()
	_s.game.best = 300   # 리그는 열면 바로 참가
	_s._apply_tab_open(_s.game)
	if not shut or b.get_meta("lock") != "" or not _s.page_area.visible:
		fails += 1
		print("FAIL menu lock ", b.get_meta("lock"), " ", _s.page_title.text)
	_s._close_page()   # 초반에 다이아를 쥔 채 막히면 손가락이 [강해지기], 다이아가 없으면 없음
	var sc: Array = _s.comp_ui["cells"].filter(func(q): return not Companions.owned(_s.game, q[1]))   # 없는 영웅 칸에 이전 게임의 별이 남지 않는지
	_s._stars(sc[0][0], 3, Rect2())
	sc[0][0].set_meta("sig", "")
	_s._refresh_comp()
	if sc[0][0].get_node("stars").text != "":
		fails += 1
		print("FAIL stale stars ", sc[0][1])
	_s.game.unlock_got = Tutorial.UNLOCKS.size()   # 개방 보상 줄이 퀘스트 줄을 가리지 않게
	_s.game.quest_idx = 7
	_s.game.g = 150
	_s.game.best = 149
	_s.game.farming = true
	_s.game.gems = 5000.0
	_s.grow_btn.show()   # 막히면 다음 갱신에서 나타나는 단추와 그 줄
	(_s.grow_btn.get_parent() as Control).show()
	_s.game.farming = false   # 지켜보는 퀘스트에 메뉴가 열려 있으면 닫기 단추, 세 번 닫아 본 뒤에는 없음
	_s.game.gems = 0.0
	_s.game.gold = 0.0
	var qi_was: int = _s.game.quest_idx
	for qi in range(7, 200):
		_s.game.quest_idx = qi
		if Tutorial.quest_def(_s.game)[0] in ["stage", "kill"] and not Tutorial.quest_ready(_s.game):
			break
	_s._open_page("장비")
	_s._closes = 0
	var hc1: Button = _s._hand_target()
	_s._closes = 3
	var hc2: Button = _s._hand_target()
	if hc1 != _s.page_close_btn or hc2 != null:
		fails += 1
		print("FAIL close hand ", hc1, " ", hc2)
	_s._close_page()
	_s.game.quest_idx = qi_was
	_s.game.farming = true
	_s.game.gems = 5000.0
	_s._refresh()
	_s.grow_btn.show()
	(_s.grow_btn.get_parent() as Control).show()
	var h1: Button = _s._hand_target()
	var v1: bool = _s.grow_btn.is_visible_in_tree()
	_s.game.gems = 100.0
	var wh_was := [_s.game.day, _s.side_dots["일일"].visible]
	_s.game.day = 2
	var wh: Array = [_s._hand_target()]
	_s.game.day = 1   # 첫날 다이아 없이 막히면 안 받은 미션
	_s.side_dots["일일"].visible = true
	_s._seen.erase("일일")
	wh.append(_s._hand_target())
	_s.game.day = wh_was[0]
	_s.side_dots["일일"].visible = wh_was[1]
	if h1 != _s.grow_btn or wh != [null, _s.side_btns["일일"]]:
		fails += 1
		print("FAIL wall hand ", h1, " ", v1, " ", wh)
	_s.game.quest_idx = 6   # 첫 던전 소탕은 [이동]으로, 막힌 채 소환 화면이면 무료 소환부터
	_s.game.quest_got = 0
	var h2: Button = _s._hand_target()
	_s.game.quest_idx = 7
	_s.game.gems = 5000.0
	_s._open_summon(0)
	var h3: Button = _s._hand_target()
	if h2 != _s.quest_btn or h3 != _s.ad_free_buttons[0]:
		fails += 1
		print("FAIL guide hand ", h2, " ", h3)
	for fk in range(5):   # 무료를 다 받은 뒤 100회가 안 되면 [최대], 20회도 안 되면 [10회]
		_s.game.daily["free1_%d" % fk] = 1
	_s._open_summon(_s._weak_system())
	var hm1: Button = _s._hand_target()
	_s.game.gems = 1500.0
	var hm2: Button = _s._hand_target()
	if hm1 == null or not hm1.has_meta("all") or hm2 == null or _s.pull_btns.filter(func(q): return q[0] == hm2)[0][1] != 10:
		fails += 1
		print("FAIL 최대 소환 손 ", hm1, " ", hm2)
	for fk in range(5):
		_s.game.daily.erase("free1_%d" % fk)
	_s._close_page()
	_s.game.best = 1600   # 1-1000 뒤에도 첫 환생까지 안내, 환생 뒤에는 첫 특성
	_s.game.g = 1600
	_s.game.gems = 100.0
	_s.game.gold = 0.0
	_s.game.stones = 0.0   # 오늘 승급은 마침 (남아 있으면 무엇보다 먼저 가리킴)
	_s.game.dungeon_runs = 9
	for w in _s.get_children():
		if w is Window and w.visible:
			w.hide()
	_s.boss_btn.show()   # 자동 도전을 꺼 둔 채 이길 수 있는 보스 앞이면 [보스 도전]
	_s.boss_btn.disabled = false
	(_s.boss_btn.get_parent() as Control).show()
	var hb: Button = _s._hand_target()
	if (hb == _s.boss_btn) != (_s.game.ratio() >= 1.5):
		fails += 1
		print("FAIL 보스 도전 손 ", hb, " ", _s.game.ratio())
	_s.boss_btn.hide()
	var h4: Button = _s._hand_target()
	_s.game.farming = false   # 막히지 않아도 퀘스트의 [이동]을 가리키고, 골드가 없는 강화 퀘스트(10번)는 없음
	_s.game.farming = false
	_s.game.quest_idx = 9
	_s.game.quest_got = 0
	_s._refresh()
	var h6: Button = _s._hand_target()
	_s.game.quest_idx = 10
	if h6 != _s.quest_btn or _s._hand_target() != null:
		fails += 1
		print("FAIL second lap hand ", h6, " ", _s._hand_target())
	_s._close_page()
	_s.game.quest_idx = 16   # 빠른 사냥 퀘스트의 [이동]은 그 창을 엶
	_s.game.quest_got = 0
	var qh_n = _s.game.daily.get("qh")
	_s.game.daily.erase("qh")
	_s.quest_btn.pressed.emit()
	var qh_w: Array = _s.get_children().filter(func(q): return q is Window and q.visible and q.title == "빠른 사냥")
	if qh_w.size() != 1:
		fails += 1
		print("FAIL quick hunt quest ", qh_w.size())
	for q in qh_w:
		q.hide()
	if qh_n != null:
		_s.game.daily["qh"] = qh_n
	var hg0: float = _s.game.gems   # 막히지 않아도 100회 소환을 할 수 있으면 [소환], 못 하면 없음
	_s.game.quest_idx = 13
	_s.game.quest_got = 0
	_s.game.gold = 0.0
	_s.game.gems = 10000.0
	_s._refresh()
	var hg1: Button = _s._hand_target()
	_s.game.gems = 9999.0
	if hg1 != _s.menu_btns["소환"] or _s._hand_target() != null:
		fails += 1
		print("FAIL 다이아가 많을 때 손 ", hg1, " ", _s._hand_target())
	var hl_was := [_s.game.day, _s.game.loops, _s.game.daily.duplicate(), _s.game.marks]   # 첫날에는 첫 환생 뒤에도 다이아 → 미션을 가리키고, 이튿날부터는 없음
	_s.game.loops = 3
	_s.game.day = 1
	_s.game.gems = 10000.0
	_s.game.marks = 0.0
	_s.side_dots["일일"].show()
	_s._seen.clear()
	var hl1: Button = _s._hand_target()
	_s.game.gems = 0.0
	var hl2: Button = _s._hand_target()
	_s._seen["일일"] = _s.game.quest_idx
	_s._seen["우편"] = _s.game.quest_idx
	var hl3: Button = _s._hand_target()
	_s._seen.clear()
	_s.game.day = 2
	var hl4: Button = _s._hand_target()
	if hl1 != _s.menu_btns["소환"] or hl2 != _s.side_btns["일일"] or hl3 != null or hl4 != null:
		fails += 1
		print("FAIL 첫날 손 ", hl1, " ", hl2, " ", hl3, " ", hl4)
	_s.game.day = hl_was[0]
	_s.game.loops = hl_was[1]
	_s.game.daily = hl_was[2]
	_s.game.marks = hl_was[3]
	_s.game.gems = hg0
	_s.game.quest_idx = 14   # 첫 환생까지 퀘스트 안내, 막힌 채 성장 화면이면 [강해지기]가 아니라 승급 던전 → 승급
	_s._refresh()
	var h7: Button = _s._hand_target()
	_s.game.farming = true
	_s.game.gems = 5000.0
	_s.game.stones = 0.0
	_s.game.dungeon_runs = 0
	_s._open_page("성장")
	_s._refresh()
	_s.game.farming = true
	var h8: Button = _s._hand_target()
	_s.game.dungeon_runs = 9
	var h9: Button = _s._hand_target()
	_s.game.farming = false   # 막히지 않아도 승급은 바로
	_s.game.dungeon_runs = 0
	var h10: Button = _s._hand_target()
	_s.game.dungeon_runs = 9
	if h7 != _s.quest_btn or h8 != _s.grow_dg_btn or h9 == _s.grow_dg_btn or h10 != _s.grow_dg_btn:
		fails += 1
		print("FAIL promote hand ", h7, " ", h8, " ", h9)
	_s._close_page()
	_s.game.quest_idx = 7
	_s.game.farming = true
	_s.game.prestige()
	var h5: Button = _s._hand_target()
	_s.game.trait_points_earned = 3
	_s.game.buy_trait("batch")
	var h6b: Button = _s._hand_target()   # 남은 포인트로 다음 특성까지
	_s.game.buy_trait("start1")
	var day_was: int = _s.game.day
	_s.game.loops = 2   # 나흘째부터는 두 번째 환생 뒤에 손 안내 없음
	_s.game.day = _s.HAND_DAYS + 1
	var h11: Button = _s._hand_target()
	_s.game.day = 2   # 이튿날은 승급만
	_s.game.dungeon_runs = 0
	var h12: Button = _s._hand_target()
	_s.game.dungeon_runs = 9
	_s.game.day = day_was
	_s.game.loops = 1
	if h4 != _s.btn_prestige or h5 != _s.trait_buttons["batch"] or h6b != _s.trait_buttons["start1"] or _s._hand_target() in _s.trait_buttons.values() or h11 != null or h12 not in [_s.grow_dg_btn, _s.menu_btns[_s.MENU_ORDER[0]]]:
		fails += 1
		print("FAIL rebirth hand ", h4, " ", h5, " ", h11, " ", h12)
	_s.game = keep
	_s._apply_tab_open(keep)


func _check_contest() -> void:
	_s._open_page("패스")   # 성장 패스를 보는 동안에도 표가 갱신됨
	var pu: Dictionary = _s.pass_ui["성장"]
	pu["tab"].pressed.emit()
	var gc: Dictionary = _s.game.growth_claimed.duplicate()
	var pt: int = _s.game.tier
	_s.game.tier = 5
	_s.game.growth_claimed["f1"] = true
	_s._refresh()
	var c1: bool = pu["rows"][0][2][0].get_node("ok").visible
	_s.game.growth_claimed.erase("f1")
	_s._refresh()
	if not c1 or pu["rows"][0][2][0].get_node("ok").visible:
		fails += 1
		print("FAIL growth pass refresh ", c1)
	_s.game.tier = pt
	_s.game.growth_claimed = gc
	var agm: float = _s.game.gems   # 다이아를 모두 쓰는 단추의 횟수
	var atk: Array = _s.game.tk
	_s.game.tk = [0, 0, 0, 0, 0]
	_s.game.gems = 1766.2
	_s._refresh()
	var amx := []
	for apb in _s.pull_btns:
		if apb[0].has_meta("all"):
			amx.append(apb[0].text)
	if amx.size() != 4 or amx.count("최대\n17회") != 4:
		fails += 1
		print("FAIL pull all label ", amx)
	_s.game.tk = [12, 0, 0, 0, 0]   # 티켓이 있으면 그 종류의 값은 티켓, [최대]는 티켓과 다이아를 합친 횟수
	_s._refresh()
	for apb in _s.pull_btns:
		if apb[2] == 0 and (apb[0].text == "10회\n1,000" or apb[0].text.begins_with("최대") and apb[0].text != "최대\n29회"):
			fails += 1
			print("FAIL ticket label ", apb[0].text)
	_s.game.tk = atk
	_s.game.gems = agm
	_s._refresh()
	var sbx := HBoxContainer.new()   # 소환 배너의 양끝 그림이 액자 안에 들어오는지 (가장 넓은 그림으로)
	_s.add_child(sbx)
	var wide: Array = Companions.all.duplicate()
	wide.sort_custom(func(x, y): return load(Companions.illust(_s.game, x["id"])).get_size().aspect() > load(Companions.illust(_s.game, y["id"])).get_size().aspect())
	_s._summon_banner(sbx, Companions.SYS, wide.slice(0, 5))
	for tb in sbx.get_child(0).get_children().filter(func(q): return q is TextureButton):
		var mid: float = 640.0 * (tb.anchor_left + tb.anchor_right) / 2.0 + (tb.offset_left + tb.offset_right) / 2.0
		var hw: float = (tb.offset_bottom - tb.offset_top) * tb.texture_normal.get_size().aspect() / 2.0
		if mid - hw < 0.0 or mid + hw > 640.0:
			fails += 1
			print("FAIL summon banner ", mid - hw, " ", mid + hw)
	sbx.free()
	var tb_best: int = _s.game.best   # 잠긴 화면을 보는 중에 열려도 그대로 길드
	var tb_max: int = _s.game.max_g
	_s.game.best = 49
	_s.game.max_g = 49
	_s._apply_tab_open(_s.game)
	_s._open_page("도감")
	_s.game.best = 50
	_s.game.max_g = 50
	_s._apply_tab_open(_s.game)
	if _s._cur() == null or _s._cur().name != "도감":
		fails += 1
		print("FAIL page unlock while open ", _s._cur())
	var rp_e: bool = _s.game.ended   # 기록 화면은 엔딩 전엔 숨고, 엔딩 뒤엔 열림
	for rp in [false, true]:
		_s.game.ended = rp
		_s._apply_tab_open(_s.game)
		if _s._tab_hidden.get("리포트", false) == rp:
			fails += 1
			print("FAIL report after ending ", rp)
	_s._open_page("리포트")
	if _s._cur() == null or _s._cur().name != "리포트":
		fails += 1
		print("FAIL report page ", _s._cur())
	_s._close_page()
	_s.game.ended = rp_e
	_s.game.best = tb_best
	_s.game.max_g = tb_max
	_s._apply_tab_open(_s.game)
	var tb: Array = [_s.game.nick, _s.game.spent_total, _s.game.day, _s.game.loops, _s.game.gems, _s.game.stones, _s.game.gold, _s.game.tier]   # 가장 긴 윗줄도 화면 안에
	_s.game.nick = "가나다라마바사아"; _s.game.spent_total = 1e12; _s.game.day = 731; _s.game.loops = 199
	_s.game.gems = 123456.0; _s.game.stones = 987654.0; _s.game.gold = 5.55e60; _s.game.tier = 96
	for tbi in range(2):
		_s._refresh()
		for tbc in [_s.chip_gold, _s.chip_gem, _s.chip_stone]:
			tbc.text = "55.5만" if tbc != _s.chip_gold else "55.5am"
	_s._refresh()
	if _s.safe_root.get_child(0).get_combined_minimum_size().x > 696.0:
		fails += 1
		print("FAIL top bar width ", _s.safe_root.get_child(0).get_combined_minimum_size().x)
	_s.game.nick = tb[0]; _s.game.spent_total = tb[1]; _s.game.day = tb[2]; _s.game.loops = tb[3]
	_s.game.gems = tb[4]; _s.game.stones = tb[5]; _s.game.gold = tb[6]; _s.game.tier = tb[7]
	_s._refresh()
	var wk: Array = [_s.game.gems, _s.game.sum_exp.duplicate(), _s.game.daily.duplicate()]   # 다이아가 없으면 레벨 업할 수 있는 소환 탭을 엶
	_s.game.gems = 0.0
	for k in range(Formulas.SYSTEM_COUNT):
		_s.game.daily["free1_%d" % k] = 1
		_s.game.sum_exp[k] = 1e9 if k == 3 else 0.0
	if not _s.game.sumlv_ready(3) or _s._weak_system() != 3:
		fails += 1
		print("FAIL weak system without gems ", _s._weak_system())
	_s.game.gems = wk[0]
	_s.game.sum_exp = wk[1]
	_s.game.daily = wk[2]
	var mf: Array = [_s.game.best, _s.game.mats[0]]   # [장비 강화] 추천이 강화 단추가 보이는 탭을 여는지
	_s.game.best = maxi(_s.game.best, 3000)
	_s.game.mats[0] = 1e30
	_s._apply_tab_open(_s.game)
	_s._grow_guide()
	for gb in root.find_children("*", "Button", true, false):
		if gb.text.begins_with("장비 강화\n") and gb.is_visible_in_tree():
			gb.pressed.emit()
			break
	if not Enhance.mat_ready(_s.game, 0) or not _s.enh_all[0].is_visible_in_tree():
		fails += 1
		print("FAIL grow guide enhance tab ", Enhance.mat_ready(_s.game, 0))
	var mrr: Array = [_s.game.raid_runs, _s.game.gems, _s.game.codex_claimed]   # 남은 레이드와 받을 도감 보상이 강해지는 방법에 있고 그 화면을 여는지
	_s.game.raid_runs = 0
	_s.game.gems = 0.0
	_s.game.codex_claimed = []
	for go in [["도전", "도전"], ["도감 보상", "도감"]]:
		_s._grow_guide()
		for gb in root.find_children("*", "Button", true, false):
			if gb.text == go[0] and gb.is_visible_in_tree() and gb.get_window() != root:
				gb.pressed.emit()
				break
		if not Badges.menus(_s.game).has(go[1]) or not _s._find_page(go[1]).is_visible_in_tree():
			fails += 1
			print("FAIL grow guide ", go, " ", Badges.menus(_s.game).keys())
	_s.game.gems = 37000.0   # 소환할 다이아가 있으면 도감 보상이 소환을 가로막지 않게
	_s._grow_guide()
	var ggw: Window = root.find_children("*", "AcceptDialog", true, false).filter(func(x): return x.visible and x.title == "강해지는 방법")[-1]
	var ggt: Array = ggw.find_children("*", "Button", true, false).map(func(x): return x.text)
	if ggt.has("도감 보상") or not ggt.has("소환"):
		fails += 1
		print("FAIL grow guide summon first ", ggt)
	ggw.hide()
	ggw.queue_free()
	_s.game.raid_runs = mrr[0]
	_s.game.gems = mrr[1]
	_s.game.codex_claimed = mrr[2]
	_s._close_page()
	_s.game.best = mf[0]
	_s.game.mats[0] = mf[1]
	_s._apply_tab_open(_s.game)
	var bk_end = _s.ending_layer   # 앞 시험이 띄운 엔딩 화면에서는 뒤로 가기가 아무 일도 안 함
	if bk_end != null:
		_s._go_back()
		if _s._top_win() != _s:
			fails += 1
			print("FAIL 엔딩 중 뒤로 가기")
	_s.ending_layer = null
	_s._open_page("장비")   # 뒤로 가기는 창 → 화면 → 종료 물음 차례
	_s._respec_popup()
	var back0: Node = _s._top_win()
	var backc: Array = []
	if back0 != _s:
		back0.canceled.connect(func(): backc.append(1))
	_s.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	var back1: bool = not backc.is_empty() and _s.page_area.visible
	back0.hide()   # 실제로는 다음 프레임에 닫힘
	for k in range(3):
		if _s.page_area.visible:
			_s.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_s.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	var back2: Node = _s._top_win()
	_s.ending_layer = bk_end
	if not back1 or _s.page_area.visible or back2 == _s or back2.title != "게임 종료":
		fails += 1
		print("FAIL go back ", back1, " ", _s.page_area.visible, " ", back2)
	if back2 != _s:
		back2.hide()
	for tid in PlayerGame.TRAIT_ORDER:   # 특성 설명이 그림(84)과 단추(70) 사이 한 줄에 들어가는지
		var tds: Label = (_s.trait_buttons[tid].get_meta("card") as Control).get_meta("ds")
		var tdw: float = tds.get_theme_font("font").get_string_size(PlayerGame.TRAITS[tid]["desc"], HORIZONTAL_ALIGNMENT_LEFT, -1, tds.get_theme_font_size("font_size")).x
		if tdw > 110.0:
			fails += 1
			print("FAIL trait desc ", tid, " ", tdw)
	for ff in [[5, 5, 5], [7, 5, 4], [8, 5, 4], [6, 6, 6], [4, 6, 5]]:   # [칸 수, 한 줄 최대, 한 줄에 놓일 칸]
		var ffl := HFlowContainer.new()
		_s.add_child(ffl)
		for fi in range(ff[0]):
			ffl.add_child(Button.new())
		ffl.size.x = 640.0
		_s._fit_flow(ffl, ff[1])
		if floori((640.0 + 4.0) / ((ffl.get_child(0) as Control).custom_minimum_size.x + 4.0)) != ff[2]:
			fails += 1
			print("FAIL fit flow ", ff, " ", (ffl.get_child(0) as Control).custom_minimum_size.x)
		ffl.free()
	for tw in [["별을 가르는 검", "별을\n가르는 검"], ["금고 열쇠 동전", "금고 열쇠\n동전"], ["시간의 모래시계", "시간의\n모래시계"], ["화염검", "화염검"]]:
		if _s._two_line(tw[0]) != tw[1]:
			fails += 1
			print("FAIL two line ", tw[0], " ", _s._two_line(tw[0]).c_escape())
	var gbt: Control = _s.gold_box_btn.get_parent().get_parent().get_parent()   # 골드 상자는 오를 것이 있을 때만
	var gbs: Array = _s.game.stats.duplicate()
	var gbk: int = _s.game.gold_box_stock
	_s._open_page("상점")
	_s._shop_go("일간")
	_s.game.gold_box_stock = 1
	_s.game.stats[0] = 0
	_s._refresh()
	var gb1: bool = gbt.visible
	for gi in range(4):
		_s.game.stats[gi] = _s.game.old_cap(gi)
	_s._refresh()
	if not gb1 or gbt.visible:
		fails += 1
		print("FAIL gold box row ", gb1, gbt.visible)
	for gi in range(4):
		_s.game.stats[gi] = gbs[gi]
	_s.game.gold_box_stock = gbk
	_s.game._cp = -1.0
	_s._shop_go("추천")
	var mdb := HBoxContainer.new()   # 월드 보스 메달이 모두 둥근지
	_s.add_child(mdb)
	for mw in range(2, Formulas.WORLDS + 1):
		_s._ach_medal(mdb, "world_%d" % mw, 1, 60)
	for md in mdb.get_children():
		if md.get_combined_minimum_size() != Vector2(60, 60):
			fails += 1
			print("FAIL medal round ", md.get_combined_minimum_size())
	mdb.free()
	_s.battle_view._toasts.clear()   # 알림은 셋까지만 쌓임
	_s.game.season_msg = "균열 토벌 시작"   # 시작 알림이 전투 화면에 뜨고 비워지는지
	_s._refresh()
	if _s.game.season_msg != "" or not _s.battle_view._toasts.any(func(x): return x[0] == "균열 토벌 시작"):
		fails += 1
		print("FAIL season toast ", _s.game.season_msg)
	var evw: Array = [_s.game.wopen_claimed.duplicate(), _s.game.day]   # 이벤트는 배너 목록으로 열리고, 배너를 누르면 그 이벤트만. 레이스는 이튿날부터
	_s.game.day = maxi(evw[1], 2)
	_s._ev_go("")
	var ev1: Array = _s.ev_secs.values().filter(func(q): return q[1] != null and q[1].visible)
	_s.ev_secs["race"][0].get_meta("tap").pressed.emit()
	var ev2: Array = _s.ev_secs.keys().filter(func(q): return _s.ev_secs[q][0].visible)
	if not ev1.is_empty() or ev2 != ["race"] or not _s.ev_secs["race"][1].visible or not _s.ev_back.visible:
		fails += 1
		print("FAIL event banners ", ev1.size(), " ", ev2)
	_s.game.day = evw[1]
	_s._ev_go("")
	var rpg = _s.game   # 환생 증표는 남은 포인트를 한 번에, 상한까지만
	var rps := [rpg.traits.duplicate(), rpg.trait_points_earned, rpg.repeat_count]
	for rid in PlayerGame.TRAIT_ORDER:
		rpg.traits[rid] = true
	rpg.repeat_count = 0
	rpg.trait_points_earned = PlayerGame.trait_total() + 5
	_s._refresh()
	var rpt: String = _s.btn_repeat.text
	_s.btn_repeat.pressed.emit()
	var rp5: int = rpg.repeat_count
	rpg.trait_points_earned += 100
	_s.btn_repeat.pressed.emit()
	if rpt != "강화  5점" or rp5 != 5 or rpg.repeat_count != 105:
		fails += 1
		print("FAIL repeat all ", rpt, " ", rp5, " ", rpg.repeat_count)
	rpg.traits = rps[0]
	rpg.trait_points_earned = rps[1]
	rpg.repeat_count = rps[2]
	_s._refresh()
	var dgg := PlayerGame.new(1)   # 던전 카드의 보상은 [소탕] 한 번에 받는 양, 다 쓰면 "내일 다시"
	dgg.max_g = 1200
	dgg.best = 1200
	var dgo = _s.game
	_s.game = dgg
	_s._refresh_dungeons()
	var dgw: String = _s.dg_ui[1]["chips"].get_meta("sig", "")
	var dgr: float = dgg.runes
	while Dungeons.run(dgg, 1):
		pass
	var dgn: String = NumFmt.korean(dgg.runes - dgr)
	while Ads.watch(dgg, "dungeon", 1):
		pass
	_s._refresh_dungeons()
	if not dgw.contains(dgn) or _s.dg_btns[1].text != "내일 다시":
		fails += 1
		print("FAIL 던전 카드 ", dgw, " ", dgn, " ", _s.dg_btns[1].text)
	_s.game = dgo
	_s._refresh_dungeons()
	var wgo: Array = _s.world_cells.map(func(x): return x.has_meta("go") and not x.get_meta("go").disabled)   # 열린 월드만 눌러서 볼 수 있음
	if not wgo[0] or wgo.count(true) != _s.game.pool_world():
		fails += 1
		print("FAIL 도감 월드 누르기 ", wgo)
	var adg = _s.game   # 광고 효과가 꽉 차면 못 누름
	var adf := PlayerGame.new(1)
	adf.ad_gold_left = 7200.0
	_s.game = adf
	_s._open_page("소환")
	_s._refresh()
	if not _s.ad_buttons["gold"].disabled or _s.ad_buttons["atk"].disabled or not _s.ad_buttons["summon"].text.ends_with("1/1"):
		fails += 1
		print("FAIL 광고 칸 ", _s.ad_buttons["gold"].text, " ", _s.ad_buttons["summon"].text)
	_s._close_page()
	_s.game = adg
	_s._refresh()
	var cbt: Dictionary = _s.game.comp   # 편성 비교: 강화하는 동안에는 미루고, 0.3초 가만히 있으면 새로 계산
	_s.game.comp = {"c01": [1], "c05": [1]}
	_s._refresh_comp()
	var cb_a: int = _s.comp_ui["asig"]
	_s.game.comp = {"c01": [3], "c05": [1]}
	_s._refresh_comp()
	var cb_b: int = _s.comp_ui["asig"]
	OS.delay_msec(320)
	_s._refresh_comp()
	if cb_a != cb_b or _s.comp_ui["asig"] == cb_b:
		fails += 1
		print("FAIL comp better delay ", [cb_a, cb_b, _s.comp_ui["asig"]])
	_s.game.comp = cbt
	_s._refresh_comp()
	var bz_was: bool = _s.view_opt["buzz"]   # 진동: 끄면 안 울림
	_s.view_opt["buzz"] = true
	var bz_on: int = _s._buzz(40)
	_s.view_opt["buzz"] = false
	if bz_on != 40 or _s._buzz(40) != 0:
		fails += 1
		print("FAIL buzz ", bz_on)
	_s.view_opt["buzz"] = bz_was
	var ow_id: String = _s._owner_id   # 게임을 둘 켰을 때: 나중 창이 주인
	var ow: Array = [_s._taken("user://_owner_t")]
	_s._own("user://_owner_t")
	ow.append(_s._taken("user://_owner_t"))
	var ow_first: String = _s._owner_id
	OS.delay_usec(50)
	_s._own("user://_owner_t")
	ow.append(_s._taken("user://_owner_t"))
	_s._owner_id = ow_first
	ow.append(_s._taken("user://_owner_t"))
	_s._owner_id = ow_id
	DirAccess.remove_absolute("user://_owner_t")
	if ow != [false, false, false, true]:
		fails += 1
		print("FAIL owner ", ow)
	var bm_was: bool = _s.view_opt["bgmute"]   # 다른 창을 보는 동안만, 켜 둔 때만 음소거
	var bm: Array = []
	for bm_on in [true, false]:
		_s.view_opt["bgmute"] = bm_on
		for bm_n in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_IN]:
			_s._notification(bm_n)
			bm.append(_s._mute())
	_s.view_opt["bgmute"] = bm_was
	if bm != [true, false, false, false]:
		fails += 1
		print("FAIL bgmute ", bm)
	var asl_was: bool = _s.view_opt["sleep"]   # 자동 절전: 꺼 두면 안 켜지고, 창이 떠 있어도 5분이 지나면 켜짐
	var asl: Array = []
	var asl_end = _s.ending_layer   # 앞 시험이 띄운 엔딩 화면 (엔딩 중에는 절전하지 않음)
	_s.ending_layer = null
	for asl_c in _s.get_children():   # 앞 시험이 남긴 창
		if asl_c is Window:
			asl_c.hide()
	for asl_on in [false, true]:
		_s.view_opt["sleep"] = asl_on
		_s._touch_ms = Time.get_ticks_msec() - 301000
		_s._sleep_tick()
		asl.append(_s._sleeping())
	var enw_e: Array = _s.game.enh[0].duplicate()   # "승급 필요" 칸: 한 번 누르면 성장, 누르고 있던 중이면 그대로
	_s.game.enh[0][0] = Enhance.cap(_s.game, 0)
	_s._open_page("장비")
	_s._enh_t = Time.get_ticks_msec()
	_s._enhance_buy(0, 0)
	var enw_a: String = _s.page_title.text
	_s._enh_t = -1000
	_s._enhance_buy(0, 0)
	if enw_a != "장비" or _s.page_title.text != ("성장" if Enhance.wait_tier(_s.game, 0, 0) else "장비"):
		fails += 1
		print("FAIL 승급 필요 칸 ", enw_a, " → ", _s.page_title.text)
	_s.game.enh[0] = enw_e
	_s._close_page()
	var sld: Array = []   # 닿기만 해서는 안 풀리고, 밀어야 풀림
	for sld_x in [0.0, 40.0, 200.0]:
		var sld_b := InputEventMouseButton.new()
		sld_b.pressed = true
		_s.sleep_layer.gui_input.emit(sld_b)
		var sld_m := InputEventMouseMotion.new()
		sld_m.position = Vector2(sld_x, 0)
		_s.sleep_layer.gui_input.emit(sld_m)
		sld.append(_s._sleeping())
	if sld != [true, true, false]:
		fails += 1
		print("FAIL 밀어서 해제 ", sld)
	_s.sleep_layer.visible = false
	_s._fps()
	if Engine.max_fps <= 0 or Engine.max_fps > 60:   # 0 이면 수직 동기화를 무시하는 PC 에서 초당 천 번씩 그림
		fails += 1
		print("FAIL 프레임 제한 ", Engine.max_fps)
	var fcb: Array = _s.find_children("*", "BaseButton", true, false).filter(func(q): return q.get_window() == root and q.focus_mode != Control.FOCUS_NONE)
	if not fcb.is_empty():   # 누른 단추가 골라진 채 남으면 Enter 에 소환이 다시 됨
		fails += 1
		print("FAIL Enter 에 다시 눌리는 단추 ", fcb.size(), " ", fcb[0].text)
	var mbk: Array = []   # 마우스 오른쪽·옆 단추: 화면을 닫고, 첫 화면에서는 그대로
	_s._open_page("장비")
	for mbb in [MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_RIGHT]:
		var mbe := InputEventMouseButton.new()
		mbe.button_index = mbb
		mbe.pressed = true
		mbe.position = Vector2(270, 300)
		Input.parse_input_event(mbe)
		Input.flush_buffered_events()
		mbk.append([_s.page_title.text, _s.page_area.visible])
	if mbk != [["장비", false], ["장비", false], ["장비", false]]:
		fails += 1
		print("FAIL 마우스 뒤로 가기 ", mbk)
	_s._open_page("설정")   # 퀘스트 줄은 어디를 눌러도 [이동]과 같음
	var qcp := [0]
	var qcf := func(): qcp[0] += 1
	_s.game.unlock_got = Tutorial.UNLOCKS.size()
	_s.quest_btn.visible = true
	_s.quest_btn.pressed.connect(qcf)
	var qce := InputEventMouseButton.new()
	qce.button_index = MOUSE_BUTTON_LEFT
	qce.pressed = true
	_s.quest_card.gui_input.emit(qce)
	_s.quest_btn.pressed.disconnect(qcf)
	if qcp[0] != 1:
		fails += 1
		print("FAIL 퀘스트 줄 누름 ", qcp)
	var slg: Array = []   # 10분 넘게 절전했다 풀면 얻은 것을 보상 창으로, 짧으면 없음
	for slm in [60.0, 3600.0]:
		_s._sleep_on()
		_s._sleep_start[0] -= slm
		_s.game.gems += 1234.0
		_s._go_back()
		var slw: Array = _s.get_children().filter(func(x): return x is Window and x.visible)
		slg.append(slw.size())
		for x in slw:
			x.hide()
			x.queue_free()
	_s.game.gems -= 2468.0
	if slg != [0, 1]:
		fails += 1
		print("FAIL 절전 보상 창: ", slg)
	_s._sleep_on()   # 환생한 밤에는 스테이지 대신 환생한 횟수. 잠깐 비운 방치 보상은 창 없이
	_s.game.loops += 1
	_s._sleep_text()
	var slr: String = _s.sleep_label.text
	_s.game.loops -= 1
	_s._go_back()
	_s.game.offline_span = [300.0, 36000.0]
	var slb: Array = [_s._offline_brief()]
	_s.game.offline_span = [3600.0, 36000.0]
	slb.append(_s._offline_brief())
	_s.game.idle_news = 0.0
	if not slr.begins_with("환생 +1") or slb != [true, false]:
		fails += 1
		print("FAIL 절전 환생 글, 짧은 방치 ", slr, slb)
	var pkt_g: PlayerGame = _s.game   # 상품 칸에 적힌 다이아·승급석·확정 카드가 실제로 들어오는 것과 같은지, 모든 상품
	var pkt := []
	var pkt_n := 0
	for pid: String in Packages.CATALOG:
		var pg := PlayerGame.new(5)
		_s.game = pg
		pg.day = 40
		pg.g = 6000
		pg.best = 6000
		pg.max_g = 6000
		pg.tier = 5
		if Packages.LIMITED.has(pid):
			Packages.trigger(pg, pid, "c31" if pid == "lim_hero" else "1")
		var chain: Array = []
		while Packages.prev(pid if chain.is_empty() else chain[0]) != "":
			chain.push_front(Packages.prev(pid if chain.is_empty() else chain[0]))
		for c in chain:
			Packages.purchase(pg, c)
		if Packages.LUCKY.has(pid) or not Packages.can_buy(pg, pid):
			continue
		var said := {}
		for it in _s._pkg_items(pid):
			var k: String = "card" if str(it[1]).begins_with("확정") else "gem" if str(it[0]).begins_with("gem") or (it[0] == "cur_gem" and not str(it[1]).begins_with("매일")) else str(it[0])
			said[k] = str(it[1]).trim_prefix("확정 ")
		var cards := func() -> int: return pg.holdings.reduce(func(n, h): return n + h.reduce(func(x, y): return x + int(y), 0), 0)
		var was := [pg.gems, pg.stones, cards.call()]
		Packages.purchase(pg, pid)
		pkt_n += 1
		var real := {"gem": NumFmt.korean(pg.gems - was[0]), "cur_stone": str(pg.stones - was[1]), "card": str(cards.call() - was[2])}
		for k in real:
			if said.get(k, "0") != real[k]:
				pkt.append([pid, k, said.get(k, "0"), real[k]])
	_s.game = pkt_g
	if not pkt.is_empty() or pkt_n < 60:
		fails += 1
		print("FAIL 상품 구성: ", pkt_n, " ", pkt)
	var asl_w := ConfirmationDialog.new()
	_s.add_child(asl_w)
	asl_w.popup(Rect2i(100, 200, 300, 200))
	_s._touch_ms = Time.get_ticks_msec() - 301000
	_s._sleep_tick()
	asl += [_s._sleeping(), asl_w.position.x < -1000 and asl_w.visible]   # 창은 치워 두었다가
	_s._go_back()
	asl += [_s._sleeping(), asl_w.position.x == 100 and asl_w.exclusive]   # 깨면 제자리
	asl_w.hide()
	asl_w.queue_free()
	_s.view_opt["sleep"] = asl_was
	_s.ending_layer = asl_end
	if asl != [false, true, true, true, false, true]:
		fails += 1
		print("FAIL 자동 절전 ", asl)
	var bvd = _s.battle_view   # 같은 자리에 뜬 피해 숫자끼리 겹치지 않음
	bvd._floats.clear()
	var drs: Array = []
	if bvd.has_method("_add_dmg"):
		for dk in range(3):
			bvd._add_dmg("402aj", Vector2(300, 300), Color.WHITE, 24 + 8 * dk)
		drs = bvd._floats.map(func(q): return bvd._dmg_rect(q[0], q[4], q[2]))
	if drs.size() != 3 or drs[0].intersects(drs[1]) or drs[1].intersects(drs[2]) or drs[0].intersects(drs[2]):
		fails += 1
		print("FAIL 피해 숫자 겹침 ", drs)
	bvd._floats.clear()
	_s._open_page("장비")   # 크게 펼친 채 절전했다 깨면 보던 그대로, 자는 동안은 메뉴도 안 그림
	var sbg: bool = _s.page_big
	_s.page_big = true
	_s._layout_page(true)
	_s._sleep_on()
	var slp := [_s.page_area.is_visible_in_tree(), _s.battle_view.is_visible_in_tree()]
	_s.sleep_layer.visible = false
	slp.append_array([_s.page_area.is_visible_in_tree(), _s.battle_view.is_visible_in_tree()])
	if slp != [false, false, true, false]:
		fails += 1
		print("FAIL 절전 뒤 배치 ", slp)
	_s.page_big = sbg
	_s._close_page()
	_s._lost = {}   # 못 이기는 탑: 처음에는 모자란 만큼 남기고 지고, 그대로면 바로 할 일로
	var tl_n := [0]
	_s._tower_lose("무한의 탑", 10, 7, 0.25, func(): tl_n[0] += 1)
	_s.battle_view._ct["t"] = BattleView.CT_T - 0.01
	var tl_a: Array = [_s.battle_view._ct["win"], snappedf(_s.battle_view._ct_prog(), 0.01), tl_n[0]]
	_s.battle_view._ct_step(0.02)
	_s._tower_lose("무한의 탑", 10, 7, 0.25, func(): tl_n[0] += 1)
	if tl_a != [false, 0.25, 0] or tl_n[0] != 2 or _s.battle_view.in_contest():
		fails += 1
		print("FAIL 탑에서 지는 장면 ", tl_a, tl_n)
	_s.battle_view.contest(1, [1], "검사", 0, 5, "마리", "승리")   # 던전 전투 중 뒤로 가기는 결과로
	_s.ending_layer = null
	_s._go_back()
	_s.ending_layer = asl_end
	if _s.get_children().any(func(x): return x is ConfirmationDialog and x.visible and x.title == "게임 종료") or _s.battle_view._ct["t"] < BattleView.CT_T:
		fails += 1
		print("FAIL 전투 중 뒤로 가기")
	_s.battle_view._ct = {}
	var bvt: Control = _s.battle_view   # 흔들려 왼쪽으로 밀려도 배경이 꺼지지 않게 / 승리 띠는 보스가 쓰러질 때
	if bvt._bg_ci.size != bvt.size:
		fails += 1
		print("FAIL 전투 배경 크기 ", bvt._bg_ci.size, " ", bvt.size)
	var bvt_i: Dictionary = bvt.info
	var bvt_g: int = bvt._last_g
	var bvt_d := {"g": 500, "boss": true, "boss_kind": "구역 보스", "boss_gem": 500.0}
	bvt.info = bvt_d
	bvt._last_g = 500
	bvt._slain = false
	bvt._win_t = 0.0
	bvt.update_state(bvt_d.merged({"boss_dmg": 1.0}))
	if bvt._win_t <= 0.0 or bvt._win_gem != 500.0:
		fails += 1
		print("FAIL 승리 띠가 보스가 쓰러질 때 뜨지 않음")
	bvt._win_t = 0.0
	bvt._slain = false
	bvt._chest = []
	bvt._last_g = bvt_g
	bvt.info = bvt_i
	_s._open_page("도전")   # 영어에서도 원정·탑 단추가 오른쪽에서 잘리지 않게
	_s._refresh()
	for ctk in ["raid", "tower", "hero", "exp"]:
		var ctw: float = _s.ct[ctk]["root"].get_combined_minimum_size().x
		if ctw > 670.0:
			fails += 1
			print("FAIL 도전 화면 폭 ", ctk, " ", ctw)
	_s._close_page()
	var stw := 0.0   # 상점 분류 탭이 화면 폭 안에
	for stb in _s.shop_tab_btns:
		stw += stb.get_combined_minimum_size().x + 2.0
	if stw > 698.0:
		fails += 1
		print("FAIL shop tabs width ", stw)
	for hcc in _s.comp_ui["cells"]:   # 못 얻은 영웅은 가진 영웅 뒤에
		if Companions.owned(_s.game, hcc[1]) and hcc[0].get_parent() != hcc[2]:
			fails += 1
			print("FAIL owned hero place ", hcc[1])
	var bxg := PlayerGame.new(1)   # 빙고 다섯 줄 상자가 줄 보상에 섞이지 않고 따로 보임
	bxg.day = 15
	bxg.weekly["bingocells"] = range(20)
	var bxo = _s.game
	_s.game = bxg
	_s._bingo()
	for bxr in _s.find_children("*", "GridContainer", true, false).filter(func(q): return q.get_child_count() == 25 and q.is_visible_in_tree()):
		var bxp := get_processed_tweens()
		bxr.get_child(20).pressed.emit()
		for bxq in get_processed_tweens().filter(func(q): return not bxp.has(q)):   # 0.6초 뒤에 뜨는 보상 창을 앞당김
			bxq.custom_step(0.7)
	var bxt := []   # 떠 있는 창의 글만 (화면 전체를 보면 다른 곳의 같은 숫자로 통과함)
	for bxw in _s.find_children("*", "AcceptDialog", true, false).filter(func(q): return q.visible):
		bxt.append_array(bxw.find_children("*", "Label", true, false).map(func(q): return q.text))
	if not (bxt.has("완주") and bxt.has("16") and bxt.has("2000") and not bxt.has("1200")):
		fails += 1
		print("FAIL 완주 상자 ", bxg.gems, bxt)
	for bxd in _s.find_children("*", "AcceptDialog", true, false):
		if bxd.visible:
			bxd.hide()
	_s.game = bxo
	_s._refresh()
	_s._refresh()
	var hbg := PlayerGame.new(1)   # 시즌 패스의 [모두 받기]가 시즌 보너스도 받음
	hbg.season_banked = 600
	var hbo = _s.game
	_s.game = hbg
	_s._claim_all_season()
	if hbg.hero_count != 1:
		fails += 1
		print("FAIL 시즌 보너스 모두 받기")
	_s.game = hbo
	_s._refresh()
	var pmg := PlayerGame.new(1)   # 승급석이 충분하고 스테이지만 모자라면 입장권·"내일 다시"가 아니라 꺼진 [승급]
	pmg.max_g = 600
	pmg.best = 600
	pmg.stones = 1000.0
	pmg.promote()
	pmg.dungeon_runs = 1
	var pmo = _s.game
	_s.game = pmg
	_s._refresh()
	if _s.grow_dg_btn.text != "승급 2단" or not _s.grow_dg_btn.disabled:
		fails += 1
		print("FAIL 승급 버튼 ", _s.grow_dg_btn.text)
	_s.game = pmo
	_s._refresh()
	if UiTheme.make().get_stylebox("fill", "ProgressBar").get_minimum_size().x > 0.0:   # 조금만 차도 여백만큼 많이 차 보이던 막대
		fails += 1
		print("FAIL 막대 채움에 좌우 여백")
	var sdk := ["다음 승급", "28일 뒤", "내일", "3일 뒤"]   # 다음 입고는 가장 빠른 때부터
	sdk.sort_custom(func(x, y): return _s._soon_day(x) < _s._soon_day(y))
	if sdk != ["내일", "3일 뒤", "28일 뒤", "다음 승급"]:
		fails += 1
		print("FAIL restock order ", sdk)
	_s._open_page("도전")
	var cc_was: Array = _s.ct_cast   # 영웅 콘텐츠에서 맞춘 인연과 약점이 피해 숫자에 붙음
	for hc in [["영웅의 탑", 4], ["레이드", HeroParty.RAID_TEAM]]:
		_s.ct_cast = [hc[0], Companions.BONDS[0][1], hc[1]]
		_s.battle_view.contest(7, ["boss_1"], hc[0], 0, 1, "층", "")
		_s.battle_view._ct["waves"] = 1
		_s._refresh()
		var tags: Array = _s.battle_view.info["team"].filter(func(t): return not t[2]).map(func(t): return t[6])
		var want: Array = Companions.BONDS[0][1].map(func(id): return "인연" if hc[1] == 4 else "약점" if Companions.role_i(id) == HeroParty.weak(_s.game) else Companions.trait_i(id, 0, "") if HeroParty.fits(_s.game, id) else "")
		want.reverse()
		if tags != want or _s.battle_view.info["dash"]:
			fails += 1
			print("FAIL contest tags ", tags, " ", want)
		_s.battle_view._ct = {}
		_s.battle_view.contest_done.emit()
	_s.ct_cast = cc_was
	var bvq = _s.battle_view   # 함께 쓴 스킬은 하나씩 차례로 나옴
	bvq._cfx.clear()
	for qi2 in range(6):
		bvq.comp_fx("딜러", null, "스킬%d" % qi2)
	if bvq._cfx.size() != 5 or bvq._cfx[0][3] != 0.0 or absf(bvq._cfx[4][3] + 4.0 * BattleView.CFX_GAP) > 0.01:
		fails += 1
		print("FAIL skill queue ", bvq._cfx.map(func(c): return c[3]))
	bvq._cfx.clear()
	_s.battle_view.contest(9, ["raid_boss_1"], "", 0, 1, "", "")
	var hid: bool = not _s.page_area.visible
	_s.battle_view._bin = 1.0   # 뒤 사냥이 보스에 닿아도 싸우던 적이 다시 등장하지 않음
	_s.battle_view.info = {"g": 49, "boss": false}
	_s.battle_view.update_state({"g": 50, "boss": true})
	if _s.battle_view._bin < 1.0:
		fails += 1
		print("FAIL contest boss re-entry")
	_s.battle_view._ct = {}
	_s.battle_view.contest_done.emit()
	var bvk = _s.battle_view   # 체력이 다한 보스는 스테이지가 넘어가기를 기다리지 않고 바로, 한 번만 쓰러짐
	bvk._last_g = 50
	bvk._bdie = 0.0
	bvk.info = {"g": 50, "boss": true, "boss_dmg": 0.9}
	bvk._b_pic = UiTheme.sprite("boss_1")
	bvk.update_state({"g": 50, "boss": true, "boss_dmg": 1.0})
	var bk1: bool = bvk._slain and bvk._bdie > 0.0
	bvk._bdie = 0.0
	bvk.update_state({"g": 51, "boss": false})
	if not bk1 or bvk._slain or bvk._bdie > 0.0:
		fails += 1
		print("FAIL 보스가 바로 쓰러지지 않음")
	if not hid or not _s.page_area.visible or _s.page_title.text != "도전":
		fails += 1
		print("FAIL contest page")


func _check_opts() -> void:
	var g = _s.game
	var kept := [g.opts[0], g.runes, _s.page_big]
	var lv0: Array = g.enh[0].duplicate()
	g.enh[0][2] = 10   # 세 칸 모두 열림
	g.runes = 5000.0
	for big in [false, true]:
		for tier in [0, 2]:
			g.opts[0] = [[0, tier], [0, tier], [3, tier]]
			_s.page_big = big
			_s.opt_xlbl[0].text = ""   # 안 보이는 탭도 다시 그리게
			_s._refresh_options()
			_s._refresh_stage()
			var w: float = (_s.opt_rows[0][1] as Control).get_combined_minimum_size().x
			if w > 640.0:
				fails += 1
				print("FAIL option row ", big, " ", tier, " ", w)
	g.opts[0] = kept[0]
	g.runes = kept[1]
	g.enh[0] = lv0
	_s.page_big = kept[2]
	_s.opt_xlbl[0].text = ""
	_s._refresh_options()
	_s._refresh_stage()
