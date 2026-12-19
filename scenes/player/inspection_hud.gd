class_name InspectionHud
extends CanvasLayer

const FOCUS_TIME: float = 0.14
const FADE_TIME: float = 0.2
const CHARACTERS_PER_SECOND: float = 16.0

@export_range(0.75, 1.5, 0.05) var hud_scale: float = 1.0
@export var reduced_motion: bool = false
@export_range(64, 96) var slot_size: int = 76
@export_range(10, 24) var slot_gap: int = 14
@export_range(20, 60) var bottom_margin: int = 32

@onready var layout: Control = $Layout
@onready var bar: HBoxContainer = $Layout/Bar
@onready var hints: ControlsHint = $Layout/Hints
@onready var crosshair: RepairIndicator = $Layout/Crosshair
@onready var prompt: PanelContainer = $Layout/Prompt
@onready var primary: HBoxContainer = $Layout/Prompt/Rows/Primary
@onready var mouse_icon: TextureRect = $Layout/Prompt/Rows/Primary/Mouse
@onready var keycap: Label = $Layout/Prompt/Rows/Primary/Key
@onready var action: Label = $Layout/Prompt/Rows/Primary/Action
@onready var divider: ColorRect = $Layout/Prompt/Rows/Divider
@onready var exit_row: HBoxContainer = $Layout/Prompt/Rows/Exit
@onready var subtitle: Label = $Layout/Subtitle
@onready var notice: PanelContainer = $Layout/Notice
@onready var tool_name: Label = $Layout/ToolName
@onready var camera_distance: Label = $Layout/CameraDistance
@onready var tools: ToolController = $"../ToolController"

var _notice_fade: Tween
var _focus: Tween
var _speech: Tween
var _observation: String = ""
var _marker: Tween
var _toast: Tween
var _distance_fade: Tween
var _inventory_fade: Tween
var _third: bool = false
var _show_marker: bool = true
var _empty_hand: ToolSlot = ToolSlot.new()
var _wheel: TextureRect = TextureRect.new()
var _slots: Dictionary[ToolDefinition, ToolSlot] = {}


func _ready() -> void:
	if OS.is_debug_build():
		var overlay: PerformanceOverlay = PerformanceOverlay.new()
		add_child(overlay)
		hints.help.visibility_changed.connect(overlay.place_beside.bind(hints.help))
		hints.help.resized.connect(overlay.place_beside.bind(hints.help))
		layout.item_rect_changed.connect(overlay.place_beside.bind(hints.help))
		overlay.place_beside(hints.help)
	Preferences.changed.connect(_preferences)
	bar.add_theme_constant_override("separation", slot_gap)
	for i: int in tools.tools.size():
		var tool: ToolDefinition = tools.tools[i]
		var slot: ToolSlot = ToolSlot.new()
		bar.add_child(slot)
		slot.setup(tool.inventory_icon, _slot_key(tool), slot_size)
		_slots[tool] = slot
		slot.highlight(tool == tools.equipped, 0.0)
	# Q reflects an empty selection. Keep it outside the four-tool cycle.
	bar.add_child(_empty_hand)
	_empty_hand.setup(preload("res://assets/ui/icons/tools/open_hand.svg"), ControlsHint.binding(&"unequip_tool"), slot_size)
	_empty_hand.highlight(tools.equipped == null, 0.0)
	_wheel.texture = preload("res://assets/ui/icons/controls/mouse_scroll.svg")
	_wheel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_wheel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_wheel.custom_minimum_size = Vector2.ONE * roundf(slot_size * 0.5)
	_wheel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_child(_wheel)
	hints.toggled.connect(_update_wheel)
	get_viewport().size_changed.connect(_resize)
	# Wrapping changes the minimum height after the new width has settled.
	subtitle.minimum_size_changed.connect(subtitle.reset_size, CONNECT_DEFERRED)
	_preferences()


func add_item(tool: ToolDefinition) -> void:
	var slot: ToolSlot = ToolSlot.new()
	bar.add_child(slot)
	bar.move_child(slot,_empty_hand.get_index())
	hints.selection_key.text = ControlsHint.binding(&"tool_slot_1")+"–"+_slot_key(tool)
	slot.setup(tool.inventory_icon,_slot_key(tool),slot_size)
	_slots[tool] = slot
	slot.highlight(false,0.0)
	bar.reset_size()


