class_name DaveV2
extends DavePresentation

# Two full strides per clip. At phase zero the walk supports the left
# foot and the run supports the right.
const CYCLES: float = 2.0
const FingerGrip = preload("res://scenes/characters/dave/finger_grip.gd")
const DEFAULT_IDLE: StringName = &"standing_relax"
const RELAX: Animation = preload("res://assets/models/characters/dave/standing_relax.tres")
const LAUGH: Animation = preload("res://assets/models/characters/dave/laugh.tres")
const COMPLAIN: Animation = preload("res://assets/models/characters/dave/complain.tres")
const BENCH_CLIPS: Array[Animation] = [
	preload("res://assets/models/characters/dave/sit_down.tres"),
	preload("res://assets/models/characters/dave/sitting_idle.tres"),
	preload("res://assets/models/characters/dave/sitting_think.tres"),
	preload("res://assets/models/characters/dave/stand_up.tres"),
]
const SECONDARY_IDLE: Array[Animation] = [
	preload("res://assets/models/characters/dave/stretch.tres"),
]
const JUMP_CLIPS: Array[Animation] = [
	preload("res://assets/models/characters/dave/jump_start.tres"),
	preload("res://assets/models/characters/dave/jump_rise.tres"),
	preload("res://assets/models/characters/dave/jump_air.tres"),
	preload("res://assets/models/characters/dave/fall.tres"),
	preload("res://assets/models/characters/dave/jump_land.tres"),
	preload("res://assets/models/characters/dave/jump_land_heavy.tres"),
]
const LEGS: Array[String] = ["mixamorig_Left", "mixamorig_Right"]
# The source performs several hops. Use just the second crouch to landing.
const TAKEOFF: float = 0.45
const LANDING: float = 0.96

@export_group("Ground travel")
## Metres per second at 1x after the small stance correction.
@export_range(1.05, 1.35, 0.01) var walk_travel: float = 1.26
@export_range(3.1, 4.0, 0.05) var run_travel: float = 3.8

@export_group("Secondary idle")
@export_range(0.1, 120.0, 0.1, "suffix:s") var idle_delay_min: float = 15.0
@export_range(0.1, 120.0, 0.1, "suffix:s") var idle_delay_max: float = 30.0
@export_range(0.1, 180.0, 0.1, "suffix:s") var idle_repeat_min: float = 45.0
@export_range(0.1, 180.0, 0.1, "suffix:s") var idle_repeat_max: float = 90.0

@export_group("Jump")
@export var use_original_jump: bool = false
@export_range(0.1, 4.0, 0.1, "suffix:m/s") var soft_impact: float = 1.9
@export_range(4.2, 12.0, 0.1, "suffix:m/s") var heavy_impact: float = 5.3

@export_group("Playback")
@export_range(0.1, 3.0, 0.05) var idle_multiplier: float = 1.0
@export_range(0.1, 3.0, 0.05) var walk_multiplier: float = 1.0
@export_range(0.1, 3.0, 0.05) var run_multiplier: float = 1.0
@export_range(0.1, 3.0, 0.05) var jump_multiplier: float = 0.6
@export_range(0.0, 0.5, 0.01, "suffix:s") var ground_blend: float = 0.12
@export_range(0.0, 0.5, 0.01, "suffix:s") var jump_blend: float = 0.15

@export_range(0.05, 0.5, 0.01, "suffix:s") var reaction_blend: float = 0.22

@onready var animator: AnimationPlayer = $Visual/AnimationPlayer
@onready var skeleton: Skeleton3D = $Visual/Armature/Skeleton3D
@onready var _mesh: MeshInstance3D = skeleton.find_children("*", "MeshInstance3D", false, false)[0] as MeshInstance3D
var _close_fade: ShaderMaterial
var _random: RandomNumberGenerator = RandomNumberGenerator.new()
var _idle_delay: float = -1.0
var _idle_cooldown: float = 0.0
var _secondary: StringName
var _phase_time: float = 0.0
var _state: StringName
var _hips: int
var _fingers: FingerGrip = FingerGrip.new()
var _thighs: Array[int] = []
var _feet: Array[int] = []
var _sole: Array[Vector3] = []
var _stride_weight: float = 0.0
var _pelvis_offset: float = 0.0


