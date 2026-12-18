extends RefCounted

## Local units are fractions of mature height. UV.x is flexibility.
enum Kind { LAWN, TUFT, VERGE, MEADOW, SEED, DAISY, BUTTERCUP, CLOVER, VIOLET, DANDELION }
const GREENS: Array[Color] = [Color("8fa84a"), Color("779542"), Color("a5b853"), Color("799b54")]
const BLOOMS: Array[Color] = [Color("fff9eb"), Color("ffd32b"), Color("fff6d9"), Color("b198de"), Color("ffbd15")]

var _points: PackedVector3Array
var _normals: PackedVector3Array
var _colours: PackedColorArray
var _uv: PackedVector2Array
var _indices: PackedInt32Array
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _flex: float = 1.0
var _fine: float = 0.0


func build(kind: int, variant: int, material: Material) -> ArrayMesh:
	_rng.seed = 210500 + kind * 10 + variant
	if kind <= Kind.MEADOW:
		_grass(kind, variant)
	elif kind == Kind.SEED:
		_seed_head()
	else:
		_flex = 0.42
		_flower(kind, variant)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _points
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colours
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	return mesh


func _point(p: Vector3, normal: Vector3, colour: Color) -> void:
	_points.append(p)
	_normals.append(normal.normalized())
	_colours.append(colour.srgb_to_linear())
	_uv.append(Vector2(_flex, _fine))


func _span(a: Vector3, b: Vector3, half_width: Vector3, normal: Vector3, base: Color, end: Color) -> void:
	var i: int = _points.size()
	_point(a - half_width, normal, base)
	_point(a + half_width, normal, base)
	_point(b - half_width, normal, end)
	_point(b + half_width, normal, end)
	_indices.append_array(PackedInt32Array([i, i+1, i+2, i+2, i+1, i+3]))


func _radial(angle: float) -> Vector3:
	return Vector3(cos(angle), 0, sin(angle))


func _grass(kind: int, variant: int) -> void:
	var count: int = [5, 8, 9, 9][kind] + variant
	var width: float = [0.106, 0.081, 0.058, 0.036][kind]
	for k: int in count:
		_fine = 0.61 if kind == Kind.MEADOW and k % 2 == 1 else 0.0
		var out: Vector3 = _radial(k * 2.4 + _rng.randf_range(-0.32, 0.32))
		var side: Vector3 = out.cross(Vector3.UP) * width * _rng.randf_range(0.72, 1.15)
		var spread: float = float(k) / count
		var start: Vector3 = out * spread * (0.32 if kind == Kind.LAWN else 0.16)
		var reach: Vector3 = out * (0.12 + spread * _rng.randf_range(0.32, 0.7))
		var up: Vector3 = Vector3.UP * (1.0 if k == 0 else _rng.randf_range(0.76, 1.0) - 0.30 * spread)
		var mid: Vector3 = start + up * 0.61 + reach * _rng.randf_range(0.14, 0.32)
		var normal: Vector3 = Vector3.UP + out * 0.5
		var green: Color = GREENS[_rng.randi_range(0, GREENS.size() - 1)]
		if kind == Kind.LAWN:
			green = green.lerp(Color("829039"), 0.51)
		var gold: Color = green.lerp(Color("d8d975"), 0.49 if kind == Kind.MEADOW else 0.32)
		var i: int = _points.size()
		_point(start - side, normal, green.darkened(0.39))
		_point(start + side, normal, green.darkened(0.33))
		_point(mid - side * 0.78, normal, green)
		_point(mid + side * 0.78, normal, green.lightened(0.04))
		_indices.append_array(PackedInt32Array([i, i+1, i+2, i+2, i+1, i+3]))
		if kind >= Kind.VERGE:
			var arch: Vector3 = start + up * 0.92 + reach * 0.59
			_point(arch - side * 0.43, normal, gold)
			_point(arch + side * 0.43, normal, green)
			_indices.append_array(PackedInt32Array([i+2, i+3, i+4, i+4, i+3, i+5]))
			i += 2
		_point(start + up + reach, Vector3.UP, gold)
		_indices.append_array(PackedInt32Array([i+2, i+3, i+4]))


