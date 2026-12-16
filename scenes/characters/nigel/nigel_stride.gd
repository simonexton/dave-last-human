extends RefCounted

## One continuous trip between rests. Coordinates are in the caller's space,
## with +Z forward. Phase is measured in alternating steps, starting on the left.
const TURN_RADIUS: float = 0.14
const APPROACH_SPEED: float = 1.05
const APPROACH_RATE: float = 1.25
const MENU_SPEED: float = 0.26
const FEET: Array[StringName] = [&"foot.L", &"foot.R"]

var clip: StringName
var rate: float
var speed: float = 0.0
var landed: bool = false
var finished: bool = false
var pose: Transform3D
var _path: Curve3D = Curve3D.new()
var _turn: float = 0.0
var _heading: float
var _step: float
var _length: float
var _steps: int
var _ramp: float
var _phase: float = 0.0
var _run: float
var _feet: Array[int] = []
var _body: int


func _init(points: PackedVector3Array, heading: float, speed_target: float,
		player: AnimationPlayer, rig: Skeleton3D, multiplier: float = 1.0,
		turn_angle: float = 0.0) -> void:
	_heading = heading
	_turn = turn_angle
	_path.bake_interval = 0.012
	for i: int in points.size():
		var a: Vector3 = points[maxi(0, i - 1)]
		var b: Vector3 = points[i]
		var c: Vector3 = points[mini(points.size() - 1, i + 1)]
		var tangent: Vector3 = ((b - a).normalized() + (c - b).normalized()).normalized()
		# Ease up onto raised surfaces without dipping below the preceding flat.
		tangent.y = 0.0
		_path.add_point(b, -tangent * minf(0.38, a.distance_to(b) / 3.0),
				tangent * minf(0.38, b.distance_to(c) / 3.0))
	_length = absf(_turn) * TURN_RADIUS if _turn != 0.0 else _path.get_baked_length()
	clip = &"waddle_walk" if speed_target <= 0.32 else &"hurry"
	if speed_target <= 0.10:
		clip = &"waddle_test"
	rate = multiplier
	_step = player.get_animation(clip).length * 0.5 / rate
	# Fit an integer number of steps without changing the requested cadence.
	var stride: float = speed_target * _step
	_steps = maxi(4, ceili(_length / stride + 1.2))
	_ramp = minf(_steps * 0.5, _steps - _length / stride)
	_run = smoothstep(0.075, 0.19, stride)
	for foot: StringName in FEET:
		_feet.append(rig.find_bone(foot))
	_body = rig.find_bone("body")
	pose = _sample(0.0)
	player.play(clip, 0.15, rate)


# Integrated linear speed ramps keep both ends stationary.
func _sample(phase: float) -> Transform3D:
	var t: float = clampf(phase, 0.0, _steps)
	var edge: float = minf(t, _steps - t)
	var u: float = (t - 0.5 * _ramp) / (_steps - _ramp)
	if edge < _ramp:
		u = edge * edge / (2.0 * _ramp * (_steps - _ramp))
		if t > _steps * 0.5:
			u = 1.0 - u
	if _turn != 0.0 or _path.point_count == 1:
		return Transform3D(Basis(Vector3.UP, _heading + _turn * u), _path.get_point_position(0))
	var distance: float = _length * u
	var tangent: Vector3 = _path.sample_baked(distance + 0.18) - _path.sample_baked(distance - 0.18)
	var yaw: float = atan2(tangent.x, tangent.z)
	if distance < 0.23:
		yaw = lerp_angle(_heading, yaw, smoothstep(0.0, 0.23, distance))
	elif _length - distance < 0.23:
		var end: Vector3 = -_path.get_point_in(_path.point_count - 1)
		yaw = lerp_angle(atan2(end.x, end.z), yaw, smoothstep(0.0, 0.23, _length - distance))
	return Transform3D(Basis(Vector3.UP, yaw), _path.sample_baked(distance))


