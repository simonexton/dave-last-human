extends Node

signal changed
signal camera_distance_previewed(metres: float)
signal night_mode_previewed(enabled: bool)
signal time_of_day_previewed(profile: int)

enum TimeOfDay { MORNING, AFTERNOON, SUNSET, NIGHT }
const ShadowSettings = preload("res://scenes/world/shadow_settings.gd")
const TIMES: Array[String] = ["Morning", "Afternoon", "Sunset", "Night"]

const PATH: String = "user://settings.cfg"
const BUSES: Array[StringName] = [&"Master", &"SFX", &"Ambience", &"UI"]
const DEFAULTS: Dictionary[String, int] = {
	"Master": 100, "SFX": 100, "Ambience": 100, "UI": 100,
	"fullscreen": 0, "vsync": 1, "hud": 100, "time_of_day": TimeOfDay.MORNING,
	"graphics_quality": ShadowSettings.Quality.MEDIUM,
	"sensitivity": 100, "camera_distance": 35, "invert": 0, "hints": 1,
	"reduced": 0, "size": 1, "subtitles": 1
}
const FONT_SIZES: Array[int] = [19, 23, 27]

var values: Dictionary[String, int] = DEFAULTS.duplicate()
var shadows: ShadowSettings = ShadowSettings.new()
var _camera_save: Timer = Timer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_camera_save.one_shot = true
	_camera_save.timeout.connect(_save_shortcut)
	add_child(_camera_save)
	values = read_config(PATH)
	_apply()


func bounds(key: String) -> Vector2i:
	match key:
		"Master", "SFX", "Ambience", "UI": return Vector2i(0, 100)
		"hud": return Vector2i(75, 150)
		"sensitivity": return Vector2i(10, 300)
		"camera_distance": return Vector2i(25, 55) # Decimetres
		"size": return Vector2i(0, 2)
		"time_of_day": return Vector2i(0, TIMES.size() - 1)
		"graphics_quality": return Vector2i(0, ShadowSettings.LABELS.size() - 1)
		_: return Vector2i(0, 1)


func read_config(path: String) -> Dictionary[String, int]:
	var loaded: Dictionary[String, int] = DEFAULTS.duplicate()
	var config: ConfigFile = ConfigFile.new()
	if not FileAccess.file_exists(path) or config.load(path) != OK:
		return loaded
	if not config.has_section_key("preferences", "time_of_day"):
		var legacy: Variant = config.get_value("preferences", "night_mode", 0)
		if (legacy is int or legacy is bool) and bool(legacy):
			loaded["time_of_day"] = TimeOfDay.NIGHT
	for key: String in loaded:
		var raw: Variant = config.get_value("preferences", key, loaded[key])
		var limits: Vector2i = bounds(key)
		if raw is int:
			loaded[key] = clampi(int(raw), limits.x, limits.y)
	return loaded


func _save(draft: Dictionary[String, int]) -> bool:
	var config: ConfigFile = ConfigFile.new()
	for key: String in DEFAULTS:
		config.set_value("preferences", key, draft[key])
	return config.save(PATH) == OK


func commit(draft: Dictionary[String, int]) -> bool:
	if not _save(draft):
		return false
	_camera_save.stop()
	values = draft.duplicate()
	_apply()
	return true


func _apply() -> void:
	shadows.apply(values["graphics_quality"])
	preview_audio(values)
	preview_camera(values["camera_distance"])
	preview_time(values["time_of_day"])
	if DisplayServer.get_name() != "headless":
		var fullscreen: bool = DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
		if fullscreen != bool(values["fullscreen"]):
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if values["fullscreen"] else DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if values["vsync"] else DisplayServer.VSYNC_DISABLED)
	changed.emit()


func preview_time(profile: int) -> void:
	time_of_day_previewed.emit(profile)
	night_mode_previewed.emit(profile == TimeOfDay.NIGHT)


func preview_camera(decimetres: int) -> void:
	camera_distance_previewed.emit(decimetres * 0.1)


func adjust_camera(step: int) -> void:
	var limits: Vector2i = bounds("camera_distance")
	var next: int = clampi(values["camera_distance"] + step, limits.x, limits.y)
	if next != values["camera_distance"]:
		values["camera_distance"] = next
		preview_camera(next)
		# Coalesce held keys without reapplying display and audio settings.
		_camera_save.start(0.4)


func _save_shortcut() -> void:
	if not _save(values):
		push_warning("Could not save camera distance.")


func _exit_tree() -> void:
	if not _camera_save.is_stopped():
		_save_shortcut()


func preview_audio(levels: Dictionary[String, int]) -> void:
	for bus: StringName in BUSES:
		var index: int = AudioServer.get_bus_index(bus)
		var level: int = levels[String(bus)]
		AudioServer.set_bus_mute(index, level == 0)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.01, level * 0.01)))
