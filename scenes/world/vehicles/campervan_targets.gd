extends StaticBody3D

## The player and orbit camera still collide with the full envelope. Only a
## centre ray that hits it needs a second query against the visible surfaces.
const INTERACTABLES: int = 4

@onready var door: Interactable = $DoorTarget/Interactable
@onready var slider: MeshInstance3D = $Visual/Slider
var _targets: Dictionary[Area3D, Interactable] = {}


func _ready() -> void:
	# Reuse the actual tapered panel, window and handle. The other exterior
	# surfaces only occlude, including the pillars at oblique viewing angles.
	for mesh: MeshInstance3D in $Visual.find_children("*", "MeshInstance3D", true, false):
		var moving: bool = mesh == slider or slider.is_ancestor_of(mesh)
		var shape: ConcavePolygonShape3D = mesh.mesh.create_trimesh_shape()
		shape.backface_collision = true
		add_surface(mesh, shape, door if moving else null)


func add_surface(parent: Node3D, shape: Shape3D, action: Interactable) -> void:
	var surface: Area3D = Area3D.new()
	surface.monitoring = false
	surface.monitorable = false
	surface.collision_layer = INTERACTABLES
	surface.collision_mask = 0
	surface.input_ray_pickable = false
	var hull: CollisionShape3D = CollisionShape3D.new()
	hull.shape = shape
	surface.add_child(hull)
	parent.add_child(surface)
	_targets[surface] = action


func interaction_hit(origin: Vector3, end: Vector3) -> Dictionary:
	if not door.is_available():
		return {}
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		origin, end, collision_layer | INTERACTABLES, [get_rid()])
	query.collide_with_areas = true
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	var surface: Area3D = hit.get("collider") as Area3D
	if not surface or not _targets.has(surface):
		return {}
	var action: Interactable = _targets[surface]
	if not action:
		return {}
	if action != door:
		if not door.get("opened") or not _through_doorway(to_local(origin), to_local(hit.position)):
			return {}
	return {"target": action, "position": hit.position}


func _through_doorway(origin: Vector3, point: Vector3) -> bool:
	# Check both lips of the reveal, including for future interior targets.
	if origin.x < 0.9 or point.x >= 0.65:
		return false
	for depth: float in [0.9, 0.65]:
		var through: Vector3 = origin.lerp(point, inverse_lerp(origin.x, point.x, depth))
		if absf(through.z) > 0.53 or through.y < 0.43 or through.y > 1.89:
			return false
	return true
