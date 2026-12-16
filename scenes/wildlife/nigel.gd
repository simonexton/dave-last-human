class_name Nigel
extends Area3D

signal arrived

var observer: Node3D

## Set to 1.0 to restore the original size and drinking stance.
@export_range(0.8, 1.0, 0.01) var visual_scale: float = 0.8
@export_range(0.4, 1.8, 0.05) var speed: float = 1.14
@export_range(1.0, 9.0, 0.1) var turn_speed: float = 4.2
@export_range(0.0, 3.0, 0.1) var curious_pause: float = 0.85
@export_range(1.0, 12.0, 0.1) var idle_interval: float = 4.5

@onready var model: MallardModel = $Model
@onready var interaction: Interactable = $Interactable
@onready var ripple: MeshInstance3D = $Ripple
@onready var step: AudioStreamPlayer3D = $Audio/Step
@onready var head_target: CollisionShape3D = $HeadTarget

var _route: Array[Marker3D] = []
var _index: int = 0
var _wait: float = 0.0
var _idle: bool = false
var _next_drink: bool = true
var _quiet: float = 12.0


func _ready() -> void:
	model.configure_size(visual_scale)
	$Audio.scale = model.scale
	$BodyTarget.position *= visual_scale
	$BodyTarget.scale = model.scale
	head_target.scale = model.scale
	model.sip.connect(_sip)


func approach(markers: Array[Marker3D]) -> void:
	_route = markers
	global_position = markers[0].global_position
	look_at(markers[1].global_position)
	_index = 1
	_wait = 0.45
	# Dave can reach the far side of the wall during the pump observation.
	var reveal: Tween = create_tween().set_parallel()
	for node: Node in model.find_children("*", "GeometryInstance3D", true, false):
		var mesh: GeometryInstance3D = node as GeometryInstance3D
		mesh.transparency = 1.0
		reveal.tween_property(mesh, "transparency", 0.0, _wait)
	model.quack()
	$Audio/Arrival.play()


func _physics_process(delta: float) -> void:
	_wait -= delta
	var walking: bool = false
	if _index < _route.size() and _wait <= 0.0:
		walking = _walk(delta)
	elif _idle:
		_relax(delta)
	model.pose(delta, walking)
	head_target.position = model.position + model.head.position * visual_scale


func _walk(delta: float) -> bool:
	model.aim = Vector3.ZERO
	var goal: Marker3D = _route[_index]
	var destination: Vector3 = goal.global_position
	if _index == _route.size() - 1:
		# Close the gap left by the smaller chest along the last approach.
		var forward: Vector3 = destination - _route[_index - 1].global_position
		forward.y = 0.0
		destination += forward.normalized() * 0.35 * (1.0 - visual_scale)
		model.approach_rim(global_position.distance_to(destination))
	var offset: Vector3 = destination - global_position
	var yaw: float = atan2(-offset.x, -offset.z)
	rotation.y = rotate_toward(rotation.y, yaw, turn_speed * delta)
	var alignment: float = maxf(0.0, cos(yaw - rotation.y))
	var distance: float = minf(offset.length(), speed * delta * alignment)
	global_position += offset.normalized() * distance
	if model.stride(distance / visual_scale):
		step.pitch_scale = randf_range(0.9, 1.15)
		step.play()
	if global_position.is_equal_approx(destination):
		_index += 1
		if _index == _route.size():
			arrived.emit()
		elif goal.is_in_group(&"curious_pause"):
			_wait = curious_pause
			model.aim = Vector3(0.08, 0.48, 0.24)
	return distance > 0.0


func watch(target: Node3D) -> void:
	var local: Vector3 = model.to_local(target.global_position) - model.head.position
	model.aim = Vector3(clampf(local.angle_to(Vector3.DOWN) - PI / 2.0, 0, 0.55),
			clampf(atan2(-local.x, -local.z), -1.55, 1.55), 0.19)


func answer() -> void:
	model.quack()
	$Audio/Response.play()


func settle() -> void:
	interaction.enabled = true
	set_collision_layer_value(3, true)
	_wait = idle_interval
	_next_drink = false
	_idle = true


func _relax(delta: float) -> void:
	_quiet -= delta
	if model.drinking or _wait > 0.0:
		return
	_wait = idle_interval * randf_range(0.7, 1.35)
	if _next_drink:
		model.drink()
	elif observer and randf() < 0.5:
		watch(observer)
	else:
		model.aim = Vector3(0.08, randf_range(-1.2, 1.2), randf_range(-0.23, 0.23))
	if not _next_drink and _quiet <= 0.0:
		_quiet = randf_range(19.0, 38.0)
		model.quack()
		$Audio/Idle.play()
	_next_drink = not _next_drink


func _sip() -> void:
	$Audio/Sip.pitch_scale = randf_range(0.9, 1.08)
	$Audio/Sip.play()
	ripple.global_position = model.tip.global_position + Vector3.UP * 0.005
	ripple.visible = true
	ripple.scale = Vector3.ONE * 0.18
	var wave: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	wave.tween_property(ripple, "scale", Vector3(1, 0.2, 1), 0.64)
	wave.tween_callback(ripple.hide)
