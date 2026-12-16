class_name MallardModel
extends Node3D

signal sip

@export_range(0.12, 0.32, 0.01) var step_length: float = 0.21
@export_range(0.0, 0.3, 0.01) var sway: float = 0.13
@export_range(0.3, 2.0, 0.05) var drink_speed: float = 1.0

@onready var body: Node3D = $Body
@onready var head: Node3D = $Head
@onready var neck: Node3D = $Neck
@onready var tip: Node3D = $Head/Beak/Tip
@onready var jaw: Node3D = $Head/Beak/Jaw
@onready var tail: Node3D = $Body/Tail
@onready var left: Node3D = $LeftFoot
@onready var right: Node3D = $RightFoot
@onready var eyes: Array[Node3D] = [$Head/LeftEye, $Head/RightEye]

var aim: Vector3 = Vector3.ZERO
var drinking: bool = false
var _lean: float = 0.0
var _pitch: float = 0.0
var _phase: float = 0.0
var _weight: float = 0.0
var _time: float = 0.0
var _blink: float = 2.0
var _wiggle: float = 3.0
var _reach: Vector3
var _drink_pitch: float
var _rim_lift: float = 0.0


func configure_size(factor: float) -> void:
	scale = Vector3.ONE * factor
	# The trough surface stays 49 cm above the apron regardless of duck size.
	# Keep the crown above the rim and angle the shorter bill further down.
	_drink_pitch = -0.82 - (1.0 - scale.y) * 0.75
	var tip_offset: Vector3 = head.to_local(tip.global_position).rotated(Vector3.RIGHT, _drink_pitch)
	_reach = Vector3(0, 0.493 / scale.y - tip_offset.y, -0.51 - (1.0 - scale.y) * 0.49)


func approach_rim(distance: float) -> void:
	# Lead with the head raised so the shorter duck clears the lip before leaning.
	_rim_lift = (1.0 - smoothstep(0.05, 0.55, distance)) * (1.0 - scale.y) * 0.55


func stride(distance: float) -> bool:
	var before: int = floori(_phase)
	_phase += distance / step_length
	return floori(_phase) != before


func _foot(foot: Node3D, phase: float) -> void:
	var cycle: float = fposmod(phase, 2.0)
	# The planted foot travels back exactly as far as the root moves forward.
	var offset: float = cycle if cycle < 1.0 else 1.0 - smoothstep(1.0, 2.0, cycle)
	foot.position.z = (offset - 0.5) * step_length * _weight
	foot.position.y = maxf(0.0, -sin(PI * cycle)) * 0.075 * _weight


func pose(delta: float, walking: bool) -> void:
	_time += delta
	_weight = move_toward(_weight, 1.0 if walking else 0.0, delta * 7.0)
	_foot(left, _phase)
	_foot(right, _phase + 1.0)
	var rock: float = sin(_phase * PI) * _weight
	var lift: float = sin(_time * 2.9) * 0.006 + absf(rock) * 0.022
	body.position.y = 0.36 + lift + _lean * 0.038
	body.rotation = Vector3(-0.19 * _lean, 0, sway * rock)
	$Body/LeftWing.rotation.x = 0.08 * rock
	$Body/RightWing.rotation.x = -0.08 * rock

	var rest: Vector3 = Vector3(0, 0.765 + lift + _rim_lift, -0.23 - absf(rock) * 0.04)
	head.position = rest.lerp(_reach, _lean)
	head.position.y = lerpf(rest.y, _reach.y, smoothstep(0.0, 0.4, _lean))
	var gaze: Vector3 = Vector3(_pitch, 0, 0) if drinking else aim
	head.rotation = head.rotation.lerp(gaze, minf(1.0, 9.0 * delta))
	if drinking and _lean > 0.95:
		head.rotation = gaze
	# Stretch the neck between breast and skull while reaching over the rim.
	var base: Vector3 = body.position + Vector3(0, 0.1, -0.18)
	neck.position = base.lerp(head.position, 0.46)
	neck.rotation.x = atan2(head.position.z - base.z, head.position.y - base.y)
	neck.scale.y = base.distance_to(head.position) / 0.31

	_blink -= delta
	if _blink <= 0.0:
		_blink = randf_range(2.2, 5.8)
	for eye: Node3D in eyes:
		eye.scale.y = clampf(absf(_blink - 0.08) * 13.0, 0.06, 1.0)
	_wiggle -= delta
	if _wiggle <= 0.0:
		_wiggle = randf_range(4.0, 9.0)
	tail.rotation.y = sin(_wiggle * 24.0) * 0.3 * (1.0 - smoothstep(0.0, 0.55, _wiggle))


func drink() -> void:
	if drinking:
		return
	drinking = true
	aim = Vector3.ZERO
	var motion: Tween = create_tween().set_speed_scale(drink_speed)
	motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	motion.tween_property(self, "_lean", 1.0, 0.54)
	motion.tween_property(self, "_pitch", _drink_pitch, 0.43)
	motion.tween_callback(_touch_water)
	motion.tween_interval(0.28)
	motion.tween_property(self, "_pitch", 0.0, 0.36)
	motion.tween_property(self, "_lean", 0.0, 0.43)
	motion.parallel().tween_property(self, "_pitch", 0.31, 0.47)
	motion.tween_interval(0.25)
	motion.tween_property(self, "_pitch", 0.0, 0.38)
	motion.tween_callback(func() -> void: drinking = false)


func _touch_water() -> void:
	head.rotation.x = _pitch
	sip.emit()


func quack() -> void:
	var motion: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	motion.tween_property(jaw, "rotation:x", -0.34, 0.08)
	motion.tween_interval(0.14)
	motion.tween_property(jaw, "rotation:x", 0.0, 0.14)
