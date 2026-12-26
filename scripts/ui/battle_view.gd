# Added: 임시 도형 전투 화면 (방치형 RPG 구도) — 월드별 하늘색·시차 언덕·땅, 용사와 몬스터 3마리(보스는 왕관 큰 몸), 체력 막대, 떠오르는 피해 숫자,
# 화면 위쪽에 스테이지·월드 이름·진행(보스) 막대·전투력을 겹쳐 그림. 그림이 들어오면 이 노드의 _draw 만 교체.
class_name BattleView
extends Control

const SKY := [   # 월드 1~10: [위, 아래]
	[Color(0.35, 0.65, 0.95), Color(0.75, 0.9, 1.0)], [Color(0.15, 0.1, 0.35), Color(0.5, 0.35, 0.7)],
	[Color(0.2, 0.7, 0.85), Color(0.95, 0.9, 0.7)], [Color(0.3, 0.4, 0.45), Color(0.6, 0.7, 0.7)],
	[Color(0.95, 0.5, 0.3), Color(1.0, 0.85, 0.5)], [Color(0.9, 0.6, 0.2), Color(0.95, 0.85, 0.6)],
	[Color(0.12, 0.08, 0.2), Color(0.4, 0.2, 0.4)], [Color(0.85, 0.4, 0.15), Color(0.95, 0.75, 0.35)],
	[Color(0.5, 0.7, 0.9), Color(0.95, 0.97, 1.0)], [Color(0.2, 0.05, 0.1), Color(0.55, 0.1, 0.15)],
]
var info := {}            # update_state 로 받은 값
var _t := 0.0
var _banner_t := 0.0   # Added: 신규 등급 개방 배너 남은 시간
var _banner_txt := ""
var _banner_q: Array = []   # Added: C-53 — 연달아 온 개방 알림 (앞의 것이 덮이던 것)
var _flash_t := 0.0   # Added: 강화 성공 번쩍임 남은 시간
var _flash_txt := ""
var _floats: Array = []   # [글, 남은 시간, 위치, 색, 크기]
var _last_g := -1
var _dmg_t := 0.0
const DMG_T := 0.7   # Added: C-54 — 피해 숫자 시간·오르는 속도 (질주 간격 0.25초 x 170 = 42px > 가장 큰 글자)
const DMG_V := 170.0
var _dmg_lane := 0   # Added: C-26
var _hit_i := 0   # Added: C-125 — 지금 맞는 몬스터 (0~2)
var _mon_top := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]   # Added: C-125 — 몬스터 머리 위 자리
var _boss_hp := 1.0
var _bg_key := ""   # Added: C-485 — 지금 풍경 (월드 + 구간)
var _bg_tex: Texture2D
var _bg_old: Texture2D   # 사라지는 중인 앞 풍경
var _bg_t := 0.0
var _cache := {}
const MON_SWAP := {1: {"bat": "bee", "mush": "rabbit"}, 2: {"skull": "frog", "mush": "maneater"}, 5: {"bat": "fish", "slime": "jelly"}, 3: {"mush": "scarab", "skull": "cactus"}, 4: {"snake": "penguin", "skull": "snowman", "slime": "seal"}, 7: {"mush": "cloud", "goblin": "skybird"}, 6: {"slime": "flame", "goblin": "salamander"}, 8: {"goblin": "zombie", "mush": "flame"}, 9: {"mush": "imp", "snake": "hellhound", "skull": "deye"}, 10: {"slime": "dknight", "snake": "gargoyle", "skull": "mimic"}}   # Modified: 천공 구름 정령(버섯 자리)   # Modified: 화산 용암 도롱뇽(고블린 자리)   # Modified: 얼음 눈사람(해골 자리)   # Modified: 심해 해파리(슬라임 자리)   # Modified: 천공 하늘새(고블린 자리)   # Modified: 망자 도깨비불(버섯 자리, 불꽃 정령 재채색)   # Modified: 초원 꿀벌(박쥐 자리)   # Modified: 밀림 개구리(해골 자리)   # Added: 월드 전용 몬스터 — 심해 물고기(박쥐 자리), 사막 풍뎅이(버섯 자리), 얼음 펭귄(뱀 자리) / Modified: 사막 해골 → 선인장 / Modified: 마계 뱀 → 지옥견 / Modified: 마왕성 뱀 → 가고일 / Modified: 밀림 버섯 → 식인초 / Modified: 얼음 슬라임 → 물범 / Modified: 초원 버섯 → 토끼 / Modified: 마계 해골 → 악마의 눈 / Modified: 마왕성 해골 → 미믹
const MON_NAMES := {"slime": "슬라임", "bat": "박쥐", "goblin": "고블린", "mush": "버섯", "skull": "해골", "snake": "뱀", "bee": "꿀벌", "frog": "개구리", "scarab": "풍뎅이", "penguin": "펭귄", "snowman": "눈사람", "fish": "물고기", "jelly": "해파리", "flame": "불꽃 정령", "salamander": "용암 도롱뇽", "cloud": "구름 정령", "skybird": "하늘새", "zombie": "좀비", "imp": "임프", "dknight": "암흑 기사", "cactus": "선인장", "hellhound": "지옥견", "gargoyle": "가고일", "maneater": "식인초", "seal": "물범", "rabbit": "토끼", "deye": "악마의 눈", "mimic": "미믹",
	"goblin_2": "고블린 창병", "snake_5": "바다뱀", "fish_5": "아귀", "bat_6": "비룡", "bat_7": "백룡", "flame_8": "도깨비불"}   # Modified: C-394 — "종류_월드": 그림이 다른 월드 (용 그림이 "박쥐"이던 것) / Added: 도감 칸 툴팁용 몬스터 이름
const MON_SHAPES := ["slime", "bat", "goblin", "mush", "skull", "snake"]   # Added: 일반 몬스터 6종 (월드마다 3종 순환) — 도감과 같이 씀


func _dmg_rect(txt: String, fs: int, at: Vector2) -> Rect2:   # Added: C-335 — 피해 숫자가 차지하는 자리 (at 은 글자 아래 가운데)
	var fw := get_theme_default_font().get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	return Rect2(minf(at.x - fw / 2.0, size.x - 84.0 - fw), at.y - fs * 0.8, fw, fs * 0.85)


func _add_dmg(txt: String, at: Vector2, col: Color, fs: int) -> void:   # Added: C-335 — 떠 있는 숫자와 겹치면 그 위로 (모두 같은 속도로 올라가므로 뜰 때만 봄)
	for _i in range(4):
		var r := _dmg_rect(txt, fs, at)
		var y := at.y
		for f in _floats:
			if f.size() > 5:
				var o := _dmg_rect(f[0], f[4], f[2] - Vector2(0, (DMG_T - f[1]) * DMG_V))
				if o.intersects(r):
					y = minf(y, o.position.y - fs * 0.05 - 4.0)
		if y == at.y:
			break
		at.y = y
	_floats.append([txt, DMG_T, at, col, fs, true])


func _boss_label(info: Dictionary) -> String:   # Added: 일반 보스(50마다)는 그 월드 몬스터 거대판으로 그리므로 이름도 "월드명 거대 몬스터" (구역·월드 보스는 데이터 이름 그대로)
	if str(info.get("boss_kind", "")) != "":
		return str(info.get("boss_name", "보스"))
	var wd: int = clampi(int(info.get("world", 1)), 1, 10)
	# Removed: var wbm := world_mons(wd)
	# Removed: var mn: String = wbm[(int(info.get("g", 0)) / 50) % wbm.size()]
	var wbm: Array = zone_mons(int(info.get("g", 0)), wd)[(int(info.get("g", 0)) / 50) % 3]   # Modified: C-485
	# Removed: return "%s 거대 %s" % [WorldData.world_name(wd), MON_NAMES.get(mn, mn)]
	# Removed: return "거대 %s" % MON_NAMES.get(mn, mn)
	return "거대 %s" % mon_name(wbm[0], wbm[1])   # Modified: C-485  # Modified: C-394 / C-31 — 월드 이름은 왼쪽 위에 이미 있음


static func mon_name(mn: String, wd: int) -> String:   # Added: C-394
	return MON_NAMES.get("%s_%d" % [mn, wd], MON_NAMES.get(mn, mn))


static func zone_part(g: int) -> int:   # Added: C-485 — 월드 안의 세 구간 (1~3구역 0, 4~6구역 1, 7~10구역 2)
	return mini(maxi(g - 1, 0) % Formulas.STAGES / 1500, 2)


# Added: C-503 — 5~8월드에도 한두 달씩 머물게 되어, 뒤 구간마다 어울리는 몬스터가 하나씩 섞임 {월드: [둘째 구간, 셋째 구간]}
const ZONE_GUEST := {5: [["seal", 4], ["penguin", 4]], 6: [["scarab", 3], ["snake", 3]], 7: [["bat", 6], ["bee", 1]], 8: [["maneater", 2], ["goblin", 1]]}


static func zone_mons(g: int, wd: int) -> Array:   # Added: C-485 — [[종류, 그림 월드] × 3]. 오래 머무는 9 · 10월드는 뒤 구간에서 한 마리가 앞 월드 몬스터로 바뀜
	var out: Array = world_mons(wd).map(func(m): return [m, wd])
	var part := zone_part(g)
	if ZONE_GUEST.has(wd) and part > 0:   # Added: C-503
		out[part - 1] = ZONE_GUEST[wd][part - 1]
	if wd >= 9 and part > 0:
		out[part - 1] = [world_mons(wd - 1)[part - 1], wd - 1]
	return out


static func world_mons(wd: int) -> Array:   # Added: 그 월드 일반 몬스터 3종 이름 (전용 몬스터 교체 반영)
	var out: Array = []
	for i in range(3):
		var nm: String = MON_SHAPES[(wd + i) % MON_SHAPES.size()]
		out.append(MON_SWAP.get(wd, {}).get(nm, nm))
	return out
var _sparks: Array = []   # [위치, 속도, 남은 시간]
var _coins: Array = []   # Added: 처치 골드 동전 [위치, 속도, 나이] — 튀어 오른 뒤 상단 골드 칩 쪽으로 빨려 감
var _slash_t := 0.0   # Added: C-123 — 기본 공격 칼자국
const SLASH_T := 0.22
var _slash_up := false   # 내려베기·올려베기 번갈아
var _atk_t := 0.0   # Added: 타격감 — 공격 프레임·피격 번쩍임 남은 시간
var _warn_t := 0.0   # Added: 보스 등장 경고 남은 시간
const HIT_LIT := Color(1.55, 1.5, 1.45)   # Added: C-113 — 맞을 때 밝기. 2.5 배는 밝은 적이 통째로 하얗게 날아감
const BOSS_TIME := 30.0   # Added: 보스 제한 시간 게이지 (연출용, 수치 모델과 무관 — 시간이 다 되면 다시 30초)
var _boss_time := BOSS_TIME
var _fails_seen := 0   # Added: C-115


func _init() -> void:
	custom_minimum_size = Vector2(0, 300)
	clip_contents = true
	# Removed: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_filter = UiTheme.FILTER   # Modified: 그래픽 개편 — 매끈한 그림 /   # Added: 픽셀 아트가 뭉개지지 않게


# Added: 강화 성공 연출 (화면 번쩍임 + 큰 글자 + 파편)
# Added: 세로 배치 여부 — 폭만 보면 태블릿(3:4, 960x1280)이 가로 배치로 바뀌어 겹침, 화면이 세로로 길면 세로로
func _narrow() -> bool:
	var vr := get_viewport_rect().size
	return size.x < 900.0 or vr.y > vr.x


var on_hidden_flash := func(_txt: String): pass   # Added: C-78 — 메뉴를 크게 펼쳐 전투가 안 보일 때 (game_ui 가 제목 줄에 보여 줌)


func flash(txt: String) -> void:
	if not is_visible_in_tree():   # Added: C-78
		on_hidden_flash.call(txt)
	_flash_t = 1.2
	_flash_txt = txt
	for k in range(24):
		# Removed: _sparks.append([Vector2(size.x * 0.25, size.y * 0.6), Vector2(randf_range(-260, 260), randf_range(-320, -60)), 0.9])
		_sparks.append([Vector2(size.x * (0.39 if size.y >= 700.0 else 0.25), size.y * 0.6), Vector2(randf_range(-260, 260), randf_range(-320, -60)), 0.9])   # Modified: C-302 — 전투 보기의 용사 자리


# Added: 스킬 발동 연출 — 큰 스킬 이름 + 스킬마다 다른 화면 효과 (0: 대각 베기, 1: 여러 줄 베기, 2: 용사 둘레 결계)
var _skill_t := 0.0
var _world_t := 0.0   # Added: 월드 이동 암전 남은 시간 (2.2초)
var _world_txt := ""
var _world_n := 0   # Added: C-359 — 알림에 적은 월드 (0 이면 지금 월드)
var on_tap := func() -> bool: return false   # Added: 탭 공격 (game_ui 가 연결)
var on_fail := Callable()   # Added: C-85 — 보스 제한 시간 실패
var _hint_ms := 0   # Added: C-83 — 탭 안내가 처음 보인 때
var tap_hint := false   # Added: 처음 탭하기 전까지 "화면을 눌러 공격!" 안내


var on_stage := func(): pass   # Added: 스테이지 글을 누르면 (game_ui 가 월드 지도를 엶)
var on_toast := func(_txt: String): pass   # Added: 알림 띠를 누르면 (game_ui 가 해당 화면을 엶)


func _toast_on() -> bool:   # Added: 보스에 막힌 동안엔 알림 띠가 경고·실패 띠와 같은 높이 — 띠가 끝날 때까지 기다렸다 보여 줌
	# Removed: return not _toasts.is_empty() and not in_contest() and not (info.get("blocked", false) and maxf(_warn_t, _fail_t) > 0.0)
	# Removed: return not _toasts.is_empty() and not in_contest() and maxf(maxf(_world_t, _banner_t), maxf(_warn_t, _fail_t)) <= 0.0   # Modified: C-53 — 큰 띠(월드 이름·개방·경고·실패)가 떠 있으면 언제나 기다림
	return not _toasts.is_empty() and not in_contest() and maxf(maxf(_world_t, _banner_t), maxf(maxf(_warn_t, _fail_t), _win_t)) <= 0.0   # Modified: C-53 — 큰 띠(월드 이름·개방·경고·실패)가 떠 있으면 언제나 기다림   # Modified: C-198 — 승리 띠 다음에


func _toast_y() -> float:   # Added: 알림 띠 높이 — 보스에 막혀 [보스 도전] 줄이 떠 있으면 그 아래로
	# Removed: return 166.0 if info.get("blocked", false) else 92.0
	return 166.0 if info.get("wall", false) else 92.0   # Modified: C-31 — 반복 사냥 중에도 [자동 도전] 줄이 떠 있어 겹치던 것


# Added: C-35 — 레이드·탑·승급 던전·길드 보스 전투 장면 (버튼을 누르면 싸움 없이 보상 창만 뜨던 것). 누르면 건너뜀
signal contest_done
signal contest_start   # Added: C-78
const CT_T := 2.8        # 전체 시간, 마지막 CT_END 초는 결과 글
const CT_END := 0.8
var _ct := {}   # bg 배경 월드, mons 적 그림들, title, from→to 층·단계, unit, end 결과 글, t


# Removed: C-115 — 게임이 실제 값을 가짐
# static func boss_left(hp: float, ratio: float, dt: float) -> float:   # Added: C-108 — 제한 시간이 끝날 때 남는 체력 = 1 - (전투력 / 필요 전투력)
# 	return maxf(0.03, hp - clampf(ratio, 0.0, 0.97) * dt / BOSS_TIME)


func in_contest() -> bool:
	return not _ct.is_empty()


# Removed: func contest(bg: int, mons: Array, title: String, from: int, to: int, unit: String, end: String) -> void:
func contest(bg: int, mons: Array, title: String, from: int, to: int, unit: String, end: String, win := true) -> void:   # Modified: C-110 — win: 대전에서 지면 상대가 남음
	_ct = {"bg": bg, "mons": mons, "title": title, "from": from, "to": to, "unit": unit, "end": end, "win": win, "t": 0.0, "n": 0}
	contest_start.emit()   # Added: C-78
	for q in [_coins, _sparks, _poofs, _chest]:   # Added: C-128 — 사냥 중이던 동전·상자가 전투 장면 위로 떨어지던 것
		q.clear()
	_bdie = 0.0
	_bin = 0.0
	_b_pic = null   # 앞 전투의 적이 쓰러지는 그림으로 나오지 않게
	_floats.clear()
	_cfx.clear()


func _ct_prog() -> float:   # 지금까지 잡은 수(소수점은 싸우는 적의 닳은 체력). 많이 오르면 8번으로 나눠 보여 줌
	var n := clampi(int(_ct["to"]) - int(_ct["from"]), 1, 8)
	# Removed: return minf(float(n), n * float(_ct["t"]) / (CT_T - CT_END))
	return minf(float(n), n * float(_ct["t"]) / (CT_T - CT_END)) * (1.0 if _ct["win"] else 0.7)   # Modified: C-110


func _ct_over() -> bool:   # Added: C-465 — 대전이 끝나고 결과 리본이 떠 있는 동안
	return in_contest() and float(_ct["t"]) >= CT_T - CT_END


func _ct_step(dt: float) -> void:
	_ct["t"] += dt
	_warn_t = 0.0
	_fail_t = 0.0
	if int(_ct_prog()) > int(_ct["n"]):
		_ct["n"] = int(_ct_prog())
		# Removed: _poofs.append([Vector2(size.x * 0.74, size.y * 0.62), 0.0])
		var at := _b_rect.get_center()   # Modified: C-128 — 화면 비율 자리 → 쓰러진 적 자리
		# Removed: _poofs.append([at, 0.0])
		# Removed: _bdie = BDIE_T if _b_pic != null and _ct["win"] else 0.0
		# Removed: _bin = 0.0
		# Removed: sfx.call("boss_kill")
		if _ct["mons"].size() > 1 or int(_ct["n"]) >= clampi(int(_ct["to"]) - int(_ct["from"]), 1, 8):   # Modified: C-296 — 레이드 단계마다 보스가 쓰러지고 같은 보스가 또 나와 둘로 보이던 것
			_poofs.append([at, 0.0])
			_bdie = BDIE_T if _b_pic != null and _ct["win"] else 0.0
			_bin = 0.0
			sfx.call("boss_kill")
		_shake_t = 0.2
		for i in range(14):
			# Removed: _sparks.append([Vector2(size.x * 0.74, size.y * 0.55), Vector2(randf_range(-260, 260), randf_range(-360, -60)), 0.8])
			_sparks.append([at, Vector2(randf_range(-260, 260), randf_range(-360, -60)), 0.8])
	if _ct["t"] >= CT_T:
		_ct = {}
		_floats.clear()   # Added: C-67 — 장면 동안 쌓인 "보스 처치!" 가 끝난 뒤 겹쳐 뜨던 것
		contest_done.emit()


