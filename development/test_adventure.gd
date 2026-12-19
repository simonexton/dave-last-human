extends RefCounted

## Editor workspace only. This directory is ignored by the export scanner.
const Pages = preload("res://scenes/ui/components/save_pages.gd")
const Store = preload("res://scripts/saves/save_store.gd")
var ui: Pages
var menu: CanvasLayer
var close: Callable
var current_name: LineEdit


func open(host: CanvasLayer) -> void:
	if not OS.has_feature("editor") or not OS.is_debug_build():
		return
	menu = host
	ui = menu.pages
	var playing: bool = menu.in_game and not menu.visible
	if playing:
		menu.pause_game()
	menu._open_modal()
	close = leave.bind(playing)
	home()


func leave(playing: bool) -> void:
	menu._back()
	if playing:
		menu._resume()


func home() -> void:
	ui.page("Test adventure",close)
	if not Adventure.development:
		ui.label(ui.body,"A separate copy for testing. Player saves stay untouched.",17)
		if Adventure.world:
			var copy: Button = ui.button(ui.body,"Test a copy of this adventure",start.bind(true))
			copy.disabled = Adventure.blocked()!=""
			if copy.disabled:
				ui.label(ui.body,Adventure.blocked())
		ui.button(ui.body,"Start at reception",start.bind(false,true))
		ui.button(ui.body,"First morning",start.bind(false))
		if not menu.in_game:
			ui.button(ui.body,"Dev Village",menu._play,&"Choice")
	else:
		ui.label(ui.body,"Changes here affect only your test adventure.",17)
		var grid: GridContainer = GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation",12)
		grid.add_theme_constant_override("v_separation",10)
		ui.body.add_child(grid)
		ui.button(grid,"Prologue",prologue,&"Play",215)
		ui.button(grid,"Chapter One",chapter,&"Play",215)
		ui.button(grid,"Locations",locations,&"Pine",215)
		ui.button(grid,"Environment",environment)
		ui.button(grid,"Checkpoints",checks,&"Play",215)
		ui.button(grid,"Reset pump",reset.bind("pump"))
		ui.button(grid,"Reset Nigel",reset.bind("nigel"))
		ui.button(grid,"Reset inventory",reset.bind("inventory"))
		ui.button(grid,"Reset campervan",reset.bind("campervan"))
		ui.button(grid,"Restart chapter",confirm_reset.bind("Restart chapter?"))
		ui.button(grid,"Reset complete adventure",reset_all,&"Choice")
		ui.button(grid,"End test",end_test,&"Choice")
	ui.button(ui.body,"Close",close,&"Choice").grab_focus()


func start(copy: bool, arrival: bool = false) -> void:
	if Adventure.world and Adventure.blocked()!="":
		ui.ask("Please wait",Adventure.blocked(),"Close",close,home)
		return
	Adventure.original = Adventure.capture() if Adventure.world else {}
	Adventure.original_store = Adventure.store
	Adventure.store = Store.new()
	Adventure.store.root = "user://development/saves/"
	Adventure.development = true
	Adventure.notice.tag.show()
	var d: Dictionary = Adventure.original.duplicate(true) if copy else Adventure.fresh()
	Adventure.enter(Adventure.arrival() if arrival else d,menu.screen)


func end_test() -> void:
	var original: Dictionary = Adventure.original
	Adventure.end_testing()
	if original.is_empty():
		SceneFade.switch_to(SceneFade.MENU,menu.screen)
	else:
		Adventure.enter(original,menu.screen)


func confirm_reset(title: String) -> void:
	ui.ask(title,"Start again at the campervan in the morning? Player saves and named checkpoints will stay safe.","Start again",reset.bind("adventure"),home)


func reset(which: String) -> void:
	if not Adventure.development:
		return
	var d: Dictionary = Adventure.capture()
	if d.holiday.day==1 and which in ["pump","nigel","bucket","inventory","kettle","water","tea","radio"]:
		d = Adventure.fresh()
	match which:
		"adventure":
			d = Adventure.fresh()
			Adventure.override_time = -1
		"pump","nigel":
			if d.morning.bucket==4:
				d.morning.bucket = 3
			d.morning.kettle = mini(1,d.morning.kettle)
			d.inspected = which=="nigel"
			d.clean = 1.0 if d.inspected else 0.0
			d.turns = 3 if d.inspected else 0
			d.operated = false
			d.nigel = 0
			d.introduced = false
			for key: String in ["village_pump","nigel"]:
				d.observations.erase(key)
				d.dialogue.erase(key)
		"inventory","bucket":
			d.morning.bucket = 0
			d.morning.patch = 0.
			d.morning.kettle = mini(d.morning.kettle,1)
			d.inventory = Store.TOOLS.duplicate()
			d.tool = ""
			d.collected = []
		"water":
			d.events.erase("notice")
			d.events.erase("tap")
		"kettle":
			d.morning.kettle = 0
		"tea","radio":
			if d.morning.kettle<2:
				d = preset(14)
			d.morning.kettle = 2 if which=="tea" else 3
			d.door = true
			at_van(d)
		"campervan":
			d.door = false
			for key: String in ["campervan","journal"]:
				d.observations.erase(key)
				d.dialogue.erase(key)
		_:
			return
	Adventure.refresh_story(d)
	Adventure.enter(d,menu.screen)


