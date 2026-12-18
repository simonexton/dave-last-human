extends Node3D

## Static dressing for the flat development field. All distances are metres.
const Plant = preload("res://scenes/world/village/plant_mesh.gd")
const Kind = Plant.Kind
const TILE: float = 10.0
const PALETTE: Array[Color] = [Color(0.91, 1.0, 0.97), Color(1.10, 1.02, 0.83), Color(0.82, 0.91, 1.12), Color(1.0, 0.93, 0.77)]

@export var planting_seed: int = 2105
@export var menu_foreground: bool = false
@export_range(0.0, 2.0, 0.05) var density: float = 1.0
@export_range(0.0, 2.0, 0.05) var meadow_density: float = 1.0
@export_range(0.0, 2.0, 0.05) var flower_density: float = 1.0
@export_range(0.0, 2.0, 0.05) var turf_density: float = 1.0
@export_range(0.0, 2.0, 0.05) var edge_density: float = 1.0
@export_range(6.0, 20.0) var lawn_distance: float = 12.0
@export_range(20.0, 45.0) var meadow_distance: float = 27.0
@export_range(0.0, 2.0, 0.05) var wind_strength: float = 1.0
@export_range(0.0, 2.0, 0.05) var wind_speed: float = 1.0
@export var meadow_centre: Vector2 = Vector2(16.0, 21.0)

var _field: MeshInstance3D
var _green: MeshInstance3D
var _apron: MeshInstance3D
var _bench: Node3D

var _routes: Image
var _material: ShaderMaterial = ShaderMaterial.new()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _noise: FastNoiseLite = FastNoiseLite.new()
var _meshes: Dictionary[int, Mesh] = {}
var _batches: Dictionary[int, Array] = {}
var _obstacles: Array[Footprint] = []
var _local: Array[Footprint] = []
var _centre: Vector2
var _pump: Vector2
var _green_centre: Vector2
var _green_radius: float
var _oak_roots: Array[Vector3] = [] # Local XZ and solid root radius.
var _bench_space: Transform3D


class Footprint:
	var centre: Vector2
	var axis: Vector2
	var extent: Vector2
	var radius: float

	func _init(t: Transform3D, half_size: Vector2, circle: float = 0.0) -> void:
		centre = Vector2(t.origin.x, t.origin.z)
		axis = Vector2(t.basis.x.x, t.basis.x.z).normalized()
		extent = half_size * Vector2(t.basis.x.length(), t.basis.z.length())
		radius = circle * t.basis.x.length()

	func distance_to(p: Vector2) -> float:
		var d: Vector2 = p - centre
		if radius > 0.0:
			return d.length() - radius
		var delta: Vector2 = Vector2(d.dot(axis), d.cross(axis)).abs() - extent
		return delta.max(Vector2.ZERO).length()


func _ready() -> void:
	if density <= 0.0:
		return
	_material.shader = preload("res://scenes/world/village/foliage.gdshader")
	_material.set_shader_parameter("near_range", lawn_distance)
	_material.set_shader_parameter("far_range", meadow_distance)
	_material.set_shader_parameter("wind_speed", wind_speed)
	Preferences.changed.connect(_apply_wind)
	_apply_wind()
	_noise.seed = planting_seed
	_noise.frequency = 0.39
	_noise.fractal_octaves = 2
	if menu_foreground:
		_menu()
		return
	_field = $"../Field/Ground"
	_green = $"../VillageGreen"
	_apron = $"../PumpApron"
	_bench = $"../Bench"
	var ground: ShaderMaterial = _field.get_active_material(0) as ShaderMaterial
	var texture: Texture2D = ground.get_shader_parameter("routes")
	_routes = texture.get_image()
	var feet: Vector3 = _bench.to_global(Vector3(0, 0, 0.68))
	var across: Vector3 = _bench.global_basis.x.normalized()
	_green.set_instance_shader_parameter("bench_wear", Vector4(feet.x, feet.z, across.x, across.z))
	_green.set_instance_shader_parameter("pump_wear", _xz(_apron.global_position))
	_pump = _xz(_apron.position)
	_green_centre = _xz(_green.position)
	_green_radius = (_green.mesh as CylinderMesh).top_radius
	_bench_space = _bench.transform.affine_inverse()
	_collect_shapes()
	for tree: Node in get_parent().get_children():
		if not tree.is_in_group("detailed_oaks"):
			continue
		var roots: CollisionShape3D = tree.get_node("Roots")
		var radius: float = (roots.shape as CylinderShape3D).radius
		var centre: Vector2 = _xz(to_local(roots.global_position))
		# Four local wear patches for the development field, independent of the menu.
		if _oak_roots.size() < 4:
			var wear: Vector3 = Vector3(roots.global_position.x, roots.global_position.z, 1.0 / (radius * radius))
			for ground_mesh: MeshInstance3D in [_field, _green]:
				ground_mesh.set_instance_shader_parameter("oak_%d" % _oak_roots.size(), wear)
		_oak_roots.append(Vector3(centre.x, centre.y, radius))
	var half: Vector2 = _xz(_field.mesh.get_aabb().size) * 0.5
	for x: int in range(floori(-half.x / TILE), ceili(half.x / TILE)):
		for z: int in range(floori(-half.y / TILE), ceili(half.y / TILE)):
			_tile(Vector2i(x, z))
	_routes = null
	_obstacles.clear()
	_local.clear()
	_batches.clear()


