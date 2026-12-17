extends Node

signal notice_requested(message: String)
signal tool_hint(required: ToolDefinition)
signal step_finished(turns: int)

@export var tools: ToolController
var _held: Interactable
var _pending: Interactable


func _ready() -> void:
	tools.use_pressed.connect(_pressed)
	tools.tool_used.connect(_used)
	tools.tool_changed.connect(_cancel)
	tools.presentation.contact.connect(_contact)
	get_window().focus_exited.connect(_cancel)


func _cancel(_tool: ToolDefinition = null) -> void:
	_held = null
	_pending = null


func _pressed(target: Interactable) -> void:
	_held = null
	if not tools.ray.active_repair or tools.ray.suspended:
		return
	if not target or not target.enabled or not target.repair:
		return
	var step: RepairStepDefinition = target.repair.current_step()
	if step and step.action == RepairStepDefinition.Action.HOLD and step.required_tool == tools.equipped:
		_held = target


func _used(tool_id: StringName, target: Interactable) -> void:
	if not tools.ray.active_repair or tools.ray.suspended:
		return
	if not target or not target.enabled or not target.repair:
		return
	var repair: Repairable = target.repair
	var step: RepairStepDefinition = repair.current_step()
	if not step:
		return
	if step.required_tool != tools.equipped:
		var hint: String = repair.hint(tool_id)
		if not hint.is_empty():
			tool_hint.emit(step.required_tool)
			tools.ray.observation_requested.emit(hint)
	elif step.matches(tools.equipped, tools.ray.get_collider() as Node):
		tools.presentation.focused_use = true
		if step.action == RepairStepDefinition.Action.CLICK:
			_pending = target
			tools.presentation.socket = repair.focus


func _physics_process(delta: float) -> void:
	tools.presentation.set_cleaning(false)
	if not tools.ray.active_repair or tools.ray.suspended or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_cancel()
		return
	if not Input.is_action_pressed(&"primary_interact"):
		_held = null
	if not is_instance_valid(_held) or _held != tools.ray.current_target() or not _held.enabled:
		return
	var step: RepairStepDefinition = _held.repair.current_step()
	if not step or not step.matches(tools.equipped, tools.ray.get_collider() as Node):
		return
	if tools.equipped.motion == ToolDefinition.Motion.SWEEP:
		tools.presentation.set_cleaning(true)
	elif tools.presentation.try_use():
		tools.presentation.focused_use = true
	_advance(_held.repair, RepairStepDefinition.Action.HOLD, delta)


func _contact() -> void:
	var target: Interactable = _pending
	_pending = null
	if is_instance_valid(target) and target.enabled and target.repair == tools.ray.active_repair and target == tools.ray.current_target():
		_advance(target.repair, RepairStepDefinition.Action.CLICK, 0.0)


func _advance(repair: Repairable, action: RepairStepDefinition.Action, delta: float) -> void:
	var step: RepairStepDefinition = repair.current_step()
	var line: String = repair.advance(tools.equipped, tools.ray.get_collider() as Node, action, delta)
	if not line.is_empty():
		tools.ray.observation_requested.emit(line)
	if step != repair.current_step():
		step_finished.emit(step.action_count if action == RepairStepDefinition.Action.CLICK else 0)
		_held = null
		if not repair.current_step():
			notice_requested.emit(repair.definition.completion_notice)
