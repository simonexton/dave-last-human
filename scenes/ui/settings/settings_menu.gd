class_name SettingsMenu
extends PanelContainer

signal closed
signal clicked

const NOTE: String = "Turning subtitles off hides idle chatter. Story and inspection dialogue stays visible."
const SIZES: Array[String] = ["Small", "Medium", "Large"]

@onready var left: VBoxContainer = $Stack/Scroll/Columns/Left
@onready var right: VBoxContainer = $Stack/Scroll/Columns/Right
@onready var actions: HBoxContainer = $Stack/Actions
var draft: Dictionary[String, int] = {}
var fields: Dictionary[String, Control] = {}
var _preview_end: Timer = Timer.new()
var _dragging: bool = false
var _can_preview: bool = false


func _ready() -> void:
	_section(left, "Audio")
	_field(left, "Master", "Master volume")
	_field(left, "SFX", "Sound effects")
	_field(left, "Ambience", "Ambience")
	_field(left, "UI", "Interface")
	_section(left, "Display")
	_field(left, "fullscreen", "Fullscreen")
	_field(left, "vsync", "VSync")
	_field(left, "graphics_quality", "Graphics Quality")
	left.add_child(_label("Adjusts shadow quality only.", 14))
	_field(left, "time_of_day", "Time of Day")
	_field(left, "hud", "HUD scale")
	_section(right, "Controls")
	_field(right, "sensitivity", "Mouse sensitivity")
	_field(right, "camera_distance", "Camera distance")
	_field(right, "invert", "Invert vertical camera")
	_field(right, "hints", "Show control hints")
	_section(right, "Accessibility")
	_field(right, "reduced", "Reduced motion")
	_field(right, "size", "Subtitle size")
	_field(right, "subtitles", "Always show subtitles")
	actions.add_child(DaveButton.make("Restore Defaults", &"Choice", Vector2(172, 42), restore))
	actions.add_child(DaveButton.make("Cancel", &"Choice", Vector2(124, 42), cancel))
	actions.add_child(DaveButton.make("Apply", &"Pine", Vector2(140, 42), apply))
	var distance: HSlider = fields["camera_distance"] as HSlider
	distance.drag_started.connect(_begin_drag)
	distance.drag_ended.connect(_end_drag)
	_preview_end.one_shot = true
	_preview_end.timeout.connect(_preview.bind(false))
	add_child(_preview_end)
	hidden.connect(_preview.bind(false))


func _label(title: String, point_size: int = 15) -> Label:
	var item: Label = Label.new()
	item.text = title
	item.add_theme_font_size_override("font_size", point_size)
	item.add_theme_color_override("font_color", Color("392f29"))
	return item


func _section(column: VBoxContainer, title: String) -> void:
	var header: Label = _label(title, 19)
	header.add_theme_color_override("font_color", Color("245752"))
	column.add_child(header)


