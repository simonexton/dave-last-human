class_name InteractionRay
extends RayCast3D

signal prompt_changed(prompt: String, contextual: bool)
signal indicator_changed(fraction: float, count: int)
signal observation_requested(line: String)

@export_range(0.1, 10.0, 0.1, "suffix:m") var interaction_distance: float = 2.5:
	set(value):
		interaction_distance = value
		target_position = Vector3.FORWARD * value

var _prompt: String = ""
var _previous_line: String = ""
var _tool: ToolDefinition
var _fraction: float = -1.0
var _count: int = 0


func set_tool(tool: ToolDefinition) -> void:
	_tool = tool


func _ready() -> void:
	target_position = Vector3.FORWARD * interaction_distance


func current_target() -> Interactable:
	var body: Node = get_collider() as Node
	if body != null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if body.is_in_group(&"repair_part"):
			body = body.get_parent()
		return body.get_node_or_null(^"Interactable") as Interactable
	return null


func _physics_process(_delta: float) -> void:
	var target: Interactable = current_target()
	if target == null or not target.enabled:
		_indicator(-1.0)
		_set_prompt("")
		return

	if target.is_available() and Input.is_action_just_pressed(&"interact"):
		var line: String = target.interact(_previous_line)
		if not line.is_empty():
			_previous_line = line
			observation_requested.emit(line)
		if not is_instance_valid(target):
			_indicator(-1.0)
			_set_prompt("")
			return

	if target.repair and target.repair.current_step():
		_repair_prompt(target.repair)
		return
	_indicator(-1.0)
	_set_prompt("%s %s" % [target.verb, target.display_name] if target.is_available() else "")


func _repair_prompt(repair: Repairable) -> void:
	var step: RepairStepDefinition = repair.current_step()
	if _tool != step.required_tool:
		_indicator(-1.0)
		_set_prompt("Equip " + step.required_tool.display_name, true)
	elif not step.matches(_tool, get_collider() as Node):
		_indicator(-1.0)
		_set_prompt(step.aim_hint, true)
	elif step.action == RepairStepDefinition.Action.HOLD:
		_indicator(repair.elapsed / step.duration)
		_set_prompt("[Hold LMB] " + step.prompt, true)
	else:
		_indicator(float(repair.actions) / step.action_count, step.action_count)
		_set_prompt("[LMB] " + step.prompt, true)


func _indicator(fraction: float, count: int = 0) -> void:
	if fraction != _fraction or count != _count:
		_fraction = fraction
		_count = count
		indicator_changed.emit(fraction, count)


func _set_prompt(value: String, contextual: bool = false) -> void:
	if value != _prompt:
		_prompt = value
		prompt_changed.emit(value, contextual)
