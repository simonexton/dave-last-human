extends Node3D

# Preserve the old second sip's delay before looking back, independent of playback.
const QUESTION_BEAT: float = 2.71

enum Stage { WAITING, DELAY, APPROACH, BESIDE, LOOK, THANKS, QUESTION, RESPONSE, RIGHT, RESUME, DONE }

@export var dave: CharacterBody3D
@export var ray: InteractionRay
@export var village: Node3D
@export var pump: Interactable
@export var hud: InspectionHud
@export var observer: Node3D
@export var duck_scene: PackedScene = preload("res://scenes/wildlife/nigel.tscn")
@export_range(1.0, 10.0, 0.25) var viewing_distance: float = 5.0
@export_group("Timing")
@export_range(0.0, 5.0, 0.1) var arrival_delay: float = 0.85
@export_range(0.3, 3.0, 0.1) var first_look: float = 1.0
@export_range(0.1, 2.0, 0.05) var thanks_delay: float = 0.65
@export_range(0.0, 4.0, 0.1) var question_delay: float = 1.2
@export_range(0.4, 4.0, 0.1) var comic_pause: float = 1.35
@export_range(0.3, 2.0, 0.1) var response_delay: float = 0.6

var stage: Stage = Stage.WAITING
var duck: Nigel
var _trail: NigelRoute
var _look_delay: float = -1.0
var _remaining: float = 0.0
var _route: Array[Marker3D] = []


func _ready() -> void:
	# Finish the approach straight along the approved drinking axis.
	var stance: Node3D = pump.get_node("../Model/NigelDrinkPosition") as Node3D
	$Route/Drink.global_position = stance.global_position
	$Route/Approach.global_position = stance.global_position - stance.global_basis.z * 0.74
	for node: Node in $Route.get_children():
		_route.append(node as Marker3D)
	set_physics_process(false)


func on_first_operation(_pump_id: StringName) -> void:
	if stage != Stage.WAITING:
		return
	stage = Stage.DELAY
	_remaining = arrival_delay
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if stage == Stage.DELAY:
		if not hud.is_speaking():
			_remaining -= delta
			if _remaining <= 0.0:
				_introduce()
		return

	if _trail and stage != Stage.RESUME:
		_trail.record(dave)
	if stage == Stage.RESUME:
		if not hud.is_speaking():
			duck.settle()
			stage = Stage.DONE
			set_physics_process(false)
		return
	if _look_delay > 0.0:
		_look_delay = maxf(0.0, _look_delay - delta)
	# Once the drink begins, the conversation must survive looking away.
	if stage <= Stage.LOOK and not _in_view(get_viewport().get_camera_3d()):
		return
	if _look_delay > 0.0:
		return
	if _look_delay == 0.0:
		duck.watch(observer)
		_look_delay = -1.0
	if hud.is_speaking():
		return
	_remaining -= delta
	if _remaining > 0.0:
		return

	match stage:
		Stage.BESIDE:
			duck.watch(observer)
			stage = Stage.LOOK
			_remaining = first_look
		Stage.LOOK:
			_trail = NigelRoute.new(village, duck.global_position, duck.global_basis.z)
			_trail.record(dave)
			duck.model.drink()
			stage = Stage.THANKS
			_remaining = thanks_delay
		Stage.THANKS:
			hud.show_observation("You're welcome.")
			stage = Stage.QUESTION
			_remaining = question_delay
		Stage.QUESTION:
			hud.show_observation("Don't suppose you've seen anyone?")
			stage = Stage.RESPONSE
			_look_delay = QUESTION_BEAT
			_remaining = comic_pause
		Stage.RESPONSE:
			duck.answer()
			stage = Stage.RIGHT
			_remaining = response_delay
		Stage.RIGHT:
			# Use the final line for the turn and tilt. Speech still gates travel.
			duck.companion.recruit(dave, ray, hud, pump, _trail)
			hud.show_observation("Right.")
			stage = Stage.RESUME


func _introduce() -> void:
	stage = Stage.APPROACH
	duck = duck_scene.instantiate() as Nigel
	add_child(duck)
	duck.arrived.connect(_arrived, CONNECT_ONE_SHOT)
	duck.approach(_route)
	set_physics_process(false)


func _arrived() -> void:
	stage = Stage.BESIDE
	set_physics_process(true)


func _in_view(camera: Camera3D) -> bool:
	var point: Vector3 = duck.model.head_position()
	if (point - observer.global_position).dot(-observer.global_basis.z) < 0.0:
		return false
	if observer.global_position.distance_to(point) > viewing_distance or not camera.is_position_in_frustum(point):
		return false
	var sight: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(camera.global_position, point, 1)
	return get_world_3d().direct_space_state.intersect_ray(sight).is_empty()


func restore_progress(saved: int, introduced: bool) -> void:
	if saved == Stage.WAITING:
		return
	if saved <= Stage.APPROACH:
		on_first_operation(&"village_pump")
		return
	duck = duck_scene.instantiate() as Nigel
	add_child(duck)
	duck.global_transform = $Route/Drink.global_transform
	stage = saved as Stage
	if stage < Stage.THANKS:
		stage = Stage.BESIDE
		set_physics_process(true)
		return
	_trail = NigelRoute.new(village, duck.global_position, duck.global_basis.z)
	_trail.record(dave)
	if stage < Stage.RESUME:
		duck.watch(observer)
		_remaining = 0.8
		set_physics_process(true)
		return
	duck.companion.recruit(dave, ray, hud, pump, _trail)
	duck.companion.set("_introduced", introduced)
	duck.settle()
	stage = Stage.DONE
	set_physics_process(false)
