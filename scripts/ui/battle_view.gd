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
var _floats: Array = []   # [글, 남은 시간, 위치, 색, 크기]
var _last_g := -1
var _dmg_t := 0.0
var _boss_hp := 1.0


func _init() -> void:
	custom_minimum_size = Vector2(0, 300)
	clip_contents = true


func update_state(d: Dictionary) -> void:
	var g: int = d["g"]
	if _last_g >= 0 and g > _last_g:
		_floats.append(["보스 처치!" if info.get("boss", false) else "처치", 1.2, Vector2(size.x * 0.7, size.y * 0.45), Color(1, 0.95, 0.4), 26])
		_boss_hp = 1.0
	_last_g = g
	info = d


func _process(dt: float) -> void:
	_t += dt
	_dmg_t += dt
	if _dmg_t >= (0.25 if info.get("dash", false) else 0.55):
		_dmg_t = 0.0
		var crit := randf() < 0.25
		_floats.append([info.get("dmg", "1") + ("!" if crit else ""), 0.9, Vector2(size.x * (0.62 + randf() * 0.16), size.y * (0.5 + randf() * 0.12)), Color(1, 0.8, 0.2) if crit else Color(1, 1, 1), 26 if crit else 18])
		if info.get("boss", false):
			_boss_hp = _boss_hp - 0.08 if not info.get("blocked", false) else 1.0
			if _boss_hp <= 0.02:
				_boss_hp = 1.0
	for f in _floats:
		f[1] -= dt
	_floats = _floats.filter(func(f): return f[1] > 0.0)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var world: int = clampi(int(info.get("world", 1)) - 1, 0, 9)
	var top_c: Color = SKY[world][0]
	var bot_c: Color = SKY[world][1]
	var ground := h - 46.0
	var strips := 24
	for i in range(strips):   # 하늘 그라데이션
		draw_rect(Rect2(0, ground * i / strips, w, ground / strips + 1), top_c.lerp(bot_c, float(i) / strips))
	draw_circle(Vector2(w * 0.85, 60), 26.0, Color(1, 1, 0.85, 0.85))   # 해/달
	for layer in range(2):   # 시차 언덕 (왼쪽으로 흘러감)
		var speed := (30.0 if info.get("dash", false) else 12.0) * (layer + 1)
		var off := fmod(_t * speed, 400.0)
		var col := bot_c.darkened(0.25 + 0.2 * layer)
		for k in range(-1, int(w / 400.0) + 2):
			var cx := k * 400.0 - off + 200.0
			var pts := PackedVector2Array([Vector2(cx - 220, ground), Vector2(cx - 80, ground - 50 - 25 * layer), Vector2(cx + 80, ground - 70 + 10 * layer), Vector2(cx + 220, ground)])
			draw_colored_polygon(pts, col)
	draw_rect(Rect2(0, ground, w, h - ground), Color(0.3, 0.55, 0.25).darkened(0.1 * world / 3.0))   # 땅
	draw_rect(Rect2(0, ground, w, 5), Color(0.45, 0.75, 0.3))
	var bob := sin(_t * (14.0 if info.get("dash", false) else 6.0)) * 4.0
	# 용사: 그림자·망토·몸·머리·칼(휘두름)
	var hx := w * 0.27
	var blocked: bool = info.get("blocked", false)
	var lunge := 0.0 if blocked else maxf(0.0, sin(_t * 3.0)) * 22.0
	draw_ellipse_shadow(Vector2(hx, ground + 6), 26.0)
	draw_colored_polygon(PackedVector2Array([Vector2(hx - 12, ground - 70 + bob), Vector2(hx - 38 - sin(_t * 5.0) * 6.0, ground - 20), Vector2(hx - 6, ground - 24)]), Color(0.8, 0.15, 0.2))
	draw_rect(Rect2(hx - 14 + lunge * 0.3, ground - 52 + bob, 28, 46), Color(0.3, 0.55, 0.95))
	draw_circle(Vector2(hx + lunge * 0.3, ground - 64 + bob), 12.0, Color(0.95, 0.8, 0.65))
	draw_rect(Rect2(hx - 13 + lunge * 0.3, ground - 78 + bob, 26, 8), Color(0.45, 0.25, 0.1))   # 머리카락
	var swing := sin(_t * 8.0) * 0.9 if not blocked else 0.3
	var sword_from := Vector2(hx + 12 + lunge * 0.3, ground - 40 + bob)
	draw_line(sword_from, sword_from + Vector2(cos(-0.6 + swing), sin(-0.6 + swing)) * 42.0, Color(0.9, 0.92, 1.0), 5.0)
	# 몬스터
	var boss: bool = info.get("boss", false)
	if boss:
		var bx := w * 0.74
		draw_ellipse_shadow(Vector2(bx, ground + 6), 50.0)
		draw_rect(Rect2(bx - 44, ground - 110 - bob * 0.4, 88, 110), Color(0.9, 0.7, 0.15))
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 36, ground - 110 - bob * 0.4), Vector2(bx - 26, ground - 134 - bob * 0.4), Vector2(bx - 8, ground - 114 - bob * 0.4), Vector2(bx, ground - 138 - bob * 0.4), Vector2(bx + 8, ground - 114 - bob * 0.4), Vector2(bx + 26, ground - 134 - bob * 0.4), Vector2(bx + 36, ground - 110 - bob * 0.4)]), Color(1, 0.9, 0.3))   # 왕관
		draw_circle(Vector2(bx - 14, ground - 75 - bob * 0.4), 6.0, Color.BLACK)
		draw_circle(Vector2(bx + 14, ground - 75 - bob * 0.4), 6.0, Color.BLACK)
		draw_rect(Rect2(bx - 44, ground - 150, 88, 8), Color(0.2, 0.2, 0.2))
		draw_rect(Rect2(bx - 44, ground - 150, 88 * _boss_hp, 8), Color(0.9, 0.2, 0.2))
	else:
		for i in range(3):
			var mx := w * (0.58 + 0.11 * i)
			var j := sin(_t * 4.0 + i * 1.7) * 3.0
			draw_ellipse_shadow(Vector2(mx, ground + 6), 20.0)
			draw_circle(Vector2(mx, ground - 16 - absf(j)), 20.0, Color(0.35, 0.8, 0.4).lerp(Color(0.8, 0.3, 0.3), 0.3 * i))   # 슬라임형
			draw_circle(Vector2(mx - 7, ground - 20 - absf(j)), 3.0, Color.BLACK)
			draw_circle(Vector2(mx + 7, ground - 20 - absf(j)), 3.0, Color.BLACK)
			draw_rect(Rect2(mx - 18, ground - 50, 36, 5), Color(0.2, 0.2, 0.2))
			draw_rect(Rect2(mx - 18, ground - 50, 36 * (1.0 - fmod(_t * 0.7 + i * 0.3, 1.0)), 5), Color(0.9, 0.25, 0.25))
	var font := ThemeDB.fallback_font
	if blocked:
		draw_string(font, Vector2(w * 0.5 - 30, ground - 150), "막힘!", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1, 0.4, 0.4))
	for f in _floats:
		var p: Vector2 = f[2]
		var c: Color = f[3]
		c.a = clampf(f[1] * 2.0, 0.0, 1.0)
		draw_string(font, Vector2(p.x, p.y - (1.2 - f[1]) * 34.0), f[0], HORIZONTAL_ALIGNMENT_LEFT, -1, f[4], c)
	# 상단 겹침 글: 스테이지 · 월드 이름 · 진행 막대 · 전투력
	draw_string(font, Vector2(14, 34), str(info.get("stage", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)
	draw_string(font, Vector2(14, 58), str(info.get("world_name", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.9))
	var bw := minf(w * 0.4, 420.0)
	var bx0 := w * 0.5 - bw / 2.0
	draw_rect(Rect2(bx0, 12, bw, 16), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(bx0, 12, bw * float(info.get("progress", 0.0)), 16), Color(1.0, 0.75, 0.2) if boss else Color(0.4, 0.8, 1.0))
	draw_string(font, Vector2(bx0 + 4, 26), ("보스 " if boss else "보스까지 ") + "%d%%" % int(float(info.get("progress", 0.0)) * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	draw_string(font, Vector2(w - 280, 34), "전투력 " + str(info.get("cp", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 0.95, 0.6))


func draw_ellipse_shadow(c: Vector2, rx: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-rx, 0), c + Vector2(-rx * 0.5, -5), c + Vector2(rx * 0.5, -5), c + Vector2(rx, 0), c + Vector2(rx * 0.5, 5), c + Vector2(-rx * 0.5, 5)]), Color(0, 0, 0, 0.3))
