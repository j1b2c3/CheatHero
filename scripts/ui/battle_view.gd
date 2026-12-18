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
var _flash_t := 0.0   # Added: 강화 성공 번쩍임 남은 시간
var _flash_txt := ""
var _floats: Array = []   # [글, 남은 시간, 위치, 색, 크기]
var _last_g := -1
var _dmg_t := 0.0
var _boss_hp := 1.0
var _cache := {}
var _sparks: Array = []   # [위치, 속도, 남은 시간]
var _coins: Array = []   # Added: 처치 골드 동전 [위치, 속도, 나이] — 튀어 오른 뒤 상단 골드 칩 쪽으로 빨려 감
var _warn_t := 0.0   # Added: 보스 등장 경고 남은 시간
const BOSS_TIME := 30.0   # Added: 보스 제한 시간 게이지 (연출용, 수치 모델과 무관 — 시간이 다 되면 다시 30초)
var _boss_time := BOSS_TIME


func _init() -> void:
	custom_minimum_size = Vector2(0, 300)
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # Added: 픽셀 아트가 뭉개지지 않게


# Added: 강화 성공 연출 (화면 번쩍임 + 큰 글자 + 파편)
func flash(txt: String) -> void:
	_flash_t = 1.2
	_flash_txt = txt
	for k in range(24):
		_sparks.append([Vector2(size.x * 0.25, size.y * 0.6), Vector2(randf_range(-260, 260), randf_range(-320, -60)), 0.9])


# Added: 전투력 상승 알림 — 전투력 글자 옆에 초록 "▲ +n%" 가 떠오름
func cp_up(pct: float) -> void:
	_floats.append(["전투력 ▲ +%s%%" % (("%.1f" % pct) if pct < 100.0 else NumFmt.korean(pct)), 1.6, Vector2(size.x - 470, 70), Color(0.4, 1.0, 0.5), 20])   # Modified: 상세 버튼과 겹치지 않게 전투력 글자 왼쪽


# Added: 월드 개방 = 신규 등급 업데이트 느낌의 큰 배너 (4초)
func banner(txt: String) -> void:
	_banner_t = 4.0
	_banner_txt = txt
	_flash_t = 1.2
	for k in range(40):
		_sparks.append([Vector2(randf_range(0, size.x), size.y * 0.3), Vector2(randf_range(-80, 80), randf_range(-260, -40)), 1.2])


func update_state(d: Dictionary) -> void:
	var g: int = d["g"]
	if _last_g >= 0 and g > _last_g:
		_floats.append(["보스 처치!" if info.get("boss", false) else "처치", 1.2, Vector2(size.x * 0.7, size.y * 0.45), Color(1, 0.95, 0.4), 26])
		_boss_hp = 1.0
		for k in range(3 if _coins.size() < 40 else 0):   # Added: 골드 동전 드롭 (질주 중 과다 방지로 최대 40개)
			_coins.append([Vector2(size.x * 0.7, size.y * 0.6), Vector2(randf_range(-160, 160), randf_range(-260, -120)), 0.0])
		for k in range(10):   # Added: 처치 파편(픽셀 네모)
			_sparks.append([Vector2(size.x * 0.7, size.y * 0.55), Vector2(randf_range(-120, 120), randf_range(-200, -40)), 0.7])
	if d.get("boss", false) and not info.get("boss", false):   # Added: 보스 등장 순간 경고 (질주 중엔 생략)
		_boss_time = BOSS_TIME
		if not d.get("dash", false):
			_warn_t = 1.8
	_last_g = g
	info = d


func _process(dt: float) -> void:
	_t += dt
	_dmg_t += dt
	_flash_t = maxf(_flash_t - dt, 0.0)
	_banner_t = maxf(_banner_t - dt, 0.0)
	_warn_t = maxf(_warn_t - dt, 0.0)   # Added
	if info.get("boss", false):
		_boss_time -= dt
		if _boss_time <= 0.0:
			_boss_time = BOSS_TIME
	if _dmg_t >= (0.25 if info.get("dash", false) else 0.55):
		_dmg_t = 0.0
		var crit := randf() < 0.25
		_floats.append([info.get("dmg", "1") + ("!" if crit else ""), 0.9, Vector2(size.x * (0.62 + randf() * 0.16), size.y * (0.5 + randf() * 0.12)), Color(1, 0.8, 0.2) if crit else Color(1, 1, 1), 26 if crit else 18])
		if info.get("boss", false):
			_boss_hp = _boss_hp - 0.08 if not info.get("blocked", false) else 1.0
			if _boss_hp <= 0.02:
				_boss_hp = 1.0
	for sp in _sparks:
		sp[1].y += 500.0 * dt
		sp[0] += sp[1] * dt
		sp[2] -= dt
	_sparks = _sparks.filter(func(sp): return sp[2] > 0.0)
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
		_cache["_gold"] = load("res://assets/icons/cur_gold.png")
	return _cache["_gold"]


