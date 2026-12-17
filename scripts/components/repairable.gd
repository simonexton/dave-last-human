class_name Repairable
extends Node

signal progress_changed(step_id: StringName, fraction: float)
signal completed(repair_id: StringName)

@export var focus: Node3D
@export var definition: RepairDefinition

# Instance state only. The ordered definition remains shared and immutable.
var inspected: bool = false
var step_index: int = 0
var elapsed: float = 0.0
var actions: int = 0
var _hint_timer: SceneTreeTimer


func current_step() -> RepairStepDefinition:
	if not inspected or step_index >= definition.steps.size():
		return null
	return definition.steps[step_index]


func inspect() -> String:
	if not inspected:
		inspected = true
		return definition.inspection_line
	if not current_step():
		return definition.completed_inspection
	return ""


func hint(tool_id: StringName) -> String:
	var step: RepairStepDefinition = current_step()
	if not step or (_hint_timer and _hint_timer.time_left > 0.0):
		return ""
	_hint_timer = get_tree().create_timer(definition.hint_cooldown, false)
	return definition.tool_hints.get(tool_id, step.wrong_tool_hint) as String


func advance(tool: ToolDefinition, collider: Node, action: RepairStepDefinition.Action, delta: float) -> String:
	var step: RepairStepDefinition = current_step()
	if not step or action != step.action or not step.matches(tool, collider):
		return ""

	var fraction: float
	if action == RepairStepDefinition.Action.HOLD:
		elapsed = minf(elapsed + delta, step.duration)
		fraction = elapsed / step.duration
	else:
		actions += 1
		fraction = float(actions) / step.action_count

	if fraction < 1.0:
		progress_changed.emit(step.id, fraction)
		return ""

	step_index += 1
	actions = 0
	elapsed = 0.0
	progress_changed.emit(step.id, 1.0)
	if step_index == definition.steps.size():
		completed.emit(definition.id)
	return step.observation