func advance(delta: float, player: AnimationPlayer, rig: Skeleton3D) -> void:
	var previous: float = _phase
	_phase = minf(_steps, _phase + delta / _step)
	var next: Transform3D = _sample(_phase)
	speed = pose.origin.distance_to(next.origin) / delta
	pose = next
	finished = _phase >= _steps
	var remaining: float = (_steps - _phase) * _step
	if remaining < 0.14 and player.assigned_animation == clip:
		player.play(&"idle", 0.14)
	player.advance(delta)
	# Running shortens support and adds a small rise between footfalls.
	var half_contact: float = lerpf(0.445, 0.125, _run)
	var touch: float = 0.5 - half_contact
	landed = floori(previous - touch) < floori(_phase - touch) and _phase > 0.5
	var rise: float = pow(cos(PI * _phase), 2) * _run * 0.008
	var weight: float = smoothstep(0.0, 1.0, minf(_phase, _steps - _phase))
	var root: Transform3D = rig.get_bone_global_pose(rig.get_bone_parent(_body))
	var up: Vector3 = root.basis.inverse() * Vector3.UP
	rig.set_bone_pose_position(_body, rig.get_bone_pose_position(_body) + up * rise * weight)
	var body: Transform3D = rig.get_bone_global_pose(_body)
	for side: int in 2:
		_place(rig, side, half_contact, body)
	if finished:
		release(rig)


func release(rig: Skeleton3D) -> void:
	# The GLB keys foot rotation only. Restore unkeyed local translations on
	# completion or cancellation so the next gesture starts on the ground.
	for foot: int in _feet:
		rig.set_bone_pose_position(foot, rig.get_bone_rest(foot).origin)


func _place(rig: Skeleton3D, side: int, contact: float, body: Transform3D) -> void:
	# Hold a whole sole at its ground transform, including yaw through corners.
	var centre: float = floorf((_phase - side - 0.5) / 2.0) * 2.0 + side + 0.5
	var start: float = maxf(0.0, centre + contact)
	var end: float = minf(_steps, centre + 2.0 - contact)
	var swing: float = clampf((_phase - start) / (end - start), 0.0, 1.0) if end > start else 0.0
	if centre < -0.5 or centre >= _steps - 0.5:
		swing = 0.0
	var arc: float = pow(sin(PI * swing), 2)
	var envelope: float = swing * (1.0 - swing)
	var progress: float = smoothstep(0.01, 0.99, swing)
	var target: Transform3D = _sample(lerpf(_plant(centre), _plant(centre + 2.0), progress))
	var local: Transform3D = pose.affine_inverse() * target
	var foot: int = _feet[side]
	var leg: int = rig.get_bone_parent(foot)
	var rest: Transform3D = rig.get_bone_global_rest(foot)
	var ankle: Vector3 = local * Vector3(rest.origin.x, rest.origin.y, 0.0)
	ankle.z += rest.origin.z
	ankle.x += (0.006 if side == 0 else -0.006) * arc
	var lift: float = smoothstep(0.0, 0.048, envelope)
	ankle.y += 0.004 * lift + lerpf(0.004, 0.009, _run) * arc
	# Share the small reach correction between the hip and ankle weights.
	var thigh: Transform3D = rig.get_bone_global_rest(leg)
	var hip: Vector3 = body * (rig.get_bone_global_rest(_body).affine_inverse() * thigh.origin)
	# Bring the ankle back under the hip in flight. Keep the stance untouched.
	var reach: float = ankle.z - hip.z
	var airborne: float = smoothstep(0.01, 0.055, envelope)
	ankle.z -= airborne * (reach - 0.033 * tanh(reach / 0.033))
	var bone: Vector3 = rest.origin - thigh.origin
	var rotation: Basis = Basis(Quaternion(bone.normalized(), (ankle - hip).normalized()))
	var joint: Vector3 = hip.lerp(ankle - rotation * bone, 0.55)
	rig.set_bone_global_pose(leg, Transform3D(rotation * thigh.basis, joint))
	rig.set_bone_pose_scale(leg, Vector3.ONE)
	rig.set_bone_global_pose(foot, Transform3D(local.basis * rest.basis, ankle))
	rig.set_bone_pose_scale(foot, Vector3.ONE)


func _plant(centre: float) -> float:
	if centre <= 0.5:
		return 0.0
	if centre >= _steps - 0.5:
		return _steps
	return centre
