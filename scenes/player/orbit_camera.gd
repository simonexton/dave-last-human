class_name OrbitCamera
extends Node3D

signal arm_changed(length: float)
signal distance_adjusted(metres: float)

const REPEAT_DELAY: float = 0.3
const REPEAT_INTERVAL: float = 0.065

@export_range(0.7, 2.0, 0.05) var target_height: float = 1.3
@export_range(45.0, 100.0) var orbit_fov: float = 65.0
@export_range(-1.0, 1.0, 0.05) var shoulder_offset: float = 0.35
@export_range(-80.0, 0.0) var min_pitch: float = -60.0
@export_range(0.0, 70.0) var max_pitch: float = 30.0
@export var initial_pitch: float = -14.0
@export_range(0.01, 1.0, 0.01) var sensitivity_x: float = 0.13
@export_range(0.01, 1.0, 0.01) var sensitivity_y: float = 0.11
@export_range(0.0, 0.12, 0.005, "suffix:s") var orbit_smoothing: float = 0.025
@export_range(2.0, 40.0, 0.5) var recovery_speed: float = 9.0
@export_range(0.1, 0.5, 0.01) var transition_time: float = 0.24
@export_range(0.1, 1.0, 0.01) var repair_entry_time: float = 0.3
@export_range(0.1, 1.0, 0.01) var repair_exit_time: float = 0.45

@onready var camera: Camera3D = $Camera3D
@onready var player: CharacterBody3D = get_parent() as CharacterBody3D
var third_person: bool = false
var seat_offset: Vector3 = Vector3.ZERO
var _seated: bool = false
var transitioning: bool = false
var distance: float
var _target_distance: float
var _held_step: int = 0
var _repeat: float = 0.0
var _eye_height: float
var _first_fov: float
var _fraction: float = 0.0
var _clearance: float = 1.0
var _probe: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
var _start: Vector2
var _end: Vector2
var _pending_look: Vector2 = Vector2.ZERO
var _duration: float


func configure(height: float, fov: float, third: bool) -> void:
	Preferences.camera_distance_previewed.connect(_preview_distance)
	_preview_distance(Preferences.values["camera_distance"] * 0.1)
	distance = _target_distance
	_eye_height = height
	_first_fov = fov
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = 0.16
	_probe.shape = sphere
	_probe.collision_mask = 1 | 16
	_probe.collide_with_areas = true
	_probe.exclude = [player.get_rid()]
	third_person = third
	_fraction = 1.0 if third else 0.0
	rotation.x = deg_to_rad(initial_pitch) if third else 0.0
	position.y = target_height if third else height
	camera.fov = orbit_fov if third else fov


func set_occupied_bench(bench: StaticBody3D) -> void:
	# The backrest and arms are part of the subject. Sweeping through them
	# would retract the camera into Dave and trigger his close-camera fade.
	_seated = bench != null
	_probe.exclude = [player.get_rid()]
	if bench:
		_probe.exclude = [player.get_rid(), bench.get_rid()]


func _preview_distance(metres: float) -> void:
	_target_distance = metres


func _can_adjust() -> bool:
	return third_person and not transitioning and not get_tree().paused and not SceneFade.busy \
			and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not _can_adjust():
		return
	if event.is_action_pressed(&"camera_closer"):
		_held_step = -1
	elif event.is_action_pressed(&"camera_farther"):
		_held_step = 1
	else:
		return
	get_viewport().set_input_as_handled()
	_repeat = REPEAT_DELAY
	_adjust()


func _adjust() -> void:
	Preferences.adjust_camera(_held_step)
	distance_adjusted.emit(_target_distance)


func _repeat_adjustment(delta: float) -> void:
	if _held_step == 0:
		return
	var action: StringName = &"camera_closer" if _held_step < 0 else &"camera_farther"
	if not _can_adjust() or not Input.is_action_pressed(action):
		_held_step = 0
		return
	_repeat -= delta
	if _repeat <= 0.0:
		_repeat += REPEAT_INTERVAL
		_adjust()


