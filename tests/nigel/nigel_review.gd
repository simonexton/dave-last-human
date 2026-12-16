extends Node3D

const Stride = preload("res://scenes/characters/nigel/nigel_stride.gd")
const CLIPS: Array[StringName] = [
	&"idle", &"waddle_test", &"waddle_walk", &"hurry", &"drink",
	&"curious_tilt", &"startled_lookup", &"judgement_stare", &"tail_wiggle", &"wing_ruffle"
]
const SPEEDS: Dictionary[StringName, float] = {&"waddle_test": 0.064, &"waddle_walk": 0.120, &"hurry": 0.160}
const VIEWS: Array[String] = ["Gameplay  4.5 m", "Rear ¾", "Close", "With Dave"]
const SIP := 10
const DASH := 11
const CALIBRATE := 12

@onready var nigel: Node3D = $Nigel
@onready var dave: Node3D = $Dave
@onready var basin: Node3D = $Basin
@onready var camera: Camera3D = $Camera
@onready var player: AnimationPlayer = $Nigel/Visual/AnimationPlayer
@onready var rig: Skeleton3D = $Nigel/Visual/Nigel_Rig/Skeleton3D
@onready var controls: VBoxContainer = $Overlay/Controls
@onready var readout: Label = $Overlay/Readout

var selected: int
var view: int
var travel: bool = true
var buttons: Array[Button] = []
var travel_button: Button
var remaining: float
var step: int
var holding: bool
var stride: Stride
var target_speed: float = Stride.APPROACH_SPEED
var playback: float = Stride.APPROACH_RATE


func _ready() -> void:
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_build_stage()
	_build_controls()
	select(0)


func select(index: int) -> void:
	selected = index
	step = 0
	if stride:
		stride.release(rig)
		stride = null
	nigel.transform = Transform3D.IDENTITY
	basin.visible = index == SIP or index == CLIPS.find(&"drink")
	var stare: bool = index == CLIPS.find(&"judgement_stare")
	# The held head turn is 26 degrees towards local +X.
	dave.position = Vector3(0.55, 0, 1.18) if stare else Vector3(-1.15, 0, 0.15)
	dave.rotation.y = 0.44 if stare else -2.35
	if stare:
		view = 3
	elif index == SIP or index == CALIBRATE:
		view = 2
	elif view == 3:
		view = 0
	for i: int in buttons.size():
		buttons[i].theme_type_variation = &"Pine" if i == index else &"Choice"
	if index == CALIBRATE:
		_play(&"idle")
		var lane: PackedVector3Array = PackedVector3Array([Vector3.ZERO, Vector3.BACK * 2.0])
		stride = Stride.new(lane, 0.0, target_speed, player, rig, playback)
	elif index == SIP or index == DASH:
		_play(&"idle", 0.75)
		player.seek(78.0 / 24.0, true)
	else:
		_play(CLIPS[index])
	_frame()


func _play(clip: StringName, duration: float = -1.0, blend: float = 0.0) -> void:
	holding = false
	if blend == 0.0:
		player.stop()
	player.play(clip, blend)
	player.advance(0.0)
	var anim: Animation = player.get_animation(clip)
	remaining = duration if duration >= 0.0 else anim.length
	if duration < 0.0 and anim.loop_mode != Animation.LOOP_NONE:
		remaining = INF


func _next() -> void:
	step += 1
	if selected == SIP:
		match step:
			1:
				_play(&"drink")
				return
			2:
				holding = true
				remaining = 10.0 / 24.0
				return
			3:
				_play(&"tail_wiggle")
				return
	elif selected == DASH:
		match step:
			1:
				_play(&"startled_lookup")
				return
			2:
				_play(&"hurry", 2.0, 0.08)
				return
	_play(&"idle", -1.0, 0.18)


# One clock controls playback and travel. Replacing the selection abandons
# the entire sequence, including any remaining swallow hold.
func _process(delta: float) -> void:
	if stride:
		if stride.finished:
			player.advance(delta)
		else:
			stride.advance(delta, player, rig)
			nigel.transform = stride.pose
		_frame()
		return
	var left: float = delta
	while left > 0.0:
		var dt: float = minf(remaining, left)
		if not holding:
			player.advance(dt)
			nigel.position.z += _speed() * dt
		left -= dt
		remaining -= dt
		if remaining < 0.000001 or (_speed() > 0.0 and nigel.position.z >= 2.0):
			nigel.position.z = minf(nigel.position.z, 2.0)
			_next()
	_frame()


func _speed() -> float:
	if travel or selected == DASH:
		return SPEEDS.get(player.assigned_animation, 0.0)
	return 0.0


func _frame() -> void:
	dave.visible = view == 0 or view == 3
	var target: Vector3 = nigel.position + Vector3.UP * 0.22
	var offset: Vector3
	match view:
		0:
			target = Vector3(-0.48, 0.54, 0.1 + nigel.position.z * 0.5)
			offset = Vector3(2.3, 1.15, 3.7).normalized() * 4.5
			camera.fov = 65
		1:
			offset = Vector3(0.98, 0.36, -0.92)
			camera.fov = 38
		2:
			offset = Vector3(1.12, 0.23, 0.29)
			camera.fov = 44
		3:
			target = (nigel.position + dave.position) * 0.5 + Vector3.UP * 0.66
			offset = Vector3(3.3, 0.34, -0.53) if dave.position.x > 0 else Vector3(1.2, 0.45, 3.6)
			camera.fov = 54
	camera.position = target + offset
	camera.look_at(target)
	var clip: StringName = player.assigned_animation
	if stride:
		var speed: float = 0.0 if stride.finished else stride.speed
		readout.text = "CALIBRATION    %s    %.3f m/s    %.2f×    •    %s\n↑↓ Speed %.2f m/s    ←→ Rate %.2f×    M Menu    L Approach    R Replay" % [
			clip, speed, player.get_playing_speed(), VIEWS[view], target_speed, playback]
		return
	var mode: String = "Loop" if player.get_animation(clip).loop_mode != Animation.LOOP_NONE else "Once"
	var time: float = player.current_animation_position
	if holding:
		mode = "Swallow pause"
		time = player.get_animation(clip).length
	readout.text = "NIGEL    /    %s     %.2f s     %s     %s     %.3f m/s     •     %s" % [
		clip, time, mode, "0×" if holding else "1×", _speed(), VIEWS[view]]


