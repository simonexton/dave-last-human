extends CanvasLayer

var tag: Label = Label.new()
var text: Label = Label.new()
var pencil: Control = Control.new()
var motion: Tween


func _ready() -> void:
	layer = 18
	process_mode = PROCESS_MODE_ALWAYS
	for item: Label in [tag,text]:
		add_child(item)
		var paper: StyleBoxFlat = StyleBoxFlat.new()
		paper.bg_color = Color("174441ed")
		paper.set_corner_radius_all(13)
		paper.set_content_margin_all(12)
		item.add_theme_stylebox_override("normal",paper)
		item.add_theme_color_override("font_color",Color("fff4d4"))
		item.add_theme_font_size_override("font_size",17)
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.hide()
	tag.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT,Control.PRESET_MODE_MINSIZE,16)
	tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tag.text = "TEST ADVENTURE"
	text.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT,Control.PRESET_MODE_MINSIZE,24)
	text.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	text.grow_vertical = Control.GROW_DIRECTION_BEGIN
	text.add_child(pencil)
	pencil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pencil.draw.connect(_draw_pencil)


func _draw_pencil() -> void:
	pencil.draw_line(Vector2(14,31),Vector2(28,15),Color("efb549"),6,true)
	pencil.draw_line(Vector2(12,34),Vector2(15,30),Color("ffedc5"),3,true)
	pencil.draw_line(Vector2(26,18),Vector2(29,14),Color("d97853"),6,true)


func show_notice(line: String, failure: bool = false) -> void:
	if motion:
		motion.kill()
	text.text = "       "+line
	text.reset_size()
	text.show()
	motion = create_tween()
	if not Preferences.values["reduced"]:
		for n: int in 3:
			motion.tween_property(pencil,"position:x",5.0,0.14)
			motion.tween_property(pencil,"position:x",0.0,0.14)
	motion.tween_interval(6.0 if failure else 1.5)
	motion.tween_callback(text.hide)
