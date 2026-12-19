extends BenchSeat


# BenchSession keeps the capsule at the selected exit throughout the sit.
func path_for(body: CharacterBody3D) -> PackedVector3Array:
	if absf(body.global_position.y - approach.global_position.y) > 0.08:
		return []
	var path: PackedVector3Array = super.path_for(body)
	if not path.is_empty() and _grounded(body, approach.global_position):
		return path
	var side: Vector3 = outward().cross(Vector3.UP)
	if side.dot(body.global_position - seat.global_position) < 0.0:
		side = -side
	for signum: float in [1.0, -1.0]:
		var goal: Vector3 = approach.global_position + side * signum * 0.85 - outward() * 0.29
		goal.y = body.global_position.y
		if _grounded(body, goal) and _clear(body, body.global_position, goal):
			return [goal]
	return []


func _grounded(body: CharacterBody3D, point: Vector3) -> bool:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		point + Vector3.UP * 0.08, point + Vector3.DOWN * 0.08, 1, [body.get_rid()])
	var hit: Dictionary = body.get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and Vector3(hit.normal).dot(Vector3.UP) > 0.95
