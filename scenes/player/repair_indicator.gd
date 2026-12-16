class_name RepairIndicator
extends Control

var motion: bool = true
var _fraction: float = -1.0
var _count: int = 0
var _pulse: Tween
var _finishing: bool = false
var _pop: float = 0.0:
	set(value):
		_pop = value
		queue_redraw()


func update_progress(fraction: float, count: int) -> void:
	if _finishing and fraction < 0.0:
		return
	var turn: bool = count > 0 and count == _count and fraction > _fraction
	_fraction = fraction
	_count = count
	if turn:
		_bump()
	queue_redraw()


func finish(turns: int) -> void:
	update_progress(1.0, turns)
	_finishing = true
	await get_tree().create_timer(0.23, false).timeout
	_finishing = false
	if _fraction == 1.0:
		update_progress(-1.0, 0)


func _bump() -> void:
	if not motion:
		return
	if _pulse:
		_pulse.kill()
	_pulse = create_tween()
	_pulse.tween_property(self, "_pop", 1.0, 0.075)
	_pulse.tween_property(self, "_pop", 0.0, 0.12)


func _draw() -> void:
	var ink: Color = Color("183e3b")
	var gold: Color = Color("e9b94f")
	draw_circle(Vector2.ZERO, 5, ink, true, -1, true)
	draw_circle(Vector2.ZERO, 3.5, Color("fff8e9"), true, -1, true)
	if _fraction < 0.0:
		return
	if _count == 0:
		draw_arc(Vector2.ZERO, 19, 0, TAU, 64, ink, 7, true)
		if _fraction > 0.0:
			draw_arc(Vector2.ZERO, 19, -PI / 2, TAU * _fraction - PI / 2, 64, gold, 4, true)
		return
	var filled: int = roundi(_fraction * _count)
	for i: int in range(_count):
		var centre: Vector2 = Vector2((i - (_count - 1) * 0.5) * 21.0, 26)
		var radius: float = 7 + (2.0 * _pop if i == filled - 1 else 0.0)
		draw_circle(centre, radius, ink, true, -1, true)
		var done: bool = i < filled
		draw_circle(centre, radius - 2, gold if done else Color("fff8e9"), done, -1.0 if done else 1.5, true)
