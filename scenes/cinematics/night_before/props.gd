extends Node3D

## Temporary camera sets. All dimensions are in metres.
const CREAM: Color = Color("ffe5af")
const PINE: Color = Color("18443e")
const WOOD: Color = Color("965935")
const INK: Color = Color("2b2829")
const RED: Color = Color("b34832")
const BRASS: Color = Color("d7953e")

var cab: Node3D = Node3D.new()
var shelf: Node3D = Node3D.new()
var sign: Node3D = Node3D.new()
var notice: Node3D = Node3D.new()
var curtains: Array[Node3D] = []
var clock: Label3D
var wave: OmniLight3D
var ornament: MeshInstance3D
var lanterns: Array[OmniLight3D] = []


func _ready() -> void:
	for set_piece: Node3D in [cab, shelf, sign, notice]:
		add_child(set_piece)
	_signs()
	_dashboard()
	_breakfast()
	_camp()


func _mesh(parent: Node3D, shape: Mesh, p: Vector3, colour: Color) -> MeshInstance3D:
	var part: MeshInstance3D = MeshInstance3D.new()
	var finish: StandardMaterial3D = StandardMaterial3D.new()
	finish.albedo_color = colour
	part.mesh = shape
	part.material_override = finish
	part.position = p
	parent.add_child(part)
	return part


func _box(parent: Node3D, p: Vector3, size: Vector3, colour: Color) -> MeshInstance3D:
	var shape: BoxMesh = BoxMesh.new()
	shape.size = size
	return _mesh(parent, shape, p, colour)


func _round(parent: Node3D, p: Vector3, radius: float, h: float, colour: Color, top: float = -1) -> MeshInstance3D:
	var shape: CylinderMesh = CylinderMesh.new()
	shape.bottom_radius = radius
	shape.top_radius = radius if top < 0 else top
	shape.height = h
	return _mesh(parent, shape, p, colour)


func _type(parent: Node3D, p: Vector3, words: String, size: float, colour: Color) -> Label3D:
	var label: Label3D = Label3D.new()
	label.position = p
	label.font_size = 72
	label.pixel_size = size / 72
	label.modulate = colour
	label.outline_size = 0
	label.text = words
	parent.add_child(label)
	return label


func _light(parent: Node3D, p: Vector3, radius: float, power: float, tint: Color) -> OmniLight3D:
	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.position = p
	lamp.omni_range = radius
	lamp.light_energy = power
	lamp.light_color = tint
	parent.add_child(lamp)
	return lamp


func _signs() -> void:
	for side: int in [-1, 1]:
		_box(sign, Vector3(side * 1.1, 1.02, 0), Vector3(0.13, 2.1, 0.13), WOOD)
	_box(sign, Vector3(0, 1.72, 0.1), Vector3(2.96, 1.34, 0.14), PINE)
	_box(sign, Vector3(0, 1.72, 0.18), Vector3(2.84, 1.22, 0.04), CREAM)
	_type(sign, Vector3(0, 2.07, 0.21), "W E L C O M E   T O", 0.133, PINE)
	_type(sign, Vector3(0, 1.75, 0.21), "MUDDLECOMBE", 0.295, PINE)
	_type(sign, Vector3(0, 1.37, 0.21), "Please drive carefully", 0.149, RED)
	_box(notice, Vector3.ZERO, Vector3(1.54, 0.84, 0.032), PINE)
	_box(notice, Vector3(0, 0, 0.02), Vector3(1.49, 0.79, 0.018), CREAM)
	_type(notice, Vector3(0, 0.244, 0.033), "RECEPTION CLOSED", 0.12, RED)
	_type(notice, Vector3(0, 0.026, 0.033), "Late arrivals welcome.", 0.083, PINE)
	_type(notice, Vector3(0, -0.197, 0.033), "Please find a pitch and\nregister in the morning.", 0.082, INK)


func _dashboard() -> void:
	_box(cab, Vector3(0, 1.22, 0.74), Vector3(2.35, 2.5, 0.1), PINE)
	_box(cab, Vector3(0, 1.55, 0.66), Vector3(2, 0.77, 0.08), WOOD)
	for i: int in 22:
		_box(cab, Vector3(-1.01 + i * 0.096, 1.55, 0.59), Vector3(0.097, 0.74, 0.045), CREAM if i % 2 else RED)
	for side: int in [-1, 1]:
		_box(cab, Vector3(side * 1.04, 0.47, 0), Vector3(0.12, 1.05, 3), PINE)
		_box(cab, Vector3(side * 1.04, 1.5, 0.45), Vector3(0.13, 1.2, 0.19), CREAM)
		_box(cab, Vector3(side * 0.41, 1.0, 0.28), Vector3(0.65, 1.08, 0.22), Color("865136"))
	_box(cab, Vector3(0, 2.13, 0), Vector3(2.2, 0.1, 3), CREAM)
	_box(cab, Vector3(0, 0.84, -0.88), Vector3(2.12, 0.22, 0.56), PINE)
	var rim: TorusMesh = TorusMesh.new()
	rim.inner_radius = 0.194
	rim.outer_radius = 0.226
	_mesh(cab, rim, Vector3(0.37, 1.04, -0.47), INK).rotation.x = 1.05
	_round(cab, Vector3(0.37, 0.92, -0.56), 0.05, 0.35, INK).rotation.x = 0.65
	_radio(cab, Vector3(-0.33, 0.95, -0.79))
	_round(cab, Vector3(-0.65, 1.045, -0.74), 0.054, 0.19, CREAM, 0.072)
	_round(cab, Vector3(-0.65, 1.05, -0.74), 0.066, 0.08, RED)
	_box(cab, Vector3(-0.09, 0.99, -0.72), Vector3(0.18, 0.08, 0.14), RED)
	_type(cab, Vector3(-0.09, 0.993, -0.647), "Digestives", 0.028, CREAM)
	_round(cab, Vector3(-0.29, 1.83, -0.65), 0.003, 0.5, INK)
	ornament = _box(cab, Vector3(-0.29, 1.56, -0.65), Vector3(0.07, 0.07, 0.07), BRASS)
	_light(cab, Vector3(-0.24, 1.67, -0.85), 2.3, 0.94, CREAM)


