class_name InteractionRay
extends RayCast3D

enum Action { NONE, WORLD, RESUME, REPAIR, FREE_USE }

signal interaction_started
signal tool_requested(target: Interactable)
signal prompt_changed(prompt: String, binding: StringName)
signal indicator_changed(fraction: float, count: int)
signal observation_requested(line: String)
signal repair_requested(repair: Repairable, point: Vector3)
signal aim_changed(third: bool, active: bool, point: Vector2)

@export var reach_origin: Node3D
@export_range(0.0, 5.0, 0.1) var aim_tolerance: float = 3.2
var third_person: bool = false
var placing: bool = false
var suspended: bool = false
var active_repair: Repairable
var seating: BenchSession
var _action: Action = Action.NONE
var _target: Interactable
var _step: RepairStepDefinition
var _queued: bool = false
var _focused: bool = true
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
	_queued = false
	_tool = tool


func _ready() -> void:
	get_window().focus_exited.connect(_focus_changed.bind(false))
	get_window().focus_entered.connect(_focus_changed.bind(true))
	target_position = Vector3.FORWARD * interaction_distance


func _focus_changed(focused: bool) -> void:
	_queued = false
	_focused = focused


func _unhandled_input(event: InputEvent) -> void:
	var primary: bool = event.is_action_pressed(&"primary_interact")
	if not primary and not event.is_action_pressed(&"interact"):
		return
	get_viewport().set_input_as_handled()
	if not _focused or suspended:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if primary:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	# Only unhandled press edges can arm an action. E never starts tool use.
	if seating and seating.active():
		if primary:
			seating.request_stand()
		return
	if primary or _action in [Action.WORLD, Action.RESUME]:
		_queued = true


func current_target() -> Interactable:
	if suspended or (seating and seating.active()):
		return null
	var body: Node = get_collider() as Node
	if body != null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if body.has_method("interaction_hit"):
			return _surface_target(body)
		if third_person and not _reachable(body):
			return null
		if body.is_in_group(&"repair_part"):
			body = body.get_parent()
		return body.get_node_or_null(^"Interactable") as Interactable
	return null


func _surface_target(body: Node) -> Interactable:
	var hit: Dictionary = body.call("interaction_hit", global_position, to_global(target_position))
	if hit.is_empty():
		return null
	if third_person:
		var origin: Vector3 = reach_origin.global_position
		var offset: Vector3 = hit.position - origin
		if not _in_reach(offset):
			return null
		# Dave must see the same surface as the camera, even over his shoulder.
		var end: Vector3 = hit.position + offset.normalized() * 0.01
		var sight: Dictionary = body.call("interaction_hit", origin, end)
		if sight.get("target") != hit.target:
			return null
	return hit.target as Interactable


func _in_reach(offset: Vector3) -> bool:
	return offset.length() <= interaction_distance and offset.dot(-global_basis.z) >= -0.25


func _reachable(body: Node) -> bool:
	var origin: Vector3 = reach_origin.global_position
	var hit: Vector3 = get_collision_point()
	if not _in_reach(hit - origin):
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
		var collider: Object = get_collider()
		if collider and collider.has_method("interaction_hit"):
			# Never snap across an empty opening or onto an adjacent panel.
			if direction.is_zero_approx():
				return current_target()
			continue
		var target: Interactable = current_target()
		if target and target.enabled:
			return target
		if spread == 0.0:
			break
	return null


func _physics_process(_delta: float) -> void:
	if placing:
		_queued = false
		_target = null
		_action = Action.NONE
		_set_prompt("")
		aim_changed.emit(false,false,Vector2.ZERO)
		return
	if seating and seating.active():
		_queued = false
		_target = null
		_action = Action.NONE
		var ready_to_stand: bool = seating.seated()
		_set_prompt("Stand up" if ready_to_stand else "")
		aim_changed.emit(true, ready_to_stand, get_viewport().get_visible_rect().size * Vector2(0.5, 0.73))
		return
	var target: Interactable = _aim()
	_update_interaction(target)
	var active: bool = not suspended and not _prompt.is_empty()
	var point: Vector2 = Vector2.ZERO
	if third_person and active:
		point = camera.unproject_position(get_collision_point())
	aim_changed.emit(third_person or suspended, active, point)


func _resolve(target: Interactable) -> Action:
	if suspended or not _focused or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return Action.NONE
	if active_repair:
		if target and target.enabled and target.repair == active_repair and active_repair.current_step():
			return Action.REPAIR
		return Action.NONE
	if target and target.enabled:
		if target is BenchSeat and (not seating or not seating.can_start(target as BenchSeat)):
			return Action.NONE
		if target.repair and target.repair.current_step():
			return Action.RESUME
		if target.is_available():
			return Action.WORLD
	return Action.FREE_USE if _tool else Action.NONE


func _update_interaction(target: Interactable) -> void:
	var action: Action = _resolve(target)
	var step: RepairStepDefinition = active_repair.current_step() if active_repair else null
	# Revalidate the displayed choice against this physics tick. A click cannot
	# transfer to a newly acquired target, tool, step or camera context.
	if _queued and action == _action and target == _target and step == _step:
		match action:
			Action.WORLD, Action.RESUME:
				_interact(target, action)
				if not is_instance_valid(target):
					target = null
				action = _resolve(target)
			Action.REPAIR:
				tool_requested.emit(target)
			Action.FREE_USE:
				tool_requested.emit(null)
	_queued = false
	_action = action
	_target = target
	_step = active_repair.current_step() if active_repair else null
	if action == Action.REPAIR:
		_repair_prompt(active_repair)
		return
	_indicator(-1.0)
	match action:
		Action.RESUME:
			_set_prompt(target.repair.definition.repair_prompt)
		Action.WORLD:
			_set_prompt(target.verb if target is BenchSeat or target.display_name.is_empty() else "%s %s" % [target.verb, target.display_name.to_lower()])
		_:
			_set_prompt("")


func _interact(target: Interactable, action: Action) -> void:
	interaction_started.emit()
	var point: Vector3 = get_collision_point()
	if action == Action.WORLD:
		if target is BenchSeat:
			seating.begin(target as BenchSeat)
			return
		var line: String = target.interact(_previous_line)
		if not line.is_empty():
			_previous_line = line
			observation_requested.emit(line)
	if is_instance_valid(target) and target.enabled and target.repair and target.repair.current_step():
		var focus: Node3D = target.repair.focus
		repair_requested.emit(target.repair, focus.global_position if focus else point)


func _repair_prompt(repair: Repairable) -> void:
	var step: RepairStepDefinition = repair.current_step()
	if _tool != step.required_tool:
		_indicator(-1.0)
		_set_prompt("Equip " + step.required_tool.display_name.to_lower(), &"")
	elif not step.matches(_tool, get_collider() as Node):
		_indicator(-1.0)
		_set_prompt(step.aim_hint, &"")
	elif step.action == RepairStepDefinition.Action.HOLD:
		_indicator(repair.elapsed / step.duration)
		_set_prompt(step.prompt)
	else:
		_indicator(float(repair.actions) / step.action_count, step.action_count)
		_set_prompt(step.prompt)


func _indicator(fraction: float, count: int = 0) -> void:
	if fraction != _fraction or count != _count:
		_fraction = fraction
		_count = count
		indicator_changed.emit(fraction, count)


func _set_prompt(value: String, binding: StringName = &"primary_interact") -> void:
	if value != _prompt:
		_prompt = value
		prompt_changed.emit(value, binding)
