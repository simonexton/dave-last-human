class_name BenchSession
extends Node

signal inventory_visibility_changed(shown: bool)

enum Phase { FREE, APPROACH, TURN, LOWER, REST, THINK, RISE }

# Authoring distances from SeatPoint to the clip origin and ground.
const STANDING_OFFSET: float = 0.64
const SEAT_HEIGHT: float = 0.45

@onready var body: CharacterBody3D = get_parent() as CharacterBody3D
@onready var dave: DaveV2 = $"../Dave" as DaveV2
@onready var tools: ToolController = $"../ToolController"
@onready var orbit: OrbitCamera = $"../CameraPivot"

var phase: Phase = Phase.FREE
var _bench: BenchSeat
var _path: PackedVector3Array
var _slot: int
var _first_person: bool
var _time: float
var _stand: bool
var _turn_from: float
var _turn_angle: float
var _steps: int
var _recline: float = 0.0


func _ready() -> void:
	tools.ray.seating = self


func active() -> bool:
	return phase != Phase.FREE


func seated() -> bool:
	return phase == Phase.REST or phase == Phase.THINK


func request_stand() -> void:
	if seated():
		_stand = true


func can_start(bench: BenchSeat) -> bool:
	return dave != null and not active() and body.is_on_floor() and not orbit.transitioning \
		and not tools.presentation.busy() and not bench.path_for(body).is_empty()


func begin(bench: BenchSeat) -> void:
	_path = bench.path_for(body)
	if _path.is_empty():
		return
	_bench = bench
	bench.interact("")
	_stand = false
	body.velocity = Vector3.ZERO
	_phase(Phase.APPROACH)
	_slot = tools.stow()
	_first_person = not orbit.third_person
	if _first_person:
		orbit.change_view(true, Vector2(body.rotation.y, orbit.rotation.x))


func _phase(next: Phase) -> void:
	if next == Phase.LOWER:
		if _bench.has_meta("camp_item"):
			var facing: Vector3 = _bench.outward()
			var pose: Transform3D = dave.global_transform
			body.rotation.y = atan2(-facing.x,-facing.z)
			dave.global_transform = pose
			orbit.rotation.x = -.12
		_recline = _bench.seat.rotation.x
		orbit.set_occupied_bench(_bench.get_parent() as StaticBody3D)
		inventory_visibility_changed.emit(false)
	elif next == Phase.FREE and phase >= Phase.LOWER:
		orbit.set_occupied_bench(null)
		inventory_visibility_changed.emit(true)
	phase = next
	_time = 0.0
	if next == Phase.REST:
		_time = -randf_range(15.0, 30.0)
	elif next == Phase.TURN:
		var front: Vector3 = _bench.outward()
		_turn_from = dave.global_rotation.y
		_turn_angle = angle_difference(_turn_from, atan2(-front.x, -front.z))
		_steps = maxi(1, ceili(absf(_turn_angle) / (PI / 3.0)))


func advance(delta: float, walk: float, sprint: float) -> void:
	_time += delta
	var move: bool = not Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back").is_zero_approx()
	var leave: bool = move or Input.is_action_just_pressed(&"jump")
	if not is_instance_valid(_bench):
		_finish()
		return
	if phase == Phase.APPROACH or phase == Phase.TURN:
		if orbit.transitioning:
			return
		if leave or _time > 5.0:
			_finish()
			return
		if phase == Phase.APPROACH:
			_walk(delta, walk, sprint)
		else:
			dave.animate(delta, Vector3.ZERO, true, walk, sprint, 0.0, 0.0)
			# Finish the walk blend before transferring weight between boots.
			var step: float = maxf(0.0, _time - dave.ground_blend) / 0.42
			if step >= _steps or (step > 0.0 and absf(_turn_angle) < 0.05):
				dave.global_rotation.y = _turn_from + _turn_angle
				_phase(Phase.LOWER)
			elif step > 0.0:
				var angle: float = _turn_angle / _steps
				dave.turn_to_sit(_turn_from + floorf(step) * angle, angle, fposmod(step, 1.0))
		return
	if seated() and (_stand or leave):
		_phase(Phase.RISE)
	# The animation owns the shift of weight. Keep the capsule at the
	# standing mark, reserving the exit and Nigel's personal-space radius.
	var weight: float = 1.0
	match phase:
		Phase.LOWER:
			var progress: float = dave.bench_pose(&"sit_down", delta)
			weight = smoothstep(0.22, 0.97, progress)
			if progress >= 1.0:
				_phase(Phase.REST)
		Phase.REST:
			dave.bench_pose(&"sitting_idle", delta)
			if _time >= 0.0:
				_phase(Phase.THINK)
		Phase.THINK:
			if dave.bench_pose(&"sitting_think", delta) >= 1.0:
				_phase(Phase.REST)
		Phase.RISE:
			var progress: float = dave.bench_pose(&"stand_up", delta)
			weight = smoothstep(0.22, 0.97, 1.0 - progress)
			if progress >= 1.0:
				_finish()
				return
	var seat: Vector3 = _bench.seat.global_position
	var origin: Vector3 = seat + _bench.outward() * STANDING_OFFSET - Vector3.UP * SEAT_HEIGHT
	dave.global_position = body.global_position.lerp(origin, weight)
	# SeatPoint pitch reclines the existing pose into a sling. Flat seats keep their clip.
	if _recline != 0.0:
		dave.rotation.x = _recline * weight
	var offset: Vector3 = (seat - body.global_position).slide(Vector3.UP)
	orbit.seat_offset = (offset * 0.8 + Vector3.DOWN * 0.28) * weight


func _walk(delta: float, walk: float, sprint: float) -> void:
	var offset: Vector3 = (_path[0] - body.global_position).slide(Vector3.UP)
	var speed: float = minf(1.65, sqrt(8.0 * offset.length()))
	var stride: float = minf(body.velocity.length() + 5.0 * delta, speed)
	body.velocity = offset.normalized() * minf(stride, offset.length() / delta)
	body.velocity.y = -0.1
	body.move_and_slide()
	dave.global_position = body.global_position
	dave.animate(delta, body.get_real_velocity(), true, walk, sprint, 0.0, 0.0)
	if not body.is_on_floor() or body.is_on_wall():
		_finish()
	elif (body.global_position - _path[0]).slide(Vector3.UP).length() < 0.003:
		_path.remove_at(0)
		if _path.is_empty():
			body.velocity = Vector3.ZERO
			_phase(Phase.TURN)


func _finish() -> void:
	body.velocity = Vector3.ZERO
	if _recline != 0.0:
		dave.rotation.x = 0.0
		_recline = 0.0
	dave.global_position = body.global_position
	orbit.seat_offset = Vector3.ZERO
	_phase(Phase.FREE)
	_bench = null
	dave.bench_pose(&"standing_relax", 0.0)
	tools.restore(_slot)
	if _first_person:
		orbit.change_view(false, Vector2(body.rotation.y, orbit.rotation.x))
