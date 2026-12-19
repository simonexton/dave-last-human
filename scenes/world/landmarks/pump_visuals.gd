class_name PumpVisuals
extends Node

const DROOP: float = -0.28

@onready var dirt: Node3D = $"../Dirt"
@onready var web: Node3D = $"../Web"
@onready var small_web: Node3D = $"../SmallWeb"
@onready var dust: CPUParticles3D = $"../Dust"
@onready var head: Node3D = $"../Model/Casting/RepairBolt"
@onready var handle: Node3D = $"../Model/Casting/LeverPivot"
@onready var collision: CollisionShape3D = $"../HandleCollision"
@onready var seated_z: float = head.position.z

var _sizes: Array[Vector3] = []
var _dust_time: float = 0.0
var _turn: Tween


func _ready() -> void:
	set_stroke(DROOP)
	head.position.z += 0.004
	for child: Node in dirt.get_children():
		_sizes.append((child as Node3D).scale)
	set_process(false)


func show_progress(step_id: StringName, fraction: float) -> void:
	match step_id:
		&"clean":
			_clean(fraction)
		&"tighten":
			_tighten(fraction)


func _clean(fraction: float) -> void:
	for i: int in range(_sizes.size()):
		var patch: Node3D = dirt.get_child(i) as Node3D
		var start: float = 0.78 * i / (_sizes.size() - 1)
		var remaining: float = 1.0 - smoothstep(start, start + 0.22, fraction)
		patch.visible = remaining > 0.01
		patch.scale = _sizes[i] * maxf(remaining, 0.01)
	_shrink(small_web, 0.56, smoothstep(0.05, 0.42, fraction))
	_shrink(web, 0.46, smoothstep(0.36, 0.85, fraction))
	if not Preferences.values["reduced"]:
		# Follow the patch being removed and let the last puff settle at the bolt.
		var index: int = clampi(roundi((fraction - 0.11) * (_sizes.size() - 1) / 0.78), 0, _sizes.size() - 1)
		var patch: Node3D = dirt.get_child(index) as Node3D
		dust.global_position = patch.global_position
		dust.emitting = true
		_dust_time = 0.16 if fraction >= 1.0 else 0.07
		set_process(true)


func _shrink(node: Node3D, size: float, progress: float) -> void:
	node.visible = progress < 1.0
	node.scale = Vector3.ONE * size * maxf(0.01, 1.0 - progress)


func _process(delta: float) -> void:
	_dust_time -= delta
	if _dust_time <= 0.0:
		dust.emitting = false
		set_process(false)


func _tighten(fraction: float) -> void:
	if _turn:
		_turn.kill()
	_turn = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_turn.tween_property(head, "rotation:z", -deg_to_rad(42.0 * 3.0) * fraction, 0.22)
	_turn.tween_property(head, "position:z", seated_z + 0.004 * (1.0 - fraction), 0.22)
	_turn.tween_method(set_stroke, handle.rotation.z, DROOP * (1.0 - fraction), 0.22)


func set_stroke(angle: float) -> void:
	handle.rotation.z = angle
	# Follow the curved arm's chord through repair and all three operating strokes.
	collision.global_transform = handle.global_transform * Transform3D(
		Basis(Vector3.BACK, -0.26), Vector3(0.365, -0.075, 0.0)
	)


func restore_progress(clean: float, turns: int) -> void:
	if clean > 0.0:
		_clean(clean)
		dust.emitting = false
		set_process(false)
	var fraction: float = turns / 3.0
	head.rotation.z = -deg_to_rad(126.0) * fraction
	head.position.z = seated_z + 0.004 * (1.0 - fraction)
	set_stroke(DROOP * (1.0 - fraction))
