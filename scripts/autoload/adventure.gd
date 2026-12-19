extends Node

const Holiday = preload("res://scripts/saves/holiday.gd")
const Store = preload("res://scripts/saves/save_store.gd")
const WORLD: String = "res://scenes/world/muddlecombe/muddlecombe.tscn"
const OPENING: String = "res://scenes/cinematics/night_before/opening.tscn"
const MARKERS: Dictionary = {
	"Campervan": Vector3(-57.2,4,76.8), "Campsite reception": Vector3(-41.7,3,63.95),
	"Country lane": Vector3(-11,1,46), "Village Green entrance": Vector3(-6,0,7),
	"Village pump": Vector3(0,0,2.3), "Bench": Vector3(-3.5,0,-2.7),
	"Nigel encounter": Vector3(1.4,0,2.6)
}
var store: Store = Store.new()
var world: Node3D
var player: CharacterBody3D
var pump: Interactable
var door: Interactable
var encounter: Node
var tools: ToolController
var state: Dictionary
var pending: Dictionary
var replay_night: bool = false
var waking: bool = false
var starting: bool = false
var restoring: bool = false
var development: bool = false
var original: Dictionary
var original_store: Store
var override_time: int = -1
var notice: CanvasLayer
var _delay: float = -1
var _last_stage: int = 0
var _last_write: int = -1000
var thumbnail: String = ""
var _worker: Thread
var _job: Store


func _ready() -> void:
	notice = preload("res://scenes/ui/components/save_notice.gd").new()
	add_child(notice)


func fresh() -> Dictionary:
	var now: float = Time.get_unix_time_from_system()
	return {
		"version":Store.VERSION, "build":"3.5", "holiday":Holiday.morning(), "morning":Store.MORNING.duplicate(), "save_id":"unsaved", "id":str(Time.get_ticks_usec())+"-"+str(randi()),
		"created":now, "saved":now, "seconds":0.0, "world":"muddlecombe", "chapter":"first_morning",
		"phase":"morning", "location":"Muddlecombe Campsite", "name":"", "thumbnail":"",
		"position":[-57.2,4,76.8], "yaw":-0.79, "pitch":-0.244346, "first_person":false,
		"tool":"", "inventory":Store.TOOLS.duplicate(), "collected":[], "events":["opening_seen"],
		"objectives":["Make a cup of tea."], "completed":[], "dialogue":[], "clues":[], "observations":{},
		"extensions":{}, "door":false, "time":0, "inspected":false, "clean":0.0, "turns":0,
		"operated":false, "nigel":0, "introduced":false
	}


func arrival() -> Dictionary:
	var data: Dictionary = fresh()
	data.holiday = Holiday.START.duplicate()
	data.time = 1
	data.position = [-41.68,3,63.98]
	data.yaw = 0.0
	data.pitch = -.03
	data.location = "Campsite reception"
	refresh_story(data)
	return data


func bind_world(scene: Node3D) -> void:
	world = scene
	player = world.get_node("Player")
	pump = world.get_node("Village/VillagePump/Interactable")
	door = world.get_node("Campsite/Campervan/DoorTarget/Interactable")
	encounter = world.get_node("DuckEncounter")
	tools = player.get_node("ToolController")
	state = fresh() if pending.is_empty() else pending.duplicate(true)
	state.build = "3.5"
	pending = {}
	restoring = true
	world.tree_exiting.connect(_detach, CONNECT_ONE_SHOT)
	thumbnail = ""
	_delay = -1
	pump.repair.progress_changed.connect(_progress)
	pump.connect("first_operated",request_save.unbind(1))
	for node: Node in world.find_children("*","Node",true,false):
		if node is Interactable and not node.observations.is_empty():
			_track_observations(node)
	await get_tree().physics_frame
	if world!=scene:
		return
	var chapter: Node3D = preload("res://scenes/world/muddlecombe/morning/first_morning.gd").new()
	chapter.name = "FirstMorning"
	world.add_child(chapter)
	await get_tree().physics_frame
	if world!=scene:
		return
	restore()
	_track_companion()
	_last_stage = int(state.nigel)
	restoring = false
	if starting:
		starting = false
		request_save()


