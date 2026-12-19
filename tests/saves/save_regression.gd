extends SceneTree

## Run only in a disposable profile. See docs/SAVE_SYSTEM.md.
const Store = preload("res://scripts/saves/save_store.gd")
var a: Node
var store: Store
var errors: int = 0
var menu: Node
var pages: Node
var dev: RefCounted
var packed: PackedScene


func _initialize() -> void:
	run.call_deferred()


func frames(count: int) -> void:
	for n: int in count:
		await process_frame


func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		errors+=1


func run() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("/dlh-save-fixture-") or not OS.has_feature("editor"):
		printerr("Disposable profile required")
		quit(2)
		return
	a = root.get_node("Adventure")
	store = a.store
	packed = load(a.WORLD)
	if "--restart" in OS.get_cmdline_user_args():
		var last: String = store.latest()
		check(last!="" and store.read(last).get("nigel")==10,"restart sees last adventure")
		await mount(store.read(last))
		check(a.encounter.stage==10 and a.pump.has_operated,"restart restores companion")
	else:
		check(store.latest()=="","fresh profile")
		var settings: Dictionary = root.get_node("Preferences").values.duplicate()
		storage()
		await user_interface()
		await playing()
		await developer()
		check(root.get_node("Preferences").values==settings,"preferences unchanged")
	unload_current_scene()
	# Let the audio mixer release pending one-shots even with fixed simulation time.
	for n: int in 85:
		OS.delay_msec(14)
		await process_frame
	print("SAVE TEST FAILURES ",errors)
	quit(errors)


func put(path: String, data: String) -> void:
	var f: FileAccess = FileAccess.open(path,FileAccess.WRITE)
	f.store_string(data)
	f.close()


func storage() -> void:
	var s: Store = Store.new()
	s.root = "user://fixtures/"
	var d: Dictionary = a.fresh()
	for slot: String in Store.SLOTS.slice(0,3):
		check(s.write(slot,d),"create "+slot)
	for k: int in 7:
		var key: String = s.rotation()
		check(key=="autosave/"+str(k%3+1) and s.write(key,d),"rotate "+key)
	check(s.latest()=="autosave/1","latest valid")
	var path: String = s.path("manual/1")
	check(s.write("manual/1",d),"backup")
	put(path,"broken")
	check(s.read("manual/1").id==d.id and s.recovered,"corrupt primary")
	check(s.write("manual/1",d),"replace recovered save")
	s.erase("manual/1")
	check(s.read("manual/1").is_empty(),"missing")
	put(path+".tmp",JSON.stringify(d))
	check(s.read("manual/1").id==d.id and s.recovered,"interrupted first write")
	var legacy: Dictionary = d.duplicate(true)
	legacy.erase("save_id")
	legacy.version = 1
	var contents: String = JSON.stringify(legacy)
	put(path,contents)
	check(s.read("manual/1").get("version")==Store.VERSION and FileAccess.get_file_as_string(path)==contents,"migrate without rewriting source")
	put(path,'{"version":99}')
	check(s.read("manual/1").is_empty() and not s.write("manual/1",d),"unsupported protected")
	put(path,"[]")
	put(path+".tmp","{")
	check(s.read("manual/1").is_empty(),"corrupt only")
	var bad: Dictionary = d.duplicate(true)
	bad.turns = 99
	check(not s.write("manual/2",bad) and s.read("manual/2").turns==0,"invalid write preserves good data")
	s.root = path+"/"
	check(not s.write("manual/1",d),"unwritable destination")


func mount(d: Dictionary) -> void:
	a.pending = d.duplicate(true)
	change_scene_to_packed(packed)
	await scene_changed
	await frames(42)
	check(not a.restoring and a.state.has("seconds"),"world ready")
	menu = current_scene.get_node("PauseMenu")
	pages = menu.pages


func user_interface() -> void:
	await mount(a.fresh())
	menu.pause_game()
	menu._slots(true)
	pages.choose("manual/1")
	var saved: Dictionary = store.read("manual/1")
	pages.choose("manual/1")
	pages.back.call()
	check(store.read("manual/1").saved==saved.saved,"cancel overwrite")
	OS.delay_msec(210)
	pages.choose("manual/1")
	pages.body.get_child(-1).get_child(1).pressed.emit()
	check(store.read("manual/1").saved>saved.saved,"confirm overwrite")
	var remove: Button = pages.body.get_child(1).get_child(0).get_child(-1)
	remove.pressed.emit()
	pages.back.call()
	check(store.exists("manual/1"),"cancel deletion")
	pages.body.get_child(1).get_child(0).get_child(-1).pressed.emit()
	pages.body.get_child(-1).get_child(1).pressed.emit()
	check(not store.exists("manual/1"),"confirm deletion")
	menu._back()
	menu._resume()
	check(store.write("manual/1",a.capture()),"new game fixture")
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await frames(8)
	menu = current_scene.get_node("Menu")
	menu._new_game()
	check(menu.pages.visible and store.exists("manual/1"),"new game warning")
	menu.pages.back.call()
	menu._continue()
	await scene_changed
	await frames(90)
	check(a.world!=null and not paused,"continue manual")


func roundtrip(title: String) -> void:
	a.finish_save()
	var d: Dictionary = a.capture()
	var began: int = Time.get_ticks_usec()
	var success: bool = store.write("manual/3",d)
	var written: int = Time.get_ticks_usec()
	var read: Dictionary = store.read("manual/3")
	var loaded: int = Time.get_ticks_usec()
	print("TIMING ",title," write/read us ",written-began," ",loaded-written)
	check(success and not read.is_empty(),title+" stored")
	await mount(read)
	var after: Dictionary = a.capture()
	var keys: Array[String] = ["door","tool","time","inspected","turns","operated","objectives","completed","events","dialogue","first_person"]
	for key: String in keys:
		if d[key]!=after[key]:
			check(false,title+" "+key)
	check(absf(d.clean-after.clean)<0.001 and a.player.position.distance_to(Vector3(d.position[0],d.position[1],d.position[2]))<0.15,title)


