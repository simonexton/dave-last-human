extends Node3D

const NigelMotion = preload("res://scenes/characters/nigel/nigel_motion.gd")
const DuckAudio = preload("res://scenes/wildlife/duck_audio.gd")

@export_range(0.0, 0.06, 0.001) var drift: float = 0.022
@export_range(0.55, 0.75, 0.01) var subject_anchor: float = 0.68
@export_range(0.1, 0.6, 0.01) var waddle_speed: float = NigelMotion.Stride.MENU_SPEED
@onready var dave: DaveV2 = $Dave
@onready var camera: Camera3D = $Camera
@onready var duck: NigelMotion = $Nigel
@onready var quack: AudioStreamPlayer3D = $Nigel/Quack
@onready var _home: Vector3 = camera.position
enum Motion { REST, FACE_STOP, WALK, FACE_CAMERA }
var _motion: Motion = Motion.REST
var _stops: Array[Vector3] = []
var _index: int = 0
var _time: float = 0
var _wait: float = 3.5
var _call: float = 12.0


func _enter_tree() -> void:
	# Strip inspection nodes before the reused props enter the scene tree.
	for prop: Node in $Scenery.get_children():
		var interaction: Node = prop.get_node_or_null(^"Interactable")
		if interaction:
			interaction.free()


func _ready() -> void:
	_scatter_grass()
	for stop: Node3D in $Stops.get_children():
		_stops.append(stop.position)
	_index = 1 if _stops.size() > 1 else 0
	quack.stream = DuckAudio.make_sound(0.31)
	get_viewport().size_changed.connect(_compose)
	_compose()


func _scatter_grass() -> void:
	# One draw batch of small clay leaves, with a clear patch for the actors.
	var batch: MultiMesh = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	var leaf: SphereMesh = SphereMesh.new()
	leaf.radial_segments = 8
	leaf.rings = 3
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	leaf.material = material
	batch.mesh = leaf
	batch.instance_count = 900
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 157
	var index: int = 0
	for clump: int in 300:
		var pos: Vector3 = Vector3(rng.randf_range(-6, 6), 0, rng.randf_range(-6, 1.65))
		if pos.x > 0.22 and pos.x < 1.95 and pos.z > -0.85:
			continue
		var height: float = rng.randf_range(0.044, 0.16)
		var bloom: bool = rng.randf() < 0.12
		for side: int in range(-1, 2):
			var tilt: float = side * 0.63 + rng.randf_range(-0.16, 0.16)
			var shape: Basis = Basis(Vector3.BACK, tilt) * Basis.from_scale(Vector3(0.045, height, 0.045))
			var tint: Color = Color("496728") if side == 0 else Color("658435")
			var origin: Vector3 = pos
			if bloom and side == 0:
				shape = Basis.from_scale(Vector3(0.065, 0.045, 0.065))
				origin.y += height * 0.62
				tint = Color("fff1cc") if clump % 2 else Color("f4bc43")
			batch.set_instance_transform(index, Transform3D(shape, origin))
			batch.set_instance_color(index, tint.srgb_to_linear())
			index += 1
	batch.visible_instance_count = index
	var foliage: MultiMeshInstance3D = MultiMeshInstance3D.new()
	foliage.multimesh = batch
	add_child(foliage)


func _compose() -> void:
	var screen: Vector2 = get_viewport().get_visible_rect().size
	var width: float = 2.0 * _home.z * tan(deg_to_rad(camera.fov * 0.5)) * screen.aspect()
	_home.x = $Dave.position.x - width * (subject_anchor - 0.5)
	camera.position = _home


func _process(delta: float) -> void:
	_time += delta
	var movement: float = 0.0 if Preferences.values["reduced"] else drift
	camera.position = _home + Vector3(sin(_time * 0.26), 0.45 * sin(_time * 0.35), 0) * movement
	$Scenery/tree3/Bough.rotation.z = movement * sin(_time * 0.74)
	$Scenery/tree4/Crown.rotation.z = movement * sin(_time * 0.58)
	_call -= delta
	var reduced: bool = Preferences.values["reduced"] != 0
	dave.update_secondary_idle(delta, not reduced and not SceneFade.busy)
	if _call <= 0.0 and _motion == Motion.REST:
		if not reduced:
			duck.play(&"curious_tilt")
		quack.play()
		_call = randf_range(20, 50)
	if reduced:
		return
	duck.advance(delta)
	if _motion == Motion.REST:
		_wait -= delta
		if _wait <= 0.0 and not _stops.is_empty():
			var offset: Vector3 = _stops[_index] - duck.position
			_turn(atan2(offset.x, offset.z), Motion.FACE_STOP)
		return
	duck.transform = duck.stride.pose
	if not duck.stride.finished:
		return
	match _motion:
		Motion.FACE_STOP:
			_motion = Motion.WALK
			duck.travel(PackedVector3Array([duck.position, _stops[_index]]), duck.rotation.y, waddle_speed, 1.0)
		Motion.WALK:
			_turn(1.95 - PI, Motion.FACE_CAMERA)
		Motion.FACE_CAMERA:
			_motion = Motion.REST
			_wait = randf_range(4.0, 10.0)
			_index = (_index + 1) % _stops.size()
			duck.play(&"idle")


func _turn(yaw: float, state: Motion) -> void:
	_motion = state
	var angle: float = angle_difference(duck.rotation.y, yaw)
	duck.travel(PackedVector3Array([duck.position]), duck.rotation.y, 0.32, 1.1, angle)
