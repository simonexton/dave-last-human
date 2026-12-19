extends Node3D

## Logical checkpoints live in Adventure. Camera shots never own progression.
const Sounds = preload("sounds.gd")
const TRANSMISSION: String = "...and if anyone's passing the Green, would they mind having a look at the pump?"
var busy: bool = false
var shot: Camera3D
var previous: Camera3D
var hidden: Array[CanvasItem] = []
@onready var player: CharacterBody3D = Adventure.player
@onready var hud: InspectionHud = player.get_node("Hud")
@onready var tools: ToolController = Adventure.tools
@onready var van: Node3D = $"../Campsite/Campervan"
@onready var kettle: Node3D = van.get_node("Interior/Kettle")
@onready var radio: Node3D = van.get_node("Interior/Radio")
@onready var m: Dictionary = Adventure.state.morning
@onready var events: Array = Adventure.state.events
var tap_action: Interactable
var make: Interactable
var tune: Interactable


func _ready() -> void:
	make = target(kettle,"Make tea",Vector3(0,.10,0),Vector3(.29,.25,.26),use_kettle,true)
	tune = target(radio,"Turn on radio",Vector3(0,.072,.02),Vector3(.30,.18,.16),use_radio,true)
	setup_bucket()
	setup_water()
	setup_kitchen()
	Preferences.changed.connect(sync_steam)
	refresh()
	var camp: Node3D = preload("../holiday/camp.gd").new()
	camp.name = "Holiday"
	add_child(camp)
	if Adventure.state.holiday.day==2:
		wake()


func target(parent: Node3D, title: String, pos: Vector3, size: Vector3, callback: Callable, interior: bool = false) -> Interactable:
	var area: Area3D = Area3D.new()
	area.name = title.replace(" ","")
	area.collision_layer = 4
	area.collision_mask = 0
	area.monitoring = false
	parent.add_child(area)
	area.position = pos
	var action: Interactable = Interactable.new()
	action.name = "Interactable"
	action.display_name = ""
	action.verb = title
	action.interacted.connect(callback.unbind(1))
	area.add_child(action)
	var box: BoxShape3D = BoxShape3D.new()
	box.size = size
	if interior:
		van.call("add_surface",area,box,action)
	else:
		var shape: CollisionShape3D = CollisionShape3D.new()
		shape.shape = box
		area.add_child(shape)
	return action


func wake() -> void:
	await wait(2.5).timeout
	if "slept" in events:
		return
	if not tools.ray.active_repair and not busy and not Adventure.restoring and not SceneFade.busy and not hud.is_speaking() and m.kettle==0 and m.bucket==0 and not "wake" in events and not tools.ray.seating.active() and not Adventure.pump.repair.inspected:
		events.append("wake")
		hud.show_observation("Right. Let's get the kettle on.")


func wait(seconds: float) -> SceneTreeTimer:
	return get_tree().create_timer(seconds,false)


func _unhandled_input(event: InputEvent) -> void:
	if reading and (event.is_action_pressed(&"primary_interact") or event.is_action_pressed(&"interact") or event.is_action_pressed(&"release_mouse")):
		get_viewport().set_input_as_handled()
		reading = false
		release()
		hud.show_observation("Good to know." if Adventure.state.holiday.day==1 else "Village pump, then.")
		changed()
	elif busy and event.is_action_pressed(&"release_mouse"):
		get_viewport().set_input_as_handled()
		$"../PauseMenu".pause_game()


func focus(from: Vector3, at: Vector3, angle: float) -> void:
	busy = true
	previous = get_viewport().get_camera_3d()
	shot = Camera3D.new()
	add_child(shot)
	shot.fov = angle
	shot.near = .015
	shot.look_at_from_position(from,at)
	shot.make_current()
	player.velocity = Vector3.ZERO
	hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.process_mode = Node.PROCESS_MODE_DISABLED
	previous.process_mode = Node.PROCESS_MODE_DISABLED
	player.get_node("CameraPivot").set_process_unhandled_input(false)
	for item: CanvasItem in [hud.bar,hud.prompt,hud.hints,hud.crosshair,hud.tool_name]:
		if item.visible:
			hidden.append(item)
			item.hide()
	player.hide()