func _tex(name: String) -> Texture2D:   # Added: 픽셀 아트 PNG 캐시 로드
	if not _cache.has(name):
		_cache[name] = load("res://assets/pixel/%s.png" % name)
	return _cache[name]


func _draw() -> void:
	# Modified: 도형 그리기를 픽셀 아트 스프라이트(assets/pixel, tools/gen_pixel_art.py 로 생성)로 교체. 옛 도형 코드는 git 기록에 있음 (삭제됨)
	var w := size.x
	var h := size.y
	var wd: int = clampi(int(info.get("world", 1)), 1, 10)
	var dash: bool = info.get("dash", false)
	var ground := h - 64.0
	var k := clampf(h / 300.0, 1.0, 1.9)   # Added: 전투 화면이 커지면 캐릭터·몬스터·산도 같이 키움 (기준 높이 300)
	draw_texture_rect(_tex("sky_%d" % wd), Rect2(0, 0, w, ground), false)
	for layer in [["far", 4.0, 10.0], ["near", 4.0, 26.0]]:   # 시차 산: [이름, 배율, 속도]
		var tx := _tex("%s_%d" % [layer[0], wd])
		var tw: float = tx.get_width() * layer[1] * k
		var th: float = tx.get_height() * layer[1] * k
		var off := fmod(_t * layer[2] * (3.0 if dash else 1.0), tw)
		var x0 := -off
		while x0 < w:
			draw_texture_rect(tx, Rect2(x0, ground - th + 6, tw, th), false)
			x0 += tw
	var gt := _tex("ground_%d" % wd)
	var gx := -fmod(_t * (90.0 if dash else 30.0), 64.0)
	while gx < w:
		draw_texture_rect(gt, Rect2(gx, ground, 64, h - ground), false)
		gx += 64.0
	var bob := sin(_t * (14.0 if dash else 6.0)) * 3.0
	var blocked: bool = info.get("blocked", false)
	var lunge := 0.0 if blocked else maxf(0.0, sin(_t * 3.0)) * 22.0
	var hx := w * 0.27 + lunge
	var ht := _tex("hero_2" if int(_t * (8.0 if dash else 4.0)) % 2 == 1 else "hero")   # Modified: 걷기 2프레임
	draw_ellipse_shadow(Vector2(hx, ground + 8), 30.0 * k)
	var cos_: Dictionary = info.get("owned", {})   # Added: 상점 외형(코스튬·날개·탈것)을 용사에 덧그림 — 산 것이 눈에 보이게
	var lift := 22.0 * k if cos_.get("mount", false) else 0.0
	var hr := Rect2(hx - 40 * k, ground - 5.0 * k * ht.get_height() + 10 + bob - lift, 5.0 * k * ht.get_width(), 5.0 * k * ht.get_height())
	if cos_.get("wings", false):   # 날개: 등 뒤 양쪽, 퍼덕임
		var sh := hr.position + Vector2(hr.size.x * 0.35, hr.size.y * 0.35)
		var fl := sin(_t * 9.0) * 10.0 * k
		for d in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([sh, sh + Vector2(d * 46 * k - 30 * k, -40 * k - fl), sh + Vector2(d * 30 * k - 34 * k, -6 * k), sh + Vector2(d * 20 * k - 24 * k, 18 * k)]), Color(0.92, 0.96, 1.0, 0.9))
	if cos_.get("mount", false):   # 탈것: 갈색 늑대 몸통·머리·다리
		var my := ground - 26.0 * k + bob * 0.5
		var leg := absf(sin(_t * (14.0 if dash else 7.0))) * 6.0 * k
		draw_rect(Rect2(hx - 46 * k, my - 18 * k, 88 * k, 22 * k), Color(0.55, 0.36, 0.2))
		draw_rect(Rect2(hx + 34 * k, my - 34 * k, 26 * k, 22 * k), Color(0.55, 0.36, 0.2))
		draw_rect(Rect2(hx + 50 * k, my - 28 * k, 6 * k, 6 * k), Color(0.1, 0.1, 0.1))
		for lx in [-40.0, -22.0, 16.0, 32.0]:
			draw_rect(Rect2(hx + lx * k, my + 2 * k, 8 * k, 22 * k - (leg if int(lx) % 2 == 0 else 0.0)), Color(0.45, 0.28, 0.15))
	draw_texture_rect(ht, hr, false)   # Modified: 배율 k 적용, 탈것이면 올라탐
	if cos_.get("costume", false):   # 코스튬: 금빛 왕관
		var cx := hr.position.x + hr.size.x * 0.25
		var cy := hr.position.y - 10 * k
		draw_rect(Rect2(cx, cy + 6 * k, 30 * k, 8 * k), Color(1.0, 0.8, 0.2))
		for px in [0.0, 11.0, 22.0]:
			draw_rect(Rect2(cx + px * k, cy, 8 * k, 8 * k), Color(1.0, 0.8, 0.2))
		draw_rect(Rect2(cx + 12 * k, cy + 8 * k, 6 * k, 4 * k), Color(0.9, 0.2, 0.3))
	var boss: bool = info.get("boss", false)
	if boss:
		var bt := _tex("boss_%d" % wd)
		var bx := w * 0.74
		var bw := 7.0 * k * bt.get_width()
		var bh := 7.0 * k * bt.get_height()
		draw_ellipse_shadow(Vector2(bx, ground + 8), 56.0 * k)
		draw_texture_rect(bt, Rect2(bx + bw / 2.0, ground - bh + 10 - bob, -bw, bh), false)   # 음수 너비 = 좌우 반전 (용사를 바라봄)
		draw_rect(Rect2(bx - 60 * k, ground - bh - 10, 120 * k, 8), Color(0.2, 0.2, 0.2))
		draw_rect(Rect2(bx - 60 * k, ground - bh - 10, 120 * k * _boss_hp, 8), Color(0.9, 0.2, 0.2))
		draw_rect(Rect2(bx - 60 * k, ground - bh + 1, 120 * k * _boss_time / BOSS_TIME, 4), Color(1.0, 0.8, 0.2))   # Added: 제한 시간 게이지
		draw_string(ThemeDB.fallback_font, Vector2(bx - 60 * k, ground - bh - 16), "%s  %d초" % [info.get("boss_name", "보스"), ceili(_boss_time)], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)   # Added: 보스 이름·남은 시간
	else:
		var shapes := ["slime", "bat", "goblin", "mush"]
		for i in range(3):
			var mt := _tex("mon_%s_%d" % [shapes[(wd + i) % 4], wd])
			var mx := w * (0.55 + 0.13 * i)   # Modified: 확대 후 겹침 방지로 간격 확대
			var mw := 4.0 * k * mt.get_width()
			var mh := 4.0 * k * mt.get_height()
			var j := absf(sin(_t * 4.0 + i * 1.7)) * 6.0
			var fly := 30.0 * k if shapes[(wd + i) % 4] == "bat" else 0.0
			draw_ellipse_shadow(Vector2(mx, ground + 8), 22.0 * k)
			draw_texture_rect(mt, Rect2(mx + mw / 2.0, ground - mh + 10 - j - fly, -mw, mh), false)
			draw_rect(Rect2(mx - 18 * k, ground - mh - 8 - fly, 36 * k, 5), Color(0.2, 0.2, 0.2))
			draw_rect(Rect2(mx - 18 * k, ground - mh - 8 - fly, 36 * k * (1.0 - fmod(_t * 0.7 + i * 0.3, 1.0)), 5), Color(0.9, 0.25, 0.25))
	var ct := _gold_icon()
	for c in _coins:   # Added: 골드 동전
		draw_texture_rect(ct, Rect2(c[0] - Vector2(10, 10), Vector2(20, 20)), false)
	for sp in _sparks:
		draw_rect(Rect2(sp[0], Vector2(8, 8)), Color(1, 0.85, 0.3, clampf(sp[2] * 2.0, 0.0, 1.0)))
	var font := ThemeDB.fallback_font
	if blocked:
		draw_string(font, Vector2(0, ground - 150), "보스에 막힘 — 반복 사냥 중", HORIZONTAL_ALIGNMENT_CENTER, w, 26, Color(1, 0.4, 0.4))   # Modified: 장르 표기 '반복 사냥'
	for f in _floats:
		var p: Vector2 = f[2]
		var c: Color = f[3]
		c.a = clampf(f[1] * 2.0, 0.0, 1.0)
		draw_string(font, Vector2(p.x, p.y - (1.2 - f[1]) * 34.0), f[0], HORIZONTAL_ALIGNMENT_LEFT, -1, f[4], c)
	if _flash_t > 0.0:
		var fa := clampf(_flash_t, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.9, 0.4, 0.28 * fa))
		draw_string(font, Vector2(120, size.y * 0.42), _flash_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1, 1, 0.5, fa))   # Modified: x 14 → 120 (왼쪽 빠른 아이콘 열을 피함)
	if _warn_t > 0.0:   # Added: 보스 등장 경고 띠 (깜빡임)
		var wa := clampf(_warn_t, 0.0, 1.0) * (0.6 + 0.4 * absf(sin(_t * 12.0)))
		var wy := size.y * 0.3
		draw_rect(Rect2(0, wy, w, 64), Color(0.5, 0.0, 0.0, 0.75 * wa))
		draw_string(font, Vector2(0, wy + 26), "! WARNING !", HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(1, 0.85, 0.3, wa))
		draw_string(font, Vector2(0, wy + 54), "보스 등장: " + str(info.get("boss_name", "")), HORIZONTAL_ALIGNMENT_CENTER, w, 26, Color(1, 1, 1, wa))
	if _banner_t > 0.0:
		var ba := clampf(_banner_t, 0.0, 1.0)
		var bh := 90.0
		var by := size.y * 0.5 - bh / 2.0
		draw_rect(Rect2(0, by, w, bh), Color(0.1, 0.05, 0.25, 0.85 * ba))
		draw_rect(Rect2(0, by, w, 4), Color(1, 0.85, 0.3, ba))
		draw_rect(Rect2(0, by + bh - 4, w, 4), Color(1, 0.85, 0.3, ba))
		draw_string(font, Vector2(0, by + 36), "NEW  UPDATE", HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(1, 0.85, 0.3, ba))
		draw_string(font, Vector2(0, by + 72), _banner_txt, HORIZONTAL_ALIGNMENT_CENTER, w, 30, Color(1, 1, 1, ba))
	# 상단 겹침 글: 스테이지 · 월드 이름 · 진행 막대 · 전투력
	draw_string(font, Vector2(14, 34), str(info.get("stage", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)
	draw_string(font, Vector2(14, 58), str(info.get("world_name", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.9))
	var bw := minf(w * 0.4, 420.0)
	var bx0 := w * 0.5 - bw / 2.0
	draw_rect(Rect2(bx0, 12, bw, 16), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(bx0, 12, bw * float(info.get("progress", 0.0)), 16), Color(1.0, 0.75, 0.2) if boss else Color(0.4, 0.8, 1.0))
	# Added: 마왕성까지의 전체 진행도 (월드 10칸 눈금)
	var cf: float = float(info.get("castle", 0.0))
	draw_rect(Rect2(bx0, 32, bw, 8), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(bx0, 32, bw * cf, 8), Color(0.85, 0.3, 0.9))
	for wi in range(1, 10):
		draw_rect(Rect2(bx0 + bw * wi / 10.0, 32, 1, 8), Color(1, 1, 1, 0.45))
	draw_string(ThemeDB.fallback_font, Vector2(bx0 + bw + 6, 40), "마왕성 %.1f%%" % (cf * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.7, 1.0))
	draw_string(font, Vector2(bx0 + 4, 26), ("보스 " if boss else "보스까지 ") + "%d%%" % int(float(info.get("progress", 0.0)) * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	draw_string(font, Vector2(w - 280, 34), "전투력 " + str(info.get("cp", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 0.95, 0.6))


func draw_ellipse_shadow(c: Vector2, rx: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-rx, 0), c + Vector2(-rx * 0.5, -5), c + Vector2(rx * 0.5, -5), c + Vector2(rx, 0), c + Vector2(rx * 0.5, 5), c + Vector2(-rx * 0.5, 5)]), Color(0, 0, 0, 0.3))
