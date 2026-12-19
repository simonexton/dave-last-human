extends Node3D

const D = preload("dressing.gd")
const P = preload("../morning/props.gd")
const Holiday = preload("res://scripts/saves/holiday.gd")
const Tent = preload("ridge_tent.gd")
const STEPS: Array[String] = ["Lay out groundsheet","Fit tent poles","Raise tent","Secure guy ropes","Put sleeping bag inside","Go to bed"]
var tent: Tent = preload("ridge_tent.tscn").instantiate()
var table: Node3D
var bag: Node3D
var bundles: Node3D
var pack: Interactable
var build: Interactable
var fold: Interactable
var seat: Interactable
var table_body: StaticBody3D
var tent_body: StaticBody3D
@onready var camp: Node3D = get_parent()
@onready var game: Node3D = camp.game
@onready var h: Dictionary = camp.h
@onready var menu: CanvasLayer = Adventure.world.get_node("PauseMenu")


const Plot = preload("plot.gd")
const Icon = preload("gear_icon.gd")
var placement: Node3D
var panel: bool = false
var cleared: Array = []
var groundsheet: Transform3D


func _ready() -> void:
	Plot.restore(h)
	add_child(tent)
	tent.position = Vector3(-59,4,81.4)
	tent.rotation.y = PI
	tent_body = D.solid(tent,Vector3(0,.67,0),Vector3(1.84,1.38,2.4))
	build = game.target(tent,"Tent",Vector3(0,.52,1.33),Vector3(1.38,1.02,.27),assemble)
	build.repeat_cooldown = .32
	table = D.root(self,"Table",Vector3(-55.26,4,79.98))
	P.box(table,Vector3.UP*.634,Vector3(.86,.063,.623),D.CREAM)
	for x: float in [-.32,.32]:
		for s: float in [-1.,1.]:
			P.tube(table,Vector3(x,.01,s*.28),Vector3(x,.611,-s*.25),.024,"898e8d")
	P.combine(table,0)
	table_body = D.solid(table,Vector3.UP*.32,Vector3(.84,.65,.61))
	bundles = D.root(self,"Packed",Vector3.ZERO)
	var folded: Node3D = D.root(bundles,"FoldedTable",table.position)
	P.box(folded,Vector3.UP*.12,Vector3(.86,.19,.61),D.CREAM)
	fold = game.target(folded,"Unfold camping table",Vector3.UP*.2,Vector3(.9,.43,.68),place.bind("table"))
	var sling: Node3D = D.root(bundles,"FoldedChair",camp.chair.position)
	P.box(sling,Vector3.UP*.135,Vector3(.56,.14,1.01),"ab4233")
	for i: int in 5:
		P.box(sling,Vector3(.104*i-.208,.209,0),Vector3(.05,.01,1.),D.CREAM)
	for side: float in [-1.,1.]:
		P.box(sling,Vector3(.31*side,.14,0),Vector3(.064,.17,1.12),D.WOOD)
	P.combine(sling,0)
	seat = game.target(sling,"Unfold deckchair",Vector3.UP*.24,Vector3(.73,.5,1.02),place.bind("chair"))
	if camp.day:
		bag = D.root(game.van,"Kit",Vector3(.38,.566,.183))
		P.tube(bag,Vector3(0,0,-.226),Vector3(0,0,.226),.144,"9e682d")
		P.box(bag,Vector3(0,.125,0),Vector3(.083,.084,.19),"574129")
		pack = game.target(bag,"Unpack camping gear",Vector3.ZERO,Vector3(.32,.36,.51),unpack,true)
	placement = preload("placement.gd").new()
	add_child(placement)
	for pair: Array in [[build,"tent"],[fold,"table"],[seat,"chair"],[camp.chair.get_node("Interactable"),"chair"]]:
		pair[0].set_meta("camp_item",pair[1])
	for key: String in ["table","tent"]:
		var move: Interactable = Interactable.new()
		move.name = "Interactable"
		move.display_name = ""
		move.verb = "Move "+str(Plot.NAMES[key]).to_lower()
		move.set_meta("camp_item",key)
		move.interacted.connect(placement.start.bind(key).unbind(1))
		var body: StaticBody3D = tent_body if key=="tent" else table_body
		body.add_child(move)
	refresh()


func unpack() -> void:
	if not h.signed:
		game.hud.show_observation("Better check in first.")
		return
	camp.discover()
	menu.pause_game()
	menu._open_modal()
	panel = true
	choices()