func item_icon(tool: ToolDefinition, icon: Texture2D) -> void:
	var slot: ToolSlot = _slots[tool]
	slot.set_icon(icon)


func _preferences() -> void:
	hud_scale = Preferences.values["hud"] * 0.01
	reduced_motion = bool(Preferences.values["reduced"])
	crosshair.motion = not reduced_motion
	subtitle.add_theme_font_size_override("font_size", Preferences.FONT_SIZES[Preferences.values["size"]])
	_update_wheel()
	_resize()


func _update_wheel() -> void:
	_wheel.visible = bool(Preferences.values["hints"]) and not exit_row.visible and not hints.help.visible and not is_speaking()
	bar.reset_size()


func _resize() -> void:
	# Canvas-items stretch already scales the viewport. Work in design units
	# with a small legibility boost on lower resolution displays.
	var viewport: Vector2 = get_viewport().get_visible_rect().size
	var boost: float = clampf(1080.0 / maxf(get_window().size.y, 1), 1.0, 1.2)
	var factor: float = minf(viewport.y / 1080.0 * boost * hud_scale, viewport.x / 1000.0)
	layout.scale = Vector2.ONE * factor
	layout.size = viewport / factor
	bar.offset_bottom = -bottom_margin
	bar.offset_top = -bottom_margin - slot_size
	for item: Control in [subtitle, tool_name]:
		item.offset_bottom = -bottom_margin - slot_size - 32
		item.reset_size()
	_fit_subtitle()


func set_inventory_visible(shown: bool) -> void:
	if _inventory_fade:
		_inventory_fade.kill()
	var alpha: float = 1.0 if shown else 0.0
	if reduced_motion:
		bar.modulate.a = alpha
		return
	_inventory_fade = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_inventory_fade.tween_property(bar, "modulate:a", alpha, FADE_TIME)


func repair_view(active: bool) -> void:
	camera_distance.hide()
	exit_row.visible = active
	_update_wheel()
	if not active:
		prompt.modulate.a = 0.0
	show_prompt("", &"")


func _slot_key(tool: ToolDefinition) -> String:
	var index: int = tools.tools.find(tool)
	if index < 0:
		return ""
	return ControlsHint.binding(StringName("tool_slot_%d" % (index + 1)))


func _required_key() -> String:
	var repair: Repairable = tools.ray.active_repair
	if not repair:
		return ""
	var step: RepairStepDefinition = repair.current_step()
	if not step or step.required_tool == tools.equipped:
		return ""
	return _slot_key(step.required_tool)


func hint_tool(required: ToolDefinition) -> void:
	if _slots.has(required):
		_slots[required].hint(not reduced_motion)


func show_name(tool: ToolDefinition) -> void:
	var duration: float = 0.0 if reduced_motion else 0.17
	_empty_hand.highlight(tool == null, duration)
	for item: ToolDefinition in _slots:
		_slots[item].highlight(item == tool, duration)
	if _toast:
		_toast.kill()
	tool_name.modulate.a = 0.0
	if not tool or is_speaking():
		return
	tool_name.text = tool.display_name
	tool_name.reset_size()
	var y: float = layout.size.y - bottom_margin - slot_size - 32 - tool_name.size.y
	tool_name.position.y = y if reduced_motion else y + 7
	_toast = create_tween().set_trans(Tween.TRANS_SINE)
	_toast.tween_property(tool_name, "modulate:a", 1.0, 0.16).set_delay(0.12)
	_toast.parallel().tween_property(tool_name, "position:y", y, 0.28)
	_toast.tween_interval(1.15)
	_toast.tween_property(tool_name, "modulate:a", 0.0, FADE_TIME)


func show_camera_distance(metres: float) -> void:
	if _distance_fade:
		_distance_fade.kill()
	camera_distance.text = "Camera  %.1f m" % metres
	camera_distance.modulate.a = 1.0
	camera_distance.show()
	_distance_fade = create_tween()
	_distance_fade.tween_interval(1.2)
	if not reduced_motion:
		_distance_fade.tween_property(camera_distance, "modulate:a", 0.0, FADE_TIME)
	_distance_fade.tween_callback(camera_distance.hide)


