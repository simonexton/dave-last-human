class_name ToolPresentation
extends Node3D

signal contact

const LOWERED: Vector3 = Vector3(0.06, -0.62, 0.0)
const REFERENCE_FOV: float = 75.0

@export var player: CharacterBody3D
@export var sway_enabled: bool = true
@export_range(0.0, 0.04, 0.001) var sway_amount: float = 0.009
@export_range(0.05, 0.5, 0.01) var switch_time: float = 0.16

@onready var camera: Camera3D = get_parent() as Camera3D
@onready var lift: Node3D = $Lift
@onready var grip: Node3D = $Lift/Grip

var focused_use: bool = false
var _tool: ToolDefinition
var _model: Node3D
var _animation: Tween
var _using: bool = false
var _time: float = 0.0
var _stride: float = 0.0
var _amplitude: float = 0.0


func show_tool(tool: ToolDefinition) -> void:
	_using = false
	focused_use = false
	if _animation:
		_animation.kill()
	_animation = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _model:
		_animation.tween_property(lift, "position", LOWERED, switch_time)
	_animation.tween_callback(_replace.bind(tool))
	if tool:
		_animation.tween_property(lift, "position", Vector3.ZERO, switch_time)


func _replace(tool: ToolDefinition) -> void:
	if _model:
		_model.queue_free()
		_model = null
	_tool = tool
	lift.position = LOWERED
	if tool:
		_model = tool.held_model.instantiate() as Node3D
		grip.add_child(_model)
		# Keep the miniature from casting a second, tiny shadow on nearby scenery.
		for node: Node in _model.find_children("*", "GeometryInstance3D", true, false):
			var geometry: GeometryInstance3D = node as GeometryInstance3D
			geometry.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_model.scale = tool.scale
		_pose(0.0)


func busy() -> bool:
	return _animation != null and _animation.is_running()


func try_use() -> bool:
	if not _model or _animation.is_running():
		return false
	_using = true
	_animation = create_tween()
	_animation.tween_method(_pose, 0.0, 0.5, _tool.use_duration * 0.5)
	_animation.tween_callback(contact.emit)
	_animation.tween_method(_pose, 0.5, 1.0, _tool.use_duration * 0.5)
	_animation.tween_callback(_finish_use)
	return true


func cancel_use() -> void:
	# A tool switch uses the same tween slot and must be allowed to finish.
	if _using:
		_animation.kill()
		_finish_use()
		_pose(0.0)


func _finish_use() -> void:
	_using = false
	focused_use = false


func _pose(progress: float) -> void:
	var reach: float = sin(PI * progress) ** 2
	var offset: Vector3 = Vector3.ZERO
	var angles: Vector3 = Vector3.ZERO
	match _tool.motion:
		ToolDefinition.Motion.TWIST:
			offset = Vector3(-0.13, 0.07, -0.11) * reach
			if focused_use and _tool.working_point.is_zero_approx():
				offset.x -= 0.31 * reach
				offset.y -= 0.045 * reach
			angles.z = -42.0 * sin(PI * smoothstep(0.22, 1.0, progress))
			angles.y = -18.0 * reach
		ToolDefinition.Motion.SWEEP:
			var sweep: float = sin(TAU * progress) * sin(PI * progress)
			offset = Vector3(-0.04 * reach - 0.04 * sweep, 0.05 * reach, -0.05 * reach)
			angles.z = 23.0 * sweep
			if focused_use:
				offset.x -= 0.21 * reach
		ToolDefinition.Motion.APPLY:
			offset = Vector3(-0.14, 0.08, -0.16) * reach
			angles.x = -22.0 * reach
		ToolDefinition.Motion.RAISE:
			offset = Vector3(-0.265, 0.085, 0.19) * reach
			angles.x = -32.0 * reach
	grip.position = _tool.position_offset + offset
	grip.rotation_degrees = _tool.rotation_offset + angles
	if focused_use and _tool.motion == ToolDefinition.Motion.TWIST and not _tool.working_point.is_zero_approx():
		# Approach from below, then rotate about the jaw gap through contact.
		var engage: float = smoothstep(0.0, 0.38, progress) * (1.0 - smoothstep(0.72, 1.0, progress))
		var approach: float = smoothstep(0.0, 0.6, engage)
		var seat: float = smoothstep(0.45, 1.0, engage)
		var centre: Vector3 = -(grip.basis * (_tool.working_point * _tool.scale))
		centre -= grip.basis * Vector3(0.024, 0.06, 0.0) * (1.0 - seat)
		centre.z = grip.position.z
		grip.position = grip.position.lerp(centre, approach)
		grip.position.y -= 0.055 * sin(PI * approach)


func _process(delta: float) -> void:
	if not _model:
		return
	# Miniature camera-space models stay inside the player's collision radius.
	var framing: float = tan(deg_to_rad(camera.fov * 0.5)) / tan(deg_to_rad(REFERENCE_FOV * 0.5))
	scale = Vector3(framing, framing, 1.0) * 0.30
	_time += delta
	var speed: float = Vector2(player.velocity.x, player.velocity.z).length()
	var walking: bool = sway_enabled and player.is_on_floor() and speed > 0.1
	_amplitude = move_toward(_amplitude, sway_amount if walking else 0.0, delta * 0.06)
	_stride += delta * speed * 2.2
	position = Vector3(sin(_stride), cos(_stride * 2.0) * 0.65, 0.0) * _amplitude * scale.x
	position.y += sin(_time * 1.9) * 0.0025 * scale.y
