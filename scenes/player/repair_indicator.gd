extends Control

var _fraction: float = 0.0
var _count: int = 0


func update_progress(fraction: float, count: int) -> void:
	visible = fraction >= 0.0
	_fraction = fraction
	_count = count
	queue_redraw()


func _draw() -> void:
	var ink: Color = Color(0.12, 0.09, 0.05, 0.78)
	var cream: Color = Color(1.0, 0.91, 0.65)
	if _count == 0:
		draw_rect(Rect2(0, 0, 104, 7), ink)
		draw_rect(Rect2(2, 2, 100 * _fraction, 3), cream)
		return
	for i: int in range(_count):
		var centre: Vector2 = Vector2(52.0 + (i - (_count - 1) * 0.5) * 14.0, 4.0)
		draw_circle(centre, 5.0, ink, true, -1, true)
		var filled: bool = i < roundi(_fraction * _count)
		draw_circle(centre, 3.2, cream, filled, -1.0 if filled else 1.0, true)
