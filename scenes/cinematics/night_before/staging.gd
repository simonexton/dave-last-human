extends Node3D

const Shot = preload("res://scenes/cinematics/night_before/shot.gd")
const Props = preload("res://scenes/cinematics/night_before/props.gd")
const WORLD: PackedScene = preload("res://scenes/cinematics/night_before/exterior.tscn")

@onready var actor: DaveV2 = $Dave
@onready var props: Props = $Props
@onready var camera: Camera3D = $Camera
var van: Node3D
var chair: Node3D
var hut: Node3D
var field: StaticBody3D
var lane: Curve2D
var lighting: EnvironmentLighting
var parked: Transform3D
var spaces: Array[Node3D]
var _tyres: Array[Node3D] = []
var _table: MeshInstance3D
var _body: Node3D = Node3D.new()


func _ready() -> void:
	# Cinematic-only blocking. Open a verge for the sign and clear the walk to the hut.
	var exterior: Node3D = WORLD.instantiate() as Node3D
	add_child(exterior)
	for path: String in ["CountryLane/Hedge39", "CountryLane/Wall55", "Campsite/Pitch2/Peg-1", "Campsite/Entrance1"]:
		exterior.get_node(path).hide()
	# Set the birch back beyond camera rather than blocking the first bend.
	var birch: Node3D = exterior.get_node("CountryLane/AlongLane12")
	birch.position = Vector3(-25, 0.15625, 27)
	birch.show()
	lighting = exterior.get_node("WorldEnvironment")
	field = exterior.get_node("Village/Field")
	lane = field.get("lane")
	van = exterior.get_node("Campsite/Campervan")
	chair = exterior.get_node("Campsite/Deckchair")
	hut = exterior.get_node("Campsite/Reception")
	parked = van.global_transform
	van.add_child(_body)
	for piece: Node in van.get_children():
		if piece.name.ends_with("Tyre"):
			_tyres.append(piece)
		elif piece is MeshInstance3D and not piece.name.ends_with("Hub"):
			piece.reparent(_body)
	props.dress_windows(_body)
	actor.animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	hut.get_node("Notice").hide()
	hut.get_node("Paper").hide()
	props.notice.global_transform = hut.global_transform.translated_local(Vector3(0, 1.55, 1.49))
	props.sign.global_transform = _road(74).rotated_local(Vector3.UP, PI).translated_local(Vector3(3.27, 0, 0))
	props.sign.global_position.y = field.call("elevation", Vector2(props.sign.position.x, props.sign.position.z))
	props.sign.rotation = Vector3(0, props.sign.rotation.y, 0)
	props.shelf.position = Vector3(-53, 5, 76)
	props.shelf.rotation.y = -0.7
	spaces = [self, van, hut, props.cab, props.shelf, chair, props.sign]
	_table = props.side_table(chair)
	var dressing: Script = preload("res://scenes/world/muddlecombe/holiday/dressing.gd")
	dressing.desk(hut)
	dressing.person(hut,"Margaret",Vector3(0,.04,1.58))
	var pitch: Node3D = dressing.root(self,"Neighbours",Vector3(-51,4,83))
	pitch.rotation.y = PI
	dressing.caravan(pitch)
	dressing.person(pitch,"Barry",Vector3(1.21,0,2.57))
	dressing.person(pitch,"Jean",Vector3(-1.02,0,2.24))


func _point(distance: float) -> Vector3:
	var p: Vector2 = lane.sample_baked(distance)
	return Vector3(p.x, field.call("elevation", p), p.y)


func _road(distance: float) -> Transform3D:
	var heading: Vector3 = _point(distance - 1.55) - _point(distance + 1.55)
	return Transform3D(Basis.looking_at(-heading), _point(distance))


func prepare(shot: Shot) -> void:
	var id: StringName = shot.name
	lighting.transition_seconds = 0 if id in [&"Somerset", &"Kettle"] else 1.6
	if lighting.current_profile != shot.light:
		lighting.set_time_of_day(shot.light)
	props.cab.visible = shot.space == 3
	props.shelf.visible = shot.space == 4
	van.visible = not props.cab.visible
	props.sign.visible = id in [&"Somerset", &"Roadside", &"Following"]
	props.notice.visible = false
	chair.visible = shot.light != Preferences.TimeOfDay.AFTERNOON
	chair.scale = Vector3.ONE
	_table.visible = shot.name != &"Deckchair" and shot.light != Preferences.TimeOfDay.MORNING
	for lantern: OmniLight3D in props.lanterns:
		lantern.visible = shot.light >= Preferences.TimeOfDay.SUNSET
	actor.visible = props.cab.visible or id in [&"Approach", &"BackToVan", &"Deckchair", &"Tea", &"Dusk", &"Outside"]
	if id == &"Deckchair" or shot.light == Preferences.TimeOfDay.MORNING:
		van.global_transform = parked
	_body.position.y = 0
	# Settle the existing clip blend off camera at a change of blocking.
	if id in [&"Driver", &"Approach", &"Deckchair", &"Tea", &"Outside"]:
		_perform(shot, 0, 0.36)
	props.wave.light_energy = 0
	props.clock.text = "3:16" if id == &"Clock" else "3:17"


