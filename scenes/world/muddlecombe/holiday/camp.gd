extends Node3D

const Holiday = preload("res://scripts/saves/holiday.gd")
const P = preload("../morning/props.gd")
const Sounds = preload("../morning/sounds.gd")
@onready var game: Node3D = get_parent()
@onready var h: Dictionary = Adventure.state.holiday
@onready var player: CharacterBody3D = Adventure.player
@onready var hud: InspectionHud = player.get_node("Hud")
@onready var hut: Node3D = game.hut
@onready var chair: StaticBody3D = game.get_node("../Campsite/CampChair")
var day: bool
const Gate = preload("gate.gd")
var entrance: Gate = Gate.new(false)
var village: Gate = Gate.new(true)


func _ready() -> void:
	day = h.day==1
	if not h.signed:
		game.van.global_position = Vector3(-46,3,61.6)
		game.van.rotation.y = 0
	add_child(entrance)
	add_child(village)
	settlement()
	pitch = preload("pitch.gd").new()
	pitch.name = "PitchSevenGear"
	add_child(pitch)
	evening_props()
	if not day:
		evidence()
	if Adventure.waking:
		wake_up()
	if day:
		Adventure.pump.enabled = false
		game.pickup.enabled = false
		game.pickup.get_parent().collision_layer = 0
		game.pail.hide()
		chair.visible = h.chair
		if not h.chair:
			chair.collision_layer = 0
			chair.get_node("Interactable").enabled = false
		var timer: Timer = Timer.new()
		add_child(timer)
		timer.timeout.connect(patrol)
		timer.start(.2)


func patrol() -> void:
	if Adventure.restoring or SceneFade.busy or game.busy:
		return
	if player.position.distance_to(Holiday.DOOR)<4:
		discover()
	if not timer_hint_done and not h.signed and not entrance.hinted and player.position.distance_to(entrance.position)<2.65:
		entrance.use_gate()
		# A single approach hint. The gate itself remains inspectable.
		timer_hint_done = true


var timer_hint_done: bool = false


const D = preload("dressing.gd")
const CHAT: Dictionary = {
	"Margaret":["Margaret   Afternoon. Just yourself?","Dave   Unfortunately, yes.","Margaret   Pitch number seven. Toilets round the back, drinking water by reception.","Margaret   No excessive noise after ten.","Dave   Was planning to be asleep by nine.","Margaret   Excellent."],
	"Barry":["Barry   You want to angle those pegs at forty-five degrees, mate.","Dave   Do you?","Barry   Oh, absolutely. Been camping thirty-two years.","Jean   He’s been putting that awning up since half past two."],
	"Jean":["Jean   First time here?","Dave   Yeah. Looks nice.","Jean   It is. Usually very peaceful.","Jean   Until he starts with the awning."]
}
var people: Dictionary[String,Node3D] = {}
var neighbours: Node3D
var talking: String = ""
var lines: Array = []
var bolt_action: Interactable
var hands: Array[Node3D] = []
var minute: int = 0
var clock: Label3D


