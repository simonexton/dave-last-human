class_name InteractionRay
extends RayCast3D

signal prompt_changed(prompt: String, binding: StringName)
signal indicator_changed(fraction: float, count: int)
signal observation_requested(line: String)
signal repair_requested(repair: Repairable, point: Vector3)
signal aim_changed(third: bool, active: bool, point: Vector2)

@export var reach_origin: Node3D
@export_range(0.0, 5.0, 0.1) var aim_tolerance: float = 3.2
var third_person: bool = false
var suspended: bool = false
@onready var camera: Camera3D = get_parent() as Camera3D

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
	if suspended:
		return null
	var body: Node = get_collider() as Node
	if body != null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if third_person and not _reachable(body):
			return null
		if body.is_in_group(&"repair_part"):
			body = body.get_parent()
		return body.get_node_or_null(^"Interactable") as Interactable
	return null


func _reachable(body: Node) -> bool:
	var origin: Vector3 = reach_origin.global_position
	var hit: Vector3 = get_collision_point()
	var offset: Vector3 = hit - origin
	if offset.length() > interaction_distance or offset.dot(-global_basis.z) < -0.25:
		return false
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, hit, 1)
	var obstruction: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return obstruction.is_empty() or obstruction.get("collider") == body


func _aim() -> Interactable:
	if suspended or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return null
	if not third_person:
		target_position = Vector3.FORWARD * interaction_distance
		force_raycast_update()
		return current_target()
	var reach: float = interaction_distance + global_position.distance_to(reach_origin.global_position)
	var spread: float = tan(deg_to_rad(aim_tolerance))
	for direction: Vector3 in [Vector3.ZERO, Vector3.LEFT, Vector3.RIGHT, Vector3.UP, Vector3.DOWN,
			Vector3(-1, 1, 0), Vector3(1, 1, 0), Vector3(-1, -1, 0), Vector3(1, -1, 0)]:
		target_position = (Vector3.FORWARD + direction * spread) * reach
		force_raycast_update()
		var target: Interactable = current_target()
		if target and target.enabled:
			return target
		if spread == 0.0:
			break
	return null


func _physics_process(_delta: float) -> void:
	var target: Interactable = _aim()
	_update_interaction(target)
	var active: bool = not suspended and not _prompt.is_empty()
	var point: Vector2 = Vector2.ZERO
	if third_person and active:
		point = camera.unproject_position(get_collision_point())
	aim_changed.emit(third_person or suspended, active, point)


func _update_interaction(target: Interactable) -> void:
	if target == null or not target.enabled:
		_indicator(-1.0)
		_set_prompt("")
		return

	var pressed: bool = Input.is_action_just_pressed(&"interact")
	if pressed and third_person and target.repair and target.repair.current_step():
		repair_requested.emit(target.repair, get_collision_point())
		if suspended:
			_set_prompt("")
		return
	if pressed and target.is_available():
		var line: String = target.interact(_previous_line)
		if not line.is_empty():
			_previous_line = line
			observation_requested.emit(line)
		if not is_instance_valid(target):
			_indicator(-1.0)
			_set_prompt("")
			return

	if target.repair and target.repair.current_step():
		if third_person:
			_indicator(-1.0)
			_set_prompt(target.repair.definition.repair_prompt)
			return
		_repair_prompt(target.repair)
		return
	_indicator(-1.0)
	_set_prompt("%s %s" % [target.verb, target.display_name] if target.is_available() else "")


func _repair_prompt(repair: Repairable) -> void:
	var step: RepairStepDefinition = repair.current_step()
	if _tool != step.required_tool:
		_indicator(-1.0)
		_set_prompt("Equip " + step.required_tool.display_name, &"")
	elif not step.matches(_tool, get_collider() as Node):
		_indicator(-1.0)
		_set_prompt(step.aim_hint, &"")
	elif step.action == RepairStepDefinition.Action.HOLD:
		_indicator(repair.elapsed / step.duration)
		_set_prompt(step.prompt, &"hold")
	else:
		_indicator(float(repair.actions) / step.action_count, step.action_count)
		_set_prompt(step.prompt, &"use_tool")


func _indicator(fraction: float, count: int = 0) -> void:
	if fraction != _fraction or count != _count:
		_fraction = fraction
		_count = count
		indicator_changed.emit(fraction, count)


func _set_prompt(value: String, binding: StringName = &"interact") -> void:
	if value != _prompt:
		_prompt = value
		prompt_changed.emit(value, binding)
