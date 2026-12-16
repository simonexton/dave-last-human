extends Node

enum State { ENCOUNTER, TURN, CURIOUS, IDLE, FOLLOWING, HURRYING, REJOINING, WAITING, MAKING_ROOM }

const LiveStride = preload("res://scenes/wildlife/companion_stride.gd")
const Stride = preload("res://scenes/characters/nigel/nigel_stride.gd")
const INTRO: String = "Oh. You're coming with me, are you?"
const Reactions = preload("res://scenes/wildlife/nigel_reactions.gd")

@export_range(0.9, 1.4, 0.05) var personal_space: float = 1.4
@export_range(1.55, 1.9, 0.05) var comfort: float = 1.75
@export_range(2.0, 3.2, 0.05) var follow_distance: float = 2.15
@export_range(0.35, 0.9, 0.05) var side_fraction: float = 0.75
@export_range(2.6, 5.0, 0.1) var hurry_distance: float = 3.1
@export_range(7.0, 14.0, 0.5) var reunion_distance: float = 8.0
@export_range(3.0, 15.0, 0.5) var reunion_cooldown: float = 6.0
@export_range(2.0, 2.55, 0.05) var slow_distance: float = 2.35
@export_range(0.05, 0.4, 0.01) var rethink_interval: float = 0.15
@export_range(0.0, 0.5, 0.01) var hesitation: float = 0.14
@export_range(0.0, 1.0, 0.05) var curious_pause: float = 0.1
@export_range(0.1, 1.0, 0.05) var space_delay: float = 0.35
@export_range(0.2, 1.0, 0.05) var conceal_time: float = 0.35
@export_range(2.0, 6.0, 0.1) var stuck_time: float = 3.5

@onready var reactions: Reactions = $"../Reactions"

@onready var duck: Nigel = get_parent() as Nigel
var state: State = State.ENCOUNTER
var route: NigelRoute
var _dave: CharacterBody3D
var _ray: InteractionRay
var _hud: InspectionHud
var _pump: Interactable
var _close_time: float = 0.0
var _escaping: bool = false
var _listening: bool = false
var _goal: Vector3
var _beat: float = 0.0
var _think: float = 0.0
var _blocked: float = 0.0
var _cooldown: float = 0.0
var _hidden: float = 0.0
var _introduced: bool = false
var _following: bool = false
var _hurry: bool = false


func recruit(dave: CharacterBody3D, ray: InteractionRay, hud: InspectionHud,
		pump: Interactable, trail: NigelRoute) -> void:
	if state != State.ENCOUNTER:
		return
	_dave = dave
	_ray = ray
	_hud = hud
	_pump = pump
	route = trail
	_goal = duck.global_position
	state = State.TURN
	turn_towards(dave.global_position)


func turn_towards(point: Vector3) -> void:
	var offset: Vector3 = point - duck.global_position
	var yaw: float = duck.rotation.y + PI
	var turn: float = angle_difference(yaw, atan2(offset.x, offset.z))
	if absf(turn) > 0.12:
		duck.model.travel(PackedVector3Array([duck.global_position]), yaw, 0.32, 1.1, turn)


func tick(delta: float) -> void:
	route.record(_dave)
	if state == State.TURN:
		if not duck.model.stride:
			duck.model.play(&"curious_tilt")
			state = State.CURIOUS
			_beat = curious_pause
		return
	if state == State.CURIOUS:
		if duck.model.player.assigned_animation != &"idle":
			return
		_beat -= delta
		if _beat > 0.0:
			return
		_settle()
	if not _listening:
		if _hud.is_speaking():
			return
		reactions.listen(_dave, _ray)
		_listening = true
	reactions.advance(delta)

	var here: Vector3 = duck.global_position
	var dave: Vector3 = _dave.global_position.slide(Vector3.UP)
	var distance: float = dave.distance_to(here)
	var busy: bool = SceneFade.busy or _ray.suspended or _ray.active_repair != null or not _pump.is_available()
	if busy or _hud.is_speaking(INTRO):
		state = State.WAITING
		_hidden = 0.0
		_brake(delta)
		if not SceneFade.busy and not _ray.suspended and _pump.is_available():
			reactions.stationary(delta, true)
		return
	if state == State.WAITING:
		if duck.model.stride:
			_brake(delta)
			return
		_settle()
	_cooldown -= delta
	_think -= delta
	if not _following:
		if distance < personal_space and _dave.velocity.slide(Vector3.UP).length() < 0.2:
			_close_time += delta
		else:
			_close_time = 0.0
		if _close_time >= space_delay:
			_escaping = true
			_goal = route.make_room(here, dave, comfort)
			if here.distance_to(_goal) < 0.2:
				_close_time = 0.0
				_escaping = false
				return
		elif distance < follow_distance or not route.departed:
			reactions.stationary(delta, false)
			return
		reactions.yield_to_movement()
		_following = true
		_beat = randf_range(0.0, hesitation) if distance < hurry_distance else 0.0
		_think = 0.0
	if _beat > 0.0:
		_beat -= delta
		return
	if distance >= hurry_distance:
		_hurry = true
	elif distance < slow_distance:
		_hurry = false
	_blocked += delta
	if distance >= reunion_distance or (_blocked > stuck_time and distance > follow_distance):
		if _try_reunion(delta, dave):
			return
	else:
		_hidden = 0.0
	_follow(delta, dave, here, distance)


