extends CanvasLayer

const LOGO: PackedScene = preload("res://scenes/ui/components/game_logo.tscn")
const MENU_BUTTONS: Dictionary[StringName, JoyButton] = {
	&"ui_accept": JOY_BUTTON_A, &"ui_cancel": JOY_BUTTON_B,
	&"ui_up": JOY_BUTTON_DPAD_UP, &"ui_down": JOY_BUTTON_DPAD_DOWN,
	&"ui_left": JOY_BUTTON_DPAD_LEFT, &"ui_right": JOY_BUTTON_DPAD_RIGHT,
}
static var last_line: String = ""

@export var in_game: bool = false
@export var hud: InspectionHud
@export var observations: Array[String] = [
	"One man. One duck. Several outstanding maintenance issues.",
	"Humanity has disappeared. Fortunately, there's still tea.",
	"The apocalypse can wait until after breakfast.",
	"Someone's got to keep the place tidy.",
	"Apparently, I'm in charge now.",
	"Bit quiet this morning.",
	"Still no sign of the postman.",
	"At least there's no queue at the bakery.",
	"Probably something to do with the council.",
	"I was only asleep for eight hours."
]
@export var idle_lines: Array[String] = [
	"No rush. I've cleared my diary.", "Take your time.", "Could murder a biscuit.",
	"Still deciding, are we?", "I'll just wait here, then.", "Lovely weather for it."
]

@onready var screen: Control = $Screen
@onready var home: CenterContainer = $Screen/Home
@onready var modal: CenterContainer = $Screen/Modal
@onready var settings: SettingsMenu = $Screen/Modal/Settings
@onready var dialog: PanelContainer = $Screen/Modal/Dialog
@onready var comment: Label = $Screen/Comment
const Pages = preload("res://scenes/ui/components/save_pages.gd")
var pages: Pages = Pages.new()
var test_menu: RefCounted
var resume_story: DaveButton
var primary: DaveButton
var stay: DaveButton
var confirm: DaveButton
var _return_focus: Control
var _returning: bool = false
var _idle: float = 0.0
var _cooldown: float = 0.0
var _speech: Tween


func _ready() -> void:
	# Some builds supply keyboard-only UI defaults. Keep existing pad bindings.
	for action: StringName in MENU_BUTTONS:
		if InputMap.action_get_events(action).any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton):
			continue
		var button: InputEventJoypadButton = InputEventJoypadButton.new()
		button.device = -1
		button.button_index = MENU_BUTTONS[action]
		InputMap.action_add_event(action, button)
	modal.add_child(pages)
	pages.menu = self
	SceneFade.quit_requested.connect(_window_close)
	settings.closed.connect(_back)
	settings.clicked.connect(_click)
	stay = DaveButton.make("Stay", &"Pine", Vector2(165, 44), _back)
	confirm = DaveButton.make("Quit", &"Choice", Vector2(148, 44), _confirm)
	$Screen/Modal/Dialog/Stack/Buttons.add_child(stay)
	$Screen/Modal/Dialog/Stack/Buttons.add_child(confirm)
	$Screen/Modal/Dialog/Stack/Warning.visible = in_game
	$Screen/Shade.visible = in_game
	if in_game:
		_build_pause()
		hide()
		set_process(false)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Adventure.end_testing()
		_build_title()
		_refresh_continue()
		_idle = randf_range(60, 90)
		if not Preferences.values["reduced"]:
			home.modulate.a = 0.0
			create_tween().tween_property(home, "modulate:a", 1.0, 0.48)


func _stack(parent: Control, gap: int) -> VBoxContainer:
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", gap)
	parent.add_child(column)
	return column


func _text(parent: Control, value: String, size: int) -> Label:
	var item: Label = Label.new()
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_color_override("font_color", Color("183e3b"))
	item.add_theme_font_size_override("font_size", size)
	item.text = value
	parent.add_child(item)
	return item


func _button(parent: Control, title: String, style: StringName, size: Vector2, callback: Callable) -> DaveButton:
	var button: DaveButton = DaveButton.make(title, style, size, callback)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(button)
	return button


func _build_title() -> void:
	home.anchor_right = 0.47
	var column: VBoxContainer = _stack(home, 6)
	column.add_child(LOGO.instantiate())
	var options: Array[String] = observations.duplicate()
	if options.size() > 1:
		options.erase(last_line)
	last_line = options.pick_random() if not options.is_empty() else ""
	var line: Label = _text(column, last_line, 16)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size = Vector2(345, 55)
	line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var paper: StyleBoxFlat = screen.get_theme_stylebox("panel", "Paper").duplicate() as StyleBoxFlat
	paper.bg_color = Color("fff8e9ed")
	paper.set_content_margin_all(7)
	paper.set_corner_radius_all(14)
	paper.shadow_size = 3
	paper.set_border_width_all(0)
	line.add_theme_stylebox_override("normal", paper)
	var gap: Control = Control.new()
	column.add_child(gap)
	var buttons: VBoxContainer = _stack(column, 6)
	resume_story = _button(buttons,"CONTINUE",&"Play",Vector2(207,49),_continue)
	primary = _button(buttons,"NEW GAME",&"Milk",Vector2(182,43),_new_game)
	_button(buttons,"LOAD GAME",&"Milk",Vector2(182,43),_slots.bind(false))
	_button(buttons, "SETTINGS", &"Milk", Vector2(182, 43), _settings)
	_button(buttons, "QUIT", &"Milk", Vector2(182, 43), _ask.bind(false))