func _ready() -> void:
	_prepare_clips()
	_hips = skeleton.find_bone("mixamorig_Hips")
	for prefix: String in LEGS:
		_thighs.append(skeleton.find_bone(prefix + "UpLeg"))
		_feet.append(skeleton.find_bone(prefix + "Foot"))
		var rest: Transform3D = skeleton.get_bone_global_rest(_feet.back())
		_sole.append(rest.basis.inverse() * Vector3.DOWN * rest.origin.y)
	var hand: BoneAttachment3D = BoneAttachment3D.new()
	skeleton.add_child(hand)
	hand.bone_name = &"mixamorig_RightHand"
	grip = $RightGrip
	grip.reparent(hand, false)
	# ToolDefinition offsets are in metres. Only the character uses import scale.
	grip.scale = Vector3.ONE / $Visual.scale.x
	_fingers.grip = grip
	_fingers.active = false
	skeleton.add_child(_fingers)
	_play(DEFAULT_IDLE, idle_multiplier)
	animator.advance(0.0)


func set_grip_pose(tool: ToolDefinition) -> void:
	_fingers.configure(tool)


func _prepare_clips() -> void:
	var library: AnimationLibrary = AnimationLibrary.new()
	var rest: Vector3 = skeleton.get_bone_rest(skeleton.find_bone("mixamorig_Hips")).origin
	for id: StringName in [&"idle", &"walk", &"run", &"jump"]:
		var clip: Animation = animator.get_animation(id).duplicate() as Animation
		clip.loop_mode = Animation.LOOP_NONE if id == &"jump" else Animation.LOOP_LINEAR
		var track: int = clip.find_track(^"Armature/Skeleton3D:mixamorig_Hips", Animation.TYPE_POSITION_3D)
		for key: int in clip.track_get_key_count(track):
			var hips: Vector3 = clip.track_get_key_value(track, key)
			# Remove horizontal offsets (especially run) and the authored jump arc.
			# Retain grounded bob and the compression of bent knees.
			hips.x = rest.x
			hips.z = rest.z
			if id == &"jump":
				hips.y = minf(hips.y, rest.y)
			clip.track_set_key_value(track, key, hips)
		library.add_animation(id, clip)
	library.add_animation(&"laugh", LAUGH)
	library.add_animation(DEFAULT_IDLE, RELAX)
	library.add_animation(&"complain", COMPLAIN)
	for clip: Animation in BENCH_CLIPS:
		library.add_animation(clip.resource_name, clip)
	for clip: Animation in SECONDARY_IDLE:
		library.add_animation(clip.resource_name, clip)
	for clip: Animation in JUMP_CLIPS:
		library.add_animation(clip.resource_name, clip)
	animator.remove_animation_library(&"")
	animator.add_animation_library(&"", library)


func turn_to_sit(start: float, angle: float, progress: float) -> void:
	# Alternate feet through short arcs. Counter-rotate the planted boot
	# relative to the pelvis, bending the moving knee for toe clearance.
	var lead: float = smoothstep(0.0, 0.5, progress)
	var trail: float = smoothstep(0.5, 1.0, progress)
	var middle: float = (lead + trail) * 0.5
	global_rotation.y = start + middle * angle
	for side: int in 2:
		var phase: float = lead if (side == 0) == (angle > 0.0) else trail
		var yaw: Basis = Basis(Vector3.UP, (phase - middle) * angle)
		var leg: int = skeleton.get_bone_parent(_feet[side])
		var hip: Transform3D = skeleton.get_bone_global_pose(_thighs[side])
		var knee: Transform3D = skeleton.get_bone_global_pose(leg)
		var foot: Transform3D = skeleton.get_bone_global_pose(_feet[side])
		var target: Vector3 = yaw * foot.origin
		target.y += 0.018 * sin(PI * phase) * minf(1.0, absf(angle) * 2.0)
		var axis: Vector3 = target - hip.origin
		var upper: Vector3 = knee.origin - hip.origin
		var lower: Vector3 = foot.origin - knee.origin
		var along: float = (upper.length_squared() - lower.length_squared() + axis.length_squared()) / (2.0 * axis.length())
		var bend: Vector3 = upper.slide(axis.normalized()).normalized()
		var thigh: Vector3 = axis.normalized() * along + bend * sqrt(maxf(0.0, upper.length_squared() - along * along))
		_set_orientation(_thighs[side], Basis(Quaternion(upper.normalized(), thigh.normalized())) * hip.basis)
		_set_orientation(leg, Basis(Quaternion(lower.normalized(), (axis - thigh).normalized())) * knee.basis)
		_set_orientation(_feet[side], yaw * foot.basis)


func bench_pose(clip: StringName, delta: float) -> float:
	_play(clip, 1.0)
	_idle_delay = -1.0
	animator.advance(delta)
	if not animator.is_playing():
		return 1.0
	return animator.current_animation_position / animator.current_animation_length


