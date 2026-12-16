extends CanvasLayer

signal quit_requested

const MENU: String = "res://scenes/ui/main_menu/main_menu.tscn"
const GAME: String = "res://scenes/main/main.tscn"

@export_range(0.3, 2.0, 0.05) var duration: float = 1.05
var busy: bool = false
var _cover: ColorRect = ColorRect.new()


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	add_child(_cover)
	_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cover.color = Color.BLACK
	_cover.hide()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not busy:
		quit_requested.emit()


func _input(_event: InputEvent) -> void:
	if busy:
		get_viewport().set_input_as_handled()


func switch_to(path: String, content: Control) -> void:
	if busy:
		return
	busy = true
	var seconds: float = 0.25 if Preferences.values["reduced"] else duration
	_cover.modulate.a = 0
	_cover.show()
	var out: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	out.tween_property(content, "modulate:a", 0.0, seconds * 0.22)
	out.tween_property(_cover, "modulate:a", 1.0, seconds * 0.38)
	await out.finished
	var tree: SceneTree = get_tree()
	if path.is_empty():
		tree.unload_current_scene()
		await tree.create_timer(0.12).timeout
		tree.quit()
		return
	if tree.change_scene_to_file(path) == OK:
		tree.paused = false
		await tree.scene_changed
	else:
		content.modulate.a = 1.0
	var fade_in: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	fade_in.tween_property(_cover, "modulate:a", 0.0, seconds * 0.4)
	await fade_in.finished
	_cover.hide()
	busy = false
