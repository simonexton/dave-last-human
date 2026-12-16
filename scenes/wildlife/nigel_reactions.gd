extends Node

## Only accept events after the scripted exchange. The companion controller
## grants playback time when stationary, so no signal can interrupt a step.
const RepairInput = preload("res://scenes/player/repair_input.gd")
const BISCUIT: StringName = &"digestive_biscuit"
const AMBIENT: Array[StringName] = [&"wing_ruffle", &"tail_wiggle"]

@export_range(1.5, 5.0, 0.1) var radius: float = 3.0
@export_range(0.2, 1.0, 0.05) var selection_delay: float = 0.45
@export_range(2.0, 15.0, 0.5) var cooldown: float = 5.0
@export_range(6.0, 30.0, 1.0) var biscuit_interval: float = 14.0
@export_range(6.0, 30.0, 1.0) var gesture_interval: float = 13.0
@export_range(0.0, 1.0, 0.05) var inspection_chance: float = 0.35
@export_range(0.0, 1.0, 0.05) var judgement_chance: float = 0.5
@export_range(0.0, 1.0, 0.05) var celebration_chance: float = 0.65

@onready var duck: Nigel = get_parent() as Nigel
var _dave: CharacterBody3D
var _ray: InteractionRay
var _pending: StringName
var _expiry: float = 0.0
var _quiet: float = 0.0
var _biscuit_cooldown: float = 0.0
var _notice: float = -1.0
var _turning: bool = false
var _ambient: float = 0.0
var _last: int = -1


func listen(dave: CharacterBody3D, ray: InteractionRay) -> void:
	_dave = dave
	_ray = ray
	var tools: ToolController = dave.get_node("ToolController") as ToolController
	var repairs: RepairInput = dave.get_node("RepairInput") as RepairInput
	tools.tool_changed.connect(_selected)
	ray.observation_requested.connect(_inspected)
	repairs.tool_hint.connect(_wrong_tool)
	repairs.notice_requested.connect(_repaired)
	_rest()


func _near() -> bool:
	return duck.global_position.distance_to(_dave.global_position) <= radius


func _selected(tool: ToolDefinition) -> void:
	_notice = -1.0
	if tool and tool.id == BISCUIT and _near() and _biscuit_cooldown <= 0.0 and not _ray.active_repair:
		_notice = selection_delay


func _inspected(_line: String) -> void:
	# Repair hints also use observation_requested.
	if not _ray.active_repair:
		_offer(&"curious_tilt", inspection_chance)


func _wrong_tool(_required: ToolDefinition) -> void:
	_offer(&"judgement_stare", judgement_chance)


func _repaired(_message: String) -> void:
	_offer(&"tail_wiggle", celebration_chance)


func _offer(clip: StringName, chance: float) -> void:
	if _near() and _quiet <= 0.0 and randf() < chance:
		_pending = clip
		_expiry = 1.25


func advance(delta: float) -> void:
	_quiet -= delta
	_biscuit_cooldown -= delta
	_expiry -= delta
	if _notice >= 0.0 and (not _near() or _ray.active_repair):
		_notice = -1.0
	if _notice > 0.0:
		_notice = maxf(0.0, _notice - delta)


func yield_to_movement() -> void:
	if _turning and duck.model.stride:
		duck.model.play(&"idle")
	_turning = false
	_notice = -1.0
	_expiry = 0.0


func stationary(delta: float, waiting: bool) -> void:
	if duck.model.stride or not _near():
		return
	if _turning:
		_turning = false
		if _notice == 0.0 and not waiting:
			_notice = -1.0
			_react(&"curious_tilt")
			return
	if _quiet > 0.0:
		return
	if _expiry > 0.0:
		_react(_pending)
	elif not waiting and _notice == 0.0:
		_turning = true
		_biscuit_cooldown = biscuit_interval
		duck.companion.turn_towards(_dave.global_position)
	elif not waiting:
		_ambient -= delta
		if _ambient <= 0.0 and duck.model.player.assigned_animation == &"idle":
			_last = 1 - _last if _last >= 0 else randi_range(0, 1)
			duck.model.play(AMBIENT[_last])
			_rest()
			if randf() < 0.25:
				duck.idle_sound.play()


func _react(clip: StringName) -> void:
	duck.model.play(clip)
	_quiet = cooldown
	_expiry = 0.0
	_rest()


func _rest() -> void:
	_ambient = gesture_interval * randf_range(0.8, 1.6)