# Six-sided petal or leaf with a lifted tip.
func _petal(base: Vector3, axis: Vector3, side: Vector3, normal: Vector3, colour: Color) -> void:
	var i: int = _points.size()
	_point(base, normal, colour.darkened(0.19))
	_point(base + axis * 0.38 - side * 0.77, normal - side.normalized() * 0.25, colour)
	_point(base + axis * 0.38 + side * 0.77, normal + side.normalized() * 0.25, colour)
	_point(base + axis * 0.84 - side * 0.83, normal, colour)
	_point(base + axis * 0.84 + side * 0.83, normal, colour)
	_point(base + axis + normal * side.length() * 0.36, normal, colour.lightened(0.13))
	_indices.append_array(PackedInt32Array([i,i+1,i+2, i+1,i+3,i+2, i+2,i+3,i+4, i+3,i+5,i+4]))


func _stem(a: Vector3, b: Vector3, width: float, colour: Color) -> void:
	_span(a, b, Vector3.RIGHT * width, Vector3.UP, colour.darkened(0.2), colour)
	_span(a, b, Vector3.BACK * width, Vector3.UP, colour.darkened(0.2), colour)


func _seed_head() -> void:
	var straw: Color = Color("d7b663")
	var joint: Vector3 = Vector3(0.055, 0.78, 0)
	_stem(Vector3.ZERO, joint, 0.007, Color("97a74a"))
	_stem(joint, Vector3(0.22, 0.99, 0), 0.005, straw)
	for i: int in 6:
		var base: Vector3 = joint + Vector3(0.027, 0.035, 0) * i
		var ear: Vector3 = base + Vector3(0.085, 0.037, 0.058 if i % 2 else -0.058)
		_stem(base, ear, 0.003, straw)
		_petal(ear, Vector3(0.056, -0.048, 0), Vector3.BACK * 0.018, Vector3(0.5, 1, 0), straw)


# Four cross sections make a rounded outline. Lift the edges and bend the
# petal progressively out of the flower's plane towards the tip.
func _cup(base: Vector3, axis: Vector3, side: Vector3, n: Vector3, lift: float, colour: Color) -> void:
	var i: int = _points.size()
	_point(base, n, colour.darkened(0.21))
	for j: int in 3:
		var t: float = [0.31, 0.68, 0.91][j]
		var width: float = [0.69, 1.0, 0.66][j]
		var centre: Vector3 = base + axis * t + n * lift * t * t
		var normal: Vector3 = n - axis.normalized() * (t * 0.45)
		var tint: Color = colour.lightened(0.045 * j)
		_point(centre - side * width, normal + side.normalized() * 0.25, tint)
		_point(centre + side * width, normal - side.normalized() * 0.25, tint)
	_point(base + axis + n * lift, n - axis.normalized() * 0.5, colour.lightened(0.12))
	_indices.append_array(PackedInt32Array([i,i+1,i+2, i+1,i+3,i+2, i+2,i+3,i+4,
		i+3,i+5,i+4, i+4,i+5,i+6, i+5,i+7,i+6]))


func _heart(base: Vector3, d: Vector3, size: float, leaf: Color) -> void:
	var side: Vector3 = d.cross(Vector3.UP)
	var i: int = _points.size()
	_point(base + d * size * 0.35 + Vector3.UP * size * 0.42, Vector3.UP, leaf.lightened(0.12))
	for k: int in 12:
		var angle: float = k * TAU / 12
		var x: float = sin(angle)
		var z: float = cos(angle)
		var along: float = 0.36 + 0.64 * z + 0.34 * pow(maxf(-z, 0.0), 5)
		var crosswise: float = x * (0.57 - 0.28 * z)
		var pos: Vector3 = d * along + side * crosswise + Vector3.UP * (0.21 + along * 0.18)
		_point(base + pos * size, Vector3.UP + side * crosswise, leaf)
		_indices.append_array(PackedInt32Array([i, i+1+k, i+1+(k+1)%12]))


