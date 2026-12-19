class_name PerformanceOverlay
extends PanelContainer

const INTERVAL_US: int = 500000
const TOGGLE: StringName = &"debug_performance"
const DETAIL: StringName = &"debug_performance_detail"
const SHADOWS: StringName = &"debug_cycle_shadows"
const ShadowSettings = preload("res://scenes/world/shadow_settings.gd")

var _lighting: EnvironmentLighting
var _shadows: ShadowSettings
var _measuring: bool = false

var _fps: Label = Label.new()
var _stats: Label = Label.new()
var _detailed: bool = false
var _last: int = 0
var _elapsed: int = 0
var _peak: int = 0
var _frames: int = 0
var _average_ms: float = 0.0
var _peak_ms: float = 0.0


func _ready() -> void:
	name = "PerformanceOverlay"
	hide()
	set_process(false)
	_bind(TOGGLE, KEY_F3)
	_bind(DETAIL, KEY_F4)
	_lighting = get_tree().get_first_node_in_group(EnvironmentLighting.GROUP) as EnvironmentLighting
	if OS.has_feature("editor") and _lighting and _lighting.sun:
		_bind(SHADOWS, KEY_J)
		_shadows = ShadowSettings.new(_lighting.sun)
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	position = Vector2(12, 12)
	var background: StyleBoxFlat = StyleBoxFlat.new()
	background.bg_color = Color(0.02, 0.035, 0.045, 0.82)
	background.set_content_margin_all(10)
	background.set_corner_radius_all(5)
	add_theme_stylebox_override("panel", background)
	var rows: VBoxContainer = VBoxContainer.new()
	add_child(rows)
	for label: Label in [_fps, _stats]:
		rows.add_child(label)
		label.add_theme_font_size_override("font_size", 14)
		label.add_theme_constant_override("line_spacing", 2)
	minimum_size_changed.connect(reset_size, CONNECT_DEFERRED)
	visibility_changed.connect(_reset_window)


func _bind(action: StringName, code: Key) -> void:
	if InputMap.has_action(action):
		return
	var key: InputEventKey = InputEventKey.new()
	key.keycode = code
	InputMap.add_action(action)
	InputMap.action_add_event(action, key)


func place_beside(help: Control) -> void:
	position.x = 12.0 + (help.get_global_rect().end.x if help.visible else 0.0)


func _unhandled_key_input(event: InputEvent) -> void:
	if _shadows and event.is_action_pressed(SHADOWS) and not get_tree().paused:
		(get_parent() as InspectionHud).show_notice("Shadows  ·  " + _shadows.cycle())
		if is_visible_in_tree():
			_reset_window()
	elif event.is_action_pressed(TOGGLE):
		visible = not visible
	elif event.is_action_pressed(DETAIL):
		_detailed = not _detailed
		_update_measurement()
		if is_visible_in_tree():
			_refresh()
	else:
		return
	get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if _shadows:
		_shadows.apply(ShadowSettings.Mode.ORIGINAL)
	if _measuring:
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), false)


func _update_measurement() -> void:
	var enabled: bool = _detailed and is_visible_in_tree() and DisplayServer.get_name() != "headless"
	if enabled != _measuring:
		_measuring = enabled
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), enabled)


func _reset_window() -> void:
	_update_measurement()
	set_process(is_visible_in_tree())
	_last = Time.get_ticks_usec()
	_elapsed = 0
	_peak = 0
	_frames = 0
	_average_ms = 0.0
	_peak_ms = 0.0
	if is_visible_in_tree():
		_refresh()


func _process(_delta: float) -> void:
	# Real intervals include stalls that Godot may clamp in the simulation delta.
	var now: int = Time.get_ticks_usec()
	var interval: int = now - _last
	_last = now
	_elapsed += interval
	_peak = maxi(_peak, interval)
	_frames += 1
	if _elapsed >= INTERVAL_US:
		_average_ms = _elapsed / (1000.0 * _frames)
		_peak_ms = _peak / 1000.0
		_refresh()
		_elapsed = 0
		_peak = 0
		_frames = 0


func _refresh() -> void:
	var fps: int = roundi(Performance.get_monitor(Performance.TIME_FPS))
	_fps.text = "%d FPS" % fps if fps > 0 else "N/A FPS"
	_fps.modulate = Color.WHITE
	if fps >= 60:
		_fps.modulate = Color("71ec92")
	elif fps >= 45:
		_fps.modulate = Color("ffdb64")
	elif fps >= 30:
		_fps.modulate = Color("ff994d")
	elif fps > 0:
		_fps.modulate = Color("ff6969")
	var average: String = "%.2f ms" % _average_ms if _average_ms > 0 else "N/A"
	if not _detailed:
		_stats.text = average
		return
	var peak: String = "%.2f ms" % _peak_ms if _peak_ms > 0 else "N/A"
	var method: String = RenderingServer.get_current_rendering_method()
	# Canvas-items stretch uses window pixels. The logical canvas may differ.
	var size_3d: Vector2i = Vector2i(Vector2(get_window().size) * get_viewport().scaling_3d_scale)
	var display: bool = DisplayServer.get_name() != "headless"
	var sync: String = "N/A"
	if display:
		match DisplayServer.window_get_vsync_mode():
			DisplayServer.VSYNC_DISABLED: sync = "Off"
			DisplayServer.VSYNC_ENABLED: sync = "On"
			DisplayServer.VSYNC_ADAPTIVE: sync = "Adaptive"
			DisplayServer.VSYNC_MAILBOX: sync = "Mailbox"
	var gpu: float = RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()) if _measuring else 0.0
	var profile: String = Preferences.TIMES[_lighting.current_profile] if _lighting and _lighting.current_profile >= 0 else "N/A"
	_stats.text = "\n".join([
		"Shadows  " + (ShadowSettings.LABELS[_shadows.mode] if _shadows else "Original"),
		"Lighting  " + profile,
		"GPU  " + ("%.2f ms" % gpu if gpu > 0.0 and is_finite(gpu) else "N/A"),
		"Average  " + average, "Recent max  " + peak,
		"Draw calls  " + _monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"Primitives  " + _monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"Objects  " + _monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"Textures  " + _monitor(Performance.RENDER_TEXTURE_MEM_USED, true),
		"Video memory  " + _monitor(Performance.RENDER_VIDEO_MEM_USED, true),
		"Renderer  " + (method if display and not method.is_empty() else "N/A"),
		"Resolution  " + ("%d × %d" % [size_3d.x, size_3d.y] if display and size_3d.x > 0 else "N/A"),
		"VSync  " + sync,
	])


func _monitor(metric: Performance.Monitor, memory: bool = false) -> String:
	var value: float = Performance.get_monitor(metric)
	if value <= 0.0:
		return "N/A"
	return "%.1f MiB" % (value / 1048576.0) if memory else str(int(value))
