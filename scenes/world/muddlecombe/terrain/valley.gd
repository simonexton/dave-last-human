@tool
extends StaticBody3D

## Opening lane in world XZ. Reopen the scene after editing the knots.
@export var knots: PackedVector2Array = PackedVector2Array([
	Vector2(-58, 76), Vector2(-50, 70), Vector2(-42, 61),
	Vector2(-32, 57), Vector2(-19, 54), Vector2(-11, 46),
	Vector2(-14, 35), Vector2(-19, 20), Vector2(-14, 12),
	Vector2(-6, 7), Vector2.ZERO
])
const ORIGIN: Vector2 = Vector2(-82, -24)
const EXTENT: float = 128.0
const RESOLUTION: int = 512
var lane: Curve2D = Curve2D.new()


var camping: bool = false
const DRIVE: Vector2 = Vector2(-49,49)
const BAY: Vector2 = Vector2(-46,62)
const FORK: Vector2 = Vector2(-55,73)
const SPUR: Vector2 = Vector2(-51,77)


func _ready() -> void:
	if camping:
		knots = PackedVector2Array([Vector2(-58.64,75.36),FORK,Vector2(-50,66),
			Vector2(-46,63.5),Vector2(-40,63.6),Vector2(-36.7,58.9)]) + knots.slice(3)
	for i: int in knots.size():
		var tangent: Vector2 = (knots[mini(i + 1, knots.size() - 1)] - knots[maxi(0, i - 1)]) / 6.0
		lane.add_point(knots[i], -tangent, tangent)
	lane.bake_interval = 0.35
	var coverage: Image = _paint()
	var ground: ShaderMaterial = preload("res://assets/materials/ground/village_ground.tres").duplicate()
	ground.set_shader_parameter("map_origin", ORIGIN)
	ground.set_shader_parameter("map_extent", Vector2.ONE * EXTENT)
	ground.set_shader_parameter("routes", ImageTexture.create_from_image(coverage))
	$"../VillageGreen".material_override = ground
	for x: int in range(-250, 250, 50):
		for z: int in range(-300, 200, 50):
			_tile(x, z, ground)
	if not Engine.is_editor_hint():
		$"../Verges".plant(coverage, ORIGIN, EXTENT, elevation)


## The foreground grade runs across the lane so that building pads stay level.
## Outside the opening corridor, blend broad hills into future landmark pads.
func elevation(p: Vector2) -> float:
	var grade: float = smoothstep(21, 45, p.y) + 2.0 * smoothstep(47, 59, p.y) + smoothstep(64, 71, p.y)
	if camping:
		# Level the swing of the entrance gate before blending back to the lane.
		grade = lerpf(3.0,grade,smoothstep(2.6,5.1,p.distance_to(Vector2(-50,66))))
	var edge: float = maxf(absf(p.x + 24) - 46, absf(p.y - 33) - 55)
	if edge <= 0:
		return grade
	var hills: float = 5.0 + 4.0 * sin(p.x * 0.054) * cos(p.y * 0.061) + 9.0 * smoothstep(75, 180, -p.y)
	var y: float = lerpf(grade, hills, smoothstep(0, 46, edge))
	for pad: Vector3 in [Vector3(74, 1, -6), Vector3(90, 3, 67), Vector3(-96, -3, -12),
			Vector3(-97, 10, -91), Vector3(103, 7, -91), Vector3(6, 25, -157)]:
		y = lerpf(pad.y, y, smoothstep(10, 46, p.distance_to(Vector2(pad.x, pad.z))))
	return y


func _paint() -> Image:
	var image: Image = Image.create_empty(RESOLUTION, RESOLUTION, false, Image.FORMAT_RGB8)
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.frequency = 0.38
	for z: int in RESOLUTION:
		for x: int in RESOLUTION:
			var p: Vector2 = ORIGIN + (Vector2(x, z) + Vector2.ONE * 0.5) * EXTENT / RESOLUTION
			var width: float = 1.65 + 0.55 * (1.0 - smoothstep(4, 10, p.distance_to(Vector2(-11, 46))))
			var inside: float = width - p.distance_to(lane.get_closest_point(p))
			inside = maxf(inside, 2.65 - p.length())
			if camping and p.x < -32 and p.y > 45:
				inside = maxf(inside,3.27-p.distance_to(BAY))
				inside = maxf(inside,1.91-p.distance_to(Geometry2D.get_closest_point_to_segment(p,DRIVE,BAY)))
				inside = maxf(inside,.78-p.distance_to(Geometry2D.get_closest_point_to_segment(p,FORK,SPUR)))
			elif not camping:
				inside = maxf(inside, 2.4 - p.distance_to(Vector2(-42, 61)))
			# Fade noise before the texture clamps across distant hills.
			var margin: int = mini(mini(x, z), RESOLUTION - 1 - maxi(x, z))
			var fade: float = smoothstep(0, 48, margin)
			image.set_pixel(x, z, Color(0.5 + inside / 5.0, 0.5 + fade * noise.get_noise_2dv(p * 3.5),
					0.5 + fade * noise.get_noise_2dv(p * 0.57)))
	image.generate_mipmaps()
	return image


## Each axis shares subdivision counts across tile boundaries, including
## where the one-metre foreground grid transitions to five-metre fields.
func _tile(x: int, z: int, material: Material) -> void:
	var nx: int = 50 if x >= -100 and x < 50 else 10
	var nz: int = 50 if z >= -50 and z < 100 else 10
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row: int in nz + 1:
		for col: int in nx + 1:
			var p: Vector2 = Vector2(x + col * 50.0 / nx, z + row * 50.0 / nz)
			var normal: Vector3 = Vector3(elevation(p - Vector2.RIGHT) - elevation(p + Vector2.RIGHT),
					2, elevation(p - Vector2.DOWN) - elevation(p + Vector2.DOWN)).normalized()
			surface.set_normal(normal)
			surface.set_uv(p)
			surface.add_vertex(Vector3(p.x, elevation(p), p.y))
			if row < nz and col < nx:
				var i: int = row * (nx + 1) + col
				for index: int in [i, i + 1, i + nx + 1, i + 1, i + nx + 2, i + nx + 1]:
					surface.add_index(index)
	surface.generate_tangents()
	var patch: MeshInstance3D = MeshInstance3D.new()
	patch.mesh = surface.commit()
	patch.material_override = material
	add_child(patch)
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = patch.mesh.create_trimesh_shape()
	add_child(collision)
