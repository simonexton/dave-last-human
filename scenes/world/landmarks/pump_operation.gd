extends Interactable

signal first_operated(pump_id: StringName)
signal observation_requested(line: String)

@export_group("Operation")
@export_range(4.0, 6.0, 0.1, "suffix:s") var duration: float = 5.4
@export_range(10.0, 55.0, 1.0, "degrees") var stroke_angle: float = 38.0
@export var first_observation: String = "There we are. Running water. Civilisation's back on track."

@onready var handle: Node3D = $"../Handle"
@onready var collision: CollisionShape3D = $"../HandleCollision"
@onready var water: PumpWater = $"../Water"
@onready var squeak: AudioStreamPlayer3D = $"../Audio/Squeak"
@onready var clunk: AudioStreamPlayer3D = $"../Audio/Handle"

var has_operated: bool = false
var _running: bool = false


func _ready() -> void:
	super()
	repair.completed.connect(_unlock)
	if repair.inspected and not repair.current_step():
		_unlock(repair.definition.id)
	water.set_fill(1.0 if has_operated else 0.0)


func _unlock(_id: StringName) -> void:
	verb = "Operate"
	display_name = "Water Pump"
	_cooldown = null


func is_available() -> bool:
	return not _running and super()


func interact(previous_line: String) -> String:
	if not repair.inspected or repair.current_step():
		return super(previous_line)
	if not is_available():
		return ""

	_running = true
	interacted.emit(interaction_id)
	# Let the final bolt turn settle before taking control of the lever.
	var sequence: Tween = create_tween()
	sequence.tween_interval(0.25)
	sequence.tween_method(_animate, 0.0, 1.0, duration - 0.25)
	sequence.tween_callback(_finish)
	return ""


func _animate(progress: float) -> void:
	# Leave the end of the sequence for the stream to drain.
	var strokes: float = minf(progress / 0.27, 3.0)
	var angle: float = -deg_to_rad(stroke_angle) * (0.5 - 0.5 * cos(TAU * strokes))
	if angle < -0.02 and handle.rotation.z >= -0.02:
		squeak.play()
	if angle <= -deg_to_rad(stroke_angle) * 0.97 and handle.rotation.z > -deg_to_rad(stroke_angle) * 0.97:
		clunk.play()
	handle.rotation.z = angle
	collision.rotation.z = angle
	collision.position = handle.position + handle.basis.x * 0.44
	water.update_flow(progress, not has_operated)


func _finish() -> void:
	_running = false
	if not has_operated:
		has_operated = true
		first_operated.emit(interaction_id)
		observation_requested.emit(first_observation)
