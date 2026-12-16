extends CharacterBody3D

@export_group("Movement")
@export_range(0.1, 10.0, 0.1) var walk_speed: float = 3.6
@export_range(0.1, 15.0, 0.1) var sprint_speed: float = 6.0
@export_range(1.0, 60.0) var acceleration: float = 20.0
@export_range(1.0, 60.0) var deceleration: float = 26.0
@export_range(0.0, 1.0) var air_control: float = 0.25
@export_range(0.1, 2.0, 0.05) var jump_height: float = 0.85

@export_group("View")
## Degrees per pixel of mouse movement.
@export_range(0.01, 1.0, 0.01) var mouse_sensitivity: float = 0.1
@export_range(50.0, 110.0) var camera_fov: float = 75.0
@export_range(1.0, 1.75, 0.01) var eye_height: float = 1.65

@onready var pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D


func _ready() -> void:
	pivot.position.y = eye_height
	camera.fov = camera_fov
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event.is_action_pressed(&"capture_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		var look: Vector2 = motion.screen_relative * deg_to_rad(mouse_sensitivity)
		rotate_y(-look.x)
		pivot.rotation.x = clampf(pivot.rotation.x - look.y, deg_to_rad(-89.0), deg_to_rad(89.0))


func _physics_process(delta: float) -> void:
	var gravity: Vector3 = get_gravity()
	if not is_on_floor():
		velocity += gravity * delta
	elif Input.is_action_just_pressed(&"jump"):
		velocity.y = sqrt(2.0 * gravity.length() * jump_height)

	var axis: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var direction: Vector3 = basis * Vector3(axis.x, 0.0, axis.y)
	var speed: float = sprint_speed if Input.is_action_pressed(&"sprint") else walk_speed
	var rate: float = deceleration if axis.is_zero_approx() else acceleration
	if not is_on_floor():
		rate *= air_control
	var horizontal: Vector2 = Vector2(velocity.x, velocity.z)
	horizontal = horizontal.move_toward(Vector2(direction.x, direction.z) * speed, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	move_and_slide()
