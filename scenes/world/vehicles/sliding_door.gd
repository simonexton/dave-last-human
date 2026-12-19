extends Interactable

## DoorTarget is ray-only. Dave and the camera meet a fixed envelope throughout.
const RELEASE: Vector3 = Vector3(0.012, 0, 0)
const OUT: Vector3 = Vector3(0.177, 0, 0)
const BACK: Vector3 = Vector3(0.177, 0, 1.161)
const PARKED: Vector3 = Vector3(0.169, 0, 1.155)

@onready var panel: Node3D = $"../../Visual/Slider"
@onready var rear_target: CollisionShape3D = $"../Parked"
@onready var sound: AudioStreamPlayer3D = $"../Mechanism"
var opened: bool = false
var _moving: bool = false


func _ready() -> void:
	super()
	panel.position = Vector3.ZERO
	verb = "Open"
	rear_target.disabled = true


func is_available() -> bool:
	return enabled and not _moving


func interact(_previous_line: String) -> String:
	if not is_available():
		return ""
	_moving = true
	interacted.emit(interaction_id)
	var motion: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if opened:
		_travel(motion, BACK, 0.12)
		_travel(motion, OUT, 0.91)
		_travel(motion, RELEASE, 0.26)
		_travel(motion, Vector3.ZERO, 0.13)
	else:
		_travel(motion, RELEASE, 0.13)
		_travel(motion, OUT, 0.26)
		_travel(motion, BACK, 0.91)
		_travel(motion, PARKED, 0.12)
	sound.call("run_mechanism", opened)
	motion.tween_callback(_latched)
	return ""


func _travel(motion: Tween, destination: Vector3, seconds: float) -> void:
	motion.tween_property(panel, "position", destination, seconds)


func _latched() -> void:
	opened = not opened
	verb = "Close" if opened else "Open"
	rear_target.set_deferred("disabled", not opened)
	_moving = false


func restore_latch(open: bool) -> void:
	opened = open
	panel.position = PARKED if open else Vector3.ZERO
	verb = "Close" if open else "Open"
	rear_target.disabled = not open


func target_at(origin: Vector3, hit: Vector3) -> Interactable:
	if opened and not _moving:
		var journal: Interactable = get_node_or_null("../../TravelJournal/Interactable")
		if journal and journal.call("aimed",origin,hit):
			return journal
	return self
