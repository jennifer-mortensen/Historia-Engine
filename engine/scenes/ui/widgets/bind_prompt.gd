class_name BindPrompt
extends CanvasLayer
## A window that waits for the player to press a key or controller button, for changing
## a keybind. Wait for the answer from any script:
##   var code: int = await BindPrompt.ask(self, "Confirm", Settings.BIND_KEY_CONFIRM, false)
## It gives up after a few seconds, or if the player clicks. (Pressing B can't cancel,
## because B might be the button they want.)

#region Signals
signal _finished(code: int)
#endregion

#region Config Parameters
const SECONDS_TO_ANSWER: float = 5.0
const WINDOW_HEIGHT: int = Screen.UI_UNIT * 6
#endregion

#region Constants
## What ask returns if the player didn't press anything.
const NONE: int = -1
#endregion

#region Variables
var _action_name: String = ""
## The keybind setting being changed.
var _setting: StringName = &""
var _for_controller: bool = false
var _seconds_left: float = SECONDS_TO_ANSWER
## What the player pressed. The prompt stays until they let go of it, so the press
## doesn't also do something in the menu underneath.
var _pressed_code: int = NONE
## Shown above the question, after a key that can't be used.
var _problem: String = ""
var _window: MessageWindow
#endregion

#region Engine Callbacks
func _ready() -> void:
	layer = 10
	# Covers the screen, so the mouse can't reach the menu underneath.
	var cover: Control = Control.new()
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	var safe_area: SafeArea = SafeArea.new()
	cover.add_child(safe_area)
	_window = MessageWindow.new()
	_window.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_window.offset_top = -WINDOW_HEIGHT
	safe_area.add_child(_window)
	_show_message()
	MenuStack.push(self)
	UiSounds.play(UiSounds.NOTICE)


func _process(delta: float) -> void:
	if _pressed_code != NONE:
		return
	_seconds_left -= delta
	if _seconds_left <= 0.0:
		_finished.emit(NONE)
	else:
		_show_message()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	if event is InputEventMouseButton:
		if event.pressed and _pressed_code == NONE:
			_finished.emit(NONE)
		return
	var code: int = _code_of(event)
	if code == NONE:
		return
	if _pressed_code != NONE:
		if code == _pressed_code and not event.is_pressed():
			_finished.emit(code)
	elif event.is_pressed() and not event.is_echo():
		_press(code)
#endregion

#region Public Functions
## Waits for a key (its physical keycode) or a controller button, and returns it, or
## NONE. asker is the node that wants to know: if it goes away, so does the prompt.
static func ask(asker: Node, action_name: String, setting: StringName, for_controller: bool) -> int:
	var prompt: BindPrompt = BindPrompt.new()
	prompt._action_name = action_name
	prompt._setting = setting
	prompt._for_controller = for_controller
	asker.add_child(prompt)
	var code: int = await prompt._finished
	MenuStack.pop(prompt)
	prompt.queue_free()
	if code == NONE:
		UiSounds.play(UiSounds.CANCEL)
	return code
#endregion

#region Private Functions
## The key or button in an event, or NONE if it's not from the right device.
func _code_of(event: InputEvent) -> int:
	if _for_controller and event is InputEventJoypadButton:
		return event.button_index
	if not _for_controller and event is InputEventKey:
		return event.physical_keycode
	return NONE


func _press(code: int) -> void:
	if _for_controller and InputBindings.is_button_reserved(code):
		_problem = "That button can't be used."
	elif not _for_controller and InputBindings.is_key_reserved(code):
		_problem = "%s always does the same thing." % InputLabels.name_of_key(code)
	elif not InputBindings.can_bind(_setting, code):
		_problem = "That button is already in use."
	else:
		_pressed_code = code
		return
	_seconds_left = SECONDS_TO_ANSWER
	_show_message()


func _show_message() -> void:
	var question: String = "Press a %s for %s... %d" % ["button" if _for_controller else "key",
		_action_name, ceili(_seconds_left)]
	_window.message = question if _problem.is_empty() else _problem + "\n" + question
#endregion