func locations() -> void:
	ui.page("Locations",home)
	for key: String in Adventure.MARKERS:
		ui.button(ui.body,key,teleport.bind(key),&"Pine",320)
	ui.button(ui.body,"Back",home,&"Choice").grab_focus()


func teleport(key: String) -> void:
	if not Adventure.development:
		return
	var d: Dictionary = Adventure.capture()
	if d.holiday.day==1 and key not in ["Campervan","Campsite reception"]:
		d = Adventure.fresh()
	var p: Vector3 = Adventure.MARKERS[key]
	d.position = [p.x,p.y,p.z]
	d.yaw = {"Campervan":0.785398,"Bench":1.0,"Campsite reception":0.0,"Nigel encounter":0.3}.get(key,0.0)
	d.pitch = -0.21
	Adventure.enter(d,menu.screen)


const STOPS: Array[String] = ["Fresh morning","Empty kettle","Bucket discovered","Damaged bucket","Bucket repaired","Tap and notice","Village Green","Pump inspected","Pump repaired","Pump operated + Nigel","Filled bucket","Back at the van","Kettle filled","Ready to make tea","First transmission","Chapter complete"]


func chapter() -> void:
	ui.page("Chapter One",home)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",6)
	ui.body.add_child(grid)
	for i: int in STOPS.size():
		ui.button(grid,"%02d  %s" % [i+1,STOPS[i]],jump_to.bind(i+1),&"Pine",248)
	var actions: Dictionary = {"bucket":"Reset bucket","water":"Reset tap and notice","kettle":"Reset kettle","tea":"Reset tea","radio":"Replay transmission","adventure":"Reset Chapter One"}
	for key: String in actions:
		ui.button(grid,actions[key],reset.bind(key),&"Choice",248)
	ui.button(grid,"Back",home,&"Play",248).grab_focus()


func jump_to(n: int) -> void:
	if Adventure.development:
		Adventure.enter(preset(n),menu.screen)


func at_van(d: Dictionary) -> void:
	d.position = [-57.2,4,76.8]
	d.yaw = 1.067 if not d.first_person else .922
	d.pitch = -.11 if d.first_person else .0335


func preset(n: int) -> Dictionary:
	var d: Dictionary = Adventure.fresh()
	if n==1:
		return d
	at_van(d)
	d.events.append("wake")
	d.door = n==2 or n>=12 and n!=13
	d.morning.kettle = 4 if n==16 else (3 if n==15 else (2 if n>=13 else 1))
	d.morning.bucket = 4 if n in [11,12] else clampi(n-2,0,3)
	d.morning.patch = float(n>=5)
	if n>=3 and n<=6:
		d.position = [-40.58,3,64]
		d.yaw = 0.
		d.pitch = -.45
	if n>=6:
		d.events.append_array(["notice","tap","quiet"])
	if n>=7:
		d.holiday.village_open = true
		d.events.append("green")
	if n==7:
		d.position = [-6,0,7]
		d.yaw = -.7
	elif n in [8,9,10,11]:
		d.position = [0,0,2.3]
		d.yaw = 0.
		d.pitch = -.38
	d.inspected = n>=8
	if n>=9:
		d.clean = 1.
		d.turns = 3
	if n>=10:
		d.operated = true
		d.nigel = 10
		d.introduced = true
	if n in [4,5,10,11,12]:
		d.tool = "bucket"
	Adventure.refresh_story(d)
	return d


const DAYS: Array[String] = ["Fresh arrival","Check in","Pitch seven","Tent ready","Tent part-built","Furniture","Neighbours","First tea","Evening","Ready for bed","Replay 3:17","Wake in tent","Empty campsite","Broken tap","After registration"]


func prologue() -> void:
	ui.page("A Few Days Away",home)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",6)
	ui.body.add_child(grid)
	for i: int in DAYS.size():
		ui.button(grid,"%02d  %s" % [i+1,DAYS[i]],visit.bind(i+1),&"Pine",234)
	ui.button(grid,"Compare camps",visit.bind(13 if Adventure.state.holiday.day==1 else 7),&"Play",234)
	var actions: Dictionary = {"Restart prologue":1,"Reset equipment":3,"Reset tent":4,"Reset neighbours":7,"Reset first tea":8,"Replay bedtime":10,"Restart Chapter One":12}
	for title: String in actions:
		ui.button(grid,title,visit.bind(actions[title]),&"Choice",234)
	ui.button(grid,"Back",home,&"Play",234).grab_focus()


