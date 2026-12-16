extends Node3D

## Live instances only. The F6 scene drives the same imported player independently.
signal sip

const CONTACT: float = 26.0 / 24.0 # Frame 27, first source frame is 1.
const SWALLOW: float = 10.0 / 24.0
const Stride = preload("res://scenes/characters/nigel/nigel_stride.gd")

@onready var player: AnimationPlayer = $Visual/AnimationPlayer
@onready var rig: Skeleton3D = $Visual/Nigel_Rig/Skeleton3D
@onready var _head: int = rig.find_bone("head")

var stride: Stride
var _hold: float = 0.0
var _reward: bool = false


func _ready() -> void:
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	play(&"idle", 0.0)


func head_position() -> Vector3:
	return rig.to_global(rig.get_bone_global_pose(_head).origin)


func travel(points: PackedVector3Array, heading: float, speed: float, rate: float,
		turn: float = 0.0) -> void:
	_hold = 0.0
	_reward = false
	stride = Stride.new(points, heading, speed, player, rig, rate, turn)


func play(clip: StringName, blend: float = 0.16, rate: float = 1.0) -> void:
	if stride:
		stride.release(rig)
		stride = null
	if player.assigned_animation == clip and (player.is_playing() or _hold > 0.0):
		return
	_hold = 0.0
	_reward = false
	player.play(clip, blend, rate)
	player.advance(0.0)


func drink() -> void:
	play(&"drink")
	_reward = true


## One scene-local clock. No queued callbacks survive a clip change or scene exit.
func advance(delta: float) -> void:
	if stride and not stride.finished:
		stride.advance(delta, player, rig)
		return
	if _hold > 0.0 and player.assigned_animation == &"drink":
		_hold -= delta
		if _hold <= 0.0:
			play(&"tail_wiggle", 0.0)
		return
	if not player.is_playing():
		play(&"idle")
		return
	var drinking: bool = player.current_animation == &"drink"
	var before: float = player.current_animation_position
	player.advance(delta)
	if drinking and before < CONTACT and player.current_animation_position >= CONTACT:
		sip.emit()
	if not player.is_playing():
		if drinking and _reward:
			_hold = SWALLOW
		else:
			play(&"idle")
