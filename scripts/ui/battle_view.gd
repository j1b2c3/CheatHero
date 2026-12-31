# 임시 도형 전투 화면 (방치형 RPG 구도) — 월드별 하늘색·시차 언덕·땅, 용사와 몬스터 3마리(보스는 왕관 큰 몸), 체력 막대, 떠오르는 피해 숫자,
# 화면 위쪽에 스테이지·월드 이름·진행(보스) 막대·전투력을 겹쳐 그림. 그림이 들어오면 이 노드의 _draw 만 교체.
class_name BattleView
extends Control

var info := {}            # update_state 로 받은 값
var _t := 0.0
var _banner_t := 0.0   # 신규 등급 개방 배너 남은 시간
var _shake_at := Vector2.ZERO   # 흔들린 만큼
var _banner_txt := ""
var _banner_q: Array = []   # 연달아 온 개방 알림
var _flash_t := 0.0   # 강화 성공 번쩍임 남은 시간
var _flash_txt := ""
var _floats: Array = []   # [글, 남은 시간, 위치, 색, 크기]
var _last_g := -1
var _dmg_t := 0.0
const DMG_T := 0.7   # 피해 숫자 시간·오르는 속도 (질주 간격 0.25초 x 170 = 42px > 가장 큰 글자)
const DMG_V := 170.0
var _dmg_lane := 0
var _hit_i := 0   # 지금 맞는 몬스터 (0~2)
var _mon_top := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]   # 몬스터 머리 위 자리
var _boss_hp := 1.0
var _bg_key := ""   # 지금 풍경 (월드 + 구간)
var _bg_tex: Texture2D
var _bg_ci: Control   # 배경만 그리는 뒤쪽 층
var _bg_at := {}   # 그 층이 그릴 것 {tex, old, a, off, w, h}
var _pix_c := {}
var _bg_old: Texture2D   # 사라지는 중인 앞 풍경
var _bg_t := 0.0
var _cache := {}
const MON_SWAP := {1: {"bat": "bee", "mush": "rabbit"}, 2: {"skull": "frog", "mush": "maneater"}, 5: {"bat": "fish", "slime": "jelly"}, 3: {"mush": "scarab", "skull": "cactus"}, 4: {"snake": "penguin", "skull": "snowman", "slime": "seal"}, 7: {"mush": "cloud", "goblin": "skybird"}, 6: {"slime": "flame", "goblin": "salamander"}, 8: {"goblin": "zombie", "mush": "flame"}, 9: {"mush": "imp", "snake": "hellhound", "skull": "deye"}, 10: {"slime": "dknight", "snake": "gargoyle", "skull": "mimic"}}   # 천공 구름 정령(버섯 자리) / 화산 용암 도롱뇽(고블린 자리) / 얼음 눈사람(해골 자리) / 심해 해파리(슬라임 자리) / 천공 하늘새(고블린 자리) / 망자 도깨비불(버섯 자리, 불꽃 정령 재채색) / 초원 꿀벌(박쥐 자리) / 밀림 개구리(해골 자리) / 월드 전용 몬스터 — 심해 물고기(박쥐 자리), 사막 풍뎅이(버섯 자리), 얼음 펭귄(뱀 자리)
const MON_NAMES := {"slime": "슬라임", "bat": "박쥐", "goblin": "고블린", "mush": "버섯", "skull": "해골", "snake": "뱀", "bee": "꿀벌", "frog": "개구리", "scarab": "풍뎅이", "penguin": "펭귄", "snowman": "눈사람", "fish": "물고기", "jelly": "해파리", "flame": "불꽃 정령", "salamander": "용암 도롱뇽", "cloud": "구름 정령", "skybird": "하늘새", "zombie": "좀비", "imp": "임프", "dknight": "암흑 기사", "cactus": "선인장", "hellhound": "지옥견", "gargoyle": "가고일", "maneater": "식인초", "seal": "물범", "rabbit": "토끼", "deye": "악마의 눈", "mimic": "미믹",
	"goblin_2": "고블린 창병", "snake_5": "바다뱀", "fish_5": "아귀", "bat_6": "비룡", "bat_7": "백룡", "flame_8": "도깨비불"}   # 도감 칸 툴팁용 몬스터 이름
const MON_SHAPES := ["slime", "bat", "goblin", "mush", "skull", "snake"]   # 일반 몬스터 6종 (월드마다 3종 순환) — 도감과 같이 씀


const BG_LAP := 0.14   # 이어 그리는 배경끼리 겹쳐 섞는 폭 (그림 폭 대비)


func _pix(t: Texture2D, h: float) -> Texture2D:   # 배경을 캐릭터 도트와 같은 칸 크기로
	var rows: int = maxi(snappedi(roundi(h / _dot), 20), 120)
	var key := "%d@%d" % [t.get_instance_id(), rows]
	if not _pix_c.has(key):
		if _pix_c.size() > 5:
			_pix_c.clear()
		var img := t.get_image()
		img.resize(roundi(float(rows) * img.get_width() / img.get_height()), rows, Image.INTERPOLATE_LANCZOS)
		_pix_c[key] = ImageTexture.create_from_image(img)
	return _pix_c[key]


func _draw_bg() -> void:
	if _bg_at.is_empty():
		return
	var h: float = _bg_at["h"]
	if _bg_at["up"] > 0.0:   # 앞 층은 아래로 내려가고 새 층이 위에서 내려옴
		var uy: float = -_bg_at["up"] * h
		var ut := _pix(_bg_at["tex"], h)
		var uw := ut.get_width() * h / ut.get_height()
		for y in [uy, uy + h]:
			_bg_ci.draw_texture_rect(ut, Rect2(-_bg_at["off"], y, uw, h), false)
		return
	for q in [[_bg_at["tex"], 1.0], [_bg_at["old"], _bg_at["a"]]]:   # 지금 풍경, 옅어지는 앞 풍경
		if q[0] == null or q[1] <= 0.0:
			continue
		var t := _pix(q[0], h)
		var bw := t.get_width() * h / t.get_height()
		var step := bw * (1.0 - BG_LAP)
		var x := -fmod(_bg_at["off"], step)
		var col := Color(1, 1, 1, q[1])
		_bg_ci.draw_texture_rect(t, Rect2(x, 0, bw, h), false, col)
		while x + step < float(_bg_at["w"]) :   # 다음 그림의 왼쪽 끝을 서서히 나타나게 해 이음매를 없앰
			x += step
			var lap := bw * BG_LAP
			_bg_ci.draw_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + lap, 0), Vector2(x + lap, h), Vector2(x, h)]), PackedColorArray([Color(col, 0.0), col, col, Color(col, 0.0)]),
				PackedVector2Array([Vector2.ZERO, Vector2(BG_LAP, 0), Vector2(BG_LAP, 1), Vector2(0, 1)]), t)
			_bg_ci.draw_texture_rect_region(t, Rect2(x + lap, 0, step, h), Rect2(t.get_width() * BG_LAP, 0, t.get_width() * (1.0 - BG_LAP), t.get_height()), col)


