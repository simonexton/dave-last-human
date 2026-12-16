class_name RepairStepDefinition
extends Resource

enum Action { HOLD, CLICK }

@export var id: StringName
@export var action: Action
@export var required_tool: ToolDefinition
## Optional name of the specific collider under the crosshair.
@export var target: StringName
@export var prompt: String
@export var aim_hint: String
@export_range(0.1, 60.0, 0.1, "suffix:s") var duration: float = 4.0
@export_range(1, 20) var action_count: int = 3
@export var observation: String
@export var wrong_tool_hint: String

func matches(tool: ToolDefinition, collider: Node) -> bool:
	return tool == required_tool and (target.is_empty() or (collider and collider.name == target))
