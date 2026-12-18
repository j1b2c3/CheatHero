# Added: 임시 도형 전투 화면 — 용사(파랑)와 몬스터(빨강, 보스는 금색 큰 몸)가 마주 보고, 스테이지를 깰 때 처치 글자가 떠오름. 그림이 들어오면 이 노드만 교체.
class_name BattleView
extends Control

var is_boss := false
var blocked := false
var dash := false
var _t := 0.0
var _floats: Array = []   # [글, 남은 시간, 위치]
var _last_g := -1


func _init() -> void:
	custom_minimum_size = Vector2(0, 110)


func update_state(g: int, boss: bool, blocked_: bool, dash_: bool) -> void:
	if _last_g >= 0 and g > _last_g:
		_floats.append(["보스 처치!" if is_boss else "처치", 1.0, Vector2(size.x * 0.72, 40.0)])
	_last_g = g
	is_boss = boss
	blocked = blocked_
	dash = dash_


func _process(dt: float) -> void:
	_t += dt
	for f in _floats:
		f[1] -= dt
	_floats = _floats.filter(func(f): return f[1] > 0.0)
	queue_redraw()


func _draw() -> void:
	var ground := size.y - 14.0
	draw_rect(Rect2(0, ground, size.x, 4), Color(0.35, 0.3, 0.25))
	var bob := sin(_t * (14.0 if dash else 6.0)) * 4.0
	var hx := size.x * 0.28 + (sin(_t * 2.0) * 18.0 if not blocked else 0.0)
	draw_rect(Rect2(hx - 14, ground - 46 + bob, 28, 46), Color(0.3, 0.55, 0.95))   # 용사 몸
	draw_circle(Vector2(hx, ground - 56 + bob), 11.0, Color(0.95, 0.8, 0.65))      # 머리
	draw_rect(Rect2(hx + 14, ground - 40 + bob, 26, 5), Color(0.85, 0.85, 0.9))    # 칼
	var mx := size.x * 0.72
	var mh := 72.0 if is_boss else 40.0
	var mw := 58.0 if is_boss else 34.0
	var col := Color(0.95, 0.75, 0.2) if is_boss else Color(0.85, 0.25, 0.25)
	draw_rect(Rect2(mx - mw / 2.0, ground - mh - bob * 0.5, mw, mh), col)
	draw_circle(Vector2(mx - mw * 0.2, ground - mh * 0.7 - bob * 0.5), 3.0, Color.BLACK)
	draw_circle(Vector2(mx + mw * 0.2, ground - mh * 0.7 - bob * 0.5), 3.0, Color.BLACK)
	if blocked:
		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 40, 22), "막힘!", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 0.4, 0.4))
	for f in _floats:
		var p: Vector2 = f[2]
		draw_string(ThemeDB.fallback_font, Vector2(p.x, p.y - (1.0 - f[1]) * 30.0), f[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 0.9, 0.3, clampf(f[1] * 2.0, 0.0, 1.0)))