func _draw_ct(ground: float, k: float) -> void:
	var font := get_theme_default_font()
	var p := _ct_prog()
	var over: bool = float(_ct["t"]) >= CT_T - CT_END
	# Removed: var mt := _tex(_ct["mons"][int(_ct["n"]) % _ct["mons"].size()])
	var mn: String = _ct["mons"][maxi(0, int(_ct["n"]) - (1 if over else 0)) % _ct["mons"].size()]   # Modified: C-109 — 끝났을 땐 마지막에 쓰러진 적
	var mt := _tex(mn)
	# Removed: var mh := 118.0 * k
	var mh := (175.0 if mn.begins_with("raid") else 145.0 if mn.begins_with("boss") else 135.0 if mn.begins_with("comp") else 118.0) * k   # Modified: C-109 — 레이드 보스가 몬스터만 하던 것
	# Removed: var mw := mh * mt.get_width() / mt.get_height()
	var mw := mh * mt.get_width() / mt.get_height()
	if size.y >= 700.0 and mw > size.x * 0.52:   # Added: C-118 — 큰 화면에서 넓은 적이 용사를 덮지 않게
		mh *= size.x * 0.52 / mw
		mw = size.x * 0.52
	# Removed: var bx := size.x * 0.74
	var bx := size.x * (0.72 if mh > 118.0 * k else 0.74)   # Modified: C-109
	# Removed: if not over:
	if not over or not _ct["win"]:   # Modified: C-110
		var hit := _atk_t > 0.0
		draw_ellipse_shadow(Vector2(bx, ground + 8), 50.0 * k)
		if int(_ct["bg"]) >= DARK_WD:   # Added: C-602 — 레이드 · 탑의 어두운 적도 배경에 묻히던 것
			_glow(Vector2(bx + pow(1.0 - _bin, 2.0) * size.x * 0.5, ground - mh * 0.5), maxf(mw, mh) * 0.75, BACK_LIT)
		# Removed: draw_texture_rect(mt, Rect2(bx - mw / 2.0 + (6.0 * k if hit else 0.0), ground - mh + 10.0, -mw, mh), false, HIT_LIT if hit else Color.WHITE)   # Modified: C-113
		_b_pic = mt   # Added: C-128 — 등장·쓰러짐은 보스와 같은 연출, 적도 앞으로 덤빔
		_b_rect = Rect2(bx - mw / 2.0, ground - mh + 10.0, mw, mh)
		var cdx := pow(1.0 - _bin, 2.0) * size.x * 0.5 - (maxf(0.0, sin(_t * 5.0)) * 26.0 * k if _bin >= 1.0 and not over else 0.0)
		var crc := Rect2(bx - mw / 2.0 + cdx + (6.0 * k if hit else 0.0), ground - mh + 10.0, -mw, mh)
		if not _idle(mn, crc, _t * 0.5, HIT_LIT if hit else Color.WHITE):   # Added: C-465 — 대전의 적도 숨을 쉼
			draw_texture_rect(mt, crc, false, HIT_LIT if hit else Color.WHITE)
		# Removed: C-143 — 위쪽 큰 막대와 같은 내용
		# _hp_bar(Rect2(bx - 60.0 * k, ground - mh - 8.0, 120.0 * k, 9), 1.0 - fmod(p, 1.0), Color(0.9, 0.2, 0.2))
	var n := clampi(int(_ct["to"]) - int(_ct["from"]), 1, 8)
	var lv := int(lerpf(_ct["from"], _ct["to"], float(_ct["n"]) / n))
	# Removed: var txt := str(_ct["title"]) + ("  %d%s" % [lv, _ct["unit"]] if _ct["unit"] != "" else "")
	# Removed: var fs := 26
	# Removed: var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 60.0
	# Removed: draw_rect(Rect2(size.x * 0.5 - tw / 2.0, 92, tw, 42), Color(0.04, 0.05, 0.14, 0.85))
	# Removed: draw_rect(Rect2(size.x * 0.5 - tw / 2.0, 131, tw, 3), UiTheme.GOLD)
	# Removed: draw_string(font, Vector2(size.x * 0.5 - tw / 2.0, 122), txt, HORIZONTAL_ALIGNMENT_CENTER, tw, fs, Color.WHITE)
	_ct["head"] = str(_ct["title"]) + ("  %d%s" % [lv, _ct["unit"]] if _ct["unit"] != "" else "")   # Modified: C-67 — 제목 띠 → 위쪽 보스 막대
	# Removed: _ct["hp"] = 0.0 if over else 1.0 - fmod(p, 1.0)
	_ct["hp"] = 0.0 if over and _ct["win"] else 1.0 - fmod(p, 1.0)   # Modified: C-110
	if over:
		var a := clampf((float(_ct["t"]) - CT_T + CT_END) / 0.15, 0.0, 1.0)
		# Removed: var es := int(lerpf(72.0, 48.0, a))
		var es := int(lerpf(64.0, 44.0, a))   # Modified: C-109
		var da := 1.0 - clampf((float(_ct["t"]) - CT_T + CT_END) / 0.45, 0.0, 1.0)   # Added: C-109 — 쓰러질 때 그냥 사라지던 것 → 하얗게 타며 사라짐
		# Removed: if da > 0.0:
		# Removed: if da > 0.0 and _ct["win"]:   # Modified: C-110
		if false:   # Modified: C-128 — 하얗게 타던 그림 → 넘어가는 연출(_bdie) 하나로
			var dh := mh * (1.0 + 0.15 * (1.0 - da))
			draw_texture_rect(mt, Rect2(bx - dh * mw / mh / 2.0, ground - dh + 10.0, -dh * mw / mh, dh), false, Color(2.5, 2.5, 2.5, da))
		var ry := size.y * 0.27   # Added: C-109 — 결과 글이 용사 머리와 겹치던 것 → 위쪽 띠
		# Removed: _strip(ry - 32.0, 64, Color(0.08, 0.04, 0.14, 0.75 * a), Color(1, 0.8, 0.3, a))
		var ecol := Color(1, 0.8, 0.3) if _ct["win"] else Color(0.55, 0.62, 0.8)   # Added: C-128 — 져도 금색 띠이던 것
		# Removed: _strip(ry - 32.0, 64, Color(0.08, 0.04, 0.14, 0.75 * a), Color(ecol, a))
		var rc := Vector2(_sx0() + _sw() / 2.0, ry)   # Modified: C-150 — 납작한 띠 → 빛살과 리본
		if _ct["win"]:
			UiTheme.rays(self, rc, 330.0 * a, Color(1.0, 0.85, 0.4, 0.6 * a), _t)
		UiTheme.ribbon(self, rc, maxf(300.0, font.get_string_size(_ct["end"], HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x + 90.0), 74.0, Color("b8322c") if _ct["win"] else Color("4a5378"), a)
		# Removed: _glow(Vector2(size.x * 0.5, size.y * 0.42), 170.0, Color(1.0, 0.8, 0.3, 0.45 * a))
		# Removed: _glow(Vector2(_sx0() + _sw() / 2.0, ry), 150.0, Color(1.0, 0.8, 0.3, 0.35 * a), 0.4)   # Modified: C-109
		if _ct["win"]:
			_glow(Vector2(_sx0() + _sw() / 2.0, ry), 150.0, Color(1.0, 0.8, 0.3, 0.35 * a), 0.4)
		# Removed: draw_string_outline(font, Vector2(0, size.y * 0.42 + 16), _ct["end"], HORIZONTAL_ALIGNMENT_CENTER, size.x, es, 12, Color(0.1, 0.05, 0.02, a))
		draw_string_outline(font, Vector2(_sx0(), ry + 16), _ct["end"], HORIZONTAL_ALIGNMENT_CENTER, _sw(), es, 12, Color(0.1, 0.05, 0.02, a))
		# Removed: draw_string(font, Vector2(0, size.y * 0.42 + 16), _ct["end"], HORIZONTAL_ALIGNMENT_CENTER, size.x, es, Color(1, 0.88, 0.4, a))
		draw_string(font, Vector2(_sx0(), ry + 16), _ct["end"], HORIZONTAL_ALIGNMENT_CENTER, _sw(), es, Color(1, 0.88, 0.4, a) if _ct["win"] else Color(0.75, 0.8, 0.95, a))   # Modified: C-110


func _gui_input(ev: InputEvent) -> void:   # Added: 전투 화면 탭 → 탭 공격 + 작은 "탭!" 글자
	if in_contest():   # Added: C-35 — 누르면 결과로 건너뜀
		if ev is InputEventMouseButton and ev.pressed:
			_ct["n"] = int(_ct_prog())
			_ct["t"] = CT_T
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and _toast_on():   # Added: 알림 띠 위를 누르면 바로 가기
		# Removed: var tl: float = _toasts[0][1]
		# Removed: var ty := -44.0 + 96.0 * clampf(...)
		# Removed: var ty := -44.0 + 136.0 * clampf(minf(2.4 - tl, tl) / 0.25, 0.0, 1.0)   # 그리기와 같은 위치 / Modified: 96 → 136
		var ty := _toast_y()   # Modified: 그리기와 같은 위치
		# Removed: if Rect2(size.x * 0.5 - 230.0, ty, 460.0, 40.0).has_point(ev.position):
		if Rect2(size.x * 0.5 - _toast_w / 2.0, ty, _toast_w, 40.0).has_point(ev.position):   # Modified: C-53
			on_toast.call(str(_toasts[0][0]))
			_toasts.pop_front()
			return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and Rect2(0, 0, 220, 66).has_point(ev.position):   # Added: 왼쪽 위 스테이지·월드 이름을 누르면 월드 지도
		on_stage.call()
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and Rect2(size.x - 220, 0, 220, 48).has_point(ev.position):   # Added: C-54 — 전투력을 누르면 캐릭터 정보
		on_cp.call()
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and _gob_r.has_area() and _gob_r.grow(26.0).has_point(ev.position):   # Added: C-188 — 보물 고블린
		_gob_hit = 0.25
		for i in range(8):
			_sparks.append([_gob_r.get_center(), Vector2(randf_range(-220, 220), randf_range(-320, -80)), 0.7])
		sfx.call("hit")
		on_goblin.call()
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and on_tap.call():
		_floats.append(["탭!", 0.5, ev.position + Vector2(-12, -10), Color(1, 0.9, 0.4), 16])
		sfx.call("hit")


var on_cp := func(): pass   # Added: C-54
var on_goblin := func(): pass   # Added: C-188
var _gob_r := Rect2()   # Added: C-188 — 고블린을 그린 자리 (없으면 빈 칸)
var _gob_hit := 0.0   # Added: C-188 — 맞고 번쩍이는 남은 시간
var sfx := func(_n: String): pass   # Added: 효과음 재생 (game_ui 가 연결)
var _poofs: Array = []   # Added: 처치 연기 [위치, 지난 시간]
var opt := {"dmg": true, "shake": true, "fx": true, "fps30": false}   # Added: C-153 — 설정 화면의 화면 항목 (game_ui 와 같은 사전)
var _shake_t := 0.0   # Added: 화면 흔들림 남은 시간
var _win_t := 0.0   # Added: C-198 — 보스 승리 띠 남은 시간
var _win_txt := ""
var _win_big := false   # 구역·월드 보스: 리본
var _win_gem := 0.0
var _fail_g := 0   # Added: C-197 — 마지막으로 진 보스
var _fail_new := true   # Added: C-197 — 이 보스에게 처음 짐: 화면을 어둡게 하고 리본, 되풀이되면 남은 체력 막대만
var _fail_t := 0.0   # Added: 보스 도전 실패 띠 남은 시간
var _chest: Array = []   # Added: 보스 보물상자 [위치, y속도, 나이] — 떨어져 튕긴 뒤 0.7초에 열림
var _cp_shown := -1.0   # Added: 화면에 보이는 전투력 (목표값까지 굴러감)
var _skill_i := 0
var _skill_name := ""
const SKILL_COLS := [Color(1.0, 0.55, 0.2), Color(0.4, 0.9, 1.0), Color(1.0, 0.9, 0.4), Color(0.75, 0.6, 1.0), Color(1.0, 0.4, 0.3)]   # Modified: C-103 — 찌르기, 폭발
var _skill_ic := ""   # Added: C-103 — 이름 옆 그림


# Removed: func skill_fx(i: int, nm: String) -> void:
# Added: C-548 — 용사 스킬 이펙트의 색: 등급 순서 (N R SR SSR UR EX), 도감 그림과 같은 색
const SKILL_PAL := ["moon", "water", "fire", "leaf", "ice", "time"]
const SKILL_PAL_COL := [Color("c0b8ff"), Color("5cc4f8"), Color("ff9a2a"), Color("9be84a"), Color("9be8ff"), Color("d080ff")]
var _skill_r := 0


func skill_fx(i: int, nm: String, ic := "", rar := 0) -> void:   # Modified: C-548 — rar = 등급   # Modified: C-103 — i = 갈래, ic = 스킬 그림
	_skill_r = rar
	_skill_ic = ic
	_skill_t = 0.8
	_skill_i = i
	_skill_name = nm
	_shake_t = 0.25   # Added: 스킬 발동 흔들림
	_skill_snd(PlayerGame.SKILL_SHAPES[clampi(i, 0, PlayerGame.SKILL_SHAPES.size() - 1)])   # Added: C-468
	_atk_t = 0.3


# Added: 상단 알림 띠 — 위에서 내려와 2.2초 머문 뒤 올라감 (미션·업적 완료)
var _toast_w := 460.0   # Added: C-53 — 지금 알림의 폭 (누르는 범위도 같게)
var _toasts: Array = []   # [글, 남은 시간]


# Added: 세로 화면 — 한 줄 글이 max_w 안에 들어오도록 글자 크기를 줄임 (최소 12)
func _fit_fs(font: Font, txt: String, fs: int, max_w: float) -> int:
	while fs > 12 and font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > max_w:
		fs -= 1
	return fs


# Added: 동료 스킬 발동 — 동료들 위에 하늘색 글자가 떠오름
const ROLE_COLORS := {"탱커": Color("4da3ff"), "딜러": Color("ff5a4d"), "힐러": Color("5ee07a"), "지원": Color("ffd24d")}   # Added: C-25


# Removed: C-34 — comp_fx 로 대체
# func skill_pop(txt: String) -> void:
# 	if _floats.size() < 12:
# 		# Removed: _floats.append([txt, 1.8, Vector2(110.0 + randf() * 60.0, size.y * 0.5 - 40.0 - randf() * 30.0), Color(0.5, 0.9, 1.0), 15])
# 		_floats = _floats.filter(func(f): return f[4] != 15)   # Modified: C-30 — 스킬 이름끼리, LEVEL UP 과 겹치던 것 → 한 번에 하나, 고정 자리
# 		_floats.append([txt, 1.8, Vector2(112.0, size.y * 0.5 + 35.0), Color(0.5, 0.9, 1.0), 15])


# Added: C-34 — 동료 스킬 연출: 왼쪽에서 미끄러져 나오는 초상화 띠 + 역할별 이펙트
const CFX_T := 1.35   # Modified: C-461 — 1.1 (마지막 연출이 보일 만큼)
var _cfx: Array = []   # [역할, 초상화, 스킬 이름, 지난 시간]
static var _soft: GradientTexture2D   # 가장자리가 흐린 동그라미 (연기·빛)


func comp_fx(role: String, face: Texture2D, skill: String, col := "fire") -> void:   # Modified: C-453 — col: 도트 이펙트 색
	if _cfx.size() < 3:
		_cfx.append([role, face, skill, 0.0, col])
		_skill_snd({"탱커": "guard", "힐러": "heal", "지원": "buff"}.get(role, col))   # Added: C-468


var _snd_ms := -9999
var _snd_next := ""
func _skill_snd(nm: String) -> void:   # Added: C-468 — 스킬 소리 (tools/gen_sfx.py). 한꺼번에 쓰면 하나만 (공격 스킬이 먼저), 질주 중엔 생략
	if _snd_next == "":
		_snd_play.call_deferred()
	if _snd_next in ["", "guard", "heal", "buff"]:
		_snd_next = nm


func _snd_play() -> void:   # Added: C-468
	var nm := _snd_next
	_snd_next = ""
	if Time.get_ticks_msec() - _snd_ms < 500 or info.get("dash", false):
		return
	_snd_ms = Time.get_ticks_msec()
	sfx.call("s_" + (nm if ResourceLoader.exists("res://assets/sfx/s_%s.wav" % nm) else "cut"))


# Removed: func _glow(c: Vector2, r: float, col: Color) -> void:
# Added: C-453 — 도트 이펙트 (tools/gen_fx.py, 가로 8칸). p = 0~1 진행, 받침이 있는 모양은 at 이 바닥
const FX_BASE := {"bolt": 170.0, "pillar": 76.0, "heal": 91.0, "buff": 90.0, "guard": 74.0}
var _dot := 2.0   # 도트 한 칸 크기 (화면 픽셀에 맞춘 값)
var _shk := Vector2.ZERO   # 지금 화면 흔들림


func _fx(nm: String, p: float, at: Vector2, ang := 0.0, flip := Vector2.ONE) -> void:
	if p < 0.0 or p >= 1.0 or not opt["fx"]:   # Modified: C-549 — 설정에서 이펙트 끄기
		return
	var key := "fx_" + nm
	if not _cache.has(key):
		var ct := CanvasTexture.new()   # 확대해도 도트가 뭉개지지 않게
		ct.diffuse_texture = load("res://assets/fx/%s.png" % nm)
		ct.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_cache[key] = ct
	var t: Texture2D = _cache[key]
	var px := nm.begins_with("px_")   # Added: C-461 — pixelfx 시트 (tools/gen_pixelfx.py): 가로 20칸, 아래에서 12줄 위가 바닥
	var fn := 20.0 if px else 8.0
	var f := Vector2(t.get_width() / fn, t.get_height())
	draw_set_transform(_shk + at, ang, flip)
	draw_texture_rect_region(t, Rect2(-Vector2(f.x / 2.0, f.y - 12.0 if px else FX_BASE.get(nm.get_slice("_", 0), f.y / 2.0)) * _dot, f * _dot), Rect2(Vector2(int(p * fn) * f.x, 0), f), Color(1, 1, 1, minf((1.0 - p) * 5.0, 1.0) if px else 1.0))   # Modified: C-585 — 잘라 낸 끝이 뚝 끊기지 않게
	draw_set_transform(_shk)


func _aura(foot: Vector2, h: float, col: Color, n: int, k: float) -> void:   # Added: C-586 — 발밑 빛과 위로 피어오르는 도트 알갱이 n개 (용사 장비 등급, 동료 스킬)
	_glow(foot, (40.0 + 3.0 * sin(_t * 6.0)) * k, Color(col.lightened(0.2), 1.0), 0.35)
	for gi in range(n):
		var gq := fmod(_t * 0.9 + gi * 0.37, 1.0)
		var gs := _dot * (3.0 if gi % 3 == 0 else 2.0) * (1.0 - gq * 0.5)
		var gp := (foot + Vector2((float((gi * 5) % 9) - 4.0) * 7.5 * k, -gq * h)).snapped(Vector2(_dot, _dot))
		draw_rect(Rect2(gp, Vector2(gs, gs * 2.0)), Color(col.lightened(0.45), 1.0 - gq))


const DARK_WD := 8   # Added: C-601 — 이 월드부터는 배경도 몬스터도 어두워 윤곽이 묻히던 것 → 등 뒤에 연한 빛
const BACK_LIT := Color(0.86, 0.78, 1.0, 0.6)


func _glow(c: Vector2, r: float, col: Color, sq := 1.0) -> void:   # Modified: C-107 — sq: 세로로 눌러 바닥 그림자·발밑 빛으로
	if _soft == null:
		_soft = GradientTexture2D.new()
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.gradient = Gradient.new()
		_soft.gradient.set_color(0, Color.WHITE)
		_soft.gradient.set_color(1, Color(1, 1, 1, 0))
	# Removed: draw_texture_rect(_soft, Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), false, col)
	draw_texture_rect(_soft, Rect2(c - Vector2(r, r * sq), Vector2(r, r * sq) * 2.0), false, col)   # Modified: C-107


# Modified: C-453 — 도트 이펙트(_fx)로 바뀌어 안 씀
# Removed: func _poly(pts: PackedVector2Array, col: Color) -> void:   # Added: C-270 — 가장자리가 도트처럼 각지지 않는 도형
# Removed: 	draw_colored_polygon(pts, col)
# Removed: 	pts.append(pts[0])
# Removed: 	draw_polyline(pts, col, 1.5, true)


# Modified: C-453 — 도트 이펙트(_fx)로 바뀌어 안 씀
# Removed: func _blade(a: Vector2, b: Vector2, wid: float, col: Color) -> void:   # 가운데가 굵고 끝이 뾰족한 칼자국
# Removed: 	if wid < 1.0 or a.distance_to(b) < 4.0:   # Modified: C-270 — 0.3, 1.0 (다 그은 칼자국이 점선으로 끊겨 보이던 것)   # Added: C-58 — 넓이가 없으면 그리지 않음 (triangulation failed 오류)
# Removed: 		return
# Removed: 	# Removed: var n := (b - a).orthogonal().normalized() * wid
# Removed: 	var n := (b - a).orthogonal().normalized() * minf(wid, a.distance_to(b) * 0.2)   # Modified: C-270 — 막 긋기 시작한 칼자국이 마름모로 보이던 것
# Removed: 	var m := a.lerp(b, 0.6)
# Removed: 	# Removed: draw_colored_polygon(PackedVector2Array([a, m + n, b, m - n]), col)
# Removed: 	_poly(PackedVector2Array([a, m + n, b, m - n]), col)   # Modified: C-270


func _sx0() -> float:   # Added: C-76 — 가운데 띠의 왼쪽 끝 (세로 화면은 왼쪽 아이콘 줄 오른쪽)
	return 80.0 if _narrow() else 0.0


func _sw() -> float:   # 가운데 띠의 폭 (오른쪽 아이콘 줄 앞까지)
	return size.x - _sx0() - (88.0 if _narrow() else 0.0)


func _strip(y: float, h: float, col: Color, edge := Color(0, 0, 0, 0)) -> void:   # Added: C-76 — 화면을 가로질러 양옆 아이콘을 덮던 띠 → 아이콘 사이, 양 끝은 흐려짐
	var x0 := _sx0()
	var x1 := x0 + _sw()
	for r in [[y, h, col], [y, 3.0, edge], [y + h - 3.0, 3.0, edge]]:
		var cl := Color(r[2], 0.0)
		for q in [[x0, x0 + 90.0, cl, r[2]], [x0 + 90.0, x1 - 90.0, r[2], r[2]], [x1 - 90.0, x1, r[2], cl]]:
			draw_polygon(PackedVector2Array([Vector2(q[0], r[0]), Vector2(q[1], r[0]), Vector2(q[1], r[0] + r[1]), Vector2(q[0], r[0] + r[1])]), PackedColorArray([q[2], q[3], q[3], q[2]]))


# Added: C-340 — 용사 그림마다 [키 배율, 발 x, 머리 x, 머리 위 y, 등 x, 등 y, 머리 폭] (그림 크기에 대한 비율, 키 배율과 머리 폭은 용사 키 기준)
const HERO_PIC := {"hero": [1.0, 0.5, 0.51, 0.05, 0.5, 0.27, 0.13], "hero_atk": [1.0, 0.45, 0.6, 0.13, 0.62, 0.3, 0.13]}


func _hero_rect(pic: String, foot: Vector2, k: float) -> Rect2:   # Added: C-340
	var tx := _tex(pic)
	var h: float = 105.0 * k * HERO_PIC[pic][0]
	var w: float = h * tx.get_width() / tx.get_height()
	return Rect2(foot - Vector2(w * HERO_PIC[pic][1], h), Vector2(w, h))


# Removed: func _hero_draw(ci: CanvasItem, pic: String, r: Rect2, own: Dictionary, k: float, flap := 0.0) -> void:   # Added: C-340 — 날개는 등에, 왕관은 머리에
func _hero_draw(ci: CanvasItem, pic: String, r: Rect2) -> void:   # Modified: C-346 — 왕관·날개 없앰 / Added: C-340
	# C-346 — 왕관·날개 없앰
	# Removed: var a: Array = HERO_PIC[pic]
	var tx := func(n: String) -> Texture2D: return _tex(n) if ci == self else UiTheme.sprite(n)   # 전투는 도트, 메뉴는 일러스트
	# C-346 — 왕관·날개 없앰
	# Removed: if own.get("wings", false):
	# Removed: 	var wt: Texture2D = tx.call("cos_wings")
	# Removed: 	var ws := Vector2(118.0, 118.0 * wt.get_height() / wt.get_width() * (1.0 + flap)) * k
	# Removed: 	ci.draw_texture_rect(wt, Rect2(r.position + r.size * Vector2(a[4], a[5]) - ws * Vector2(0.5, 0.75), ws), false)
	ci.draw_texture_rect(tx.call(pic), r, false)
	# C-346 — 왕관·날개 없앰
	# Removed: if own.get("costume", false):
	# Removed: 	var ct: Texture2D = tx.call("cos_crown")
	# Removed: 	var cw: float = 105.0 * k * a[6]
	# Removed: 	var cs := Vector2(cw, cw * ct.get_height() / ct.get_width())
	# Removed: 	ci.draw_texture_rect(ct, Rect2(r.position + r.size * Vector2(a[2], a[3]) - Vector2(cs.x * 0.5, cs.y * 0.72), cs), false)


# Removed: func draw_hero(ci: CanvasItem, foot: Vector2, k: float, own: Dictionary) -> void:   # Added: C-77 — 메뉴에서 쓰는 용사 그림 (산 날개·탈것·왕관을 전투 화면처럼 입힘)
func draw_hero(ci: CanvasItem, foot: Vector2, k: float, _own := {}) -> void:   # Modified: C-346 — 왕관·날개 없앰 (입힐 것이 없어 _own 은 안 씀) / Added: C-77 — 메뉴에서 쓰는 용사 그림
	# Removed: _hero_draw(ci, "hero", _hero_rect("hero", foot, k), own, k)   # Modified: C-340 — 탈것 없앰
	_hero_draw(ci, "hero", _hero_rect("hero", foot, k))   # Modified: C-346 — 왕관·날개 없앰
	# Removed: var ht := _tex("hero")
	# Removed: var hh := 105.0 * k
	# Removed: var hw := hh * ht.get_width() / ht.get_height()
	# Removed: var lift := 34.0 * k if own.get("mount", false) else 0.0
	# Removed: var hp := foot - Vector2(hw / 2.0, hh + lift)
	# Removed: if own.get("wings", false):
	# Removed: var ws := 5.0 * k * _tex("cos_wings").get_size()
	# Removed: ci.draw_texture_rect(_tex("cos_wings"), Rect2(Vector2(foot.x - 10.0 * k - ws.x / 2.0, hp.y + hh * 0.52 - ws.y / 2.0), ws), false)
	# Removed: if own.get("mount", false):
	# Removed: var ms := 5.0 * k * _tex("cos_mount").get_size()
	# Removed: ci.draw_texture_rect(_tex("cos_mount"), Rect2(Vector2(foot.x - 34.0 * k, foot.y - ms.y + 2.0), ms), false)
	# Removed: ci.draw_texture_rect(ht, Rect2(hp, Vector2(hw, hh)), false)
	# Removed: if own.get("costume", false):
	# Removed: var cs := 5.0 * k * _tex("cos_crown").get_size()
	# Removed: ci.draw_texture_rect(_tex("cos_crown"), Rect2(Vector2(foot.x - cs.x / 2.0, hp.y - cs.y * 0.7), cs), false)


# Added: C-123 — 용사 앞을 가르는 초승달. 앞쪽 끝이 먼저 지나가고 꼬리가 따라 사라짐
# Modified: C-453 — 도트 이펙트(_fx)로 바뀌어 안 씀
# Removed: func _draw_slash(c: Vector2, r: float) -> void:
# Removed: 	var p := 1.0 - _slash_t / SLASH_T
# Removed: 	var a0 := lerpf(-1.5, 0.9, maxf(0.0, p * 1.5 - 0.5))
# Removed: 	var a1 := lerpf(-1.5, 1.3, minf(1.0, p * 2.2))
# Removed: 	if a1 - a0 < 0.1:
# Removed: 		return
# Removed: 	for lay in [[1.0, 0.46, Color(0.55, 0.85, 1.0, 0.5)], [0.97, 0.26, Color(1, 1, 1, 0.95)]]:
# Removed: 		var pts := PackedVector2Array()
# Removed: 		for side in [0, 1]:
# Removed: 			for j in range(13):
# Removed: 				var q := j / 12.0 if side == 0 else 1.0 - j / 12.0
# Removed: 				var a := lerpf(a0, a1, q) * (-1.0 if _slash_up else 1.0)
# Removed: 				var rr: float = r * lay[0] * (1.0 if side == 0 else 1.0 - lay[1] * sin(q * PI * 0.94 + 0.09))
# Removed: 				pts.append(c + Vector2(cos(a), sin(a)) * rr)
# Removed: 		# Removed: draw_colored_polygon(pts, Color(lay[2], lay[2].a * (1.0 - p * p)))
# Removed: 		_poly(pts, Color(lay[2], lay[2].a * (1.0 - p * p)))   # Modified: C-270


func _foot_fx(i: int, foot: Vector2) -> void:   # Added: C-587 — 치유·지원: 같은 그림 넷이 한 줄로 파티를 덮던 것 → 서 있는 사람 발밑에서 차례로, 몸 뒤에
	for fx: Array in _cfx:
		if fx[0] in ["힐러", "지원"]:
			_fx("heal_heal" if fx[0] == "힐러" else "buff_gold", (fx[3] / CFX_T - i * 0.12) / 0.64, foot)


func _draw_cfx(font: Font, hx: float, ground: float, k: float) -> void:
	for fi in range(_cfx.size()):
		var fx: Array = _cfx[fi]
		var p: float = clampf(fx[3] / CFX_T, 0.0, 1.0)
		var a := clampf((1.0 - p) * 2.5, 0.0, 1.0)
		var col: Color = ROLE_COLORS[fx[0]]
		var tgt := Vector2(size.x * 0.66, ground - 45.0 * k)
		match fx[0]:
			"딜러":   # 적을 세 번 벰
				if ResourceLoader.exists("res://assets/fx/px_%s.png" % fx[4]):   # Added: C-461 — 마지막 한 방은 속성마다 다른 연출 (불 운석, 번개, 얼음 가시…)
					_fx("px_" + str(fx[4]), (p - 0.25) / 0.75, Vector2(tgt.x + (45.0 * _dot if fx[4] == "ice" else 0.0), ground + 6.0))   # 얼음은 옆으로 넓어 아군 발밑을 덮지 않게 오른쪽으로
				for i in range(2):   # Modified: C-461 — 3 → 2
					var q := clampf(p * 3.6 - i * 0.55, 0.0, 1.0)
					if q <= 0.0 or q >= 1.0:
						continue
					# Removed: var d := Vector2.from_angle([-0.7, 0.75, -0.1][i]) * 95.0 * k
					# Removed: var a0 := tgt - d
					# Removed: var a1 := a0.lerp(tgt + d, minf(1.0, q * 2.5))
					# Removed: _glow(tgt, 70.0 * k, Color(col, 0.5 * (1.0 - q)))
					# Removed: _blade(a0, a1, 11.0 * k * (1.0 - q), Color(col, 0.9))
					# Removed: _blade(a0, a1, 5.0 * k * (1.0 - q), Color.WHITE)
					_fx("bigcut_" + str(fx[4]), q, tgt, [0.0, 0.0, 0.55][i], [Vector2.ONE, Vector2(-1, 1), Vector2.ONE][i])   # Modified: C-453 — 동료마다 자기 색
			"탱커":   # 일행 앞에 방패막
				var sc := Vector2(hx - 40.0 * k, ground - 30.0 * k)
				# Removed: var r := (70.0 + 30.0 * minf(1.0, p * 5.0)) * k
				# Removed: var pts := PackedVector2Array([sc])
				# Removed: for i in range(25):
				# Removed: 	pts.append(sc + Vector2.from_angle(lerpf(-1.5, 0.45, i / 24.0)) * r)
				# Removed: draw_colored_polygon(pts, Color(col, 0.16 * a))
				# Removed: for i in range(3):
				# Removed: 	draw_arc(sc, r - i * 7.0 * k, -1.5, 0.45, 32, Color(col.lightened(0.25 * i), (0.9 - 0.3 * i) * a), 5.0 - i, true)
				# Removed: var sh := sc + Vector2.from_angle(lerpf(-1.4, 0.4, fmod(p * 2.0, 1.0))) * r
				# Removed: _glow(sh, 20.0 * k, Color(1, 1, 1, a))
				_fx("guard_guard", p, sc + Vector2(44.0 * _dot, 0.0))   # Modified: C-453
			"힐러":   # 일행 위로 초록 빛과 십자
				# Removed: for i in range(4):
				# Removed: 	_glow(Vector2(hx - i * 45.0 * k, ground - 25.0 * k), 42.0 * k, Color(col, 0.35 * a))
				# Removed: for i in range(9):
				# Removed: 	var q := fmod(p * 1.4 + i * 0.21, 1.0)
				# Removed: 	var c := Vector2(hx + (20.0 - 21.0 * i) * k, ground - (5.0 + 100.0 * q) * k)
				# Removed: 	var z := (5.0 + float(i % 3) * 2.0) * k
				# Removed: 	var pc := Color(col.lightened(0.35), a * sin(q * PI))
					# Removed: draw_rect(Rect2(c - Vector2(z, z / 3.0), Vector2(z * 2.0, z / 1.5)), pc)
					# Removed: draw_rect(Rect2(c - Vector2(z / 3.0, z), Vector2(z / 1.5, z * 2.0)), pc)
				# Removed: 	var w := z / 2.8   # Modified: C-270 — 네모 두 개를 겹친 십자 → 테두리가 매끈한 십자
				# Removed: 	_glow(c, z * 2.2, Color(col, pc.a * 0.6))
				# Removed: 	var cr := PackedVector2Array()
				# Removed: 	for qk in range(4):
				# Removed: 		for pt in [Vector2(-w, -z), Vector2(w, -z), Vector2(w, -w)]:
				# Removed: 			cr.append(c + pt.rotated(qk * PI / 2.0))
				# Removed: 	_poly(cr, pc)
				# Removed: for i in range(4):   # Modified: C-453
				# Removed: 	_fx("heal_heal", p, Vector2(hx - i * (38.0 if size.y >= 700.0 else 45.0) * k, ground + 8.0))   # Modified: C-511 — 크게 볼 때는 동료가 선 자리만큼만
				pass   # Modified: C-587 — _foot_fx 가 사람마다 몸 뒤에 그림
			_:   # 지원: 발밑 금빛 고리 + 위로 솟는 화살표
				# Removed: var gc := Vector2(hx - 60.0 * k, ground)
				# Removed: draw_set_transform(gc, 0.0, Vector2(1.0, 0.28))
				# Removed: for i in range(2):
				# Removed: 	draw_arc(Vector2.ZERO, (50.0 + 70.0 * p + 18.0 * i) * k, 0.0, TAU, 48, Color(col, a * (0.9 - 0.4 * i)), 7.0, true)
				# Removed: draw_set_transform(Vector2.ZERO)
				# Removed: for i in range(6):
				# Removed: 	var q := fmod(p * 1.3 + i * 0.29, 1.0)
				# Removed: 	var c := Vector2(hx + (15.0 - 30.0 * i) * k, ground - (10.0 + 95.0 * q) * k)
				# Removed: 	draw_polyline(PackedVector2Array([c + Vector2(-9, 8) * k, c, c + Vector2(9, 8) * k]), Color(col.lightened(0.3), a * sin(q * PI)), 4.0 * k, true)
	# Removed: if _cfx.is_empty() or _toast_on() or maxf(_banner_t, maxf(_warn_t, _fail_t)) > 0.0:   # 큰 띠가 떠 있으면 초상화 띠는 생략
				# Removed: for i in range(4):   # Modified: C-453
				# Removed: 	_fx("buff_gold", p, Vector2(hx - i * (38.0 if size.y >= 700.0 else 45.0) * k, ground + 8.0))   # Modified: C-511 — 크게 볼 때는 동료가 선 자리만큼만
				pass   # Modified: C-587 — _foot_fx 가 사람마다 몸 뒤에 그림
	if _cfx.is_empty() or _toast_on() or maxf(maxf(_banner_t, _win_t), maxf(_warn_t, _fail_t)) > 0.0:   # Modified: C-198 — 큰 띠가 떠 있으면 초상화 띠는 생략
		return
	var ct: Array = _cfx[-1]
	var cp: float = clampf(ct[3] / CFX_T, 0.0, 1.0)
	var ca := clampf((1.0 - cp) * 4.0, 0.0, 1.0)
	var cc: Color = ROLE_COLORS[ct[0]]
	var cw := 96.0 + font.get_string_size(ct[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var x := lerpf(-cw, 80.0 if _narrow() else 20.0, 1.0 - pow(1.0 - minf(1.0, cp * 6.0), 3.0))
	var y := maxf(96.0, ground - 180.0 * k - (90.0 if size.y >= 700.0 else 40.0))   # 용사 체력 막대 위 (Modified: C-118 — 큰 화면에서 이름을 가리던 것)
	draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + cw + 14.0, y), Vector2(x + cw - 8.0, y + 58.0), Vector2(x, y + 58.0)]), Color(0.04, 0.05, 0.14, 0.88 * ca))
	draw_line(Vector2(x, y + 58.0), Vector2(x + cw - 8.0, y + 58.0), Color(cc, ca), 4.0)
	if ct[1] != null:
		draw_texture_rect(ct[1], Rect2(x + 4.0, y - 8.0, 66.0, 66.0), false, Color(1, 1, 1, ca))
	draw_string_outline(font, Vector2(x + 78.0, y + 38.0), ct[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 6, Color(0.03, 0.03, 0.08, ca))
	draw_string(font, Vector2(x + 78.0, y + 38.0), ct[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(cc.lightened(0.45), ca))


func toast(txt: String) -> void:
	# Removed: if _toasts.size() < 3:
	if _toasts.size() < 3 and not _toasts.any(func(t): return t[0] == txt):   # Modified: C-161 — 같은 글이 줄지어 뜨지 않게
		_toasts.append([txt, 2.4])


# Added: 전투력 상승 알림 — 전투력 글자 옆에 초록 "▲ +n%" 가 떠오름
var _pw_t := 0.0


func power_up() -> void:   # Added: C-147 — 강화한 순간 용사 발밑에서 솟는 빛
	_pw_t = 0.7


func cp_up(pct: float) -> void:
	# Removed: _floats.append(["전투력 ▲ +%s%%" % (("%.1f" % pct) if pct < 100.0 else NumFmt.korean(pct)), 1.6, Vector2(size.x - 470, 70) if not _narrow() else Vector2(size.x * 0.5 - 60, 72), Color(0.4, 1.0, 0.5), 20])   # Modified: 세로 화면은 가운데   # Modified: 상세 버튼과 겹치지 않게 전투력 글자 왼쪽   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
	_floats = _floats.filter(func(f): return not f[0].begins_with("▲"))
	# Removed: _floats.append(["▲ +%s%%" % (("%.1f" % pct) if pct < 100.0 else NumFmt.korean(pct)), 1.6, Vector2(size.x - 470, 70) if not _narrow() else Vector2(size.x * 0.5 - 40, 86), Color(0.4, 1.0, 0.5), 20])   # Modified: C-30 — 위쪽 막대와 겹치던 것 → 막대 아래
	# Removed: _floats.append(["▲ x%s" % NumFmt.korean(1.0 + pct / 100.0) if pct >= 1000.0 else "▲ +%.1f%%" % pct, 1.6, Vector2(size.x - 470, 70) if not _narrow() else Vector2(size.x * 0.5 - 40, 74), Color(0.4, 1.0, 0.5), 20])   # Modified: C-33 — 수천 % 는 몇 배로   # Modified: C-46 — 86 → 74, 알림 띠에 가리던 것
	_floats.append(["▲ x%s" % NumFmt.korean(1.0 + pct / 100.0) if pct >= 1000.0 else "▲ +%.1f%%" % pct, 1.6, Vector2(size.x - 470, 70) if not _narrow() else Vector2(size.x, 92), Color(0.4, 1.0, 0.5), 20])   # Modified: C-516 — 뜨자마자 위쪽 막대 뒤로 숨던 것 → 막대 오른쪽, 전투력 숫자 아래


# Added: 월드 개방 = 신규 등급 업데이트 느낌의 큰 배너 (4초)
# Removed: func rebirth(gain: int) -> void:   # Added: C-115 — 환생 순간 암전 (월드 이동 연출 재사용)
func rebirth(got: String) -> void:   # Modified: C-195 — 얻은 것을 글로 받음 / C-115 — 환생 순간 암전 (월드 이동 연출 재사용)
	_world_t = 2.2
	# Removed: _world_txt = "환생\n증표 +%d" % gain
	_world_txt = "환생\n" + got   # Modified: C-195
	_world_n = 0   # Added: C-359


func banner(txt: String) -> void:
	if _banner_t > 0.0:   # Added: C-53
		if _banner_q.size() < 3 and txt != _banner_txt and not _banner_q.has(txt):
			_banner_q.append(txt)
		return
	# Removed: _banner_t = 4.0
	_banner_t = 2.5   # Modified: C-34 — 짧게
	_banner_txt = txt
	# Removed: _flash_t = 1.2
	_flash_txt = ""   # Added: C-53 — 배너가 뜰 때 옛 알림 글이 다시 번쩍이던 것
	_flash_t = 1.2
	for k in range(40):
		_sparks.append([Vector2(randf_range(0, size.x), size.y * 0.3), Vector2(randf_range(-80, 80), randf_range(-260, -40)), 1.2])


# Added: C-126 — 몬스터 셋의 연출 상태 [체력, 보이는 체력, 등장 0→1, 쓰러짐 남은 시간]. 게임 진행과 무관한 그림일 뿐
const DIE_T := 0.35
const BDIE_T := 0.7   # Added: C-127 — 쓰러지는 보스
var _bdie := 0.0
var _bin := 1.0   # 보스 등장 0→1
var _b_pic: Texture2D
var _b_tint := Color.WHITE   # Added: C-141
# Added: C-141 — 구역 보스 9종(은색 그림)에 입히는 월드 색
const ZONE_TINT := [Color("d9ffb8"), Color("a9e08a"), Color("ffe09a"), Color("b5e6ff"), Color("8fb8ff"), Color("ff9c80"), Color("fff3c4"), Color("cfa8ff"), Color("ff8a9c"), Color("b58fe0")]


static func boss_pic(g: int) -> String:   # Added: C-141 — 월드 보스는 월드 그림, 구역 보스는 구역 1~9 그림
	var z := posmod(g / 500, 10)
	return "boss_%d" % Formulas.world_of(clampi(g, 1, Formulas.TOTAL)) if z == 0 else "zone_boss_%d" % (z - 1)


var _b_rect := Rect2()
# Removed: var _mons := [[1.0, 1.0, 1.0, 0.0], [1.0, 1.0, 1.0, 0.0], [1.0, 1.0, 1.0, 0.0]]
var _mons := range(5).map(func(_i): return [1.0, 1.0, 1.0, 0.0])   # Modified: C-139 — 3 → 5 (크게 볼 때 뒷줄 둘)
var _shot_ph := {}   # Added: C-139 — 동료 탄이 막 맞았는지
var _aim := 0   # 지금 노리는 몬스터
# Removed: var _mon_mid := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var _mon_mid := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]


func _mon_n() -> int:   # Added: C-139 — 지금 서 있는 몬스터 수 (작게 3, 크게 5)
	return 5 if size.y >= 700.0 else 3


func _hit_mon() -> void:   # 세 대면 쓰러짐
	_aim %= _mon_n()   # Added: C-139 — 화면이 작아지면 뒷줄은 없음
	_hit_i = _aim
	_mons[_aim][0] -= 0.34
	if _mons[_aim][0] <= 0.0:
		_kill_mon()


func _kill_mon() -> void:
	var m: Array = _mons[_aim]
	if m[3] > 0.0 or _mon_mid[_aim] == Vector2.ZERO:   # 모두 쓰러지는 중 (질주)
		return
	m[0] = 0.0
	m[3] = DIE_T
	_drop(_mon_mid[_aim])
	# Removed: for n in range(1, 3):   # 다음은 서 있는 몬스터
		# Removed: var j := (_aim + n) % 3
	for n in range(1, _mon_n()):   # 다음은 서 있는 몬스터   # Modified: C-139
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


func _win(txt: String, big: bool, gem: float) -> void:   # Added: C-198 — 보스 승리 띠와 받은 다이아 (전에는 다이아가 말없이 들어옴)
	if _banner_t > 0.0 and not big:   # Added: C-313 — 2초마다 보스를 잡으면 기다리던 개방 띠가 끝없이 밀림
		return
	_win_t = 2.2
	_win_txt = txt
	_win_big = big
	_win_gem = gem
	_warn_t = 0.0


func _draw_win() -> void:   # Added: C-198
	# Removed: if _win_t <= 0.0 or in_contest() or _banner_t > 0.0:
	if _win_t <= 0.0 or in_contest():   # Modified: C-313 — 새 던전이 열리면 보스 승리 글과 받은 다이아가 안 보이던 것 → 승리 글 먼저, 개방 띠는 그다음
		return
	var font := get_theme_default_font()
	var a := clampf(_win_t * 2.0, 0.0, 1.0)
	var pop := 1.0 + 0.25 * clampf(1.0 - (2.2 - _win_t) / 0.15, 0.0, 1.0)   # 처음에 톡 커짐
	var cx := _sx0() + _sw() / 2.0
	# Removed: var y := size.y * 0.36 + 24.0
	# Removed: var y := size.y * 0.36 + 24.0 if size.y >= 600.0 else 80.0   # Modified: C-200 — 나눠 보기에서 용사 이름·체력 막대와 겹치던 것
	var y := size.y * 0.30 + 24.0 if size.y >= 600.0 else 80.0   # Modified: C-291 — 받은 다이아가 용사 체력 막대를 덮던 것
	var gy := y + (62.0 if _win_big else 42.0)
	if _world_t > 0.0:   # 새 월드 장막 위: 월드 이름 위쪽과 몬스터 줄 아래쪽
		cx = size.x / 2.0
		y = size.y * 0.42 - 66.0
		gy = size.y * 0.42 + 172.0
	var fs := int((30 if _win_big else 34) * pop)
	if _win_big:
		UiTheme.ribbon(self, Vector2(cx, y), 300.0 * pop, 62.0 * pop, Color("b8322c"), a)
	for o in [true, false]:
		if o:
			draw_string_outline(font, Vector2(cx - 200.0, y + fs * 0.36), _win_txt, HORIZONTAL_ALIGNMENT_CENTER, 400.0, fs, 8, Color(0.03, 0.03, 0.08, a))
		else:
			draw_string(font, Vector2(cx - 200.0, y + fs * 0.36), _win_txt, HORIZONTAL_ALIGNMENT_CENTER, 400.0, fs, Color(1.0, 0.92, 0.5, a))
	if _win_gem <= 0.0:
		return
	var t := "+%s" % NumFmt.korean(_win_gem)
	var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var r := Rect2(cx - (tw + 66.0) / 2.0, gy - 21.0, tw + 66.0, 42.0)
	var bx := UiTheme.box(Color(0.06, 0.07, 0.18, 0.92 * a), Color(UiTheme.GOLD, a), 21, 2)
	draw_style_box(bx, r)
	var ic := _tex("cur_gem")
	var isz := ic.get_size() * 34.0 / ic.get_height()
	draw_texture_rect(ic, Rect2(Vector2(r.position.x + 30.0, gy) - isz / 2.0, isz), false, Color(1, 1, 1, a))
	draw_string(font, Vector2(r.position.x + 50.0, gy + 9.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1, 1, 1, a))


func update_state(d: Dictionary) -> void:
	var g: int = d["g"]
	if _last_g >= 0 and g > _last_g and not in_contest():   # Modified: C-128
		if info.get("boss", false):   # Modified: 일반 처치 글자는 뺌 (질주 중 화면이 '처치'로 덮임, 보상은 동전으로 보임) — 보스만 크게
			_floats = _floats.filter(func(q): return not (q[0].ends_with("처치!") or q[0].ends_with("격파!")))   # Added: C-76 — 연달아 잡으면 같은 글이 겹쳐 쌓이던 것
			var kkind: String = str(info.get("boss_kind", ""))   # Added: 구역·월드 보스 처치는 글자·크기를 키우고 파편을 더 뿌림
			if kkind != "" and not d.get("dash", false):
				# Removed: _floats.append(["월드 보스 격파!" if kkind == "월드 보스" else "구역 보스 처치!", 2.0, Vector2(size.x * 0.34, size.y * (0.32 + (0.05 if _narrow() and size.y >= 600.0 else 0.0))), Color(1, 0.55, 0.45) if kkind == "월드 보스" else Color(1, 0.85, 0.3), 42])   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)   # Modified: C-108 — 낮은 화면에서 용사 이름과 겹치던 것   # Modified: C-117 — 커진 용사 이름과 겹치지 않게 위로
				# Removed: _floats.append(["월드 보스 격파!" if kkind == "월드 보스" else "구역 보스 처치!", 2.6, Vector2(size.x * 0.27, size.y * (0.32 + (0.05 if _narrow() and size.y >= 600.0 else 0.0))), Color(1, 0.88, 0.3), 54])   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)   # Modified: C-108 — 낮은 화면에서 용사 이름과 겹치던 것   # Modified: C-117 — 커진 용사 이름과 겹치지 않게 위로   # Modified: C-140 — 흐린 분홍 → 큰 금색
				_win("월드 보스 격파!" if kkind == "월드 보스" else "구역 보스 처치!", true, float(d.get("boss_gem", 0.0)))   # Modified: C-198
				for k in range(30):
					_sparks.append([Vector2(size.x * 0.74, size.y * 0.5), Vector2(randf_range(-320, 320), randf_range(-420, -80)), 1.1])
			else:
				# Removed: _floats.append(["보스 처치!", 1.4, Vector2(size.x * (0.38 + randf() * 0.06), size.y * (0.3 + randf() * 0.1 + (0.1 if _narrow() else 0.0))), Color(1, 0.95, 0.4), 34])   # Modified: 세로 화면은 0.1 아래로 (위쪽 알림 띠 y 92~132 와 겹침)   # Modified: x 0.64~0.78 → 0.38~0.44 (피해 숫자 구역 x 0.58~0.78 왼쪽으로 옮겨 겹침 방지, 위쪽은 미션 알림 띠와 겹침)   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
				if d.get("dash", false):   # Modified: C-198
					_floats.append(["보스 처치!", 1.4, Vector2(size.x * 0.3, size.y * (0.35 + (0.05 if _narrow() and size.y >= 600.0 else 0.0))), Color(1, 0.95, 0.4), 34])   # Modified: C-54 — 피해 숫자 자리와 겹치지 않게 왼쪽 고정   # Modified: C-108 — 낮은 화면에서 용사 이름과 겹치던 것   # Modified: C-117 — 커진 용사 이름과 겹치지 않게 위로
				else:
					_win("보스 처치!", false, float(d.get("boss_gem", 0.0)))
#			_floats.append(["보스 처치!", 1.4, Vector2(size.x * (0.64 + randf() * 0.14), size.y * (0.3 + randf() * 0.2)), Color(1, 0.95, 0.4), 34])   # Removed
		_boss_hp = 1.0
		if info.get("boss", false) and _chest.is_empty() and not d.get("dash", false):   # Added: 보물상자 드롭 (질주 중엔 생략)
			# Removed: _chest = [Vector2(size.x * 0.62, size.y * 0.35), -320.0, 0.0]
			_chest = [Vector2(size.x * 0.62, _ground() - 90.0), -320.0, 0.0]   # Modified: C-54 — 크게 볼 때 공중에서 열리던 것 → 바닥에 떨어진 뒤 열림
			_shake_t = 0.25   # Added: 보스 처치 흔들림 (질주 중엔 생략)
			_stop_t = 0.09   # Added: 히트 스톱 — 처치 순간 화면 움직임을 잠깐 멈춤 (타격감, 상용 액션 공통)
			sfx.call("boss_kill")   # Added: 보스 처치음
		if info.get("boss", false):   # Modified: C-126 — 한 자리에서만 나던 동전·연기·파편 → 쓰러진 몬스터 자리에서
			_drop(Vector2(size.x * 0.7, _ground() - 95.0))
			_bdie = BDIE_T if _b_pic != null else 0.0   # Added: C-127
			for m in _mons:   # 보스 뒤에는 새 무리가 걸어 들어옴
				m[0] = 1.0; m[1] = 1.0; m[2] = 0.0; m[3] = 0.0
		else:
			_kill_mon()
# Removed: 		for k in range(3 if _coins.size() < 40 else 0):   # Added: 골드 동전 드롭 (질주 중 과다 방지로 최대 40개)
			# Removed: _coins.append([Vector2(size.x * 0.7, size.y * 0.6), Vector2(randf_range(-160, 160), randf_range(-260, -120)), 0.0])
# Removed: 			_coins.append([Vector2(size.x * 0.7, _ground() - 100.0), Vector2(randf_range(-160, 160), randf_range(-260, -120)), 0.0])   # Modified: C-54
# Removed: 		if _poofs.size() < 6:   # Added: 처치 연기 (질주 중 과다 방지로 최대 6개)
			# Removed: _poofs.append([Vector2(size.x * 0.7, size.y * 0.62), 0.0])
# Removed: 			_poofs.append([Vector2(size.x * 0.7, _ground() - 90.0), 0.0])   # Modified: C-54
# Removed: 		for k in range(10):   # Added: 처치 파편(픽셀 네모)
# Removed: 			_sparks.append([Vector2(size.x * 0.7, size.y * 0.55), Vector2(randf_range(-120, 120), randf_range(-200, -40)), 0.7])
	# Removed: if _last_g >= 0 and int(d.get("world", 0)) > int(info.get("world", 0)) and info.has("world"):
	if _last_g >= 0 and info.has("world") and int(d.get("world", 0)) > maxi(int(info["world"]), int(info.get("top_world", 0))):   # Modified: C-446 — 환생할 때마다 이미 깬 월드의 소개가 다시 화면을 덮던 것 → 처음 간 월드만   # Added: 새 월드 진입 → 암전 + 월드 이름 카드
		_world_t = 2.2
		_world_txt = "WORLD %d\n%s" % [int(d["world"]), str(d.get("world_name", ""))]
		_world_n = int(d["world"])   # Added: C-359
	if d.get("boss", false) and not info.get("boss", false):   # Added: 보스 등장 순간 경고 (질주 중엔 생략)
		_boss_time = float(d.get("boss_lim", BOSS_TIME))   # Modified: C-455
		# Removed: _bin = 0.0   # Added: C-127
		_bin = _bin if in_contest() else 0.0   # Modified: C-256 — 레이드·길드 보스와 싸우는 중 뒤 사냥이 보스에 닿으면 싸우던 적이 사라졌다 다시 나오던 것
		if not d.get("dash", false):
			_warn_t = 2.6 if str(d.get("boss_kind", "")) == "월드 보스" else 1.8   # Modified: 월드 보스는 경고 더 길게
	if info.get("boss", false) and not d.get("boss", false):   # Added: C-107 — 이미 쓰러진 보스의 등장 띠가 남던 것
		_warn_t = minf(_warn_t, 0.2) if _banner_t <= 0.0 else 0.0
	_last_g = g
	info = d


var _stop_t := 0.0   # Added: 히트 스톱 남은 시간 (화면 연출만, 게임 진행과 무관)


func _process(dt: float) -> void:
	if _stop_t > 0.0:   # Added: 히트 스톱 동안 연출 시간을 5% 로
		_stop_t -= dt
		dt *= 0.05
	_t += dt
	_dmg_t += dt
	_flash_t = maxf(_flash_t - dt, 0.0)
	if in_contest():   # Added: C-35
		_ct_step(dt)
	for cx in _cfx:   # Added: C-34
		cx[3] += dt
	_cfx = _cfx.filter(func(cx): return cx[3] < CFX_T)
	if _idle_n > 120:   # Added: C-462 — 지나간 몬스터·보스의 장면을 비움 (지금 보이는 9마리는 54장)
		for ck in _cache.keys():
			if str(ck).begins_with("idle_"):
				_cache.erase(ck)
		_idle_n = 0
	_skill_t = maxf(_skill_t - dt, 0.0)   # Added
	_pw_t = maxf(_pw_t - dt, 0.0)   # Added: C-147
	_bdie = maxf(_bdie - dt, 0.0)   # Added: C-127
	_bin = minf(_bin + dt * (7.0 if in_contest() else 3.0), 1.0)
	for m in _mons:   # Added: C-126
		m[1] = lerpf(m[1], m[0], minf(1.0, dt * 14.0))
		if m[3] > 0.0:
			m[3] -= dt
			if m[3] <= 0.0:
				m[0] = 1.0; m[1] = 1.0; m[2] = 0.0; m[3] = 0.0
		else:
			m[2] = minf(m[2] + dt * 4.0, 1.0)
	# Removed: _fail_t = maxf(_fail_t - dt, 0.0)   # Added
	_fail_t = maxf(_fail_t - dt, 0.0)   # Added
	_win_t = maxf(_win_t - dt, 0.0)   # Added: C-198
	_gob_hit = maxf(_gob_hit - dt, 0.0)   # Added: C-188
	_shake_t = maxf(_shake_t - dt, 0.0)   # Added
	_world_t = maxf(_world_t - dt, 0.0)   # Added
	# Removed: if _toast_on():   # Added: 알림 띠는 하나씩 차례로
	if _toast_on() or (not _toasts.is_empty() and not is_visible_in_tree()):   # Modified: C-246 — 가려져 있으면 큰 띠를 기다리지 않음
		if _toasts[0].size() < 3 and not is_visible_in_tree():   # Added: C-246 — 메뉴를 크게 펼친 동안 알림이 아무도 못 본 채 지나가던 것 → 제목 줄에
			_toasts[0].append(true)
			on_hidden_flash.call(str(_toasts[0][0]))
		_toasts[0][1] -= dt
		if _toasts[0][1] <= 0.0:
			_toasts.pop_front()
	if not _chest.is_empty():   # Added: 보물상자 낙하·튕김·열림
		_chest[2] += dt
		_chest[1] += 1400.0 * dt
		var ny: float = _chest[0].y + _chest[1] * dt
		# Removed: var floor_y := size.y * 0.78
		var floor_y := _ground()   # Modified: C-54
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
	var cpt: float = float(info.get("cp_val", 0.0))   # Added: 전투력 롤링 — 로그 눈금으로 약 0.6초에 목표값 도달
	if _cp_shown <= 0.0 or cpt <= 0.0:
		_cp_shown = cpt
	else:
		_cp_shown = exp(lerpf(log(_cp_shown), log(cpt), minf(1.0, dt * 8.0)))
		if absf(_cp_shown - cpt) / cpt < 0.002:
			_cp_shown = cpt
	# Removed: _banner_t = maxf(_banner_t - dt, 0.0)
	# Removed: if _world_t <= 0.0:   # Modified: C-33 — 월드 이름 카드가 끝난 뒤에
	if _world_t <= 0.0 and _win_t <= 0.0:   # Modified: C-313 — 승리 글이 끝날 때까지 기다림 / C-33 — 월드 이름 카드가 끝난 뒤에
		# Removed: _banner_t = maxf(_banner_t - dt, 0.0)
		_banner_t = maxf(_banner_t - dt, 0.0)
		if _banner_t <= 0.0 and not _banner_q.is_empty():   # Added: C-53
			banner(_banner_q.pop_front())
	# _warn_t = maxf(_warn_t - dt, 0.0)   # Added / Removed
	if _banner_t <= 0.0:   # Modified: 새 월드 띠(NEW UPDATE)가 떠 있는 동안 보스 경고는 기다렸다가 띠가 끝난 뒤 나옴 (두 띠 겹침 방지)
		_warn_t = maxf(_warn_t - dt, 0.0)
	_slash_t = maxf(_slash_t - dt, 0.0)   # Added: C-123
	_atk_t = maxf(_atk_t - dt, 0.0)   # Added
	if info.get("boss", false):
		# Removed: _boss_time -= dt
		# Removed: _boss_time -= dt
		# Removed: if info.get("blocked", false):   # Added: C-108 — 막힌 보스도 때린 만큼 줄어, 얼마나 모자란지 보임
		# Removed: 	_boss_hp = boss_left(_boss_hp, float(info.get("ratio", 0.0)), dt)
		# Removed: if _boss_time <= 0.0:
		# Removed: 	_boss_time = BOSS_TIME
		# Removed: 	if info.get("blocked", false):   # Added: 제한시간 안에 못 잡음 → 도전 실패 연출
		_boss_time = float(info.get("boss_lim", BOSS_TIME)) - float(info.get("boss_t", 0.0))   # Modified: C-455   # Modified: C-115 — 화면에서 흉내 내던 것 → 실제 남은 시간과 체력
		var bhp := 1.0 - float(info.get("boss_dmg", 0.0))
		_boss_hp = bhp if bhp > _boss_hp else move_toward(_boss_hp, bhp, dt * maxf(0.1, (_boss_hp - bhp) * 10.0))
		if int(info.get("boss_fails", 0)) > _fails_seen:
			_fail_t = 2.0
			_warn_t = 0.0   # Added: C-197 — 등장 띠와 겹치지 않게
			_fail_new = _fail_g != int(info.get("g", 0))   # Added: C-197
			_fail_g = int(info.get("g", 0))
			if on_fail.is_valid():   # Added: C-85
				on_fail.call()
	_fails_seen = int(info.get("boss_fails", 0))
	if _dmg_t >= (0.25 if info.get("dash", false) else 0.55):
		_dmg_t = 0.0
		_slash_t = SLASH_T   # Added: C-123
		_slash_up = not _slash_up
		_atk_t = 0.12   # Added: 피해 숫자가 뜰 때마다 검을 내지르고 앞 몬스터가 번쩍임
		# Removed: var crit := randf() < 0.25
		var cst: Array = info.get("stats", [0, 0, 0, 0])   # Modified: C-23 — 실제 치명 확률로, 100% 를 넘으면 2중·3중…
		var ck := PlayerGame.crit_hits(cst[2], randf())
		# Removed: var crit := ck > 0
		# Removed: var hit := NumFmt.short(float(info.get("dmg_avg", 0.0)) * PlayerGame.crit_hit_mult(cst, ck) + 1.0)
		var hit := NumFmt.korean(floorf(float(info.get("dmg_avg", 0.0)) * PlayerGame.crit_hit_mult(cst, ck) * randf_range(0.9, 1.1) + 1.0))   # Modified: C-502 — 첫날 피해가 "94.8" 처럼 소수로 뜨던 것   # Modified: C-201 — 매번 똑같은 값만 뜨던 것 (보이는 숫자만)   # Modified: C-457 — 전투력은 "435만", 피해는 "1.67m" 이던 것 → 같은 표기
		# Removed: var ccol: Color = [Color(1, 1, 1), Color(1, 0.4, 0.2), Color(1, 0.35, 0.75), Color(1, 0.85, 0.25)][mini(ck, 3)]   # 흰색 → 주황 → 분홍 → 금색
		var ccol: Color = [Color(1, 1, 1), Color(1, 0.86, 0.2), Color(1, 0.52, 0.1), Color(1, 0.24, 0.24), Color(1, 0.35, 0.95)][mini(ck, 4)]   # Modified: C-26 — 글자 없이 색과 크기로 구분: 흰색 → 노랑 → 주황 → 빨강 → 분홍(4중 이상)
		if not info.get("dash", false):   # Added: 타격음 (질주 중엔 너무 잦아서 생략)
			sfx.call("hit")
		# Modified: 치명타는 "치명!" 붙여 크고 주황-빨강, 일반은 흰색 — 위아래로 더 넓게 흩뿌려 겹침 줄임
		# Removed: _dmg_lane = (_dmg_lane + 1) % 3   # Added: C-26 — 세 줄로 번갈아 띄워 숫자끼리 겹치지 않게
		_dmg_lane = (_dmg_lane + 1) % 2   # Modified: C-54 — 몬스터 위 한 자리에서 살짝 좌우로 번갈아
		# Removed: [(PlayerGame.crit_name(ck) + "! " if crit else "") + hit, 0.9, Vector2(size.x * (0.58 + randf() * 0.2), … 크기 18 / 28 + 2 * ck
		# Removed: _floats.append([hit, 0.9, Vector2(size.x * (0.56 + 0.1 * _dmg_lane), size.y * ((0.56 + randf() * 0.12) if _narrow() else (0.36 + randf() * 0.24))), ccol, 24 if ck == 0 else 32 + 3 * mini(ck, 4)])   # Modified: C-15 — 세로 화면은 보스 이름·체력 막대를 덮어서 몸통 높이로
		# Removed: _floats.append([hit, DMG_T, Vector2(size.x * 0.68 + 24.0 * _dmg_lane - 12.0, size.y * (0.62 if _narrow() else 0.5)), ccol, 24 if ck == 0 else 32 + 3 * mini(ck, 4), true])   # Modified: C-54 — 여섯째 true = 피해 숫자: 같은 속도로 빨리 올라가 앞뒤 숫자가 안 겹침
		# Removed: _hit_i = (_hit_i + 1) % 3   # Added: C-125 — 숫자를 한 자리에 쌓지 않고 맞은 몬스터마다 그 머리 위로
		var normal: bool = not info.get("boss", false) and not in_contest()   # Modified: C-126
		if normal:
			_aim %= _mon_n()   # Added: C-139
			_hit_i = _aim
		var dpos := Vector2(size.x * 0.68 + 24.0 * _dmg_lane - 12.0, size.y * (0.62 if _narrow() else 0.5))
		# Removed: if not info.get("boss", false) and not in_contest() and _mon_top[_hit_i] != Vector2.ZERO:
		if normal and _mon_top[_hit_i] != Vector2.ZERO:
			dpos = _mon_top[_hit_i]
		# Removed: _floats.append([hit, DMG_T, dpos, ccol, 24 if ck == 0 else 32 + 3 * mini(ck, 4), true])
		_add_dmg(hit, dpos, ccol, 24 if ck == 0 else 32 + 3 * mini(ck, 4))   # Modified: C-335 — 치명타 위에 다른 숫자가 겹치던 것
		if normal:   # Added: C-126
			_hit_mon()
		# Removed: C-115 — 실제 체력을 보여 주므로 필요 없음
		# if info.get("boss", false):
		# 	_boss_hp = _boss_hp - 0.08 if not info.get("blocked", false) else 1.0
		# 	if not info.get("blocked", false):   # Modified: C-108
		# 		_boss_hp -= 0.08
		# 	if _boss_hp <= 0.02:
		# 		_boss_hp = 1.0
	for sp in _sparks:
		sp[1].y += 500.0 * dt
		sp[0] += sp[1] * dt
		sp[2] -= dt
	_sparks = _sparks.filter(func(sp): return sp[2] > 0.0)
	for pf in _poofs:   # Added
		pf[1] += dt
	_poofs = _poofs.filter(func(pf): return pf[1] < 0.45)
	var target := Vector2(size.x * 0.70, -12.0)   # Added: 상단 바의 골드 칩 방향 (전투 화면 위쪽 밖)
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


func _gold_icon() -> Texture2D:   # Added
	if not _cache.has("_gold"):
		_cache["_gold"] = UiTheme.icon("res://assets/icons/cur_gold.png")   # Modified: 그래픽 개편
	return _cache["_gold"]


func _tex(name: String) -> Texture2D:   # Added: 픽셀 아트 PNG 캐시 로드
	if not _cache.has(name):
		# Removed: _cache[name] = load("res://assets/pixel/%s.png" % name)
		_cache[name] = _px(name) if ResourceLoader.exists("res://assets/pixel/px_%s.png" % name) else UiTheme.sprite(name, true)   # Modified: C-340 — 전투는 일러스트를 도트로 바꾼 그림   # Modified: 그래픽 개편
	return _cache[name]


const DOT_UP := 4   # Added: C-507 — 도트를 키워 두는 배수. 여섯 배는 전투 그림만 81MB, 네 배면 36MB 이고 가로 1080 화면에서도 같게 보임


func _px(name: String, lh := 0) -> Texture2D:   # Added: C-340 — 전투용 도트 (tools/illust_to_pixel.py battle). DOT_UP 배로 키워 두어 어떤 배율에서도 도트가 고름. lh: 논리 높이 (0 이면 일러스트와 같게)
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


var _idle_n := 0   # Added: C-462 — 올려 둔 숨쉬기 장면 수


# Added: C-462 — 숨 쉬는 도트 (tools/gen_breathe.py): 발은 그대로, 몸만 오르내림. 가로 6장, 원래 그림보다 양옆 6·위 8 도트 넓음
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


func _ground() -> float:   # Added: C-54 — 싸우는 자리의 바닥 높이 (크게 볼 때는 화면 가운데 쪽)
	# Removed: return size.y - 64.0 - maxf(size.y - 600.0, 0.0) * 0.4
	return size.y - maxf(90.0, 64.0 + (size.y - 600.0) * 0.4)   # Modified: C-100 — 작은 화면에서 발과 펫이 스킬 단추에 가리던 것


func _draw_goblin(w: float, ground: float, k: float) -> void:   # Added: C-188 — 보물 고블린이 앞쪽을 뛰어다님 (누르면 on_goblin)
	_gob_r = Rect2()
	if not info.get("goblin", false) or in_contest():
		return
	var t := _tex("mon_goblin_1")
	var gh := 74.0 * k
	var gw := gh * t.get_width() / t.get_height()
	var at := Vector2(w * (0.5 + 0.34 * sin(_t * 1.1)), ground + 26.0 * k - absf(sin(_t * 9.0)) * 12.0 * k)
	var face := 1.0 if cos(_t * 1.1) > 0.0 else -1.0
	draw_ellipse_shadow(Vector2(at.x, ground + 26.0 * k), 26.0 * k)
	_glow(at - Vector2(0, gh * 0.5), gh * 0.75, Color(1.0, 0.8, 0.25, 0.5 + 0.2 * sin(_t * 6.0)))
	_gob_r = Rect2(at.x - gw / 2.0, at.y - gh, gw, gh)
	draw_texture_rect(t, Rect2(_gob_r.position, Vector2(gw * face, gh)), false, HIT_LIT if _gob_hit > 0.0 else Color(1.25, 1.1, 0.6))


func _draw_floats(font: Font, w: float, dmg: bool) -> void:   # Added: C-511 — _draw 에 있던 것을 옮김. dmg: 피해 숫자만 / 나머지 글만
	var ct_over: bool = in_contest() and float(_ct["t"]) >= CT_T - CT_END   # Added: C-79
	for f in _floats:
		if (f.size() > 5) != dmg:
			continue
		if (ct_over or not opt["dmg"]) and f.size() > 5:   # Modified: C-153   # Added: C-79 — 레이드·탑 결과 글 위에 피해 숫자가 겹치던 것
			continue
		# Removed: if maxf(_warn_t, _fail_t) > 0.0 and (f[0].ends_with("처치!") or f[0].ends_with("격파!")):   # Added: C-22 — 다음 보스 경고 띠와 글자가 겹치던 것
		# Removed: if (_toast_on() or in_contest() or maxf(_warn_t, _fail_t) > 0.0 or _skill_t > 0.0 or not _cfx.is_empty()) and (f[0].ends_with("처치!") or f[0].ends_with("격파!")):   # Modified: C-34 — 동료 스킬 띠와도 겹치지 않게 (C-22: 보스 경고 띠)
		if (_toast_on() or in_contest() or maxf(maxf(_warn_t, _fail_t), maxf(_banner_t, _win_t)) > 0.0 or _skill_t > 0.0 or not _cfx.is_empty()) and (f[0].ends_with("처치!") or f[0].ends_with("격파!")):   # Modified: C-313 — 개방 띠·승리 글과도 겹치지 않게 / C-34: 동료 스킬 띠 / C-22: 보스 경고 띠
			continue
		var p: Vector2 = f[2]
		var c: Color = f[3]
		# Removed: c.a = clampf(f[1] * 2.0, 0.0, 1.0)
		c.a = clampf(f[1] * (5.0 if f.size() > 5 else 2.0), 0.0, 1.0)   # Modified: C-201 — 피해 숫자는 뜨자마자 흐려져 거의 늘 반투명이던 것 → 끝 0.2초만
		# Removed: var fp := Vector2(p.x, p.y - (1.2 - f[1]) * 34.0)
		var fp := Vector2(minf(p.x, w - 84.0 - font.get_string_size(f[0], HORIZONTAL_ALIGNMENT_LEFT, -1, f[4]).x), p.y - (1.2 - f[1]) * 34.0)   # Modified: 큰 치명타 숫자가 오른쪽 버튼 줄·화면 밖으로 잘리던 것
		var ffs: int = f[4]
		if f.size() > 5:   # Added: C-54 — 피해 숫자: 가운데 맞춤, 처음에 톡 커졌다 줄어듦
			var fage: float = DMG_T - f[1]
			ffs = int(f[4] * (1.0 + 0.35 * clampf(1.0 - fage / 0.1, 0.0, 1.0)))
			var fw := font.get_string_size(f[0], HORIZONTAL_ALIGNMENT_LEFT, -1, ffs).x
			fp = Vector2(minf(p.x - fw / 2.0, w - 84.0 - fw), p.y - fage * DMG_V)
		draw_string_outline(font, fp, f[0], HORIZONTAL_ALIGNMENT_LEFT, -1, ffs, (7 if f.size() > 5 else 5) if f[4] < 24 else 9, Color(0.03, 0.03, 0.08, c.a))   # Added: 검은 외곽선 (하늘·몬스터 위에서도 읽힘)
		# Removed: draw_string(font, fp, f[0], HORIZONTAL_ALIGNMENT_LEFT, -1, f[4], c)
		draw_string(font, fp, f[0], HORIZONTAL_ALIGNMENT_LEFT, -1, ffs, c)   # Modified: C-54


func _draw() -> void:
	# Modified: 도형 그리기를 픽셀 아트 스프라이트(assets/pixel, tools/gen_pixel_art.py 로 생성)로 교체. 옛 도형 코드는 git 기록에 있음 (삭제됨)
	var shk := Vector2.ZERO   # Added: C-127 — 중간에 그림을 기울인 뒤 흔들림으로 되돌리려고 보관
	if _shake_t > 0.0 and opt["shake"]:   # Added: 화면 흔들림 (상단 정보 글은 흔들지 않음)
		# Removed: draw_set_transform(Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 10.0 * (_shake_t / 0.25))
		shk = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 10.0 * (_shake_t / 0.25)
		draw_set_transform(shk)
	_shk = shk   # Added: C-453
	var w := size.x
	var h := size.y
	var wd: int = clampi(int(info.get("world", 1)), 1, 10) if not in_contest() else int(_ct["bg"])   # Modified: C-35
	var dash: bool = info.get("dash", false) and not in_contest()
	# Removed: var ground := h - 64.0
	# Removed: var ground := h - 64.0 - maxf(h - 600.0, 0.0) * 0.4   # Modified: C-43 — 크게 볼 때는 싸우는 자리를 화면 가운데 쪽으로
	var ground := _ground()   # Modified: C-54 — 상자·연기도 같은 바닥을 쓰게 함수로
	var k := clampf(h / 300.0, 1.0, 1.9)   # Added: 전투 화면이 커지면 캐릭터·몬스터·산도 같이 키움 (기준 높이 300)
	if _narrow():   # Added: 세로 화면 — 높이만 보고 키우면 좁은 폭에 일행·몬스터가 안 들어감, 폭 기준(600)으로도 제한   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
		# Removed: k = clampf(minf(k, w / 600.0), 1.0, 1.9)
		# Removed: k = clampf(minf(k, w / (600.0 if h < 700.0 else 480.0)), 1.0, 1.9)   # Modified: C-43 — 크게 볼 때 캐릭터도 크게
		k = clampf(w / 356.0, 1.0, 1.95) if h >= 700.0 else clampf(minf(k, w / 600.0), 1.0, 1.9)   # Modified: C-117 — 크게 볼 때 하늘만 넓고 캐릭터가 작던 것 → 1.35배
	var pxs := maxf(get_screen_transform().get_scale().x, 0.01)   # Added: C-453 — 도트 한 칸이 화면 픽셀에 딱 맞게
	_dot = maxf(1.0, roundf(1.5 * k * pxs)) / pxs
	# Removed: draw_texture_rect(_tex("sky_%d" % wd), Rect2(0, 0, w, ground), false)
	# Added: 그래픽 개편 — 월드 배경 그림 한 장을 좌우로 뒤집어 이어 붙이며 흘림 (옛 하늘·산·땅·소품 도트 층 대신)
	# Removed: var bgt := UiTheme.backdrop(wd)
	var bgk := "%d" % wd   # Modified: C-485 — 9월드 270일, 10월드 370일 동안 풍경이 하나이던 것 → 월드마다 세 구간으로 색과 시간대가 바뀜
	if not in_contest():
		bgk += (["b", "c", ""] if wd == 10 else ["", "b", "c"])[zone_part(int(info.get("g", 1)))]   # 10월드는 마지막이 원래의 붉은 달
	if bgk != _bg_key:
		_bg_old = _bg_tex
		_bg_t = _t
		_bg_key = bgk
		_bg_tex = UiTheme.backdrop(wd, bgk.trim_prefix(str(wd)))
	var bgt := _bg_tex
	var bgw := bgt.get_width() * h / bgt.get_height()
	var bgo := fmod(_t * (90.0 if dash else 30.0), bgw * 2.0)
	if in_contest():   # Added: C-247 — 서서 싸우는데 배경이 흘러 화분 위에 서던 것 → 그림 한가운데(길)에 고정
		bgo = maxf((bgw - w) / 2.0, 0.0)
	for bi in range(ceili((w + bgo) / bgw)):
		var bgx := bi * bgw - bgo
		if bgx > -bgw:
			draw_texture_rect(bgt, Rect2(bgx, 0, -bgw if bi % 2 == 1 else bgw, h), false)
			if _bg_old != null and _t - _bg_t < 1.0:   # Added: C-485 — 앞 풍경이 1초 동안 옅어짐
				draw_texture_rect(_bg_old, Rect2(bgx, 0, -bgw if bi % 2 == 1 else bgw, h), false, Color(1, 1, 1, 1.0 - (_t - _bg_t)))
	for layer in []:   # Removed: [["far", 4.0, 10.0], ["near", 4.0, 26.0]]   # 시차 산: [이름, 배율, 속도]
		var tx := _tex("%s_%d" % [layer[0], wd])
		var tw: float = tx.get_width() * layer[1] * k
		var th: float = tx.get_height() * layer[1] * k
		var off := fmod(_t * layer[2] * (3.0 if dash else 1.0), tw)
		var x0 := -off
		while x0 < w:
			draw_texture_rect(tx, Rect2(x0, ground - th + 6, tw, th), false)
			x0 += tw
	if wd in [2, 4, 5, 6, 8, 9, 10]:   # Modified: 밀림 나뭇잎(내림)·망자/마계 혼불(오름) 추가 — 월드 날씨 — 얼음 눈(내림) · 심해 물방울(오름) · 화산·마왕성 불씨(오름). 시간으로만 계산(상태 없음)
		for pi in range(28):
			var sx := fmod(float(pi) * 0.618, 1.0) * w
			var sy := fmod(float(pi) * 0.377, 1.0) * ground
			var spd := 18.0 + float(pi % 5) * 7.0
			var py := fmod(sy + spd * _t, ground) if wd in [2, 4] else ground - fmod(ground - sy + spd * _t, ground)   # Modified: 밀림 잎도 내림
			var px := fmod(sx + sin(_t * 0.8 + pi) * 12.0 - (30.0 * _t if dash else 0.0), w)
			if px < 0.0:
				px += w
			if wd == 4:
				# Removed: draw_rect(Rect2(px - 1.0, py - 1.0, 3.0 * k + 2.0, 3.0 * k + 2.0), Color(0.45, 0.6, 0.85, 0.7))   # 옅은 하늘에서도 보이게 파란 테두리
				_glow(Vector2(px, py), (3.5 + float(pi % 3) * 1.5) * k, Color(1, 1, 1, 0.95))   # Modified: C-123 — 네모 눈 → 둥근 눈송이
				# Removed: draw_rect(Rect2(px, py, 3.0 * k, 3.0 * k), Color(1, 1, 1, 0.85))
			elif wd == 2:   # Added: 나뭇잎 — 흔들리며 떨어지는 초록 잎 (가로로 긴 사각형, 들쭉날쭉)
				if pi % 2 == 0:
					var lw := (4.0 + 2.0 * sin(_t * 2.0 + pi)) * k
					# Removed: draw_rect(Rect2(px - 1.0, py - 1.0, lw + 2.0, 2.5 * k + 2.0), Color(0.1, 0.2, 0.05, 0.8))   # Modified: 초록 하늘에서 보이게 어두운 테두리 + 연두 잎
					var la := _t * 1.6 + pi   # Modified: C-123 — 네모 잎 → 돌며 떨어지는 잎 모양
					var ld := Vector2(cos(la), sin(la) * 0.7) * lw
					var ln_ := ld.orthogonal() * 0.42
					var lp := Vector2(px, py)
					draw_colored_polygon(PackedVector2Array([lp - ld, lp - ld * 0.3 + ln_, lp + ld * 0.4 + ln_ * 0.8, lp + ld, lp + ld * 0.4 - ln_ * 0.8, lp - ld * 0.3 - ln_]), Color(0.45 + 0.08 * (pi % 4), 0.72, 0.28, 0.9))
					# Removed: draw_rect(Rect2(px, py, lw, 2.5 * k), Color(0.75, 0.95, 0.35, 0.95))
					draw_line(lp - ld, lp + ld, Color(0.85, 0.95, 0.55, 0.7), 1.0, true)
			elif wd in [8, 9]:   # Added: 혼불 — 희미하게 깜빡이며 떠오르는 보랏빛 점
				if pi % 2 == 1:
					var ga := 0.45 + 0.5 * absf(sin(_t * 1.5 + pi))   # Modified: 더 밝게
					# Removed: draw_circle(Vector2(px, py), 5.0 * k, Color(0.75, 0.5, 1.0, ga * 0.35))
					_glow(Vector2(px, py), 9.0 * k, Color(0.75, 0.5, 1.0, ga * 0.6))   # Modified: C-123
					# Removed: draw_circle(Vector2(px, py), 2.2 * k, Color(0.95, 0.85, 1.0, ga))
					_glow(Vector2(px, py), 3.6 * k, Color(0.95, 0.85, 1.0, ga))
			elif wd == 5:
				# Removed: draw_arc(Vector2(px, py), (2.0 + float(pi % 3)) * k, 0.0, TAU, 10, Color(0.7, 1.0, 1.0, 0.6), 1.5)
				draw_arc(Vector2(px, py), (2.0 + float(pi % 3)) * k, 0.0, TAU, 20, Color(0.7, 1.0, 1.0, 0.6), 1.5, true)   # Modified: C-123
			else:
				# Removed: draw_rect(Rect2(px, py, 2.0 * k, 2.0 * k), Color(1.0, 0.55 + 0.1 * float(pi % 3), 0.15, 0.4 + 0.5 * absf(sin(_t * 3.0 + pi))))
				_glow(Vector2(px, py), 4.5 * k, Color(1.0, 0.55 + 0.1 * float(pi % 3), 0.15, 0.5 + 0.5 * absf(sin(_t * 3.0 + pi))))   # Modified: C-123 — 네모 불씨 → 빛 알갱이
	# Removed: var gt := _tex("ground_%d" % wd)
	var gt := _tex("ground_%d" % mini(wd, 10))   # Modified: C-251 — 11 은 리그 경기장 (땅은 배경 그림에 포함)
	# Removed: var gx := -fmod(_t * (90.0 if dash else 30.0), 64.0)
	var gx := w   # Modified: 땅은 배경 그림에 포함
	while gx < w:
		draw_texture_rect(gt, Rect2(gx, ground, 64, h - ground), false)
		gx += 64.0
	# Added: 배경 소품 층 (나무·바위·덤불, 월드별 색) — 산과 땅 사이 속도로 흘러감
	var period := 560.0 * k
	var poff := fmod(_t * (150.0 if dash else 50.0), period)
	# Removed: var px0 := -poff - period
	var px0 := w   # Modified: 나무·바위도 배경 그림에 포함
	while px0 < w:
		for pr in [["tree", 0.0], ["bush", 150.0], ["rock", 280.0], ["tree", 380.0], ["bush", 470.0]]:
			var pt := _tex("prop_%s_%d" % [pr[0], wd])
			var ps := (8.0 if pr[0] == "tree" else 4.0) * k   # 나무는 크게
			var pw := ps * pt.get_width()
			var ph := ps * pt.get_height()
			draw_texture_rect(pt, Rect2(px0 + pr[1] * k, ground - ph + 6, pw, ph), false, Color(0.85, 0.85, 0.9))   # 살짝 어둡게 (뒤쪽 느낌)
		px0 += period
	var bob := sin(_t * 14.0) * 3.0 if dash else 0.0   # Modified: C-462 — 서 있을 때는 숨쉬기(_idle)로
	var blocked: bool = info.get("blocked", false) and not in_contest()   # Modified: C-35
	# Removed: var lunge := 0.0 if blocked else maxf(0.0, sin(_t * 3.0)) * 22.0
	var lunge := maxf(0.0, sin(_t * 3.0)) * 22.0   # Modified: C-108 — 막힌 보스전에서도 싸움
	# var hx := w * 0.27 + lunge   # Removed
	# Modified: C-569 — 150k → 172k
	var hx := (w * 0.27 if not _narrow() else 122.0 + 172.0 * k) + lunge   # Modified: 140 → 100 (왼쪽 버튼 열 폭 84 → 64)   # Modified: 세로 화면 — 맨 뒤 동료(용사 왼쪽 150k)가 왼쪽 버튼 열(폭 ~130) 오른쪽에 오게   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치) / Modified: C-411 — 100 → 122
	# Removed: var ht := _tex("hero_atk" if _atk_t > 0.0 else ("hero_2" if int(_t * (8.0 if dash else 4.0)) % 2 == 1 else "hero"))   # Modified: 걷기 2프레임 + 공격 프레임
	# Removed: var ht := _tex("hero_px_atk" if _atk_t > 0.0 else ("hero_px_2" if int(_t * (8.0 if dash else 4.0)) % 2 == 1 else "hero_px"))
	if h >= 700.0:   # Added: C-117
		hx = w * 0.40 + lunge   # Modified: C-420 — 0.375, 맨 뒤 동료의 왼쪽이 잘리던 것
	# Removed: var ht := _tex("hero_atk" if _atk_t > 0.0 else "hero")   # Modified: 그래픽 개편 —   # Modified: 일러스트 기반 픽셀아트 (tools/illust_to_pixel.py)
	# Removed: var hsc := 5.0 * k * 16.0 / _tex("hero_px").get_height()
	# Removed: var hsc := 5.0 * k * 26.0 / _tex("hero").get_height()   # Modified: 16 → 21 (조금 크게)   # Added: 예전 16도트 용사와 같은 화면 높이 (도트가 더 촘촘)
	# Added: 함께 싸우는 동료(뒤)·펫(앞) — 뽑은 것 중 최고 등급, 발밑에 등급 색 오라 + 등급 이름
	var allies: Array = info.get("allies", [])
	var team: Array = info.get("team", [])   # Added: 편성한 동료(최대 3)·펫 — 아이템 그림으로 함께 싸움 (편성이 비면 아래 기존 대표 동료·펫)
	# Removed: const TPOS := [[-112.0, 2.0], [-136.0, -16.0], [-86.0, -22.0], [-62.0, 8.0]]   # [x, y] 동료 1~3, 펫
	# Removed: var tpos := [[-90.0, 6.0], [-140.0, 2.0], [-115.0, -36.0], [-56.0, 12.0]]
	# Removed: var tpos := [[-84.0, 10.0], [-142.0, 6.0], [-114.0, -46.0], [-50.0, 14.0]]   # [x, y] 동료 1~3, 펫   # Modified: C-100 — 좁게 겹쳐 서던 것 → 세모꼴로 벌림
	# Removed: var tpos := [[-106.0, -22.0], [-154.0, 8.0], [-56.0, 6.0], [-110.0, 24.0]]
	var tpos := [[-126.0, -22.0], [-176.0, 8.0], [-74.0, 6.0], [-130.0, 24.0]]   # Modified: C-569 — 탱커가 용사에 거의 다 가려지던 것 → 용사를 오른쪽으로 옮기고 고르게 벌림 (맨 뒤 자리는 왼쪽 버튼 때문에 그대로)
	# 자리   # [x, y] 동료 1~3, 펫   # Modified: C-411 — 탱커가 맨 뒤에서 떠 보이던 것 → 용사 바로 뒤에, 세 명을 고르게 벌리고 펫은 그 앞에
	if h >= 700.0:   # 크게 볼 때는 아래 바닥이 넓어 앞뒤로 더
		# Removed: tpos = [[-86.0, 26.0], [-142.0, 10.0], [-112.0, -36.0], [-48.0, 42.0]]
		# Removed: tpos = [[-58.0, 30.0], [-98.0, 6.0], [-66.0, -36.0], [-14.0, 50.0]]   # Modified: C-117 — 커진 만큼 앞뒤로 겹쳐 섬
		# Removed: tpos = [[-54.0, 38.0], [-112.0, 18.0], [-90.0, -50.0], [-10.0, 54.0]]   # Modified: C-340 — 키가 커진 동료 셋의 얼굴이 모두 보이게 벌림
		tpos = [[-66.0, -22.0], [-116.0, 8.0], [-70.0, 48.0], [2.0, 62.0]]   # Modified: C-420 — 뒤쪽 동료가 공중에 떠 보이던 것 → 용사와 가까운 높이로
		# Removed: tpos = [[-90.0, -50.0], [-112.0, 18.0], [-54.0, 38.0], [-10.0, 54.0]]   # Modified: C-411 — 탱커를 앞줄로 / C-340 — 키가 커진 동료 셋의 얼굴이 모두 보이게 벌림
	var order := range(team.size())   # Added: C-100 — 뒤에 선 동료부터 그림 (뒤쪽 동료가 앞사람을 덮던 것)
	var slot_of := func(i: int) -> int: return 3 if team[i][2] else mini(i, 2)
	order.sort_custom(func(a, b): return tpos[slot_of.call(a)][1] < tpos[slot_of.call(b)][1])
	var shots: Array = []   # Added: 동료 공격 탄 [출발점, 등급 색, 순번] — 몬스터 위에 그림
	for ti: int in order:   # Modified: C-100
		var tm: Array = team[ti]
		var slot: int = 3 if tm[2] else mini(ti, 2)
		if not _cache.has(tm[0]):
			var pn: String = tm[0].get_file().get_basename()   # Added: C-340
			_cache[tm[0]] = _px(pn, 30 if tm[2] else 48) if ResourceLoader.exists("res://assets/pixel/px_%s.png" % pn) else UiTheme.icon(tm[0], 30 if tm[2] else 48)   # Modified: C-340   # Modified: 그래픽 개편 — 펫 30, 동료 48 (논리 높이)
		var tt: Texture2D = _cache[tm[0]]
		# Removed: var tsz := 1.9 * k
		var tsz: float = (float(tm[3]) if tm.size() > 3 else 1.9) * k * (1.0 if tm[2] else 1.15)   # Modified: 동료 도트는 배율을 따로 (일러스트 기반 25x38)
		# Removed: var tx: float = hx + tpos[slot][0] * k + maxf(0.0, sin(_t * 3.0 + 1.5 + ti)) * 14.0
		var tx: float = maxf(hx + tpos[slot][0] * k, tsz * tt.get_width() / 2.0 + 4.0) + maxf(0.0, sin(_t * 3.0 + 1.5 + ti)) * 14.0   # Modified: C-511 — 폭이 넓은 동료가 화면 왼쪽으로 잘리던 것
		var ty: float = ground + tpos[slot][1] * k - (absf(sin(_t * 12.0 + ti * 2.0)) * 4.0 if dash else 0.0)   # Modified: C-462
		var tcol: Color = tm[1]
		# Removed: draw_circle(Vector2(tx, ty + 6), 14.0 * k, Color(tcol, 0.25 + 0.15 * absf(sin(_t * 3.0))))
		_glow(Vector2(tx, ty + 8), 24.0 * k, Color(tcol, 0.7 + 0.2 * absf(sin(_t * 3.0))), 0.35)   # Modified: C-107 — 발밑에 삐져나온 단색 동그라미 → 바닥 빛
		if tm.size() > 4 and tm[4] != null:   # Added: C-25 — 스킬 쓰는 동안 역할 색으로 빛남
			# Removed: var gc := Vector2(tx, ty - tsz * tt.get_height() * 0.45)
			# Removed: for gi in range(4):
			# Removed: 	# Removed: draw_circle(gc, (34.0 - gi * 7.0 + 3.0 * sin(_t * 6.0)) * k, Color(tm[4], 0.13))
			# Removed: 	if gi == 0:   # Modified: C-107 — 겹친 동그라미 → 번지는 빛 하나
			# Removed: 		_glow(gc, (50.0 + 4.0 * sin(_t * 6.0)) * k, Color(tm[4], 0.55))
			# Modified: C-586 — 등 뒤의 큰 빛이 셋 겹치면 얼룩 같던 것 → 발밑 빛과 위로 피어오르는 도트 알갱이
			_aura(Vector2(tx, ty + 6), tsz * tt.get_height() * 0.95, tm[4], 9, k)
		draw_ellipse_shadow(Vector2(tx, ty + 8), 11.0 * k)
		if not tm[2]:   # Added: C-587
			_foot_fx(1 + slot, Vector2(tx, ty + 8))
		# Removed: draw_texture_rect(tt, Rect2(tx - tsz * tt.get_width() / 2.0, ty - tsz * tt.get_height() + 10, tsz * tt.get_width(), tsz * tt.get_height()), false)
		var ap := fmod(_t * 0.7 + ti * 0.37, 1.0)   # Added: C-127 — 탄을 던지는 순간 몸을 젖혔다 앞으로 내지름 (탄과 같은 박자)
		var lean := 0.0
		if _ct_over():   # Added: C-465
			lean = 0.0
		elif ap > 0.86:
			lean = -(ap - 0.86) / 0.14 * 0.5
		elif ap < 0.22:
			lean = lerpf(1.0, 0.0, ap / 0.22)
		draw_set_transform(shk + Vector2(tx + lean * 16.0 * k, ty + 10), lean * 0.2)
		var trc := Rect2(-tsz * tt.get_width() / 2.0, -tsz * tt.get_height(), tsz * tt.get_width(), tsz * tt.get_height())
		var tlit := Color.WHITE.lerp(Color(1.3, 1.3, 1.25), maxf(lean, 0.0))
		if not _idle(tm[0].get_file().get_basename(), trc, _t * 0.55 + ti * 0.31, tlit):   # Added: C-462
			draw_texture_rect(tt, trc, false, tlit)
		draw_set_transform(shk)
		if not _ct_over():   # Modified: C-465 — 적이 쓰러진 뒤에도 빈 곳을 때리던 것 / 펫도 공격 (이전: 동료만)
			# Removed: shots.append([Vector2(tx, ty - tsz * tt.get_height() * 0.5 + 10), tcol, ti])
			shots.append([Vector2(tx, ty - tsz * tt.get_height() * 0.5 + 10), tcol, ti, tm[5] if tm.size() > 5 else "wind star spark"])   # Modified: C-453
	# Removed: for ai in range(mini(2, allies.size())):   # Modified: 앞 2개만 동료·펫 (3번째는 장비)
	for ai in range(0):   # Modified: C-82 — 편성이 없을 때(홀로 시련) 옛 픽셀 동료·고양이가 나오던 것
		var al: Array = allies[ai]
		if int(al[0]) < 0:
			continue
		if not team.is_empty() and team.any(func(x): return x[2] == (ai == 1)):   # Added: 편성한 쪽은 대표 그림 생략
			continue
		var at := _tex("ally_comp" if ai == 0 else "ally_pet")
		var asz := 4.0 * k
		var ax := hx - (150.0 if ai == 0 else 95.0) * k + (0.0 if blocked else maxf(0.0, sin(_t * 3.0 + 1.5 + ai)) * 14.0)
		var ab := absf(sin(_t * (12.0 if dash else 5.0) + ai * 2.0)) * 4.0
		var acol: Color = al[1]
		draw_circle(Vector2(ax, ground + 6), 20.0 * k, Color(acol, 0.25 + 0.15 * absf(sin(_t * 3.0))))
		draw_ellipse_shadow(Vector2(ax, ground + 8), 16.0 * k)
		draw_texture_rect(at, Rect2(ax - asz * at.get_width() / 2.0, ground - asz * at.get_height() + 10 - ab, asz * at.get_width(), asz * at.get_height()), false)
		# 등급 글자 (머리 위 → 발밑: 왼쪽 버프 칩과 겹치던 문제)   # Modified
		var lp := Vector2(ax - 30.0, ground + 28)
		draw_string_outline(get_theme_default_font(), lp, al[2], HORIZONTAL_ALIGNMENT_CENTER, 60, 12, 4, Color(0.03, 0.03, 0.08))
		draw_string(get_theme_default_font(), lp, al[2], HORIZONTAL_ALIGNMENT_CENTER, 60, 12, acol.lightened(0.3))
	if _pw_t > 0.0:   # Added: C-147 — 강화: 발밑 고리와 솟는 빛기둥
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
	draw_ellipse_shadow(Vector2(hx, ground + 8), 30.0 * k)
	# Removed: var cos_: Dictionary = info.get("owned", {})   # Added: 상점 외형(코스튬·날개·탈것)을 용사에 덧그림 — 산 것이 눈에 보이게
	# Modified: 도형으로 그리던 외형을 픽셀 스프라이트(tools/gen_pixel_art.py cos_*.png)로 교체 (옛 도형 코드는 git 기록, 삭제됨)
	# Removed: var lift := 34.0 * k if cos_.get("mount", false) else 0.0
	# Removed: var hr := Rect2(hx - 40 * k, ground - 5.0 * k * ht.get_height() + 10 + bob - lift, 5.0 * k * ht.get_width(), 5.0 * k * ht.get_height())
	# Removed: var hr := Rect2(hx - 40 * k, ground - hsc * ht.get_height() + 10 + bob - lift, hsc * ht.get_width(), hsc * ht.get_height())
	# Removed: var hr := Rect2(hx - hsc * ht.get_width() / 2.0, ground - hsc * ht.get_height() + 10 + bob - lift, hsc * ht.get_width(), hsc * ht.get_height())   # Modified: 가운데 맞춤 (공격 그림이 더 넓음)   # Modified: 새 스프라이트 배율
	var hpic := "hero_atk" if _atk_t > 0.0 and not _ct_over() else "hero"   # Modified: C-465   # Modified: C-340
	var hr := _hero_rect(hpic, Vector2(hx, ground + 10 + bob), k * 1.19)   # Modified: C-340 — 어른 비율이라 조금 크게
	var lose: float = 0.0   # Added: C-128 — 대전에서 지면 무릎이 꺾이며 뒤로 넘어감
	if in_contest() and not _ct["win"]:
		lose = clampf((float(_ct["t"]) - CT_T + CT_END) / 0.35, 0.0, 1.0)
	if lose > 0.0:
		var pv := Vector2(hx, ground + 8.0)
		var la := -1.15 * lose * lose
		draw_set_transform(shk + pv - pv.rotated(la), la)
	# Removed: if cos_.get("wings", false):   # 날개: 등 뒤, 위아래로 퍼덕임
	# Removed: var wt := _tex("cos_wings")
	# Removed: var fl := sin(_t * 9.0) * 6.0 * k
	# Removed: draw_texture_rect(wt, Rect2(hr.position + Vector2(-38 * k, 6 * k + fl), Vector2(5.0 * k * wt.get_width(), 5.0 * k * wt.get_height())), false)
	# Removed: var wsz := 5.0 * k * wt.get_size()
	# Removed: draw_texture_rect(wt, Rect2(Vector2(hx - 10 * k - wsz.x / 2.0, hr.position.y + hr.size.y * 0.52 - wsz.y / 2.0 + fl), wsz), false)   # Modified: 그래픽 개편 — 좌우 한 쌍 날개, 등 가운데
	# Removed: if cos_.get("mount", false):   # 탈것: 늑대 (달릴 때 살짝 들썩)
	# Removed: var mt := _tex("cos_mount")
	# Removed: var mh := 5.0 * k * mt.get_height()
	# Removed: draw_texture_rect(mt, Rect2(Vector2(hx - 70 * k, ground - mh + 12 + bob * 0.5), Vector2(5.0 * k * mt.get_width(), mh)), false)
	# Removed: draw_texture_rect(mt, Rect2(Vector2(hx - 34 * k, ground - mh + 12 + bob * 0.5), Vector2(5.0 * k * mt.get_width(), mh)), false)   # Modified: 그래픽 개편 — 늑대 등(그림 왼쪽 1/3)이 용사 발밑에 오게
	_foot_fx(0, Vector2(hx, ground + 8.0))   # Added: C-587
	# Added: 장비 오라 — 장비 최고 등급 색으로 용사 뒤가 빛남 (희귀 이상), 전설 이상은 빛 알갱이가 피어오름
	if allies.size() > 2 and int(allies[2][0]) >= 2:
		var gk := int(allies[2][0])
		var gc: Color = allies[2][1]
		# Removed: var ctr := hr.get_center()
		# Removed: var pulse := 0.5 + 0.5 * sin(_t * 4.0)
		# Removed: for ring in range(3):
		# Removed: 	# Removed: draw_circle(ctr, (34.0 + ring * 12.0 + pulse * 6.0) * k, Color(gc, 0.16 - ring * 0.04))
		# Removed: 	if ring == 0:   # Modified: C-107
		# Removed: 		_glow(ctr, (72.0 + pulse * 8.0) * k, Color(gc, 0.5))
		# Removed: if gk >= 4:
		# Removed: 	for sp in range(6):
		# Removed: 		var ph := fmod(_t * 0.8 + sp / 6.0, 1.0)
		# Removed: 		# Removed: draw_rect(Rect2(ctr + Vector2(cos(sp * 2.1) * 40.0 * k, 50.0 * k - ph * 120.0 * k), Vector2(4, 4) * k), Color(gc.lightened(0.4), 1.0 - ph))
		# Removed: 		_glow(ctr + Vector2(cos(sp * 2.1) * 40.0 * k, 50.0 * k - ph * 120.0 * k), 5.0 * k, Color(gc.lightened(0.6), 1.0 - ph))   # Modified: C-107 — 네모 → 빛 알갱이
		_aura(Vector2(hr.get_center().x, hr.end.y - 4.0 * k), hr.size.y * 1.05, gc, [0, 0, 0, 6, 10, 14][gk], k)   # Modified: C-586 — 등 뒤에 번지던 얼룩 → 발밑 빛, SSR 부터 도트 알갱이
	# Removed: draw_texture_rect(ht, hr, false)   # Modified: 배율 k 적용, 탈것이면 올라탐
	# Removed: _hero_draw(self, hpic, hr, cos_, k * 1.19, sin(_t * 9.0) * 0.08)   # Modified: C-340
	if hpic != "hero" or not _idle("hero", hr, _t * 0.6):   # Added: C-462
		_hero_draw(self, hpic, hr)   # Modified: C-346 — 왕관·날개 없앰
	var gear: Array = info.get("gear", [])   # Added: 편성한 장비·유물이 용사 앞에 세로로 떠다님
	for gi in range(0):   # Removed: range(gear.size()) — 비판 평가 C-11, 떠다니는 장비가 용사를 가림
		if not _cache.has(gear[gi]):
			_cache[gear[gi]] = load(gear[gi])
		var gtx: Texture2D = _cache[gear[gi]]
		# Removed: 머리 위 반원 배치 (왕관·이름표와 겹침)
		var gp := Vector2(hr.end.x + 14.0 * k + sin(_t * 2.0 + gi) * 3.0 * k, hr.position.y + hr.size.y * 0.3 + gi * 30.0 * k + sin(_t * 2.5 + gi) * 4.0 * k)   # Modified: 용사 앞쪽 세로 줄로 둥둥
		var gsz := 1.1 * k * gtx.get_width()
		draw_texture_rect(gtx, Rect2(gp - Vector2(gsz, gsz) / 2.0, Vector2(gsz, gsz)), false, Color(1, 1, 1, 0.9))
	# Removed: if cos_.get("costume", false):   # 코스튬: 왕관
	# Removed: var ct := _tex("cos_crown")
	# Removed: draw_texture_rect(ct, Rect2(hr.position + Vector2(12 * k, -16 * k), Vector2(5.0 * k * ct.get_width(), 5.0 * k * ct.get_height())), false)
	# Removed: var csz := 5.0 * k * ct.get_size()
	# Removed: draw_texture_rect(ct, Rect2(Vector2(hx - csz.x / 2.0, hr.position.y - csz.y * 0.7), csz), false)   # Modified: 그래픽 개편 — 머리 가운데에 살짝 걸침
	if lose > 0.0:   # Added: C-128
		draw_set_transform(shk)
	# Added: 용사 이름표·HP 막대 (장르 공통). 체력은 연출 — 평소 가득, 보스에 막히면 깎였다 회복을 반복
	# Removed: var hp := 1.0 - (0.35 + 0.3 * absf(sin(_t * 1.3)) if blocked else 0.0)
	var hp := 0.15 + 0.85 * _boss_time / float(info.get("boss_lim", BOSS_TIME)) if blocked and info.get("boss", false) else 1.0   # Modified: C-108 — 오르내리던 것 → 제한 시간에 맞춰 줄어듦
	if in_contest():   # Added: C-128 — 레이드·탑·대전에서는 용사도 맞아 닳음 (지면 0)
		hp = 1.0 - (0.45 if _ct["win"] else 1.0) * clampf(float(_ct["t"]) / (CT_T - CT_END), 0.0, 1.0)
	# Removed: var top_y := hr.position.y - (26.0 * k if cos_.get("costume", false) else 6.0 * k) - 12
	# Removed: var top_y: float = hr.position.y + hr.size.y * HERO_PIC[hpic][3] - (20.0 * k if cos_.get("costume", false) else 6.0 * k) - 12   # Modified: C-340 — 칼끝이 아니라 머리 위에
	var top_y: float = hr.position.y + hr.size.y * HERO_PIC[hpic][3] - 6.0 * k - 12   # Modified: C-346 — 왕관·날개 없앰 / C-340 — 칼끝이 아니라 머리 위에
	_hp_bar(Rect2(hx - 34 * k, top_y, 68 * k, 7), hp, Color(0.3, 0.9, 0.35))
	if str(info.get("title", "")) != "":   # Added: C-533 — 칭호
		var tf := get_theme_default_font()
		var tw := tf.get_string_size(info["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		draw_string_outline(tf, Vector2(hx - tw / 2.0, top_y - 7), info["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 5, Color(0.03, 0.03, 0.08))
		draw_string(tf, Vector2(hx - tw / 2.0, top_y - 7), info["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, (info["title_col"] as Color).lightened(0.4))   # Modified: C-566 — 보라 하늘에 보라, 붉은 성에 붉은 글자라 묻히던 것 → 밝게, 18 → 20
	# C-270: 머리 위 이름은 너무 작아 읽히지 않고 왼쪽 위에 이미 있음
	# Removed: draw_string_outline(get_theme_default_font(), Vector2(hx - 34 * k, top_y - 4), str(info.get("nick", "용사")), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color(0.03, 0.03, 0.08))
	# Removed: draw_string(get_theme_default_font(), Vector2(hx - 34 * k, top_y - 4), str(info.get("nick", "용사")), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.6, 0.95, 1.0))
	var boss: bool = info.get("boss", false)
	if in_contest():   # Added: C-35
		_draw_ct(ground, k)
	elif boss:
		# Removed: var bt := _tex("boss_%d" % wd)
		var b_nm := boss_pic(int(info.get("g", 0)))   # Added: C-462
		var bt := _tex(boss_pic(int(info.get("g", 0))))   # Modified: C-141 — 구역 보스는 제 그림
		var bx := w * 0.74
		var bkind: String = str(info.get("boss_kind", ""))   # Added: 구역 보스(500마다)·월드 보스 — 빛 테두리, 월드 보스는 1.2배
		var bsc := 7.6 if bkind == "월드 보스" else 7.0   # Modified: 8.4 → 7.6 (이름이 화면 위로 잘림)
		if bkind == "":   # Added: 일반 보스(50마다)는 그 월드 몬스터를 크게 — 월드 전용 그림은 구역·월드 보스만 (자주 나와 특별함이 옅어지던 것)
			var nbs := ["goblin", "mush", "slime", "skull"]   # 보스 이름 순서(world_data: (g/50)%4 → 전사·주술사·거수·기사)에 맞춤
			# Removed: bt = _tex("mon_%s_%d" % [nbs[(int(info.get("g", 0)) / 50) % nbs.size()], wd])
			# Removed: var nbn: String = nbs[(int(info.get("g", 0)) / 50) % nbs.size()]
			# Removed: bt = _tex("mon_%s_%d" % [MON_SWAP.get(wd, {}).get(nbn, nbn), wd])
			var wbm: Array = zone_mons(int(info.get("g", 0)), wd)[(int(info.get("g", 0)) / 50) % 3]   # Modified: C-485  # Modified: 고정 4종(이 월드에 안 나오는 고블린·해골 등) 대신 이 월드 몬스터 3종을 돌아가며 거대하게
			# Removed: bt = _tex("mon_%s_%d" % [wbm[(int(info.get("g", 0)) / 50) % wbm.size()], wd])
			b_nm = "mon_%s_%d_big" % wbm   # Added: C-462
			bt = _tex(b_nm)   # Modified: C-340 — 크게 그려도 도트 크기가 같게
			bsc = 9.0
		if h >= 700.0:   # Added: C-117 — 옆으로 넓은 보스(개구리 등)가 화면 밖으로 잘리지 않게
			bsc = minf(bsc, w * 0.5 / (k * bt.get_width()))
		var bw := bsc * k * bt.get_width()   # Modified: 7.0 → bsc
		var bh := bsc * k * bt.get_height()
		draw_ellipse_shadow(Vector2(bx, ground + 8), 56.0 * k)
		if bkind == "" and wd >= DARK_WD:   # Added: C-601
			_glow(Vector2(bx, ground - bh * 0.5), maxf(bw, bh) * 0.75, BACK_LIT)
		if bkind != "":
			var gcol := Color(1.0, 0.25, 0.2) if bkind == "월드 보스" else Color(1.0, 0.8, 0.25)
			var pulse := 0.5 + 0.5 * sin(_t * 3.0)
			for gi in range(3):
				# Removed: draw_circle(Vector2(bx, ground - bh * 0.45), bh * (0.42 + 0.08 * gi + 0.03 * pulse), Color(gcol, 0.10 - 0.025 * gi))
				if gi == 0:   # Modified: C-107
					_glow(Vector2(bx, ground - bh * 0.45), bh * (0.8 + 0.05 * pulse), Color(gcol, 0.55))
		var hit := _atk_t > 0.0   # Added: 피격 — 흰색 번쩍임 + 뒤로 밀림
		# Modified: 비판 평가 C-2 — + bw/2 → - bw/2. Godot 는 음수 폭을 "그 자리에서 뒤집기"로 그려서(왼쪽으로 뻗지 않음) 보스·몬스터가 폭만큼 오른쪽으로 밀려 화면 밖으로 잘리고 체력 막대·그림자와 어긋났음
		# Removed: draw_texture_rect(bt, Rect2(bx - bw / 2.0 + (6.0 * k if hit else 0.0), ground - bh + 10 - bob, -bw, bh), false, HIT_LIT if hit else Color.WHITE)   # 음수 너비 = 좌우 반전 (용사를 바라봄)
		_b_pic = bt   # Added: C-127 — 오른쪽에서 밀고 들어옴
		_b_rect = Rect2(bx - bw / 2.0, ground - bh + 10, bw, bh)
		var bdx := pow(1.0 - _bin, 2.0) * w * 0.5
		# Removed: draw_texture_rect(bt, Rect2(bx - bw / 2.0 + bdx + (6.0 * k if hit else 0.0), ground - bh + 10 - bob, -bw, bh), false, HIT_LIT if hit else Color.WHITE)
		_b_tint = ZONE_TINT[wd - 1] if bkind == "구역 보스" else Color.WHITE   # Added: C-141
		var brc := Rect2(bx - bw / 2.0 + bdx + (6.0 * k if hit else 0.0), ground - bh + 10, -bw, bh)
		if not _idle(b_nm, brc, _t * 0.5, HIT_LIT * _b_tint if hit else _b_tint):   # Added: C-462
			draw_texture_rect(bt, brc, false, HIT_LIT * _b_tint if hit else _b_tint)
		var lbt := maxf(ground - bh, 76.0)   # Added: 이름·HP 막대 기준 높이 — 전투 띠가 낮아지면(페이지 열림) 위 전투력·"마왕성 %" 글자와 겹치던 것, 76 아래로만
		var lshort := ground - bh < 76.0   # Added: 띠가 낮을 때는 이름 줄을 그릴 자리가 없어 HP 막대만
		if lshort:
			lbt = 60.0   # Added: 낮은 띠에서는 막대를 아래 테두리(가려짐) 대신 위 글자들 바로 아래 빈 줄(50~58)에
		var lbx := bx - 60 * k   # Added: 이름·막대 x (오른쪽으로 밀면 [캐릭터 정보] 버튼에 가려 그대로)
		# Removed: _hp_bar(Rect2(bx - 60 * k, ground - bh - 10, 120 * k, 8), _boss_hp, Color(0.9, 0.2, 0.2))
		# Removed: _hp_bar(Rect2(lbx, lbt - 10, 120 * k, 8), _boss_hp, Color(0.9, 0.2, 0.2))   # Modified: 테두리 있는 HP 막대 / ground - bh → lbt
		# Removed: draw_rect(Rect2(lbx, lbt + 1, 120 * k * _boss_time / BOSS_TIME, 4), Color(1.0, 0.8, 0.2))   # Added: 제한 시간 게이지
		# Removed: draw_string(... "%s  %d초" % [boss_name, 남은 시간] ...)
		var btxt := ("[%s] " % bkind if bkind != "" else "") + "%s  %d초" % [_boss_label(info), ceili(_boss_time)]   # Modified: 일반 보스 이름을 그림 속 몬스터에 맞춤   # Modified: 구역/월드 보스 표시 (금·빨강)
		# Removed: var lname := not lshort and _warn_t <= 0.0 and _fail_t <= 0.0   # Added: 경고·실패 띠가 떠 있는 동안은 이름을 숨김 (띠 뒤로 비쳐 글자가 겹치던 것)
		var lname := false   # Modified: C-63 — 동전·피해 숫자에 가리던 이름은 위쪽 보스 막대로
		if lname: draw_string_outline(get_theme_default_font(), Vector2(lbx, lbt - 16), btxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0.03, 0.03, 0.08))
		if lname: draw_string(get_theme_default_font(), Vector2(lbx, lbt - 16), btxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, (Color(1.0, 0.45, 0.4) if bkind == "월드 보스" else UiTheme.GOLD) if bkind != "" else Color.WHITE)
	else:
		# Removed: var shapes := ["slime", "bat", "goblin", "mush", "skull"]
		# Removed: var shapes := ["slime", "bat", "goblin", "mush", "skull", "snake"]
		var wmons := zone_mons(int(info.get("g", 0)), wd)   # Modified: C-485  # Modified: 도감·개방 창과 같은 목록 (MON_SHAPES + MON_SWAP)
		# Removed: for i in range(3):
		# Removed: for i: int in ([1, 0, 2] if h >= 700.0 else [0, 1, 2]):   # Modified: C-117 — 크게 볼 때는 앞뒤로 벌려 섬 (뒤쪽부터 그림)
		for i: int in ([3, 4, 1, 0, 2] if h >= 700.0 else [0, 1, 2]):   # Modified: C-117 — 크게 볼 때는 앞뒤로 벌려 섬 (뒤쪽부터 그림). C-139: 뒷줄 둘
			# Removed: var mt := _tex("mon_%s_%d" % [shapes[(wd + i) % shapes.size()], wd])
			# Removed: var mnm: String = shapes[(wd + i) % shapes.size()]
			# Removed: if mnm == "bat" and wd == 5: mnm = "fish"
			# Removed: mnm = MON_SWAP.get(wd, {}).get(mnm, mnm)
			# Removed: var mnm: String = wmons[i]
			var mnn: Array = wmons[(i + 1) % 3 if i > 2 else i]   # Modified: C-485
			var mnm: String = mnn[0]   # Modified: C-139
			var mt := _tex("mon_%s_%d" % mnn)   # Modified: % 4 → 종류 수
			var mx := w * ((0.55 if not _narrow() else 0.6) + 0.13 * i)   # Modified: 확대 후 겹침 방지로 간격 확대 / 세로 화면은 용사가 오른쪽으로 온 만큼 0.6 부터   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
			if _narrow():   # Added: C-425 — 맨 오른쪽 몬스터가 [배속]·[절전] 단추 뒤에 가리던 것 → 조금 왼쪽으로, 간격도 좁게
				mx = w * (0.59 + 0.115 * i)
			var mg := ground   # Added: C-117 — 몬스터마다 다른 바닥 높이
			if h >= 700.0:
				# Removed: mx = w * [0.64, 0.8, 0.87][i]
				# Removed: mx = w * [0.64, 0.8, 0.87, 0.65, 0.885][i]   # Modified: C-139
				mx = w * [0.62, 0.79, 0.88, 0.7, 0.92][i]   # Modified: C-588
				# Removed: mg += [12.0, -34.0, 40.0][i] * k
				# Removed: mg += [12.0, -34.0, 40.0, -76.0, -100.0][i] * k
				mg += [14.0, -12.0, 48.0, -50.0, -46.0][i] * k   # Modified: C-588 — 뒷줄 둘이 바닥이 아니라 하늘에 서 있던 것
			var mw := 4.0 * k * mt.get_width()
			var mh := 4.0 * k * mt.get_height()
			var j := absf(sin(_t * 4.0 + i * 1.7)) * 6.0   # Modified: C-462 — 아래에서 떠 있는 것만 씀
			# Removed: var fly := 30.0 * k if shapes[(wd + i) % shapes.size()] == "bat" else 0.0
			var fly := 30.0 * k if mnm in ["bat", "fish", "cloud", "flame", "bee", "skybird", "jelly", "gargoyle", "deye"] else 0.0   # Modified: 가고일도 떠 있음   # Modified: 꿀벌·하늘새·해파리도 떠 있음   # Modified: 교체된 몬스터 기준 (구름 정령도 떠 있음)
			if i > 2:   # Added: C-139 — 뒷줄은 작게
				mw *= 0.8
				mh *= 0.8
			mx = minf(mx, w - mw * 0.5 - 6.0)   # Added: C-588 — 폭이 넓은 몬스터가 오른쪽 끝에서 잘리던 것
			var ms: Array = _mons[i]   # Added: C-126 — 오른쪽에서 걸어 들어오고, 쓰러지면 뒤로 튕기며 사라짐
			var dq: float = 1.0 - ms[3] / DIE_T if ms[3] > 0.0 else 0.0
			_mon_top[i] = Vector2(mx, mg - mh - 14.0 - fly)
			_mon_mid[i] = Vector2(mx, mg - mh * 0.5 - fly)
			mx += (1.0 - ms[2]) * 90.0 * k + dq * 40.0 * k
			fly += sin(dq * PI) * 26.0 * k
			var mal: float = (1.0 - dq * dq) * minf(1.0, ms[2] * 2.0)
			if mal > 0.5:
				draw_ellipse_shadow(Vector2(mx, mg + 8), 22.0 * k)
				if wd >= DARK_WD:   # Added: C-601
					_glow(Vector2(mx, mg - mh * 0.5 - fly), maxf(mw, mh) * 0.75, BACK_LIT)
			var hit := _atk_t > 0.0 and i == _hit_i and dq < 0.35   # Modified: C-125 — 차례로 맞음  # Added: 맨 앞 몬스터 피격 번쩍임·밀림
			var mrc := Rect2(mx - mw / 2.0 + (8.0 * k if hit else 0.0), mg - mh + 10 - (j if fly > 0.0 else 0.0) - fly, -mw, mh)
			var mlit := Color(HIT_LIT, mal) if hit else Color(1, 1, 1, mal)
			if not _idle("mon_%s_%d" % mnn, mrc, _t * 0.7 + i * 0.37, mlit):   # Added: C-462
				draw_texture_rect(mt, mrc, false, mlit)   # Modified: C-113   # Modified: C-126
			# draw_rect(...) 두 줄   # Removed: 테두리 있는 HP 막대로 교체
			# Removed: _mon_top[i] = Vector2(mx, mg - mh - 14.0 - fly)   # Added: C-125
			pass
			# Removed: _hp_bar(Rect2(mx - 18 * k, mg - mh - 10 - fly, 36 * k, 6), 1.0 - fmod(_t * 0.7 + i * 0.3, 1.0), Color(0.9, 0.25, 0.25))   # Modified
			if dq == 0.0 and ms[2] >= 0.5:   # Modified: C-126 — 시간으로 줄었다 차던 막대 → 맞은 만큼
				_hp_bar(Rect2(mx - 18 * k, mg - mh - 10 - fly, 36 * k, 6), ms[1], Color(0.9, 0.25, 0.25))
	if _bdie > 0.0 and _b_pic != null:   # Added: C-127 — 잡은 보스가 번쩍이고 뒤로 넘어가며 사라짐
		var bq := 1.0 - _bdie / BDIE_T
		var foot := Vector2(_b_rect.get_center().x + bq * 30.0 * k, _b_rect.end.y)
		draw_set_transform(shk + foot, bq * bq * 1.1)
		var bl := lerpf(2.2, 1.0, minf(1.0, bq * 4.0))
		draw_texture_rect(_b_pic, Rect2(-_b_rect.size.x / 2.0, -_b_rect.size.y, -_b_rect.size.x, _b_rect.size.y), false, Color(bl, bl, bl, 1.0 - bq * bq) * _b_tint)   # Modified: C-141
		draw_set_transform(shk)
		if in_contest() or _win_big:   # Added: C-465 — 구역·월드 보스와 대전의 적은 쓰러질 때 크게 터짐 (일반 보스는 자주 나와 뺌)
			# Removed: _fx("px_boom", bq, Vector2(_b_rect.get_center().x, _b_rect.end.y))
			for bm: Array in [[0.0, 0.0, 0.3], [0.16, -0.26, 0.6], [0.3, 0.24, 0.45]]:   # Modified: C-584 — 발밑 한 번 → 몸 세 곳에서 이어 터짐 [시작, 옆, 높이]
				_fx("px_boom", (bq - bm[0]) / 0.7, Vector2(_b_rect.get_center().x + _b_rect.size.x * bm[1], _b_rect.end.y - _b_rect.size.y * bm[2]))
	var ct := _gold_icon()
	if not _chest.is_empty():   # Added: 보물상자
		var cht := _tex("chest_open" if _chest[2] >= 0.7 else "chest")
		var ca := clampf((1.8 - _chest[2]) * 3.0, 0.0, 1.0)
		var cs := 5.0
		if _chest[2] >= 0.7 and _chest[2] < 1.0:
			# Removed: draw_circle(_chest[0] + Vector2(24, -20), 50.0 * (_chest[2] - 0.7) / 0.3 + 10.0, Color(1, 0.9, 0.4, 0.5 * ca))
			_glow(_chest[0] + Vector2(24, -20), 85.0 * (_chest[2] - 0.7) / 0.3 + 15.0, Color(1, 0.9, 0.4, 0.8 * ca))   # Modified: C-270 — 원판 → 흐려지는 빛
		draw_texture_rect(cht, Rect2(_chest[0] - Vector2(0, cs * cht.get_height()), Vector2(cs * cht.get_width(), cs * cht.get_height())), false, Color(1, 1, 1, ca))
	for c in _coins:   # Added: 골드 동전
		draw_texture_rect(ct, Rect2(c[0] - Vector2(10, 10), Vector2(20, 20)), false)
	# Removed: if not blocked:   # Added: 편성 동료가 적에게 탄을 쏨 (등급 색, 포물선, 맞으면 작은 폭발)
	if true:   # Modified: C-108 — 막힌 동안 동료가 서 있기만 하던 것 / Added: 편성 동료가 적에게 탄을 쏨
		# Removed: var tgt := Vector2(w * 0.55, ground - 30.0 * k)
		var tgt := Vector2(w * 0.64, ground - 36.0 * k)   # Modified: C-107 — 적에 못 미치고 용사 앞에서 터지던 것
		if not boss and not in_contest() and _mon_mid[_aim] != Vector2.ZERO:   # Added: C-127 — 동료도 용사가 노리는 몬스터를 침
			tgt = _mon_mid[_aim]
		for sh in shots:
			var ph := fmod(_t * 0.7 + sh[2] * 0.37, 1.0)
			# Removed: var sc: Color = sh[1]
			var sfx_n: PackedStringArray = sh[3].split(" ")   # Added: C-453 — [색, 날아가는 모양, 맞는 모양]
			if ph >= 0.8 and float(_shot_ph.get(sh[2], 1.0)) < 0.8 and not info.get("dash", false):   # Added: C-139 — 동료가 맞힌 피해도 작은 숫자로
				# Removed: _floats.append([NumFmt.short(float(info.get("dmg_avg", 0.0)) * randf_range(0.25, 0.4) + 1.0), DMG_T, tgt + Vector2(randf_range(-46, 46), randf_range(-10, 24)) * k * 0.6, Color("9fdcff"), 20, true])   # 하늘색: 치명타 색(노랑~분홍)과 안 헷갈리게
				# Removed: _floats.append([NumFmt.short(float(info.get("dmg_avg", 0.0)) * randf_range(0.25, 0.4) + 1.0), DMG_T, tgt + Vector2((int(sh[2]) % 4 - 1.5) * 44.0, randf_range(-10, 24) * k * 0.6), Color("9fdcff"), 22, true])   # Modified: C-201 — 동료 셋과 펫이 각자 다른 줄에 (서로 겹치던 것), 하늘색: 치명타 색과 안 헷갈리게
				_add_dmg(NumFmt.korean(floorf(float(info.get("dmg_avg", 0.0)) * randf_range(0.25, 0.4) + 1.0)), tgt + Vector2((int(sh[2]) % 4 - 1.5) * 44.0, randf_range(-10, 24) * k * 0.6), Color("9fdcff"), 22)   # Modified: C-335   # Modified: C-457 — 전투력은 "435만", 피해는 "1.67m" 이던 것 → 같은 표기
			_shot_ph[sh[2]] = ph
			if ph < 0.8:
				var q := ph / 0.8
				var sp0: Vector2 = sh[0]
				# Removed: var pos := sp0.lerp(tgt, q) + Vector2(0, -sin(q * PI) * 60.0 * k)
				# Removed: var arc := func(u: float) -> Vector2: return sp0.lerp(tgt, u) + Vector2(0, -sin(u * PI) * 60.0 * k)   # Modified: C-107 — 분홍 공 → 꼬리 달린 빛
				# Removed: var pos: Vector2 = arc.call(q)
				# Removed: _blade(arc.call(maxf(0.0, q - 0.14)), pos, 3.5 * k, Color(sc.lightened(0.3), 0.7))
				# Removed: draw_circle(pos, 13.0 * k, Color(sc, 0.35))
				# Removed: _glow(pos, 13.0 * k, Color(sc, 0.9))   # Modified: C-107
				# Removed: draw_circle(pos, 7.0 * k, sc.lightened(0.6))
				# Removed: _glow(pos, 6.0 * k, Color.WHITE)   # Modified: C-107
				var sway := 24.0 if ["wave", "arrow", "spear"].has(sfx_n[1]) else 60.0   # Modified: C-453 — 꼬리 달린 빛 → 동료마다 다른 도트 (tools/gen_fx.py)
				var arc := func(u: float) -> Vector2: return sp0.lerp(tgt, u) + Vector2(0, -sin(u * PI) * sway * k)
				var pos: Vector2 = arc.call(q)
				_fx("%s_%s" % [sfx_n[1], sfx_n[0]], fmod(_t * 1.6, 1.0), pos, (arc.call(q + 0.02) - pos).angle() if sway < 60.0 else 0.0)
			else:
				# Removed: var b := (ph - 0.8) / 0.2
				# Removed: draw_circle(tgt, (8.0 + 22.0 * b) * k, Color(sc.lightened(0.3), 0.6 * (1.0 - b)))
				# Removed: _glow(tgt, (14.0 + 26.0 * b) * k, Color(sc.lightened(0.4), 1.0 - b))   # Modified: C-107
				# Removed: _glow(tgt, (8.0 + 16.0 * b) * k, Color(sc.lightened(0.2), 0.8 * (1.0 - b)))   # Modified: C-109 — 적을 가리던 크기를 줄임
				var on_ground: bool = ["bolt", "pillar"].has(sfx_n[2])   # Modified: C-453
				_fx("%s_%s" % [sfx_n[2], sfx_n[0]], (ph - 0.8) / 0.2, tgt + Vector2(0, 26.0 * k if on_ground else 0.0))
	for sp in _sparks:
		# Removed: draw_rect(Rect2(sp[0], Vector2(8, 8)), Color(1, 0.85, 0.3, clampf(sp[2] * 2.0, 0.0, 1.0)))
		# Removed: draw_circle(sp[0], 4.0, Color(1, 0.85, 0.3, clampf(sp[2] * 2.0, 0.0, 1.0)), true, -1.0, true)   # Modified: 네모 도트 → 둥근 불티
		draw_rect(Rect2(sp[0] - Vector2(_dot, _dot), Vector2(_dot, _dot) * 2.0), Color(1, 0.85, 0.3, clampf(sp[2] * 2.0, 0.0, 1.0)))   # Modified: C-453 — 도트 이펙트에 맞춤
	var font := get_theme_default_font()   # Modified: 시스템 기본 글꼴 → 테마 글꼴(Galmuri)
	# Removed: if blocked:
	if blocked and _fail_t <= 0.0 and _warn_t <= 0.0:   # Modified: 비판 평가 C-6 — 실패·경고 띠와 같은 높이라 글자가 겹쳐 뭉개지던 것
		if _narrow():   # Added: 세로 화면 — 땅 기준 높이는 보스 이름·체력 막대와 겹침, 위쪽 알림 띠(y 92~132) 바로 아래로 (왼쪽 버튼 열 피함)   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
			# Removed: draw_string_outline(font, Vector2(74, 162), "보스에 막힘 — 반복 사냥 중", HORIZONTAL_ALIGNMENT_CENTER, w - 74, 20, 5, Color(0.05, 0.02, 0.04))
			# Removed: draw_string(font, Vector2(74, 162), "보스에 막힘 — 반복 사냥 중", HORIZONTAL_ALIGNMENT_CENTER, w - 74, 20, Color(1, 0.4, 0.4))
			pass   # Modified: 비판 평가 C-12 — 보스 이름과 겹침. 바로 아래 소식 칸이 "보스에 막혔습니다 — 필요 전투력 …" 을 이미 알려 줌
		else:
			# Removed: draw_string(font, Vector2(0, ground - 150), "보스에 막힘 — 반복 사냥 중", HORIZONTAL_ALIGNMENT_CENTER, w, 26, Color(1, 0.4, 0.4))   # Modified: 장르 표기 '반복 사냥'
			draw_string(font, Vector2(0, ground - 150), "반복 사냥 중", HORIZONTAL_ALIGNMENT_CENTER, w, 26, Color(1, 0.4, 0.4))   # Modified: 장르 표기 '반복 사냥'   # Modified: C-24 — 글 줄임
	_draw_goblin(w, ground, k)   # Added: C-188
	if _slash_t > 0.0 and (not in_contest() or float(_ct["t"]) < CT_T - CT_END):   # Added: C-123   # Modified: C-128 — 끝난 뒤에도 휘두르던 것
		# Removed: _draw_slash(hr.get_center() + Vector2(26.0 * k, 4.0 * k), 62.0 * k)
		_fx("slash_hero", 1.0 - _slash_t / SLASH_T, hr.get_center() + Vector2(26.0 * k + 12.0 * _dot, 4.0 * k), 0.0, Vector2(1, -1) if _slash_up else Vector2.ONE)   # Modified: C-453
	_draw_floats(font, w, false)   # Modified: C-511 — 피해 숫자는 스킬 효과에 가려져 아래에서 따로 그림
	# Removed: if tap_hint and not info.get("ended", false):
	# Removed: if tap_hint and not blocked and maxf(_skill_t, maxf(_warn_t, _fail_t)) <= 0.0 and not info.get("ended", false):   # Modified: C-6 — 스킬 이름·띠·[보스 도전] 줄과 겹치면 숨김
	if tap_hint and (_hint_ms == 0 or Time.get_ticks_msec() - _hint_ms < 15000) and _cfx.is_empty() and _banner_t <= 0.0 and not in_contest() and not info.get("wall", false) and _flash_t <= 0.0 and not _toast_on() and not _floats.any(func(f): return f[4] >= 34) and maxf(_skill_t, maxf(_warn_t, _fail_t)) <= 0.0 and not info.get("ended", false):   # Modified: C-30 — 다른 큰 글자가 있으면 쉼   # Modified: C-83 — 15초 뒤에는 접음 (계속 떠서 피해 숫자를 가리던 것, 다음에 켜면 다시 보임)
		if _hint_ms == 0:
			_hint_ms = Time.get_ticks_msec()
		#   # Added: 탭 안내 — 풀밭 위 가운데, 깜빡임 / Modified: 엔딩 뒤(탭해도 진행 없음)엔 숨김
		# Removed: var ha := 0.55 + 0.45 * sin(Time.get_ticks_msec() / 250.0)
		var ha := 0.85 + 0.15 * sin(Time.get_ticks_msec() / 250.0)   # Modified: C-63 — 거의 안 보일 만큼 흐려지던 것
		# Removed: var thp := Vector2(size.x * 0.36, size.y - 16)
		# Removed: var thp := Vector2(size.x * 0.36, 196)   # Modified: C-3 — 맨 아래는 AUTO·스킬 버튼에 가려 "👆 화" 만 보였음 → 하늘 쪽 빈 자리
		# Removed: var thp := Vector2(size.x * 0.36, 150)   # Modified: C-30
		var thp := Vector2(0, maxf(150.0, size.y * 0.42))   # Modified: C-63 — 구름 속 작은 글자 → 용사 위 가운데 큰 글자
		# Removed: draw_string_outline(font, thp, "👆 화면을 눌러 공격!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color(0.03, 0.03, 0.08, ha))
		# Removed: draw_string_outline(font, thp, "화면을 눌러 공격!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color(0.03, 0.03, 0.08, ha))   # Modified: C-24 — 글 줄임
		draw_string_outline(font, thp, "화면을 눌러 공격!", HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, 9, Color(0.03, 0.03, 0.08, ha))   # Modified: C-63
		# Removed: draw_string(font, thp, "👆 화면을 눌러 공격!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 0.95, 0.5, ha))
		# Removed: draw_string(font, thp, "화면을 눌러 공격!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 0.95, 0.5, ha))   # Modified: C-24 — 글 줄임
		draw_string(font, thp, "화면을 눌러 공격!", HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, Color(1, 0.95, 0.5, ha))   # Modified: C-63
	if _flash_t > 0.0:
		var fa := clampf(_flash_t, 0.0, 1.0)
		# Removed: draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.9, 0.4, 0.28 * fa))
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.9, 0.4, 0.12 * fa))   # Modified: C-76 — 레벨업 때마다 화면이 뿌옇게 바래던 것
		# Modified: y 0.42 → 0.30 (용사 머리 위 "용사" 이름표와 겹치지 않게)
		var fy := 164.0 if _narrow() else size.y * 0.30   # Added: 세로 화면에서는 알림 띠(92~132) 아래로 — LEVEL UP 글자가 띠에 가리던 것   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
		var fx := 108.0 if _narrow() else 120.0   # Added: 세로 화면 — 왼쪽 버튼 열(오른쪽 끝 ~104) 바로 옆, 글자 20 으로 (보스 처치! 글자(x 0.38w~)와 겹치던 것)
		var fs := 20 if _narrow() else 24
		var fup := 14.0 if str(info.get("title", "")) == "" else 36.0   # Added: C-571 — LEVEL UP 이 칭호 글자 위에 그대로 겹치던 것 → 칭호 위로
		if _narrow():   # Added: C-423 — "보스 처치!"와 같은 자리에 겹치던 것 → 용사 머리 위
			fx = maxf(108.0, hx - font.get_string_size(_flash_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0)
			fy = top_y - fup   # Modified: C-571 (14)
		# Removed: if _warn_t > 0.0:   # Added: C-30 — 보스 경고 띠와 겹치면 띠 아래로
		if maxf(_banner_t, _fail_t) > 0.0:   # Added: C-53 — 개방·실패 띠 아래로
			fy = size.y * 0.36 + 98.0
		elif _warn_t > 0.0:   # Added: C-30 — 보스 경고 띠와 겹치면 띠 아래로
			fy = size.y * 0.3 + (132.0 if str(info.get("boss_kind", "")) != "" else 76.0)   # Modified: C-46 — 226 고정 → 띠 높이에 맞춤
		elif not _cfx.is_empty():   # Added: C-76 — 동료 스킬 띠 아래로
			fy = maxf(96.0, ground - 180.0 * k - 40.0) + 88.0
		if h >= 700.0:   # Added: C-302 — 전투 보기에서는 하늘 구석이 아니라 용사 머리 위에
			fs = 26
			fx = w * 0.40 + 11.0 - font.get_string_size(_flash_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0
			fy = top_y - fup   # Modified: C-571 (14)
		draw_string_outline(font, Vector2(fx, fy), _flash_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.1, 0.06, 0.02, fa))   # Added: 밝은 배경에서도 읽히게 외곽선
		draw_string(font, Vector2(fx, fy), _flash_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 0.5, fa))   # Modified: x 14 → 120 (왼쪽 빠른 아이콘 열을 피함)
	if _toast_on():   # Added: 상단 알림 띠
		var tl: float = _toasts[0][1]
		var slide := clampf(minf(2.4 - tl, tl) / 0.25, 0.0, 1.0)
		# Removed: var ty := -44.0 + 96.0 * slide
		# Removed: var ty := -44.0 + 136.0 * slide   # Modified: 96 → 136 — 맨 위 보스 진행 게이지·전투력 상승 글자를 가리던 것, 그 아래 빈 하늘로
		var ty := _toast_y()   # Modified: 미끄러져 나오며 위쪽 게이지 글자와 겹치던 것 → 제자리에서 서서히
		# Removed: var tw := 460.0
		var ttx := str(_toasts[0][0])   # Modified: C-53 — 네모 띠 460 고정 → 글 길이에 맞춘 둥근 알림
		var tw := minf(font.get_string_size(ttx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 48.0, 460.0)
		_toast_w = tw
		# Removed: draw_rect(Rect2(w * 0.5 - tw / 2.0, ty, tw, 40), Color(0.1, 0.12, 0.25, 0.92 * slide))
		_bar.set_corner_radius_all(20)
		_bar.bg_color = Color(1.0, 0.8, 0.3, slide)
		draw_style_box(_bar, Rect2(w * 0.5 - tw / 2.0 - 2.0, ty - 2.0, tw + 4.0, 44))
		_bar.bg_color = Color(0.1, 0.12, 0.25, slide)
		draw_style_box(_bar, Rect2(w * 0.5 - tw / 2.0, ty, tw, 40))
		# Removed: draw_rect(Rect2(w * 0.5 - tw / 2.0, ty, tw, 40), Color(1.0, 0.8, 0.3, slide), false, 2.0)

		# Removed: draw_string(font, Vector2(w * 0.5 - tw / 2.0, ty + 27), "✔ " + str(_toasts[0][0]), HORIZONTAL_ALIGNMENT_CENTER, tw, 18, Color(1, 0.92, 0.5, slide))
		draw_string(font, Vector2(w * 0.5 - tw / 2.0, ty + 27), ttx, HORIZONTAL_ALIGNMENT_CENTER, tw, _fit_fs(font, ttx, 18, tw - 24.0), Color(1, 0.92, 0.5, slide))
	if not _ct_over():   # Added: C-465 — 결과 리본을 스킬 연출이 가리던 것
		_draw_cfx(font, hx, ground, k)   # Added: C-34
	if _skill_t > 0.0 and lose <= 0.0:   # Added: 스킬 발동 연출   # Modified: C-128
		var sa := clampf(_skill_t / 0.8, 0.0, 1.0)
		# Removed: var scol: Color = SKILL_COLS[_skill_i % SKILL_COLS.size()]
		var spal: String = SKILL_PAL[_skill_r]   # Modified: C-548 — 갈래마다 한 색(베기는 늘 주황)이던 것 → 등급 색
		if _skill_i == 4 and not spal in ["leaf", "ice"]:   # 폭발은 도감 그림도 불색 (SSR · UR 만 풀빛 · 얼음빛)
			spal = "fire"
		var scol: Color = SKILL_PAL_COL[SKILL_PAL.find(spal)]
		var prog := 1.0 - sa
		# Removed: if _skill_i == 2:   # 결계: 용사 둘레로 퍼지는 고리
			# Removed: var hc := Vector2(w * 0.27, size.y * 0.62)
			# Removed: for rr in range(3):
				# Removed: draw_arc(hc, (60.0 + rr * 18.0) + prog * 80.0, 0, TAU, 48, Color(scol, sa * (0.9 - rr * 0.25)), 6.0)
		# Removed: else:   # 베기: 화면을 가로지르는 빛 띠 (폭풍 베기는 3줄)
			# Removed: var n := 1 if _skill_i == 0 else 3
			# Removed: for li in range(n):
				# Removed: var oy := (li - (n - 1) / 2.0) * 70.0
				# Removed: var a0 := Vector2(w * 0.35 + prog * 200.0, size.y * 0.25 + oy)
				# Removed: var a1 := Vector2(w * 0.95, size.y * 0.75 + oy)
				# Removed: draw_line(a0, a1, Color(scol, sa), 16.0 * sa + 2.0)
				# Removed: draw_line(a0, a1, Color(1, 1, 1, sa), 4.0)
		# Modified: C-34 — 이름(베기·낙뢰·회전)과 그림이 안 맞고 고리가 용사와 어긋나 있던 것
		var stg := Vector2(w * 0.66, ground - 45.0 * k)
		if _skill_i == 2:   # 회전: 용사 둘레를 도는 칼날 넷
			var hc := Vector2(hx, ground - 45.0 * k)
			# Removed: var hr2 := (55.0 + 45.0 * prog) * k
			# Removed: _glow(hc, hr2 * 1.5, Color(scol, 0.45 * sa))
			# Removed: for rr in range(4):
			# Removed: 	var ra := prog * 9.0 + rr * PI / 2.0
			# Removed: 	draw_arc(hc, hr2, ra - 1.1, ra, 20, Color(scol, 0.8 * sa), 7.0 * k * sa, true)
			# Removed: 	draw_arc(hc, hr2, ra - 0.5, ra, 12, Color(1, 1, 1, sa), 3.0 * k * sa, true)
			_fx("whirl_" + spal, prog, hc)   # Modified: C-453
		elif _skill_i == 1:   # 낙뢰: 적 셋에게 떨어지는 번개
			for li in range(3):
				var lp0 := clampf(prog * 3.0 - li * 0.5, 0.0, 1.0)
				if lp0 <= 0.0 or lp0 >= 1.0:
					continue
				var end := Vector2(stg.x + (li - 1) * 60.0 * k, ground)
				# Removed: var bolt := PackedVector2Array()
				# Removed: for zi in range(9):
				# Removed: 	bolt.append(Vector2(end.x + (sin(zi * 2.6 + li * 7.0 + floorf(_t * 20.0)) * 16.0 * k if zi < 8 else 0.0), end.y * zi / 8.0))
				# Removed: _glow(end, 60.0 * k, Color(scol, 0.8 * (1.0 - lp0)))
				# Removed: draw_polyline(bolt, Color(scol, 1.0 - lp0), 11.0 * k * (1.0 - lp0), true)
				# Removed: draw_polyline(bolt, Color(1, 1, 1, 1.0 - lp0), 4.0 * k * (1.0 - lp0), true)
				_glow(end, 60.0 * k, Color(scol, 0.5 * (1.0 - lp0)))
				_fx("bolt_" + spal, lp0, end)   # Modified: C-453
		elif _skill_i == 3:   # Added: C-103 — 찌르기: 용사 앞에서 뻗는 창끝 셋
			for li in range(3):
				var lp1 := clampf(prog * 3.0 - li * 0.6, 0.0, 1.0)
				if lp1 <= 0.0 or lp1 >= 1.0:
					continue
				var p0 := Vector2(hx + 30.0 * k, ground - (50.0 + (li - 1) * 26.0) * k)
				# Removed: var p1 := p0 + Vector2((w * 0.9 - p0.x) * minf(1.0, lp1 * 2.5), 0.0)
				# Removed: _glow(p1, 40.0 * k, Color(scol, 0.7 * (1.0 - lp1)))
				# Removed: _blade(p0, p1, 16.0 * k * (1.0 - lp1), Color(scol, 0.9))
				# Removed: _blade(p0, p1, 6.0 * k * (1.0 - lp1), Color.WHITE)
				_fx("pierce_" + spal, lp1, p0 + Vector2(85.0 * _dot, 0.0))   # Modified: C-453
		elif _skill_i == 4:   # Added: C-103 — 폭발: 적 가운데서 터지는 불덩이와 고리
			# Removed: var br := (30.0 + 110.0 * sqrt(prog)) * k
			# Removed: _glow(stg, br * 1.3, Color(scol, 0.9 * sa))
			# Removed: draw_circle(stg, br * 0.55 * sa, Color(1.0, 0.9, 0.6, sa))
			# Removed: draw_arc(stg, br, 0.0, TAU, 48, Color(scol.lightened(0.3), sa), 9.0 * k * sa, true)
			# Removed: for li in range(12):
			# Removed: 	var dv := Vector2.from_angle(li * TAU / 12.0 + 0.3)
			# Removed: 	_blade(stg + dv * br * 0.5, stg + dv * br * (1.1 + 0.25 * (li % 2)), 8.0 * k * sa, Color(1.0, 0.8, 0.4, sa))
			_glow(stg, 130.0 * k, Color(scol, 0.45 * sa))
			# Removed: _fx("blast_fire", prog, stg)
			_fx("px_boom" + ("" if spal == "fire" else spal), prog, Vector2(stg.x, ground + 6.0))   # Modified: C-453
		else:   # 베기: 적을 크게 한 번
			# Removed: var sd := Vector2.from_angle(-0.6) * 140.0 * k
			# Removed: var se := (stg - sd).lerp(stg + sd, minf(1.0, prog * 4.0))
			# Removed: _glow(stg, 90.0 * k, Color(scol, 0.5 * sa))
			# Removed: _blade(stg - sd, se, 20.0 * k * sa, Color(scol, 0.9))
			# Removed: _blade(stg - sd, se, 8.0 * k * sa, Color.WHITE)
			_glow(stg, 90.0 * k, Color(scol, 0.4 * sa))
			_fx("bigcut_" + spal, prog, stg)   # Modified: C-453
		draw_rect(Rect2(Vector2.ZERO, size), Color(scol, 0.12 * sa))
		if _banner_t > 0.0 or not _cfx.is_empty():   # Added: C-76 — 개방 띠·동료 스킬 띠와 같은 높이라 겹치던 것
			sa = 0.0
		# Removed: if _warn_t > 0.0 or _fail_t > 0.0:   # Added: C-14 — 경고·실패 띠가 떠 있으면 큰 스킬 이름은 생략 (띠와 겹침)
		if _warn_t > 0.0 or _fail_t > 0.0 or _win_t > 0.0:   # Modified: C-198 / C-14 — 경고·실패·승리 띠가 떠 있으면 큰 스킬 이름은 생략 (띠와 겹침)
			sa = 0.0
		# Removed: if _warn_t > 0.0 or _fail_t > 0.0 or blocked:   # Added: C-6 — 경고·실패 띠, [보스 도전] 줄과 같은 높이라, 떠 있으면 스킬 이름은 아래(몬스터 머리 위)로
		sa = minf(1.0, sa * 2.5)   # Added: C-125 — 뜨자마자 흐려지던 것
# Removed: 			draw_set_transform(Vector2(0, 70))
		# Removed: var sy := size.y * (0.4 if _narrow() else 0.3)   # Added: 세로 화면 — 스킬 이름 글자를 위쪽 알림 띠(y 92~132) 아래로   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
		var sy := top_y - 34.0   # Modified: C-125 — 화면 가운데 하늘 → 용사 머리 위
		var sfs := 34
		# Removed: var sip := "res://assets/icons/skill_%d.png" % _skill_i   # Added: 스킬 아이콘을 이름 위에 크게 (커지며 사라짐)
		var sip := _skill_ic if _skill_ic != "" else "res://assets/icons/skill_%d.png" % _skill_i   # Modified: C-103 / 스킬 아이콘을 이름 위에 크게
		if ResourceLoader.exists(sip) and _flash_t <= 0.0:   # Modified: C-76 — 레벨업 글과 겹치던 것
			var st: Texture2D = UiTheme.icon(sip)   # Modified: 그래픽 개편
			# Removed: var sz := 56.0 * (1.0 + prog * 0.3)
			var sz := 44.0 * (1.0 + prog * 0.3)
			# Removed: var tw := font.get_string_size(_skill_name + "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x   # Modified: 위쪽은 상단 막대와 겹쳐 글자 왼쪽에
			var tw := font.get_string_size(_skill_name + "!", HORIZONTAL_ALIGNMENT_LEFT, -1, sfs).x
			# Removed: draw_texture_rect(st, Rect2(w / 2.0 - tw / 2.0 - sz - 10.0, sy - 16.0 - sz / 2.0, sz, sz), false, Color(1, 1, 1, sa))
			draw_texture_rect(st, Rect2(hx - tw / 2.0 - sz - 6.0, sy - 12.0 - sz / 2.0, sz, sz), false, Color(1, 1, 1, sa))
		# Removed: draw_string_outline(font, Vector2(0, sy), _skill_name + "!", HORIZONTAL_ALIGNMENT_CENTER, w, 44, 8, Color(0.03, 0.03, 0.08, sa))
		draw_string_outline(font, Vector2(hx - 200.0, sy), _skill_name + "!", HORIZONTAL_ALIGNMENT_CENTER, 400.0, sfs, 8, Color(0.03, 0.03, 0.08, sa))
		# Removed: draw_string(font, Vector2(0, sy), _skill_name + "!", HORIZONTAL_ALIGNMENT_CENTER, w, 44, Color(scol.lightened(0.3), sa))
		draw_string(font, Vector2(hx - 200.0, sy), _skill_name + "!", HORIZONTAL_ALIGNMENT_CENTER, 400.0, sfs, Color(scol.lightened(0.5), sa))
		draw_set_transform(Vector2.ZERO)   # Added: C-6
	_draw_floats(font, w, true)   # Added: C-511
	if _fail_t > 0.0:   # Added: 보스 도전 실패 띠 (회색 화면 + 붉은 글)
		var fa2 := clampf(_fail_t, 0.0, 1.0)
		# Removed: draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.35 * fa2))
		if _fail_new:   # Modified: C-197 — 30초마다 질 때마다 어두워지던 것
			draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.35 * fa2))
		# Removed: var fy := size.y * 0.36
		var fy := 56.0 if _fail_new and size.y < 600.0 else size.y * 0.36   # Modified: C-572 — 메뉴를 연 화면에서 리본이 용사 머리와 칭호를 덮던 것 → 승리 리본과 같은 높이
		# Removed: var flx := 74.0 if _narrow() else 0.0   # Added: 세로 화면 — 왼쪽 버튼 열(폭 64) 오른쪽 공간 가운데   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
		var flx := _sx0()   # Modified: C-76 — 양옆 아이콘 줄 사이
		# Removed: draw_rect(Rect2(0, fy, w, 70), Color(0.15, 0.02, 0.05, 0.85 * fa2))
		# Removed: _strip(fy, 70, Color(0.15, 0.02, 0.05, 0.85 * fa2))   # Modified: C-76
		# Removed: UiTheme.ribbon(self, Vector2(flx + _sw() / 2.0, fy + 24.0), 250.0, 58.0, Color("5a2238"), fa2)   # Modified: C-150 — 승리와 같은 리본, 어두운 색
		if _fail_new:   # Modified: C-197
			UiTheme.ribbon(self, Vector2(flx + _sw() / 2.0, fy + 24.0), 250.0, 58.0, Color("5a2238"), fa2)   # Modified: C-150 — 승리와 같은 리본, 어두운 색
		# Removed: draw_string_outline(font, Vector2(flx, fy + 34), "도전 실패", HORIZONTAL_ALIGNMENT_CENTER, w - flx, 30, 6, Color(0, 0, 0, fa2))   # Modified: 세로 화면 왼쪽 버튼 열 피함 (flx)
		# Removed: draw_string_outline(font, Vector2(flx, fy + 34), "도전 실패", HORIZONTAL_ALIGNMENT_CENTER, _sw(), 30, 6, Color(0, 0, 0, fa2))   # Modified: 세로 화면 왼쪽 버튼 열 피함 (flx)
		if _fail_new:   # Modified: C-197
			draw_string_outline(font, Vector2(flx, fy + 34), "도전 실패", HORIZONTAL_ALIGNMENT_CENTER, _sw(), 30, 6, Color(0, 0, 0, fa2))   # Modified: 세로 화면 왼쪽 버튼 열 피함 (flx)
		# Removed: draw_string(font, Vector2(flx, fy + 34), "도전 실패", HORIZONTAL_ALIGNMENT_CENTER, w - flx, 30, Color(1, 0.35, 0.35, fa2))   # Modified: 세로 화면 왼쪽 버튼 열 피함 (flx)
		# Removed: draw_string(font, Vector2(flx, fy + 34), "도전 실패", HORIZONTAL_ALIGNMENT_CENTER, _sw(), 30, Color(1, 0.35, 0.35, fa2))   # Modified: 세로 화면 왼쪽 버튼 열 피함 (flx)
		if _fail_new:   # Modified: C-197
			draw_string(font, Vector2(flx, fy + 34), "도전 실패", HORIZONTAL_ALIGNMENT_CENTER, _sw(), 30, Color(1, 0.35, 0.35, fa2))   # Modified: 세로 화면 왼쪽 버튼 열 피함 (flx)
		# Removed: draw_string(font, Vector2(flx, fy + 60), "전투력을 올리고 다시 도전하세요  →  [⚡ 강해지기]", HORIZONTAL_ALIGNMENT_CENTER, w - flx, _fit_fs(font, "전투력을 올리고 다시 도전하세요  →  [⚡ 강해지기]", 16, w - flx - 20), Color(1, 1, 1, fa2))   # Modified: 세로 화면 왼쪽 버튼 열 피함 (flx)   # Modified: 폭 맞춤
		# Removed: draw_string(font, Vector2(flx, fy + 60), "전투력을 올리고 다시 도전하세요", HORIZONTAL_ALIGNMENT_CENTER, w - flx, _fit_fs(font, "전투력을 올리고 다시 도전하세요", 16, w - flx - 20), Color(1, 1, 1, fa2))   # Modified: 세로 화면 왼쪽 버튼 열 피함 (flx)   # Modified: 폭 맞춤   # Modified: C-24 — 글 줄임
		# (C-150 — 설명 글 뺌)
		# Removed: draw_string(font, Vector2(flx, fy + 60), "전투력을 올리고 다시 도전하세요", HORIZONTAL_ALIGNMENT_CENTER, _sw(), _fit_fs(font, "전투력을 올리고 다시 도전하세요", 16, _sw() - 20), Color(1, 1, 1, fa2))   # Modified: 세로 화면 왼쪽 버튼 열 피함 (flx)   # Modified: 폭 맞춤   # Modified: C-24 — 글 줄임
		var fl := float(info.get("boss_left", 1.0))   # Added: C-197 — 얼마나 모자랐는지
		var fr := Rect2(flx + _sw() / 2.0 - 110.0, fy + (64.0 if _fail_new else 0.0), 220.0, 26.0)
		# Removed: draw_rect(fr.grow(2.0), Color(0.03, 0.03, 0.08, 0.9 * fa2))
		_hp_bar(fr, fl, Color(0.85, 0.2, 0.18), fa2)   # Modified: C-280
		# Removed: draw_rect(Rect2(fr.position, Vector2(fr.size.x * fl, fr.size.y)), Color(0.85, 0.2, 0.18, fa2))
		var ftx := "남은 체력 %d%%" % ceili(fl * 100.0)
		draw_string_outline(font, fr.position + Vector2(0, 20), ftx, HORIZONTAL_ALIGNMENT_CENTER, fr.size.x, 17, 5, Color(0, 0, 0, fa2))
		draw_string(font, fr.position + Vector2(0, 20), ftx, HORIZONTAL_ALIGNMENT_CENTER, fr.size.x, 17, Color(1, 1, 1, fa2))
	if _warn_t > 0.0 and _banner_t <= 0.0:   # Added: 보스 등장 경고 띠 (깜빡임) / Modified: 새 월드 띠가 떠 있으면 숨김
		# Removed: var wa := clampf(_warn_t, 0.0, 1.0) * (0.6 + 0.4 * absf(sin(_t * 12.0)))
		var wa := clampf(_warn_t * 2.0, 0.0, 1.0)   # Modified: C-140 — 깜빡여서 반쯤 안 보이던 것
		# Removed: var wy := size.y * 0.3
		var wy := size.y * 0.3
		var wlx := _sx0()   # Modified: C-76 — 양옆 아이콘 줄 사이
		var wbig: bool = str(info.get("boss_kind", "")) != ""   # Added: C-46 — 큰 경고는 구역·월드 보스만, 보통 보스는 얇은 한 줄
		# Removed: draw_rect(Rect2(0, wy, w, 64), Color(0.5, 0.0, 0.0, 0.75 * wa))
		# Removed: draw_rect(Rect2(0, wy, w, 64 if wbig else 36), Color(0.5, 0.0, 0.0, 0.75 * wa))   # Modified: C-46
		# Removed: _strip(wy, 64 if wbig else 36, Color(0.5, 0.0, 0.0, 0.75 * wa))   # Modified: C-76
		if wbig:   # Added: C-140 — 화면을 어둡게 하고, 띠 위아래로 흐르는 빗금
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.0, 0.02, 0.45 * wa))
		var wh := 104.0 if wbig else 48.0
		_strip(wy, wh, Color(0.08, 0.02, 0.05, 0.88 * wa), Color(0.95, 0.25, 0.2, wa))
		if wbig:
			var hz := fmod(_t * 60.0, 32.0)
			for hi in range(int(_sw() / 32.0) - 5):
				for hy: float in [wy + 6.0, wy + wh - 16.0]:
					var qx := _sx0() + 80.0 + hi * 32.0 + hz
					draw_colored_polygon(PackedVector2Array([Vector2(qx + 10, hy), Vector2(qx + 26, hy), Vector2(qx + 16, hy + 10), Vector2(qx, hy + 10)]), Color(0.95, 0.25, 0.2, 0.9 * wa))
		# Removed: draw_string(font, Vector2(0, wy + 26), "! WARNING !", HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(1, 0.85, 0.3, wa))
		if wbig:   # Modified: C-46
			# Removed: draw_string(font, Vector2(wlx, wy + 26), "! WARNING !", HORIZONTAL_ALIGNMENT_CENTER, _sw(), 20, Color(1, 0.85, 0.3, wa))
			draw_string(font, Vector2(wlx, wy + 40), str(info.get("boss_kind", "")), HORIZONTAL_ALIGNMENT_CENTER, _sw(), 20, Color(1, 0.85, 0.3, wa))   # Modified: C-140
		# Removed: draw_string(... "보스 등장: " + boss_name ...)
		var wkind: String = str(info.get("boss_kind", ""))   # Modified: 구역/월드 보스면 종류를 붙임 (색도 금/빨강)
		# Removed: var wtxt := "%s 등장: %s" % [wkind if wkind != "" else "보스", _boss_label(info)]   # Added: 폭 맞춤용
		var wtxt := _boss_label(info)   # Modified: C-140 — 이름만 크게
		# Removed: var wlx := 74.0 if _narrow() else 0.0   # Modified: 130 → 74 (왼쪽 버튼 열 폭 64)   # Added: 세로 화면 — 왼쪽 칩 열 피함   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
		# Removed: draw_string(font, Vector2(wlx, wy + (54 if wbig else 26)), wtxt, HORIZONTAL_ALIGNMENT_CENTER, w - wlx, _fit_fs(font, wtxt, 26 if wbig else 20, w - wlx - 16), (Color(1, 0.55, 0.5, wa) if wkind == "월드 보스" else Color(1, 0.85, 0.3, wa)) if wkind != "" else Color(1, 1, 1, wa))
		# Removed: draw_string(font, Vector2(wlx, wy + (54 if wbig else 26)), wtxt, HORIZONTAL_ALIGNMENT_CENTER, _sw(), _fit_fs(font, wtxt, 26 if wbig else 20, _sw() - 16), (Color(1, 0.55, 0.5, wa) if wkind == "월드 보스" else Color(1, 0.85, 0.3, wa)) if wkind != "" else Color(1, 1, 1, wa))
		var wfs := _fit_fs(font, wtxt, 36 if wbig else 26, _sw() - 40)
		draw_string_outline(font, Vector2(wlx, wy + (77 if wbig else 33)), wtxt, HORIZONTAL_ALIGNMENT_CENTER, _sw(), wfs, 8, Color(0.03, 0.0, 0.02, wa))
		draw_string(font, Vector2(wlx, wy + (77 if wbig else 33)), wtxt, HORIZONTAL_ALIGNMENT_CENTER, _sw(), wfs, Color(1, 1, 1, wa))
	# Removed: if _banner_t > 0.0 and _world_t <= 0.0 and not in_contest():   # Modified: C-33
	if _banner_t > 0.0 and _world_t <= 0.0 and _win_t <= 0.0 and not in_contest():   # Modified: C-313 — 승리 글 다음에 / C-33
		var ba := clampf(_banner_t, 0.0, 1.0)
		# Removed: var bh := 90.0
		var bh := 60.0   # Modified: C-34
		# Removed: var by := size.y * 0.5 - bh / 2.0
		var by := size.y * 0.3   # Modified: C-34 — 한가운데라 싸우는 모습을 가리던 것 → 보스 경고 띠 자리
		# Removed: draw_rect(Rect2(0, by, w, bh), Color(0.1, 0.05, 0.25, 0.85 * ba))
		_strip(by, bh, Color(0.1, 0.05, 0.25, 0.85 * ba), Color(1, 0.85, 0.3, ba))   # Modified: C-76
		# Removed: draw_rect(Rect2(0, by, w, 4), Color(1, 0.85, 0.3, ba))
		# Removed: draw_rect(Rect2(0, by + bh - 4, w, 4), Color(1, 0.85, 0.3, ba))
		# Removed: draw_string(font, Vector2(0, by + 36), "NEW  UPDATE", HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(1, 0.85, 0.3, ba))
		pass   # Modified: C-31 — 영어 제목 줄 없앰
		# Removed: var blx := 74.0 if _narrow() else 0.0   # Modified: 130 → 74 (왼쪽 버튼 열 폭 64)   # Added: 세로 화면 — 왼쪽 칩 열(폭 ~126)을 피해 그 오른쪽 공간 가운데   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
		var blx := _sx0()   # Modified: C-76 — 양옆 아이콘 줄 사이
		# Removed: draw_string(font, Vector2(blx, by + 40), _banner_txt, HORIZONTAL_ALIGNMENT_CENTER, w - blx, _fit_fs(font, _banner_txt, 26, w - blx - 16), Color(1, 1, 1, ba))   # Modified: 세로 화면 — 폭에 맞게 글자 크기 줄임
		draw_string(font, Vector2(blx, by + 40), _banner_txt, HORIZONTAL_ALIGNMENT_CENTER, _sw(), _fit_fs(font, _banner_txt, 26, _sw() - 16), Color(1, 1, 1, ba))   # Modified: 세로 화면 — 폭에 맞게 글자 크기 줄임
	for pf in _poofs:   # Added: 처치 연기 — 첫 0.08초 흰 번쩍임, 이후 회색 뭉치가 커지며 흐려짐
		var pt: float = pf[1] / 0.45
		# Removed: if pf[1] < 0.08:
			# Removed: draw_circle(pf[0], 46.0, Color(1, 1, 1, 0.85))
		# Removed: for j in range(5):
			# Removed: var off := Vector2(cos(j * 1.257), sin(j * 1.257) * 0.6) * (14.0 + 40.0 * pt)
			# Removed: draw_circle(pf[0] + off + Vector2(0, -30.0 * pt), 16.0 + 14.0 * pt, Color(0.85, 0.85, 0.9, 0.7 * (1.0 - pt)))
		# Removed: _glow(pf[0], 62.0 * (1.0 - pt), Color(1, 0.97, 0.8, 0.9 * (1.0 - pt)))   # Modified: C-34 — 회색 동그라미가 적을 덮던 것 → 흐린 빛 + 옅은 연기
		_glow(pf[0], 46.0 * (1.0 - pt), Color(1, 0.97, 0.8, 0.6 * (1.0 - pt)))   # Modified: C-109 — 처치 빛이 다음 적을 가리던 것 / C-34
		for j in range(5):
			var off := Vector2(cos(j * 1.257), sin(j * 1.257) * 0.6) * (12.0 + 44.0 * pt)
			# Removed: _glow(pf[0] + off + Vector2(0, -26.0 * pt), 20.0 + 14.0 * pt, Color(0.95, 0.93, 0.9, 0.45 * (1.0 - pt)))
			_glow(pf[0] + off + Vector2(0, -26.0 * pt), 20.0 + 14.0 * pt, Color(0.95, 0.93, 0.9, 0.28 * (1.0 - pt)))   # Modified: C-109
	draw_set_transform(Vector2.ZERO)   # Added: 흔들림 해제
	# Added: 그래픽 개편 — 그림 배경 위에서도 상단 정보가 읽히게 위쪽을 어둡게 (아래로 갈수록 옅어짐)
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, 92), Vector2(0, 92)]), PackedColorArray([Color(0.02, 0.03, 0.1, 0.8), Color(0.02, 0.03, 0.1, 0.8), Color(0.02, 0.03, 0.1, 0.0), Color(0.02, 0.03, 0.1, 0.0)]))
	# 상단 겹침 글: 스테이지 · 월드 이름 · 진행 막대 · 전투력
	if not in_contest():   # Added: C-118 — 레이드·탑에서 사냥터 이름은 숨김
		draw_string(font, Vector2(14, 34), str(info.get("stage", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)
	var tsv: float = float(info.get("ts", 1.0))   # Added: 시간 배율이 1배가 아니면 스테이지 옆에 "▶▶ x10" 표시
	# Removed: var tag := "시련 " + str(info["trial"]) if str(info.get("trial", "")) != "" and not in_contest() else ""   # Added: C-186 — 진행 중인 시련
	var tag := ""   # Modified: C-211 — 길·시련 없앰
	if str(info.get("buff", "")) != "" and not in_contest():   # Added: C-188
		tag += ("  " if tag != "" else "") + str(info["buff"])
	if tsv > 1.0:
		tag = (tag + "  " if tag != "" else "") + "▶▶ x%d" % int(tsv)
	if tag != "":   # Modified: C-186 (if tsv > 1.0)
		# Removed: var tsx := 14.0 + font.get_string_size(str(info.get("stage", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + 10.0
		var tsx := 14.0 + font.get_string_size(str(info.get("world_name", "")) + " ▶", HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 10.0   # Modified: C-84 — 보스 막대에 가리던 것 → 월드 이름 옆
		# Removed: draw_string_outline(font, Vector2(tsx, 58), "▶▶ x%d" % int(tsv), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color(0.03, 0.03, 0.08))
		draw_string_outline(font, Vector2(tsx, 58), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color(0.03, 0.03, 0.08))
		# Removed: draw_string(font, Vector2(tsx, 58), "▶▶ x%d" % int(tsv), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiTheme.GOLD)
		draw_string(font, Vector2(tsx, 58), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiTheme.GOLD)
	# Removed: draw_string(font, Vector2(14, 58), str(info.get("world_name", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.9))
	# Removed: draw_string(font, Vector2(14, 58), str(info.get("world_name", "")) + "  ▸ 지도", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.9))   # Modified: 누르면 월드 지도 안내
	if not in_contest():   # Added: C-118 — 레이드·탑에서 사냥터 이름은 숨김
		draw_string(font, Vector2(14, 58), str(info.get("world_name", "")) + " ▶", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.9))   # Modified: C-43 — 누르면 월드 지도
	var zrem := ceili(int(info.get("g", 0)) / 500.0) * 500 - int(info.get("g", 0))   # Added: 다음 구역 보스(전역 500마다, zone_bosses.csv)까지 남은 스테이지
	# Removed: if zrem > 0 and int(info.get("g", 0)) <= Formulas.TOTAL:   # Modified: 엔딩 뒤엔 다음 보스 없음
	if false:   # Modified: C-30 — 위쪽 글이 너무 많음 (구역 보스까지·마왕성 %·보스 피해 뺌, 막대는 그대로)
		var ztxt := "%s 보스까지 %d" % ["월드" if (int(info.get("g", 0)) + zrem) % Formulas.STAGES == 0 else "구역", zrem]
		var zx := 14.0 + font.get_string_size(str(info.get("world_name", "")) + "  ▸ 지도", HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 14.0   # 월드 이름 줄 오른쪽 (아래는 왼쪽 메뉴 버튼에 가림)
		draw_string_outline(font, Vector2(zx, 57), ztxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0.03, 0.03, 0.08))
		draw_string(font, Vector2(zx, 57), ztxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiTheme.GOLD)
	var bw := minf(w * 0.4, 420.0)
	var bx0 := w * 0.5 - bw / 2.0
	var nar := _narrow()   # Added: 세로 화면(폭 720) — 게이지를 스테이지 글 오른쪽~전투력 왼쪽 사이로, 전투력·마왕성 %는 오른쪽 끝 정렬   # Modified: 폭 900 기준 → _narrow() (태블릿 3:4 세로도 세로 배치)
	if nar:
		bx0 = 170.0
		bw = w - bx0 - 175.0
	# Removed: draw_rect(Rect2(bx0, 12, bw, 16), Color(0, 0, 0, 0.5))

	# Removed: draw_rect(Rect2(bx0, 12, bw * float(info.get("progress", 0.0)), 16), Color(1.0, 0.75, 0.2) if boss else Color(0.4, 0.8, 1.0))
	var ended: bool = info.get("ended", false)   # Added: 엔딩 뒤엔 게이지를 가득 찬 금색 "원정 완료"로
	# Removed: draw_rect(Rect2(bx0, 12, bw * (1.0 if ended else float(info.get("progress", 0.0))), 16), Color(1.0, 0.75, 0.2) if boss or ended else Color(0.4, 0.8, 1.0))
	# Removed: _hp_bar(Rect2(bx0, 10, bw, 20), 1.0 if ended else float(info.get("progress", 0.0)), Color(1.0, 0.75, 0.2) if boss or ended else Color(0.25, 0.6, 0.95))   # Modified: C-198 — 글자가 읽히게 굵고 둥글게
	var foe := in_contest() or (boss and not ended)   # Added: C-280 — 보스 막대가 뜰 때는 진행 줄을 그리지 않음 (사이로 비치던 것)
	if not foe:
		_hp_bar(Rect2(bx0, 10, bw, 20), 1.0 if ended else float(info.get("progress", 0.0)), Color(1.0, 0.75, 0.2) if boss or ended else Color(0.25, 0.6, 0.95))   # Modified: C-198 — 글자가 읽히게 굵고 둥글게
	# Added: 마왕성까지의 전체 진행도 (월드 10칸 눈금)
	var cf: float = float(info.get("castle", 0.0))
	# Removed: draw_rect(Rect2(bx0, 32, bw, 8), Color(0, 0, 0, 0.5))

	# Removed: draw_rect(Rect2(bx0, 32, bw * cf, 8), Color(0.85, 0.3, 0.9))
	# Removed: _hp_bar(Rect2(bx0, 36, bw, 7), cf, Color(0.85, 0.3, 0.9))   # Modified: C-198
	if not foe:   # Modified: C-280
		_hp_bar(Rect2(bx0, 36, bw, 7), cf, Color(0.85, 0.3, 0.9))   # Modified: C-198
	# Removed: for wi in range(1, 10):
	for wi in range(1, 1 if foe else 10):   # Modified: C-280
		# Removed: draw_rect(Rect2(bx0 + bw * wi / 10.0, 32, 1, 8), Color(1, 1, 1, 0.45))
		draw_rect(Rect2(bx0 + bw * wi / 10.0, 36, 1, 7), Color(1, 1, 1, 0.45))   # Modified: C-198
	# Removed: if nar:   # Added: 세로 화면 — 마왕성 진행 막대 바로 아래, 막대 오른쪽 끝에 맞춤 (전투력 아래는 캐릭터 정보 버튼에 가림)
	if true:
		pass
	elif nar:   # Modified: C-30
		draw_string(get_theme_default_font(), Vector2(bx0, 55), "마왕성 %.1f%%" % (cf * 100.0), HORIZONTAL_ALIGNMENT_RIGHT, bw, 13, Color(0.95, 0.7, 1.0))
	else:
		draw_string(get_theme_default_font(), Vector2(bx0 + bw + 6, 40), "마왕성 %.1f%%" % (cf * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.7, 1.0))
	# Removed: draw_string(font, Vector2(bx0 + 4, 26), ("보스 " if boss else "보스까지 ") + "%d%%" % ..., 13, Color.WHITE)
	# Removed: draw_string(font, Vector2(bx0 + 4, 26), "원정 완료" if ended else ("보스 처치 " if boss else "보스까지 ") + "%d%%" % int(float(info.get("progress", 0.0)) * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.25, 0.12, 0.02) if ended else Color.WHITE)   # Modified: 엔딩 뒤 "원정 완료" (금색 막대 위라 어두운 글씨)   # Modified: 루프 76회차 — "보스 0%"는 남은 체력인지 진행인지 헷갈림
	# Removed: if boss and not ended:   # Added: C-63 — 보스전에는 늘 0% 이던 진행 막대 대신 보스 이름·체력·남은 시간 (장르 공통 위쪽 큰 보스 막대)
	# Removed: if in_contest() or (boss and not ended):   # Modified: C-67 — 레이드·탑·승급 장면에서는 그 상대 / C-63 — 보스전에는 늘 0% 이던 진행 막대 대신 보스 이름·체력·남은 시간 (장르 공통 위쪽 큰 보스 막대)
	if foe:   # Modified: C-280 / C-67 — 레이드·탑·승급 장면에서는 그 상대 / C-63 — 보스전에는 늘 0% 이던 진행 막대 대신 보스 이름·체력·남은 시간
		var ctm := in_contest()
		var bk: String = str(info.get("boss_kind", ""))
		# Removed: draw_rect(Rect2(bx0 - 2, 10, bw + 4, 32), Color(0.05, 0.03, 0.08))
		var pw := 0.0 if ctm or _b_pic == null else 56.0   # Added: C-140 — 왼쪽에 보스 얼굴 칸, 막대는 더 굵게
		var fr := Color(1.0, 0.3, 0.25) if bk == "월드 보스" else (UiTheme.GOLD if bk != "" else Color(0.75, 0.78, 0.9))
		# Removed: draw_rect(Rect2(bx0 - 2, 6, bw + 4, 48), Color(0.05, 0.03, 0.08))
		if pw > 0.0:
			var ps := minf(48.0 / _b_pic.get_width(), 44.0 / _b_pic.get_height()) * _b_pic.get_size()
			# Removed: draw_rect(Rect2(bx0 - 2, 4, 52, 52), fr)
			_round(Rect2(bx0 - 2, 4, 52, 52), fr, 12)   # Modified: C-280 — 각진 상자 → 다른 막대처럼 둥글게
			# Removed: draw_rect(Rect2(bx0, 6, 48, 48), Color(0.16, 0.1, 0.2))
			_round(Rect2(bx0, 6, 48, 48), Color(0.16, 0.1, 0.2), 10)   # Modified: C-280
			draw_texture_rect(_b_pic, Rect2(Vector2(bx0 + 24, 30) - ps / 2.0, Vector2(-ps.x, ps.y)), false, _b_tint)
		var hx0 := bx0 + pw
		var hw := bw - pw
		var late: bool = not ctm and _boss_time <= 10.0   # 시간이 얼마 안 남으면 붉게 깜빡임
		# Removed: draw_rect(Rect2(bx0, 12, bw * clampf(float(_ct.get("hp", 1.0)) if ctm else _boss_hp, 0.0, 1.0), 23), Color(0.85, 0.2, 0.2))
		# Removed: draw_rect(Rect2(hx0, 10, hw, 30), Color(0.2, 0.1, 0.14))
		_hp_bar(Rect2(hx0, 10, hw, 28), float(_ct.get("hp", 1.0)) if ctm else _boss_hp, Color(0.85, 0.2, 0.2))   # Modified: C-280
		# Removed: draw_rect(Rect2(hx0, 10, hw * clampf(float(_ct.get("hp", 1.0)) if ctm else _boss_hp, 0.0, 1.0), 30), Color(0.85, 0.2, 0.2))
		# Removed: draw_rect(Rect2(hx0, 10, hw * clampf(float(_ct.get("hp", 1.0)) if ctm else _boss_hp, 0.0, 1.0), 9), Color(1, 1, 1, 0.22))
		# Removed: draw_rect(Rect2(bx0, 36, bw * (maxf(0.0, 1.0 - float(_ct["t"]) / (CT_T - CT_END)) if ctm else _boss_time / BOSS_TIME), 4), UiTheme.GOLD)
		# Removed: draw_rect(Rect2(hx0, 44, hw * (maxf(0.0, 1.0 - float(_ct["t"]) / (CT_T - CT_END)) if ctm else _boss_time / BOSS_TIME), 6), Color(1.0, 0.35, 0.25) if late else UiTheme.GOLD)
		_hp_bar(Rect2(hx0, 45, hw, 6), (maxf(0.0, 1.0 - float(_ct["t"]) / (CT_T - CT_END)) if ctm else _boss_time / float(info.get("boss_lim", BOSS_TIME))), Color(1.0, 0.35, 0.25) if late else UiTheme.GOLD)   # Modified: C-455 / C-280
		# Removed: for bs in [[str(_ct.get("head", "")) if ctm else _boss_label(info), HORIZONTAL_ALIGNMENT_LEFT, UiTheme.GOLD if bk != "" else Color.WHITE], ["" if ctm else "%d초" % ceili(_boss_time), HORIZONTAL_ALIGNMENT_RIGHT, Color(1, 0.5, 0.4) if late and fmod(_t, 0.5) < 0.25 else Color.WHITE]]:   # Modified: C-140
		for bs in [[str(_ct.get("head", "")) if ctm else _boss_label(info), HORIZONTAL_ALIGNMENT_CENTER if ctm else HORIZONTAL_ALIGNMENT_LEFT, UiTheme.GOLD if bk != "" else Color.WHITE], ["" if ctm else "%d초" % ceili(_boss_time), HORIZONTAL_ALIGNMENT_RIGHT, Color(1, 0.5, 0.4) if late and fmod(_t, 0.5) < 0.25 else Color.WHITE]]:   # Modified: C-140   # Modified: C-280 — 시간이 없는 장면은 이름을 가운데로
			# Removed: draw_string_outline(font, Vector2(bx0 + 8, 30), bs[0], bs[1], bw - 16, 17, 5, Color(0.03, 0.03, 0.08))
			draw_string_outline(font, Vector2(hx0 + 10, 33), bs[0], bs[1], hw - 20, 21, 7, Color(0.03, 0.03, 0.08))   # Modified: C-140
			# Removed: draw_string(font, Vector2(bx0 + 8, 30), bs[0], bs[1], bw - 16, 17, bs[2])
			draw_string(font, Vector2(hx0 + 10, 33), bs[0], bs[1], hw - 20, 21, bs[2])
	else:
		# Removed: draw_string(font, Vector2(bx0 + 4, 26), "원정 완료" if ended else "보스까지 %d%%" % int(float(info.get("progress", 0.0)) * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.25, 0.12, 0.02) if ended else Color.WHITE)
		var ptx := "원정 완료" if ended else "보스  %d / %d" % [int(info.get("g", 0)) % CheatModel.BOSS_EVERY, CheatModel.BOSS_EVERY]   # Modified: C-198 — "보스까지 2%" 는 남은 양인지 온 양인지 헷갈림
		draw_string_outline(font, Vector2(bx0, 26), ptx, HORIZONTAL_ALIGNMENT_CENTER, bw, 16, 5, Color(0.03, 0.03, 0.08))
		draw_string(font, Vector2(bx0, 26), ptx, HORIZONTAL_ALIGNMENT_CENTER, bw, 16, Color.WHITE)
	# Removed: if boss and float(info.get("boss_mult", 1.0)) > 1.0:   # Added: 보스 피해 펫 발동 중 (막대 안 오른쪽 끝 — 보스 이름과 안 겹치게)
	if false:   # Modified: C-30
		draw_string_outline(font, Vector2(bx0 + 4, 26), "보스 피해 x%.2f" % float(info["boss_mult"]), HORIZONTAL_ALIGNMENT_RIGHT, bw - 8, 13, 4, Color(0.15, 0.0, 0.0))
		draw_string(font, Vector2(bx0 + 4, 26), "보스 피해 x%.2f" % float(info["boss_mult"]), HORIZONTAL_ALIGNMENT_RIGHT, bw - 8, 13, Color(1.0, 0.45, 0.4))
	var rolling := info.has("cp_val") and absf(_cp_shown - float(info["cp_val"])) > 0.0   # Added: 굴러가는 중엔 초록·조금 크게
	if nar:   # Added: 세로 화면 — 오른쪽 끝 정렬 (게이지와 안 겹치게)
		draw_string(font, Vector2(0, 34), "전투력 " + (NumFmt.cp(_cp_shown) if info.has("cp_val") else str(info.get("cp", ""))), HORIZONTAL_ALIGNMENT_RIGHT, w - 14, 22 if rolling else 20, Color(0.5, 1.0, 0.5) if rolling else Color(1, 0.95, 0.6))   # Modified: C-113 — NumFmt.cp
	else:
		draw_string(font, Vector2(w - 280, 34), "전투력 " + (NumFmt.cp(_cp_shown) if info.has("cp_val") else str(info.get("cp", ""))), HORIZONTAL_ALIGNMENT_LEFT, -1, 22 if rolling else 20, Color(0.5, 1.0, 0.5) if rolling else Color(1, 0.95, 0.6))   # Modified: 롤링 표시   # Modified: C-113 — NumFmt.cp

	if info.get("ended", false):   # Added: 엔딩 뒤 — 진행이 멈춘 전투 화면에 "마왕성 정복!" 띠 (반짝이는 금빛 + 빛 알갱이)
		var ey := size.y * 0.30
		var ep := 0.75 + 0.25 * sin(_t * 2.5)
		# Removed: draw_rect(Rect2(0, ey - 30, size.x, 60), Color(0.08, 0.04, 0.14, 0.72))
		_strip(ey - 30, 60, Color(0.08, 0.04, 0.14, 0.72), Color(1, 0.8, 0.3, ep))   # Modified: C-76
		# Removed: draw_rect(Rect2(0, ey - 30, size.x, 3), Color(1, 0.8, 0.3, ep))
		# Removed: draw_rect(Rect2(0, ey + 27, size.x, 3), Color(1, 0.8, 0.3, ep))
		var ef := get_theme_default_font()
		draw_string_outline(ef, Vector2(0, ey + 12), "마왕성 정복!", HORIZONTAL_ALIGNMENT_CENTER, size.x, 34, 6, Color(0.1, 0.05, 0.02))
		draw_string(ef, Vector2(0, ey + 12), "마왕성 정복!", HORIZONTAL_ALIGNMENT_CENTER, size.x, 34, Color(1, 0.85, 0.35).lightened(0.3 * ep))
		for ei in range(14):
			var ex := fmod(ei * 97.0 + _t * 40.0, size.x)
			var eyy := ey - 22 + fmod(ei * 37.0, 44.0)
			draw_circle(Vector2(ex, eyy), 2.0, Color(1, 0.95, 0.6, 0.5 + 0.5 * sin(_t * 5.0 + ei)))
	if _world_t > 0.0 and not in_contest():   # Added: 월드 이동 — 0.4초 암전 → 이름 카드 → 0.6초에 걸쳐 밝아짐
		var el := 2.2 - _world_t
		var dark := clampf(el / 0.4, 0.0, 1.0) * clampf(_world_t / 0.6, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.92 * dark))
		if _world_n == 0:   # Added: C-589 — 환생: 빛살과 솟는 알갱이 속 용사
			_draw_reborn(clampf((el - 0.2) / 0.3, 0.0, 1.0) * clampf(_world_t / 0.6, 0.0, 1.0))
		var ta := clampf((el - 0.3) / 0.3, 0.0, 1.0) * clampf(_world_t / 0.6, 0.0, 1.0)
		var parts := _world_txt.split("\n")
		draw_string(get_theme_default_font(), Vector2(0, size.y * 0.42), parts[0], HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, Color(1, 0.8, 0.3, ta))
		if parts.size() > 1:
			draw_string(get_theme_default_font(), Vector2(0, size.y * 0.42 + 50), parts[1], HORIZONTAL_ALIGNMENT_CENTER, size.x, 40, Color(1, 1, 1, ta))
		draw_rect(Rect2(size.x * 0.3, size.y * 0.42 + 66, size.x * 0.4 * ta, 3), Color(1, 0.8, 0.3, ta))
		# Removed: var cw := clampi(int(info.get("world", 1)), 1, Formulas.WORLDS)
		var cw := clampi(_world_n if _world_n > 0 else int(info.get("world", 1)), 1, Formulas.WORLDS)   # Modified: C-359 — 알림 중 월드가 바뀌면 이름과 몬스터가 어긋나던 것 / Added: 이 월드의 몬스터 3종(왼쪽→가운데) + 보스(오른쪽) 그림을 카드 아래에
		var cy := size.y * 0.42 + 84
		var cms := world_mons(cw)
		# Removed: for ci in range(cms.size()):
		for ci in range(cms.size() if _world_n > 0 else 0):   # Modified: C-589 — 환생에는 상관없는 몬스터를 안 세움
			var cmt := _tex("mon_%s_%d" % [cms[ci], cw])
			var cs := 3.0
			draw_texture_rect(cmt, Rect2(size.x * 0.5 - 150 + ci * 64, cy + 54 - cmt.get_height() * cs, -cmt.get_width() * cs, cmt.get_height() * cs), false, Color(1, 1, 1, ta))
		var cbt := _tex("boss_%d" % cw)
		# Modified: C-2 와 같은 좌표 오류(음수 폭은 그 자리에서 뒤집힘) — 폭만큼 더하던 것 뺌, 새 그림이 커서 4 → 3배
		if _world_n > 0: draw_texture_rect(cbt, Rect2(size.x * 0.5 + 60, cy + 54 - cbt.get_height() * 3.0, -cbt.get_width() * 3.0, cbt.get_height() * 3.0), false, Color(1, 1, 1, ta))
	_draw_win()   # Added: C-198


func _draw_reborn(a: float) -> void:   # Added: C-589 — 환생 알림 그림 (환생 창의 장면과 같은 구성)
	if a <= 0.0 or size.y < 600.0:   # 페이지를 열어 띠가 낮으면 글만
		return
	var foot := Vector2(size.x / 2.0, size.y * 0.42 + 330.0)
	UiTheme.rays(self, foot - Vector2(0, 120), size.x * 0.62, Color(1.0, 0.85, 0.4, 0.34 * a), _t)
	if a >= 1.0:   # 알갱이는 옅어지는 값을 안 받아 다 밝아진 동안만
		_aura(foot, 230.0, Color(1.0, 0.88, 0.5), 16, 1.6)
	draw_texture_rect(_tex("hero"), _hero_rect("hero", foot, 1.5), false, Color(1, 1, 1, a))


var _bar := StyleBoxFlat.new()   # Added: 둥근 막대


# Removed: func _hp_bar(r: Rect2, frac: float, col: Color) -> void:   # Added: 검은 테두리 + 어두운 바탕 + 채움 (픽셀 HP 막대)
func _round(r: Rect2, col: Color, rad: int) -> void:   # Added: C-280 — 모서리가 둥근 칸
	_bar.set_corner_radius_all(rad)
	_bar.bg_color = col
	draw_style_box(_bar, r)


func _hp_bar(r: Rect2, frac: float, col: Color, a := 1.0) -> void:   # Modified: C-280 — a: 옅어지는 정도 / Added: 검은 테두리 + 어두운 바탕 + 채움
	# Removed: draw_rect(r.grow(2), Color(0.03, 0.03, 0.08))
	# Removed: draw_rect(r, Color(0.22, 0.18, 0.22))
	# Removed: draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(frac, 0.0, 1.0), r.size.y)), col)
	# Removed: draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(frac, 0.0, 1.0), 2)), col.lightened(0.35))
	_bar.set_corner_radius_all(int(r.size.y))   # Modified: 그래픽 개편 — 네모 막대 → 둥근 막대
	for part in [[r.grow(2), Color(0.03, 0.03, 0.08, 0.9)], [r, Color(0.22, 0.18, 0.22)], [Rect2(r.position, Vector2(r.size.x * clampf(frac, 0.0, 1.0), r.size.y)), col]]:
		if part[0].size.x >= 1.0:
			# Removed: _bar.bg_color = part[1]
			_bar.bg_color = Color(part[1], part[1].a * a)   # Modified: C-280
			draw_style_box(_bar, part[0])
	if r.size.y >= 6.0 and r.size.x * frac >= 6.0:   # Added: C-427 — 채움 위쪽 광택
		_round(Rect2(r.position + Vector2(2, 1), Vector2(r.size.x * clampf(frac, 0.0, 1.0) - 4.0, r.size.y * 0.42)), Color(1, 1, 1, 0.3 * a), int(r.size.y))


func draw_ellipse_shadow(c: Vector2, rx: float) -> void:
	# Removed: draw_colored_polygon(PackedVector2Array([c + Vector2(-rx, 0), c + Vector2(-rx * 0.5, -5), c + Vector2(rx * 0.5, -5), c + Vector2(rx, 0), c + Vector2(rx * 0.5, 5), c + Vector2(-rx * 0.5, 5)]), Color(0, 0, 0, 0.3))
	_glow(c, rx * 1.5, Color(0, 0, 0, 0.6), 0.28)   # Modified: C-107 — 각진 육각형 그림자 → 부드러운 타원