func _radio(parent: Node3D, p: Vector3) -> void:
	_box(parent, p + Vector3.UP * 0.092, Vector3(0.31, 0.184, 0.13), WOOD)
	_box(parent, p + Vector3(0, 0.094, 0.067), Vector3(0.282, 0.147, 0.012), CREAM)
	for i: int in 9:
		_box(parent, p + Vector3(-0.061, 0.045 + i * 0.012, 0.077), Vector3(0.122, 0.006, 0.008), INK)
	_box(parent, p + Vector3(0.068, 0.126, 0.077), Vector3(0.112, 0.043, 0.014), PINE)
	_box(parent, p + Vector3(0.05, 0.126, 0.085), Vector3(0.003, 0.036, 0.005), BRASS)
	for i: int in 2:
		_round(parent, p + Vector3(0.039 + i * 0.058, 0.062, 0.086), 0.022, 0.027, INK).rotation.x = PI / 2


func _breakfast() -> void:
	_box(shelf, Vector3(0, -0.05, 0), Vector3(2.7, 0.1, 1.12), WOOD)
	_box(shelf, Vector3(0, 0.13, -0.36), Vector3(2.8, 0.32, 0.06), PINE)
	for side: int in [-1, 1]:
		for i: int in 8:
			_box(shelf, Vector3(side * (0.61 + 0.055 * i), 0.67, -0.25), Vector3(0.056, 0.92, 0.05), RED if i % 2 else CREAM)
	_box(shelf, Vector3(0.22, 0.121, 0), Vector3(0.414, 0.242, 0.14), RED)
	_box(shelf, Vector3(0.22, 0.13, 0.073), Vector3(0.382, 0.185, 0.016), INK)
	clock = _type(shelf, Vector3(0.22, 0.13, 0.085), "3:16", 0.148, Color("ffba6c"))
	_radio(shelf, Vector3(0.61, 0, -0.06))
	_round(shelf, Vector3(-0.36, 0.136, -0.034), 0.18, 0.27, CREAM, 0.11)
	_round(shelf, Vector3(-0.36, 0.278, -0.034), 0.123, 0.028, PINE)
	_round(shelf, Vector3(-0.36, 0.308, -0.034), 0.036, 0.052, INK)
	_round(shelf, Vector3(-0.537, 0.184, -0.034), 0.058, 0.25, CREAM, 0.036).rotation.z = 0.91
	var hoop: TorusMesh = TorusMesh.new()
	hoop.outer_radius = 0.19
	hoop.inner_radius = 0.16
	_mesh(shelf, hoop, Vector3(-0.36, 0.267, -0.034), INK).rotation.x = PI / 2
	mug(shelf, Vector3(-0.086, 0, 0.195))
	_light(shelf, Vector3(0.1, 0.54, 0.57), 1.7, 0.87, CREAM)


func dress_windows(body: Node3D) -> void:
	for z: float in [-1.5, 0, 1.5]:
		for side: int in [-1, 1]:
			var cloth: Node3D = Node3D.new()
			body.add_child(cloth)
			curtains.append(cloth)
			cloth.position = Vector3(1.043 if z != 0 else 1.09, 1.91, z + side * 0.66)
			for i: int in 9:
				_box(cloth, Vector3(0, 0, -side * (0.036 + i * 0.073)), Vector3(0.012, 0.63, 0.074), RED if i % 2 else CREAM)


func side_table(chair: Node3D) -> MeshInstance3D:
	var table: MeshInstance3D = _box(chair, Vector3(-0.63, 0.21, 0.1), Vector3(0.43, 0.42, 0.42), WOOD)
	mug(table, Vector3(0, 0.21, 0))
	return table


func mug(parent: Node3D, p: Vector3) -> void:
	_round(parent, p + Vector3.UP * 0.069, 0.066, 0.138, Color("9ed9c7"))
	_round(parent, p + Vector3.UP * 0.138, 0.069, 0.008, PINE)
	_round(parent, p + Vector3.UP * 0.143, 0.059, 0.002, INK)
	var handle: TorusMesh = TorusMesh.new()
	handle.inner_radius = 0.029
	handle.outer_radius = 0.04
	_mesh(parent, handle, p + Vector3(0.077, 0.077, 0), PINE).rotation.x = PI / 2


func _camp() -> void:
	for x: float in [-51, -43]:
		var tent: MeshInstance3D = _round(self, Vector3(x, 5.05, 82), 2.2, 2.1, Color("c68d4f"), 0.12)
		(tent.mesh as CylinderMesh).radial_segments = 8
		lanterns.append(_light(self, Vector3(x, 4.8, 79.85), 4.2, 2, Color("ffac58")))
	_round(self, Vector3(6, 26.7, -157), 5, 3.4, INK)
	var dome: SphereMesh = SphereMesh.new()
	dome.radius = 5
	dome.height = 10
	_mesh(self, dome, Vector3(6, 28.4, -157), Color("475968"))
	wave = _light(self, Vector3.ZERO, 16, 0, Color("a5dce8"))