func _leaves(kind: int) -> void:
	var green: Color = Color("7b9d43")
	for k: int in (3 if kind == Kind.CLOVER else 5):
		var d: Vector3 = _radial(k * 2.4)
		var top: Vector3 = Vector3.UP * _rng.randf_range(0.12, 0.32) + d * 0.24
		var leaf: Color = green.lightened(_rng.randf_range(0, 0.12))
		if kind == Kind.CLOVER:
			_stem(Vector3.ZERO, top, 0.011, leaf)
			for j: int in 3:
				var lobe: Vector3 = _radial(j * TAU / 3.0 + k)
				_cup(top, lobe * 0.189, lobe.cross(Vector3.UP) * 0.108, Vector3.UP, 0.057, leaf)
		elif kind == Kind.VIOLET:
			_stem(Vector3.ZERO, top * 0.67, 0.011, leaf)
			_heart(top * 0.67, d, 0.22, leaf)
		else:
			var long_leaf: bool = kind == Kind.DANDELION
			var axis: Vector3 = top + d * (0.26 if long_leaf else 0.105) + Vector3.UP * 0.17
			_cup(Vector3.ZERO, axis, d.cross(Vector3.UP) * (0.075 if long_leaf else 0.115), Vector3.UP, -0.14, leaf)


func _flower(kind: int, variant: int) -> void:
	var colour: Color = BLOOMS[kind - Kind.DAISY]
	var leaf: Color = Color("80a33f")
	var mid: Vector3 = Vector3(-0.03, 0.46, 0)
	var neck: Vector3 = Vector3(0.032, 0.77, 0.025)
	var head: Vector3 = Vector3(0.14, 0.94, 0)
	_stem(Vector3.ZERO, mid, 0.016, leaf)
	_stem(mid, neck, 0.014, leaf)
	_stem(neck, head, 0.012, leaf)
	_leaves(kind)
	var tilt: float = 1.06 if kind == Kind.VIOLET else (0.23 if variant == 0 else 0.66)
	var n: Vector3 = Vector3(sin(tilt), cos(tilt), 0)
	var right: Vector3 = n.cross(Vector3.BACK)
	if kind == Kind.CLOVER or variant == 2:
		var bud: bool = variant == 2
		var count: int = 7 if bud else 21
		for k: int in count:
			var d: Vector3 = right.rotated(n, k * 2.4)
			var level: float = float(k) / count
			var axis: Vector3 = d * (0.083 if bud else 0.151) * sqrt(1.0 - level * level)
			axis += n * (0.15 * level - (0.0 if bud else 0.054))
			var tint: Color = leaf.lerp(colour, smoothstep(0.0, 0.58, level)) if bud else colour
			_cup(head, axis, d.cross(n) * (0.044 if bud else 0.059), n, 0.062, tint)
		return
	var petals: int = 12 if kind == Kind.DAISY else (25 if kind == Kind.DANDELION else 5)
	for k: int in petals:
		var d: Vector3 = right.rotated(n, k * TAU / petals)
		var length: float = _rng.randf_range(0.195, 0.245)
		var width: float = 0.054 if petals > 5 else 0.132
		var lift: float = 0.032 if kind == Kind.DAISY else 0.104
		var tint: Color = colour
		if kind == Kind.VIOLET:
			length *= 1.22 if k == 0 else 0.89
			tint = colour.lerp(Color("8768b6"), 0.5 if k in [2, 3] else 0.1)
			lift = 0.049
		elif kind == Kind.DANDELION:
			length *= 0.66 if k % 2 else 1.0
			lift = 0.123 if k % 2 else 0.068
			width = 0.036
		elif variant == 1:
			lift += 0.087
			length *= 0.84
		_cup(head, d * length, d.cross(n) * width, n, lift, tint)
	var i: int = _points.size()
	_point(head + n * 0.10, n, Color("ffdf50"))
	for k: int in 10:
		var d: Vector3 = right.rotated(n, k * TAU / 10)
		_point(head + d * 0.055 + n * 0.082, n + d * 0.55, Color("ffce25"))
		_point(head + d * 0.082 + n * 0.014, n * 0.28 + d, Color("d98312"))
		var a: int = i + 1 + 2*k
		var b: int = i + 1 + 2*((k+1)%10)
		_indices.append_array(PackedInt32Array([i,a,b, a,a+1,b, b,a+1,b+1]))
