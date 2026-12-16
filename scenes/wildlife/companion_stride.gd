extends "res://scenes/characters/nigel/nigel_stride.gd"

## Reuse the approach's cadence, landing events and foot solver. Commit one
## step at a time so steering never rewrites a planted foot's transform.
const OPEN_ENDED: int = 2147483647
var _poses: Array[Transform3D] = []
var _first: int = 0
var _pace: float
var _speeds: Array[float] = [0.0]


func _init(start: Vector3, heading: float, pace: float, player: AnimationPlayer,
		rig: Skeleton3D, multiplier: float) -> void:
	super(PackedVector3Array([start]), heading, pace, player, rig, multiplier)
	_poses.append(pose)
	_pace = pace
	_steps = OPEN_ENDED


func steer(goal: Vector3, stop: bool, route: NigelRoute, delta: float) -> void:
	if _steps != OPEN_ENDED or _first + _poses.size() - 1 >= _phase + delta / _step:
		return
	var last: Transform3D = _poses.back()
	var offset: Vector3 = goal - last.origin
	offset.y = 0.0
	var yaw: float = last.basis.get_euler().y
	var turn: float = angle_difference(yaw, atan2(offset.x, offset.z))
	var braking: bool = stop or offset.length() < 0.12 or absf(turn) > 1.2
	var target: float = 0.0 if braking else minf(_pace, offset.length() / _step)
	var velocity: float = _speeds.back()
	var next_speed: float = move_toward(velocity, target, _pace * 0.65)
	var distance: float = (velocity + next_speed) * 0.5 * _step
	var heading: float = yaw + (0.0 if braking else clampf(turn, -0.55, 0.55))
	var point: Vector3 = last.origin + Vector3(sin(heading), 0, cos(heading)) * distance
	if distance > 0.0 and route.step_clear(last.origin, point):
		point.y = route.height(point)
	else:
		point = last.origin
		next_speed = 0.0
	_speeds.append(next_speed)
	_poses.append(Transform3D(Basis(Vector3.UP, heading), point))
	if _poses.size() > 6:
		_poses.pop_front()
		_speeds.pop_front()
		_first += 1
	if is_zero_approx(next_speed):
		_steps = _first + _poses.size() - 1


func _sample(phase: float) -> Transform3D:
	if _poses.is_empty():
		return super(phase)
	var t: float = clampf(phase - _first, 0.0, _poses.size() - 1)
	var i: int = floori(t)
	if i == _poses.size() - 1:
		return _poses[i]
	# Integrate speed within the step, keeping both ends at rest on starts
	# and stops without changing the clip clock.
	var u: float = t - i
	var total: float = _speeds[i] + _speeds[i + 1]
	if total > 0.0:
		u *= (2.0 * _speeds[i] + (_speeds[i + 1] - _speeds[i]) * u) / total
	return _poses[i].interpolate_with(_poses[i + 1], u)