func kitchen() -> void:
	focus(van.to_global(Vector3(1.04,1.61,.03)),van.to_global(Vector3(-.3,1.53,.12)),36)


func release() -> void:
	previous.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.get_node("CameraPivot").set_process_unhandled_input(true)
	previous.make_current()
	shot.queue_free()
	player.show()
	player.process_mode = Node.PROCESS_MODE_INHERIT
	hud.process_mode = Node.PROCESS_MODE_INHERIT
	for item: CanvasItem in hidden:
		item.show()
	hidden.clear()
	busy = false


func refresh() -> void:
	if Adventure.state.holiday.day==1 and has_node("Holiday"):
		$Holiday.kitchen_state()
		return
	make.verb = "Fill kettle" if m.bucket==4 else "Make tea"
	make.enabled = m.kettle<3
	tune.enabled = m.kettle<3


func changed(message: String = "Journal updated") -> void:
	refresh()
	refresh_supply()
	hud.show_notice(message)
	Adventure.request_save()


func use_kettle() -> void:
	if Adventure.state.holiday.day==1:
		$Holiday.first_tea()
		return
	if busy:
		return
	if m.kettle==2:
		brew()
		return
	if m.bucket==4:
		fill_kettle()
		return
	if m.kettle==1:
		hud.show_observation("Still empty.")
		return
	kitchen()
	if not "wake" in events:
		events.append("wake")
		hud.show_observation("Right. Tea." if "slept" in events else "Right. Let's get the kettle on.")
		await wait(2.2).timeout
	Sounds.play(self,"metal",.38)
	var start: Vector3 = kettle.position
	var lift: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	lift.tween_property(kettle,"position",start+Vector3.UP*.036,.32)
	lift.tween_property(kettle,"position",start,.36)
	await lift.finished
	m.kettle = 1
	hud.show_observation("Oh, for goodness’ sake. No water.")
	await wait(.85).timeout
	release()
	changed()


func use_radio() -> void:
	if Adventure.state.holiday.day==1:
		$Holiday.bulletin()
		return
	lamp.show()
	get_tree().create_timer(1.2,false).timeout.connect(lamp.hide)
	Sounds.play(self,"static",1.2)
	Adventure.record_event("radio")
	hud.show_observation("Can't get anything out of that.")


const Bucket = preload("bucket.gd")
const P = preload("props.gd")
const EMPTY = preload("res://assets/ui/icons/tools/bucket.svg")
const FULL = preload("res://assets/ui/icons/tools/bucket_full.svg")
@onready var hut: Node3D = $"../Campsite/Reception"
var item: ToolDefinition = ToolDefinition.new()
var pail: Bucket = Bucket.new()
var pickup: Interactable
var patching: Repairable = Repairable.new()
var hole: Interactable


func setup_bucket() -> void:
	item.id = &"bucket"
	item.display_name = "Bucket"
	item.inventory_icon = EMPTY
	item.held_model = preload("held.tscn")
	item.position_offset = Vector3(.38,-.10,-.56)
	item.scale = Vector3.ONE*.66
	item.hand_position = Vector3(-.034,-.008,.014)
	item.finger_pose = tools.tools[0].finger_pose
	item.wrist_offset = tools.tools[0].wrist_offset
	hut.add_child(pail)
	pail.position = Vector3(1.12,.012,2.33)
	pickup = target(pail,"Inspect bucket",Vector3.UP*.19,Vector3(.38,.43,.38),find_bucket)
	if m.bucket==1:
		pickup.verb = "Collect bucket"
	var step: RepairStepDefinition = RepairStepDefinition.new()
	step.id = &"patch"
	step.prompt = "Patch hole"
	step.required_tool = preload("res://data/tools/duct_tape.tres")
	step.duration = 2.4
	var recipe: RepairDefinition = RepairDefinition.new()
	recipe.id = &"bucket"
	recipe.steps.append(step)
	recipe.completion_notice = "Bucket repaired"
	step.observation = "There. Practically new."
	recipe.tool_hints[&"adjustable_spanner"] = "That's not going to make the hole any smaller."
	recipe.tool_hints[&"feather_duster"] = "Lovely and clean. Still leaks."
	recipe.tool_hints[&"digestive_biscuit"] = "Absolutely not. That's for later."
	recipe.hint_cooldown = 2.5
	patching.definition = recipe
	patching.inspected = true
	patching.elapsed = m.patch*step.duration
	add_child(patching)
	hole = target(pail,"Patch hole",Vector3(0,.078,.125),Vector3(.165,.14,.06),noop)
	hole.repair = patching
	patching.focus = hole.get_parent()
	hole.get_parent().collision_layer = 0
	patching.progress_changed.connect(patch_progress)
	player.get_node("Perspective").connect("repair_view_changed",repair_view)
	tools.use_pressed.connect(try_patch)
	if m.bucket>=2:
		collect()


