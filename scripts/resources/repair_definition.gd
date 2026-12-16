class_name RepairDefinition
extends Resource

@export var id: StringName
@export var inspection_line: String
@export var repair_prompt: String = "Resume repair"
@export var steps: Array[RepairStepDefinition] = []
@export var completion_notice: String
@export var completed_inspection: String
@export var tool_hints: Dictionary[StringName, String] = {}
@export_range(0.0, 30.0, 0.5, "suffix:s") var hint_cooldown: float = 5.0