func _menu() -> void:
	# Only dress the camera foreground. Keep Dave, Nigel's walk and the van clear.
	_rng.seed = planting_seed
	for i: int in 670:
		var p: Vector2 = Vector2(_rng.randf_range(-5.4, 5.4), _rng.randf_range(-3.0, 1.36))
		if p.x > 0.20 and p.x < 1.97 and p.y > -0.68:
			continue
		if p.y < -2.22 and p.x > 0.7:
			continue
		var patch: float = _noise.get_noise_2dv(p * 1.9)
		if patch < -0.19:
			continue
		_add(Kind.LAWN, p, _rng.randf_range(0.024, 0.058))
		if patch > 0.11 and _rng.randf() < 0.47:
			_add(Kind.TUFT, p, _rng.randf_range(0.066, 0.13))
	var pockets: Array[Vector2] = [Vector2(-0.55, 0.76), Vector2(2.23, 0.57), Vector2(-1.64, -0.48), Vector2(0.42, -1.28), Vector2(2.97, -1.12)]
	for i: int in pockets.size():
		for j: int in 5:
			var q: Vector2 = pockets[i] + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.03, 0.21)
			_add(Kind.TUFT, q, _rng.randf_range(0.07, 0.11))
			_add(Kind.DAISY + i, q, _rng.randf_range(0.119, 0.17), 1 if j == 0 else 0)
	for key: int in _batches:
		_publish(key, _batches[key])
	_batches.clear()


func _apply_wind() -> void:
	_material.set_shader_parameter("wind_strength", 0.0 if Preferences.values["reduced"] else wind_strength)