func choices() -> void:
	menu.pages.page("Camping gear",close)
	for key: String in Plot.KEYS:
		var row: HBoxContainer = menu.pages.row(menu.pages.body)
		row.add_child(Icon.new(key))
		var status: String = "Packed"
		if h.gear.has(key):
			status = "Set up" if (h.tent==5 if key=="tent" else h[key]) else "Under construction"
		var button: Button = menu.pages.button(row,Plot.NAMES[key],choose.bind(key),&"Pine",205)
		button.disabled = h.gear.has(key)
		menu.pages.label(row,status).custom_minimum_size.x = 174
	menu.pages.button(menu.pages.body,"Set up remaining gear automatically",confirm_auto,&"Choice")
	menu.pages.button(menu.pages.body,"Back",close).grab_focus()


func close() -> void:
	panel = false
	menu.close_journal()


func choose(key: String) -> void:
	close()
	placement.start(key)


func confirm_auto() -> void:
	menu.pages.ask("Finish setting up?","Put out the remaining bags and finish assembly? Anything you’ve positioned will stay where it is.","Set up",automatic,choices)


func automatic() -> void:
	var result: Dictionary = Plot.complete(h.gear,placement.player_point())
	close()
	if result.is_empty():
		game.hud.show_observation("Could do with a bit more room. Try moving something.")
		return
	h.gear = result.duplicate(true)
	h.kit = true
	h.table = true
	h.chair = true
	h.tent = 5
	camp.update()


func clear_space(point: Vector3, extent: Vector2) -> bool:
	var diff: Vector3 = Adventure.player.global_position-point
	if point==tent.position:
		diff = tent.to_local(Adventure.player.global_position)
	if absf(diff.x)<extent.x and absf(diff.z)<extent.y:
		game.hud.show_notice("Step back a little to make room")
		return false
	return true


func assemble() -> void:
	if h.tent==5:
		if camp.day and Holiday.ready(h):
			camp.bedtime()
		else:
			placement.start("tent")
		return
	if not clear_space(tent.position,Vector2(1.29,1.57)):
		return
	h.tent+=1
	if h.tent==3:
		game.hud.show_observation("Which way round does this go again?")
	if h.tent==5:
		game.hud.show_observation("Bought a campervan. Still prefer a tent.")
	refresh()
	camp.update()


func place(key: String) -> void:
	var point: Vector3 = table.position if key=="table" else camp.chair.position
	if not clear_space(point,Vector2(.94,.94)):
		return
	h[key] = true
	if key=="chair":
		game.hud.show_observation("Every bloody year.")
	refresh()
	camp.update()


func refresh() -> void:
	if bag:
		bag.visible = h.tent<5 or not h.chair or not h.table
		for surface: Area3D in bag.find_children("*","Area3D",true,false):
			surface.collision_layer = 4 if bag.visible else 0
		pack.enabled = bag.visible
	for key: String in h.gear:
		var item: Node3D = {"table":table,"tent":tent,"chair":camp.chair}[key]
		var row: Array = h.gear[key]
		item.position = Plot.point(row)
		item.rotation.y = row[2]
		if key!="tent":
			var packed_item: Node3D = (fold if key=="table" else seat).get_parent().get_parent()
			packed_item.transform = item.transform
	tent.visible = h.gear.has("tent")
	tent.stage(int(h.tent))
	if h.tent>0 and groundsheet!=tent.global_transform:
		clear_grass()
	tent_body.collision_layer = 1 if h.tent>0 else 0
	build.verb = STEPS[int(h.tent)] if h.tent<5 or (camp.day and Holiday.ready(h)) else "Move tent"
	switch(build,tent.visible)
	table.visible = h.table
	table_body.collision_layer = int(h.table)
	fold.get_parent().get_parent().visible = h.gear.has("table") and not h.table
	switch(fold,h.gear.has("table") and not h.table)
	seat.get_parent().get_parent().visible = h.gear.has("chair") and not h.chair
	switch(seat,h.gear.has("chair") and not h.chair)
	camp.chair.visible = h.chair
	camp.chair.collision_layer = int(h.chair)
	camp.chair.get_node("Interactable").enabled = h.chair


## Only touch nearby grass batches when the groundsheet actually moves.
func clear_grass() -> void:
	for entry: Array in cleared:
		entry[0].set_instance_transform(entry[1],entry[2])
	cleared.clear()
	groundsheet = tent.global_transform
	var inverse: Transform3D = groundsheet.affine_inverse()
	for patch: MultiMeshInstance3D in Adventure.world.get_node("Village/Verges").get_children():
		if patch.global_position.distance_to(tent.global_position)>12:
			continue
		var mesh: MultiMesh = patch.multimesh
		var local: Transform3D = inverse*patch.global_transform
		for i: int in mesh.instance_count:
			var blade: Transform3D = mesh.get_instance_transform(i)
			var point: Vector3 = local*blade.origin
			if absf(point.x)<1.07 and absf(point.z)<1.36:
				cleared.append([mesh,i,blade])
				blade.origin.y -= .6
				mesh.set_instance_transform(i,blade)


func switch(action: Interactable, active: bool) -> void:
	action.enabled = active
	action.get_parent().collision_layer = 4 if active else 0