func compose(shot: Shot, t: float, delta: float) -> void:
	var fraction: float = t / shot.seconds
	var reduced: bool = bool(Preferences.values["reduced"])
	var eased: float = 0.5 if reduced else smoothstep(0, 1, fraction)
	if shot.lane_start >= 0 and shot.space != 3:
		var progress: float = 1.0 - pow(1.0 - fraction, 2) if shot.brake else fraction
		var distance: float = lerpf(shot.lane_start, shot.lane_end, progress)
		van.global_transform = _road(distance)
		for wheel: Node3D in _tyres:
			var steer: float = angle_difference(van.rotation.y, _road(distance - 2).basis.get_euler().y)
			wheel.rotation = Vector3(0, steer if wheel.position.z > 0 else 0.0, PI / 2)
			wheel.rotate_object_local(Vector3.UP, distance / 0.405)
		if not reduced:
			_body.position.y = 0.012 * sin(distance * 3)
	if props.cab.visible:
		props.cab.global_transform = _road(shot.lane_start - 2 * t).rotated_local(Vector3.UP, PI)
		props.ornament.rotation.z = 0.0 if reduced else sin(t * 2.5) * 0.13
	for cloth: Node3D in props.curtains:
		cloth.visible = shot.light == Preferences.TimeOfDay.NIGHT
		cloth.scale.z = 0.05 + 0.95 * smoothstep(0.3, 2.2, t) if shot.name == &"Asleep" else 1.0
	if shot.name == &"Clock" and t >= 2.08:
		props.clock.text = "3:17"
	if shot.name == &"Ripple":
		props.wave.position = Vector3(lerpf(-66, -46, fraction), 8, 76)
		props.wave.light_energy = sin(PI * fraction) * (0.45 if reduced else 2.55)
	if shot.name == &"Deckchair":
		chair.scale.y = 1.0 - 0.74 * smoothstep(1, 1.37, t)
	if actor.visible:
		_perform(shot, fraction, delta)
	var anchor: Node3D = spaces[shot.space]
	camera.fov = shot.lens
	camera.global_position = anchor.to_global(shot.position + shot.drift * eased)
	var target: Vector3 = anchor.to_global(shot.aim)
	camera.look_at(target.lerp(van.global_position + Vector3.UP * 1.28, shot.track_van))


func _perform(shot: Shot, fraction: float, delta: float) -> void:
	var velocity: Vector3 = Vector3.ZERO
	var sitting: bool = false
	match shot.name:
		&"Approach", &"BackToVan":
			var start: Vector3 = Vector3(-1.82, 0, 4.6)
			var finish: Vector3 = Vector3(-0.12, 0, 2.55)
			if shot.name == &"BackToVan":
				var swap: Vector3 = start
				start = finish
				finish = swap
			actor.global_position = hut.to_global(start.lerp(finish, fraction))
			velocity = hut.global_basis * (finish - start) / shot.seconds
			actor.look_at(actor.global_position + velocity)
		&"Deckchair":
			actor.global_position = chair.to_global(Vector3(0.91, 0, 0.12))
			actor.look_at(chair.global_position)
		&"Tea", &"Dusk":
			sitting = true
			actor.global_transform = chair.global_transform.translated_local(Vector3(0, 0, 0.7)).rotated_local(Vector3.UP, PI)
			actor.position.y -= 0.06
		&"Outside":
			actor.position = Vector3(-57.2, 4, 76.8)
			actor.rotation.y = -0.79
		_:
			sitting = true
			actor.global_transform = props.cab.global_transform.translated_local(Vector3(0.37, 0.11, -0.64))
	if sitting:
		actor.bench_pose(&"sitting_idle", delta)
	else:
		actor.animate(delta, velocity, true, 2.6, 5.5, 0, 0)