func _follow(delta: float, dave: Vector3, here: Vector3, distance: float) -> void:
	if _escaping and (distance > follow_distance or _dave.velocity.slide(Vector3.UP).length() > 0.5):
		_escaping = false
		_think = 0.0
	if not _escaping and distance < personal_space:
		duck.model.play(&"idle")
		_settle()
		return
	if not _escaping and _think <= 0.0:
		_think = rethink_interval
		_goal = route.waypoint(here, dave, comfort, side_fraction)
	var remaining: float = here.distance_to(_goal)
	var stop: bool = remaining < 0.16 and distance < follow_distance
	if _escaping:
		stop = stop or distance >= comfort - 0.06 or _blocked > stuck_time
	elif distance < comfort - 0.12 and route.clear(here, dave):
		stop = true
	var stride: LiveStride = duck.model.stride as LiveStride
	if stride:
		stride.steer(_goal, stop or _hurry != (stride.clip == &"hurry"), route, delta)
		if not _escaping and not _introduced and stride.speed > 0.01 and not _hud.is_speaking():
			_introduced = true
			_hud.show_observation(INTRO)
		if stride.speed > 0.03:
			_blocked = 0.0
		return
	if duck.model.stride:
		return
	if stop:
		_settle()
		return
	if remaining < 0.16 or not route.step_clear(here, _goal):
		return
	_start_trip(_goal, delta)


func _start_trip(point: Vector3, delta: float) -> void:
	var offset: Vector3 = point - duck.global_position
	var yaw: float = duck.rotation.y + PI
	if absf(angle_difference(yaw, atan2(offset.x, offset.z))) > 0.85:
		turn_towards(point)
		return
	state = State.HURRYING if _hurry else State.FOLLOWING
	if _escaping:
		state = State.MAKING_ROOM
	var pace: float = Stride.APPROACH_SPEED if _hurry else Stride.MENU_SPEED
	var rate: float = Stride.APPROACH_RATE if _hurry else 1.0
	var stride: LiveStride = LiveStride.new(duck.global_position, yaw, pace,
			duck.model.player, duck.model.rig, rate)
	stride.steer(point, false, route, delta)
	duck.model.stride = stride


func _brake(delta: float) -> void:
	var stride: LiveStride = duck.model.stride as LiveStride
	if stride:
		stride.steer(duck.global_position, true, route, delta)
	elif duck.model.stride:
		duck.model.play(&"idle")


func _try_reunion(delta: float, dave: Vector3) -> bool:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if _cooldown > 0.0 or not _dave.is_on_floor() or not camera or not route.concealed(camera, duck.global_position):
		_hidden = 0.0
		return false
	_hidden += delta
	if _hidden < conceal_time or _think > 0.0:
		return false
	var point: Vector3 = route.reunion(camera, dave)
	if not point.is_finite() or point.distance_to(dave) >= duck.global_position.distance_to(dave):
		return false
	duck.model.play(&"idle")
	duck.global_position = point
	duck.look_at(Vector3(dave.x, point.y, dave.z))
	duck.reset_physics_interpolation()
	duck.step.stop()
	_hidden = 0.0
	_blocked = 0.0
	_cooldown = reunion_cooldown
	state = State.REJOINING
	return true


func _settle() -> void:
	state = State.IDLE
	_following = false
	_hidden = 0.0
	_hurry = false
	_blocked = 0.0
	_close_time = 0.0
	_escaping = false