func settlement() -> void:
	D.desk(hut)
	clock = D.caption(hut,Vector3(-1.09,1.83,1.493),"03:17",.101)
	P.box(hut,Vector3(-1.09,1.83,1.47),Vector3(.46,.2,.036),D.CREAM)
	neighbours = D.root(self,"Neighbours",Vector3(-48.35,4,77.6))
	neighbours.rotation.y = -PI/2
	D.caravan(neighbours)
	var other: Node3D = D.root(self,"NextPitch",Vector3(-41.85,4,78.65))
	other.rotation.y = -PI/2
	D.caravan(other)
	other.get_node("Laundry").hide()
	var number: Node3D = D.root(self,"PitchSeven",Vector3(-52.65,4,74.8))
	number.rotation.y = 2.12
	P.box(number,Vector3.UP*.57,Vector3(.09,1.14,.09),D.WOOD)
	P.box(number,Vector3.UP*1.06,Vector3(.54,.44,.1),D.CREAM)
	D.caption(number,Vector3(0,1.06,.056),"7",.38)
	D.caption(number,Vector3(0,1.06,-.056),"7",.38).rotation.y = PI
	for pair: Array in [[neighbours,"6"],[other,"5"]]:
		var post: Node3D = D.root(pair[0],"Number",Vector3(3,.72,4.015 if pair[0]==neighbours else 3.015))
		P.box(post,Vector3(0,-.21,0),Vector3(.075,.42,.068),D.WOOD)
		P.box(post,Vector3.ZERO,Vector3(.34,.33,.066),D.CREAM)
		D.caption(post,Vector3(0,0,.04),pair[1],.263)
	P.combine(number,0)
	make_bolt()
	if not day:
		return
	clock.text = "20:24" if h.tea==3 else "16:24"
	for id: String in ["Dial12","Dial13"]:
		var hand: Node3D = Adventure.world.get_node("Village/ClockTower/"+id)
		var pivot: Node3D = D.root(hand.get_parent(),"Hand",Vector3(0,13,2.48))
		hand.reparent(pivot)
		hands.append(pivot)
	set_clocks()
	spawn(hut,"Margaret",Vector3(0,.04,1.58))
	spawn(neighbours,"Barry",Vector3(1.21,0,2.57))
	spawn(neighbours,"Jean",Vector3(-1.02,0,2.24))
	D.solid(neighbours,Vector3(1.21,.75,2.57),Vector3(.43,1.5,.43))
	var life: Timer = Timer.new()
	add_child(life)
	life.timeout.connect(activity)
	life.start(6)
	welcome()
	if Adventure.replay_night:
		Adventure.replay_night = false
		replay()


func replay() -> void:
	while Adventure.restoring or SceneFade.busy:
		await get_tree().process_frame
	sleep()


func welcome() -> void:
	await game.wait(1.35).timeout
	if not game.busy and not SceneFade.busy:
		hud.show_notice("Checked in • Find pitch 7" if h.signed and not h.pitch else Holiday.task(h))


func set_clocks() -> void:
	var hour: int = 20 if h.tea==3 else 16
	clock.text = "%02d:%02d" % [hour,24+minute]
	hands[0].rotation.z = 1.78024-TAU*(24+minute)/60.
	hands[1].rotation.z = 1.71915-TAU*(hour+(24+minute)/60.)/12.


func spawn(parent: Node3D, who: String, pos: Vector3) -> void:
	var npc: Node3D = D.person(parent,who,pos)
	people[who] = npc
	var action: Interactable = game.target(npc,"Talk to "+who,Vector3(0,1.12 if who=="Jean" else 1.4,.12),Vector3(.68,.82,.52),talk.bind(who))
	action.interaction_id = npc.name


func activity() -> void:
	if game.busy:
		return
	minute = (minute+1)%35
	set_clocks()
	pitch.tent.alarm.text = clock.text
	if not hud.reduced_motion:
		for name_key: String in people:
			var head: Node3D = people[name_key].get_node("Head")
			var nod: Tween = create_tween()
			nod.tween_property(head,"rotation",Vector3(.19 if minute%2 else -.26,.22*sin(minute+name_key.length()),0),1.12)
	if player.position.distance_to(neighbours.position)<9 and minute%3==1:
		Sounds.play(self,"metal",.3)
	if minute%3==2 and (player.position.distance_to(neighbours.position)<13 or player.position.distance_to(hut.position)<6):
		Sounds.play(self,"murmur",1.9 if h.tea!=3 else 1.1)


func talk(who: String) -> void:
	if game.busy or (who!="Margaret" and not h.signed):
		return
	talking = who
	lines = CHAT[who].duplicate()
	if who in Adventure.state.events:
		lines = [{"Jean":"Jean   Still stuck on seven down.","Barry":"Barry   Lovely day for it.","Margaret":"Margaret   Number seven. Just beyond the oak."}[who]]
	elif who=="Barry" and h.tent>=4:
		lines[0] = "Barry   See you’ve got your pegs in. Forty-five degrees, I hope?"
	var npc: Node3D = people[who]
	var aim: Vector3 = npc.get_node("Head").global_position
	game.focus(aim+npc.global_basis.z*1.48+Vector3.UP*.08,aim-Vector3.UP*.22,51)
	hud.show_notice("Click to continue  •  Right click to leave")
	advance()


