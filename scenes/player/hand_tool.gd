extends Node

@onready var dave: DavePresentation = $"../Dave"
@onready var tools: ToolController = $"../ToolController"

var _model: Node3D


func _ready() -> void:
	tools.tool_changed.connect(_show)
	tools.tool_used.connect(_gesture)


func _show(tool: ToolDefinition) -> void:
	dave.set_grip_pose(tool)
	if _model:
		_model.queue_free()
	if tool:
		_model = tool.held_model.instantiate() as Node3D
		dave.grip.add_child(_model)
		_model.position = tool.hand_position
		_model.rotation_degrees = tool.hand_rotation_degrees
		_model.scale = tool.hand_scale


func _gesture(_id: StringName, _target: Interactable) -> void:
	if tools.ray.third_person:
		dave.gesture(tools.equipped.use_duration)
