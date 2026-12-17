extends Node

# Automated integration check: launch pump_encounter_regression.tscn with
# --headless and an absolute --path from outside the project directory.
const Encounter = preload("res://scenes/wildlife/duck_encounter.gd")
const Pump = preload("res://scenes/world/landmarks/pump_operation.gd")


func _ready() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		get_tree().quit(1)
		assert(condition, message)


func _run() -> void:
	print("CHECK: boot")
	reparent(get_tree().root)
	get_tree().change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene") as String)
	await get_tree().scene_changed
	await get_tree().process_frame
	print("CHECK: menu Play")
	get_tree().current_scene.get_node("Menu").call("_play")
	await get_tree().scene_changed
	await get_tree().create_timer(1.0).timeout
	print("CHECK: gameplay loaded")
	var main: Node = get_tree().current_scene
	var pump: Pump = main.get_node("Village/VillagePump/Interactable") as Pump
	var encounter: Encounter = main.get_node("DuckEncounter") as Encounter
	_check(pump.first_operated.is_connected(encounter.on_first_operation), "Pump must start Nigel's encounter")
	_check(pump.observation_requested.is_connected(encounter.hud.show_observation), "Pump must deliver its observation")
	_check(encounter.duck == null, "Nigel must not arrive before the pump test")
	pump.repair.inspect()
	var clean: RepairStepDefinition = pump.repair.current_step()
	pump.repair.advance(clean.required_tool, null, clean.action, clean.duration)
	var tighten: RepairStepDefinition = pump.repair.current_step()
	var bolt: Node = pump.get_parent().get_node("Bolt")
	for turn: int in range(tighten.action_count):
		pump.repair.advance(tighten.required_tool, bolt, tighten.action, 0.0)
	_check(pump.repair.current_step() == null, "Repair must complete")
	_check(encounter.stage == Encounter.Stage.WAITING, "Repair alone must not summon Nigel")
	print("CHECK: operating pump")
	pump.interact("")
	await get_tree().create_timer(pump.duration + 0.1).timeout
	_check(pump.has_operated, "Pump operation must finish")
	_check(encounter.stage == Encounter.Stage.DELAY, "First operation must queue Nigel")
	_check(encounter.hud.is_speaking(), "Dave's observation must precede Nigel")
	await get_tree().create_timer(8.0).timeout
	_check(is_instance_valid(encounter.duck), "Nigel must spawn after the observation")
	var original: Nigel = encounter.duck
	await get_tree().create_timer(25.0).timeout
	_check(encounter.stage == Encounter.Stage.BESIDE, "Nigel must reach the basin even while Dave is away")
	print("CHECK: operating pump")
	pump.interact("")
	await get_tree().create_timer(pump.duration + 0.1).timeout
	_check(encounter.duck == original, "Repeat operation must not replace Nigel")
	_check(encounter.stage == Encounter.Stage.BESIDE, "Repeat operation must not restart the encounter")
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")
	await get_tree().scene_changed
	encounter = get_tree().current_scene.get_node("DuckEncounter") as Encounter
	_check(encounter.stage == Encounter.Stage.WAITING and encounter.duck == null, "Fresh sessions must reset Nigel")
	print("PASS: menu Play, repair, pump observation, Nigel arrival/route, repeat use and fresh session")
	get_tree().quit()
