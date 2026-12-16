class_name InspectionHud
extends CanvasLayer

const FOCUS_TIME: float = 0.14
const FADE_TIME: float = 0.2
const CHARACTERS_PER_SECOND: float = 16.0

@export_range(0.85, 1.35, 0.05) var hud_scale: float = 1.0
@export var reduced_motion: bool = false
@export_range(64, 96) var slot_size: int = 76
@export_range(10, 24) var slot_gap: int = 14
@export_range(20, 60) var bottom_margin: int = 32

@onready var layout: Control = $Layout
@onready var bar: HBoxContainer = $Layout/Bar
@onready var hints: ControlsHint = $Layout/Hints
@onready var crosshair: RepairIndicator = $Layout/Crosshair
@onready var prompt: PanelContainer = $Layout/Prompt
@onready var keycap: Label = $Layout/Prompt/Row/Key
@onready var action: Label = $Layout/Prompt/Row/Action
@onready var subtitle: Label = $Layout/Subtitle
@onready var notice: PanelContainer = $Layout/Notice
@onready var tool_name: Label = $Layout/ToolName
@onready var tools: ToolController = $"../ToolController"

var _notice_fade: Tween
var _focus: Tween
var _speech: Tween
var _marker: Tween
var _toast: Tween
var _third: bool = false
var _show_marker: bool = true
var _slots: Dictionary[ToolDefinition, ToolSlot] = {}


func _ready() -> void:
	crosshair.motion = not reduced_motion
	bar.add_theme_constant_override("separation", slot_gap)
	for i: int in tools.tools.size():
		var tool: ToolDefinition = tools.tools[i]
		var slot: ToolSlot = ToolSlot.new()
		bar.add_child(slot)
		slot.setup(tool, ControlsHint.binding(StringName("tool_slot_%d" % (i + 1))), slot_size)
		_slots[tool] = slot
		slot.highlight(tool == tools.equipped, 0.0)
	get_viewport().size_changed.connect(_resize)
	# Wrapping changes the minimum height after the new width has settled.
	subtitle.minimum_size_changed.connect(subtitle.reset_size, CONNECT_DEFERRED)
	_resize()


func _resize() -> void:
	# Canvas-items stretch already scales the viewport. Work in design units
	# with a small legibility boost on lower resolution displays.
	var viewport: Vector2 = get_viewport().get_visible_rect().size
	var boost: float = clampf(1080.0 / maxf(get_window().size.y, 1), 1.0, 1.2)
	var factor: float = minf(viewport.y / 1080.0 * boost * hud_scale, viewport.x / 1280.0)
	layout.scale = Vector2.ONE * factor
	layout.size = viewport / factor
	bar.offset_bottom = -bottom_margin
	bar.offset_top = -bottom_margin - slot_size
	for item: Control in [hints.guide, subtitle, tool_name]:
		item.offset_bottom = -bottom_margin - slot_size - 32
		item.reset_size()
	_fit_subtitle()


func repair_view(active: bool) -> void:
	hints.exit.visible = active
	hints.set_quiet(is_speaking())


func hint_tool(required: ToolDefinition) -> void:
	if _slots.has(required):
		_slots[required].hint(not reduced_motion)


func show_name(tool: ToolDefinition) -> void:
	hints.demonstrated()
	for item: ToolDefinition in _slots:
		_slots[item].highlight(item == tool, 0.0 if reduced_motion else 0.17)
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
	if available:
		keycap.visible = not binding.is_empty()
		if keycap.visible:
			keycap.text = "Hold " + ControlsHint.binding(&"use_tool") if binding == &"hold" else ControlsHint.binding(binding)
		action.text = value.left(1) + value.substr(1).to_lower() if binding == &"interact" else value
		prompt.reset_size()
	if _focus:
		_focus.kill()
	_focus = create_tween().set_trans(Tween.TRANS_SINE)
	_focus.tween_property(prompt, "modulate:a", 1.0 if available else 0.0, FOCUS_TIME)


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
	if active:
		var pos: Vector2 = crosshair.position + Vector2(36 if not third else 20, -prompt.size.y * 0.5)
		if pos.x + prompt.size.x > layout.size.x - 20:
			pos.x = crosshair.position.x - prompt.size.x - 20
		var limit: Vector2 = Vector2(layout.size.x - 20, bar.position.y - 155)
		if hints.help.visible and pos.y < hints.help.get_rect().end.y + 12:
			pos.x = maxf(pos.x, hints.help.get_rect().end.x + 12)
		prompt.position = pos.clamp(Vector2(20, 112), limit - prompt.size)


func is_speaking() -> bool:
	return _speech != null and _speech.is_running()


func show_observation(line: String) -> void:
	if _speech:
		_speech.kill()
	if _toast:
		_toast.kill()
	tool_name.modulate.a = 0.0
	hints.set_quiet(true)
	_speech = create_tween().set_trans(Tween.TRANS_SINE)
	if subtitle.modulate.a > 0.0:
		_speech.tween_property(subtitle, "modulate:a", 0.0, FADE_TIME)
	_speech.tween_callback(_set_line.bind(line))
	_speech.tween_property(subtitle, "modulate:a", 1.0, FADE_TIME)
	_speech.tween_interval(maxf(2.0, line.length() / CHARACTERS_PER_SECOND))
	_speech.tween_property(subtitle, "modulate:a", 0.0, FADE_TIME)
	_speech.tween_callback(hints.set_quiet.bind(false))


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
