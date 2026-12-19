class_name ControlsHint
extends Control

signal toggled

@onready var help: PanelContainer = $Help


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


var selection_key: Label


func _row(parent: VBoxContainer, key: String, description: String) -> Label:
	var row: HBoxContainer = HBoxContainer.new()
	parent.add_child(row)
	var keys: HBoxContainer = HBoxContainer.new()
	row.add_child(keys)
	keys.custom_minimum_size.x = 106
	keys.alignment = BoxContainer.ALIGNMENT_END
	if key == "Scroll":
		var mouse: TextureRect = TextureRect.new()
		mouse.texture = preload("res://assets/ui/icons/controls/mouse_scroll.svg")
		mouse.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mouse.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mouse.custom_minimum_size = Vector2(21, 24)
		keys.add_child(mouse)
	var keycap: Label = label(key,true)
	keys.add_child(keycap)
	row.add_child(label(description))
	return keycap


func _ready() -> void:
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
	selection_key = _row(list, selection, "Select tool")
	_row(list, binding(&"next_tool"), "Cycle tools")
	_row(list, binding(&"unequip_tool"), "Put away")
	_row(list, binding(&"release_mouse"), "Exit repair / Pause")
	_row(list, binding(&"toggle_controls"), "Controls")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_controls"):
		help.visible = not help.visible
		toggled.emit()
		get_viewport().set_input_as_handled()
