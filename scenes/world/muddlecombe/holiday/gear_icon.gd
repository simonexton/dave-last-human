extends Control

var key: String


func _init(item: String) -> void:
	key = item
	custom_minimum_size = Vector2(72,52)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var timber: Color = Color("825237")
	var cream: Color = Color("fdf0cc")
	if key=="tent":
		draw_colored_polygon(PackedVector2Array([Vector2(5,43),Vector2(23,9),Vector2(52,6),Vector2(69,38),Vector2(41,43)]),Color("dc9f42"))
		draw_colored_polygon(PackedVector2Array([Vector2(5,43),Vector2(23,9),Vector2(41,43)]),Color("a96432"))
		draw_colored_polygon(PackedVector2Array([Vector2(14,43),Vector2(23,18),Vector2(32,43)]),Color("294943"))
		return
	var chair: bool = key=="chair"
	for x: int in [13,24]:
		draw_line(Vector2(x,46),Vector2(x+30,10 if not chair else 27),timber,4,true)
		draw_line(Vector2(x+30,46),Vector2(x,5 if chair else 10),timber,4,true)
	if chair:
		for i: int in 9:
			draw_line(Vector2(14+i*3,7),Vector2(33+i*3,30),cream if i%2 else Color("b54b39"),3.5,true)
	else:
		draw_rect(Rect2(6,7,58,10),timber)
		draw_rect(Rect2(6,5,58,8),Color("d6b271"))