func _xz(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _collect_shapes() -> void:
	# Read existing ground-level footprints, ignoring canopy, roofs and triggers.
	for shape: CollisionShape3D in get_parent().find_children("*", "CollisionShape3D", true, false):
		if shape.disabled or shape.get_parent() == _field.get_parent() or not shape.get_parent() is StaticBody3D:
			continue
		var t: Transform3D = global_transform.affine_inverse() * shape.global_transform
		if shape.shape is BoxShape3D:
			var half: Vector3 = (shape.shape as BoxShape3D).size * 0.5
			if t.origin.y - half.y < 0.24:
				_obstacles.append(Footprint.new(t, _xz(half)))
		elif shape.shape is CylinderShape3D:
			var cylinder: CylinderShape3D = shape.shape as CylinderShape3D
			if t.origin.y - cylinder.height * 0.5 < 0.24:
				_obstacles.append(Footprint.new(t, Vector2.ZERO, cylinder.radius))
	var flags: MeshInstance3D = $"../MillCottage/LimestonePavement"
	_obstacles.append(Footprint.new(global_transform.affine_inverse() * flags.global_transform, _xz(flags.mesh.get_aabb().size) * 0.5))


func _tile(cell: Vector2i) -> void:
	_centre = (Vector2(cell) + Vector2.ONE * 0.5) * TILE
	_rng.seed = hash(Vector3i(cell.x, planting_seed, cell.y))
	_local.clear()
	_batches.clear()
	for footprint: Footprint in _obstacles:
		if footprint.distance_to(_centre) < TILE * 0.71 + 1.4:
			_local.append(footprint)
	var green: bool = _centre.distance_to(_green_centre) < 16.0
	var meadow: bool = _centre.distance_to(meadow_centre) < 21.0
	var rate: float = 9.0 if green else (5.0 if _centre.length() < 37.0 else 2.3)
	for i: int in roundi(TILE * TILE * rate * density):
		var p: Vector2 = _centre + Vector2(_rng.randf() - 0.5, _rng.randf() - 0.5) * TILE
		_sow(p, false)
	if meadow:
		for i: int in roundi(TILE * TILE * 19.0 * density * meadow_density):
			var p: Vector2 = _centre + Vector2(_rng.randf() - 0.5, _rng.randf() - 0.5) * TILE
			if _meadow(p) > _rng.randf():
				_sow(p, true)
	if green:
		_turf_patches()
		_accents()
	_root_pockets()
	for key: int in _batches:
		_publish(key, _batches[key])


func _root_pockets() -> void:
	for root: Vector3 in _oak_roots:
		var base: Vector2 = Vector2(root.x, root.y)
		if base.distance_to(_centre) > TILE * 0.71 + root.z + 1.5:
			continue
		for i: int in roundi(18 * density * edge_density):
			var p: Vector2 = base + Vector2.from_angle(_rng.randf() * TAU) * (root.z + _rng.randf_range(0.2, 1.4))
			var offset: Vector2 = (p - _centre).abs()
			if maxf(offset.x, offset.y) >= TILE * 0.5 or _clearance(p) < 0.18:
				continue
			_edge_pocket(p, 0.18)
			if _rng.randf() < 0.16 * flower_density:
				_cluster(p, Kind.CLOVER if _rng.randf() < 0.65 else Kind.DAISY, 0.08)


func _meadow(p: Vector2) -> float:
	var d: Vector2 = (p - meadow_centre) / Vector2(8.0, 10.0)
	var drift: float = _noise.get_noise_2dv(p) * 0.23 + _noise.get_noise_2dv(p * 2.6) * 0.09
	return 1.0 - smoothstep(0.42, 1.15, d.length() + drift)


func _clearance(p: Vector2) -> float:
	# Same signed lane distance and noisy verge as the ground material.
	var world: Vector3 = to_global(Vector3(p.x, 0, p.y))
	var uv: Vector2 = (_xz(world) + Vector2(50, 50)) * 0.01
	if uv.x < 0.001 or uv.y < 0.001 or uv.x >= 0.999 or uv.y >= 0.999:
		return -1.0
	var mask: Color = _routes.get_pixel(int(uv.x * _routes.get_width()), int(uv.y * _routes.get_height()))
	var lane: float = (0.5 - mask.r) * 5.0
	var gap: float = minf(lane, lane - (mask.g - 0.5) * 0.72) - 0.075
	if gap < 0.04:
		return -1.0
	var apron: Vector2 = p - _pump
	if apron.length_squared() < 7.0:
		# Leave both troughs, Dave's approach and Nigel's drinking route open.
		if apron.length() < 1.64 or (apron.y > 0.4 and apron.x > -0.92 and apron.x < 1.85):
			return -1.0
	if p.distance_squared_to(_xz(_bench.position)) < 5.0:
		var seat: Vector3 = _bench_space * Vector3(p.x, 0, p.y)
		if absf(seat.x) < 0.66 and seat.z > -0.15 and seat.z < 1.63:
			return -1.0
	for obstacle: Footprint in _local:
		gap = minf(gap, obstacle.distance_to(p))
		if gap < 0.055:
			return -1.0
	return gap


func _sow(p: Vector2, extra: bool) -> void:
	var gap: float = _clearance(p)
	if gap < 0.0:
		return
	var patch: float = _noise.get_noise_2dv(p) + 0.38 * _noise.get_noise_2dv(p * 3.6)
	var edge: float = 1.0 - smoothstep(0.14, 0.87 + patch * 0.42, gap)
	var long: float = _meadow(p)
	var r: float = _rng.randf()
	if r > 0.53 + patch * 0.72 + edge * 0.53 + long * 0.30:
		return
	if long > 0.0 and gap > 0.22 and (extra or _rng.randf() < long):
		var height: float = lerpf(0.085, clampf(_rng.randf_range(0.21, 0.385) + 0.08 * patch, 0.18, 0.4), long)
		var mixed: bool = _noise.get_noise_2dv(p * 1.85) < -0.22
		_add(Kind.VERGE if mixed else Kind.MEADOW, p, height * (0.78 if mixed else 1.0))
		# Densify just the richer bands. Neighbours inherit the local lean.
		if extra and patch > 0.12 and gap > 0.46 and _rng.randf() < 0.23:
			var companion: Vector2 = p + Vector2.from_angle(_rng.randf() * TAU) * 0.16
			_add(Kind.MEADOW, companion, height * 0.86)
		if _rng.randf() < 0.08 * long:
			_add(Kind.SEED, p, _rng.randf_range(0.35, 0.50))
	elif edge > 0.0 and _rng.randf() < edge:
		_add(Kind.VERGE, p, minf(gap * 1.3, _rng.randf_range(0.10, 0.19)))
	elif r < maxf(0.018, patch * 0.27):
		_add(Kind.TUFT, p, _rng.randf_range(0.065, 0.117))
	else:
		_add(Kind.LAWN, p, _rng.randf_range(0.032, 0.059))
	if edge > 0.0 and long < 0.2 and _rng.randf() < edge_density * (0.33 + patch * 0.48):
		_edge_pocket(p, gap)
	if gap > 0.11 and _rng.randf() < flower_density * (0.002 + 0.047 * edge + 0.006 * long):
		var choice: float = _rng.randf()
		var kind: int = Kind.DAISY
		if choice > 0.94:
			kind = Kind.DANDELION
		elif choice > 0.83:
			kind = Kind.VIOLET
		elif choice > 0.62:
			kind = Kind.CLOVER
		elif choice > 0.36:
			kind = Kind.BUTTERCUP
		_cluster(p, kind, long)


func _turf_patches() -> void:
	# Several short, curved blades per instance. Vary both patch and clump scale.
	for i: int in roundi(425 * density * turf_density):
		var p: Vector2 = _centre + Vector2(_rng.randf() - 0.5, _rng.randf() - 0.5) * TILE
		if p.distance_to(_green_centre) > _green_radius or _noise.get_noise_2dv(p * 1.7) < -0.23:
			continue
		var spread: float = _rng.randf_range(0.085, 0.37)
		var base: float = _rng.randf_range(0.024, 0.042)
		for j: int in _rng.randi_range(2, 6):
			var q: Vector2 = p + Vector2.from_angle(_rng.randf() * TAU) * spread * _rng.randf()
			# The verge already has its own ground layer beside the furniture.
			if _clearance(q) > 0.43:
				_add(Kind.LAWN, q, base * _rng.randf_range(0.84, 1.17))


func _edge_pocket(p: Vector2, gap: float) -> void:
	# Break up the verge with short satellites and occasional taller sheltered blades.
	for j: int in _rng.randi_range(1, 3):
		var q: Vector2 = p + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.06, 0.29)
		var room: float = _clearance(q)
		if room < 0.055:
			continue
		if j == 0 and room > 0.15 and gap > 0.13:
			_add(Kind.VERGE, q, _rng.randf_range(0.122, 0.196))
		else:
			_add(Kind.TUFT, q, minf(room, _rng.randf_range(0.048, 0.104)))


