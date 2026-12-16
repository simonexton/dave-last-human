class_name DaveButton
extends Button

var _motion: Tween


static func make(title: String, style: StringName, dimensions: Vector2, callback: Callable) -> DaveButton:
	var button: DaveButton = DaveButton.new()
	button.text = title
	button.theme_type_variation = style
	button.custom_minimum_size = dimensions
	button.pressed.connect(callback)
	return button


func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_animate)
	mouse_exited.connect(_animate)
	button_down.connect(_animate.bind(true))
	button_up.connect(_animate)
	focus_entered.connect(_animate)
	focus_exited.connect(_animate)
	visibility_changed.connect(_reset)


func _reset() -> void:
	if _motion:
		_motion.kill()
	scale = Vector2.ONE


func _animate(down: bool = false) -> void:
	if not is_visible_in_tree() or Preferences.values["reduced"] or theme_type_variation == &"Choice":
		_reset()
		return
	if _motion:
		_motion.kill()
	var hot: bool = is_hovered() or has_focus()
	pivot_offset = Vector2(size.x * 0.5, size.y)
	_motion = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_motion.tween_property(self, "scale", Vector2.ONE * (0.97 if down else (1.03 if hot else 1.0)), 0.10)