func playing() -> void:
	a.starting = true
	await mount(a.fresh())
	await frames(45)
	a.finish_save()
	check(store.latest().begins_with("autosave"),"morning autosave")
	var auto: Dictionary = store.read(store.latest())
	await mount(auto)
	check(a.player.position.z>70,"load morning autosave")
	var bad: Dictionary = a.fresh()
	bad.position = [-58.64,4,75.36]
	await mount(bad)
	check(a.player.position.distance_to(a.MARKERS["Campervan"])<0.2,"blocked spawn")
	bad.position = [99999,-200,99999]
	await mount(bad)
	check(a.player.is_on_floor() and a.player.position.x<25,"out of range")
	await mount(a.fresh())
	a.door.interact("")
	check(a.blocked()!="","moving latch")
	await frames(110)
	a.tools.restore(1)
	a.player.get_node("Perspective").restore_exploration(true)
	await frames(32)
	await roundtrip("open campervan")
	check(not a.player.get_node("CameraPivot").third_person,"first person restored")
	a.door.interact("")
	await frames(110)
	await roundtrip("closed campervan")
	for key: String in ["Campsite reception","Country lane","Village pump"]:
		a.player.position = a.MARKERS[key]
		await frames(15)
		await roundtrip(key)
	a.pump.interact("")
	for n: int in 5:
		var repair: Repairable = a.pump.repair
		var step: RepairStepDefinition = repair.current_step()
		repair.advance(step.required_tool,a.pump.get_node("../Bolt"),step.action,2.0)
		await frames(46)
		await roundtrip(["half clean","clean","one turn","two turns","repaired"][n])
	a.pump.interact("")
	check(a.blocked()!="","running lever")
	await frames(345)
	await roundtrip("operated")
	for n: int in 3000:
		await physics_frame
		if a.encounter.stage==10:
			break
	check(a.encounter.stage==10,"Nigel completes")
	await frames(65)
	a.encounter.duck.interaction.interact("")
	await roundtrip("Nigel introduced")
	check(a.state.dialogue.has("nigel") and a.encounter.duck.interaction.get("_next_line")==1,"Nigel observation cursor")
	check(a.encounter.stage==10 and a.encounter.get_child_count()==2,"one companion")
	a.pump.interact("")
	await frames(350)
	check(a.encounter.stage==10 and a.encounter.get_child_count()==2,"repeat operation")
	a.player.position = a.MARKERS.Campervan
	await frames(18)
	await roundtrip("back home")
	menu.open_journal(false)
	check(pages.body.find_children("*","Button",true,false).any(func(b: Button)->bool:return b.text=="Memories"),"journal memory")
	menu.close_journal()


func launch() -> void:
	menu = current_scene.get_node("PauseMenu")
	var key: InputEventKey = InputEventKey.new()
	key.keycode = KEY_F7
	key.shift_pressed = true
	key.pressed = true
	menu._input(key)
	dev = menu.test_menu


func changed() -> void:
	await scene_changed
	await frames(85)
	launch()


func developer() -> void:
	a.finish_save()
	var before: Dictionary = {}
	for slot: String in Store.SLOTS:
		before[slot] = FileAccess.get_sha256(store.path(slot)) if store.exists(slot) else ""
	launch()
	dev.call("start",true)
	await changed()
	check(a.development and a.store!=store,"safe copy")
	dev.call("checks")
	dev.get("current_name").text = "Back at campsite"
	dev.call("create")
	check(a.store.exists("checkpoints/1"),"named checkpoint")
	for key: String in a.MARKERS:
		dev.call("teleport",key)
		await changed()
		check(a.player.position.distance_to(a.MARKERS[key])<0.2 and a.player.is_on_floor(),key)
	for n: int in [1,2,3,0,-1]:
		dev.call("lighting",n)
		await frames(6)
		check(current_scene.get_node("WorldEnvironment").current_profile==maxi(n,0),"lighting "+str(n))
		launch()
	for which: String in ["inventory","campervan","nigel","pump","adventure"]:
		dev.call("reset",which)
		await changed()
		match which:
			"inventory":check(not a.tools.equipped,"reset inventory")
			"campervan":check(not a.door.opened,"reset door")
			"nigel":check(not a.encounter.duck and not a.pump.has_operated and a.pump.repair.step_index==2,"reset Nigel")
			"pump":check(not a.pump.repair.inspected,"reset pump")
			"adventure":check(a.player.position.z>70 and a.store.exists("checkpoints/1"),"chapter reset with checkpoint")
	dev.call("restore","checkpoints/1")
	await changed()
	check(a.encounter.stage==10,"checkpoint restore")
	dev.call("remove","checkpoints/1")
	check(not a.store.exists("checkpoints/1"),"checkpoint delete")
	dev.call("end_test")
	await scene_changed
	await frames(85)
	check(not a.development and a.encounter.stage==10,"return to original")
	launch()
	dev.call("start",false)
	await changed()
	check(a.development and a.encounter.stage==0 and a.player.position.z>70,"fresh test skips intro")
	dev.call("confirm_reset","Restart chapter?")
	menu.pages.body.get_child(-1).get_child(1).pressed.emit()
	await changed()
	check(a.player.position.z>70 and a.state.time==0,"confirmed restart")
	dev.call("end_test")
	await scene_changed
	await frames(85)
	for slot: String in Store.SLOTS:
		check((FileAccess.get_sha256(store.path(slot)) if store.exists(slot) else "")==before[slot],"protected "+slot)
