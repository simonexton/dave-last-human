class_name PlayerPerspective
extends Node

enum View { THIRD_PERSON, FIRST_PERSON }

signal repair_view_changed(active: bool)

@export var default_view: View = View.THIRD_PERSON
@export_range(0.05, 2.0, 0.05, "suffix:m") var exit_tolerance: float = 0.5

@onready var player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var orbit: OrbitCamera = $"../CameraPivot"
@onready var dave: DavePresentation = $"../Dave"
@onready var tools: ToolController = $"../ToolController"
@onready var listener: AudioListener3D = $"../Listener"

var _repair: Repairable
var _exploration_view: View
var _repair_point: Vector3
var _entry_angles: Vector2
var _alignment: Vector2
var _exit_pending: bool = false


func configure(height: float, fov: float) -> void:
	listener.position.y = height
	listener.make_current()
	_exploration_view = default_view
	orbit.configure(height, fov, _exploration_view == View.THIRD_PERSON)
	orbit.arm_changed.connect(dave.update_visibility)
	dave.top_level = true
	dave.global_transform = player.global_transform
	tools.ray.repair_requested.connect(_begin_repair)
	_sync()


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if _repair and (event.is_action_pressed(&"release_mouse") or event.is_action_pressed(&"exit_repair")):
		_exit_pending = true
		_sync()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"toggle_perspective") and not _repair and _free():
		_exploration_view = View.FIRST_PERSON if orbit.third_person else View.THIRD_PERSON
		orbit.change_view(_exploration_view == View.THIRD_PERSON, Vector2(player.rotation.y, orbit.rotation.x))
		_sync()


func _free() -> bool:
	return not orbit.transitioning and not tools.presentation.busy()


func _begin_repair(repair: Repairable, point: Vector3) -> void:
	if orbit.transitioning or _repair:
		return
	tools.presentation.cancel_use()
	_repair = repair
	repair_view_changed.emit(true)
	_repair.completed.connect(_completed)
	_repair.tree_exiting.connect(_interrupted)
	# Keep the selected surface point independent of subsequent camera aim.
	_repair_point = point
	var direction: Vector3 = (point - listener.global_position).normalized()
	_entry_angles = Vector2(atan2(-direction.x, -direction.z), asin(direction.y))
	_alignment = Vector2(angle_difference(_entry_angles.x, player.rotation.y), orbit.rotation.x - _entry_angles.y)
	orbit.change_view(false, _entry_angles, true)
	_sync()


func _completed(_id: StringName) -> void:
	_exit_pending = true


func _interrupted() -> void:
	_exit_pending = true
	_sync()


func _physics_process(_delta: float) -> void:
	listener.rotation.x = orbit.rotation.x
	var exit_distance: float = tools.ray.interaction_distance + exit_tolerance
	if is_instance_valid(_repair) and listener.global_position.distance_to(_repair_point) > exit_distance:
		_exit_pending = true
	if _exit_pending and not orbit.transitioning:
		if is_instance_valid(_repair):
			_repair.completed.disconnect(_completed)
			_repair.tree_exiting.disconnect(_interrupted)
		_repair = null
		repair_view_changed.emit(false)
		_exit_pending = false
		tools.presentation.cancel_use()
		if _exploration_view == View.THIRD_PERSON:
			# Undo the shoulder correction near the original aim, never swivel back after looking away.
			var angles: Vector2 = Vector2(player.rotation.y, orbit.rotation.x)
			var turn: Vector2 = Vector2(angle_difference(_entry_angles.x, angles.x), angles.y - _entry_angles.y)
			var correction: float = 1.0 - smoothstep(deg_to_rad(10.0), deg_to_rad(40.0), turn.length())
			orbit.change_view(true, angles + _alignment.limit_length(0.35) * correction, true)
	_sync()


func _sync() -> void:
	tools.ray.active_repair = _repair
	tools.ray.third_person = orbit.third_person
	tools.ray.suspended = orbit.transitioning or _exit_pending
	tools.presentation.visible = not orbit.third_person and not orbit.transitioning
