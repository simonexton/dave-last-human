class_name DaveV2
extends DavePresentation

# Ground speeds measured from planted toes at the wrapper's 1.75 m scale.
const WALK_METRES_PER_SECOND: float = 1.1
const RUN_METRES_PER_SECOND: float = 3.8
# The source performs several hops. Use just the second crouch to landing.
const TAKEOFF: float = 0.45
const LANDING: float = 0.96

@export_group("Playback")
@export_range(0.1, 3.0, 0.05) var idle_multiplier: float = 1.0
@export_range(0.1, 3.0, 0.05) var walk_multiplier: float = 1.0
@export_range(0.1, 3.0, 0.05) var run_multiplier: float = 1.0
@export_range(0.1, 3.0, 0.05) var jump_multiplier: float = 0.6
@export_range(0.0, 0.5, 0.01, "suffix:s") var ground_blend: float = 0.18
@export_range(0.0, 0.5, 0.01, "suffix:s") var jump_blend: float = 0.15

@onready var animator: AnimationPlayer = $Visual/AnimationPlayer
@onready var skeleton: Skeleton3D = $Visual/Armature/Skeleton3D
@onready var _mesh: MeshInstance3D = skeleton.find_children("*", "MeshInstance3D", false, false)[0] as MeshInstance3D
var _state: StringName


func _ready() -> void:
	_prepare_clips()
	var hand: BoneAttachment3D = BoneAttachment3D.new()
	skeleton.add_child(hand)
	hand.bone_name = &"mixamorig_RightHand"
	grip = $RightGrip
	grip.reparent(hand, false)
	# ToolDefinition offsets are in metres. Only the character uses import scale.
	grip.scale = Vector3.ONE / $Visual.scale.x
	_play(&"idle", idle_multiplier)
	animator.advance(0.0)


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
	animator.remove_animation_library(&"")
	animator.add_animation_library(&"", library)


func _pose(_delta: float, speed: float, grounded: bool, walking_speed: float, sprint_speed: float) -> void:
	if not grounded:
		_play(&"jump", jump_multiplier)
	elif speed <= 0.08:
		_play(&"idle", idle_multiplier)
	elif speed > lerpf(walking_speed, sprint_speed, 0.4 if _state == &"run" else 0.55):
		_play(&"run", run_multiplier * speed / RUN_METRES_PER_SECOND)
	else:
		_play(&"walk", walk_multiplier * speed / WALK_METRES_PER_SECOND)


func _play(next: StringName, rate: float) -> void:
	animator.speed_scale = rate
	if next == _state:
		return
	if next == &"jump":
		animator.play_section(next, TAKEOFF, LANDING, jump_blend)
	else:
		animator.play(next, jump_blend if _state == &"jump" else ground_blend)
	_state = next


func _apply_fade(amount: float) -> void:
	_mesh.transparency = amount
