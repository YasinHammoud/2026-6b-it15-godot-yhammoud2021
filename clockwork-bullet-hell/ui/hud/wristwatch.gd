class_name Wristwatch
extends Control
## HUD health bar: a wristwatch whose 12 hour ticks are HP pips.
## Pip 1 sits at one o'clock, pip 12 at twelve; the hour hand points at current HP.

@export var radius: float = 24.0
@export var case_color: Color = Color("8a5f2a")
@export var bezel_color: Color = Color("d1a24a")
@export var face_color: Color = Color("efe3c4")
@export var lit_color: Color = Color("d9632b")
@export var dim_color: Color = Color("bfae8a")
@export var hand_color: Color = Color("2a1d12")

var _hp: int = 12
var _max_hp: int = 12


func bind(health: Health) -> void:
	health.changed.connect(_on_health_changed)
	_on_health_changed(health.hp, health.max_hp)


func _process(_delta: float) -> void:
	queue_redraw()  # the second hand keeps ticking


func _on_health_changed(hp: int, max_hp: int) -> void:
	_hp = hp
	_max_hp = maxi(max_hp, 1)
	queue_redraw()


func _draw() -> void:
	var c: Vector2 = size / 2.0
	draw_rect(Rect2(c.x - 9.0, 0.0, 18.0, size.y), Color("4a3018"))  # strap
	draw_circle(c, radius + 4.0, case_color)
	draw_circle(c, radius + 2.0, bezel_color)
	draw_circle(c, radius, face_color)
	for i in _max_hp:
		var dir := Vector2.UP.rotated(TAU * (i + 1) / _max_hp)
		var lit: bool = i < _hp
		var inner: float = radius - (8.0 if lit else 5.0)
		draw_line(c + dir * inner, c + dir * (radius - 2.0), lit_color if lit else dim_color, 3.0)
	var hour := Vector2.UP.rotated(TAU * _hp / _max_hp)
	draw_line(c, c + hour * (radius - 10.0), hand_color, 2.0)
	var seconds: float = floorf(Time.get_ticks_msec() / 1000.0)
	draw_line(c, c + Vector2.UP.rotated(TAU * seconds / 60.0) * (radius - 4.0), lit_color, 1.0)
	draw_circle(c, 2.0, hand_color)
