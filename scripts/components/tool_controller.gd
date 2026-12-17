class_name ToolController
extends Node

signal tool_changed(tool: ToolDefinition)
signal use_pressed(target: Interactable)
signal tool_used(tool_id: StringName, target: Interactable)

@export var tools: Array[ToolDefinition] = []
@export var ray: InteractionRay
@export var presentation: ToolPresentation

var equipped: ToolDefinition
var _slot: int = -1


func _ready() -> void:
	tool_changed.connect(presentation.show_tool)
	tool_changed.connect(ray.set_tool)
	ray.tool_requested.connect(_use)


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or (ray.seating and ray.seating.active()):
		return
	if event is InputEventMouseMotion or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed(&"unequip_tool"):
		_select(-1)
	elif event.is_action_pressed(&"next_tool"):
		_cycle(1)
	elif event.is_action_pressed(&"previous_tool"):
		_cycle(-1)
	else:
		for index: int in range(tools.size()):
			var action: StringName = StringName("tool_slot_%d" % (index + 1))
			if InputMap.has_action(action) and event.is_action_pressed(action):
				_select(-1 if index == _slot else index)
				return


func _use(target: Interactable) -> void:
	if equipped:
		use_pressed.emit(target)
		if presentation.try_use():
			tool_used.emit(equipped.id, target)


func stow() -> int:
	var previous: int = _slot
	if equipped:
		_select(-1)
	return previous


func restore(slot: int) -> void:
	if not equipped and slot >= 0 and slot < tools.size():
		_select(slot)


func _cycle(step: int) -> void:
	if tools.is_empty():
		return
	var start: int = 0 if _slot == -1 and step < 0 else _slot
	_select(posmod(start + step, tools.size()))


func _select(index: int) -> void:
	if _slot == index:
		return
	_slot = index
	equipped = tools[index] if index >= 0 else null
	tool_changed.emit(equipped)
