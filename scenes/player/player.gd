extends CharacterBody3D

signal pause_requested

@export_group("Character")
@export var character_scene: PackedScene
@export var use_placeholder: bool = false

@export_group("Movement")
@export_range(0.1, 10.0, 0.1) var walk_speed: float = 2.6
@export_range(0.1, 15.0, 0.1) var sprint_speed: float = 5.5
@export_range(1.0, 60.0) var acceleration: float = 16.0
@export_range(1.0, 60.0) var deceleration: float = 32.0
@export_range(1.0, 60.0) var turn_acceleration: float = 36.0
@export_range(0.0, 0.85, 0.05) var speed_easing: float = 0.45
@export_range(0.0, 1.0) var air_control: float = 0.25
@export_range(0.1, 2.0, 0.05) var jump_height: float = 0.85

@export_range(0.0, 0.3, 0.01, "suffix:s") var coyote_time: float = 0.12
@export_range(0.0, 0.3, 0.01, "suffix:s") var jump_buffer: float = 0.12

@export_group("View")
## Degrees per pixel of mouse movement.
@export_range(0.01, 1.0, 0.01) var mouse_sensitivity: float = 0.1
@export_range(50.0, 110.0) var camera_fov: float = 75.0
@export_range(1.0, 1.75, 0.01) var eye_height: float = 1.65

@onready var pivot: OrbitCamera = $CameraPivot
@onready var perspective: PlayerPerspective = $Perspective
@onready var seating: BenchSession = $Seating
var dave: DavePresentation
var _grace: float = 0.0
var _queued: float = 0.0


func _enter_tree() -> void:
	if dave:
		return
	var scene: PackedScene = preload("res://scenes/characters/dave/dave_placeholder.tscn") if use_placeholder else character_scene
	dave = scene.instantiate() as DavePresentation
	dave.name = "Dave"
	add_child(dave)


func _ready() -> void:
	perspective.configure(eye_height, camera_fov)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"release_mouse"):
		get_viewport().set_input_as_handled()
		pause_requested.emit()
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		var relative: Vector2 = motion.screen_relative * (Preferences.values["sensitivity"] * 0.01)
		if Preferences.values["invert"]:
			relative.y *= -1.0
		pivot.look(relative, mouse_sensitivity)


func _physics_process(delta: float) -> void:
	if seating.active():
		_queued = 0.0
		_grace = 0.0
		seating.advance(delta, walk_speed, sprint_speed)
		return
	var gravity: Vector3 = get_gravity()
	var grounded: bool = is_on_floor()
	# SceneFade consumes events, but held actions are also polled directly.
	var loading: bool = Adventure.player == self and (Adventure.restoring or SceneFade.busy)
	var pressed: bool = not loading and Input.is_action_just_pressed(&"jump")
	if pressed:
		_queued = jump_buffer
	var launch: bool = (pressed or _queued > 0.0) and (grounded or _grace > 0.0)
	if launch:
		velocity.y = sqrt(2.0 * gravity.length() * jump_height)
		_grace = 0.0
		_queued = 0.0
	elif not grounded:
		velocity += gravity * delta
		_grace = maxf(0.0, _grace - delta)
	_queued = maxf(0.0, _queued - delta)

	var axis: Vector2 = Vector2.ZERO if loading else Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var direction: Vector3 = basis * Vector3(axis.x, 0.0, axis.y)
	var speed: float = sprint_speed if Input.is_action_pressed(&"sprint") else walk_speed
	var horizontal: Vector2 = Vector2(velocity.x, velocity.z)
	var target: Vector2 = Vector2(direction.x, direction.z) * speed
	var rate: float = acceleration
	if not grounded or launch:
		# Carry takeoff velocity through a released stick/key. Steer with input.
		rate = 0.0 if target.is_zero_approx() else air_control * acceleration
	else:
		# Brake into reversals without making normal starts equally abrupt.
		if target.is_zero_approx() or horizontal.length() > target.length():
			rate = deceleration
		if not target.is_zero_approx() and not horizontal.is_zero_approx():
			var alignment: float = horizontal.normalized().dot(target.normalized())
			rate = lerpf(rate, turn_acceleration, 1.0 - smoothstep(0.0, 1.0, alignment))
		var remaining: float = horizontal.distance_to(target)
		rate *= lerpf(1.0 - speed_easing, 1.0, smoothstep(0.0, speed * 0.5, remaining))
	horizontal = horizontal.move_toward(target, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	var incoming: float = velocity.y
	move_and_slide()
	if grounded and not launch and not is_on_floor():
		_grace = coyote_time
	var impact: float = maxf(0.0, -incoming) if not grounded and is_on_floor() else 0.0
	dave.global_position = global_position
	dave.animate(delta, get_real_velocity(), is_on_floor(), walk_speed, sprint_speed, velocity.y, impact)
