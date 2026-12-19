extends Node

const Sounds = preload("../morning/sounds.gd")
const Holiday = preload("res://scripts/saves/holiday.gd")
var time: float = 0
var hold: float = 0
var pad: int = -1
var ending: bool = false
var beat: int = -1
var overlay: CanvasLayer = CanvasLayer.new()
var black: ColorRect = ColorRect.new()
var hint: Label = Label.new()
var pulse: OmniLight3D = OmniLight3D.new()
@onready var camp: Node3D = get_parent()
@onready var game: Node3D = camp.game
@onready var tent: Node3D = camp.pitch.tent
@onready var light: Node = Adventure.world.get_node("WorldEnvironment")


func _ready() -> void:
	var eye: Vector3 = tent.to_global(Vector3(0,1.3,2.55))
	game.focus(eye,tent.to_global(Vector3(0,.58,.9)),52)
	add_child(overlay)
	overlay.layer = 2
	overlay.add_child(black)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.color = Color(0,0,0,0)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(hint)
	hint.position = Vector2(54,48)
	hint.add_theme_font_size_override("font_size",22)
	hint.add_theme_constant_override("outline_size",6)
	light.set_time_of_day(3)
	camp.clock.text = "22:15"
	tent.alarm.text = "22:15"
	tent.add_child(pulse)
	pulse.position = Vector3(-.25,.59,.39)
	pulse.light_color = Color("b6dcff")
	pulse.light_energy = .09
	pulse.omni_range = 2.
	Sounds.play(self,"tape",.54)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		pad = event.device


func _process(delta: float) -> void:
	if ending:
		return
	time+=delta
	hold = hold+delta if Input.is_key_pressed(KEY_SPACE) or (pad>=0 and Input.is_joy_button_pressed(pad,JOY_BUTTON_A)) else 0.
	hint.text = "Hold %s to skip%s" % ["A" if pad>=0 else "Space","  %d%%" % mini(100,int(hold*100)) if hold>0 else ""]
	if hold>=1. or time>=20:
		dawn()
		return
	var step: int = 0
	for moment: float in [2.,5.5,9.,13.,16.]:
		if time>=moment:
			step+=1
	if beat!=step:
		beat = step
		stage()
	if not game.hud.reduced_motion:
		tent.flap.position.y = 1.57+sin(time*2.)*.009
	if beat==4:
		pulse.light_energy = .15+(.34 if game.hud.reduced_motion else 1.4)*sin(PI*(time-13)/3.)
	black.color.a = maxf(1.-smoothstep(.0,1.2,absf(time-5.5)),smoothstep(17.5,19.8,time))


func interior(close: bool) -> void:
	var eye: Vector3 = Vector3(-.34,.37,1.58) if close else Vector3(-.12,.73,1.94)
	var aim: Vector3 = Vector3(-.35,.23,.98) if close else Vector3(0,.18,.4)
	game.shot.look_at_from_position(tent.to_global(eye),tent.to_global(aim))
	game.shot.fov = 39 if close else 54


func stage() -> void:
	match beat:
		1:
			interior(false)
			game.hud.show_observation("Lovely.")
		2:
			camp.light_lamps(false)
			var centre: Vector3 = tent.global_position.lerp(game.van.global_position,.5)
			game.shot.look_at_from_position(centre+Vector3(5.2,4.4,5.3),centre+Vector3.UP*.88)
			camp.clock.text = "03:16"
			tent.alarm.text = "03:16"
			Sounds.play(self,"heat",3.4)
		3:
			interior(true)
		4:
			camp.clock.text = "03:17"
			tent.alarm.text = "03:17"
			Sounds.play(self,"static",.61)
			Sounds.play(self,"heat",2.3)
		5:
			pulse.light_energy = .16


func dawn() -> void:
	if ending:
		return
	ending = true
	black.color.a = 1
	hint.hide()
	var data: Dictionary = Adventure.capture()
	data.holiday.day = 2
	data.events.append("slept")
	var exit: Vector3 = tent.to_global(Vector3(0,0,2.2))
	data.position = [exit.x,4,exit.z]
	data.yaw = wrapf(tent.rotation.y+PI,-PI,PI)
	data.pitch = -.09
	data.time = 0
	data.door = false
	data.tool = ""
	Adventure.override_time = -1
	Adventure.refresh_story(data)
	Adventure.waking = true
	Adventure.enter(data,game.hud.layout)