func _track_companion() -> void:
	var duck: Nigel = encounter.get("duck")
	if duck:
		_track_observations(duck.interaction)


func _track_observations(obj: Interactable) -> void:
	var key: String = str(obj.interaction_id)
	if key.begins_with("/"):
		# Repeated scenery shares dialogue by authored archetype, never instance path.
		const GROUPS: Dictionary = {
			"english_oak_hero":"oak", "english_oak_thin":"oak", "tree":"oak",
			"silver_birch_full":"birch_full", "silver_birch_leaning":"birch_leaning",
			"silver_birch_thin":"birch_thin", "silver_birch_young":"birch_young",
			"stone_wall":"wall", "stone_wall_module":"wall", "cottage":"cottage"
		}
		key = GROUPS.get(obj.get_parent().scene_file_path.get_file().get_basename(),"")
		if key.is_empty():
			return
	obj.set("_next_line",int(state.observations.get(key,0)))
	obj.interacted.connect(_heard.bind(key,obj))


func _heard(_id: StringName, key: String, obj: Interactable) -> void:
	state.observations[key] = obj.get("_next_line")
	if not key in state.dialogue:
		state.dialogue.append(key)


func _detach() -> void:
	finish_save()
	world = null
	player = null
	restoring = false


func _process(delta: float) -> void:
	if _worker and not _worker.is_alive():
		finish_save()
	if not world or SceneFade.busy or restoring:
		return
	state.seconds += delta
	if encounter.get("stage")!=_last_stage:
		_last_stage = encounter.get("stage")
		if _last_stage==2:
			_track_companion()
		if _last_stage==10:
			request_save()
	if _delay>=0:
		_delay = maxf(0,_delay-delta)
		if _delay==0 and blocked()=="" and not _worker:
			_delay = -1
			var snapshot: Dictionary = capture()
			snapshot.thumbnail = ""
			_job = Store.new()
			_job.root = store.root
			_worker = Thread.new()
			notice.show_notice("Saving…")
			if _worker.start(_job.autosave.bind(snapshot))!=OK:
				_worker = null
				notice.show_notice(Store.WRITE_ERROR,true)


func finish_save() -> void:
	if not _worker:
		return
	var ok: bool = _worker.wait_to_finish()
	_worker = null
	if is_instance_valid(notice) and notice.is_inside_tree():
		notice.show_notice("Saved" if ok else _job.error,not ok)
	_job = null


func _exit_tree() -> void:
	finish_save()


func location(p: Vector3) -> String:
	if p.z>68:
		return "Muddlecombe Campsite"
	if p.distance_to(MARKERS["Campsite reception"])<7:
		return "Campsite reception"
	return "Village Green" if p.z<13 else "Country lane"


func capture() -> Dictionary:
	var p: Vector3 = player.global_position
	var repair: Repairable = pump.repair
	var pivot: Node3D = player.get_node("CameraPivot")
	var tool: String = str(tools.equipped.id) if tools.equipped else ""
	var seating: Node = player.get_node("Seating")
	if seating.call("active"):
		var slot: int = seating.get("_slot")
		if slot>=0:
			tool = str(tools.tools[slot].id)
	state.position = [p.x,p.y,p.z]
	state.location = location(p)
	state.yaw = player.rotation.y
	state.pitch = pivot.rotation.x
	state.first_person = player.get_node("Perspective").get("_exploration_view")==1
	state.tool = tool
	if override_time<0:
		state.time = world.get_node("WorldEnvironment").get("current_profile")
	state.door = door.get("opened")
	state.inspected = repair.inspected
	state.clean = 1.0 if repair.step_index>0 else repair.elapsed/repair.definition.steps[0].duration
	state.turns = 3 if repair.step_index==2 else repair.actions
	state.operated = pump.get("has_operated")
	state.nigel = encounter.get("stage")
	var duck: Nigel = encounter.get("duck")
	state.introduced = duck!=null and duck.companion.get("_introduced")
	refresh_story(state)
	return state.duplicate(true)


