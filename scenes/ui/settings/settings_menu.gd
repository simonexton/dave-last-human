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


func _ready() -> void:
	_section(left, "Audio")
	_field(left, "Master", "Master volume")
	_field(left, "SFX", "Sound effects")
	_field(left, "Ambience", "Ambience")
	_field(left, "UI", "Interface")
	_section(left, "Display")
	_field(left, "fullscreen", "Fullscreen")
	_field(left, "vsync", "VSync")
	_field(left, "hud", "HUD scale")
	_section(right, "Controls")
	_field(right, "sensitivity", "Mouse sensitivity")
	_field(right, "invert", "Invert vertical camera")
	_field(right, "hints", "Show control hints")
	_section(right, "Accessibility")
	_field(right, "reduced", "Reduced motion")
	_field(right, "size", "Subtitle size")
	_field(right, "subtitles", "Always show subtitles")
	actions.add_child(DaveButton.make("Restore Defaults", &"Choice", Vector2(172, 42), restore))
	actions.add_child(DaveButton.make("Cancel", &"Choice", Vector2(124, 42), cancel))
	actions.add_child(DaveButton.make("Apply", &"Pine", Vector2(140, 42), apply))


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
	row.custom_minimum_size.y = 30
	var caption: Label = _label(title)
	caption.size_flags_horizontal = SIZE_EXPAND_FILL
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(caption)
	var limits: Vector2i = Preferences.bounds(key)
	if limits.y > 2:
		var slider: HSlider = HSlider.new()
		slider.min_value = limits.x
		slider.max_value = limits.y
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


func open() -> void:
	show()
	_populate(Preferences.values)
	$Stack/Scroll.scroll_vertical = 0
	fields["Master"].grab_focus()


func _populate(source: Dictionary[String, int]) -> void:
	draft = source.duplicate()
	$Stack/Footnote.text = NOTE
	for key: String in fields:
		_refresh(key)
	Preferences.preview_audio(draft)


func _refresh(key: String) -> void:
	var field: Control = fields[key]
	if field is HSlider:
		var slider: HSlider = field as HSlider
		slider.set_value_no_signal(draft[key])
		var readout: Label = slider.get_node("../Value")
		readout.text = "%d%%" % draft[key]
	else:
		var button: Button = field as Button
		button.text = SIZES[draft[key]] if key == "size" else ("On" if draft[key] else "Off")
		button.theme_type_variation = &"Pine" if draft[key] or key == "size" else &"Choice"


func _slide(value: float, key: String) -> void:
	draft[key] = roundi(value)
	_refresh(key)
	if StringName(key) in Preferences.BUSES:
		Preferences.preview_audio(draft)


func _cycle(key: String) -> void:
	draft[key] = (draft[key] + 1) % (Preferences.bounds(key).y + 1)
	_refresh(key)
	clicked.emit()


func restore() -> void:
	_populate(Preferences.DEFAULTS)
	clicked.emit()


func cancel() -> void:
	Preferences.preview_audio(Preferences.values)
	closed.emit()


func apply() -> void:
	if Preferences.commit(draft):
		closed.emit()
	else:
		$Stack/Footnote.text = "Could not save preferences. Check free space and try again."