func noop() -> void:
	pass


func find_bucket() -> void:
	if m.bucket==0:
		m.bucket = 1
		pickup.verb = "Collect bucket"
		hud.show_observation("Well, that's going to make carrying water a bit optimistic.")
		changed()
	elif m.bucket==1:
		m.bucket = 2
		collect()
		changed("Bucket collected")
		start_patch()


func collect() -> void:
	pickup.enabled = false
	pickup.get_parent().collision_layer = 0
	pail.hide()
	tools.tools.append(item)
	hud.add_item(item)
	update_bucket()


func update_bucket() -> void:
	item.display_name = "Bucket of water" if m.bucket==4 else ("Leaking bucket" if m.bucket==2 else "Bucket")
	item.inventory_icon = FULL if m.bucket==4 else EMPTY
	hud.item_icon(item,item.inventory_icon)
	pail.set_state(m.patch,float(m.bucket==4))


func try_patch(obj: Interactable) -> void:
	if obj==hole and tools.equipped==patching.definition.steps[0].required_tool:
		Sounds.play(self,"tape",.48)
	elif not obj and tools.equipped==item and m.bucket==2 and not tools.ray.active_repair:
		start_patch()


func start_patch() -> void:
	if tools.ray.suspended:
		return
	if pail.get_parent()!=self:
		pail.reparent(self)
	tools.stow()
	pail.global_rotation = Vector3(0,player.rotation.y,0)
	if not tools.ray.third_person:
		player.get_node("CameraPivot").rotation.x = -.214
	var eye: Vector3 = tools.ray.reach_origin.global_position
	pail.global_position = eye-pail.global_basis.z*.64-Vector3.UP*.19
	hole.get_parent().collision_layer = 4
	pail.show()
	tools.ray.repair_requested.emit(patching,patching.focus.global_position)
	hud.show_notice("3 for tape • Hold left click on the hole")


func patch_progress(_id: StringName, fraction: float) -> void:
	m.patch = fraction
	pail.set_state(fraction,0)
	if fraction>=1:
		m.bucket = 3
		update_bucket()
		changed()


func repair_view(active: bool) -> void:
	if not active and hole.get_parent().collision_layer!=0:
		hole.get_parent().collision_layer = 0
		pail.hide()
		if m.bucket==2:
			hud.show_notice("Equip 5 and click in clear space to resume")
			Adventure.request_save()


const WaterPost = preload("water_post.gd")
var valve: Node3D
var paper: Node3D
var reading: bool = false
var supply: Interactable
@onready var outlet: Node3D = Adventure.pump.get("water").outlet


func setup_water() -> void:
	for part: String in ["Spout","Outlet","Valve","Paper","Notice"]:
		hut.get_node(part).hide()
	var tap: WaterPost = WaterPost.new()
	hut.add_child(tap)
	tap.position = Vector3(1.74,.91,1.93)
	valve = tap.valve
	paper = tap.paper
	tap_action = target(tap,"Turn on tap",Vector3(0,.02,.20),Vector3(.36,.38,.34),turn_tap)
	target(paper,"Read notice",Vector3.ZERO,Vector3(.72,.41,.065),read_notice)
	supply = target(outlet,"Fill bucket",Vector3.ZERO,Vector3(.44,.38,.42),fill_bucket)
	Adventure.pump.connect("first_operated",refresh_supply.unbind(1))
	tools.tool_changed.connect(refresh_supply.unbind(1))
	refresh_supply()
	var nearby: Timer = Timer.new()
	add_child(nearby)
	nearby.timeout.connect(explore)
	nearby.start(.15)