func refresh_story(d: Dictionary) -> void:
	if d.holiday.day==1:
		d.phase = Holiday.phase(d.holiday)
		d.objectives = [Holiday.task(d.holiday)]
		d.completed = []
		return
	d.phase = "travelling" if d.nigel==10 else ("water" if d.operated else "morning")
	d.completed = []
	if d.turns==3:
		d.completed.append("repair_pump")
	if d.operated:
		d.completed.append("operate_pump")
	if d.nigel==10:
		d.completed.append("meet_nigel")
	var m: Dictionary = d.morning
	if m.bucket>=3:
		d.completed.append("repair_bucket")
	if m.kettle>=3:
		d.completed.append("tea_made")
	if m.kettle==4:
		d.phase = "complete"
		d.completed.append("first_transmission_received")
		d.completed.append("chapter_one_complete")
	d.objectives = [] if m.kettle==4 else [objective(d)]


func objective(d: Dictionary) -> String:
	var m: Dictionary = d.morning
	if m.kettle==4:
		return "Chapter One complete"
	if m.kettle==3:
		return "Listen to the radio."
	if m.kettle==2:
		return "Make tea."
	if m.bucket==4:
		return "Fill the kettle." if d.position[2]>68 else "Return to the campervan with water."
	if d.inspected and not d.operated:
		return "Operate the pump." if d.turns==3 else "Repair the village pump."
	if m.bucket==1:
		return "Collect the leaking bucket at reception."
	if m.bucket==2:
		return "Repair the leaking bucket. Equip 5 and click in clear space."
	if d.operated:
		return "Fill the bucket at the spout." if m.bucket==3 else "Find a container near reception."
	if "green" in d.events and d.position[2]<13:
		return "Look for the pump on the Green."
	if "notice" in d.events:
		return "Find the village pump on the Green."
	if "tap" in d.events:
		return "Look for water elsewhere. Check the notice by the tap."
	if m.bucket==3:
		return "Find a working water supply."
	return "Find some water for a cup of tea." if m.kettle else "Make a cup of tea."


func _floor_at(p: Vector3) -> Variant:
	if not p.is_finite() or p.x< -78 or p.x>25 or p.z< -22 or p.z>95:
		return null
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(Vector3(p.x,16,p.z),Vector3(p.x,-2,p.z),1)
	var hit: Dictionary = space.intersect_ray(ray)
	if hit.is_empty() or hit.collider!=world.get_node("Village/Field") or hit.normal.y<0.85:
		return null
	var q: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	q.shape = player.get_node("CollisionShape3D").shape
	q.collision_mask = player.collision_mask
	var point: Vector3 = hit.position+Vector3.UP*0.035
	q.transform = Transform3D(Basis.IDENTITY,point+Vector3.UP*0.9)
	if not space.intersect_shape(q,1).is_empty():
		return null
	return point


func safe_position(p: Vector3) -> Vector3:
	var result: Variant = _floor_at(p)
	if result!=null and absf(result.y-p.y)<1.5:
		return result
	var anchors: Array = MARKERS.values()
	anchors.sort_custom(func(a: Vector3,b: Vector3)->bool:return a.distance_squared_to(p)<b.distance_squared_to(p))
	for anchor: Vector3 in anchors:
		result = _floor_at(anchor)
		if result!=null:
			return result
	return world.get_node("OutsideDoor").global_position


