class_name ControlsHint
extends Control

signal toggled

@onready var guide: PanelContainer = $Guide
@onready var help: PanelContainer = $Help
var _fade: Tween
var _used: bool = false
var _started: bool = false
var _quiet: bool = false


static func binding(action: StringName) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key: InputEventKey = event as InputEventKey
			var code: Key = key.physical_keycode if key.physical_keycode else key.keycode
			return "Esc" if code == KEY_ESCAPE else OS.get_keycode_string(code)
		if event is InputEventMouseButton:
			var button: InputEventMouseButton = event as InputEventMouseButton
			if button.button_index == MOUSE_BUTTON_LEFT:
				return "Left click"
			if button.button_index == MOUSE_BUTTON_RIGHT:
				return "Right click"
			if button.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
				return "Scroll"
			return button.as_text()
	return ""


static func label(value: String, cap: bool = false) -> Label:
	var item: Label = Label.new()
	item.text = value
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if cap:
		item.theme_type_variation = &"Keycap"
	return item


func _row(parent: Container, key: String, description: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	parent.add_child(row)
	var keys: HBoxContainer = HBoxContainer.new()
	row.add_child(keys)
	if parent is VBoxContainer:
		keys.custom_minimum_size.x = 106
		keys.alignment = BoxContainer.ALIGNMENT_END
	if key == "Scroll":
		var mouse: TextureRect = TextureRect.new()
		mouse.texture = preload("res://assets/ui/icons/controls/mouse_scroll.svg")
		mouse.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mouse.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mouse.custom_minimum_size = Vector2(21, 24)
		keys.add_child(mouse)
	keys.add_child(label(key, true))
	row.add_child(label(description))


func _ready() -> void:
	var strip: HBoxContainer = $Guide/Strip
	var list: VBoxContainer = $Help/List
	var selection: String = binding(&"tool_slot_1") + "–" + binding(&"tool_slot_4")
	var movement: String = ""
	for action: StringName in [&"move_forward", &"move_left", &"move_back", &"move_right"]:
		movement += binding(action)
	_row(list, movement, "Move")
	_row(list, "Mouse", "Look")
	_row(list, "+ / −", "Camera in / out")
	_row(list, binding(&"sprint"), "Sprint")
	_row(list, binding(&"jump"), "Jump")
	_row(list, binding(&"primary_interact"), "Interact / Use tool")
	_row(list, binding(&"exit_repair"), "Exit repair")
	_row(list, binding(&"interact"), "Alternative interact")
	for group: Container in [strip, list]:
		_row(group, selection, "Select tool")
		_row(group, binding(&"next_tool"), "Cycle tools")
		_row(group, binding(&"unequip_tool"), "Put away")
	_row(list, binding(&"release_mouse"), "Exit repair / Pause")
	_row(list, binding(&"toggle_controls"), "Controls")
	await get_tree().create_timer(0.65, false).timeout
	_started = true
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_controls"):
		help.visible = not help.visible
		toggled.emit()
		_refresh()
		get_viewport().set_input_as_handled()


func demonstrated() -> void:
	_used = true
	_refresh()


func set_quiet(value: bool) -> void:
	_quiet = value
	_refresh()


func _refresh() -> void:
	if _fade:
		_fade.kill()
	var show_guide: bool = _started and not _used and not _quiet and not help.visible
	_fade = create_tween()
	_fade.tween_property(guide, "modulate:a", 1.0 if show_guide else 0.0, 0.22 if show_guide else 0.12)