func _field(column: VBoxContainer, key: String, title: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	column.add_child(row)
	if key == "camera_distance":
		# Keep the slider legible when the paper fades for a paused preview.
		row.draw.connect(func() -> void:
			row.draw_rect(Rect2(Vector2.ZERO, row.size), Color("fff8e9")))
	row.custom_minimum_size.y = 30
	var caption: Label = _label(title)
	caption.size_flags_horizontal = SIZE_EXPAND_FILL
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(caption)
	var limits: Vector2i = Preferences.bounds(key)
	if limits.y > 2 and key not in ["time_of_day", "graphics_quality"]:
		var slider: HSlider = HSlider.new()
		slider.min_value = limits.x
		slider.max_value = limits.y
		slider.step = 1.0
		slider.custom_minimum_size.x = 114
		slider.scrollable = false
		row.add_child(slider)
		var value: Label = _label("")
		value.name = "Value"
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.custom_minimum_size.x = 48
		row.add_child(value)
		slider.value_changed.connect(_slide.bind(key))
		fields[key] = slider
	else:
		var choice: DaveButton = DaveButton.make("", &"Choice", Vector2(105, 30), _cycle.bind(key))
		row.add_child(choice)
		fields[key] = choice


# Story lighting can differ from the player's saved display preference.
var _opening_time: int
var _edited_time: bool


func open(can_preview: bool = false) -> void:
	_can_preview = can_preview
	show()
	var source: Dictionary[String,int] = Preferences.values.duplicate()
	if Adventure.world:
		source["time_of_day"] = Adventure.world.get_node("WorldEnvironment").current_profile
	_opening_time = source["time_of_day"]
	_edited_time = false
	_populate(source)
	$Stack/Scroll.scroll_vertical = 0
	fields["Master"].grab_focus()


func _populate(source: Dictionary[String, int]) -> void:
	draft = source.duplicate()
	$Stack/Footnote.text = NOTE
	for key: String in fields:
		_refresh(key)
	Preferences.preview_audio(draft)
	Preferences.preview_camera(draft["camera_distance"])
	Preferences.preview_time(draft["time_of_day"])
	Preferences.shadows.apply(draft["graphics_quality"])


func _refresh(key: String) -> void:
	var field: Control = fields[key]
	if field is HSlider:
		var slider: HSlider = field as HSlider
		slider.set_value_no_signal(draft[key])
		var readout: Label = slider.get_node("../Value")
		readout.text = "%.1f m" % (draft[key] * 0.1) if key == "camera_distance" else "%d%%" % draft[key]
	else:
		var button: Button = field as Button
		match key:
			"time_of_day": button.text = Preferences.TIMES[draft[key]]
			"graphics_quality": button.text = Preferences.ShadowSettings.LABELS[draft[key]]
			"size": button.text = SIZES[draft[key]]
			_: button.text = "On" if draft[key] else "Off"
		button.theme_type_variation = &"Pine" if draft[key] or Preferences.bounds(key).y > 1 else &"Choice"


func _slide(value: float, key: String) -> void:
	draft[key] = roundi(value)
	_refresh(key)
	if StringName(key) in Preferences.BUSES:
		Preferences.preview_audio(draft)
	elif key == "camera_distance":
		Preferences.preview_camera(draft[key])
		_preview(true)


func _begin_drag() -> void:
	_dragging = true
	_preview(true)


func _end_drag(_changed: bool) -> void:
	_dragging = false
	_preview(false)


func _preview(active: bool) -> void:
	_preview_end.stop()
	if active and not _can_preview:
		return
	if active and not _dragging:
		_preview_end.start(0.85)
	if not active:
		_dragging = false
	var alpha: float = 0.08 if active else 1.0
	self_modulate.a = alpha
	for item: Control in [left, actions, $Stack/Heading, $Stack/Footnote]:
		item.modulate.a = alpha
	for item: Control in right.get_children():
		if item != fields["camera_distance"].get_parent():
			item.modulate.a = alpha


func _cycle(key: String) -> void:
	draft[key] = (draft[key] + 1) % (Preferences.bounds(key).y + 1)
	_refresh(key)
	if key == "time_of_day":
		_edited_time = true
		Preferences.preview_time(draft[key])
	elif key == "graphics_quality":
		Preferences.shadows.apply(draft[key])
	clicked.emit()


func restore() -> void:
	_edited_time = true
	_populate(Preferences.DEFAULTS)
	_preview(true)
	clicked.emit()


func cancel() -> void:
	Preferences.preview_audio(Preferences.values)
	Preferences.preview_camera(Preferences.values["camera_distance"])
	Preferences.preview_time(_opening_time)
	Preferences.shadows.apply(Preferences.values["graphics_quality"])
	closed.emit()


func apply() -> void:
	var saved: Dictionary[String,int] = draft.duplicate()
	if not _edited_time:
		saved["time_of_day"] = Preferences.values["time_of_day"]
	if Preferences.commit(saved):
		if not _edited_time:
			Preferences.preview_time(_opening_time)
		closed.emit()
	else:
		$Stack/Footnote.text = "Could not save preferences. Check free space and try again."