func _cluster(p: Vector2, kind: int, long: float) -> void:
	for i: int in _rng.randi_range(3, 6):
		var q: Vector2 = p + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.02, 0.23)
		if _clearance(q) > 0.10:
			var form: int = 2 if i == 1 and _rng.randf() < 0.52 else (1 if i == 2 else 0)
			var height: float = _rng.randf_range(0.114, 0.176) + long * 0.14
			_add(kind, q, height * (0.74 if form == 2 else 1.0), form)


func _accents() -> void:
	# Small uneven pockets beside the legs and the less visited rim.
	var points: Array[Vector2] = [
		_xz(_bench.transform * Vector3(-0.93, 0, 0.25)),
		_xz(_bench.transform * Vector3(0.99, 0, -0.17)),
		_pump + Vector2(-1.74, 0.42), _pump + Vector2(1.46, -1.10),
		_pump + Vector2(-0.66, -1.77), _pump + Vector2(-1.52, -0.96),
		_xz(_bench.transform * Vector3(-0.48, 0, -0.52)),
		_xz($"../StreetLamps/Green".position) + Vector2(-0.24, 0.17),
		_xz($"../Fingerpost".position) + Vector2(0.28, -0.12),
		_xz($"../LitterBin".position) + Vector2(-0.33, 0.23),
		_xz($"../Noticeboard".position) + Vector2(0.82, -0.26)]
	var species: Array[int] = [Kind.DAISY, Kind.CLOVER, Kind.BUTTERCUP, Kind.CLOVER,
		Kind.DAISY, Kind.CLOVER, Kind.VIOLET, Kind.DAISY, Kind.BUTTERCUP, Kind.CLOVER, Kind.DAISY]
	for i: int in points.size():
		var p: Vector2 = points[i]
		if not Rect2(_centre - Vector2.ONE * TILE * 0.5, Vector2.ONE * TILE).has_point(p):
			continue
		if _rng.randf() < flower_density:
			_cluster(p, species[i], 0.0)
		for j: int in roundi(8 * density):
			var q: Vector2 = p + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.04, 0.29)
			if _clearance(q) > 0.09:
				if j % 3 == 0 and i >= 6:
					_add(Kind.VERGE, q, _rng.randf_range(0.13, 0.18))
				else:
					_add(Kind.TUFT, q, _rng.randf_range(0.06, 0.12))