func _dmg_rect(txt: String, fs: int, at: Vector2) -> Rect2:   # 피해 숫자가 차지하는 자리 (at 은 글자 아래 가운데)
	var fw := get_theme_default_font().get_string_size(Lang.s(txt), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	return Rect2(minf(at.x - fw / 2.0, size.x - 84.0 - fw), at.y - fs * 0.8, fw, fs * 0.85)


func _add_dmg(txt: String, at: Vector2, col: Color, fs: int) -> void:   # 떠 있는 숫자와 겹치면 그 위로 (모두 같은 속도로 올라가므로 뜰 때만 봄)
	if fs < 24 and _floats.filter(func(f): return f.size() > 5).size() >= (2 if low() else 4):   # 숫자가 화면을 덮지 않게 영웅 숫자부터 줄임
		return
	if fs >= 24 and low():   # 낮은 화면에서는 큰 숫자도 둘까지: 오래된 것부터 바로 사라짐
		var bigs := _floats.filter(func(f): return f.size() > 5 and f[4] >= 24)
		if bigs.size() >= 2:
			bigs[0][1] = minf(bigs[0][1], 0.1)
	at.x = maxf(at.x, size.x * 0.58 + _dmg_rect(txt, fs, at).size.x / 2.0)   # 용사 이름을 덮지 않게 (긴 숫자도 왼쪽 끝을 맞춤)
	at.y = maxf(at.y, _dmg_top() + fs + 70.0)   # 메뉴를 연 낮은 화면에서도 읽을 틈이 있게
	for _i in range(4):
		var r := _dmg_rect(txt, fs, at)
		var y := at.y
		for f in _floats:
			if f.size() > 5:
				var o := _dmg_rect(f[0], f[4], f[2] - Vector2(0, (DMG_T - f[1]) * DMG_V))
				if o.intersects(r):
					y = minf(y, o.position.y - fs * 0.05 - 9.0)
		if y == at.y:
			break
		at.y = y
	_floats.append([txt, DMG_T, at, col, fs, true])


func _boss_label(info: Dictionary) -> String:   # 일반 보스는 그 월드 몬스터 거대판으로 그리므로 이름도 "월드명 거대 몬스터" (구역·월드 보스는 데이터 이름 그대로)
	if str(info.get("boss_kind", "")) != "":
		return str(info.get("boss_name", "보스"))
	var wd: int = clampi(int(info.get("world", 1)), 1, 10)
	var wbm: Array = zone_mons(int(info.get("g", 0)), wd)[WorldData.boss_no(int(info.get("g", 0))) % 3]
	return "거대 %s" % mon_name(wbm[0], wbm[1])


static func mon_name(mn: String, wd: int) -> String:
	return MON_NAMES.get("%s_%d" % [mn, wd], MON_NAMES.get(mn, mn))


static func zone_part(g: int) -> int:   # 풍경 세 가지. 4월드까지 1~3 · 4~6 · 7~10구역, 몇 달씩 머무는 5월드부터 구역마다 돌아가며
	var at := maxi(g - 1, 0)
	return at % Formulas.STAGES / CheatModel.ZONE % 3 if at >= 4 * Formulas.STAGES else mini(at % Formulas.STAGES / 1500, 2)


# 5~8월드에도 한두 달씩 머물게 되어, 뒤 구간마다 어울리는 몬스터가 하나씩 섞임 {월드: [둘째 구간, 셋째 구간]}
const ZONE_GUEST := {5: [["seal", 4], ["penguin", 4]], 6: [["scarab", 3], ["snake", 3]], 7: [["bat", 6], ["bee", 1]], 8: [["maneater", 2], ["goblin", 1]]}


static func zone_mons(g: int, wd: int) -> Array:   # [[종류, 그림 월드] × 3]. 오래 머무는 9 · 10월드는 뒤 구간에서 한 마리가 앞 월드 몬스터로 바뀜
	var out: Array = world_mons(wd).map(func(m): return [m, wd])
	var part := zone_part(g)
	if ZONE_GUEST.has(wd) and part > 0:
		out[part - 1] = ZONE_GUEST[wd][part - 1]
	if wd >= 9 and part > 0:
		out[part - 1] = [world_mons(wd - 1)[part - 1], wd - 1]
	return out


static func world_mons(wd: int) -> Array:   # 그 월드 일반 몬스터 3종 이름 (전용 몬스터 교체 반영)
	var out: Array = []
	for i in range(3):
		var nm: String = MON_SHAPES[(wd + i) % MON_SHAPES.size()]
		out.append(MON_SWAP.get(wd, {}).get(nm, nm))
	return out
var _sparks: Array = []   # [위치, 속도, 남은 시간]
var _coins: Array = []   # 처치 골드 동전 [위치, 속도, 나이] — 튀어 오른 뒤 상단 골드 칩 쪽으로 빨려 감
var _slash_t := 0.0   # 기본 공격 칼자국
const SLASH_T := 0.22
var _slash_up := false   # 내려베기·올려베기 번갈아
var _atk_t := 0.0   # 타격감 — 공격 프레임·피격 번쩍임 남은 시간
var _warn_t := 0.0   # 보스 등장 경고 남은 시간
const HIT_LIT := Color(1.3, 1.27, 1.24)   # 맞을 때 밝기. 2.5 배는 밝은 적이 통째로 하얗게 날아감
const BOSS_TIME := 30.0   # 보스 제한 시간 게이지 (연출용, 수치 모델과 무관 — 시간이 다 되면 다시 30초)
var _boss_time := BOSS_TIME
var _fails_seen := 0


func _init() -> void:
	custom_minimum_size = Vector2(0, 300)
	clip_contents = true
	texture_filter = UiTheme.FILTER   # 픽셀 아트가 뭉개지지 않게
	_bg_ci = Control.new()
	_bg_ci.show_behind_parent = true
	_bg_ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_ci.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var bsm := ShaderMaterial.new()   # 캐릭터 도트에 맞춰 색 수를 줄이고 조금 맑게
	bsm.shader = Shader.new()
	bsm.shader.code = """shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 q = mix(vec3(dot(c.rgb, vec3(0.3, 0.59, 0.11))), c.rgb, 1.12) * 1.06;
	COLOR = vec4(floor(q * 24.0 + 0.5) / 24.0, 1.0) * vec4(1.0, 1.0, 1.0, COLOR.a);
}"""
	_bg_ci.material = bsm
	_bg_ci.draw.connect(_draw_bg)
	add_child(_bg_ci)


# 강화 성공 연출 (화면 번쩍임 + 큰 글자 + 파편)
# 세로 배치 여부 — 폭만 보면 태블릿(3:4, 960x1280)이 가로 배치로 바뀌어 겹침, 화면이 세로로 길면 세로로
func _narrow() -> bool:
	var vr := get_viewport_rect().size
	return size.x < 900.0 or vr.y > vr.x


var on_hidden_flash := func(_txt: String): pass   # 메뉴를 크게 펼쳐 전투가 안 보일 때 (game_ui 가 제목 줄에 보여 줌)


func flash(txt: String) -> void:
	if _flash_t > 0.0 and _flash_txt.begins_with("승급") and txt.begins_with("LEVEL UP"):   # 드문 승급 글을 잦은 레벨 업이 지우지 않게
		return
	if not is_visible_in_tree():
		on_hidden_flash.call(txt)
	_flash_t = 1.2
	_flash_txt = txt
	for k in range(24):
		_sparks.append([Vector2(size.x * (0.39 if size.y >= 700.0 else 0.25), size.y * 0.6), Vector2(randf_range(-260, 260), randf_range(-320, -60)), 0.9])


var _world_t := 0.0   # 월드 이동 암전 남은 시간 (2.2초)
var _world_txt := ""
var _world_n := 0   # 알림에 적은 월드 (0 이면 지금 월드)
var on_tap := func() -> bool: return false   # 탭 공격 (game_ui 가 연결)
var on_fail := Callable()   # 보스 제한 시간 실패
var _hint_ms := 0   # 탭 안내가 처음 보인 때
var tap_hint := false   # 처음 탭하기 전까지 "화면을 눌러 공격!" 안내


var on_stage := func(): pass   # 스테이지 글을 누르면 (game_ui 가 월드 지도를 엶)
var on_toast := func(_txt: String): pass   # 알림 띠를 누르면 (game_ui 가 해당 화면을 엶)


func _toast_on() -> bool:   # 보스에 막힌 동안엔 알림 띠가 경고·실패 띠와 같은 높이 — 띠가 끝날 때까지 기다렸다 보여 줌
	return not _toasts.is_empty() and not in_contest() and maxf(maxf(_world_t, _banner_t), maxf(maxf(_warn_t, _fail_t), _win_t)) <= 0.0


func low() -> bool:   # 메뉴를 열어 전투가 낮을 때 (긴 휴대폰에서도 598 까지)
	return size.y < 640.0


func _wide() -> bool:   # 메뉴를 닫아 전투가 화면 전체일 때: 위에 퀘스트 판과 보스 막대 판, 오른쪽에 아이콘 한 줄
	return size.y >= 700.0


const PLATE := Rect2(326, 8, 382, 108)   # 전체 화면의 보스 막대 판 (폭 720 기준)


var chip_r := 166.0   # 버프 칩의 오른쪽 끝 (game_ui 가 채움)
var covered := false   # 창이 떠 있는 동안에는 알림과 개방 띠를 멈춤 (game_ui 가 채움)


func _toast_x() -> float:   # 알림 띠 왼쪽 끝: 가운데에 두되 버프 칩은 가리지 않음
	return maxf((size.x - _toast_w - (76.0 if _wide() else 0.0)) * 0.5, 12.0 if _wide() else chip_r)


func _toast_y() -> float:   # 알림 띠 높이 — 보스에 막혀 [보스 도전] 줄이 떠 있으면 그 아래로
	if _wide():
		return 236.0 if info.get("wall", false) else 182.0
	return (116.0 if low() else 152.0) if info.get("wall", false) else 92.0


func _dmg_top() -> float:   # 피해 숫자가 올라갈 수 있는 높이 — 알림 띠, [보스 도전] 줄, 보스 막대 아래까지
	if _win_t > 0.0 and low() and not in_contest():   # 한 줄 승리 글 아래까지
		return 108.0
	return _toast_y() + 44.0 if _toast_on() else 124.0 if _wide() and not in_contest() else (112.0 if low() else 148.0) if info.get("wall", false) and not in_contest() else 60.0


# 레이드·탑·승급 던전 전투 장면. 누르면 건너뜀
signal contest_done
signal contest_start
const CT_T := 2.8        # 전체 시간, 마지막 CT_END 초는 결과 글
const CT_END := 0.8
var _ct := {}   # bg 배경 월드, mons 적 그림들, title, from→to 층·단계, unit, end 결과 글, t


func in_contest() -> bool:
	return not _ct.is_empty()


func contest(bg: int, mons: Array, title: String, from: int, to: int, unit: String, end: String, win := true) -> void:   # win: 대전에서 지면 상대가 남음
	_ct = {"bg": bg, "mons": mons, "title": title, "from": from, "to": to, "unit": unit, "end": end, "win": win, "t": 0.0, "n": 0}
	contest_start.emit()
	for q in [_coins, _sparks, _poofs, _chest]:
		q.clear()
	_slain = false   # 보스를 막 잡고 들어와도 피해 숫자와 스킬 이름이 나오게
	_win_t = 0.0
	_bdie = 0.0
	_bin = 0.0
	_b_pic = null   # 앞 전투의 적이 쓰러지는 그림으로 나오지 않게
	_floats.clear()
	_cfx.clear()
	_foe_hits.clear()
	_foe_t = 0.0
	_foe_ph[0] = 0.0


func contest_part() -> float:   # 0 시작 ~ 1 끝나기 직전
	return clampf(float(_ct["t"]) / (_ct_len() - CT_END), 0.0, 0.999)


func _ct_wave() -> float:   # 지금 팀이 싸운 만큼 0~1. 여러 팀이 차례로 나오면 팀마다 새로
	return minf(fmod(contest_part() * int(_ct.get("waves", 1)), 1.0), 1.0) if not _ct_over() else 1.0


func contest_title() -> String:
	return str(_ct.get("title", ""))


func _ct_len() -> float:   # 여러 팀이 나오는 레이드는 조금 길게
	return float(_ct.get("len", CT_T))


func _ct_n() -> int:   # 많이 올라도 네 번으로 나눠 적이 하나씩 보이게
	return clampi(int(_ct["to"]) - int(_ct["from"]), 1, 4)


func _ct_prog() -> float:   # 지금까지 잡은 수(소수점은 싸우는 적의 닳은 체력)
	var n := _ct_n()
	return minf(float(n), n * float(_ct["t"]) / (_ct_len() - CT_END)) * (1.0 if _ct["win"] else 1.0 - float(_ct.get("foe", 0.3)))   # foe: 지고 남는 적의 체력


func _ct_over() -> bool:   # 대전이 끝나고 결과 리본이 떠 있는 동안
	return in_contest() and float(_ct["t"]) >= _ct_len() - CT_END


func _ct_step(dt: float) -> void:
	_ct["t"] += dt
	_warn_t = 0.0
	_fail_t = 0.0
	_ct["up"] = maxf(float(_ct.get("up", 0.0)) - dt / 0.35, 0.0)
	if int(_ct_prog()) > int(_ct["n"]):
		_ct["n"] = int(_ct_prog())
		var at := _b_rect.get_center()
		if _ct["mons"].size() > 1 or int(_ct["n"]) >= _ct_n():
			_poofs.append([at, 0.0])
			_bdie = BDIE_T if _b_pic != null and _ct["win"] and int(_ct["n"]) >= _ct_n() else 0.0   # 큰 폭발은 마지막 적만: 다음 적을 덮지 않게
			_bin = 0.0
		if _ct["unit"] == "층" and int(_ct["n"]) < _ct_n():   # 탑은 다음 층으로 올라감
			_ct["up"] = 1.0
		var last := int(_ct["n"]) >= _ct_n()   # 큰 소리와 흔들림은 마지막 한 번만
		sfx.call("boss_kill" if last else "hit")
		_shake_t = 0.2 if last else 0.06
		for i in range(14):
			_sparks.append([at, Vector2(randf_range(-260, 260), randf_range(-360, -60)), 0.8])
	if _ct["t"] >= _ct_len():
		_ct = {}
		_floats.clear()
		contest_done.emit()


func _draw_ct(ground: float, k: float) -> void:
	var font := get_theme_default_font()
	var p := _ct_prog()
	var over: bool = float(_ct["t"]) >= _ct_len() - CT_END
	var n := _ct_n()
	var at_n := maxi(0, int(_ct["n"]) - (1 if over else 0))   # 끝났을 땐 마지막에 쓰러진 적
	var mn: String = _ct["mons"][-1 if at_n >= n - 1 else at_n % _ct["mons"].size()]   # 마지막은 언제나 보스
	var mt := _tex(mn)
	var mh := (175.0 if mn.begins_with("raid") else 145.0 if mn.begins_with("boss") else 135.0 if mn.begins_with("comp") else 118.0) * k
	var mw := mh * mt.get_width() / mt.get_height()
	if size.y >= 700.0 and mw > size.x * 0.52:   # 큰 화면에서 넓은 적이 용사를 덮지 않게
		mh *= size.x * 0.52 / mw
		mw = size.x * 0.52
	var bx := size.x * (0.72 if mh > 118.0 * k else 0.74)
	if not over or not _ct["win"]:
		var hit := _atk_t > 0.0
		draw_ellipse_shadow(Vector2(bx, ground + 8), 50.0 * k)
		if int(_ct["bg"]) >= DARK_WD:
			_glow(Vector2(bx + pow(1.0 - _bin, 2.0) * size.x * 0.5, ground - mh * 0.5), maxf(mw, mh) * 0.75, BACK_LIT)
		_b_pic = mt   # 등장·쓰러짐은 보스와 같은 연출, 적도 앞으로 덤빔
		_b_rect = Rect2(bx - mw / 2.0, ground - mh + 10.0, mw, mh)
		var cdx := pow(1.0 - _bin, 2.0) * size.x * 0.5 - (foe_lean(_foe_phase(0)) * 36.0 * k if _bin >= 1.0 and not over else 0.0)
		var crc := Rect2(bx - mw / 2.0 + cdx + (6.0 * k if hit else 0.0), ground - mh + 10.0, -mw, mh)
		if not _idle(mn, crc, _t * 0.5, HIT_LIT if hit else Color.WHITE):   # 대전의 적도 숨을 쉼
			draw_texture_rect(mt, crc, false, HIT_LIT if hit else Color.WHITE)
	var lv := int(lerpf(_ct["from"], _ct["to"], float(_ct["n"]) / n))
	_ct["head"] = str(_ct["title"]) + ("  %d%s" % [lv, _ct["unit"]] if _ct["unit"] != "" else "")
	_ct["hp"] = 0.0 if over and _ct["win"] else 1.0 - fmod(p, 1.0)
	if over:
		var a := clampf((float(_ct["t"]) - _ct_len() + CT_END) / 0.15, 0.0, 1.0)
		var es := int(lerpf(64.0, 44.0, a))
		var ry := size.y * 0.27
		var rc := Vector2(_sx0() + _sw() / 2.0, ry)
		if _ct["win"]:
			UiTheme.rays(self, rc, 330.0 * a, Color(1.0, 0.85, 0.4, 0.6 * a), _t)
		UiTheme.ribbon(self, rc, maxf(300.0, font.get_string_size(Lang.s(_ct["end"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x + 90.0), 74.0, Color("b8322c") if _ct["win"] else Color("4a5378"), a)
		if _ct["win"]:
			_glow(Vector2(_sx0() + _sw() / 2.0, ry), 150.0, Color(1.0, 0.8, 0.3, 0.35 * a), 0.4)
		draw_string_outline(font, Vector2(_sx0(), ry + 16), Lang.s(_ct["end"]), HORIZONTAL_ALIGNMENT_CENTER, _sw(), es, 12, Color(0.1, 0.05, 0.02, a))
		draw_string(font, Vector2(_sx0(), ry + 16), Lang.s(_ct["end"]), HORIZONTAL_ALIGNMENT_CENTER, _sw(), es, Color(1, 0.88, 0.4, a) if _ct["win"] else Color(0.75, 0.8, 0.95, a))


func skip_contest() -> void:
	_ct["n"] = int(_ct_prog())
	_ct["t"] = _ct_len()


func _gui_input(ev: InputEvent) -> void:   # 전투 화면 탭 → 탭 공격 + 작은 "탭!" 글자
	if in_contest():   # 누르면 결과로 건너뜀
		if ev is InputEventMouseButton and ev.pressed:
			skip_contest()
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and _toast_on():   # 알림 띠 위를 누르면 바로 가기
		var ty := _toast_y()   # 그리기와 같은 위치
		if Rect2(_toast_x(), ty, _toast_w, 40.0).has_point(ev.position):
			on_toast.call(str(_toasts[0][0]))
			_toasts.pop_front()
			return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and (Rect2(326, 0, 382, 48) if _wide() else Rect2(0, 0, 220, 66)).has_point(ev.position):   # 왼쪽 위 스테이지·월드 이름을 누르면 월드 지도
		on_stage.call()
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and (Rect2(326, 84, 382, 40) if _wide() else Rect2(size.x - 220, 0, 220, 48)).has_point(ev.position):   # 전투력을 누르면 캐릭터 정보
		on_cp.call()
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and _gob_r.has_area() and _gob_r.grow(26.0).has_point(ev.position):   # 보물 고블린
		_gob_hit = 0.25
		for i in range(8):
			_sparks.append([_gob_r.get_center(), Vector2(randf_range(-220, 220), randf_range(-320, -80)), 0.7])
		sfx.call("hit")
		on_goblin.call()
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and on_tap.call():
		_floats.append(["탭!", 0.5, ev.position + Vector2(-12, -10), Color(1, 0.9, 0.4), 16])
		sfx.call("hit")


var on_cp := func(): pass
var on_goblin := func(): pass
var _gob_r := Rect2()   # 고블린을 그린 자리 (없으면 빈 칸)
var _gob_hit := 0.0   # 맞고 번쩍이는 남은 시간
var sfx := func(_n: String): pass   # 효과음 재생 (game_ui 가 연결)
var _poofs: Array = []   # 처치 연기 [위치, 지난 시간]
var opt := {"dmg": true, "shake": true, "fx": true, "fps30": false}   # 설정 화면의 화면 항목 (game_ui 와 같은 사전)
var _shake_t := 0.0   # 화면 흔들림 남은 시간
var _win_t := 0.0   # 보스 승리 띠 남은 시간
var _win_txt := ""
var _win_big := false   # 구역·월드 보스: 리본
var _win_gem := 0.0
var _fail_g := 0   # 마지막으로 진 보스
var _fail_new := true   # 이 보스에게 처음 짐: 화면을 어둡게 하고 리본, 되풀이되면 남은 체력 막대만
var _fail_t := 0.0   # 보스 도전 실패 띠 남은 시간
var _chest: Array = []   # 보스 보물상자 [위치, y속도, 나이] — 떨어져 튕긴 뒤 0.7초에 열림
var _cp_shown := -1.0   # 화면에 보이는 전투력 (목표값까지 굴러감)
# 상단 알림 띠 — 위에서 내려와 2.2초 머문 뒤 올라감 (미션·업적 완료)
var _toast_w := 460.0   # 지금 알림의 폭 (누르는 범위도 같게)
var _toasts: Array = []   # [글, 남은 시간]


# 세로 화면 — 한 줄 글이 max_w 안에 들어오도록 글자 크기를 줄임 (최소 12)
func _fit_fs(font: Font, txt: String, fs: int, max_w: float) -> int:
	while fs > 12 and font.get_string_size(Lang.s(txt), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > max_w:
		fs -= 1
	return fs


# 영웅 스킬 발동 — 영웅들 위에 하늘색 글자가 떠오름
const ROLE_COLORS := {"탱커": Color("4da3ff"), "딜러": Color("ff5a4d"), "힐러": Color("5ee07a"), "지원": Color("ffd24d")}


# 영웅 스킬 연출: 왼쪽에서 미끄러져 나오는 초상화 띠 + 역할별 이펙트
const CFX_T := 1.35   # 1.1 (마지막 연출이 보일 만큼)
const CFX_GAP := 0.45
var _cfx: Array = []   # [역할, 초상화, 스킬 이름, 지난 시간, 색, 효과, 등급]
static var _soft: GradientTexture2D   # 가장자리가 흐린 동그라미 (연기·빛)


func comp_fx(role: String, face: Texture2D, skill: String, fx := "fire", rar := 0) -> void:   # fx: 영웅의 [색 날아가는 모양 맞는 모양], rar: 등급
	var col := fx.get_slice(" ", 0)
	if _cfx.size() < 5:   # 함께 쓰면 하나씩 차례로 (기다리는 동안 지난 시간은 음수)
		_cfx.append([role, face, skill, 0.0 if _cfx.is_empty() else minf(0.0, _cfx[-1][3] - CFX_GAP), col, fx.split(" "), rar])
		_skill_snd({"탱커": "guard", "힐러": "heal", "지원": "buff"}.get(role, col))


var _snd_ms := -9999
var _snd_next := ""
func _skill_snd(nm: String) -> void:   # 스킬 소리 (tools/gen_sfx.py). 한꺼번에 쓰면 하나만 (공격 스킬이 먼저), 질주 중엔 생략
	if _snd_next == "":
		_snd_play.call_deferred()
	if _snd_next in ["", "guard", "heal", "buff"]:
		_snd_next = nm


func _snd_play() -> void:
	var nm := _snd_next
	_snd_next = ""
	if Time.get_ticks_msec() - _snd_ms < 500 or info.get("dash", false):
		return
	_snd_ms = Time.get_ticks_msec()
	sfx.call("s_" + (nm if ResourceLoader.exists("res://assets/sfx/s_%s.wav" % nm) else "cut"))


# 도트 이펙트 (tools/gen_fx.py, 가로 8칸). p = 0~1 진행, 받침이 있는 모양은 at 이 바닥
const FX_BASE := {"bolt": 170.0, "pillar": 76.0, "heal": 91.0, "buff": 90.0, "guard": 74.0}
var _dot := 2.0   # 도트 한 칸 크기 (화면 픽셀에 맞춘 값)
var _shk := Vector2.ZERO   # 지금 화면 흔들림


func _fx(nm: String, p: float, at: Vector2, ang := 0.0, flip := Vector2.ONE, a := 1.0) -> void:
	if p < 0.0 or p >= 1.0 or not opt["fx"]:
		return
	var key := "fx_" + nm
	if not _cache.has(key):
		var ct := CanvasTexture.new()   # 확대해도 도트가 뭉개지지 않게
		ct.diffuse_texture = load("res://assets/fx/%s.png" % nm)
		ct.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_cache[key] = ct
	var t: Texture2D = _cache[key]
	var px := nm.begins_with("px_")   # pixelfx 시트 (tools/gen_pixelfx.py): 가로 20칸, 아래에서 12줄 위가 바닥
	var fn := 20.0 if px else 8.0
	var f := Vector2(t.get_width() / fn, t.get_height())
	var thin := nm.begins_with("bolt") or nm.begins_with("pillar") or px   # 번개와 빛기둥이 적과 글을 지우지 않게 가늘고 비치게
	if thin:
		flip.x *= 0.7
	draw_set_transform(_shk + at, ang, flip)
	draw_texture_rect_region(t, Rect2(-Vector2(f.x / 2.0, f.y - 12.0 if px else FX_BASE.get(nm.get_slice("_", 0), f.y / 2.0)) * _dot, f * _dot), Rect2(Vector2(int(p * fn) * f.x, 0), f), Color(1, 1, 1, a * (0.82 if thin else 1.0) * (minf((1.0 - p) * 5.0, 1.0) if px else 1.0)))
	draw_set_transform(_shk)


func _aura(foot: Vector2, h: float, col: Color, n: int, k: float) -> void:   # 발밑 빛과 위로 피어오르는 도트 알갱이 n개 (용사 장비 등급, 영웅 스킬)
	_glow(foot, (40.0 + 3.0 * sin(_t * 6.0)) * k, Color(col.lightened(0.2), 1.0), 0.35)
	for gi in range(n):
		var gq := fmod(_t * 0.9 + gi * 0.37, 1.0)
		var gs := _dot * (3.0 if gi % 3 == 0 else 2.0) * (1.0 - gq * 0.5)
		var gp := (foot + Vector2((float((gi * 5) % 9) - 4.0) * 7.5 * k, -gq * h)).snapped(Vector2(_dot, _dot))
		draw_rect(Rect2(gp, Vector2(gs, gs * 2.0)), Color(col.lightened(0.45), 1.0 - gq))


const DARK_WD := 8
const BACK_LIT := Color(0.86, 0.78, 1.0, 0.6)


func _glow(c: Vector2, r: float, col: Color, sq := 1.0) -> void:   # sq: 세로로 눌러 바닥 그림자·발밑 빛으로
	if _soft == null:
		_soft = GradientTexture2D.new()
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.gradient = Gradient.new()
		_soft.gradient.set_color(0, Color.WHITE)
		_soft.gradient.set_color(1, Color(1, 1, 1, 0))
	draw_texture_rect(_soft, Rect2(c - Vector2(r, r * sq), Vector2(r, r * sq) * 2.0), false, col)


func _sx0() -> float:   # 가운데 띠의 왼쪽 끝 (세로 화면은 왼쪽 아이콘 줄 오른쪽)
	return (12.0 if _wide() else 80.0) if _narrow() else 0.0


func _sw() -> float:   # 가운데 띠의 폭 (오른쪽 아이콘 줄 앞까지)
	return size.x - _sx0() - (88.0 if _narrow() else 0.0)


func _strip(y: float, h: float, col: Color, edge := Color(0, 0, 0, 0)) -> void:   # 화면을 가로질러 양옆 아이콘을 덮던 띠 → 아이콘 사이, 양 끝은 흐려짐
	var x0 := _sx0()
	var x1 := x0 + _sw()
	for r in [[y, h, col], [y, 3.0, edge], [y + h - 3.0, 3.0, edge]]:
		var cl := Color(r[2], 0.0)
		for q in [[x0, x0 + 90.0, cl, r[2]], [x0 + 90.0, x1 - 90.0, r[2], r[2]], [x1 - 90.0, x1, r[2], cl]]:
			draw_polygon(PackedVector2Array([Vector2(q[0], r[0]), Vector2(q[1], r[0]), Vector2(q[1], r[0] + r[1]), Vector2(q[0], r[0] + r[1])]), PackedColorArray([q[2], q[3], q[3], q[2]]))


var lead := "hero"   # 편성 첫 칸의 영웅 그림. 전투의 맨 앞과 메뉴의 대표 그림
# 맨 앞 영웅의 그림마다 [키 배율, 발 x, 머리 x, 머리 위 y, 등 x, 등 y, 머리 폭] (그림 크기에 대한 비율, 키 배율과 머리 폭은 용사 키 기준)
const HERO_PIC := {"hero": [1.0, 0.5, 0.51, 0.05, 0.5, 0.27, 0.13], "hero_atk": [1.0, 0.45, 0.6, 0.13, 0.62, 0.3, 0.13]}
const PIC := [1.0, 0.5, 0.5, 0.0]


func _hero_rect(pic: String, foot: Vector2, k: float) -> Rect2:
	var tx := _tex(pic)
	var at: Array = HERO_PIC.get(pic, PIC)
	var h: float = 105.0 * k * at[0]
	var w: float = h * tx.get_width() / tx.get_height()
	return Rect2(foot - Vector2(w * at[1], h), Vector2(w, h))


func _hero_draw(ci: CanvasItem, pic: String, r: Rect2, col := Color.WHITE) -> void:
	var tx := func(n: String) -> Texture2D: return _tex(n) if ci == self else UiTheme.sprite(n)   # 전투는 도트, 메뉴는 일러스트
	ci.draw_texture_rect(tx.call(pic), r, false, col)


func draw_hero(ci: CanvasItem, foot: Vector2, k: float, _own := {}) -> void:   # 메뉴에서 쓰는 대표 영웅 그림
	ci.add_to_group("lead")   # 대표가 바뀌면 다시 그림
	_hero_draw(ci, lead, _hero_rect(lead, foot, k))


func _foot_fx(i: int, foot: Vector2) -> void:
	for fx: Array in _cfx:
		if fx[0] in ["힐러", "지원"]:
			_fx("heal_heal" if fx[0] == "힐러" else "buff_gold", (fx[3] / CFX_T - i * 0.12) / 0.64, foot)


func _volley(fx: Array, p: float, tgt: Vector2, hx: float, ground: float, k: float) -> void:   # 스킬마다 그 영웅의 평타를 크게, 등급이 높을수록 여러 발
	if fx[5].size() < 3:
		return
	var n: int = fx[6] + (-1 if fx[0] == "딜러" else 1)   # 딜러는 큰 한 방이 따로 있음
	var gz := 1.0 if low() else 1.7
	for i in range(n):
		var q := (p - 0.08 - i * 0.09) / 0.32
		var to := tgt + Vector2((i % 3 - 1) * 46.0, ((i * 2) % 3 - 1) * 26.0) * k * minf(n - 1.0, 1.0)
		var from := Vector2(hx + 30.0 * k, ground - (60.0 + (i % 3) * 34.0) * k)
		if fx[0] == "힐러":   # 하늘에서 내려옴
			from = to + Vector2(-70.0, -330.0) * k
		var top := (150.0 if fx[0] == "지원" else 0.0) * k   # 지원은 높이 던짐
		var pos := from.lerp(to, clampf(q, 0.0, 1.0)) - Vector2(0, sin(clampf(q, 0.0, 1.0) * PI) * top)
		if q < 1.0:
			_fx("%s_%s" % [fx[5][1], fx[5][0]], fmod(maxf(q, 0.0) * 1.9, 1.0) if q >= 0.0 else -1.0, pos, (to - from).angle() if ["wave", "arrow", "spear"].has(fx[5][1]) and top == 0.0 else 0.0, Vector2.ONE * gz)
		else:
			_fx("%s_%s" % [fx[5][2], fx[5][0]], (q - 1.0) / 1.1, Vector2(to.x, ground + 6.0) if ["bolt", "pillar"].has(fx[5][2]) else to, 0.0, Vector2.ONE * gz)


func _draw_cfx(font: Font, hx: float, ground: float, k: float) -> void:
	for fi in range(_cfx.size()):
		var fx: Array = _cfx[fi]
		if fx[3] < 0.0:
			continue
		var p: float = clampf(fx[3] / CFX_T, 0.0, 1.0)
		var tgt := Vector2(size.x * 0.66, ground - 45.0 * k)
		_volley(fx, p, tgt, hx, ground, k)
		match fx[0]:
			"딜러":   # 적을 세 번 벰
				if ResourceLoader.exists("res://assets/fx/px_%s.png" % fx[4]):   # 마지막 한 방은 속성마다 다른 연출 (불 운석, 번개, 얼음 가시…)
					_fx("px_" + str(fx[4]), (p - 0.25) / 0.75, Vector2(tgt.x + (45.0 * _dot if fx[4] == "ice" else 0.0), ground + 6.0))   # 얼음은 옆으로 넓어 아군 발밑을 덮지 않게 오른쪽으로
				for i in range(2):
					var q := clampf(p * 3.6 - i * 0.55, 0.0, 1.0)
					if q <= 0.0 or q >= 1.0:
						continue
					_fx("bigcut_" + str(fx[4]), q, tgt, [0.0, 0.0, 0.55][i], [Vector2.ONE, Vector2(-1, 1), Vector2.ONE][i] * (0.65 if low() else 1.0), 0.8 if low() else 1.0)
			"탱커":   # 일행 앞에 방패막
				var sc := Vector2(hx - 40.0 * k, ground - 30.0 * k)
				var gz := 0.6 if low() else 1.0   # 낮은 화면에서 아래 단추까지 내려오지 않게
				_fx("guard_guard", p, sc + Vector2(44.0 * _dot * gz, 0.0), 0.0, Vector2.ONE * gz, 0.75 if low() else 1.0)
			"힐러":   # 일행 위로 초록 빛과 십자
				pass
			_:   # 지원: 발밑 금빛 고리 + 위로 솟는 화살표
				pass
	if _cfx.is_empty() or _toast_on() or maxf(maxf(_banner_t, _win_t), maxf(_warn_t, _fail_t)) > 0.0:
		return
	var named := _cfx.filter(func(c): return c[3] >= 0.0 and (c[0] == "딜러" or float(info.get("ts", 1.0)) < 10.0))   # 빠른 배속에서는 띠가 늘 떠 있어 딜러만
	if named.is_empty():
		return
	var ct: Array = named[-1]
	_cut_in(font, ground, k, ct[1], ct[2], ROLE_COLORS[ct[0]], clampf(ct[3] / CFX_T, 0.0, 1.0))


func _cut_in(font: Font, ground: float, k: float, pic: Texture2D, txt: String, cc: Color, cp: float) -> void:   # 왼쪽 단추 옆에 나타나는 스킬 이름 띠. cp: 진행 0~1
	var ca := minf(clampf((1.0 - cp) * 4.0, 0.0, 1.0), cp * 9.0)
	var cw := 96.0 + font.get_string_size(Lang.s(txt), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var x := maxf(104.0, minf(chip_r + 8.0, size.x - cw - 24.0)) if _narrow() else 20.0   # 버프 칸 오른쪽
	var y := maxf(118.0 if low() and info.get("wall", false) else 96.0, ground - 180.0 * k - (90.0 if size.y >= 700.0 else 40.0))   # 용사 체력 막대 위
	draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + cw + 14.0, y), Vector2(x + cw - 8.0, y + 58.0), Vector2(x, y + 58.0)]), Color(0.04, 0.05, 0.14, 0.88 * ca))
	draw_line(Vector2(x, y + 58.0), Vector2(x + cw - 8.0, y + 58.0), Color(cc, ca), 4.0)
	if pic != null:
		draw_texture_rect(pic, Rect2(x + 4.0, y - 8.0, 66.0, 66.0), false, Color(1, 1, 1, ca))
	draw_string_outline(font, Vector2(x + 78.0, y + 38.0), Lang.s(txt), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 6, Color(0.03, 0.03, 0.08, ca))
	draw_string(font, Vector2(x + 78.0, y + 38.0), Lang.s(txt), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(cc.lightened(0.45), ca))


func toast(txt: String) -> void:
	if _toasts.size() < 3 and not _toasts.any(func(t): return t[0] == txt):
		_toasts.append([txt, 2.4])


# 전투력 상승 알림 — 전투력 글자 옆에 초록 "▲ +n%" 가 떠오름
var _pw_t := 0.0


func power_up() -> void:   # 강화한 순간 용사 발밑에서 솟는 빛
	_pw_t = 0.7


func cp_up(pct: float) -> void:
	_floats = _floats.filter(func(f): return not f[0].begins_with("▲"))
	_floats.append(["▲ x%s" % NumFmt.korean(1.0 + pct / 100.0) if pct >= 1000.0 else "▲ +%.1f%%" % pct, 1.6, Vector2(size.x - 470, 70) if not _narrow() else Vector2(size.x, 92), Color("7cff8e"), 20])


# 월드 개방 = 신규 등급 업데이트 느낌의 큰 배너 (4초)
var _veil_ms := -999999


func _veiled() -> bool:   # 환생 연출이 방금 있었는지 (10초). 아니면 지금부터 셈
	if Time.get_ticks_msec() - _veil_ms < 10000:
		return true
	_veil_ms = Time.get_ticks_msec()
	return false


func rebirth(got: String, x: String) -> void:   # 얻은 것과 몇 배 강해졌는지
	if _veiled():   # 빠른 배속에서 잇따르는 환생이 전투를 덮지 않게
		flash("환생   " + got)
		return
	_world_t = 2.2
	_world_txt = "환생\n%s\n%s" % [got, x]
	_world_n = 0


func banner(txt: String) -> void:   # 모험단 이름이 바뀌는 띠는 그 이름의 색
	if _banner_t > 0.0:
		if _banner_q.size() < 3 and txt != _banner_txt and not _banner_q.has(txt):
			_banner_q.append(txt)
		return
	_banner_t = 2.5
	_banner_txt = txt
	_flash_txt = ""
	_flash_t = 1.2
	for k in range(40):
		_sparks.append([Vector2(randf_range(0, size.x), size.y * 0.3), Vector2(randf_range(-80, 80), randf_range(-260, -40)), 1.2])


# 몬스터 셋의 연출 상태 [체력, 보이는 체력, 등장 0→1, 쓰러짐 남은 시간]. 게임 진행과 무관한 그림일 뿐
const DIE_T := 0.35
const BDIE_T := 0.7   # 쓰러지는 보스
var _bdie := 0.0
var _slain := false   # 체력이 다한 보스. 규칙이 다음 스테이지로 넘기는 1초 동안 쓰러지는 장면을 보임
var _bin := 1.0   # 보스 등장 0→1
var _b_pic: Texture2D
var _b_tint := Color.WHITE
var _b_big := false   # 구역·월드 보스
# 구역 보스 9종(은색 그림)에 입히는 월드 색
const ZONE_TINT := [Color("d9ffb8"), Color("a9e08a"), Color("ffe09a"), Color("b5e6ff"), Color("8fb8ff"), Color("ff9c80"), Color("fff3c4"), Color("cfa8ff"), Color("ff8a9c"), Color("b58fe0")]


static func boss_pic(g: int) -> String:   # 월드 보스는 월드 그림, 구역 보스는 구역 1~9 그림
	var z := posmod(g / 500, 10)
	return "boss_%d" % Formulas.world_of(clampi(g, 1, Formulas.TOTAL)) if z == 0 else "zone_boss_%d" % (z - 1)


var _b_rect := Rect2()
var _mons := range(5).map(func(_i): return [1.0, 1.0, 1.0, 0.0])
var _shot_ph := {}   # 영웅 탄이 막 맞았는지
var _aim := 0   # 지금 노리는 몬스터
var _mon_mid := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]


# 적의 공격: 뒤로 젖혔다가 용사 쪽으로 덤비고 돌아감. 그림일 뿐이고 용사는 쓰러지지 않음
const FOE_HZ := [0.36, 0.4, 0.8]   # 한 마리가 1초에 덤비는 횟수 (몬스터, 보스, 짧게 끝나는 대전의 적)
const FOE_FX := ["leaf", "poison", "sun", "ice", "water", "fire", "bolt", "shadow", "blood", "time"]   # 월드별 보스 일격의 색
var _foe_t := 0.0
var _foe_ph := [0.0, 0.0, 0.0]
var _foe_hits: Array = []   # 용사가 맞은 자국 [이펙트, 지난 시간, 용사 가운데에서 비낀 자리]
var _hurt_t := 0.0   # 용사가 맞아 붉게 밀리는 시간
var _dip := 0.0   # 맞아서 잠깐 닳은 체력
const HURT_T := 0.2
var _scroll := 0.0   # 풍경이 흘러간 거리. 보스 앞에서는 멈추고 질주할 때 빨라짐
var _pace := 30.0
var _run := 0.0   # 질주 0~1 (잔상과 바람 줄)


func _foe_phase(i: int) -> float:
	return fmod(_foe_t * FOE_HZ[2 if in_contest() else 1 if _one_foe() else 0] + i * 0.37, 1.0)


func _rage() -> bool:   # 체력이 30% 아래인 보스는 붉어지고 더 자주 덤빔
	return info.get("boss", false) and not in_contest() and _boss_hp < 0.3


func _one_foe() -> bool:
	return in_contest() or info.get("boss", false)


static func foe_lean(p: float) -> float:   # -0.5 젖힘, 1 이 닿는 순간 (박자 0 과 1)
	if p > 0.94:
		return lerpf(-0.5, 1.0, (p - 0.94) / 0.06)
	if p > 0.78:
		return -0.5 * smoothstep(0.78, 0.9, p)
	return 1.0 - smoothstep(0.0, 0.24, p)


func _foe_step(dt: float) -> void:
	_hurt_t = maxf(_hurt_t - dt, 0.0)
	_dip = maxf(_dip - dt * 0.08, 0.0)
	for fh in _foe_hits:
		fh[1] += dt
	_foe_hits = _foe_hits.filter(func(fh): return fh[1] < 0.3)
	if info.get("dash", false) and not in_contest() or _ct_over():
		return
	_foe_t += dt * (1.7 if _rage() else 1.0)
	var one := _one_foe()
	for i in range(1 if one else 3):
		var p := _foe_phase(i)
		var landed: bool = p < _foe_ph[i] and (_bin >= 1.0 if one else _mons[i][2] >= 1.0 and _mons[i][3] <= 0.0)
		_foe_ph[i] = p
		if not landed or _slain:
			continue
		if not _cfx.any(func(c): return c[0] == "탱커" and c[3] >= 0.0):   # 방패막이 있는 동안에는 밀리지 않음
			_hurt_t = HURT_T
			_dip = minf(_dip + (0.16 if one else 0.05), 0.4)
		if one:
			var bg: int = int(_ct["bg"]) if in_contest() else int(info.get("world", 1))
			_foe_hits.append(["bigcut_" + FOE_FX[clampi(bg, 1, 10) - 1], 0.0, Vector2.ZERO])
			_shake_t = maxf(_shake_t, 0.14)
		else:
			_foe_hits.append(["cut_blood", 0.0, Vector2(randf_range(-10, 14), randf_range(-24, 18))])


func _mon_n() -> int:   # 지금 서 있는 몬스터 수 (작게 3, 크게 5)
	return 5 if size.y >= 700.0 else 3


func _hit_mon() -> void:   # 세 대면 쓰러지고, 전투력이 넉넉하면 두 대나 한 대
	_aim %= _mon_n()   # 화면이 작아지면 뒷줄은 없음
	_hit_i = _aim
	var pr := float(info.get("ratio", 1.0))
	_mons[_aim][0] -= 1.0 if pr >= 10.0 else 0.5 if pr >= 3.0 else 0.34
	if _mons[_aim][0] <= 0.0:
		_kill_mon()


func _kill_mon() -> void:
	var m: Array = _mons[_aim]
	if m[3] > 0.0 or _mon_mid[_aim] == Vector2.ZERO:   # 모두 쓰러지는 중 (질주)
		return
	m[0] = 0.0
	m[3] = DIE_T
	_drop(_mon_mid[_aim])
	for n in range(1, _mon_n()):   # 다음은 서 있는 몬스터
		var j := (_aim + n) % _mon_n()
		if _mons[j][3] <= 0.0:
			_aim = j
			return


func _drop(at: Vector2) -> void:   # 동전·연기·파편
	for k in range(3 if _coins.size() < 40 else 0):
		_coins.append([at, Vector2(randf_range(-160, 160), randf_range(-260, -120)), 0.0])
	if _poofs.size() < 6:
		_poofs.append([at, 0.0])
	for k in range(10):
		_sparks.append([at, Vector2(randf_range(-120, 120), randf_range(-200, -40)), 0.7])


func _win(txt: String, big: bool, gem: float) -> void:   # 보스 승리 띠와 받은 다이아
	if _banner_t > 0.0 and not big:   # 2초마다 보스를 잡으면 기다리던 개방 띠가 끝없이 밀림
		return
	_win_t = 2.2
	_win_txt = txt
	_win_big = big
	_win_gem = gem
	_warn_t = 0.0


func _card_y() -> float:   # 새 월드 카드의 첫 줄. 낮은 화면에서는 아래 아이콘 줄을 비우게 올림
	return size.y * 0.42 - (0.0 if size.y >= 600.0 else 34.0)


func _draw_win() -> void:
	if _win_t <= 0.0 or in_contest():
		return
	var font := UiTheme.disp()
	var a := clampf(_win_t * 2.0, 0.0, 1.0)
	var pop := 1.0 + 0.25 * clampf(1.0 - (2.2 - _win_t) / 0.15, 0.0, 1.0)   # 처음에 톡 커짐
	var cx := _sx0() + _sw() / 2.0
	var y := size.y * 0.30 + 24.0 if size.y >= 600.0 else 80.0
	var gy := y + (62.0 if _win_big else 42.0)
	var row := low() and not _win_big and _world_t <= 0.0   # 낮은 화면: 용사 칭호를 가리지 않게 글과 보상을 한 줄로
	if _world_t > 0.0:   # 새 월드 장막 위: 월드 이름 위쪽과 몬스터 줄 아래쪽
		cx = size.x / 2.0
		y = _card_y() - 66.0
		gy = _card_y() + (172.0 if size.y >= 600.0 else 162.0)
	var fs := int((30 if _win_big else 34) * pop)
	if _win_big:
		UiTheme.ribbon(self, Vector2(cx, y), 300.0 * pop, 62.0 * pop, Color("b8322c"), a)
	var pcx := cx
	if row:
		fs = int(26 * pop)
		var ww := font.get_string_size(Lang.s(_win_txt), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		var pw := font.get_string_size("+%s" % NumFmt.korean(_win_gem), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 66.0 if _win_gem > 0.0 else 0.0
		y = 84.0
		gy = y
		pcx = cx + (ww + 12.0) / 2.0
		cx -= (pw + 12.0) / 2.0 if pw > 0.0 else 0.0
	for o in [true, false]:
		if o:
			draw_string_outline(font, Vector2(cx - 200.0, y + fs * 0.36), Lang.s(_win_txt), HORIZONTAL_ALIGNMENT_CENTER, 400.0, fs, 8, Color(0.03, 0.03, 0.08, a))
		else:
			draw_string(font, Vector2(cx - 200.0, y + fs * 0.36), Lang.s(_win_txt), HORIZONTAL_ALIGNMENT_CENTER, 400.0, fs, Color(1.0, 0.92, 0.5, a))
	if _win_gem <= 0.0:
		return
	var t := "+%s" % NumFmt.korean(_win_gem)
	var tw := font.get_string_size(Lang.s(t), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var r := Rect2((pcx if row else cx) - (tw + 66.0) / 2.0, gy - 21.0, tw + 66.0, 42.0)
	var bx := UiTheme.box(Color(0.06, 0.07, 0.18, 0.92 * a), Color(UiTheme.GOLD, a), 21, 2)
	draw_style_box(bx, r)
	var ic := _tex("cur_gem")
	var isz := ic.get_size() * 34.0 / ic.get_height()
	draw_texture_rect(ic, Rect2(Vector2(r.position.x + 30.0, gy) - isz / 2.0, isz), false, Color(1, 1, 1, a))
	draw_string(font, Vector2(r.position.x + 50.0, gy + 9.0), Lang.s(t), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1, 1, 1, a))


func _boss_fall(d: Dictionary) -> void:   # 보물상자, 흔들림, 쓰러지는 보스, 승리 띠
	var quiet: bool = d.get("quiet", false)   # 이미 깬 보스를 다시 지나는 동안에는 띠와 상자를 띄우지 않음
	if _chest.is_empty() and not quiet:
		_chest = [Vector2(size.x * 0.56, _ground() - 90.0), -320.0, -0.25]   # 번쩍이며 쓰러지는 보스를 가리지 않게 조금 뒤, 앞쪽에
		_shake_t = 0.25   # 보스 처치 흔들림 (질주 중엔 생략)
		_stop_t = 0.09   # 히트 스톱 — 처치 순간 화면 움직임을 잠깐 멈춤 (타격감, 상용 액션 공통)
		sfx.call("boss_kill")   # 보스 처치음
	_drop(Vector2(size.x * 0.7, _ground() - 95.0))
	_bdie = 0.0 if _b_pic == null else 0.25 if quiet else BDIE_T   # 질주 중에는 다음 무리를 덮지 않게 짧게
	if quiet:
		return
	var kkind: String = str(info.get("boss_kind", ""))   # 구역·월드 보스 처치는 글자·크기를 키우고 파편을 더 뿌림
	var gem := float(d.get("boss_gem", 0.0))
	if kkind == "":
		_win("보스 처치!", false, gem)
		return
	_win("월드 보스 격파!" if kkind == "월드 보스" else "구역 보스 처치!", true, gem)
	for k in range(30):
		_sparks.append([Vector2(size.x * 0.74, size.y * 0.5), Vector2(randf_range(-320, 320), randf_range(-420, -80)), 1.1])


func update_state(d: Dictionary) -> void:
	var g: int = d["g"]
	if g == _last_g and d.get("boss", false) and info.get("boss", false) and not in_contest():
		var dead := float(d.get("boss_dmg", 0.0)) >= 1.0 - 1e-9
		if dead and not _slain:
			_boss_fall(d)
		_slain = dead
	if _last_g >= 0 and g > _last_g and not in_contest():
		if info.get("boss", false):
			_floats = _floats.filter(func(q): return not (q[0].ends_with("처치!") or q[0].ends_with("격파!")))
		_boss_hp = 1.0
		if info.get("boss", false):
			if not _slain:
				_boss_fall(d)
			_slain = false
			for m in _mons:   # 보스 뒤에는 새 무리가 걸어 들어옴
				m[0] = 1.0; m[1] = 1.0; m[2] = 0.0; m[3] = 0.0
		else:
			_kill_mon()
	if _last_g >= 0 and info.has("world") and int(d.get("world", 0)) > maxi(int(info["world"]), int(info.get("top_world", 0))):   # 새 월드 진입 → 암전 + 월드 이름 카드
		if _win_t < 2.2:   # 승리 띠는 보스가 쓰러질 때 이미 봄
			_win_t = 0.0
		_world_t = 2.2
		_world_txt = "WORLD %d\n%s" % [int(d["world"]), str(d.get("world_name", ""))]
		_world_n = int(d["world"])
	if d.get("boss", false) and not info.get("boss", false):   # 보스 등장 순간 경고
		_boss_time = float(d.get("boss_lim", BOSS_TIME))
		_bin = _bin if in_contest() else 0.0
		_foe_t = 0.0
		_foe_ph[0] = 0.0
		if not d.get("quiet", false):
			_warn_t = 2.6 if str(d.get("boss_kind", "")) == "월드 보스" else 1.8
			if str(d.get("boss_kind", "")) != "":
				sfx.call("boss_in")
	if info.get("boss", false) and not d.get("boss", false):
		_warn_t = minf(_warn_t, 0.2) if _banner_t <= 0.0 else 0.0
	_last_g = g
	info = d


var _stop_t := 0.0   # 히트 스톱 남은 시간 (화면 연출만, 게임 진행과 무관)


func _process(dt: float) -> void:
	if _stop_t > 0.0:   # 히트 스톱 동안 연출 시간을 5% 로
		_stop_t -= dt
		dt *= 0.05
	_t += dt
	_dmg_t += dt
	_flash_t = maxf(_flash_t - dt, 0.0)
	if in_contest():
		_ct_step(dt)
	for cx in _cfx:
		cx[3] += dt
		if cx[0] == "힐러" and cx[3] >= 0.0 and cx[3] - dt < 0.0:   # 맞아서 닳은 체력이 바로 참
			_dip = 0.0
		if cx[0] == "딜러" and cx[3] >= CFX_T * 0.55 and cx[3] - dt < CFX_T * 0.55 and not info.get("dash", false) and not _slain and not _ct_over():   # 스킬이 꽂힌 피해
			_add_dmg(NumFmt.korean(floorf(float(info.get("dmg_avg", 0.0)) * randf_range(3.0, 4.0) + 1.0)), Vector2(size.x * 0.7, size.y * (0.52 if _narrow() else 0.42)), ROLE_COLORS["딜러"].lightened(0.15), 36 if low() else 46)
			_shake_t = maxf(_shake_t, 0.12)
	_cfx = _cfx.filter(func(cx): return cx[3] < CFX_T)
	if _idle_n > 120:   # 지나간 몬스터·보스의 장면을 비움 (지금 보이는 9마리는 54장)
		for ck in _cache.keys():
			if str(ck).begins_with("idle_"):
				_cache.erase(ck)
		_idle_n = 0
	_pw_t = maxf(_pw_t - dt, 0.0)
	_bdie = maxf(_bdie - dt, 0.0)
	_bin = minf(_bin + dt * (7.0 if in_contest() else 3.0), 1.0)
	for m in _mons:
		m[1] = lerpf(m[1], m[0], minf(1.0, dt * 14.0))
		if m[3] > 0.0:
			m[3] -= dt
			if m[3] <= 0.0:
				m[0] = 1.0; m[1] = 1.0; m[2] = 0.0; m[3] = 0.0
		else:
			m[2] = minf(m[2] + dt * 4.0, 1.0)
	_fail_t = maxf(_fail_t - dt, 0.0)
	_win_t = maxf(_win_t - dt, 0.0)
	_gob_hit = maxf(_gob_hit - dt, 0.0)
	_shake_t = maxf(_shake_t - dt, 0.0)
	_world_t = maxf(_world_t - dt, 0.0)
	if _toast_on() or (not _toasts.is_empty() and not is_visible_in_tree()):
		if _toasts[0].size() < 3 and not is_visible_in_tree():
			_toasts[0].append(true)
			on_hidden_flash.call(str(_toasts[0][0]))
		_toasts[0][1] -= 0.0 if covered else dt
		if _toasts[0][1] <= 0.0:
			_toasts.pop_front()
	if not _chest.is_empty():   # 보물상자 낙하·튕김·열림
		_chest[2] += dt
		_chest[1] += 1400.0 * dt if _chest[2] >= 0.0 else 0.0
		var ny: float = _chest[0].y + (_chest[1] * dt if _chest[2] >= 0.0 else 0.0)
		var floor_y := _ground()
		if ny > floor_y:
			ny = floor_y
			_chest[1] = -absf(_chest[1]) * 0.35 if absf(_chest[1]) > 120.0 else 0.0
		_chest[0].y = ny
		if _chest[2] >= 0.7 and _chest[2] - dt < 0.7:
			for k in range(18):
				_sparks.append([_chest[0] + Vector2(24, -10), Vector2(randf_range(-200, 200), randf_range(-340, -120)), 0.9])
			for k in range(4 if _coins.size() < 40 else 0):
				_coins.append([_chest[0] + Vector2(24, -10), Vector2(randf_range(-160, 160), randf_range(-300, -160)), 0.0])
		if _chest[2] > 1.8:
			_chest = []
	var cpt: float = float(info.get("cp_val", 0.0))   # 전투력 롤링 — 로그 눈금으로 약 0.6초에 목표값 도달
	if _cp_shown <= 0.0 or cpt <= 0.0:
		_cp_shown = cpt
	else:
		_cp_shown = exp(lerpf(log(_cp_shown), log(cpt), minf(1.0, dt * 8.0)))
		if absf(_cp_shown - cpt) / cpt < 0.002:
			_cp_shown = cpt
	if _world_t <= 0.0 and _win_t <= 0.0 and not covered:
		_banner_t = maxf(_banner_t - dt, 0.0)
		if _banner_t <= 0.0 and not _banner_q.is_empty():
			banner(_banner_q.pop_front())
	if _banner_t <= 0.0:
		_warn_t = maxf(_warn_t - dt, 0.0)
	_slash_t = maxf(_slash_t - dt, 0.0)
	_atk_t = maxf(_atk_t - dt, 0.0)
	_foe_step(dt)
	_run = move_toward(_run, 1.0 if info.get("dash", false) and not in_contest() else 0.0, dt * 3.0)
	_pace = lerpf(_pace, 0.0 if info.get("boss", false) and _run <= 0.0 else 30.0 + 330.0 * _run, minf(1.0, dt * 4.0))
	_scroll += _pace * dt
	if info.get("boss", false):
		_boss_time = float(info.get("boss_lim", BOSS_TIME)) - float(info.get("boss_t", 0.0))
		var bhp := 1.0 - float(info.get("boss_dmg", 0.0))
		_boss_hp = bhp if bhp > _boss_hp else move_toward(_boss_hp, bhp, dt * maxf(0.1, (_boss_hp - bhp) * 10.0))
		if int(info.get("boss_fails", 0)) > _fails_seen:
			_fail_t = 2.0
			_warn_t = 0.0   # 등장 띠와 겹치지 않게
			_fail_new = _fail_g != int(info.get("g", 0))
			_fail_g = int(info.get("g", 0))
			if _fail_new:   # 넘어진 용사 옆에 새 피해가 뜨지 않게
				_floats = _floats.filter(func(f): return f.size() <= 5)
			if on_fail.is_valid():
				on_fail.call()
	_fails_seen = int(info.get("boss_fails", 0))
	if _dmg_t >= (0.25 if info.get("dash", false) else 0.55) and not _slain and not (_fail_new and _fail_t > 1.0):
		_dmg_t = 0.0
		_slash_t = SLASH_T
		_slash_up = not _slash_up
		_atk_t = 0.12   # 피해 숫자가 뜰 때마다 검을 내지르고 앞 몬스터가 번쩍임
		var cst: Array = info.get("stats", [0, 0, 0, 0])   # 실제 치명 확률로, 100% 를 넘으면 2중·3중…
		var ck := PlayerGame.crit_hits(cst[2], randf())
		var hit := NumFmt.korean(floorf(float(info.get("dmg_avg", 0.0)) * PlayerGame.crit_hit_mult(cst, ck) * randf_range(0.9, 1.1) + 1.0))
		var ccol: Color = [Color(1, 1, 1), Color(1, 0.86, 0.2), Color(1, 0.52, 0.1), Color(1, 0.24, 0.24), Color(1, 0.35, 0.95)][mini(ck, 4)]
		if not info.get("dash", false):   # 타격음 (질주 중엔 너무 잦아서 생략)
			sfx.call("hit")
		# 치명타는 "치명!" 붙여 크고 주황-빨강, 일반은 흰색 — 위아래로 더 넓게 흩뿌려 겹침 줄임
		_dmg_lane = (_dmg_lane + 1) % 2
		var normal: bool = not info.get("boss", false) and not in_contest()
		if normal:
			_aim %= _mon_n()
			_hit_i = _aim
		var dpos := Vector2(size.x * 0.68 + 24.0 * _dmg_lane - 12.0, size.y * (0.62 if _narrow() else 0.5))
		if normal and _mon_top[_hit_i] != Vector2.ZERO:
			dpos = _mon_top[_hit_i]
		_add_dmg(hit, dpos, ccol, 24 if ck == 0 else 32 + 3 * mini(ck, 4))
		if normal:
			_hit_mon()
	for sp in _sparks:
		sp[1].y += 500.0 * dt
		sp[0] += sp[1] * dt
		sp[2] -= dt
	_sparks = _sparks.filter(func(sp): return sp[2] > 0.0)
	for pf in _poofs:
		pf[1] += dt
	_poofs = _poofs.filter(func(pf): return pf[1] < 0.45)
	var target := Vector2(size.x * 0.70, -12.0)   # 상단 바의 골드 칩 방향 (전투 화면 위쪽 밖)
	for c in _coins:
		c[2] += dt
		if c[2] < 0.35:
			c[1].y += 700.0 * dt   # 튀어 오름
		else:
			c[1] = c[1].lerp((target - c[0]).normalized() * 1100.0, minf(1.0, 8.0 * dt))   # 칩으로 빨려 감
		c[0] += c[1] * dt
	_coins = _coins.filter(func(c): return c[0].y > -10.0 and c[2] < 2.0)
	for f in _floats:
		f[1] -= dt
	_floats = _floats.filter(func(f): return f[1] > 0.0)
	queue_redraw()


func _gold_icon() -> Texture2D:
	if not _cache.has("_gold"):
		_cache["_gold"] = UiTheme.icon("res://assets/icons/cur_gold.png")
	return _cache["_gold"]


func _tex(name: String) -> Texture2D:   # 픽셀 아트 PNG 캐시 로드
	if not _cache.has(name):
		_cache[name] = _px(name) if ResourceLoader.exists("res://assets/pixel/px_%s.png" % name) else UiTheme.sprite(name, true)
	return _cache[name]


const DOT_UP := 4   # 도트를 키워 두는 배수. 여섯 배는 전투 그림만 81MB, 네 배면 36MB 이고 가로 1080 화면에서도 같게 보임


func _px(name: String, lh := 0) -> Texture2D:   # 전투용 도트 (tools/illust_to_pixel.py battle). DOT_UP 배로 키워 두어 어떤 배율에서도 도트가 고름. lh: 논리 높이 (0 이면 일러스트와 같게)
	var img: Image = (load("res://assets/pixel/px_%s.png" % name) as Texture2D).get_image()
	if lh == 0:
		lh = roundi((load("res://assets/art/%s.png" % name.trim_suffix("_big")) as Texture2D).get_height() / 10.0)
	var sz := img.get_size()
	img.resize(sz.x * DOT_UP, sz.y * DOT_UP, Image.INTERPOLATE_NEAREST)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	var s := float(lh) / (sz.y - 2)   # 도트 테두리 두 줄은 크기에서 뺌
	t.set_size_override(Vector2i(roundi(sz.x * s), roundi(sz.y * s)))
	return t


var _idle_n := 0   # 올려 둔 숨쉬기 장면 수


# 숨 쉬는 도트 (tools/gen_breathe.py): 발은 그대로, 몸만 오르내림. 가로 6장, 원래 그림보다 양옆 6·위 8 도트 넓음
# r = 원래 그림을 그리던 자리 (폭이 음수면 좌우 뒤집기), ph = 0~1 되풀이
func _idle(nm: String, r: Rect2, ph: float, col := Color.WHITE) -> bool:
	var path := "res://assets/pixel/idle/%s.png" % nm
	var i := int(fposmod(ph, 1.0) * 6.0)
	var key := "idle_%s_%d" % [nm, i]
	if not _cache.has(key):
		_cache[key] = null
		if ResourceLoader.exists(path):
			var all: Image = (load(path) as Texture2D).get_image()
			var fw := all.get_width() / 6
			var img := all.get_region(Rect2i(i * fw, 0, fw, all.get_height()))
			img.resize(fw * DOT_UP, all.get_height() * DOT_UP, Image.INTERPOLATE_NEAREST)
			img.generate_mipmaps()
			_cache[key] = ImageTexture.create_from_image(img)
			_idle_n += 1
	var t: Texture2D = _cache[key]
	if t == null:
		return false
	var a := Vector2(t.get_size()) / DOT_UP   # 여백까지 도트 수
	var u := Vector2(absf(r.size.x) / (a.x - 12.0), r.size.y / (a.y - 8.0))
	draw_texture_rect(t, Rect2(r.position - Vector2(6.0, 8.0) * u, a * u * Vector2(signf(r.size.x), 1.0)), false, col)
	return true


const RANKS := [["청동", Color("d08a4e")], ["강철", Color("9fb4c8")], ["은빛", Color("e6f0ff")], ["황금", Color("ffcf4a")], ["백금", Color("8ff0e0")], ["홍옥", Color("ff5a6e")], ["창공", Color("5aa8ff")], ["금강", Color("b9f3ff")], ["별빛", Color("c08aff")], ["전설", Color("ff9a3c")]]   # 승급 10단마다


static func rank_text(t: int) -> String:   # 10단부터는 모험단 이름으로
	return "승급 %d단" % t if t < 10 else "%s %d단" % [RANKS[mini(t / 10, RANKS.size()) - 1][0], t]


func _rank_glow(c: Vector2, r: float) -> void:   # 영웅 발밑의 승급 빛
	var t := int(info.get("tier", 0)) / 10
	if t > 0:
		var col: Color = RANKS[mini(t, RANKS.size()) - 1][1]
		_glow(c, r * 1.15, Color(col, 0.95), 0.32)
		draw_set_transform(_shake_at + c, 0.0, Vector2(1.0, 0.3))
		draw_arc(Vector2.ZERO, r * 0.72, 0.0, TAU, 40, Color(col, 1.0), 4.0, true)
		draw_set_transform(_shake_at)


func _ground() -> float:   # 싸우는 자리의 바닥 높이 (크게 볼 때는 화면 가운데 쪽)
	return size.y - maxf(100.0 if low() else 90.0, 64.0 + (size.y - 600.0) * 0.58)   # 메뉴를 연 낮은 화면은 발이 스킬 칸에 닿지 않게


func _draw_goblin(w: float, ground: float, k: float) -> void:   # 보물 고블린이 앞쪽을 뛰어다님 (누르면 on_goblin)
	_gob_r = Rect2()
	if not info.get("goblin", false) or in_contest():
		return
	var t := _tex("mon_goblin_1")
	var gh := 74.0 * k
	var gy := ground + (26.0 if low() else 44.0) * k   # 큰 화면에서는 영웅 앞줄보다 아래로
	var gw := gh * t.get_width() / t.get_height()
	var at := Vector2(w * (0.66 + 0.2 * sin(_t * 1.1)), gy - absf(sin(_t * 9.0)) * 12.0 * k)
	var face := 1.0 if cos(_t * 1.1) > 0.0 else -1.0
	draw_ellipse_shadow(Vector2(at.x, gy), 26.0 * k)
	_glow(at - Vector2(0, gh * 0.5), gh * 0.75, Color(1.0, 0.8, 0.25, 0.5 + 0.2 * sin(_t * 6.0)))
	_gob_r = Rect2(at.x - gw / 2.0, at.y - gh, gw, gh)
	draw_texture_rect(t, Rect2(_gob_r.position, Vector2(gw * face, gh)), false, HIT_LIT if _gob_hit > 0.0 else Color(1.25, 1.1, 0.6))


func _draw_floats(font: Font, w: float, dmg: bool) -> void:
	var ct_over: bool = in_contest() and float(_ct["t"]) >= _ct_len() - CT_END
	for f in _floats:
		if (f.size() > 5) != dmg:
			continue
		if (ct_over or not opt["dmg"]) and f.size() > 5:
			continue
		if (_toast_on() or in_contest() or maxf(maxf(_warn_t, _fail_t), maxf(_banner_t, _win_t)) > 0.0 or not _cfx.is_empty()) and (f[0].ends_with("처치!") or f[0].ends_with("격파!")):
			continue
		var p: Vector2 = f[2]
		var c: Color = f[3]
		c.a = clampf(f[1] * (5.0 if f.size() > 5 else 2.0), 0.0, 1.0)
		var fp := Vector2(minf(p.x, w - 84.0 - font.get_string_size(Lang.s(f[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, f[4]).x), p.y - (1.2 - f[1]) * 34.0)
		var ffs: int = f[4]
		if f.size() > 5:   # 피해 숫자: 가운데 맞춤, 처음에 톡 커졌다 줄어듦
			var fage: float = DMG_T - f[1]
			ffs = int(f[4] * (1.0 + 0.35 * clampf(1.0 - fage / 0.1, 0.0, 1.0)))
			var fw := font.get_string_size(Lang.s(f[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, ffs).x
			fp = Vector2(minf(p.x - fw / 2.0, w - 84.0 - fw), p.y - fage * DMG_V)
			c.a *= clampf((fp.y - ffs * 0.8 - _dmg_top()) / 20.0, 0.0, 1.0)   # 알림·단추에 닿기 전에 사라짐
		var oc := Color(0.03, 0.03, 0.08)   # 검은 외곽선 (하늘·몬스터 위에서도 읽힘). 피해 숫자는 영웅(24 미만)가 남색, 치명타(24 초과)가 제 색의 어두운 톤
		if f.size() > 5 and f[4] != 24:
			oc = Color("12305c") if f[4] < 24 else c.darkened(0.8)
		draw_string_outline(font, fp + Vector2(0, 1), Lang.s(f[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, ffs, (10 if f.size() > 5 else 7) if f[4] < 24 else 12, Color(oc, c.a))
		draw_string(font, fp + Vector2(0, 2), Lang.s(f[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, ffs, c.darkened(0.45))   # 글자 아래 두께
		draw_string(font, fp, Lang.s(f[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, ffs, c)


func _draw() -> void:
	var shk := Vector2.ZERO   # 중간에 그림을 기울인 뒤 흔들림으로 되돌리려고 보관
	if _shake_t > 0.0 and opt["shake"]:   # 화면 흔들림 (상단 정보 글은 흔들지 않음)
		shk = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 10.0 * (_shake_t / 0.25)
		draw_set_transform(shk)
	_shk = shk
	var w := size.x
	var h := size.y
	var wd: int = clampi(int(info.get("world", 1)), 1, 10) if not in_contest() else int(_ct["bg"])
	var dash: bool = info.get("dash", false) and not in_contest()
	var ground := _ground()   # 상자·연기도 같은 바닥을 쓰게 함수로
	var k := clampf(h / 300.0, 1.0, 1.9) * (0.94 if h < 500.0 else 1.0)   # 전투 화면이 커지면 캐릭터·몬스터·산도 같이 키움 (기준 높이 300)
	if _narrow():   # 세로 화면 — 높이만 보고 키우면 좁은 폭에 일행·몬스터가 안 들어감, 폭 기준(600)으로도 제한
		k = clampf(w / 450.0, 1.0, 1.95) if h >= 700.0 else clampf(minf(k, w / 600.0), 1.0, 1.9)
	var pxs := maxf(get_screen_transform().get_scale().x, 0.01)   # 도트 한 칸이 화면 픽셀에 딱 맞게
	_dot = maxf(1.0, roundf(1.5 * k * pxs)) / pxs
	var bgk := "%d" % wd
	if not in_contest():
		bgk += ["", "b", "c"][zone_part(int(info.get("g", 1)))]   # 10월드도 마지막 구역은 원래의 붉은 달
	if bgk != _bg_key:
		_bg_old = _bg_tex
		_bg_t = _t
		_bg_key = bgk
		_bg_tex = UiTheme.backdrop(wd, bgk.trim_prefix(str(wd)))
	var bgt := _bg_tex
	var bgw := bgt.get_width() * h / bgt.get_height()
	_bg_at = {"tex": bgt, "old": _bg_old, "a": 1.0 - (_t - _bg_t) * (4.0 if in_contest() else 1.0), "off": maxf((bgw - w) / 2.0, 0.0) if in_contest() else _scroll, "w": w, "h": h, "up": ease(float(_ct.get("up", 0.0)), 2.0)}
	_bg_ci.position = shk
	_bg_ci.size = size   # 크기가 0이면 흔들려 밀릴 때 화면 밖으로 여겨 그리지 않음
	_bg_ci.queue_redraw()
	if _bg_at["up"] > 0.0:   # 층 사이 바닥
		draw_rect(Rect2(0, h - _bg_at["up"] * h - 14.0, w, 28), Color(0.07, 0.07, 0.14))
	draw_polygon(PackedVector2Array([Vector2(0, ground - 30.0 * k), Vector2(w, ground - 30.0 * k), Vector2(w, h), Vector2(0, h)]), PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.3), Color(0, 0, 0, 0.3)]))   # 발밑부터 어둡게
	for wi in range(16 if _run > 0.0 else 0):   # 질주 바람 줄: 영웅 뒤에, 양끝은 흐리게
		var wl := (60.0 + 26.0 * (wi % 5)) * k
		var wx := w - fmod(_scroll * (3.0 + 0.5 * (wi % 3)) + wi * 211.0, w + wl)
		var wy := ground - (190.0 - fmod(wi * 73.0, 230.0)) * k
		draw_polyline_colors(PackedVector2Array([Vector2(wx, wy), Vector2(wx + wl * 0.5, wy), Vector2(wx + wl, wy)]), PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.22 * _run), Color(1, 1, 1, 0.0)]), 2.0)
	for layer in []:
		var tx := _tex("%s_%d" % [layer[0], wd])
		var tw: float = tx.get_width() * layer[1] * k
		var th: float = tx.get_height() * layer[1] * k
		var off := fmod(_t * layer[2] * (3.0 if dash else 1.0), tw)
		var x0 := -off
		while x0 < w:
			draw_texture_rect(tx, Rect2(x0, ground - th + 6, tw, th), false)
			x0 += tw
	if wd in [2, 4, 5, 6, 8, 9, 10]:
		for pi in range(28):
			var sx := fmod(float(pi) * 0.618, 1.0) * w
			var sy := fmod(float(pi) * 0.377, 1.0) * ground
			var spd := 18.0 + float(pi % 5) * 7.0
			var py := fmod(sy + spd * _t, ground) if wd in [2, 4] else ground - fmod(ground - sy + spd * _t, ground)   # 밀림 잎도 내림
			var px := fmod(sx + sin(_t * 0.8 + pi) * 12.0 - (30.0 * _t if dash else 0.0), w)
			if px < 0.0:
				px += w
			if wd == 4:
				_glow(Vector2(px, py), (3.5 + float(pi % 3) * 1.5) * k, Color(1, 1, 1, 0.95))
			elif wd == 2:   # 나뭇잎 — 흔들리며 떨어지는 초록 잎 (가로로 긴 사각형, 들쭉날쭉)
				if pi % 2 == 0:
					var lw := (4.0 + 2.0 * sin(_t * 2.0 + pi)) * k
					var la := _t * 1.6 + pi
					var ld := Vector2(cos(la), sin(la) * 0.7) * lw
					var ln_ := ld.orthogonal() * 0.42
					var lp := Vector2(px, py)
					draw_colored_polygon(PackedVector2Array([lp - ld, lp - ld * 0.3 + ln_, lp + ld * 0.4 + ln_ * 0.8, lp + ld, lp + ld * 0.4 - ln_ * 0.8, lp - ld * 0.3 - ln_]), Color(0.45 + 0.08 * (pi % 4), 0.72, 0.28, 0.9))
					draw_line(lp - ld, lp + ld, Color(0.85, 0.95, 0.55, 0.7), 1.0, true)
			elif wd in [8, 9]:   # 혼불 — 희미하게 깜빡이며 떠오르는 보랏빛 점
				if pi % 2 == 1:
					var ga := 0.45 + 0.5 * absf(sin(_t * 1.5 + pi))   # 더 밝게
					_glow(Vector2(px, py), 9.0 * k, Color(0.75, 0.5, 1.0, ga * 0.6))
					_glow(Vector2(px, py), 3.6 * k, Color(0.95, 0.85, 1.0, ga))
			elif wd == 5:
				draw_arc(Vector2(px, py), (2.0 + float(pi % 3)) * k, 0.0, TAU, 20, Color(0.7, 1.0, 1.0, 0.6), 1.5, true)
			else:
				_glow(Vector2(px, py), 4.5 * k, Color(1.0, 0.55 + 0.1 * float(pi % 3), 0.15, 0.5 + 0.5 * absf(sin(_t * 3.0 + pi))))
	var gt := _tex("ground_%d" % mini(wd, 10))   # 11 은 리그 경기장 (땅은 배경 그림에 포함)
	var gx := w   # 땅은 배경 그림에 포함
	while gx < w:
		draw_texture_rect(gt, Rect2(gx, ground, 64, h - ground), false)
		gx += 64.0
	# 배경 소품 층 (나무·바위·덤불, 월드별 색) — 산과 땅 사이 속도로 흘러감
	var period := 560.0 * k
	var px0 := w   # 나무·바위도 배경 그림에 포함
	while px0 < w:
		for pr in [["tree", 0.0], ["bush", 150.0], ["rock", 280.0], ["tree", 380.0], ["bush", 470.0]]:
			var pt := _tex("prop_%s_%d" % [pr[0], wd])
			var ps := (8.0 if pr[0] == "tree" else 4.0) * k   # 나무는 크게
			var pw := ps * pt.get_width()
			var ph := ps * pt.get_height()
			draw_texture_rect(pt, Rect2(px0 + pr[1] * k, ground - ph + 6, pw, ph), false, Color(0.85, 0.85, 0.9))   # 살짝 어둡게 (뒤쪽 느낌)
		px0 += period
	var bob := sin(_t * 14.0) * 3.0 if dash else 0.0   # 서 있을 때는 숨쉬기(_idle)로
	var blocked: bool = info.get("blocked", false) and not in_contest()
	var lunge := maxf(0.0, sin(_t * 3.0)) * 22.0   # 막힌 보스전에서도 싸움
	var hx := (w * 0.27 if not _narrow() else 122.0 + 172.0 * k) + lunge   # 세로 화면 — 맨 뒤 영웅(용사 왼쪽 150k)가 왼쪽 버튼 열(폭 ~130) 오른쪽에 오게
	if h >= 700.0:
		hx = w * 0.40 + lunge
	if in_contest() and int(_ct.get("waves", 1)) > 1 and not _ct_over():   # 다음 팀은 왼쪽에서 뛰어듦
		hx -= w * 0.35 * maxf(0.0, 1.0 - _ct_wave() * (_ct_len() - CT_END) / int(_ct["waves"]) / 0.18)
	# 함께 싸우는 영웅(뒤)·펫(앞) — 뽑은 것 중 최고 등급, 발밑에 등급 색 오라 + 등급 이름
	var allies: Array = info.get("allies", [])
	var team: Array = info.get("team", []).duplicate()   # 편성한 영웅(최대 5)·펫
	var front: Array = []   # 펫 앞의 마지막 = 편성 첫 칸. 맨 앞에 섬
	for fi in range(team.size() - 1, -1, -1):
		if not team[fi][2]:
			front = team.pop_at(fi)
			break
	var many := team.filter(func(x): return not x[2]).size() > 3
	var tpos := [[-126.0, -22.0], [-176.0, 8.0], [-74.0, 6.0], [-130.0, 24.0]]
	# 자리 / [x, y] 영웅 차례로, 끝이 펫. 마지막 영웅(탱커)가 맨 앞
	if many:
		tpos = [[-116.0, -26.0], [-174.0, -22.0], [-216.0, 6.0], [-142.0, 14.0], [-74.0, 6.0], [-104.0, 28.0]]
	if h >= 700.0:   # 크게 볼 때는 아래 바닥이 넓어 앞뒤로 더
		tpos = [[-66.0, -22.0], [-116.0, 8.0], [-70.0, 48.0], [2.0, 62.0]]
		if many:
			tpos = [[-58.0, -30.0], [-110.0, -14.0], [-128.0, 24.0], [-88.0, 58.0], [-50.0, 24.0], [2.0, 62.0]]
	var last := tpos.size() - 1
	if h < 500.0:   # 낮은 화면: 펫이 스킬 칸 뒤로 숨지 않게
		tpos[last][1] = 12.0
	var order := range(team.size())   # 뒤에 선 영웅부터 그림
	var slot_of := func(i: int) -> int: return last if team[i][2] else mini(i, last - 1)
	order.sort_custom(func(a, b): return tpos[slot_of.call(a)][1] < tpos[slot_of.call(b)][1])
	var shots: Array = []   # 영웅 공격 탄 [출발점, 등급 색, 순번] — 몬스터 위에 그림
	for ti: int in order:
		var tm: Array = team[ti]
		var slot: int = slot_of.call(ti)
		if not _cache.has(tm[0]):
			var pn: String = tm[0].get_file().get_basename()
			_cache[tm[0]] = _px(pn, 30 if tm[2] else 48) if ResourceLoader.exists("res://assets/pixel/px_%s.png" % pn) else UiTheme.icon(tm[0], 30 if tm[2] else 48)
		var tt: Texture2D = _cache[tm[0]]
		var tsz: float = (float(tm[3]) if tm.size() > 3 else 1.9) * k * (1.0 if tm[2] else 1.15)   # 영웅 도트는 배율을 따로 (일러스트 기반 25x38)
		var tx: float = maxf(hx + tpos[slot][0] * k, tsz * tt.get_width() / 2.0 + 4.0) + maxf(0.0, sin(_t * 3.0 + 1.5 + ti)) * 14.0
		var ty: float = ground + tpos[slot][1] * k - (absf(sin(_t * 12.0 + ti * 2.0)) * 4.0 if dash else 0.0)
		var tcol: Color = tm[1]
		_glow(Vector2(tx, ty + 8), 24.0 * k, Color(tcol, 0.7 + 0.2 * absf(sin(_t * 3.0))), 0.35)
		if tm.size() > 4 and tm[4] != null:   # 스킬 쓰는 동안 역할 색으로 빛남
			_aura(Vector2(tx, ty + 6), tsz * tt.get_height() * 0.95, tm[4], 9, k)
		draw_ellipse_shadow(Vector2(tx, ty + 8), 11.0 * k)
		if not tm[2]:
			_rank_glow(Vector2(tx, ty + 8), 40.0 * k)
			_foot_fx(1 + slot, Vector2(tx, ty + 8))
		var ap := fmod(_t * 0.7 + ti * 0.37, 1.0)   # 탄을 던지는 순간 몸을 젖혔다 앞으로 내지름 (탄과 같은 박자)
		var lean := 0.0
		if _ct_over():
			lean = 0.0
		elif ap > 0.86:
			lean = -(ap - 0.86) / 0.14 * 0.5
		elif ap < 0.22:
			lean = lerpf(1.0, 0.0, ap / 0.22)
		draw_set_transform(shk + Vector2(tx + lean * 16.0 * k, ty + 10), lean * 0.2)
		var trc := Rect2(-tsz * tt.get_width() / 2.0, -tsz * tt.get_height(), tsz * tt.get_width(), tsz * tt.get_height())
		var tlit := Color.WHITE.lerp(Color(1.3, 1.3, 1.25), maxf(lean, 0.0))
		if not _idle(tm[0].get_file().get_basename(), trc, _t * 0.55 + ti * 0.31, tlit):
			draw_texture_rect(tt, trc, false, tlit)
		draw_set_transform(shk)
		if not _ct_over():
			shots.append([Vector2(tx, ty - tsz * tt.get_height() * 0.5 + 10), tcol, ti, tm[5] if tm.size() > 5 else "wind star spark", tm[6] if tm.size() > 6 else ""])
	for ai in range(0):
		var al: Array = allies[ai]
		if int(al[0]) < 0:
			continue
		if not team.is_empty() and team.any(func(x): return x[2] == (ai == 1)):   # 편성한 쪽은 대표 그림 생략
			continue
		var at := _tex("ally_comp" if ai == 0 else "ally_pet")
		var asz := 4.0 * k
		var ax := hx - (150.0 if ai == 0 else 95.0) * k + (0.0 if blocked else maxf(0.0, sin(_t * 3.0 + 1.5 + ai)) * 14.0)
		var ab := absf(sin(_t * (12.0 if dash else 5.0) + ai * 2.0)) * 4.0
		var acol: Color = al[1]
		draw_circle(Vector2(ax, ground + 6), 20.0 * k, Color(acol, 0.25 + 0.15 * absf(sin(_t * 3.0))))
		draw_ellipse_shadow(Vector2(ax, ground + 8), 16.0 * k)
		draw_texture_rect(at, Rect2(ax - asz * at.get_width() / 2.0, ground - asz * at.get_height() + 10 - ab, asz * at.get_width(), asz * at.get_height()), false)
		# 등급 글자 (머리 위 → 발밑: 왼쪽 버프 칩과 겹치던 문제)
		var lp := Vector2(ax - 30.0, ground + 28)
		draw_string_outline(get_theme_default_font(), lp, Lang.s(al[2]), HORIZONTAL_ALIGNMENT_CENTER, 60, 12, 4, Color(0.03, 0.03, 0.08))
		draw_string(get_theme_default_font(), lp, Lang.s(al[2]), HORIZONTAL_ALIGNMENT_CENTER, 60, 12, acol.lightened(0.3))
	if _pw_t > 0.0:   # 강화: 발밑 고리와 솟는 빛기둥
		var pq := 1.0 - _pw_t / 0.7
		var pa := 1.0 - pq * pq
		_glow(Vector2(hx, ground + 6), (60.0 + 70.0 * pq) * k, Color(1.0, 0.85, 0.35, pa), 0.35)
		for ps: float in [-1.0, 1.0]:   # 가운데가 밝고 양옆과 위로 옅어지는 빛
			var px: float = hx + ps * 52.0 * k * (1.0 - 0.3 * pq)
			var pt0 := ground - 210.0 * k
			draw_polygon(PackedVector2Array([Vector2(hx, pt0), Vector2(px, pt0), Vector2(px, ground + 8), Vector2(hx, ground + 8)]),
				PackedColorArray([Color(1.0, 0.9, 0.5, 0.0), Color(1.0, 0.9, 0.5, 0.0), Color(1.0, 0.9, 0.5, 0.0), Color(1.0, 0.92, 0.55, 0.85 * pa)]))
		for pi in range(14):
			var pp := fmod(pq * 1.2 + pi * 0.618, 1.0)
			draw_circle(Vector2(hx + sin(pi * 2.4) * 52.0 * k, ground - 180.0 * k * pp), 4.5 * (1.0 - pp) + 1.0, Color(1.0, 0.95, 0.6, pa))
	_shake_at = shk
	_rank_glow(Vector2(hx, ground + 8), 58.0 * k)
	draw_ellipse_shadow(Vector2(hx, ground + 8), 30.0 * k)
	var stand: String = "hero" if front.is_empty() else front[0].get_file().get_basename()
	var swing := _atk_t > 0.0 and not _ct_over()
	var hpic := "hero_atk" if swing and stand == "hero" else stand   # 공격 그림이 없는 영웅은 앞으로 내지름
	var hurt := _hurt_t / HURT_T
	var hr := _hero_rect(hpic, Vector2(hx - hurt * 7.0 * k + (9.0 * k if swing and stand != "hero" else 0.0), ground + 10 + bob), k * 1.19)   # 어른 비율이라 조금 크게
	var hcol := Color.WHITE.lerp(Color(1.5, 0.6, 0.55), hurt)
	var lose: float = 0.0   # 대전에서 지면 무릎이 꺾이며 뒤로 넘어감
	if in_contest() and not _ct["win"]:
		lose = clampf((float(_ct["t"]) - _ct_len() + CT_END) / 0.35, 0.0, 1.0)
	elif _fail_t > 1.0 and _fail_new and not in_contest():   # 보스에게 처음 지면 넘어졌다가 다시 일어남
		lose = clampf((2.0 - _fail_t) / 0.25, 0.0, 1.0) * clampf((_fail_t - 1.0) / 0.25, 0.0, 1.0)
	if lose > 0.0:
		var pv := Vector2(hx, ground + 8.0)
		var la := -1.15 * lose * lose
		draw_set_transform(shk + pv - pv.rotated(la), la)
	_foot_fx(0, Vector2(hx, ground + 8.0))
	# 장비 오라 — 장비 최고 등급 색으로 용사 뒤가 빛남 (희귀 이상), 전설 이상은 빛 알갱이가 피어오름
	if front.size() > 4 and front[4] != null:   # 스킬 쓰는 동안 역할 색으로 빛남
		_aura(Vector2(hr.get_center().x, hr.end.y - 4.0 * k), hr.size.y * 0.95, front[4], 9, k)
	elif allies.size() > 2 and int(allies[2][0]) >= 2:
		var gk := int(allies[2][0])
		var gc: Color = allies[2][1]
		_aura(Vector2(hr.get_center().x, hr.end.y - 4.0 * k), hr.size.y * 1.05, gc, [0, 0, 0, 6, 10, 14][gk], k)
	for gi in range(2 if _run > 0.0 and lose <= 0.0 else 0):   # 질주 잔상
		_hero_draw(self, hpic, Rect2(hr.position - Vector2((36.0 - 18.0 * gi) * k * _run, 0), hr.size), Color(0.7, 0.85, 1.4, (0.16 + 0.14 * gi) * _run))
	if swing or not _idle(stand, hr, _t * 0.6, hcol):
		_hero_draw(self, hpic, hr, hcol)
	if front.size() > 5 and not _ct_over():
		shots.append([hr.get_center(), front[1], team.size(), front[5], front[6] if front.size() > 6 else ""])
	var gear: Array = info.get("gear", [])   # 편성한 장비·유물이 용사 앞에 세로로 떠다님
	for gi in range(0):
		if not _cache.has(gear[gi]):
			_cache[gear[gi]] = load(gear[gi])
		var gtx: Texture2D = _cache[gear[gi]]
		var gp := Vector2(hr.end.x + 14.0 * k + sin(_t * 2.0 + gi) * 3.0 * k, hr.position.y + hr.size.y * 0.3 + gi * 30.0 * k + sin(_t * 2.5 + gi) * 4.0 * k)   # 용사 앞쪽 세로 줄로 둥둥
		var gsz := 1.1 * k * gtx.get_width()
		draw_texture_rect(gtx, Rect2(gp - Vector2(gsz, gsz) / 2.0, Vector2(gsz, gsz)), false, Color(1, 1, 1, 0.9))
	if lose > 0.0:
		draw_set_transform(shk)
	# 용사 이름표·HP 막대 (장르 공통). 체력은 연출 — 평소 가득, 보스에 막히면 깎였다 회복을 반복
	var hp := 0.15 + 0.85 * _boss_time / float(info.get("boss_lim", BOSS_TIME)) if blocked and info.get("boss", false) else 1.0
	if in_contest():   # 레이드·탑·대전에서는 용사도 맞아 닳음 (지면 0)
		hp = 1.0 - (1.0 - float(_ct.get("left", 0.55)) if _ct["win"] else 1.0) * _ct_wave()   # left: 이기고 남는 체력. 다음 단계까지 여유가 적으면 아슬아슬하게
	hp = maxf(hp - _dip, minf(hp, 0.08))
	var top_y: float = hr.position.y + hr.size.y * HERO_PIC.get(hpic, PIC)[3] - 6.0 * k - 12
	_hp_bar(Rect2(hx - 34 * k, top_y, 68 * k, 7), hp, Color(0.3, 0.9, 0.35))
	if str(info.get("title", "")) != "" and not ((_toast_on() or not _cfx.is_empty()) and low()):   # 낮은 화면에서는 알림 띠, 스킬 띠와 자리가 겹침
		var tf := get_theme_default_font()
		var tw := tf.get_string_size(Lang.s(info["title"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		draw_string_outline(tf, Vector2(hx - tw / 2.0, top_y - 7), Lang.s(info["title"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 7, Color(0.03, 0.03, 0.08))
		draw_string(tf, Vector2(hx - tw / 2.0, top_y - 7), Lang.s(info["title"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, (info["title_col"] as Color).lightened(0.4))
	# 머리 위 이름은 너무 작아 읽히지 않고 왼쪽 위에 이미 있음
	var boss: bool = info.get("boss", false)
	if in_contest():
		_draw_ct(ground, k)
	elif boss and not _slain:
		var b_nm := boss_pic(int(info.get("g", 0)))
		var bt := _tex(boss_pic(int(info.get("g", 0))))   # 구역 보스는 제 그림
		var bx := w * 0.71
		var bkind: String = str(info.get("boss_kind", ""))   # 구역 보스(500마다)·월드 보스 — 빛 테두리, 월드 보스는 1.2배
		var bsc := 7.6 if bkind == "월드 보스" else 7.0
		if bkind == "":   # 일반 보스는 그 월드 몬스터를 크게 — 월드 전용 그림은 구역·월드 보스만
			var wbm: Array = zone_mons(int(info.get("g", 0)), wd)[WorldData.boss_no(int(info.get("g", 0))) % 3]   # 고정 4종(이 월드에 안 나오는 고블린·해골 등) 대신 이 월드 몬스터 3종을 돌아가며 거대하게
			b_nm = "mon_%s_%d_big" % wbm
			bt = _tex(b_nm)
			bsc = 7.5
		bsc = minf(bsc, w * (0.5 if h >= 700.0 else 0.42) / (k * bt.get_width()))   # 옆으로 넓은 보스(개구리 등)가 화면 밖이나 오른쪽 아이콘에 걸리지 않게
		var bw := bsc * k * bt.get_width()
		var bh := bsc * k * bt.get_height()
		draw_ellipse_shadow(Vector2(bx, ground + 8), 56.0 * k)
		if bkind == "" and wd >= DARK_WD:
			_glow(Vector2(bx, ground - bh * 0.5), maxf(bw, bh) * 0.75, BACK_LIT)
		if bkind != "":
			var gcol := Color(1.0, 0.25, 0.2) if bkind == "월드 보스" else Color(1.0, 0.8, 0.25)
			var pulse := 0.5 + 0.5 * sin(_t * 3.0)
			for gi in range(3):
				if gi == 0:
					_glow(Vector2(bx, ground - bh * 0.45), bh * (0.8 + 0.05 * pulse), Color(gcol, 0.55))
		var hit := _atk_t > 0.0   # 피격 — 흰색 번쩍임 + 뒤로 밀림
		_b_pic = bt   # 오른쪽에서 밀고 들어옴
		_b_big = bkind != ""
		var bdx := pow(1.0 - _bin, 2.0) * w * 0.5
		_b_rect = Rect2(bx - bw / 2.0 + bdx, ground - bh + 10, bw, bh)   # 들어오다 잡히면 그 자리에서 쓰러짐
		_b_tint = ZONE_TINT[wd - 1] if bkind == "구역 보스" else Color.WHITE
		if _rage() and not dash:
			var rp := 0.5 + 0.5 * sin(_t * 9.0)
			_glow(Vector2(bx, ground - bh * 0.45), maxf(bw, bh) * (0.7 + 0.06 * rp), Color(1.0, 0.16, 0.08, 0.35 + 0.25 * rp))
			_b_tint *= Color(1.25, 0.72, 0.68).lerp(Color.WHITE, 0.4 * rp)
		var blean := foe_lean(_foe_phase(0)) * _bin if not dash else 0.0
		bdx -= blean * 36.0 * k
		_tilt(shk, Vector2(bx + bdx, ground + 8.0), blean * -0.09)
		var brc := Rect2(bx - bw / 2.0 + bdx + (6.0 * k if hit else 0.0), ground - bh + 10, -bw, bh)
		if not _idle(b_nm, brc, _t * 0.5, HIT_LIT * _b_tint if hit else _b_tint):
			draw_texture_rect(bt, brc, false, HIT_LIT * _b_tint if hit else _b_tint)
		draw_set_transform(shk)
		var lbt := maxf(ground - bh, 76.0)
		var lshort := ground - bh < 76.0   # 띠가 낮을 때는 이름 줄을 그릴 자리가 없어 HP 막대만
		if lshort:
			lbt = 60.0   # 낮은 띠에서는 막대를 아래 테두리(가려짐) 대신 위 글자들 바로 아래 빈 줄(50~58)에
		var lbx := bx - 60 * k   # 이름·막대 x (오른쪽으로 밀면 [캐릭터 정보] 버튼에 가려 그대로)
		var btxt := ("[%s] " % bkind if bkind != "" else "") + "%s  %d초" % [_boss_label(info), ceili(_boss_time)]   # 일반 보스 이름을 그림 속 몬스터에 맞춤 / 구역/월드 보스 표시 (금·빨강)
		var lname := false   # 동전·피해 숫자에 가리던 이름은 위쪽 보스 막대로
		if lname: draw_string_outline(get_theme_default_font(), Vector2(lbx, lbt - 16), Lang.s(btxt), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0.03, 0.03, 0.08))
		if lname: draw_string(get_theme_default_font(), Vector2(lbx, lbt - 16), Lang.s(btxt), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, (Color(1.0, 0.45, 0.4) if bkind == "월드 보스" else UiTheme.GOLD) if bkind != "" else Color.WHITE)
	elif not boss:
		var wmons := zone_mons(int(info.get("g", 0)), wd)   # 도감·개방 창과 같은 목록 (MON_SHAPES + MON_SWAP)
		for i: int in ([3, 4, 1, 0, 2] if h >= 700.0 else [0, 1, 2]):
			var mnn: Array = wmons[(i + 1) % 3 if i > 2 else i]
			var mnm: String = mnn[0]
			var mt := _tex("mon_%s_%d" % mnn)
			var mx := w * ((0.55 if not _narrow() else 0.6) + 0.13 * i)   # 확대 후 겹침 방지로 간격 확대 / 세로 화면은 용사가 오른쪽으로 온 만큼 0.6 부터
			if _narrow():
				mx = w * (0.59 + 0.115 * i)
			var mg := ground   # 몬스터마다 다른 바닥 높이
			if h >= 700.0:
				mx = w * [0.62, 0.79, 0.88, 0.7, 0.92][i]
				mg += [14.0, -12.0, 48.0, -50.0, -46.0][i] * k
			var mw := 4.0 * k * mt.get_width()
			var mh := 4.0 * k * mt.get_height()
			var j := absf(sin(_t * 4.0 + i * 1.7)) * 6.0   # 아래에서 떠 있는 것만 씀
			var fly := 30.0 * k if mnm in ["bat", "fish", "cloud", "flame", "bee", "skybird", "jelly", "gargoyle", "deye"] else 0.0   # 가고일도 떠 있음 / 꿀벌·하늘새·해파리도 떠 있음 / 교체된 몬스터 기준 (구름 정령도 떠 있음)
			if i > 2:   # 뒷줄은 작게
				mw *= 0.8
				mh *= 0.8
			mx = minf(mx, w - mw * 0.5 - 6.0)
			var ms: Array = _mons[i]   # 오른쪽에서 걸어 들어오고, 쓰러지면 뒤로 튕기며 사라짐
			var dq: float = 1.0 - ms[3] / DIE_T if ms[3] > 0.0 else 0.0
			_mon_top[i] = Vector2(mx, mg - mh - 14.0 - fly)
			_mon_mid[i] = Vector2(mx, mg - mh * 0.5 - fly)
			mx += (1.0 - ms[2]) * 90.0 * k + dq * 40.0 * k
			fly += sin(dq * PI) * 26.0 * k
			var mlean: float = foe_lean(_foe_phase(i)) * ms[2] * (1.0 - dq) if i < 3 and not dash else 0.0   # 앞줄만 덤빔
			mx -= mlean * (maxf(0.0, mx - hx) * 0.45 if mlean > 0.0 else 16.0 * k)
			var mal: float = (1.0 - dq * dq) * minf(1.0, ms[2] * 2.0)
			if mal > 0.5:
				draw_ellipse_shadow(Vector2(mx, mg + 8), 22.0 * k)
				if wd >= DARK_WD:
					_glow(Vector2(mx, mg - mh * 0.5 - fly), maxf(mw, mh) * 0.75, BACK_LIT)
			var hit := _atk_t > 0.0 and i == _hit_i and dq < 0.35   # 차례로 맞음 / 맨 앞 몬스터 피격 번쩍임·밀림
			var mrc := Rect2(mx - mw / 2.0 + (8.0 * k if hit else 0.0), mg - mh + 10 - (j if fly > 0.0 else 0.0) - fly, -mw, mh)
			var mlit := Color(HIT_LIT, mal) if hit else Color(1, 1, 1, mal)
			_tilt(shk, Vector2(mx, mg + 8.0), mlean * -0.16)
			if not _idle("mon_%s_%d" % mnn, mrc, _t * 0.7 + i * 0.37, mlit):
				draw_texture_rect(mt, mrc, false, mlit)
			draw_set_transform(shk)
			if dq == 0.0 and ms[2] >= 0.5:
				_hp_bar(Rect2(mx - 18 * k, mg - mh - 10 - fly, 36 * k, 6), ms[1], Color(0.9, 0.25, 0.25))
	if _bdie > 0.0 and _b_pic != null:   # 잡은 보스가 번쩍이고 뒤로 넘어가며 사라짐
		var bq := 1.0 - _bdie / BDIE_T
		var foot := Vector2(_b_rect.get_center().x + bq * 30.0 * k, _b_rect.end.y)
		draw_set_transform(shk + foot, bq * bq * 1.1)
		var bl := lerpf(2.2, 1.0, minf(1.0, bq * 4.0))
		draw_texture_rect(_b_pic, Rect2(-_b_rect.size.x / 2.0, -_b_rect.size.y, -_b_rect.size.x, _b_rect.size.y), false, Color(bl, bl, bl, 1.0 - bq * bq) * _b_tint)
		draw_set_transform(shk)
		if in_contest() or _b_big:   # 구역·월드 보스와 대전의 적은 쓰러질 때 크게 터짐 (일반 보스는 자주 나와 뺌)
			for bm: Array in [[0.0, 0.0, 0.3], [0.16, -0.26, 0.6], [0.3, 0.24, 0.45]]:
				_fx("px_boom", (bq - bm[0]) / 0.7, Vector2(_b_rect.get_center().x + _b_rect.size.x * bm[1], _b_rect.end.y - _b_rect.size.y * bm[2]))
	var ct := _gold_icon()
	if not _chest.is_empty() and _chest[2] >= 0.0:   # 보물상자
		var cht := _tex("chest_open" if _chest[2] >= 0.7 else "chest")
		var ca := clampf((1.8 - _chest[2]) * 3.0, 0.0, 1.0)
		var cs := 5.0
		if _chest[2] >= 0.7 and _chest[2] < 1.0:
			_glow(_chest[0] + Vector2(24, -20), 85.0 * (_chest[2] - 0.7) / 0.3 + 15.0, Color(1, 0.9, 0.4, 0.8 * ca))
		draw_texture_rect(cht, Rect2(_chest[0] - Vector2(0, cs * cht.get_height()), Vector2(cs * cht.get_width(), cs * cht.get_height())), false, Color(1, 1, 1, ca))
	for c in _coins:   # 골드 동전
		draw_texture_rect(ct, Rect2(c[0] - Vector2(10, 10), Vector2(20, 20)), false)
	# 편성 영웅이 적에게 탄을 쏨
	var tgt := Vector2(w * 0.64, ground - 36.0 * k)
	if not boss and not in_contest() and _mon_mid[_aim] != Vector2.ZERO:   # 영웅도 용사가 노리는 몬스터를 침
		tgt = _mon_mid[_aim]
	if _slain:
		shots.clear()
	for sh in shots:
		var ph := fmod(_t * 0.7 + sh[2] * 0.37, 1.0)
		var sfx_n: PackedStringArray = sh[3].split(" ")   # [색, 날아가는 모양, 맞는 모양]
		if ph >= 0.8 and float(_shot_ph.get(sh[2], 1.0)) < 0.8 and not info.get("dash", false):   # 영웅이 맞힌 피해도 작은 숫자로
			var strong: bool = sh[4] != ""   # 약점·특성·인연을 맞춘 영웅은 크게
			_add_dmg((Lang.s(sh[4]) + " " if strong else "") + NumFmt.korean(floorf(float(info.get("dmg_avg", 0.0)) * randf_range(0.25, 0.4) * (2.0 if strong else 1.0) + 1.0)), tgt + Vector2((int(sh[2]) % 4 - 1.5) * 44.0, randf_range(-10, 24) * k * 0.6), Color("ffd75e") if strong else Color("d6f0ff"), 26 if strong else 20)
		_shot_ph[sh[2]] = ph
		if ph < 0.8:
			var q := ph / 0.8
			var sp0: Vector2 = sh[0]
			var sway := 24.0 if ["wave", "arrow", "spear"].has(sfx_n[1]) else 60.0
			var arc := func(u: float) -> Vector2: return sp0.lerp(tgt, u) + Vector2(0, -sin(u * PI) * sway * k)
			var pos: Vector2 = arc.call(q)
			_fx("%s_%s" % [sfx_n[1], sfx_n[0]], fmod(_t * 1.6, 1.0), pos, (arc.call(q + 0.02) - pos).angle() if sway < 60.0 else 0.0, Vector2.ONE, 0.35 if hr.grow(30.0).has_point(pos) else 1.0)   # 용사 위를 지날 때는 비치게
		else:
			var on_ground: bool = ["bolt", "pillar"].has(sfx_n[2])
			_fx("%s_%s" % [sfx_n[2], sfx_n[0]], (ph - 0.8) / 0.2, tgt + Vector2(0, 26.0 * k if on_ground else 0.0))
	for sp in _sparks:
		draw_rect(Rect2(sp[0] - Vector2(_dot, _dot), Vector2(_dot, _dot) * 2.0), Color(1, 0.85, 0.3, clampf(sp[2] * 2.0, 0.0, 1.0)))
	var font := UiTheme.disp()
	var base := get_theme_default_font()   # 24 아래의 작은 글은 기울이지 않음
	if blocked and _fail_t <= 0.0 and _warn_t <= 0.0:
		if _narrow():   # 세로 화면 — 땅 기준 높이는 보스 이름·체력 막대와 겹침, 위쪽 알림 띠(y 92~132) 바로 아래로 (왼쪽 버튼 열 피함)
			pass
		else:
			draw_string(font, Vector2(0, ground - 150), Lang.s("반복 사냥 중"), HORIZONTAL_ALIGNMENT_CENTER, w, 26, Color(1, 0.4, 0.4))
	_draw_goblin(w, ground, k)
	if _slash_t > 0.0 and (not in_contest() or float(_ct["t"]) < _ct_len() - CT_END):
		_fx("slash_hero", 1.0 - _slash_t / SLASH_T, hr.get_center() + Vector2(26.0 * k + 12.0 * _dot + 24.0, 4.0 * k), 0.0, Vector2(0.85, -0.85) if _slash_up else Vector2(0.85, 0.85))
	for fh: Array in _foe_hits:
		var small: bool = fh[0] == "cut_blood"   # 보통 몬스터의 자국은 영웅을 가리지 않게 작고 옅게
		_fx(fh[0], fh[1] / 0.3, hr.get_center() + fh[2] * k, 0.0, Vector2(-1, 1) * (0.6 if small else 1.0), 0.75 if small else 1.0)
	_draw_floats(font, w, false)
	if tap_hint and (_hint_ms == 0 or Time.get_ticks_msec() - _hint_ms < 15000) and not low() and _cfx.is_empty() and _banner_t <= 0.0 and not in_contest() and not info.get("wall", false) and _flash_t <= 0.0 and not _toast_on() and not _floats.any(func(f): return f[4] >= 34) and maxf(_warn_t, maxf(_fail_t, _win_t)) <= 0.0 and not info.get("ended", false):
		if _hint_ms == 0:
			_hint_ms = Time.get_ticks_msec()
		# 탭 안내 — 풀밭 위 가운데, 깜빡임 / 엔딩 뒤(탭해도 진행 없음)엔 숨김
		var ha := 0.85 + 0.15 * sin(Time.get_ticks_msec() / 250.0)
		var thp := Vector2(0, size.y * 0.42)
		draw_string_outline(font, thp, Lang.s("화면을 눌러 공격!"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, 9, Color(0.03, 0.03, 0.08, ha))
		draw_string(font, thp, Lang.s("화면을 눌러 공격!"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, Color(1, 0.95, 0.5, ha))
	if h >= 700.0 and not info.get("next", []).is_empty() and not info.get("wall", false) and not in_contest() and not _toast_on() and maxf(maxf(_warn_t, _fail_t), maxf(maxf(_banner_t, _win_t), _world_t)) <= 0.0:   # 다음에 열리는 것
		var ny := 206.0
		var nt := Lang.s(info["next"][0])
		var ntw := font.get_string_size(nt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		var nic: String = info["next"][1]
		draw_texture_rect(UiTheme.icon(("res://assets/art/%s.png" if nic.begins_with("boss_") else "res://assets/icons/%s.png") % nic, 30), Rect2((w - ntw) / 2.0 - 36.0, ny - 22.0, 30, 30), false)
		var nb := Rect2((w - ntw) / 2.0, ny + 9.0, ntw, 6)   # 얼마나 남았는지
		draw_rect(nb.grow(2.0), Color(0.03, 0.03, 0.08, 0.75))
		draw_rect(Rect2(nb.position, Vector2(ntw * info["next"][2], 6)), UiTheme.GOLD)
		draw_string_outline(font, Vector2(0, ny), nt, HORIZONTAL_ALIGNMENT_CENTER, w, 20, 6, Color(0.03, 0.03, 0.08))
		draw_string(font, Vector2(0, ny), nt, HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color("ffe2a0"))
	if _flash_t > 0.0 and not (_toast_on() and low()):
		var fa := clampf(_flash_t, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.9, 0.4, 0.12 * fa))
		var fy := 164.0 if _narrow() else size.y * 0.30
		var fx := 108.0 if _narrow() else 120.0
		var fs := 20 if _narrow() else 24
		var fup := 14.0 if str(info.get("title", "")) == "" else 36.0
		if _narrow():
			fx = maxf(chip_r + 8.0, hx - font.get_string_size(Lang.s(_flash_txt), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0)
			fy = top_y - fup
		if maxf(_banner_t, _fail_t) > 0.0:   # 개방·실패 띠 아래로
			fy = size.y * 0.36 + 98.0
		elif _warn_t > 0.0:   # 보스 경고 띠와 겹치면 띠 아래로
			fy = size.y * 0.3 + (132.0 if str(info.get("boss_kind", "")) != "" else 76.0)
		elif not _cfx.is_empty():   # 영웅 스킬 띠 아래로
			fy = maxf(96.0, ground - 180.0 * k - 40.0) + 88.0
		if h >= 700.0:   # 전투 보기에서는 하늘 구석이 아니라 용사 머리 위에
			fs = 26
			fx = w * 0.40 + 11.0 - font.get_string_size(Lang.s(_flash_txt), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0
			fy = top_y - fup
		draw_string_outline(font, Vector2(fx, fy), Lang.s(_flash_txt), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.1, 0.06, 0.02, fa))   # 밝은 배경에서도 읽히게 외곽선
		draw_string(font, Vector2(fx, fy), Lang.s(_flash_txt), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 0.5, fa))
	if _toast_on():   # 상단 알림 띠
		var tl: float = _toasts[0][1]
		var slide := clampf(minf(2.4 - tl, tl) / 0.25, 0.0, 1.0)
		var ty := _toast_y()
		var ttx := str(_toasts[0][0])
		var tw := minf(base.get_string_size(Lang.s(ttx), HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 48.0, 460.0)
		_toast_w = tw
		var tx := _toast_x()
		_bar.set_corner_radius_all(20)
		_bar.bg_color = Color(1.0, 0.8, 0.3, slide)
		draw_style_box(_bar, Rect2(tx - 2.0, ty - 2.0, tw + 4.0, 44))
		_bar.bg_color = Color(0.1, 0.12, 0.25, slide)
		draw_style_box(_bar, Rect2(tx, ty, tw, 40))

		draw_string(base, Vector2(tx, ty + 27), Lang.s(ttx), HORIZONTAL_ALIGNMENT_CENTER, tw, _fit_fs(base, ttx, 18, tw - 24.0), Color(1, 0.92, 0.5, slide))
	_draw_floats(font, w, true)
	if not _ct_over():
		_draw_cfx(font, hx, ground, k)
	if _fail_t > 0.0:   # 보스 도전 실패 띠 (회색 화면 + 붉은 글)
		var fa2 := clampf(_fail_t, 0.0, 1.0)
		if _fail_new:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.35 * fa2))
		var fy := 56.0 if _fail_new and size.y < 600.0 else size.y * 0.36
		var flx := _sx0()   # 양옆 아이콘 줄 사이
		if _fail_new:
			UiTheme.ribbon(self, Vector2(flx + _sw() / 2.0, fy + 24.0), 250.0, 58.0, Color("5a2238"), fa2)
		if _fail_new:
			draw_string_outline(font, Vector2(flx, fy + 34), Lang.s("도전 실패"), HORIZONTAL_ALIGNMENT_CENTER, _sw(), 30, 6, Color(0, 0, 0, fa2))
		if _fail_new:
			draw_string(font, Vector2(flx, fy + 34), Lang.s("도전 실패"), HORIZONTAL_ALIGNMENT_CENTER, _sw(), 30, Color(1, 0.35, 0.35, fa2))
		var fl := float(info.get("boss_left", 1.0))   # 얼마나 모자랐는지
		var fr := Rect2(flx + _sw() / 2.0 - 110.0, fy + (64.0 if _fail_new else 0.0), 220.0, 26.0)
		_hp_bar(fr, fl, Color(0.85, 0.2, 0.18), fa2)
		var ftx := "남은 체력 %d%%" % ceili(fl * 100.0)
		draw_string_outline(font, fr.position + Vector2(0, 20), Lang.s(ftx), HORIZONTAL_ALIGNMENT_CENTER, fr.size.x, 17, 5, Color(0, 0, 0, fa2))
		draw_string(font, fr.position + Vector2(0, 20), Lang.s(ftx), HORIZONTAL_ALIGNMENT_CENTER, fr.size.x, 17, Color(1, 1, 1, fa2))
	if _warn_t > 0.0 and _banner_t <= 0.0 and _win_t <= 0.0 and (not low() or str(info.get("boss_kind", "")) != ""):   # 낮은 화면의 보통 보스는 위쪽 막대에 이름이 있음 / 보스 등장 경고 띠 (깜빡임)
		var wa := clampf(_warn_t * 2.0, 0.0, 1.0)
		var wy := maxf(size.y * 0.3, 156.0)   # 메뉴를 연 낮은 화면에서 [강해지기] 줄 아래로
		var wlx := _sx0()   # 양옆 아이콘 줄 사이
		var wbig: bool = str(info.get("boss_kind", "")) != ""   # 큰 경고는 구역·월드 보스만, 보통 보스는 얇은 한 줄
		if wbig:   # 화면을 어둡게 하고, 띠 위아래로 흐르는 빗금
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.0, 0.02, lerpf(0.45, 0.15, clampf(((2.6 if str(info["boss_kind"]) == "월드 보스" else 1.8) - _warn_t - 0.5) / 0.3, 0.0, 1.0)) * wa))   # 처음에만 어둡게, 곧 보스가 보이게
		var wh := 104.0 if wbig else 48.0
		_strip(wy, wh, Color(0.08, 0.02, 0.05, 0.88 * wa), Color(0.95, 0.25, 0.2, wa))
		if wbig:
			var hz := fmod(_t * 60.0, 32.0)
			for hi in range(int(_sw() / 32.0) - 5):
				for hy: float in [wy + 6.0, wy + wh - 16.0]:
					var qx := _sx0() + 80.0 + hi * 32.0 + hz
					draw_colored_polygon(PackedVector2Array([Vector2(qx + 10, hy), Vector2(qx + 26, hy), Vector2(qx + 16, hy + 10), Vector2(qx, hy + 10)]), Color(0.95, 0.25, 0.2, 0.9 * wa))
		if wbig:
			draw_string(base, Vector2(wlx, wy + 40), Lang.s(str(info.get("boss_kind", ""))), HORIZONTAL_ALIGNMENT_CENTER, _sw(), 20, Color(1, 0.85, 0.3, wa))
		var wtxt := _boss_label(info)   # 이름만 크게
		var wfs := _fit_fs(font, wtxt, 36 if wbig else 26, _sw() - 40)
		draw_string_outline(font, Vector2(wlx, wy + (77 if wbig else 33)), Lang.s(wtxt), HORIZONTAL_ALIGNMENT_CENTER, _sw(), wfs, 8, Color(0.03, 0.0, 0.02, wa))
		draw_string(font, Vector2(wlx, wy + (77 if wbig else 33)), Lang.s(wtxt), HORIZONTAL_ALIGNMENT_CENTER, _sw(), wfs, Color(1, 1, 1, wa))
	if _banner_t > 0.0 and _world_t <= 0.0 and _win_t <= 0.0 and not in_contest():
		var ba := clampf(_banner_t, 0.0, 1.0)
		var bh := 60.0
		var by := size.y * 0.3
		var rk := RANKS.filter(func(q): return _banner_txt.begins_with(q[0] + " 모험단"))
		var rcol: Color = rk[0][1] if not rk.is_empty() else Color.WHITE
		if not rk.is_empty():
			bh = 84.0
			_glow(Vector2(size.x / 2.0, by + bh / 2.0), size.x * 0.55, Color(rcol, 0.6 * ba), 0.4)
		_strip(by, bh, Color(0.1, 0.05, 0.25, 0.85 * ba), Color(rcol if not rk.is_empty() else Color(1, 0.85, 0.3), ba))
		var bfs := _fit_fs(font, _banner_txt, 26 if rk.is_empty() else 38, _sw() - 16)
		var blx := _sx0()   # 양옆 아이콘 줄 사이
		draw_string(font, Vector2(blx, by + bh / 2.0 + bfs * 0.38), Lang.s(_banner_txt), HORIZONTAL_ALIGNMENT_CENTER, _sw(), bfs, Color(rcol.lightened(0.35), ba))
	for pf in _poofs:   # 처치 연기 — 첫 0.08초 흰 번쩍임, 이후 회색 뭉치가 커지며 흐려짐
		var pt: float = pf[1] / 0.45
		_glow(pf[0], 46.0 * (1.0 - pt), Color(1, 0.97, 0.8, 0.6 * (1.0 - pt)))
		for j in range(5):
			var off := Vector2(cos(j * 1.257), sin(j * 1.257) * 0.6) * (12.0 + 44.0 * pt)
			_glow(pf[0] + off + Vector2(0, -26.0 * pt), 20.0 + 14.0 * pt, Color(0.95, 0.93, 0.9, 0.28 * (1.0 - pt)))
	draw_set_transform(Vector2.ZERO)   # 흔들림 해제
	var wide := _wide() and not in_contest()
	var hy := 34.0 if wide else 0.0   # 막대를 판 안으로 내림
	var topa := 0.25 if wide else 0.8
	if wide:
		draw_style_box(UiTheme.hud_box(), PLATE)
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, 92), Vector2(0, 92)]), PackedColorArray([Color(0.02, 0.03, 0.1, topa), Color(0.02, 0.03, 0.1, topa), Color(0.02, 0.03, 0.1, 0.0), Color(0.02, 0.03, 0.1, 0.0)]))
	# 상단 겹침 글: 스테이지 · 월드 이름 · 진행 막대 · 전투력
	if not in_contest() and not wide:   # 레이드·탑에서 사냥터 이름은 숨김
		draw_string(font, Vector2(14, 34), Lang.s(str(info.get("stage", ""))), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)
	var tsv: float = float(info.get("ts", 1.0))   # 시간 배율이 1배가 아니면 스테이지 옆에 "▶▶ x10" 표시
	var tag := ""
	if str(info.get("buff", "")) != "" and not in_contest():
		tag += ("  " if tag != "" else "") + str(info["buff"])
	if tsv > 1.0:
		tag = (tag + "  " if tag != "" else "") + "▶▶ x%d" % int(tsv)
	if wide:   # 판의 첫 줄: 스테이지 · 월드 이름 · 다시 달리는 속도
		var ttx := Lang.s(str(info.get("stage", ""))) + "  " + Lang.s(str(info.get("world_name", "")))
		var tfs := _fit_fs(font, ttx + "  " + tag, 24, PLATE.size.x - 28.0)
		var ttw := font.get_string_size(ttx, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x
		var tgw := font.get_string_size("  " + tag, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x if tag != "" else 0.0
		var ttl := PLATE.get_center().x - (ttw + tgw) * 0.5
		draw_string(font, Vector2(ttl, 36), ttx, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs, Color.WHITE)
		if tag != "":
			draw_string(font, Vector2(ttl + ttw, 36), "  " + tag, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs, UiTheme.GOLD)
	elif tag != "" and not boss:   # 보스 얼굴 칸과 겹침
		var tsx := 14.0 + base.get_string_size(Lang.s(str(info.get("world_name", "")) + " ▶"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 10.0
		draw_string_outline(base, Vector2(tsx, 58), Lang.s(tag), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color(0.03, 0.03, 0.08))
		draw_string(base, Vector2(tsx, 58), Lang.s(tag), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiTheme.GOLD)
	if not in_contest() and not wide:   # 레이드·탑에서 사냥터 이름은 숨김
		draw_string(base, Vector2(14, 58), Lang.s(str(info.get("world_name", "")) + " ▶"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.9))
	var bw := minf(w * 0.4, 420.0)
	var bx0 := w * 0.5 - bw / 2.0
	var nar := _narrow()   # 세로 화면(폭 720) — 게이지를 스테이지 글 오른쪽~전투력 왼쪽 사이로, 전투력·마왕성 %는 오른쪽 끝 정렬
	if nar:
		bx0 = 170.0
		bw = w - bx0 - 175.0
	if wide:
		bx0 = PLATE.position.x + 14.0
		bw = PLATE.size.x - 28.0

	var ended: bool = info.get("ended", false)   # 엔딩 뒤엔 게이지를 가득 찬 금색 "원정 완료"로
	var foe := in_contest() or (boss and not ended)   # 보스 막대가 뜰 때는 진행 줄을 그리지 않음
	var nk: String = str(info.get("next_kind", ""))   # 다가오는 보스가 구역·월드 보스면 이름과 색으로
	if not foe:
		_hp_bar(Rect2(bx0, 10 + hy, bw, 20), 1.0 if ended else float(info.get("progress", 0.0)), Color(1.0, 0.75, 0.2) if boss or ended else {"구역 보스": Color(0.95, 0.68, 0.2), "월드 보스": Color(0.92, 0.32, 0.25)}.get(nk, Color(0.25, 0.6, 0.95)))
	# 마왕성까지의 전체 진행도 (월드 10칸 눈금)
	var cf: float = float(info.get("castle", 0.0))

	if not foe:
		_hp_bar(Rect2(bx0, 36 + hy, bw, 7), cf, Color(0.85, 0.3, 0.9))
	for wi in range(1, 1 if foe else 10):
		draw_rect(Rect2(bx0 + bw * wi / 10.0, 36 + hy, 1, 7), Color(1, 1, 1, 0.45))
	if foe:
		var ctm := in_contest()
		var bk: String = str(info.get("boss_kind", ""))
		var pw := 0.0 if ctm or _b_pic == null else 56.0   # 왼쪽에 보스 얼굴 칸, 막대는 더 굵게
		var fr := Color(1.0, 0.3, 0.25) if bk == "월드 보스" else (UiTheme.GOLD if bk != "" else Color(0.75, 0.78, 0.9))
		if pw > 0.0:
			var ps := minf(48.0 / _b_pic.get_width(), 44.0 / _b_pic.get_height()) * _b_pic.get_size()
			_round(Rect2(bx0 - 2, 4 + hy, 52, 52), fr, 12)
			_round(Rect2(bx0, 6 + hy, 48, 48), Color(0.16, 0.1, 0.2), 10)
			draw_texture_rect(_b_pic, Rect2(Vector2(bx0 + 24, 30 + hy) - ps / 2.0, Vector2(-ps.x, ps.y)), false, _b_tint)
		var hx0 := bx0 + pw
		var hw := bw - pw
		var late: bool = not ctm and _boss_time <= 10.0   # 시간이 얼마 안 남으면 붉게 깜빡임
		_hp_bar(Rect2(hx0, 10 + hy, hw, 28), float(_ct.get("hp", 1.0)) if ctm else _boss_hp, Color(0.85, 0.2, 0.2))
		var ago := 0.0 if ctm else float(info.get("boss_ago", 0.0))   # 지난 도전이 멈춘 자리
		if ago > 0.0:
			draw_rect(Rect2(hx0 + hw * ago - 3.0, 9 + hy, 6, 30), Color(0.03, 0.03, 0.08, 0.9))
			draw_rect(Rect2(hx0 + hw * ago - 1.5, 9 + hy, 3, 30), Color.WHITE)
		_hp_bar(Rect2(hx0, 45 + hy, hw, 6), (maxf(0.0, 1.0 - float(_ct["t"]) / (_ct_len() - CT_END)) if ctm else _boss_time / float(info.get("boss_lim", BOSS_TIME))), Color(1.0, 0.35, 0.25) if late else UiTheme.GOLD)
		for bs in [[str(_ct.get("head", "")) if ctm else _boss_label(info), HORIZONTAL_ALIGNMENT_CENTER if ctm else HORIZONTAL_ALIGNMENT_LEFT, UiTheme.GOLD if bk != "" else Color.WHITE], ["" if ctm else "%d초" % ceili(_boss_time), HORIZONTAL_ALIGNMENT_RIGHT, Color(1, 0.5, 0.4) if late and fmod(_t, 0.5) < 0.25 else Color.WHITE]]:
			var bsz := 21
			while bs[1] == HORIZONTAL_ALIGNMENT_LEFT and bsz > 14 and base.get_string_size(Lang.s(bs[0]), bs[1], -1, bsz).x > hw - 75.0:   # 긴 이름이 남은 초와 붙지 않게
				bsz -= 1
			draw_string_outline(base, Vector2(hx0 + 10, 33 + hy), Lang.s(bs[0]), bs[1], hw - 20, bsz, 7, Color(0.03, 0.03, 0.08))
			draw_string(base, Vector2(hx0 + 10, 33 + hy), Lang.s(bs[0]), bs[1], hw - 20, bsz, bs[2])
	else:
		var ptx := "원정 완료" if ended else (nk if nk != "" else "보스") + "  %d / %d" % [int(info.get("g", 0)) % int(info.get("gap", 50)), int(info.get("gap", 50))]   # "보스까지 2%" 는 남은 양인지 온 양인지 헷갈림
		draw_string_outline(base, Vector2(bx0, 26 + hy), Lang.s(ptx), HORIZONTAL_ALIGNMENT_CENTER, bw, 16, 5, Color(0.03, 0.03, 0.08))
		draw_string(base, Vector2(bx0, 26 + hy), Lang.s(ptx), HORIZONTAL_ALIGNMENT_CENTER, bw, 16, Color.WHITE)
	var rolling := info.has("cp_val") and absf(_cp_shown - float(info["cp_val"])) > 0.0   # 굴러가는 중엔 초록·조금 크게
	if _ct.has("waves"):   # 영웅 팀의 힘으로 싸우는 곳에서는 본편 전투력을 숨김
		pass
	elif wide:   # 판의 마지막 줄
		draw_string(font, Vector2(PLATE.position.x, 108), Lang.s("전투력 " + NumFmt.cp(_cp_shown)), HORIZONTAL_ALIGNMENT_CENTER, PLATE.size.x, 20, Color(0.5, 1.0, 0.5) if rolling else Color(1, 0.95, 0.6))
	elif nar:   # 세로 화면 — 오른쪽 끝 정렬 (게이지와 안 겹치게)
		draw_string(font, Vector2(0, 34), Lang.s("전투력 " + (NumFmt.cp(_cp_shown) if info.has("cp_val") else str(info.get("cp", "")))), HORIZONTAL_ALIGNMENT_RIGHT, w - 14, 22 if rolling else 20, Color(0.5, 1.0, 0.5) if rolling else Color(1, 0.95, 0.6))
	else:
		draw_string(font, Vector2(w - 280, 34), Lang.s("전투력 " + (NumFmt.cp(_cp_shown) if info.has("cp_val") else str(info.get("cp", "")))), HORIZONTAL_ALIGNMENT_LEFT, -1, 22 if rolling else 20, Color(0.5, 1.0, 0.5) if rolling else Color(1, 0.95, 0.6))

	if info.get("ended", false):   # 엔딩 뒤 — 진행이 멈춘 전투 화면에 "마왕성 정복!" 띠 (반짝이는 금빛 + 빛 알갱이)
		var ey := size.y * 0.30
		var ep := 0.75 + 0.25 * sin(_t * 2.5)
		_strip(ey - 30, 60, Color(0.08, 0.04, 0.14, 0.72), Color(1, 0.8, 0.3, ep))
		var ef := get_theme_default_font()
		draw_string_outline(ef, Vector2(0, ey + 12), Lang.s("마왕성 정복!"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 34, 6, Color(0.1, 0.05, 0.02))
		draw_string(ef, Vector2(0, ey + 12), Lang.s("마왕성 정복!"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 34, Color(1, 0.85, 0.35).lightened(0.3 * ep))
		for ei in range(14):
			var ex := fmod(ei * 97.0 + _t * 40.0, size.x)
			var eyy := ey - 22 + fmod(ei * 37.0, 44.0)
			draw_circle(Vector2(ex, eyy), 2.0, Color(1, 0.95, 0.6, 0.5 + 0.5 * sin(_t * 5.0 + ei)))
	if _world_t > 0.0 and not in_contest():   # 월드 이동 — 0.4초 암전 → 이름 카드 → 0.6초에 걸쳐 밝아짐
		var el := 2.2 - _world_t
		var dark := clampf(el / 0.4, 0.0, 1.0) * clampf(_world_t / 0.6, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.92 * dark))
		if _world_n == 0:   # 환생: 빛살과 솟는 알갱이 속 용사
			_draw_reborn(clampf((el - 0.2) / 0.3, 0.0, 1.0) * clampf(_world_t / 0.6, 0.0, 1.0))
		var ta := clampf((el - 0.3) / 0.3, 0.0, 1.0) * clampf(_world_t / 0.6, 0.0, 1.0)
		var parts := _world_txt.split("\n")
		var ty := _card_y() if _world_n > 0 or size.y >= 600.0 else 84.0   # 낮은 화면의 환생: 글을 올리고 아래에 용사
		draw_string(get_theme_default_font(), Vector2(0, ty), Lang.s(parts[0]), HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, Color(1, 0.8, 0.3, ta))
		if parts.size() > 1:
			draw_string(get_theme_default_font(), Vector2(0, ty + 50), Lang.s(parts[1]), HORIZONTAL_ALIGNMENT_CENTER, size.x, 40, Color(1, 1, 1, ta))
		if parts.size() > 2 and parts[2] != "":
			draw_string(get_theme_default_font(), Vector2(0, ty + 88), Lang.s(parts[2]), HORIZONTAL_ALIGNMENT_CENTER, size.x, 26, Color(0.5, 1.0, 0.55, ta))
		draw_rect(Rect2(size.x * 0.3, ty + (66 if _world_n > 0 else 104), size.x * 0.4 * ta, 3), Color(1, 0.8, 0.3, ta))
		var cw := clampi(_world_n if _world_n > 0 else int(info.get("world", 1)), 1, Formulas.WORLDS)   # 이 월드의 몬스터 3종 + 보스(오른쪽) 그림을 카드 아래에
		var cy := ty + 84
		var cms := world_mons(cw)
		for ci in range(cms.size() if _world_n > 0 else 0):
			var cmt := _tex("mon_%s_%d" % [cms[ci], cw])
			var cs := 3.0
			draw_texture_rect(cmt, Rect2(size.x * 0.5 - 150 + ci * 64, cy + 54 - cmt.get_height() * cs, -cmt.get_width() * cs, cmt.get_height() * cs), false, Color(1, 1, 1, ta))
		var cbt := _tex("boss_%d" % cw)
		if _world_n > 0: draw_texture_rect(cbt, Rect2(size.x * 0.5 + 60, cy + 54 - cbt.get_height() * 3.0, -cbt.get_width() * 3.0, cbt.get_height() * 3.0), false, Color(1, 1, 1, ta))
	_draw_win()


func _draw_reborn(a: float) -> void:   # 환생 알림 그림 (환생 창의 장면과 같은 구성)
	if a <= 0.0:
		return
	var low := size.y < 600.0   # 페이지를 열어 띠가 낮으면 작게
	var foot := Vector2(size.x / 2.0, size.y - 14.0 if low else size.y * 0.42 + 360.0)
	UiTheme.rays(self, foot - Vector2(0, 120), size.x * 0.62, Color(1.0, 0.85, 0.4, 0.34 * a), _t)
	if a >= 1.0:   # 알갱이는 옅어지는 값을 안 받아 다 밝아진 동안만
		_aura(foot, 150.0 if low else 230.0, Color(1.0, 0.88, 0.5), 16, 1.6)
	draw_texture_rect(_tex(lead), _hero_rect(lead, foot, 1.7 if low else 1.5), false, Color(1, 1, 1, a))


var _bar := StyleBoxFlat.new()   # 둥근 막대


func _round(r: Rect2, col: Color, rad: int) -> void:   # 모서리가 둥근 칸
	_bar.set_corner_radius_all(rad)
	_bar.bg_color = col
	draw_style_box(_bar, r)


var _bar_in: StyleBoxTexture = UiTheme.bar_fill(Color.WHITE, 0)   # 메뉴 막대와 같은 채움 그림


func _hp_bar(r: Rect2, frac: float, col: Color, a := 1.0) -> void:   # a: 옅어지는 정도 / 검은 테두리 + 어두운 바탕 + 채움
	_bar.set_corner_radius_all(mini(int(r.size.y / 2.0), 6))
	for part in [[r.grow(2), Color(0.03, 0.03, 0.08, 0.9)], [r, Color(0.22, 0.18, 0.22)]]:
		_bar.bg_color = Color(part[1], part[1].a * a)
		draw_style_box(_bar, part[0])
	var w := r.size.x * clampf(frac, 0.0, 1.0)
	if w < 1.0:
		return
	if r.size.y < 10.0:   # 얇은 막대는 그림을 누르면 탁해져 단색으로
		_bar.bg_color = Color(col, a)
		draw_style_box(_bar, Rect2(r.position, Vector2(w, r.size.y)))
	else:
		_bar_in.modulate_color = Color(col.lightened(0.1) * 1.12, a)
		draw_style_box(_bar_in, Rect2(r.position, Vector2(w, r.size.y)))


func _tilt(shk: Vector2, pv: Vector2, a: float) -> void:   # pv 를 축으로 기울임
	draw_set_transform(shk + pv - pv.rotated(a), a)


func draw_ellipse_shadow(c: Vector2, rx: float) -> void:
	_glow(c, rx * 1.5, Color(0, 0, 0, 0.6), 0.28)
