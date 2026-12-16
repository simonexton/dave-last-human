class_name Interactable
extends Node

signal interacted(object_id: StringName)

## Leave blank on reusable props to derive a unique ID from the placed body's path.
@export var interaction_id: StringName
@export var display_name: String = "Object"
@export var verb: String = "Inspect"
@export var repair: Repairable
@export var enabled: bool = true
@export var observations: Array[String] = []
@export_range(0.0, 30.0, 0.1, "suffix:s") var repeat_cooldown: float = 1.0

var _next_line: int = 0
var _cooldown: SceneTreeTimer


func _ready() -> void:
	if interaction_id.is_empty():
		interaction_id = StringName(get_parent().get_path())


func is_available() -> bool:
	return enabled and (_cooldown == null or _cooldown.time_left <= 0.0)


func interact(previous_line: String) -> String:
	if not is_available():
		return ""
	if repeat_cooldown > 0.0:
		_cooldown = get_tree().create_timer(repeat_cooldown, false)

	if repair:
		var inspection: String = repair.inspect()
		if not inspection.is_empty():
			interacted.emit(interaction_id)
			return inspection

	# Adjacent instances can share the same observation list.
	var line: String = ""
	for index: int in range(observations.size()):
		line = observations[_next_line % observations.size()]
		_next_line = (_next_line + 1) % observations.size()
		if line != previous_line:
			break
	interacted.emit(interaction_id)
	return line