func _add(kind: int, p: Vector2, height: float, form: int = 0) -> void:
	var variant: int = posmod(roundi(_centre.x + _centre.y * 2) + kind, 3) if kind <= Kind.MEADOW else form
	var key: int = kind * 3 + variant
	if not _batches.has(key):
		_batches[key] = []
	var y: float = 0.006 if not menu_foreground and p.distance_squared_to(_green_centre) < _green_radius * _green_radius else -0.001
	var rotation: Basis = Basis(Vector3.UP, _rng.randf() * TAU)
	var width: float = height * _rng.randf_range(0.86, 1.18)
	var location: Vector3 = Vector3(p.x - _centre.x, y, p.y - _centre.y)
	var basis: Basis = rotation.scaled_local(Vector3(width, height, width))
	if kind == Kind.MEADOW or kind == Kind.SEED:
		basis.y += Vector3(0.86, 0.0, 0.41) * height * (0.12 + _noise.get_noise_2dv(p) * 0.38)
	_batches[key].append(Transform3D(basis, location))


func _publish(key: int, transforms: Array) -> void:
	if not _meshes.has(key):
		_meshes[key] = Plant.new().build(floori(key / 3.0), key % 3, _material)
	var batch: MultiMesh = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = _meshes[key]
	batch.instance_count = transforms.size()
	var limit: float = 0.0
	for i: int in transforms.size():
		var t: Transform3D = transforms[i]
		batch.set_instance_transform(i, t)
		var tint: Color = PALETTE[_rng.randi_range(0, PALETTE.size() - 1)]
		var patch: float = _noise.get_noise_2dv((_centre + _xz(t.origin)) * 0.68)
		if key >= Kind.DAISY * 3:
			tint = tint.lerp(Color.WHITE, 0.65)
		else:
			tint = tint.lerp(Color(1.16, 1.04, 0.84), clampf(patch + (0.38 if key >= Kind.MEADOW * 3 else 0.16), 0.0, 0.82))
		tint.a = _rng.randf() * TAU
		batch.set_instance_custom_data(i, tint)
		limit = maxf(limit, t.basis.y.length())
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.position = Vector3(_centre.x, 0, _centre.y)
	node.multimesh = batch
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	node.extra_cull_margin = 0.13
	node.visibility_range_end = lerpf(lawn_distance, meadow_distance, smoothstep(0.05, 0.28, limit)) + TILE * 0.78
	add_child(node)
