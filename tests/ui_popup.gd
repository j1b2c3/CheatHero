extends SceneTree


class ErrLog extends Logger:
	var n := 0
	func _log_error(_fn: String, _file: String, _line: int, code: String, why: String, _ed: bool, type: int, _bt: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			n += 1
			if n <= 3:
				print("FAIL 엔진 오류: %s %s" % [code, why])


var _err := ErrLog.new()
# 팝업 창 점검: 창마다 열어 화면(720x1280) 안에 들어오는지 확인
# 실행: godot --headless --path . --script tests/ui_popup.gd
var _s: Node
var _f := 0
var _i := 0
var _bad := 0
var _q: Array = []


func _initialize() -> void:
	OS.add_logger(_err)
	_s = load("res://scenes/game.tscn").instantiate()
	root.add_child(_s)
	root.size = Vector2i(720, 1280)


func _clear() -> void:
	for w in root.find_children("*", "Window", true, false):
		if w.visible:
			w.hide()


func _build() -> void:
	var g: PlayerGame = _s.game
	_s.summon_cut = false   # 새 영웅 등장 장면은 건너뜀
	g.gems = maxf(g.gems, 1e6)
	g.offline_span = [7200.0, 28800.0]
	g.offline_gold = 1.2e6
	g.offline_msg = "2시간 방치"
	g.offline_gems = 800.0   # 보상이 네 종류일 때 (골드·다이아·조각·재료)
	g.offline_items = [18.0, 40.0, 0.0]
	_s.game.comp["c46"] = [1]   # 교체 창은 가진 영웅으로만 열림
	for pc in ["c01", "c02", "c03"]:   # 교체 창은 편성이 꽉 찼을 때만 열림. 새 저장에서도 같은 조건이 되게
		if not _s.game.comp.has(pc):
			_s.game.comp[pc] = [1]
	_s.game.comp_party = ["c01", "c02", "c03"]
	_q = [["접속 보상", func(): _s._offline_popup()], ["룰렛", func(): _s._wheel()], ["확률", func(): _s._odds_popup()], ["찜", func(): _s._wish_popup()], ["유물 찜", func(): _s._wish_popup(4)], ["영웅의 탑", func(): _s._hero_popup("tower")], ["레이드 편성", func(): _s._hero_popup("raid")], ["영웅 초기화", func(): Companions._s(_s.game, Companions.party(_s.game)[0], Companions.LV, 5); _s._ask_reset(Companions.party(_s.game)[0], func(): pass)], ["영웅 교체", func(): _s._comp_swap("c46", func(): pass)], ["주사위", func(): _s._dice()], ["빙고", func(): _s._bingo()], ["이름", func(): _s._rename()],
		["강해지는 방법", func(): _s._grow_guide()], ["출석", func(): _s._attend_popup()], ["잠에서 깸", func(): _s._attend_wait = true; _s._ready_done = true; _s._seen_unix -= 8 * 3600.0; _s._process(0.0); _s._ready_done = false; _s._attend_wait = false], ["우편", func(): _s._mail_popup()], ["빠른 사냥", func(): _s._qh_popup()],
		["영웅", func(): _s._comp_detail(Companions.all[5]["id"])], ["도감", func(): _s._codex_detail(Codex.items[3]["id"])], ["코스튬", func(): _s._ask_costume(Companions.all[5]["id"], func(): pass)],
		["소환 장비", func(): _s._show_summon(g.summon(0, 100))], ["소환 영웅", func(): _s._show_summon(g.summon(2, 100))],
		["소환 첫날", func(): g.set_meta("lp", g.loops); g.loops = 0; g.gems = 1e6; _s._show_summon(g.summon(0, 10))],
		["월드 개방", func(): _s._world_reveal(3)], ["월드 도감", func(): _s._world_view(1)], ["패키지", func(): _s._menu_packages()]] + Packages.MENU_PKG.keys().map(func(k): return ["%s 패키지" % k, func(): _s.page_title.text = k; _s._menu_packages()]) + [["VIP", func(): _s._vip_popup()], ["결제", func(): _s._buy_package("daily")],
		["구매 완료", func(): _s._reward_popup("일일 패키지", 300.0, 5.0e6, 20, "daily")], ["캐릭터 정보", func(): _s._show_cp_detail()],
		["보상", func(): _s._gain_popup("소탕 완료", _s._purse().filter(func(x): return x.size() < 3))], ["환생", func(): g.record_start = 0; _s._prestige_popup()],
		["전투 뒤 보상", func(): _s._claim("레이드 보상", func(): g.gems += 100.0, func(): _s.battle_view.contest(9, ["raid_boss_0"], "레이드", 0, 3, "단계", "3단계")); _s.battle_view._ct["t"] = 99.0],
		["소환 모두", func(): _s._show_summon_all(PlayerGame.SYS.map(func(y): return g.summon(y, 100)))], ["소환 기록", func(): _s._pull_log_popup()], ["소환 확인", func(): _s._ask_spend("영웅 소환", 1000, func(): pass, [[["cur_gem"], 90000.0]] + [2, 0, 3, 4].map(func(k): return [["tk_%d" % k], 1234]))], ["칭호", func(): _s._title_popup()], ["라이선스", func(): _s._license_popup()],   # 한 번도 열어 보지 않던 창들
		["특성 재배치", func(): _s._respec_popup()], ["특성 초기화", func(): _s._step_reset_popup()], ["기기 이전", func(): _s._move_in(g.to_code())], ["게임 종료", func(): _s._open_page("상점"); range(2).map(func(_k): _s._go_back())], ["시즌 패스 결제", func(): _s._pass_checkout(true)], ["성장 패스 결제", func(): g.tier = maxi(g.tier, 5); g.growth_bought = {}; _s._buy_all_growth()], ["골드 상자 결제", func(): _s._buy_gold_box()]]   # 전투 장면이 끝나면 보상 창이 뜨는지


var _late := 0
var _late_ok := false


func _process(_dt: float) -> bool:
	_f += 1
	if _f == 1:
		_s._ready_done = false   # 실제 세이브를 건드리지 않음
		for z in [Vector2i(1920, 1080), Vector2i(720, 1280)]:   # 넓은 창에서도 게임은 720 폭으로 가운데, 세로 창은 그대로 (창 없는 실행은 크기 신호가 안 와서 직접 부름)
			root.size = z
			_s._wide_fit()
			var vw := root.get_visible_rect().size.x
			if absf(_s.size.x - 720.0) > 1.0 or absf(_s.position.x - (vw - 720.0) / 2.0) > 1.0 or _s.side_bg.visible != (z.x > z.y):
				_bad += 1
				print("FAIL 넓은 창 %s: 폭 %s 자리 %s 화면 %s" % [z, _s.size.x, _s.position.x, vw])
	if _f == 4:   # 미리 읽기를 끝까지 돌리면 월드 배경 열 장과 영웅 얼굴이 모두 준비됨
		for wi in range(3000):
			_s._warm()
			if _s._warm_n > Formulas.WORLDS + 1 + Companions.all.size():
				break
			if _s._warm_n <= Formulas.WORLDS:
				OS.delay_msec(1)
		var lack: Array = Companions.all.filter(func(c): return Companions.face(_s.game, c["id"]).begins_with("res://assets/art/") and not UiTheme._icons.has("%s@150" % Companions.face(_s.game, c["id"])))
		if _s._warm_keep.size() != Formulas.WORLDS or _s._warm_keep.has(null) or not lack.is_empty():
			_bad += 1
			print("FAIL 미리 읽기: 배경 %d 얼굴 빠짐 %d" % [_s._warm_keep.size(), lack.size()])
	if _f == 5:   # 월드 소개는 처음 간 월드에서만 (환생 뒤 다시 지날 때는 안 뜸)
		var bv = BattleView.new()
		var shown := []
		for top in [2, 1]:
			bv._last_g = 5000
			bv.info = {"world": 1, "top_world": top}
			bv._world_t = 0.0
			bv.update_state({"g": 5001, "world": 2, "top_world": 2})
			shown.append(bv._world_t > 0.0)
		bv.free()
		if shown != [false, true]:
			_bad += 1
			print("FAIL 월드 소개: ", shown)
	if _f == 4:   # 연속 소환: 낮은 등급이면 [멈춤]과 함께 이어지고, SSR 이 나오거나 [멈춤]을 누르면 끝
		var cut0: bool = _s.summon_cut
		var gem0: float = _s.game.gems
		_s.summon_cut = false
		_s.game.gems = 1e5
		var saw := []
		for hi in [false, true]:
			var got := []
			got.resize(Formulas.GRADE_COUNT)
			got.fill(0)
			got[range(Formulas.GRADE_COUNT).filter(func(k): return Codex.rarity_of_grade(k) == 3)[0] if hi else 0] = 10
			_s._chain = true
			_s._codex_summon_popup({"system": 0, "n": 10, "got": got})
			var w: AcceptDialog = _s.get_children().filter(func(x): return x is AcceptDialog and x.visible)[-1]
			saw.append([w.ok_button_text, _s._chain])
			w.confirmed.emit()
			saw.append(_s._chain)
			w.hide()
		_s.summon_cut = cut0
		_s.game.gems = gem0
		if saw != [["멈춤", true], false, ["확인", false], false]:
			_bad += 1
			print("FAIL 연속 소환: ", saw)
	if _f == 4:   # 단추를 누른 뒤에는 2초 안에 저장
		_s._autosave = 0.0
		_s._refresh()
		if _s._autosave < 58.0:
			_bad += 1
			print("FAIL 누른 뒤 저장 예약: ", _s._autosave)
	if _f == 5:   # 방치 보상을 받은 뒤 출석과 패키지 창이 겹치지 않고 출석부터 하나씩
		var ao: Array = [_s.game.loops, _s.game.attend_day, _s._offer_ms]
		_s.game.loops = 1
		_s.game.attend_day = 0
		_s._offer_ms = -999999
		_s._modal_ms = -999999
		_s._attend_wait = true
		_s._ready_done = true
		var aw: Array = []
		_s.battle_view._world_t = 1.0   # 환생 · 새 월드 연출 중에는 기다림
		_s._check_offers(_s.game)
		if _s._modal_open() or not _s._attend_wait:
			_bad += 1
			print("FAIL 연출 중 자동 창")
		_s.battle_view._world_t = 0.0
		_s._refresh()   # 단추를 누른 뒤의 갱신에서는 저절로 뜨는 창을 열지 않음
		if _s._modal_open():
			_bad += 1
			print("FAIL 누른 뒤 갱신에서 자동 창")
		for k in range(2):
			_s._check_offers(_s.game)
			aw.append(_s.get_children().filter(func(x): return x is Window and x.visible).map(func(x): return x.title.left(5)))
		if not _s._enh_wait:
			_bad += 1
			print("FAIL 방치 보상 뒤 강화 화면 차례")
		_s._ready_done = false
		if aw != [["출석 보상"], ["출석 보상"]] or _s._attend_wait:
			_bad += 1
			print("FAIL 접속 창 차례: ", aw)
		for x in _s.get_children():
			if x is Window:
				x.hide()
				x.queue_free()
		var nb: Array = [_s.game.day, _s.game.quest_idx, _s.game.best, _s.game.pkg_buys, _s.game.daily, _s._enh_wait, _s.game.inbox]   # 첫날 첫 보스 뒤: 신규 패키지 창을 한 번만
		_s.game.day = 1
		_s.game.quest_idx = 2
		_s.game.inbox = []
		_s.game.best = 100
		_s.game.pkg_buys = {}
		_s.game.daily = nb[4].duplicate(true)
		_s.game.daily.erase("offer_off")
		_s.game.daily.erase("offer_pkg_newbie")
		_s._enh_wait = false
		_s._ready_done = true
		_s._modal_ms = -999999
		_s._offer_ms = -999999
		_s._press_ms = Time.get_ticks_msec() - 2000
		_s._check_offers(_s.game)
		if not _s._modal_open() or not _s.game.daily.has("offer_pkg_newbie") or _s.game.daily.get("offer_n", 0) != nb[4].get("offer_n", 0):
			_bad += 1
			print("FAIL 첫 구매 창")
		for x in _s.get_children():
			if x is Window:
				x.hide()
				x.queue_free()
		_s._ready_done = false
		_s.game.day = nb[0]
		_s.game.quest_idx = nb[1]
		_s.game.best = nb[2]
		_s.game.pkg_buys = nb[3]
		_s.game.daily = nb[4]
		_s._enh_wait = nb[5]
		_s.game.inbox = nb[6]
		_s._open_enhance()   # 저절로 연 강화 화면에서는 손이 [모두 강화]를
		_s._enh_led = true
		var led_h: Button = _s._hand_target()
		if (led_h == _s.enh_all[0]) != Enhance.any_all(_s.game, 0):
			_bad += 1
			print("FAIL 강화 화면 손 ", led_h)
		_s._close_page()
		_s._enh_led = false
		_s._open_page("상점")
		_s._ready_done = true
		_s._modal_ms = -9999
		_s._press_ms = -9999
		_s._check_offers(_s.game)
		if _s._enh_wait:
			_bad += 1
			print("FAIL 스스로 메뉴를 열면 강화 화면으로 안 데려감")
		_s._close_page()
		_s._enh_wait = false
		_s._ready_done = false
		var ibx: Array = _s.game.inbox   # 쉬고 온 사람: 출석 다음, 패키지보다 먼저 복귀 선물 우편을 한 번
		_s.game.inbox = [["복귀 선물", "", 3000.0, 0.0]]
		_s._ready_done = true
		_s._modal_ms = -999999
		_s._check_offers(_s.game)
		var bw: Array = _s.get_children().filter(func(x): return x is Window and x.visible).map(func(x): return x.title)
		_s._ready_done = false
		if bw != ["우편"] or not _s._back_shown:
			_bad += 1
			print("FAIL 복귀 우편: ", bw)
		for x in _s.get_children():
			if x is Window:
				x.hide()
		_s.game.inbox = ibx
		var dly: Dictionary = _s.game.daily.duplicate()   # 패키지 창: 상품마다 하루 한 번, [오늘 그만 보기] 뒤에는 없음
		var seen_of: Array = []
		var omg: int = _s.game.max_g
		_s.game.max_g = Formulas.STAGES + 1   # 신규 영웅 패키지가 뜨는 때
		for k in range(12):
			if k == 11:   # 다시 다 뜰 수 있게 하고 그만 보기만 켬
				_s.game.daily = dly.duplicate()
				_s.game.daily["offer_off"] = 1
			_s._ready_done = true
			_s._modal_ms = -999999
			_s._offer_ms = -999999
			_s._press_ms = Time.get_ticks_msec() - 2000
			var kn: Array = _s.game.daily.keys()
			_s._check_offers(_s.game)
			_s._ready_done = false
			var ows: Array = _s.get_children().filter(func(x): return x is Window and x.visible)
			var nk: Array = _s.game.daily.keys().filter(func(q): return not kn.has(q))
			if k == 11 and not ows.is_empty() or not ows.is_empty() and nk.is_empty():
				_bad += 1
				print("FAIL 패키지 창 되풀이 ", k)
			seen_of.append(ows.size())
			for x in ows:
				x.hide()
		if seen_of[0] != 1 or seen_of[10] != 0:
			_bad += 1
			print("FAIL 패키지 창 하루 한 번 ", seen_of)
		_s.game.daily = dly
		_s.game.max_g = omg
		var ad_own: bool = _s.game.owned["ad_remove"]   # 가짜 광고: 다 본 뒤 X 를 눌러야 보상, 사면 보던 것도 끝나고 다시 안 나옴
		var ad_n := [0]
		var ad_of := func(): return _s.get_children().filter(func(q): return q.has_meta("t0") and q.has_meta("cut") and not q.is_queued_for_deletion())
		_s.game.owned["ad_remove"] = false
		_s._ad(func(): ad_n[0] += 1)
		var adc: Control = ad_of.call()[0]
		var ad_got := [ad_n[0], adc.get_node("x").disabled]
		adc.set_meta("t0", Time.get_ticks_msec() - 6000)
		process_frame.emit()
		ad_got.append(adc.get_node("x").disabled)
		adc.get_node("x").pressed.emit()
		ad_got.append_array([ad_n[0], ad_of.call().size()])
		_s._ad(func(): ad_n[0] += 1)
		_s.game.owned["ad_remove"] = true
		process_frame.emit()
		ad_got.append_array([ad_n[0], ad_of.call().size()])
		_s._ad(func(): ad_n[0] += 1)
		ad_got.append_array([ad_n[0], ad_of.call().size()])
		_s.game.owned["ad_remove"] = ad_own
		if ad_got != [0, true, false, 1, 0, 2, 0, 3, 0]:
			_bad += 1
			print("FAIL 가짜 광고 ", ad_got)
		_s.game.loops = ao[0]
		_s.game.attend_day = ao[1]
		_s._offer_ms = ao[2]
	if _f == 6:   # 소환 결과 칸의 막대: 겹친 카드마다 하나씩 차고, 다 찬 칸부터 ▲
		_s.summon_cut = true   # 새로 얻은 유물: SSR 은 등장 장면, N 은 없음
		for q in [["r34", 1], ["r01", 0]]:
			_s._new_cuts([{"system": 4, "new_items": [q[0]]}])
			var cuts := _s.get_children().filter(func(x): return x.has_meta("cut"))
			if cuts.size() != q[1]:
				_bad += 1
				print("FAIL 등장 장면 %s: %d" % [q[0], cuts.size()])
			for x in cuts:
				x.free()
		_s.game.comp_shard["c26"] = 8   # 100회 결과: 통째로 나온 SR, 아직 없는 SR 의 남은 조각, 가진 SR 의 조각
		var had: Dictionary = _s.game.comp.duplicate(true)
		_s.game.comp.erase("c26")
		for h in ["c20", "c21"]:
			_s.game.comp[h] = [3, 0, 0, 0, 0, 0, 0, 0]
		_s.summon_cut = false
		_s._codex_summon_popup({"system": 2, "n": 100.0, "got": [90.0, 5.0, 4.0], "gain": {"c20": 1.0, "c21": 2.0, "c26": 1.0}, "shard": {"c20": 2.0, "c21": 12.0, "c26": 2.0}, "full": {"c21": 1}, "new_items": []})
		var rd: Window = _s.get_children().filter(func(x): return x is AcceptDialog and x.title.contains("100")).back()
		var rt: Array = rd.find_children("tag", "Label", true, false).map(func(x): return x.text)
		var ht := "영웅" if Lang.now == "ko" else "Hero"
		if rt != [ht, "조각 2", "8/10"] and rt != [ht, "8/10", "조각 2"]:
			_bad += 1
			print("FAIL 소환 결과 딱지: ", rt)
		rd.hide()
		_s.summon_cut = true
		var acts := []   # 산 자리에서 다음 단계와 결제 보상까지
		_s._gain_popup("구매", [[["cur_gem"], 1.0]], true, [["모두 받기", func(): acts.append(1)], ["다음", func(): acts.append(2)]])
		var gw: Window = _s._top_win()
		var gb2: Array = gw.find_children("*", "Button", true, false).filter(func(b): return b.text == "다음" and b.is_visible_in_tree())
		if gb2.size() == 1:
			gb2[0].pressed.emit()
		(func():
			if acts != [2] or is_instance_valid(gw) and gw.visible:
				_bad += 1
				print("FAIL 구매 띠에서 이어 사기: ", gb2.size(), acts)).call_deferred()
		_s.game.comp = had
		_s.game.comp_shard.erase("c26")
		var cid: String = Codex.list(0)[0]["id"]
		var old: Dictionary = _s.game.codex.duplicate(true)
		_s.game.codex[cid] = [4, 2, 0]   # 4장(조각 3), 2단계 → 다음 강화에 2조각
		var bars := []
		for later in [2.0, 1.0, 0.0]:
			var gb := Button.new()
			_s._tile(gb, Vector2(96, 96), 40)
			_s._got_state(gb, false, cid, "", later)
			bars.append([(gb.get_node("bar") as ProgressBar).value, gb.get_node("up").visible])
			gb.free()
		var sv := VBoxContainer.new()   # 결과 창의 [별 강화]: 누르면 강화할 것이 남지 않음
		_s.add_child(sv)
		_s._star_btn(sv, [0], [])
		var sb: Button = sv.get_child(0)
		sb.pressed.emit()
		if Codex.can_up(_s.game, cid) or int(_s.game.codex[cid][1]) != 3 or not sb.disabled:
			_bad += 1
			print("FAIL 결과 창 별 강화: ", _s.game.codex[cid], sb.text)
		sv.free()
		_s.game.codex = old
		if bars != [[0.5, false], [1.0, true], [1.0, true]]:
			_bad += 1
			print("FAIL 소환 결과 막대: ", bars)
	if _f == 6:
		_build()
	if _f < 10:
		_clear()
		return false
	var t := (_f - 10) % 8
	if t == 0:
		_late_ok = _late_ok or _late > 0 and _s.get_children().any(func(x): return x is Window and x.visible and x.find_children("*", "Label", true, false).any(func(l): return l.text == "소탕"))
		_clear()
		if _i >= _q.size():
			if _late == 0:   # 다른 창이 떠 있을 때 자정이 지나면 그 창을 닫은 뒤 소탕 보상 창이 뜸
				_late = Time.get_ticks_msec()
				_s._title_popup()
				_s._day_later(1)
				var lw := _s.get_children().filter(func(x): return x is Window and x.visible)
				if lw.size() != 1:
					_bad += 1
					print("FAIL 자정 보상: 떠 있는 창 위에 겹침 ", lw.size())
				return false   # 다음 차례의 _clear 가 창을 닫음
			if not _s._modal_open() and not _late_ok:
				if Time.get_ticks_msec() - _late < 3000:
					return false
				_bad += 1
				print("FAIL 자정 보상: 창을 닫아도 안 뜸")
			_bad += _err.n
			print("ui_popup: %d popups, %d fail" % [_q.size(), _bad])
			quit(1 if _bad > 0 else 0)
	elif t == 1 and _i < _q.size():
		var left := root.find_children("*", "AcceptDialog", true, false).filter(func(x): return not x.visible)
		if not left.is_empty():
			_bad += 1
			print("FAIL %s 앞: 닫은 창이 남음 %s" % [_q[_i][0], left.map(func(x): return x.title)])
		_q[_i][1].call()
	elif t == 7 and _i < _q.size():
		var shown := 0
		for w: Window in root.find_children("*", "Window", true, false):
			if w.visible:
				shown += 1
				var ttw: float = w.get_theme_font("title_font").get_string_size(w.title, HORIZONTAL_ALIGNMENT_LEFT, -1, w.get_theme_font_size("title_font_size")).x   # 제목이 크게 나오고 닫기 X 와 겹치지 않는지
				if w is AcceptDialog and not w.borderless and (w.get_theme_font_size("title_font_size") < 22 or ttw > w.size.x - 100.0):
					_bad += 1
					print("FAIL %s: 제목 '%s' 크기 %d 폭 %d / 창 %d" % [_q[_i][0], w.title, w.get_theme_font_size("title_font_size"), ttw, w.size.x])
				if w is AcceptDialog and not w.has_meta("warn") and not (w.ok_button_text in ["닫기", "나중에"]) and not w.find_children("*", "Button", true, false).any(func(b): return b.get_meta("hl", false)) and not w.get_ok_button().get_meta("hl", false) and not w.get_ok_button().get_parent().get_children().any(func(b): return b.get_meta("hl", false)):   # 눌러야 할 버튼이 금색인지
					_bad += 1
					print("FAIL %s: 강조 버튼 없음" % _q[_i][0])
				if w is AcceptDialog and w.ok_button_text == "닫기" and w.get_ok_button().is_visible_in_tree():
					_bad += 1
					print("FAIL %s: X 와 닫기가 함께 있음" % _q[_i][0])
				if w.size.x > 720 or w.size.y > (1280 if w.borderless else 1240):   # 제목 줄 40 만큼 여유
					_bad += 1
					print("FAIL %s: 창 %s 이 화면보다 큼" % [_q[_i][0], w.size])
		if _q[_i][0] == "소환 첫날":   # 첫 환생 전에는 [다시 소환]이 아니라 [확인]이 금색 (첫 다이아를 한 종류에 다 쓰지 않게)
			_s.game.loops = _s.game.get_meta("lp")
			var fd: Array = _s.get_children().filter(func(x): return x is AcceptDialog and x.visible)
			if fd.is_empty() or not fd[-1].get_ok_button().get_meta("hl", false):
				_bad += 1
				print("FAIL 첫날 소환 금색")
		if _q[_i][0] == "보상":   # 화면을 다 덮고, 누르면 닫히는지 (창 없는 실행은 입력이 팝업에 안 가서 신호로)
			var gw: Window = root.find_children("*", "AcceptDialog", true, false).filter(func(x): return x.visible)[-1]
			OS.delay_msec(260)
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = true
			ev.position = Vector2(360, 1270)
			var full: bool = Rect2i(gw.position, gw.size).encloses(Rect2i(0, 0, 720, 1280))
			gw.window_input.emit(ev)
			if not full or not gw.is_queued_for_deletion():
				_bad += 1
				print("FAIL 보상: 화면을 안 덮거나 눌러도 안 닫힘 ", gw.position, gw.size)
		if shown == 0:
			_bad += 1
			print("FAIL %s: 창이 안 뜸" % _q[_i][0])
		_i += 1
	return false
