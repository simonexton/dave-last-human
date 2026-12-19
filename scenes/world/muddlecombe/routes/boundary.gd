@tool
extends Node3D

## Local X follows the surveyed run. A blank wall pattern makes a hedge.
@export var pattern: String
@export var hedge_length: float = 6.0
@export var height: float = 1.65


func _ready() -> void:
	if not pattern.is_empty():
		preload("res://scenes/world/village/stone_wall_run.gd").assemble(self, Transform3D.IDENTITY, pattern)
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(position)
	var body: StaticBody3D = StaticBody3D.new()
	var collider: CollisionShape3D = CollisionShape3D.new()
	var bounds: BoxShape3D = BoxShape3D.new()
	bounds.size = Vector3(hedge_length, height, 1.24)
	collider.shape = bounds
	collider.position = Vector3(hedge_length / 2, height / 2, 0)
	body.add_child(collider)
	add_child(body)
	var crown: SphereMesh = SphereMesh.new()
	crown.radial_segments = 8
	crown.rings = 4
	crown.radius = 1
	crown.height = 2
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color("53733d").lerp(Color("889437"), rng.randf() * 0.65)
	crown.material = material
	for i: int in ceili(hedge_length * 2):
		var leaf: MeshInstance3D = MeshInstance3D.new()
		leaf.mesh = crown
		leaf.position = Vector3(0.25 + i * 0.5, height * 0.44, rng.randf_range(-0.21, 0.21))
		leaf.scale = Vector3(0.88, height * rng.randf_range(0.56, 0.76), rng.randf_range(0.65, 1.0))
		leaf.rotation.y = rng.randf_range(-0.5, 0.5)
		add_child(leaf)
