extends "res://tests/saves/save_regression.gd"

const Plot = preload("res://scenes/world/muddlecombe/holiday/plot.gd")
var camp: Node


func reload_site(label: String) -> void:
	a.finish_save()
	var data: Dictionary = a.capture()
	check(store.write("manual/1",data),"write "+label)
	await mount(store.read("manual/1"))
	camp = current_scene.get_node("FirstMorning/Holiday")
	var matches: bool = camp.h.gear.size()==data.holiday.gear.size()
	for key: String in data.holiday.gear:
		var before: Array = data.holiday.gear[key]
		var after: Array = camp.h.gear.get(key,[])
		matches = matches and after.size()==3 and Plot.point(before).is_equal_approx(Plot.point(after)) and is_equal_approx(before[2],after[2])
	check(matches and camp.h.tent==data.holiday.tent,label)


func run() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("/dlh-save-fixture-") or not OS.has_feature("editor"):
		quit(2)
		return
	a = root.get_node("Adventure")
	store = a.store
	packed = load(a.WORLD)
	dev = load("res://development/test_adventure.gd").new()
	check(Plot.problem("table",[-5,5.6,0],{}).contains("hedge"),"curved corner clearance")
	await mount(dev.call("day_state",15))
	camp = current_scene.get_node("FirstMorning/Holiday")
	await reload_site("registration")
	check(camp.entrance.opened and not camp.village.opened,"access")
	camp.village.use_gate()
	check(not camp.village.opened,"Day One")
	a.player.position = Vector3(-57.2,4,76.8)
	camp.discover()
	await frames(30)
	var targets: Dictionary = {"chair":[4.3,1.48,2.81],"table":[4.5,4.38,.44],"tent":[-4,2.3,PI/2]}
	for key: String in ["chair","table","tent"]:
		var move: Node = camp.pitch.placement
		move.start(key)
		move.row = [1.36,-2.64,0]
		move.confirm()
		check(not camp.h.gear.has(key),"van blocked "+key)
		move.row = [5.99,6.4,PI/4]
		move.confirm()
		check(not camp.h.gear.has(key),"corners blocked "+key)
		move.row = targets[key]
		move.confirm()
		check(camp.h.gear.has(key) and move.active=="","place "+key)
		await reload_site(key)
		if key!="tent":
			camp.pitch.place(key)
	check(not Plot.problem("table",targets.chair,camp.h.gear).is_empty(),"chair access reserved")
	camp.pitch.assemble()
	camp.pitch.assemble()
	await reload_site("partial tent")
	var placement: Node = camp.pitch.placement
	placement.start("tent")
	placement.row = [-4,2.,PI/2]
	placement.cancel()
	check(is_equal_approx(camp.h.gear.tent[1],2.3),"cancel move")
	placement.start("tent")
	placement.row = [-4,2.,PI/2]
	placement.confirm()
	check(camp.h.tent==2 and camp.h.gear.tent[1]==2,"move without rebuilding")
	await reload_site("moved")
	camp.pitch.unpack()
	camp.pitch.automatic()
	check(camp.h.tent==5 and camp.h.gear.tent[1]==2 and camp.h.tea==0,"automatic preserves placements")
	var old: Dictionary = a.capture()
	old.version = 4
	old.holiday.erase("gear")
	old.holiday.erase("village_open")
	put(store.path("manual/1"),JSON.stringify(old))
	await mount(store.read("manual/1"))
	camp = current_scene.get_node("FirstMorning/Holiday")
	check(camp.h.gear.size()==3 and camp.h.tent==5,"3.4 equipment restored")
	var invalid: Dictionary = a.capture()
	invalid.holiday.gear.tent = [900,900,0]
	await mount(invalid)
	camp = current_scene.get_node("FirstMorning/Holiday")
	check(Plot.problem("tent",camp.h.gear.tent,camp.h.gear)=="","invalid position repaired")
	await mount(dev.call("day_state",13))
	camp = current_scene.get_node("FirstMorning/Holiday")
	camp.village.use_gate()
	await frames(110)
	await reload_site("village access")
	check(camp.village.opened and camp.village.barrier.collision_layer==0,"gate remains open")
	unload_current_scene()
	await frames(20)
	print("CAMPSITE FAILURES ",errors)
	quit(int(errors>0))