func update_secondary_idle(delta: float, allowed: bool) -> void:
	_idle_cooldown = maxf(0.0, _idle_cooldown - delta)
	if _state == _secondary:
		if not allowed or not animator.is_playing() or animator.current_animation_position >= animator.current_animation_length - reaction_blend:
			_play(DEFAULT_IDLE, idle_multiplier)
		return
	if not allowed or _state != DEFAULT_IDLE:
		_idle_delay = -1.0
		return
	if _idle_delay < 0.0:
		_idle_delay = _random.randf_range(idle_delay_min, maxf(idle_delay_min, idle_delay_max))
	_idle_delay = maxf(0.0, _idle_delay - delta)
	if _idle_delay <= 0.0 and _idle_cooldown <= 0.0:
		_secondary = SECONDARY_IDLE[_random.randi_range(0, SECONDARY_IDLE.size() - 1)].resource_name
		_play(_secondary, 1.0)


func _reaction(clip: StringName) -> bool:
	return clip == &"laugh" or clip == &"complain" or (clip != &"" and clip == _secondary)


func complain() -> bool:
	if _state != DEFAULT_IDLE and _state != _secondary:
		return false
	grip.hide()
	_play(&"complain", 1.0)
	return true


func celebrate_repair() -> void:
	grip.hide()
	_play(&"laugh", 1.0)


func cancel_celebration() -> void:
	super()
	_idle_delay = -1.0
	if _reaction(_state):
		_play(DEFAULT_IDLE, idle_multiplier)


func _pose(delta: float, speed: float, grounded: bool, walking_speed: float, sprint_speed: float) -> void:
	# Only the player drives poses. Menu Dave keeps automatic idle playback.
	if animator.callback_mode_process != AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL:
		animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	if _reaction(_state):
		if grounded and speed <= 0.08:
			animator.advance(delta)
			if not animator.is_playing() or (_state == &"complain" and animator.current_animation_position >= COMPLAIN.length - reaction_blend):
				cancel_celebration()
			return
		grip.show()
	if not use_original_jump and _jump_pose(delta, grounded, speed):
		_pelvis_offset = 0.0
		return
	if not grounded:
		_play(&"jump", jump_multiplier)
	elif speed <= 0.08:
		_play(DEFAULT_IDLE, idle_multiplier)
	elif speed > lerpf(walking_speed, sprint_speed, 0.2 if _state == &"run" else 0.32):
		_play(&"run", run_multiplier * speed / run_travel)
	else:
		_play(&"walk", walk_multiplier * speed / walk_travel)
	animator.advance(delta)
	_adjust_stance(delta)


func _jump_pose(delta: float, grounded: bool, speed: float) -> bool:
	var landing: bool = _state == &"jump_land" or _state == &"jump_land_heavy"
	if not grounded:
		var ascending: bool = _state == &"jump_start" or _state == &"jump_rise" or _state == &"jump_air"
		if vertical_speed > 0.0 and not ascending:
			_play(&"jump_start", 1.0)
		elif ascending and vertical_speed > 0.7:
			if _state == &"jump_start" and _phase_time >= 0.12:
				_play(&"jump_rise", 0.8)
		elif ascending and vertical_speed > -0.45:
			_play(&"jump_air", 1.0)
		elif _state != &"fall":
			_play(&"fall", 1.18)
			if not ascending:
				# A step off an edge skips the jump's tucked knees.
				animator.seek(0.25)
	elif landing_speed >= soft_impact:
		_play(&"jump_land_heavy" if landing_speed >= heavy_impact else &"jump_land", 1.0)
	elif not landing or (speed > 0.08 and _phase_time >= 0.05):
		return false
	elif _phase_time >= animator.current_animation_length - 0.08:
		return false
	# Hold the final pose for variable flight times without stopping the
	# player. A stopped AnimationPlayer loses its outgoing blend source.
	var remaining: float = animator.current_animation_length - animator.current_animation_position
	animator.advance(clampf((remaining - 0.0001) / animator.speed_scale, 0.0, delta))
	_phase_time += delta
	return true


func _play(next: StringName, rate: float) -> void:
	animator.speed_scale = rate
	if next == _state:
		return
	if _state == _secondary and _secondary != &"":
		_idle_cooldown = _random.randf_range(idle_repeat_min, maxf(idle_repeat_min, idle_repeat_max))
		_idle_delay = -1.0
	if next == &"jump":
		animator.play_section(next, TAKEOFF, LANDING, jump_blend)
	else:
		var changing_gait: bool = _moving(_state) and _moving(next)
		var phase: float = 0.0
		if changing_gait:
			phase = fposmod(animator.current_animation_position / animator.current_animation_length + 0.5 / CYCLES, 1.0)
		var blend: float = ground_blend
		if next == &"stand_up" and _state == &"sitting_think":
			blend = 0.34
		if _state == &"jump" or _state == &"fall" or _state.begins_with("jump_"):
			blend = jump_blend
		if next == &"jump_start":
			blend = 0.13
		elif next == &"fall":
			blend = 0.095
		elif next.begins_with("jump_"):
			blend = 0.05
		if _reaction(next) or (next == DEFAULT_IDLE and _reaction(_state)):
			blend = reaction_blend
		animator.play(next, blend)
		if changing_gait:
			animator.seek(phase * animator.current_animation_length, true)
	_stride_weight = 0.0
	_phase_time = 0.0
	_state = next