func show_notice(message: String) -> void:
	if _notice_fade:
		_notice_fade.kill()
	$Layout/Notice/Row/Text.text = message
	notice.reset_size()
	notice.pivot_offset = notice.size * 0.5
	notice.scale = Vector2.ONE * (1.0 if reduced_motion else 0.88)
	_notice_fade = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_notice_fade.tween_property(notice, "modulate:a", 1.0, FADE_TIME)
	_notice_fade.parallel().tween_property(notice, "scale", Vector2.ONE, FADE_TIME)
	_notice_fade.tween_interval(2.1)
	_notice_fade.tween_property(notice, "modulate:a", 0.0, FADE_TIME)


func show_prompt(value: String, binding: StringName) -> void:
	var available: bool = not value.is_empty()
	divider.visible = available and exit_row.visible
	# Keep the exit row in the same panel even while the ray has no target.
	primary.visible = available or not exit_row.visible
	if available:
		mouse_icon.visible = not binding.is_empty()
		keycap.text = _required_key() if binding.is_empty() else ""
		keycap.visible = not keycap.text.is_empty()
		action.text = value
	prompt.reset_size()
	if _focus:
		_focus.kill()
	_focus = create_tween().set_trans(Tween.TRANS_SINE)
	_focus.tween_property(prompt, "modulate:a", 1.0 if available or exit_row.visible else 0.0, FOCUS_TIME)


func place_prompt(third: bool, active: bool, point: Vector2) -> void:
	var show_marker: bool = not third or active
	if show_marker != _show_marker:
		_show_marker = show_marker
		if _marker:
			_marker.kill()
		_marker = create_tween()
		_marker.tween_property(crosshair, "modulate:a", 1.0 if show_marker else 0.0, FOCUS_TIME)
	if not third:
		crosshair.position = layout.size * 0.5
	elif active:
		point /= layout.scale
		if _third and crosshair.modulate.a > 0.01 and not reduced_motion:
			point = crosshair.position.lerp(point, 1.0 - exp(-22.0 * get_physics_process_delta_time()))
		crosshair.position = point
	_third = third
	if active or exit_row.visible:
		var pos: Vector2 = crosshair.position + Vector2(36 if not third else 20, -prompt.size.y * 0.5)
		if exit_row.visible:
			# Keep the exit row stationary when the primary row disappears.
			pos = layout.size * 0.5 + Vector2(36, 36 - prompt.size.y)
		if pos.x + prompt.size.x > layout.size.x - 20:
			pos.x = crosshair.position.x - prompt.size.x - 20
		var limit: Vector2 = Vector2(layout.size.x - 20, bar.position.y - 155)
		if hints.help.visible and pos.y < hints.help.get_rect().end.y + 12:
			pos.x = maxf(pos.x, hints.help.get_rect().end.x + 12)
		prompt.position = pos.clamp(Vector2(20, 112), limit - prompt.size)


func is_speaking(except_line: String = "") -> bool:
	return _speech != null and _speech.is_running() and (except_line.is_empty() or _observation != except_line)


func show_observation(line: String, minimum: float = 2.0) -> void:
	_observation = line
	if _speech:
		_speech.kill()
	if _toast:
		_toast.kill()
	tool_name.modulate.a = 0.0
	_speech = create_tween().set_trans(Tween.TRANS_SINE)
	if subtitle.modulate.a > 0.0:
		_speech.tween_property(subtitle, "modulate:a", 0.0, FADE_TIME)
	_speech.tween_callback(_set_line.bind(line))
	_speech.tween_property(subtitle, "modulate:a", 1.0, FADE_TIME)
	_speech.tween_interval(maxf(minimum, line.length() / CHARACTERS_PER_SECOND))
	_speech.tween_property(subtitle, "modulate:a", 0.0, FADE_TIME)
	_speech.finished.connect(_update_wheel)
	_update_wheel()


func _set_line(line: String) -> void:
	subtitle.text = line
	_fit_subtitle()


func _fit_subtitle() -> void:
	var font: Font = subtitle.get_theme_font("font")
	var font_size: int = subtitle.get_theme_font_size("font_size")
	var width: float = font.get_string_size(subtitle.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	width += subtitle.get_theme_stylebox("normal").get_minimum_size().x
	subtitle.custom_minimum_size.x = minf(ceilf(width) + 2.0, minf(800, layout.size.x * 0.82))
	subtitle.reset_size()
