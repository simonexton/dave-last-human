class_name NigelRoute
extends RefCounted

## The current village is one continuous Field collider. Raised paths, the
## green and the apron are thin visual surfaces above it. Reject other floors.
const RADIUS: float = 0.29
const STEP: float = 0.42
const MAX_TRAIL: int = 120

var forward: Vector3
var departed: bool = false
var _dave: Vector3
var _field: StaticBody3D
var _surfaces: Array[MeshInstance3D] = []
var _trail: Array[Vector3] = []
var _shape: CylinderShape3D = CylinderShape3D.new()
var _query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
var _drink: Vector3
var _outward: Vector3


func _init(village: Node3D, drink: Vector3, outward: Vector3) -> void:
	_field = village.get_node("Field") as StaticBody3D
	_surfaces.append(village.get_node("PumpApron") as MeshInstance3D)
	_surfaces.append(village.get_node("VillageGreen") as MeshInstance3D)
	for node: Node in village.get_node("Lane").get_children():
		_surfaces.append(node as MeshInstance3D)
	_drink = drink
	_outward = outward.slide(Vector3.UP).normalized()
	_shape.height = 0.57
	_query.shape = _shape
	_query.collision_mask = 1 | 8 # World and dynamic props.


func height(point: Vector3) -> float:
	var top: float = 0.0
	for surface: MeshInstance3D in _surfaces:
		var local: Vector3 = surface.to_local(point)
		local.y = 0.0
		var bounds: AABB = surface.get_aabb()
		if not bounds.has_point(local):
			continue
		var disk: CylinderMesh = surface.mesh as CylinderMesh
		if not disk or local.length() <= disk.top_radius:
			top = maxf(top, surface.global_position.y + bounds.end.y)
	return top


func record(dave: CharacterBody3D) -> void:
	_dave = dave.global_position.slide(Vector3.UP)
	if not dave.is_on_floor():
		return
	var point: Vector3 = dave.global_position.slide(Vector3.UP)
	if not _trail.is_empty() and point.distance_to(_trail.back()) < STEP:
		return
	if not grounded(point):
		return
	if not _trail.is_empty():
		departed = true
		forward = _trail.back().direction_to(point)
	else:
		forward = -dave.global_basis.z
	_trail.append(point)
	if _trail.size() > MAX_TRAIL:
		_trail.pop_front()


func grounded(point: Vector3) -> bool:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			point + Vector3.UP * 0.22, point + Vector3.DOWN * 0.15, 1)
	var hit: Dictionary = _field.get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.get("collider") == _field and absf((hit.position as Vector3).y) < 0.02


func clear(a: Vector3, b: Vector3, radius: float = RADIUS) -> bool:
	var space: PhysicsDirectSpaceState3D = _field.get_world_3d().direct_space_state
	_shape.radius = radius
	_query.transform = Transform3D(Basis.IDENTITY, a.slide(Vector3.UP) + Vector3.UP * 0.31)
	_query.motion = Vector3.ZERO
	if not space.intersect_shape(_query, 1).is_empty():
		return false
	_query.motion = (b - a).slide(Vector3.UP)
	return _query.motion.is_zero_approx() or space.cast_motion(_query)[0] >= 1.0


func step_clear(a: Vector3, b: Vector3) -> bool:
	# Permit recovery from overlap, but never steer a step closer through Dave.
	var separation: Vector3 = (a - _dave).slide(Vector3.UP)
	if separation.length() < 0.88 and (b - a).dot(separation) < 0.0:
		return false
	if b.distance_to(_dave) < 0.74 and b.distance_to(_dave) < a.distance_to(_dave):
		return false
	if not grounded(b):
		return false
	# Only the drinking stance needs narrower clearance under the bill.
	if a.distance_to(_drink) < 0.5 and not clear(a, a):
		return (b - a).dot(_outward) > 0.0 and clear(a, b, 0.16)
	return clear(a, b)