func _unhandled_input(event: InputEvent) -> void:
	if talking.is_empty():
		return
	if event.is_action_pressed("primary_interact") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		advance()
	elif event.is_action_pressed("exit_repair"):
		get_viewport().set_input_as_handled()
		end_chat()


func end_chat() -> void:
	talking = ""
	lines.clear()
	hud.notice.modulate.a = 0
	hud._speech.kill()
	hud.subtitle.modulate.a = 0
	game.release()


func advance() -> void:
	if not lines.is_empty():
		hud.show_observation(lines.pop_front(),3600)
		return
	var who: String = talking
	end_chat()
	Adventure.record_event(who)
	if who=="Margaret" and not h.signed:
		hud.show_notice("Pitch seven  ·  Through the gate")
		game.focus(Vector3(-46,5.24,64),entrance.position+Vector3.UP*.69,63)
		await entrance.open(true)
		await game.wait(.32).timeout
		game.release()
		h.signed = true
		if Adventure.door.get("_moving"):
			await game.wait(1.7).timeout
		Adventure.door.call("restore_latch",false)
		var data: Dictionary = Adventure.capture()
		data.position = [-43,3,64]
		data.yaw = 1.9
		data.pitch = -.14
		data.door = false
		Adventure.enter(data,hud.layout)
		Adventure.starting = true
	else:
		hud.show_notice("Journal updated")


func make_bolt() -> void:
	var stud: Node3D = D.root(neighbours,"LooseBolt",Vector3(1.83,1.04,2.81))
	P.tube(stud,Vector3.ZERO,Vector3(0,0,.093),.066,"c48a37",.62)
	if h.bolt:
		stud.scale.z = .4
		return
	if not day:
		return
	bolt_action = game.target(stud,"Check loose bolt",Vector3.ZERO,Vector3(.39,.46,.35),game.noop)
	var step: RepairStepDefinition = RepairStepDefinition.new()
	step.id = &"awning"
	step.action = RepairStepDefinition.Action.CLICK
	step.required_tool = Adventure.tools.tools[0]
	step.action_count = 1
	step.prompt = "Tighten loose bolt"
	step.observation = "Barry   You’re quite handy, aren’t you?"
	step.wrong_tool_hint = "Dave   I’ve got a spanner somewhere."
	var repair: Repairable = Repairable.new()
	repair.definition = RepairDefinition.new()
	repair.definition.id = &"camp_bolt"
	repair.definition.inspection_line = "Barry   You haven’t got a spanner about you, have you?"
	repair.definition.completion_notice = "Bolt tightened"
	repair.definition.steps.append(step)
	repair.focus = stud
	add_child(repair)
	bolt_action.repair = repair
	repair.completed.connect(fixed.bind(stud))


func fixed(_id: StringName, stud: Node3D) -> void:
	h.bolt = true
	bolt_action.enabled = false
	stud.scale.z = .4
	Adventure.request_save()
	await game.wait(3.55).timeout
	if not game.busy and not hud.is_speaking():
		hud.show_observation("I have my moments.")


var pitch: Node3D


func discover() -> void:
	if h.signed and not h.pitch:
		h.pitch = true
		hud.show_observation("Right. Better make myself at home.")
		update()


func update() -> void:
	kitchen_state()
	Sounds.play(self,"metal",.26)
	hud.show_notice(Holiday.task(h))
	Adventure.request_save()


