extends Node

@onready var dirt: Node3D = $"../Dirt"
@onready var web: Node3D = $"../Web"
@onready var small_web: Node3D = $"../SmallWeb"
@onready var dust: CPUParticles3D = $"../Dust"
@onready var head: Node3D = $"../Bolt/Head"
@onready var handle: Node3D = $"../Handle"
@onready var collision: CollisionShape3D = $"../HandleCollision"
@onready var droop: float = handle.rotation.z

var _sizes: Array[Vector3] = []
var _dust_time: float = 0.0
var _turn: Tween


func _ready() -> void:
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
	_shrink(small_web, smoothstep(0.05, 0.42, fraction))
	_shrink(web, smoothstep(0.36, 0.85, fraction))
	dust.emitting = true
	_dust_time = 0.08
	set_process(true)


func _shrink(node: Node3D, progress: float) -> void:
	node.visible = progress < 1.0
	node.scale = Vector3.ONE * maxf(0.01, 1.0 - progress)


func _process(delta: float) -> void:
	_dust_time -= delta
	if _dust_time <= 0.0:
		dust.emitting = false
		set_process(false)


func _tighten(fraction: float) -> void:
	if _turn:
		_turn.kill()
	_turn = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_turn.tween_property(head, "rotation:z", -PI * 1.5 * fraction, 0.22)
	_turn.tween_property(head, "position:z", -0.06 * fraction, 0.22)
	_turn.tween_property(handle, "rotation:z", droop * (1.0 - fraction), 0.22)
	_turn.tween_property(collision, "rotation:z", droop * (1.0 - fraction), 0.22)
	_turn.tween_property(collision, "position:y", handle.position.y + 0.44 * sin(droop * (1.0 - fraction)), 0.22).from_current()
