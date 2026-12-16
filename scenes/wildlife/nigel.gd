class_name Nigel
extends Area3D

signal arrived

const NigelMotion = preload("res://scenes/characters/nigel/nigel_motion.gd")
const TARGET_SCALE: float = 0.8 # Preserve the existing inspection volumes and audio offsets.

@export_range(0.4, 1.14, 0.01) var speed: float = NigelMotion.Stride.APPROACH_SPEED
@export_range(1.0, 1.35, 0.01) var cadence: float = NigelMotion.Stride.APPROACH_RATE
@export_range(0.0, 3.0, 0.1) var curious_pause: float = 0.85
@export_range(1.0, 12.0, 0.1) var idle_interval: float = 4.5

@onready var model: NigelMotion = $Model
@onready var interaction: Interactable = $Interactable
@onready var ripple: MeshInstance3D = $Ripple
@onready var step: AudioStreamPlayer3D = $Audio/Step
@onready var head_target: CollisionShape3D = $HeadTarget

var observer: Node3D
var _route: Array[Marker3D] = []
var _index: int = 0
var _wait: float = 0.0
var _idle: bool = false
var _next_drink: bool = true
var _quiet: float = 12.0


func _ready() -> void:
	$Audio.scale = Vector3.ONE * TARGET_SCALE
	$BodyTarget.position *= TARGET_SCALE
	$BodyTarget.scale = Vector3.ONE * TARGET_SCALE
	head_target.scale = Vector3.ONE * TARGET_SCALE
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
	$Audio/Arrival.play()


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _index < _route.size() and _wait <= 0.0:
		_walk(delta)
	else:
		if _idle:
			_relax(delta)
		model.advance(delta)
	head_target.global_position = model.head_position()


func _walk(delta: float) -> void:
	if not model.stride:
		var points: PackedVector3Array = PackedVector3Array([global_position])
		while _index < _route.size():
			var marker: Marker3D = _route[_index]
			points.append(marker.global_position)
			if marker.is_in_group(&"curious_pause") or _index == _route.size() - 1:
				break
			_index += 1
		model.travel(points, rotation.y + PI, speed, cadence)
	model.advance(delta)
	global_position = model.stride.pose.origin
	rotation.y = model.stride.pose.basis.get_euler().y - PI
	if model.stride.landed:
		step.pitch_scale = randf_range(0.9, 1.15)
		step.play()
	if model.stride.finished:
		_index += 1
		if _index == _route.size():
			model.play(&"idle")
			arrived.emit()
		else:
			_wait = curious_pause
			model.play(&"curious_tilt")


func watch(target: Node3D) -> void:
	# The held stare turns towards local +X. Use a centred tilt on the other side.
	var local: Vector3 = model.to_local(target.global_position)
	model.play(&"judgement_stare" if local.x > 0.0 else &"curious_tilt")


func answer() -> void:
	$Audio/Response.play()


func settle() -> void:
	interaction.enabled = true
	set_collision_layer_value(3, true)
	_wait = idle_interval
	_next_drink = false
	_idle = true


func _relax(delta: float) -> void:
	_quiet -= delta
	if _wait > 0.0:
		return
	_wait = idle_interval * randf_range(0.7, 1.35)
	if _next_drink:
		model.play(&"drink")
	elif observer and randf() < 0.5:
		watch(observer)
	else:
		model.play(&"curious_tilt")
	if not _next_drink and _quiet <= 0.0:
		_quiet = randf_range(19.0, 38.0)
		$Audio/Idle.play()
	_next_drink = not _next_drink


func _sip() -> void:
	$Audio/Sip.pitch_scale = randf_range(0.9, 1.08)
	$Audio/Sip.play()
	ripple.global_position = model.to_global(Vector3(0, 0.301, 0.241))
	ripple.visible = true
	ripple.scale = Vector3.ONE * 0.18
	var wave: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	wave.tween_property(ripple, "scale", Vector3(0.85, 0.2, 0.38), 0.64)
	wave.tween_callback(ripple.hide)
