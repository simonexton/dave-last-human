class_name ToolSlot
extends Control

var _tile: Panel = Panel.new()
var _icon: TextureRect = TextureRect.new()
var _mark: Panel = Panel.new()
var _animation: Tween
var _pulse: Tween


func setup(icon: Texture2D, key: String, width: float) -> void:
	custom_minimum_size = Vector2.ONE * width
	add_child(_tile)
	_tile.size = custom_minimum_size
	_tile.pivot_offset = _tile.size * 0.5
	_tile.theme_type_variation = &"Tile"
	_tile.add_child(_icon)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.texture = icon
	_icon.size = _tile.size * 0.71
	_icon.position = (_tile.size - _icon.size) * 0.5
	_icon.pivot_offset = _icon.size * 0.5
	var badge: Label = Label.new()
	badge.theme_type_variation = &"Badge"
	badge.text = key
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.custom_minimum_size = Vector2(24, 24)
	badge.position = Vector2(-4, -4)
	_tile.add_child(badge)
	_tile.add_child(_mark)
	_mark.theme_type_variation = &"Chosen"
	_mark.size = Vector2(22, 7)
	_mark.position = Vector2(width * 0.5 - 11, width + 4)
	_mark.hide()


func set_icon(icon: Texture2D) -> void:
	_icon.texture = icon


func highlight(selected: bool, duration: float) -> void:
	if _animation:
		_animation.kill()
	if _pulse:
		_pulse.kill()
	_icon.scale = Vector2.ONE
	_tile.self_modulate = Color.WHITE
	_tile.theme_type_variation = &"Chosen" if selected else &"Tile"
	_mark.visible = selected
	_animation = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_animation.tween_property(_tile, "position:y", -8.0 if selected else 0.0, duration)
	_animation.tween_property(_tile, "scale", Vector2.ONE * (1.08 if selected else 1.0), duration)


func hint(motion: bool) -> void:
	if _pulse:
		_pulse.kill()
	_pulse = create_tween().set_trans(Tween.TRANS_SINE)
	for i: int in range(2 if motion else 1):
		_pulse.tween_property(_tile, "self_modulate", Color("ffbf68"), 0.18)
		_pulse.parallel().tween_property(_icon, "scale", Vector2.ONE * (1.17 if motion else 1.0), 0.18)
		_pulse.tween_property(_tile, "self_modulate", Color.WHITE, 0.23)
		_pulse.parallel().tween_property(_icon, "scale", Vector2.ONE, 0.23)