func _moving(clip: StringName) -> bool:
	return clip == &"walk" or clip == &"run"


func _support_phase(side: int, phase: float, running: bool) -> float:
	# Mid-support measured on the wrapped V2 at 24 fps. Run has two
	# slightly asymmetric 15-frame strides, walk two 28-frame strides.
	var centre: float = 0.5 * side
	if running:
		var frame: float = phase * 15.0
		if side == 0:
			centre = (8.25 if frame < 16.0 else 23.4) / 15.0
		else:
			centre = (15.5 if frame > 7.5 and frame < 23.0 else 0.0) / 15.0
	return wrapf(phase - centre, -0.5, 0.5)


func _set_orientation(bone: int, orientation: Basis) -> void:
	var parent: int = skeleton.get_bone_parent(bone)
	var local: Basis = skeleton.get_bone_global_pose(parent).basis.inverse() * orientation
	skeleton.set_bone_pose_rotation(bone, local.get_rotation_quaternion())


func _adjust_stance(delta: float) -> void:
	if not _moving(_state):
		_pelvis_offset = 0.0
		return
	_stride_weight = move_toward(_stride_weight, 1.0, delta / maxf(ground_blend, delta))
	var running: bool = _state == &"run"
	var cycle: float = animator.current_animation_length / CYCLES
	var phase: float = animator.current_animation_position / cycle
	var travel: float = run_travel if running else walk_travel
	var unit: float = skeleton.global_basis.get_scale().x
	var lift: float = 0.0
	var support: float = 0.0
	for side: int in 2:
		# Centre each stance at mid-support. Fade before the returning leg
		# swings through. The rig faces +Z, so the supporting boot moves -Z.
		var t: float = _support_phase(side, phase, running)
		var weight: float = 1.0 - smoothstep(0.15 if running else 0.24, 0.25 if running else 0.34, absf(t))
		if weight <= 0.0:
			continue
		var foot: Transform3D = skeleton.get_bone_global_pose(_feet[side])
		var thigh: Transform3D = skeleton.get_bone_global_pose(_thighs[side])
		var leg: Vector3 = foot.origin - thigh.origin
		var target: Vector3 = Vector3(0.018 if side == 0 else -0.018, 0.0, -0.105 if running else 0.025)
		target.z -= t * cycle * travel
		var shift: Vector3 = (target - (foot * _sole[side]) * unit).slide(Vector3.UP)
		var corrected: Vector3 = leg + shift.limit_length(0.085) * weight * _stride_weight / unit
		corrected.y = -sqrt(maxf(0.0, leg.length_squared() - corrected.x ** 2 - corrected.z ** 2))
		# Rotate about the hip, keeping knee bend, bone lengths and boot pitch.
		var swing: Basis = Basis(Quaternion(leg.normalized(), corrected.normalized()))
		var offset: Vector3 = corrected - leg
		_set_orientation(_thighs[side], swing * thigh.basis)
		_set_orientation(_feet[side], foot.basis)
		lift += offset.y * weight
		support += weight
	# Cross-fade support through double stance. Leave the airborne part
	# of the run free and limit sudden changes at heel strike.
	var clearance: float = (0.007 if running else 0.004) * _stride_weight / unit
	var target_y: float = clearance - lift / maxf(1.0, support)
	_pelvis_offset = lerpf(_pelvis_offset, target_y, 1.0 - exp(-55.0 * delta))
	var hips: Vector3 = skeleton.get_bone_pose_position(_hips)
	hips.y += _pelvis_offset
	skeleton.set_bone_pose_position(_hips, hips)


func _apply_fade(amount: float) -> void:
	# Instance transparency would blend the rear arm and backfaces through
	# the hoodie. Only override the V2 surface during a partial fade.
	if amount <= 0.0 or amount >= 1.0:
		_mesh.material_override = null
		return
	if not _close_fade:
		var source: StandardMaterial3D = _mesh.get_active_material(0) as StandardMaterial3D
		_close_fade = ShaderMaterial.new()
		_close_fade.shader = preload("res://scenes/characters/dave/close_fade.gdshader")
		_close_fade.set_shader_parameter(&"colour_map", source.albedo_texture)
		_close_fade.set_shader_parameter(&"normal_map", source.normal_texture)
		_close_fade.set_shader_parameter(&"roughness_metallic", source.roughness_texture)
	_close_fade.set_shader_parameter(&"fade", amount)
	_mesh.material_override = _close_fade
