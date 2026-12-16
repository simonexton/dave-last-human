class_name InspectionHud
extends CanvasLayer

const FOCUS_TIME: float = 0.14
const FADE_TIME: float = 0.2
const CHARACTERS_PER_SECOND: float = 16.0

@onready var crosshair: Panel = $Crosshair
@onready var prompt: Label = $Prompt
@onready var caption: CenterContainer = $Caption
@onready var subtitle: Label = $Caption/Subtitle

@onready var notice: Label = $Notice
var _notice_fade: Tween
var _focus: Tween
var _speech: Tween


func _ready() -> void:
	get_viewport().size_changed.connect(_fit_subtitle)
	subtitle.minimum_size_changed.connect(caption.reset_size, CONNECT_DEFERRED)


func show_notice(message: String) -> void:
	if _notice_fade:
		_notice_fade.kill()
	notice.text = message
	_notice_fade = create_tween()
	_notice_fade.tween_property(notice, "modulate:a", 1.0, FADE_TIME)
	_notice_fade.tween_interval(2.0)
	_notice_fade.tween_property(notice, "modulate:a", 0.0, FADE_TIME)


func show_prompt(action: String, contextual: bool) -> void:
	var available: bool = not action.is_empty()
	if available:
		var bindings: Array[InputEvent] = InputMap.action_get_events(&"interact")
		var key: InputEventKey = bindings[0] as InputEventKey if not bindings.is_empty() else null
		var hint: String = OS.get_keycode_string(key.physical_keycode) if key else ""
		prompt.text = "[%s] %s" % [hint, action] if hint and not contextual else action
		prompt.reset_size()
	if _focus:
		_focus.kill()
	_focus = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_focus.tween_property(prompt, "modulate:a", 1.0 if available else 0.0, FOCUS_TIME)
	var size: float = 1.4 if available else 1.0
	_focus.tween_property(crosshair, "scale", Vector2.ONE * size, FOCUS_TIME)


func is_speaking() -> bool:
	return _speech != null and _speech.is_running()


func show_observation(line: String) -> void:
	if _speech:
		_speech.kill()
	_speech = create_tween().set_trans(Tween.TRANS_SINE)
	if caption.modulate.a > 0.0:
		_speech.tween_property(caption, "modulate:a", 0.0, FADE_TIME)
	_speech.tween_callback(_set_line.bind(line))
	_speech.tween_property(caption, "modulate:a", 1.0, FADE_TIME)
	_speech.tween_interval(maxf(2.0, line.length() / CHARACTERS_PER_SECOND))
	_speech.tween_property(caption, "modulate:a", 0.0, FADE_TIME)


func _set_line(line: String) -> void:
	subtitle.text = line
	_fit_subtitle()


func _fit_subtitle() -> void:
	var font: Font = subtitle.get_theme_font("font")
	var font_size: int = subtitle.get_theme_font_size("font_size")
	var width: float = font.get_string_size(subtitle.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	width += subtitle.get_theme_stylebox("normal").get_minimum_size().x
	# Establish the wrap width before measuring the new line's height.
	var wrap_width: float = minf(ceilf(width) + 2.0, get_viewport().get_visible_rect().size.x * 0.85)
	subtitle.custom_minimum_size.x = wrap_width
