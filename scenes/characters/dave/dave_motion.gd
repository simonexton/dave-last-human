class_name DaveMotion
extends DavePresentation

@export_range(1.0, 3.0, 0.05) var walk_cycle_metres: float = 1.95
@export_range(1.5, 4.0, 0.05) var sprint_cycle_metres: float = 2.75

@onready var hips: Node3D = %Hips
@onready var torso: Node3D = %Torso
@onready var head: Node3D = %Head
@onready var _legs: Array[Node3D] = [%LeftUpperLeg, %RightUpperLeg]
@onready var _knees: Array[Node3D] = [%LeftLowerLeg, %RightLowerLeg]
@onready var _feet: Array[Node3D] = [%LeftFoot, %RightFoot]
@onready var _arms: Array[Node3D] = [%LeftUpperArm, %RightUpperArm]
@onready var _elbows: Array[Node3D] = [%LeftForearm, %RightForearm]
@onready var _rest: float = hips.position.y
var _phase: float = 0.0
var _time: float = 0.0
var _stride: float = 0.0
var _run: float = 0.0
var _air: float = 0.0
var _landing: float = 0.0
var _blink: float = 2.5
var _grounded: bool = true
var _gesture: float = 0.0
var _use: Tween
var _pieces: Array[MeshInstance3D] = []


func _ready() -> void:
	grip = %RightGrip
	for node: Node in find_children("*", "MeshInstance3D"):
		_pieces.append(node as MeshInstance3D)


func _apply_fade(amount: float) -> void:
	for piece: MeshInstance3D in _pieces:
		piece.set_instance_shader_parameter(&"proximity_fade", amount)


func gesture(seconds: float) -> void:
	if _use:
		_use.kill()
	_use = create_tween().set_trans(Tween.TRANS_SINE)
	_use.tween_property(self, "_gesture", 1.0, seconds * 0.45)
	_use.tween_property(self, "_gesture", 0.0, seconds * 0.55)


func _pose(delta: float, speed: float, grounded: bool, walking_speed: float, sprint_speed: float) -> void:
	_time += delta
	var blend: float = 1.0 - exp(-14.0 * delta)
	_run = lerpf(_run, smoothstep(walking_speed, maxf(walking_speed + 0.01, sprint_speed), speed), blend)
	_stride = lerpf(_stride, minf(speed / walking_speed, 1.0) if grounded else 0.0, blend)
	_air = lerpf(_air, 0.0 if grounded else 1.0, blend)
	if grounded and not _grounded:
		_landing = _air
	_grounded = grounded
	_landing = move_toward(_landing, 0.0, delta * 5.0)
	_phase += TAU * speed * delta / lerpf(walk_cycle_metres, sprint_cycle_metres, _run)
	var swing: float = sin(_phase) * _stride
	var shift: float = sin(_time * 1.6) * (1.0 - _stride)
	hips.position.y = _rest - 0.046 * _landing - swing * swing * (0.082 + 0.052 * _run)
	hips.position.x = shift * 0.012
	torso.rotation = Vector3(-0.045 - _run * 0.14 + 0.012 * sin(_time * 2.6), -0.09 * swing, shift * 0.019)
	head.rotation = Vector3(0.035 + 0.02 * sin(_time), 0.07 * shift, -0.03 * shift)
	_blink -= delta
	if _blink < 0.0:
		_blink = randf_range(2.0, 5.0)
	var open: float = clampf(absf(_blink - 0.08) * 13.0, 0.04, 1.0)
	%LeftPupil.scale.y = open
	%RightPupil.scale.y = open
	for i: int in range(2):
		var side: float = 1.0 if i == 0 else -1.0
		var lift: float = maxf(0.0, side * cos(_phase)) * _stride
		var knee: float = lift * (0.72 + 0.46 * _run) + 0.68 * _landing + _air * (0.82 + side * 0.19)
		var thigh: float = swing * side * (0.47 + 0.17 * _run) + knee * 0.5 + _air * side * 0.17
		_legs[i].rotation.x = thigh
		_knees[i].rotation.x = -knee
		_feet[i].rotation.x = knee - thigh - lift * 0.23
		var use: float = _gesture if i == 1 else 0.0
		_arms[i].rotation.x = -side * swing * (0.34 + _run * 0.24) + _air * 0.27 + use * 0.7
		_elbows[i].rotation.x = 0.06 + _run * 0.54 + use * 0.5