func reset_all() -> void:
	if Adventure.development:
		Adventure.override_time = -1
		Adventure.starting = true
		Adventure.pending.clear()
		SceneFade.switch_to(Adventure.OPENING,menu.screen)


func visit(n: int) -> void:
	if not Adventure.development:
		return
	Adventure.override_time = -1
	Adventure.waking = n==12
	Adventure.replay_night = n==11
	Adventure.enter(day_state(n),menu.screen)


func day_state(n: int) -> Dictionary:
	var d: Dictionary = Adventure.arrival()
	if n==15:
		d.holiday.signed = true
		d.events.append("Margaret")
		d.position = [-43,3,64]
		d.yaw = 1.9
	elif n>2:
		d.events.append("Margaret")
		d.holiday.signed = true
		d.holiday.pitch = true
		d.holiday.kit = n>=4
		d.holiday.tent = 5 if n>=6 else (2 if n==5 else 0)
		d.holiday.table = n>=7
		d.holiday.chair = n>=7
		d.holiday.tea = 3 if n>=9 else (2 if n==8 else 0)
		d.holiday.outside = n>=9
		d.door = n in [3,8,9]
		d.time = 2 if n in [9,10,11] else 1
		at_van(d)
		if n in [4,5,10,11,12]:
			d.position = [-60.88,4,80.1]
			d.yaw = PI
			d.pitch = -.54
		if n in [6,9]:
			d.position = [-56,4,77.65]
			d.yaw = 2.91
			d.pitch = -.45
		if n in [7,13]:
			d.position = [-52.83,4,77.45]
			d.yaw = -PI/2
			d.pitch = -.13
		if n>=12:
			d.holiday.day = 2
			d.time = 0
			d.events.append("slept")
		if n==14:
			d.position = [-39.96,3,64]
			d.yaw = 0.
			d.pitch = -.25
			d.morning.kettle = 1
	Adventure.refresh_story(d)
	return d


func environment() -> void:
	ui.page("Test lighting",home)
	for n: int in 4:
		ui.button(ui.body,Preferences.TIMES[n],lighting.bind(n),&"Pine",300)
	ui.button(ui.body,"Restore normal lighting",lighting.bind(-1),&"Choice")
	ui.button(ui.body,"Back",home,&"Choice").grab_focus()


func lighting(n: int) -> void:
	if not Adventure.development:
		return
	if Adventure.override_time<0:
		Adventure.state.time = Adventure.world.get_node("WorldEnvironment").current_profile
	Adventure.override_time = n
	Preferences.preview_time(n if n>=0 else int(Adventure.state.time))
	leave(true)


func checks(note: String = "") -> void:
	ui.page("Test checkpoints",home)
	current_name = LineEdit.new()
	current_name.placeholder_text = "Name a checkpoint"
	current_name.max_length = 32
	current_name.custom_minimum_size = Vector2(300,40)
	var line: HBoxContainer = ui.row(ui.body)
	line.add_child(current_name)
	ui.button(line,"Create",create,&"Play")
	var count: int = 0
	for slot: String in Store.CHECKS:
		if not Adventure.store.exists(slot):
			continue
		count+=1
		var d: Dictionary = Adventure.store.read(slot)
		line = ui.row(ui.body)
		var item: Label = ui.label(line,d.get("name","Unavailable"))
		item.custom_minimum_size.x = 290
		item.clip_text = true
		ui.button(line,"Restore",restore.bind(slot),&"Pine",105).disabled = d.is_empty()
		ui.button(line,"Delete",ui.ask.bind("Remove checkpoint?",item.text,"Delete",remove.bind(slot),checks),&"Choice",96)
	if count==0:
		ui.label(ui.body,"Your named checkpoints will appear here.")
	if note!="":
		ui.label(ui.body,note,16,ui.OCHRE)
	ui.button(ui.body,"Back",home,&"Choice")
	current_name.grab_focus()


func create() -> void:
	var title: String = current_name.text.strip_edges()
	if title.is_empty():
		checks("Give the checkpoint a short name.")
		return
	for slot: String in Store.CHECKS:
		if Adventure.store.exists(slot) and Adventure.store.read(slot).get("name")==title:
			checks("That name is already in use.")
			return
	for slot: String in Store.CHECKS:
		if not Adventure.store.exists(slot):
			checks("Checkpoint saved." if Adventure.save(slot,title) else Adventure.store.error)
			return
	checks("All six spaces are full. Delete one to make room.")


func restore(slot: String) -> void:
	if not Adventure.load_slot(slot,menu.screen):
		checks(Adventure.store.error)


func remove(slot: String) -> void:
	checks("Checkpoint removed." if Adventure.store.erase(slot) else Adventure.store.error)
