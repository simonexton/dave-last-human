extends Node

const Shot = preload("res://scenes/cinematics/night_before/shot.gd")
const WORLD: String = "res://scenes/world/muddlecombe/muddlecombe.tscn"

@onready var frame: Control = $Overlay/Frame
@onready var caption: Label = $Overlay/Frame/Caption
@onready var skip: Label = $Overlay/Frame/Skip
var cut: Shot
var elapsed: float = 0
var held: float = 0
var finishing: bool = false
var _played: bool = false
var _pad: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$Stage.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	$Stage.process_mode = Node.PROCESS_MODE_PAUSABLE
	$Sound.process_mode = Node.PROCESS_MODE_PAUSABLE
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	SceneFade.quit_requested.connect(_close)
	caption.add_theme_font_size_override("font_size", Preferences.FONT_SIZES[Preferences.values["size"]])
	$Overlay/Frame/Title/Chapter.text = "P R O L O G U E"
	$Overlay/Frame/Title/Morning.text = "A Few Days Away"
	var lines: Dictionary = {"Roadside":"Couple of days away.","Following":"Bit of fresh air.","Driver":"No people.","Right":"Lovely."}
	for id: String in lines:
		var moment: Shot = $Shots.get_node(id)
		moment.line = lines[id]
		moment.line_in = .3
		moment.line_out = moment.seconds-.12
	_cut_to(0)
	_update(0)


func _input(event: InputEvent) -> void:
	if finishing or SceneFade.busy:
		return
	if event is InputEventJoypadButton:
		_pad = event.device
		skip.text = "Hold A to skip"
	elif event is InputEventKey:
		skip.text = "Hold Space to skip"
	if event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_START and event.pressed):
		get_tree().paused = not get_tree().paused
		frame.get_node("Paused").visible = get_tree().paused
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if SceneFade.busy or finishing:
		return
	var pressed: bool = Input.is_key_pressed(KEY_SPACE) or (_pad >= 0 and Input.is_joy_button_pressed(_pad, JOY_BUTTON_A))
	held = held + delta if pressed else 0.0
	$Overlay/Frame/Skip/Fill.offset_left = -134.0 * minf(held, 1.0)
	if held >= 1:
		_finish()
		return
	if get_tree().paused:
		return
	elapsed += delta
	if elapsed >= cut.seconds:
		elapsed -= cut.seconds
		if cut.name == &"Arrival":
			_finish()
			return
		_cut_to(cut.get_index() + 1)
	_update(delta)


func _cut_to(index: int) -> void:
	cut = $Shots.get_child(index) as Shot
	_played = false
	caption.text = "Dave: " + cut.line
	caption.size.x = 0
	caption.position.x = (frame.size.x - caption.size.x) * 0.5
	$Stage.prepare(cut)
	$Sound.mix(cut)


func _update(delta: float) -> void:
	$Stage.compose(cut, elapsed, delta)
	if not _played and elapsed >= cut.cue_at and cut.cue != &"":
		_played = true
		$Sound.play_cue(cut.cue)
	# These four lines have no recorded alternative. Only idle chatter is optional.
	caption.visible = not cut.line.is_empty() and elapsed >= cut.line_in and elapsed < cut.line_out
	var remaining: float = cut.seconds - elapsed
	$Overlay/Frame/Title.visible = cut.name == &"Somerset"
	$Overlay/Frame/Title.modulate.a = smoothstep(0.1, 1, elapsed) * smoothstep(0.4, 1.3, remaining)
	var fade: float = 0
	if cut.fade_in > 0:
		fade = 1.0 - smoothstep(0, cut.fade_in, elapsed)
	if cut.fade_out > 0:
		fade = maxf(fade, 1.0 - smoothstep(0, cut.fade_out, remaining))
	$Overlay/Frame/Black.color.a = fade


func _finish() -> void:
	finishing = true
	get_tree().paused = false
	$Stage.process_mode = Node.PROCESS_MODE_DISABLED
	$Sound.process_mode = Node.PROCESS_MODE_DISABLED
	# Keep our black matte opaque while SceneFade covers the scene.
	Adventure.pending = Adventure.arrival()
	SceneFade.switch_to(WORLD, skip)


func _close() -> void:
	finishing = true
	get_tree().paused = false
	SceneFade.switch_to("", skip)