func bedtime() -> void:
	if not day or not Holiday.ready(h) or game.busy:
		return
	var menu: CanvasLayer = Adventure.world.get_node("PauseMenu")
	menu.pause_game()
	menu._open_modal()
	menu.pages.page("Turn in for the night?",menu.close_journal)
	menu.pages.button(menu.pages.body,"Go to sleep",sleep)
	menu.pages.button(menu.pages.body,"Stay up a little longer",menu.close_journal).grab_focus()


func sleep() -> void:
	Adventure.world.get_node("PauseMenu").close_journal()
	if Adventure.blocked()!="" or not Adventure.before_bed():
		hud.show_notice("Please let Dave settle, then try again.")
		return
	var night: Node = preload("night.gd").new()
	night.name = "Night"
	add_child(night)


func wake_up() -> void:
	Adventure.waking = false
	var tent: Node3D = pitch.tent
	game.focus(tent.to_global(Vector3(0,.69,1.99)),tent.to_global(Vector3(0,.24,.5)),51)
	await game.wait(1.3).timeout
	hud.show_observation("Morning already?")
	await game.wait(2.8).timeout
	game.release()
	hud.show_notice("Chapter One  •  The First Morning")
	Adventure.request_save()


var lanterns: Array[MeshInstance3D] = []
var tap_spot: Node3D
var carry: Node3D
var outside_action: Interactable


func lantern(parent: Node3D, pos: Vector3) -> void:
	P.tube(parent,pos,pos+Vector3.UP*.28,.083,"645034")
	lanterns.append(P.tube(parent,pos+Vector3.UP*.04,pos+Vector3.UP*.24,.089,"ffcc6a"))


func light_lamps(on: bool) -> void:
	for lamp: MeshInstance3D in lanterns:
		var mat: StandardMaterial3D = lamp.mesh.material
		mat.emission_enabled = on
		mat.emission = Color("ffb045")
		mat.emission_energy_multiplier = 2.4
		lamp.get_child(0).visible = on


func evening_props() -> void:
	if day:
		pitch.tent.alarm.text = clock.text
	lantern(hut,Vector3(-.9,.94,1.88))
	lantern(neighbours,Vector3(1,.5,1.64))
	lantern(pitch.table,Vector3(.29,.67,-.14))
	lanterns.append(pitch.tent.lamp)
	for lamp: MeshInstance3D in lanterns:
		var glow: OmniLight3D = OmniLight3D.new()
		glow.light_color = Color("ffbf75")
		glow.light_energy = .72
		glow.omni_range = 2.2
		lamp.add_child(glow)
	light_lamps(day and h.tea==3)
	if not day:
		return
	tap_spot = D.root(game.valve.get_parent(),"Outlet",Vector3(0,-.12,.28))
	carry = D.root(player,"KettleCarrier",Vector3(.43,.81,-.09))
	for piece: MeshInstance3D in game.kettle.get_children().filter(func(n: Node)->bool:return n is MeshInstance3D and n!=game.flame):
		var copy: MeshInstance3D = MeshInstance3D.new()
		copy.mesh = piece.mesh
		carry.add_child(copy)
		copy.transform = piece.transform
	carry.rotation.y = PI/2
	outside_action = game.target(game.mug,"Take tea outside",Vector3.UP*.06,Vector3(.189,.19,.185),take_out,true)
	kitchen_state()


func kitchen_state() -> void:
	game.make.enabled = h.signed and h.tea!=3
	game.tune.enabled = h.signed
	game.tap_action.verb = "Fill kettle" if h.tea==1 else "Turn on tap"
	game.make.verb = ["Take kettle","Fetch water","Make tea","Tea made"][int(h.tea)]
	carry.visible = h.tea==1 or h.tea==2
	game.kettle.visible = not carry.visible
	game.tea.visible = h.tea==3
	game.steam.emitting = h.tea==3 and not hud.reduced_motion
	outside_action.enabled = h.tea==3 and h.table and not h.outside
	pitch.refresh()
	if h.outside:
		game.mug.global_position = pitch.table.to_global(Vector3(-.084,.669,.04))


