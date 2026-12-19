extends SceneTree
## Standalone editor benchmark. Launch with --script res://tests/performance/shadow_route.gd.
## Optional user arguments after -- are profile (0–3), passes and an external CSV path.
const Settings = preload("res://scenes/world/shadow_settings.gd")
const ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_forward", &"move_back"]
const START: Vector3 = Vector3(0, 0.01, 32)
const MEADOW: Vector3 = Vector3(9, 0.01, 31)
const STEP_LIMIT: int = 420

var _body: CharacterBody3D
var _pivot: Node3D
var _view: RID
var _frames: Array[float] = []
var _samples: PackedStringArray = []
var _out: FileAccess
var _segment: String
var _last_us: int
var _failed: bool
var _compilers: Array[int] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if not OS.has_feature("editor") or DisplayServer.get_name() == "headless":
		quit(1)
		return
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var profile: int = clampi(args[0].to_int(), 0, 3) if args.size() else 2
	var passes: int = maxi(1, args[1].to_int()) if args.size() > 1 else 1
	if args.size() > 2:
		_out = FileAccess.open(args[2], FileAccess.WRITE)
		if not _out:
			quit(1)
			return
		_out.store_line("profile,pass,mode,segment,ms,gpu_ms,draws,primitives,video_bytes,pipelines")
	for key: String in ClassDB.class_get_integer_constant_list("RenderingServer"):
		if key.begins_with("RENDERING_INFO_PIPELINE_COMPILATIONS_"):
			_compilers.append(ClassDB.class_get_integer_constant("RenderingServer", key))
	change_scene_to_file("res://scenes/ui/main_menu/main_menu.tscn")
	await create_timer(1.6).timeout
	current_scene.get_node("Menu").call("_play")
	await create_timer(4.0).timeout
	_body = current_scene.get_node("Player") as CharacterBody3D
	_pivot = _body.get_node("CameraPivot") as Node3D
	_body.set_process_unhandled_input(false)
	_pivot.set_process_unhandled_input(false)
	var lighting: WorldEnvironment = current_scene.get_node("WorldEnvironment") as WorldEnvironment
	var preferences: Node = root.get_node("Preferences")
	var shadows: Settings = preferences.get("shadows")
	var saved: int = shadows.quality
	preferences.call("preview_time", profile)
	preferences.call("preview_camera", 45)
	_view = root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_view, true)
	var sync: DisplayServer.VSyncMode = DisplayServer.window_get_vsync_mode()
	var limit: int = Engine.max_fps
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	print("Route ", root.size, " profile ", profile, " pipeline counters ", _compilers)
	await create_timer(float(lighting.get("transition_seconds")) + 0.5).timeout
	for lap: int in passes:
		for index: int in Settings.LABELS.size():
			var mode: int = index if lap % 2 == 0 else Settings.LABELS.size() - 1 - index
			# Preserve the historical CSV order from Original through Performance.
			var quality: int = Settings.Quality.ULTRA - mode
			shadows.apply(quality)
			_frames.clear()
			_samples.clear()
			await _place(START, 0.0)
			await _walk("Lane", Vector2(1.4, 27), -1.25, -0.21)
			await _walk("Wall", Vector2(3, 19), 0.12, -0.14)
			await _walk("Trees", Vector2(2, 9), -0.24, 0.10)
			# Follow the bend around Wall13 before turning under OakApproach.
			await _walk("Bend", Vector2(-1.35, 5.28), 0.48, -0.12)
			await _walk("Bend", Vector2(-0.98, 3.48), -0.45, -0.05)
			await _walk("Canopy", Vector2(1.12, 1.8), -1.5, 0.08)
			await _walk("Pump", Vector2(0, -3.5), 0.0, -0.22)
			_segment = "Orbit"
			_steer(Vector2.ZERO)
			for tick: int in 180:
				await physics_frame
				_body.rotation.y = TAU * (tick + 1) / 180.0
			_stop()
			await _place(MEADOW, -1.25)
			await _walk("Meadow", Vector2(16, 28), -1.35, -0.12)
			_stop()
			if _out:
				for row: String in _samples:
					_out.store_line("%d,%d,%d,%s" % [profile, lap, mode, row])
				_out.flush()
			_frames.sort()
			print(Settings.LABELS[quality], " n=", _frames.size(), " ms p50/p95/p99 ",
					_percentile(0.5), " ", _percentile(0.95), " ", _percentile(0.99))
			if _failed:
				break
		if _failed:
			break
	shadows.apply(saved)
	RenderingServer.viewport_set_measure_render_time(_view, false)
	DisplayServer.window_set_vsync_mode(sync)
	Engine.max_fps = limit
	quit(1 if _failed else 0)


func _place(start: Vector3, yaw: float) -> void:
	_body.velocity = Vector3.ZERO
	_body.global_position = start
	_body.rotation.y = yaw
	_pivot.rotation.x = -0.24
	_body.reset_physics_interpolation()
	await create_timer(1.5).timeout
	_last_us = Time.get_ticks_usec()
	process_frame.connect(_record)


func _stop() -> void:
	_steer(Vector2.ZERO)
	process_frame.disconnect(_record)


func _walk(label: String, goal: Vector2, yaw: float, pitch: float) -> void:
	_segment = label
	var initial: Vector2 = _position()
	var distance: float = initial.distance_to(goal)
	var from_yaw: float = _body.rotation.y
	var from_pitch: float = _pivot.rotation.x
	for tick: int in STEP_LIMIT:
		await physics_frame
		var offset: Vector2 = goal - _position()
		if offset.length() < 0.12:
			print(label, " ", tick, " ", _position())
			return
		var progress: float = smoothstep(0.0, 0.9, 1.0 - offset.length() / distance)
		_body.rotation.y = lerp_angle(from_yaw, yaw, progress)
		_pivot.rotation.x = lerpf(from_pitch, pitch, progress)
		_steer(offset.normalized().rotated(_body.rotation.y))
	push_error("Route blocked at %s %s" % [label, _position()])
	_failed = true


func _position() -> Vector2:
	return Vector2(_body.global_position.x, _body.global_position.z)


func _steer(axis: Vector2) -> void:
	var values: Array[float] = [-axis.x, axis.x, -axis.y, axis.y]
	for i: int in ACTIONS.size():
		if values[i] > 0.0:
			Input.action_press(ACTIONS[i], values[i])
		else:
			Input.action_release(ACTIONS[i])


func _percentile(q: float) -> float:
	return _frames[ceili(q * _frames.size()) - 1]


func _record() -> void:
	var now: int = Time.get_ticks_usec()
	var ms: float = (now - _last_us) * 0.001
	_last_us = now
	_frames.append(ms)
	if _out:
		var pipelines: int = 0
		for counter: int in _compilers:
			pipelines += RenderingServer.get_rendering_info(counter as RenderingServer.RenderingInfo)
		_samples.append("%s,%.3f,%.3f,%d,%d,%d,%d" % [_segment, ms,
				RenderingServer.viewport_get_measured_render_time_gpu(_view),
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED), pipelines])