func restore() -> void:
	var d: Dictionary = state
	var p: Vector3 = Vector3(d.position[0],d.position[1],d.position[2])
	var h: Dictionary = d.holiday
	# Old free-roaming prologue saves can be beyond the new gates.
	if h.day==1:
		var in_yard: bool = Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),PackedVector2Array([
			Vector2(-51.6,64.5),Vector2(-55,57),Vector2(-51,55),Vector2(-45.5,55),
			Vector2(-37.4,57.6),Vector2(-34,62),Vector2(-37,69),Vector2(-42,70),Vector2(-48.4,67.5)]))
		if not in_yard and (not h.signed or p.z<64 or p.x< -68 or p.x> -36 or p.z>86):
			p = Holiday.RECEPTION
	player.global_position = safe_position(p)
	if not h.signed and player.global_position.distance_to(p)>2:
		player.global_position = safe_position(Holiday.RECEPTION)
	player.rotation.y = d.yaw
	player.get_node("CameraPivot").rotation.x = d.pitch
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	player.get_node("Perspective").restore_exploration(d.first_person)
	for n: int in tools.tools.size():
		if str(tools.tools[n].id)==d.tool:
			tools.restore(n)
	var repair: Repairable = pump.repair
	repair.inspected = d.inspected
	repair.step_index = 2 if d.turns==3 else (1 if d.clean==1 else 0)
	repair.actions = int(d.turns)%3
	repair.elapsed = d.clean*repair.definition.steps[0].duration if repair.step_index==0 else 0.0
	pump.get("visuals").restore_progress(d.clean,int(d.turns))
	if d.turns==3:
		pump.call("_unlock",repair.definition.id)
	pump.set("has_operated",d.operated)
	pump.get("water").set_fill(1.0 if d.operated else 0.0)
	door.call("restore_latch",d.door)
	encounter.call("restore_progress",int(d.nigel),d.introduced)
	var light: Node = world.get_node("WorldEnvironment")
	var duration: float = light.get("transition_seconds")
	light.set("transition_seconds",0.0)
	light.call("set_time_of_day",int(d.time) if override_time<0 else override_time)
	light.set("transition_seconds",duration)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _progress(_id: StringName, fraction: float) -> void:
	if fraction>=1.0:
		request_save()


func before_bed() -> bool:
	finish_save()
	if not store.autosave(capture()):
		notice.show_notice(store.error,true)
		return false
	_delay = -1
	return true


func request_save() -> void:
	if world and not restoring:
		_delay = 0.65


func record_event(id: String) -> void:
	if world and not id in state.events:
		state.events.append(id)
		request_save()


func blocked() -> String:
	if not world or restoring or SceneFade.busy:
		return "Please wait until Dave is back outside."
	var chapter: Node = world.get_node_or_null("FirstMorning")
	# Tea is back on the counter. A load here starts the message from its beginning.
	if chapter and chapter.get("busy") and state.morning.kettle!=3:
		return "Let Dave finish first."
	if door.get("_moving"):
		return "Let the campervan door finish sliding first."
	if pump.get("_running"):
		return "Let the pump finish running first."
	if player.get_node("CameraPivot").get("transitioning") or tools.presentation.busy():
		return "Let Dave finish what he’s doing first."
	return ""


func remember_view() -> void:
	finish_save()
	thumbnail = ""
	if DisplayServer.get_name()=="headless" or not world or player.get_node("Hud").is_speaking():
		return
	var overlay: Node = player.find_child("PerformanceOverlay",true,false)
	if (overlay and overlay.visible) or notice.text.visible or SceneFade.busy:
		return
	var img: Image = get_viewport().get_texture().get_image()
	if img and not img.is_empty():
		var width: int = mini(img.get_width(),int(img.get_height()*16.0/9.0))
		img = img.get_region(Rect2i((img.get_width()-width)/2,0,width,img.get_height()))
		img.resize(144,81,Image.INTERPOLATE_BILINEAR)
		img.convert(Image.FORMAT_RGB8)
		thumbnail = Marshalls.raw_to_base64(img.get_data())


func save(slot: String, label: String = "") -> bool:
	store.error = blocked()
	if store.error!="":
		return false
	if Time.get_ticks_msec()-_last_write<200:
		store.error = "Please wait a moment before saving again."
		return false
	finish_save()
	var d: Dictionary = capture()
	d.name = label
	d.thumbnail = thumbnail if get_tree().paused else ""
	if not store.write(slot,d):
		return false
	_last_write = Time.get_ticks_msec()
	_delay = -1
	return true


func load_slot(slot: String, screen: Control) -> bool:
	var d: Dictionary = store.read(slot)
	if d.is_empty() or SceneFade.busy:
		return false
	if store.recovered:
		notice.show_notice("Recovered the previous entry.")
	enter(d,screen)
	return true


func enter(data: Dictionary, screen: Control) -> void:
	if SceneFade.busy:
		return
	pending = data.duplicate(true)
	starting = false
	SceneFade.switch_to(WORLD,screen)


func end_testing() -> void:
	if development:
		store = original_store
		original_store = null
		original = {}
		notice.tag.hide()
		development = false
		override_time = -1