func explore() -> void:
	if Adventure.state.holiday.day==1 or busy or Adventure.restoring or SceneFade.busy or tools.ray.active_repair:
		return
	if player.global_position.distance_to(hut.global_position)<6 and not "quiet" in events and not hud.is_speaking() and m.kettle<3:
		events.append("quiet")
		hud.show_observation("Bit quiet this morning.")
	if player.global_position.z<12 and not "green" in events:
		Adventure.record_event("green")
		hud.show_notice("Village Green • Journal updated")


func turn_tap() -> void:
	if Adventure.state.holiday.day==1:
		$Holiday.fill()
		return
	if valve.rotation.y!=0:
		return
	var twist: Tween = create_tween()
	twist.tween_property(valve,"rotation:y",1.14,.32)
	twist.tween_callback(Sounds.play.bind(self,"cough",.85))
	twist.tween_interval(.55)
	twist.tween_property(valve,"rotation:y",0.,.32)
	Sounds.play(self,"metal",.24)
	Adventure.record_event("tap")
	await twist.finished
	if not busy and not tools.ray.active_repair:
		hud.show_observation("Worked yesterday.")


func read_notice() -> void:
	focus(paper.to_global(Vector3(0,0,.84)),paper.global_position,40)
	reading = true
	Adventure.record_event("notice" if Adventure.state.holiday.day==2 else "leaflet")
	hud.show_notice("Click to put down")


func refresh_supply() -> void:
	supply.enabled = tools.equipped==item and int(m.bucket) in [2,3] and m.kettle<2 and Adventure.pump.get("has_operated")
	supply.get_parent().collision_layer = 4 if supply.enabled else 0
	supply.verb = "Fill bucket" if m.bucket==3 else "Repair bucket"


func fill_bucket() -> void:
	if m.bucket==2:
		start_patch()
		return
	if busy or Adventure.pump.get("_running") or not supply.enabled:
		return
	var spout: Vector3 = outlet.global_position
	focus(spout+Vector3(.84,.51,1.27),spout-Vector3.UP*.18,38)
	var slot: int = tools.stow()
	if pail.get_parent()!=self:
		pail.reparent(self)
	pail.global_position = spout-Vector3.UP*.387
	pail.global_rotation = Vector3.ZERO
	pail.bail.rotation.x = -1.35
	pail.show()
	var anim: Tween = create_tween()
	anim.tween_property(pail,"position:y",pail.position.y+.01,.36)
	anim.tween_callback(Sounds.play.bind(self,"water",3.2))
	anim.tween_method(flow,0.,1.,3.2)
	await anim.finished
	stream.hide()
	pail.hide()
	m.bucket = 4
	update_bucket()
	release()
	tools.restore(slot)
	changed("Bucket filled")


func flow(t: float) -> void:
	var angle: float = -.32*(1-cos(TAU*3*t))
	Adventure.pump.get("visuals").set_stroke(angle)
	pail.set_state(1,t)
	jet(outlet.global_position,pail.water.global_position)


var stream: MeshInstance3D


func jet(a: Vector3,b: Vector3) -> void:
	if not stream:
		stream = P.tube(self,Vector3.ZERO,Vector3.UP,.009,"89cfe2")
	stream.show()
	stream.global_position = (a+b)*.5
	stream.quaternion = Quaternion(Vector3.UP,(a-b).normalized())
	stream.scale.y = a.distance_to(b)


const Kitchen = preload("kitchen.gd")
var tea: MeshInstance3D
var lamp: MeshInstance3D
var flame: MeshInstance3D
var steam: GPUParticles3D
var resting: Transform3D
@onready var mug: Node3D = van.get_node("Interior/Mug")


func setup_kitchen() -> void:
	resting = kettle.transform
	var effects: Kitchen = Kitchen.new(kettle,radio,mug)
	tea = effects.tea
	lamp = effects.lamp
	flame = effects.flame
	steam = effects.steam
	tea.visible = m.kettle>=3
	steam.emitting = tea.visible and not hud.reduced_motion
	if m.kettle==3:
		resume_radio()