func first_tea() -> void:
	if game.busy:
		return
	if h.tea==0:
		discover()
		h.tea = 1
		kitchen_state()
		update()
	elif h.tea==1:
		hud.show_observation("Drinking water by reception, she said.")
	elif h.tea==2:
		game.kettle.show()
		carry.hide()
		game.brew()


func fill() -> void:
	var pour: bool = h.tea==1
	var at: Vector3 = tap_spot.global_position
	game.focus(at+hut.global_basis*Vector3(.63,.32,1.22),at-Vector3.UP*.21,41)
	var start: Transform3D = game.kettle.global_transform
	if pour:
		game.kettle.global_basis = hut.global_basis
		game.kettle.global_position = at+hut.global_basis*Vector3(.156,-.42,0)
		game.kettle.show()
	var twist: Tween = create_tween()
	twist.tween_property(game.valve,"rotation:y",1.2,.33)
	await twist.finished
	Sounds.play(self,"water",2.1)
	game.jet(at,at-Vector3.UP*(.295 if pour else .685))
	await game.wait(2.1).timeout
	game.stream.hide()
	game.valve.rotation.y = 0
	game.kettle.global_transform = start
	if pour:
		h.tea = 2
	game.release()
	kitchen_state()
	if pour:
		update()
	else:
		hud.show_observation("Lovely and cold.")


func sunset() -> void:
	h.tea = 3
	game.release()
	kitchen_state()
	if Adventure.override_time<0:
		Adventure.world.get_node("WorldEnvironment").set_time_of_day(2)
	light_lamps(true)
	minute = 0
	set_clocks()
	pitch.tent.alarm.text = clock.text
	hud.show_observation("Ahhh. Could get used to this.")
	update()


func take_out() -> void:
	h.outside = true
	kitchen_state()
	update()


func bulletin() -> void:
	game.lamp.show()
	Sounds.play(self,"metal",.19)
	hud.show_observation("Radio   …remaining dry across Somerset overnight, with a fine start expected tomorrow morning.",6.)
	game.tune.enabled = false
	await game.wait(6.4).timeout
	game.lamp.hide()
	game.tune.enabled = true
	if not game.busy:
		Sounds.play(self,"static",.36)
		hud.show_observation("Reception’s rubbish here.")


func evidence() -> void:
	clue(hut,"Look inside",Vector3(0,1.41,1.68),Vector3(.92,.78,.55),"Reception’s empty. No sign of Margaret.","Hello? Anyone about?")
	clue(hut,"Look at mug",Vector3(.58,1.03,1.78),Vector3(.31,.29,.36),"Margaret didn’t finish her tea.")
	clue(hut,"Check clock",Vector3(-1.09,1.83,1.52),Vector3(.5,.28,.21),"Reception clock’s stopped at 3:17.")
	clue(neighbours,"Read crossword",Vector3(-1,.75,2.86),Vector3(.68,.31,.44),"Seven down. Bit of a mystery.")
	clue(neighbours,"Inspect awning",Vector3(1.83,1.04,2.81),Vector3(.58,1.58,.58),"Still hasn’t got that up, then.")
	clue(neighbours,"Look at washing",Vector3(-4.8,1.35,0),Vector3(2.75,.85,.18),"Good drying weather, at least.")
	clue(pitch.tent,"Check alarm",Vector3(-.35,.28,1.11),Vector3(.49,.55,.48),"My alarm clock’s stopped at 3:17.")
	var tower: Node3D = Adventure.world.get_node("Village/ClockTower")
	clue(tower,"Look up at the clock",Vector3(0,1.47,2.66),Vector3(3.,2.,.65),"The tower clock says 3:17.")


func clue(parent: Node3D, title: String, pos: Vector3, size: Vector3, entry: String, speech: String = "") -> void:
	game.target(parent,title,pos,size,observe.bind(entry,speech))


func observe(entry: String, speech: String) -> void:
	hud.show_observation(entry if speech.is_empty() else speech)
	if not entry in Adventure.state.clues:
		Adventure.state.clues.append(entry)
		hud.show_notice("Journal updated")
		Adventure.request_save()