func _build_pause() -> void:
	var card: PanelContainer = PanelContainer.new()
	card.theme_type_variation = &"Paper"
	home.add_child(card)
	var column: VBoxContainer = _stack(card, 13)
	_text(column, "Paused", 31)
	_text(column, "Tea break?", 16)
	var size: Vector2 = Vector2(256, 44)
	primary = _button(column, "Resume", &"Play", Vector2(256, 50), _resume)
	if get_parent().scene_file_path == Adventure.WORLD:
		_button(column,"Save Game",&"Pine",size,_slots.bind(true))
		_button(column,"Load Game",&"Pine",size,_slots.bind(false))
		$Screen/Modal/Dialog/Stack/Warning.text = "Anything since your last save will be lost."
	_button(column, "Settings", &"Pine", size, _settings)
	_button(column, "Return to Main Menu", &"Pine", size, _ask.bind(true))
	_button(column, "Quit Game", &"Choice", size, _ask.bind(false))


func _click() -> void:
	$Click.confirmed()


func _new_game() -> void:
	if not SceneFade.busy:
		_click()
		for slot: String in Adventure.Store.SLOTS:
			if Adventure.store.exists(slot):
				_open_modal()
				pages.ask("Begin a new adventure?", "Manual saves will stay safe. New autosaves will gradually replace your previous autosaves.","New Game",_begin,_back)
				return
		_begin()


func _begin() -> void:
	Adventure.starting = true
	Adventure.pending.clear()
	SceneFade.switch_to(Adventure.OPENING,screen)


func _refresh_continue() -> void:
	resume_story.disabled = Adventure.store.latest().is_empty()
	resume_story.modulate.a = 0.57 if resume_story.disabled else 1.0
	(primary if resume_story.disabled else resume_story).grab_focus()


func _continue() -> void:
	var latest: String = Adventure.store.latest()
	if latest.is_empty():
		_refresh_continue()
		return
	_open_modal()
	pages.load_slot(latest)


func _slots(write: bool) -> void:
	_open_modal()
	pages.slots(write,false,_back,Adventure.blocked() if write else "")


func _play() -> void:
	if not SceneFade.busy:
		_click()
		SceneFade.switch_to(SceneFade.GAME, screen)


func pause_game() -> void:
	if visible or SceneFade.busy:
		return
	Adventure.remember_view()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.hide()
	show()
	primary.grab_focus()


func _resume() -> void:
	_click()
	hide()
	hud.show()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false


func _open_modal() -> void:
	_click()
	_return_focus = get_viewport().gui_get_focus_owner()
	home.hide()
	comment.hide()
	$Screen/Shade.show()
	modal.show()


func _settings() -> void:
	_open_modal()
	settings.open(in_game and hud.tools.ray.third_person and not hud.tools.ray.suspended)


func _back() -> void:
	_click()
	pages.hide()
	if not in_game:
		_refresh_continue()
	settings.hide()
	dialog.hide()
	modal.hide()
	$Screen/Shade.visible = in_game
	home.show()
	if _return_focus and _return_focus.is_visible_in_tree():
		_return_focus.grab_focus()
	else:
		primary.grab_focus()


func _window_close() -> void:
	if in_game and not visible:
		pause_game()
	if settings.visible:
		settings.cancel()
	pages.hide()
	_ask(false)


func _ask(returning: bool) -> void:
	_returning = returning
	if not modal.visible:
		_open_modal()
	$Screen/Modal/Dialog/Stack/Title.text = "Back to the main menu?" if returning else "Calling it a day?"
	stay.text = ("Stay here" if returning else "Keep playing") if in_game else "Stay"
	confirm.text = ("Main menu" if returning else "Quit game") if in_game else "Quit"
	dialog.show()
	stay.grab_focus()


func _confirm() -> void:
	if _returning:
		_click()
		SceneFade.switch_to(SceneFade.MENU, screen)
	else:
		SceneFade.switch_to("", screen)


func _input(event: InputEvent) -> void:
	if OS.has_feature("editor") and OS.is_debug_build() and not SceneFade.busy and not modal.visible and not event.is_echo():
		if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F7 and event.shift_pressed and (not in_game or Adventure.world):
			get_viewport().set_input_as_handled()
			if not ResourceLoader.exists("res://development/test_adventure.gd"):
				return
			if not test_menu:
				test_menu = load("res://development/test_adventure.gd").new()
			test_menu.call("open",self)
			return
	if not visible or SceneFade.busy:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if pages.visible:
			pages.back.call()
		elif settings.visible:
			settings.cancel()
		elif dialog.visible:
			_back()
		elif in_game:
			_resume()
		else:
			_ask(false)
	var moved: bool = event is InputEventMouseMotion and (event as InputEventMouseMotion).relative.length() > 4.0
	if not in_game and (event.is_pressed() or moved):
		_idle = randf_range(60, 90)


func _process(delta: float) -> void:
	if modal.visible or SceneFade.busy or not Preferences.values["subtitles"] or idle_lines.is_empty():
		return
	_idle -= delta
	_cooldown -= delta
	if maxf(_idle, _cooldown) > 0:
		return
	_cooldown = randf_range(120, 240)
	comment.text = idle_lines.pick_random()
	comment.add_theme_font_size_override("font_size", Preferences.FONT_SIZES[Preferences.values["size"]])
	comment.reset_size()
	comment.modulate.a = 0.0
	comment.show()
	_speech = create_tween()
	_speech.tween_property(comment, "modulate:a", 1.0, 0.25)
	_speech.tween_interval(3)
	_speech.tween_property(comment, "modulate:a", 0.0, 0.25)
	_speech.tween_callback(comment.hide)


func open_journal(first: bool) -> void:
	if SceneFade.busy or visible:
		return
	pause_game()
	_open_modal()
	pages.journal(first)


func close_journal() -> void:
	_back()
	_resume()