func look(motion: Vector2, sensitivity: float) -> void:
	if transitioning:
		return
	if third_person:
		_pending_look -= motion * Vector2(deg_to_rad(sensitivity_x), deg_to_rad(sensitivity_y))
	else:
		player.rotate_y(-motion.x * deg_to_rad(sensitivity))
		rotation.x = clampf(rotation.x - motion.y * deg_to_rad(sensitivity), -deg_to_rad(89.0), deg_to_rad(89.0))


func _limit(pitch: float) -> float:
	return clampf(pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))


func change_view(third: bool, angles: Vector2, repair: bool = false) -> void:
	if transitioning or third == third_person:
		return
	_duration = transition_time
	if repair:
		_duration = repair_exit_time if third else repair_entry_time
	_pending_look = Vector2.ZERO
	third_person = third
	transitioning = true
	_start = Vector2(player.rotation.y, rotation.x)
	_end = Vector2(angles.x, _limit(angles.y) if third else angles.y)


func _physics_process(delta: float) -> void:
	_repeat_adjustment(delta)
	if get_tree().paused:
		# Only the arm previews settings. Freeze rotation and perspective changes.
		if third_person and not transitioning and distance != _target_distance:
			_position_arm(delta, 1.0)
		return
	if transitioning:
		var goal: float = 1.0 if third_person else 0.0
		_fraction = move_toward(_fraction, goal, delta / _duration)
		var progress: float = smoothstep(0.0, 1.0, 1.0 - absf(goal - _fraction))
		player.rotation.y = lerp_angle(_start.x, _end.x, progress)
		rotation.x = lerpf(_start.y, _end.y, progress)
		transitioning = _fraction != goal
	elif third_person and not _pending_look.is_zero_approx():
		var weight_look: float = 1.0 if orbit_smoothing == 0.0 else 1.0 - exp(-delta / orbit_smoothing)
		var turn: Vector2 = _pending_look * weight_look
		_pending_look -= turn
		player.rotate_y(turn.x)
		rotation.x = _limit(rotation.x + turn.y)
	var weight: float = smoothstep(0.0, 1.0, _fraction)
	position = Vector3.UP * lerpf(_eye_height, target_height, weight) + player.global_basis.inverse() * seat_offset
	camera.fov = lerpf(_first_fov, orbit_fov, weight)
	if weight == 0.0:
		distance = _target_distance
		camera.position = Vector3.ZERO
		arm_changed.emit(0.0)
		return
	_position_arm(delta, weight)


func _position_arm(delta: float, weight: float) -> void:
	if Preferences.values["reduced"] or absf(distance - _target_distance) < 0.001:
		distance = _target_distance
	else:
		distance = lerpf(distance, _target_distance, 1.0 - exp(-16.0 * delta))
	if _seated:
		# Limit low views by pitch before the ground can collapse the arm.
		# Use the standing mark as ground level, even while lowering or rising.
		var drop: float = global_position.y - player.global_position.y - 0.32
		rotation.x = minf(rotation.x, asin(clampf(drop / distance, 0.0, 1.0)))
	# Sweep the near plane back from Dave. Retract immediately and ease back out.
	var arm: Vector3 = Vector3(shoulder_offset, 0, distance) * weight
	_probe.transform = Transform3D(Basis.IDENTITY, global_position)
	_probe.motion = global_basis * arm
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var safe: float = space.cast_motion(_probe)[0]
	if _seated and safe * arm.length() < 1.4:
		# A wall behind a bench can force the camera inside its footprint.
		# Restore the bench collision for this sweep only.
		var exclusions: Array[RID] = _probe.exclude
		_probe.exclude = [player.get_rid()]
		safe = space.cast_motion(_probe)[0]
		_probe.exclude = exclusions
	_clearance = minf(safe, lerpf(_clearance, safe, 1.0 - exp(-recovery_speed * delta)))
	camera.position = arm * _clearance
	arm_changed.emit(camera.position.length())