func fill_kettle() -> void:
	kitchen()
	var slot: int = tools.stow()
	pail.reparent(kettle.get_parent())
	pail.bail.rotation.x = 1.45
	pail.transform = Transform3D(Basis.IDENTITY,resting.origin+Vector3(.38,.12,.24))
	pail.show()
	var pour: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	pour.tween_method(tip_bucket,0.,1.,.85)
	pour.tween_callback(Sounds.play.bind(self,"water",1.9))
	pour.tween_method(empty_bucket,1.,0.,1.95)
	pour.tween_callback(stream_hide)
	pour.tween_method(tip_bucket,1.,0.,.85)
	await pour.finished
	pail.hide()
	m.bucket = 3
	m.kettle = 2
	update_bucket()
	release()
	tools.restore(slot)
	changed("Kettle filled")


func tip_bucket(t: float) -> void:
	pail.rotation.z = 1.31*t
	var lip: Vector3 = Vector3(-.15,.30,0)
	pail.position = resting.origin+Vector3(.23,.42,.24).lerp(Vector3(-.145,.315,.02),t)-pail.basis*lip


func empty_bucket(t: float) -> void:
	pail.set_state(1,t)
	jet(pail.to_global(Vector3(-.15,.30,0)),kettle.to_global(Vector3(-.156,.123,0)))


func stream_hide() -> void:
	stream.hide()


func brew() -> void:
	kitchen()
	flame.show()
	Sounds.play(self,"heat",5.4)
	await wait(2.65).timeout
	steam.global_position = kettle.to_global(Vector3(-.155,.13,0))
	steam.emitting = not hud.reduced_motion
	await wait(2.).timeout
	Sounds.play(self,"whistle",.82)
	await wait(1.).timeout
	flame.hide()
	steam.emitting = false
	var pour: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	pour.tween_method(tip_kettle,0.,1.,1.15)
	pour.tween_callback(Sounds.play.bind(self,"water",1.85))
	pour.tween_method(fill_mug,0.,1.,1.9)
	pour.tween_callback(stream_hide)
	pour.tween_method(tip_kettle,1.,0.,1.15)
	await pour.finished
	kettle.transform = resting
	steam.position = Vector3.UP*.082
	steam.emitting = not hud.reduced_motion
	if Adventure.state.holiday.day==1:
		$Holiday.sunset()
		return
	m.kettle = 3
	refresh()
	Adventure.request_save()
	hud.show_observation("Ahhh.")
	await wait(2.25).timeout
	hud.show_observation("That's better.")
	await wait(3.6).timeout
	transmit()


func tip_kettle(t: float) -> void:
	var end: Vector3 = mug.position+Vector3(0,.175,0)
	var basis_at_tip: Basis = Basis(Vector3.BACK,-.85)*Basis(Vector3.UP,PI)
	var finish: Vector3 = end-basis_at_tip*Vector3(-.16,.12,0)
	kettle.position = resting.origin.lerp(finish,t)+Vector3.UP*.076*sin(t*PI)
	kettle.basis = Basis(Vector3.BACK,-.85*t)*Basis(Vector3.UP,PI*t)*resting.basis


func fill_mug(t: float) -> void:
	tea.show()
	tea.position.y = lerpf(.01,.0765,t)
	jet(kettle.to_global(Vector3(-.16,.12,0)),tea.global_position)


func sync_steam() -> void:
	if Adventure.state.holiday.day==1:
		steam.emitting = Adventure.state.holiday.tea==3 and not hud.reduced_motion
		return
	if m.kettle>=3 or hud.reduced_motion:
		steam.emitting = m.kettle>=3 and not hud.reduced_motion


func resume_radio() -> void:
	while Adventure.restoring or SceneFade.busy or player.get_node("CameraPivot").get("transitioning"):
		await get_tree().process_frame
	if not is_inside_tree():
		return
	if not Adventure.door.get("opened"):
		Adventure.door.call("restore_latch",true)
	kitchen()
	await wait(1.45).timeout
	transmit()


func transmit() -> void:
	lamp.show()
	Sounds.play(self,"static",.86)
	if not hud.reduced_motion:
		var move: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		move.tween_property(shot,"rotation:x",shot.rotation.x+.11,1.2)
	await wait(.95).timeout
	hud.show_observation(TRANSMISSION,7.0)
	await wait(7.45).timeout
	Sounds.play(self,"static",.65)
	lamp.hide()
	await wait(1.6).timeout
	hud.show_observation("Bit late for that.")
	await wait(2.4).timeout
	m.kettle = 4
	release()
	changed("Chapter One complete • The First Morning")