func _toggle_travel() -> void:
	travel = not travel
	travel_button.text = "T   Travel " + ("on" if travel else "off")


func _cycle_camera() -> void:
	view = (view + 1) % VIEWS.size()
	_frame()


func _replay() -> void:
	var previous: int = view
	select(selected)
	view = previous
	_frame()


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if not key or not key.pressed or key.echo:
		return
	if stride and key.keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		match key.keycode:
			KEY_UP: target_speed = minf(1.15, target_speed + 0.05)
			KEY_DOWN: target_speed = maxf(0.05, target_speed - 0.05)
			KEY_LEFT: playback = maxf(0.8, playback - 0.05)
			KEY_RIGHT: playback = minf(1.35, playback + 0.05)
		_replay()
		return
	match key.keycode:
		KEY_L: _calibrate()
		KEY_M: _calibrate(true)
		KEY_0: select(9)
		KEY_R: _replay()
		KEY_C: _cycle_camera()
		KEY_T: _toggle_travel()
		KEY_D: select(SIP)
		KEY_H: select(DASH)
		_:
			if key.keycode >= KEY_1 and key.keycode <= KEY_9:
				select(key.keycode - KEY_1)


func _calibrate(menu: bool = false) -> void:
	target_speed = Stride.MENU_SPEED if menu else Stride.APPROACH_SPEED
	playback = 1.0 if menu else Stride.APPROACH_RATE
	select(CALIBRATE)


func _button(row: HBoxContainer, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.theme_type_variation = &"Choice"
	button.custom_minimum_size.x = 142 if row.get_index() == 2 else 171
	button.pressed.connect(action)
	row.add_child(button)
	return button


func _build_controls() -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("183e3beb")
	panel.set_corner_radius_all(16)
	panel.set_content_margin_all(12)
	readout.add_theme_stylebox_override("normal", panel)
	for line: int in 3:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		controls.add_child(row)
		if line < 2:
			for i: int in range(line * 5, line * 5 + 5):
				var caption: String = "%d   %s" % [(i + 1) % 10, String(CLIPS[i]).capitalize()]
				buttons.append(_button(row, caption, select.bind(i)))
		else:
			buttons.append(_button(row, "D   Drink demo", select.bind(SIP)))
			buttons.append(_button(row, "H   Hurry demo", select.bind(DASH)))
			buttons.append(_button(row, "L   Calibrate", _calibrate))
			travel_button = _button(row, "T   Travel on", _toggle_travel)
			_button(row, "C   Camera", _cycle_camera)
			_button(row, "R   Replay", _replay)


func _box(parent: Node3D, centre: Vector3, size: Vector3, colour: String) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(colour)
	mesh.material = material
	mesh.size = size
	item.mesh = mesh
	item.position = centre
	parent.add_child(item)


func _build_stage() -> void:
	_box(self, Vector3(0, -0.062, 0), Vector3(100, 0.1, 100), "829369")
	for i: int in 16:
		var hill := MeshInstance3D.new()
		var shape := SphereMesh.new()
		var grass := StandardMaterial3D.new()
		grass.albedo_color = Color("73865f") if i % 2 else Color("92a876")
		shape.material = grass
		shape.radius = 10.0
		shape.height = 5.0 + cos(i * 3.0) * 2.0
		hill.mesh = shape
		hill.position = Vector3.BACK.rotated(Vector3.UP, i * TAU / 16) * (20 + 6 * (i % 2))
		add_child(hill)
	_box(self, Vector3(0, -0.009, 1), Vector3(4.6, 0.018, 5.6), "c9ad82")
	for i: int in range(-5, 26):
		var major: bool = i % 5 == 0
		_box(self, Vector3(0.39, 0.0005, i * 0.1), Vector3(0.15 if major else 0.06, 0.001, 0.012), "285753" if major else "fff0ca")
	# Nigel_Drink_Test_001/game.py, both end walls present, metres from ground bone.
	_box(basin, Vector3(0, 0.122, 0.245), Vector3(0.205, 0.244, 0.09), "b39672")
	_box(basin, Vector3(0, 0.013, 0.245), Vector3(0.25, 0.026, 0.115), "d2b58a")
	_box(basin, Vector3(0, 0.224, 0.245), Vector3(0.236, 0.026, 0.103), "41635b")
	_box(basin, Vector3(0, 0.245, 0.245), Vector3(0.284, 0.024, 0.13), "b39672")
	for z: float in [0.186, 0.304]:
		_box(basin, Vector3(0, 0.279, z), Vector3(0.284, 0.054, 0.012), "e2c49a")
	for x: float in [-0.136, 0.136]:
		_box(basin, Vector3(x, 0.279, 0.245), Vector3(0.012, 0.054, 0.106), "e2c49a")
	_box(basin, Vector3(0, 0.278, 0.245), Vector3(0.26, 0.044, 0.106), "63bad3")
