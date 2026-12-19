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
		ui.button(ui.body,"Start fresh  ·  Skip introduction",start.bind(false))
		if not menu.in_game:
			ui.button(ui.body,"Dev Village",menu._play,&"Choice")
	else:
		ui.label(ui.body,"Changes here affect only your test adventure.",17)
		var grid: GridContainer = GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation",12)
		grid.add_theme_constant_override("v_separation",10)
		ui.body.add_child(grid)
		ui.button(grid,"Locations",locations,&"Pine",215)
		ui.button(grid,"Environment",environment)
		ui.button(grid,"Checkpoints",checks,&"Play",215)
		ui.button(grid,"Reset pump",reset.bind("pump"))
		ui.button(grid,"Reset Nigel",reset.bind("nigel"))
		ui.button(grid,"Reset inventory",reset.bind("inventory"))
		ui.button(grid,"Reset campervan",reset.bind("campervan"))
		ui.button(grid,"Restart chapter",confirm_reset.bind("Restart chapter?"))
		ui.button(grid,"Reset adventure",confirm_reset.bind("Reset adventure?"),&"Choice")
		ui.button(grid,"End test",end_test,&"Choice")
	ui.button(ui.body,"Close",close,&"Choice").grab_focus()


func start(copy: bool) -> void:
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
	Adventure.enter(d,menu.screen)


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
	match which:
		"adventure":
			d = Adventure.fresh()
			Adventure.override_time = -1
		"pump","nigel":
			d.inspected = which=="nigel"
			d.clean = 1.0 if d.inspected else 0.0
			d.turns = 3 if d.inspected else 0
			d.operated = false
			d.nigel = 0
			d.introduced = false
			for key: String in ["village_pump","nigel"]:
				d.observations.erase(key)
				d.dialogue.erase(key)
		"inventory":
			d.inventory = Store.TOOLS.duplicate()
			d.tool = ""
			d.collected = []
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
	var p: Vector3 = Adventure.MARKERS[key]
	d.position = [p.x,p.y,p.z]
	d.yaw = {"Campervan":0.785398,"Bench":1.0,"Campsite reception":-1.9,"Nigel encounter":0.3}.get(key,0.0)
	d.pitch = -0.21
	Adventure.enter(d,menu.screen)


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
