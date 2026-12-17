class_name BenchSeat
extends Interactable

@onready var seat: Marker3D = $"../SeatPoint"
@onready var approach: Marker3D = $"../ApproachPoint"
@onready var facing: Marker3D = $"../FacingPoint"


func outward() -> Vector3:
	return seat.global_position.direction_to(facing.global_position).slide(Vector3.UP).normalized()


func path_for(body: CharacterBody3D) -> PackedVector3Array:
	var start: Vector3 = body.global_position
	var goal: Vector3 = approach.global_position
	if absf(start.y - goal.y) > 0.08:
		return []
	goal.y = start.y
	if _clear(body, start, goal):
		return [goal]
	# Round the nearer armrest when approaching from the side or behind.
	var front: Vector3 = outward()
	var side: Vector3 = front.cross(Vector3.UP)
	var offset: Vector3 = start - goal
	var corner: Vector3 = goal + side * (1.26 if offset.dot(side) >= 0.0 else -1.26)
	if not _clear(body, corner, goal):
		return []
	if _clear(body, start, corner):
		return [corner, goal]
	var rear: Vector3 = corner - front * 1.47
	if _clear(body, start, rear) and _clear(body, rear, corner):
		return [rear, corner, goal]
	return []


func _clear(body: CharacterBody3D, start: Vector3, end: Vector3) -> bool:
	var from: Transform3D = body.global_transform
	from.origin = start + Vector3.UP * 0.01
	return not body.test_move(from, end - start)
