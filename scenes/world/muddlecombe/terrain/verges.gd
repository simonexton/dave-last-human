extends Node3D

const Plant = preload("res://scenes/world/village/plant_mesh.gd")
const Kind = Plant.Kind
var _material: ShaderMaterial = ShaderMaterial.new()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func plant(mask: Image, origin: Vector2, extent: float, height_at: Callable) -> void:
	_rng.seed = 3101
	_material.shader = preload("res://scenes/world/village/foliage.gdshader")
	Preferences.changed.connect(_wind)
	_wind()
	for kind: int in [Kind.VERGE, Kind.TUFT, Kind.DAISY, Kind.BUTTERCUP]:
		var mesh: Mesh = Plant.new().build(kind, 0, _material)
		for x: int in range(-72, 24, 12):
			for z: int in range(-12, 96, 12):
				var centre: Vector2 = Vector2(x + 6, z + 6)
				var points: PackedVector3Array = []
				for i: int in (1100 if kind < Kind.DAISY else 64):
					var p: Vector2 = centre + Vector2(_rng.randf_range(-6, 6), _rng.randf_range(-6, 6))
					var pixel: Vector2i = Vector2i((p - origin) * mask.get_width() / extent)
					var paint: Color = mask.get_pixelv(pixel)
					if paint.r > 0.46 or (paint.r < 0.02 and _rng.randf() > 0.085):
						continue
					if p.length() < 8.5 or p.distance_to(Vector2(-59, 75)) < 3.3 or p.distance_to(Vector2(-39, 64)) < 2.6:
						continue
					points.append(Vector3(p.x - centre.x, height_at.call(p) - 0.012, p.y - centre.y))
				if points.size() > 0:
					_batch(centre, points, mesh, kind)


func _wind() -> void:
	_material.set_shader_parameter("wind_strength", 0.0 if Preferences.values["reduced"] else 1.0)


func _batch(centre: Vector2, points: PackedVector3Array, mesh: Mesh, kind: int) -> void:
	var batch: MultiMesh = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = mesh
	batch.instance_count = points.size()
	for i: int in points.size():
		var size: float = _rng.randf_range(0.09, 0.24) * (0.64 if kind == Kind.TUFT else 1.0)
		var basis: Basis = Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * size)
		batch.set_instance_transform(i, Transform3D(basis, points[i]))
		batch.set_instance_custom_data(i, Color(1, 1, 0.95, _rng.randf() * TAU))
	var patch: MultiMeshInstance3D = MultiMeshInstance3D.new()
	patch.multimesh = batch
	patch.position = Vector3(centre.x, 0, centre.y)
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	patch.visibility_range_end = 37
	add_child(patch)
