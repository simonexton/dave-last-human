class_name PlayerPerspective
extends Node

const Encounter = preload("res://scenes/wildlife/duck_encounter.gd")

enum View { THIRD_PERSON, FIRST_PERSON }

signal repair_view_changed(active: bool)

@export_range(0.0, 180.0, 1.0, "suffix:s") var complaint_cooldown: float = 60.0
@export var default_view: View = View.THIRD_PERSON
@export_range(0.05, 2.0, 0.05, "suffix:m") var exit_tolerance: float = 0.5

@onready var hud: InspectionHud = $"../Hud"
@onready var encounter: Encounter = get_node_or_null(^"../../DuckEncounter") as Encounter
@onready var player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var orbit: OrbitCamera = $"../CameraPivot"
@onready var dave: DavePresentation = $"../Dave"
@onready var tools: ToolController = $"../ToolController"
@onready var listener: AudioListener3D = $"../Listener"

var _wrong_attempts: int = 0
var _complaint_wait: float = 0.0
var _complaint_pending: float = 0.0
var _repair: Repairable
var _exploration_view: View
var _repair_point: Vector3
var _entry_angles: Vector2
var _alignment: Vector2
var _exit_pending: bool = false
var _celebration_pending: bool = false


func configure(height: float, fov: float) -> void:
	listener.position.y = height
	listener.make_current()
	_exploration_view = default_view
	orbit.configure(height, fov, _exploration_view == View.THIRD_PERSON)
	orbit.arm_changed.connect(dave.update_visibility)
	dave.top_level = true
	dave.global_transform = player.global_transform
	tools.ray.repair_requested.connect(_begin_repair)
	tools.ray.interaction_started.connect(_cancel_celebration)
	tools.tool_changed.connect(_cancel_celebration.unbind(1))
	tools.use_pressed.connect(_cancel_celebration.unbind(1))
	tools.tool_used.connect(_attempt)
	_sync()


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or tools.ray.seating.active():
		return
	if _repair and (event.is_action_pressed(&"release_mouse") or event.is_action_pressed(&"exit_repair")):
		# Only a deliberate exit to third person can carry a reaction out.
		if _wrong_attempts >= 3 and _exploration_view == View.THIRD_PERSON and not _celebration_pending:
			_complaint_pending = 5.0
		_exit_pending = true
		_sync()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"toggle_perspective") and not _repair and _free():
		_cancel_celebration()
		_exploration_view = View.FIRST_PERSON if orbit.third_person else View.THIRD_PERSON
		orbit.change_view(_exploration_view == View.THIRD_PERSON, Vector2(player.rotation.y, orbit.rotation.x))
		_sync()


func _free() -> bool:
	return not orbit.transitioning and not tools.presentation.busy()


func _begin_repair(repair: Repairable, point: Vector3) -> void:
	if orbit.transitioning or _repair:
		return
	tools.presentation.cancel_use()
	_cancel_celebration()
	_repair = repair
	repair_view_changed.emit(true)
	_repair.completed.connect(_completed)
	_repair.progress_changed.connect(_progress)
	_repair.tree_exiting.connect(_interrupted)
	# Keep the selected surface point independent of subsequent camera aim.
	_repair_point = point
	var direction: Vector3 = (point - listener.global_position).normalized()
	_entry_angles = Vector2(atan2(-direction.x, -direction.z), asin(direction.y))
	_alignment = Vector2(angle_difference(_entry_angles.x, player.rotation.y), orbit.rotation.x - _entry_angles.y)
	orbit.change_view(false, _entry_angles, true)
	_sync()


func _attempt(_id: StringName, target: Interactable) -> void:
	# tool_used fires once for a validated press, never for held cleaning ticks.
	if not _repair or tools.ray.suspended or not target or target.repair != _repair or _complaint_wait > 0.0:
		return
	var step: RepairStepDefinition = _repair.current_step()
	if step and tools.equipped != step.required_tool:
		_wrong_attempts += 1


func _progress(_step: StringName, _fraction: float) -> void:
	_wrong_attempts = 0
	_complaint_pending = 0.0


func _completed(_id: StringName) -> void:
	_exit_pending = true
	# Only a final repair completion returning to exploration can arm this.
	if _exploration_view == View.THIRD_PERSON:
		_celebration_pending = true
		dave.grip.hide()


func _cancel_celebration() -> void:
	_complaint_pending = 0.0
	_celebration_pending = false
	dave.cancel_celebration()


func _interrupted() -> void:
	_exit_pending = true
	_sync()


func _physics_process(delta: float) -> void:
	listener.rotation.x = orbit.rotation.x
	var exit_distance: float = tools.ray.interaction_distance + exit_tolerance
	if is_instance_valid(_repair) and listener.global_position.distance_to(_repair_point) > exit_distance:
		_exit_pending = true
	if _exit_pending and not orbit.transitioning:
		if is_instance_valid(_repair):
			_repair.completed.disconnect(_completed)
			_repair.progress_changed.disconnect(_progress)
			_repair.tree_exiting.disconnect(_interrupted)
		_wrong_attempts = 0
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
	if _celebration_pending:
		if not player.is_on_floor() or player.get_real_velocity().length() > 0.08 or SceneFade.busy:
			_cancel_celebration()
		elif not _repair and not orbit.transitioning:
			_celebration_pending = false
			dave.celebrate_repair()
	_sync()
	_personality(delta)


func _personality(delta: float) -> void:
	_complaint_wait = maxf(0.0, _complaint_wait - delta)
	var scripted: bool = encounter != null and encounter.stage not in [Encounter.Stage.WAITING, Encounter.Stage.DONE]
	var still: bool = player.is_on_floor() and player.get_real_velocity().length() <= 0.08
	var available: bool = still and not scripted and not SceneFade.busy and not _celebration_pending and not tools.ray.seating.active()
	var ready_for_pose: bool = available and not _repair and orbit.third_person and _free() and dave.visible and not hud.is_speaking()
	if _complaint_pending > 0.0:
		_complaint_pending = maxf(0.0, _complaint_pending - delta)
		if not available or listener.global_position.distance_to(_repair_point) > tools.ray.interaction_distance + exit_tolerance:
			_complaint_pending = 0.0
		elif ready_for_pose and dave.complain():
			_complaint_pending = 0.0
			_complaint_wait = complaint_cooldown
	var resting: bool = ready_for_pose and not tools.equipped and _complaint_pending <= 0.0
	if resting and encounter and encounter.pump:
		# Pump strokes start before the scripted exchange and can be repeated.
		resting = encounter.pump.is_available()
	dave.update_secondary_idle(delta, resting and Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back").is_zero_approx())


func _sync() -> void:
	tools.ray.active_repair = _repair
	tools.ray.third_person = orbit.third_person
	tools.ray.suspended = orbit.transitioning or _exit_pending
	tools.presentation.visible = not orbit.third_person and not orbit.transitioning


func restore_exploration(first: bool) -> void:
	_exploration_view = View.FIRST_PERSON if first else View.THIRD_PERSON
	if first:
		orbit.change_view(false, Vector2(player.rotation.y, orbit.rotation.x))
	_sync()