func make_room(from: Vector3, dave: Vector3, comfort: float) -> Vector3:
	var away: Vector3 = (from - dave).slide(Vector3.UP)
	var side: Vector3 = forward.cross(Vector3.UP)
	if away.dot(side) < 0.0:
		side = -side
	var outward: Vector3 = away.normalized() if away.length() > 0.05 else side
	for direction: Vector3 in [(outward + side).normalized(), outward, side, -forward, -side]:
		var goal: Vector3 = dave + direction * comfort
		if (goal - from).dot(away) >= 0.0 and step_clear(from, goal) and clear(goal, goal):
			return goal
	return from


func waypoint(from: Vector3, dave: Vector3, comfort: float, side_fraction: float) -> Vector3:
	if from.distance_to(_drink) < 0.5 and not clear(from, from):
		var angle: float = _outward.signed_angle_to((dave - from).slide(Vector3.UP), Vector3.UP)
		for turn: float in [clampf(angle, -1.1, 1.1), 0.0]:
			var exit: Vector3 = from + _outward.rotated(Vector3.UP, turn) * 0.65
			if step_clear(from, exit) and clear(exit, exit):
				return exit
		return from
	var side: Vector3 = forward.cross(Vector3.UP)
	if (from - dave).dot(side) < -0.25:
		side = -side
	var rear: Vector3 = dave - forward * comfort * sqrt(1.0 - side_fraction * side_fraction)
	for offset: float in [side_fraction, -side_fraction]:
		var goal: Vector3 = rear + side * (offset * comfort)
		if _accessible(from, goal, dave) and clear(goal, dave):
			return goal
	if from.distance_to(dave) < comfort + 0.7 and clear(from, dave):
		return dave + dave.direction_to(from) * comfort
	# Skip only those bends for which the entire swept body fits.
	for i: int in range(_trail.size() - 1, -1, -1):
		var mark: Vector3 = _trail[i]
		if mark.distance_to(from) < 0.32:
			if i > 0:
				_trail = _trail.slice(i)
			break
		if mark.distance_to(dave) >= 1.1 and _accessible(from, mark, dave):
			if i > 0:
				_trail = _trail.slice(i)
			return mark
	# Dave may start on the opposite side of the pump, with no trail
	# around it yet. Look for a clear bend on either side.
	var approach: Vector3 = from.direction_to(dave).slide(Vector3.UP).normalized()
	var near: Vector3 = dave - approach * comfort
	if _accessible(from, near, dave) and clear(near, dave):
		return near
	for length: float in [1.0, 2.0, 3.5, 5.0]:
		for angle: float in [0.55, -0.55, 1.05, -1.05, 1.57, -1.57]:
			var bend: Vector3 = from + approach.rotated(Vector3.UP, angle) * length
			if _accessible(from, bend, dave) and clear(bend, dave):
				return bend
	return from


func _accessible(from: Vector3, to: Vector3, dave: Vector3) -> bool:
	if from.is_equal_approx(to):
		return false
	var nearest: Vector3 = Geometry3D.get_closest_point_to_segment(dave, from, to)
	return nearest.distance_to(dave) >= 0.88 and clear(from, to) and grounded(to)


func reunion(camera: Camera3D, dave: Vector3) -> Vector3:
	# A clear walk to Dave also excludes sealed courtyards and the far side
	# of a wall. Search beside him first, then farther behind his last move.
	for distance: float in [2.6, 3.6, 4.8, 6.2]:
		for angle: float in [0.45, -0.45, 1.15, -1.15, 1.57, -1.57, 0.0]:
			var point: Vector3 = dave - forward.rotated(Vector3.UP, angle) * distance
			point.y = height(point)
			if concealed(camera, point) and grounded(point) and clear(point, dave):
				return point
	return Vector3.INF


func concealed(camera: Camera3D, point: Vector3) -> bool:
	# Reject the whole duck plus a margin, even at the edge of a wide view.
	var centre: Vector3 = point + Vector3.UP * 0.29
	if centre.distance_to(camera.global_position) < 1.0:
		return false
	for plane: Plane in camera.get_frustum():
		if plane.distance_to(centre) > 0.78:
			return true
	return false
