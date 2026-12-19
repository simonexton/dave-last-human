extends "res://tests/saves/save_regression.gd"

## Editor only. This uses the same disposable-profile guard as the save suite.
func run() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("/dlh-save-fixture-") or not OS.has_feature("editor"):
		quit(2)
		return
	a = root.get_node("Adventure")
	store = a.store
	packed = load(a.WORLD)
	var maker: RefCounted = load("res://development/test_adventure.gd").new()
	for n: int in range(1,15):
		check(store.valid(maker.call("day_state",n)),"state %d" % n)
	var old: Dictionary = maker.call("preset",16)
	old.version = 3
	old.erase("holiday")
	check(store.write("manual/1",a.fresh()),"prepare slot")
	put(store.path("manual/1"),JSON.stringify(old))
	var migrated: Dictionary = store.read("manual/1")
	check(migrated.holiday.day==2 and migrated.morning.kettle==4 and migrated.operated,"legacy completion")
	var pref: Node = root.get_node("Preferences")
	pref.values.reduced = true
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file(a.OPENING)
	await scene_changed
	await frames(90)
	current_scene.held = .99
	var press: InputEventKey = InputEventKey.new()
	press.keycode = KEY_SPACE
	press.pressed = true
	Input.parse_input_event(press)
	await frames(8)
	press.pressed = false
	Input.parse_input_event(press)
	await scene_changed
	await frames(110)
	check(a.state.holiday.day==1 and not a.state.holiday.signed and not a.pump.enabled,"skip to reception")
	await mount(maker.call("day_state",4))
	var camp: Node = current_scene.get_node("FirstMorning/Holiday")
	a.player.position = Vector3(-59,4,78.7)
	camp.pitch.place("table")
	camp.pitch.assemble()
	camp.pitch.assemble()
	a.player.position = Vector3(-57.2,4,76.8)
	await frames(45)
	check(store.write("manual/2",a.capture()),"save partial setup")
	await mount(store.read("manual/2"))
	camp = current_scene.get_node("FirstMorning/Holiday")
	check(camp.h.tent==2 and camp.h.table and not camp.h.chair,"recover and resume")
	camp.pitch.place("chair")
	for i: int in 3:
		camp.pitch.assemble()
	await frames(40)
	camp.first_tea()
	await camp.fill()
	camp.first_tea()
	await frames(680)
	check(camp.h.tea==3 and camp.game.m.kettle==0 and not camp.h.bolt,"tea without neighbours or repair")
	camp.bedtime()
	check(paused,"confirm bedtime")
	menu.close_journal()
	check(not paused and not camp.game.busy,"decline")
	camp.bedtime()
	camp.sleep()
	await frames(130)
	var night: Node = camp.get_node("Night")
	menu.pause_game()
	var frozen: float = night.time
	await frames(25)
	check(night.time==frozen,"pause night")
	menu._resume()
	night.hold = .99
	press.pressed = true
	Input.parse_input_event(press)
	await frames(10)
	press.pressed = false
	Input.parse_input_event(press)
	await scene_changed
	await frames(460)
	a.finish_save()
	camp = current_scene.get_node("FirstMorning/Holiday")
	check(camp.people.is_empty() and a.pump.enabled and camp.h.day==2,"night skip removes residents")
	check(store.read(store.latest()).holiday.day==2,"morning autosave")
	var before: bool = false
	for slot: String in Store.SLOTS:
		if slot.begins_with("autosave") and store.exists(slot):
			var saved: Dictionary = store.read(slot)
			if saved.holiday.day==1 and saved.holiday.tea==3:
				before = true
	check(before,"bedtime recovery")
	launch()
	dev.call("start",true)
	await changed()
	for n: int in [1,3,4,7,8,10,11,12,13,14]:
		dev.call("visit",n)
		await changed()
		var active: Node = current_scene.get_node("FirstMorning/Holiday")
		check(active.people.size()==(0 if n>=12 else 3) and current_scene.find_children("Campervan","",true,false).size()==1,"unique residents and van %d" % n)
	check(store.read(store.latest()).holiday.day==2,"normal save preserved")
	unload_current_scene()
	await frames(80)
	print("PROLOGUE FAILURES ",errors)
	quit(int(errors>0))
