class_name BindPrompt
extends CanvasLayer
## A window that waits for the player to press a key or controller button, for changing
## a keybind. Wait for the answer from any script:
##   var code: int = await BindPrompt.ask(self, "Confirm", Settings.BIND_KEY_CONFIRM, false)
## It gives up after a few seconds, or if the player clicks. (Pressing B can't cancel,
## because B might be the button they want.) It draws on UiLayers.PROMPT, and covers
## the screen, so the mouse can't reach the menu underneath.

#region Signals
signal _finished(code: int)
#endregion

#region Config Parameters
const SECONDS_TO_ANSWER: float = 5.0
#endregion

#region Constants
## What ask returns if the player didn't press anything.
const NONE: int = -1
## This prompt's own scene, by uid, so it's still found if the file moves. (A script
## can't preload the scene it belongs to: each would wait for the other to load.)
const SCENE_UID: String = "uid://bnd8pr0mpt4k"
#endregion

#region Exports
@export_group("Text")
## Asks for a key. {action} is the action's name, and {seconds} the seconds left.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var key_question: StringName = &""
## Asks for a controller button. {action} is the action's name, and {seconds} the seconds left.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var button_question: StringName = &""
## After a key that always does the same thing, such as an arrow. {key} is the key's name.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var reserved_key_message: StringName = &""
## After a key or controller button that can't be used for anything.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var reserved_button_message: StringName = &""
## After a key or button another action already uses.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var in_use_message: StringName = &""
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
## Which controller that press came from.
var _pressed_device: int = 0
## Shown above the question, after a key that can't be used.
var _problem: String = ""
#endregion

#region Engine Callbacks
func _ready() -> void:
	layer = UiLayers.PROMPT
	_show_message()
	MenuStack.push(self)
	UiSounds.play(UiSoundBank.NOTICE, UiSoundBank.BUS, UiSoundBank.Priority.PROMPT)


func _process(delta: float) -> void:
	if _pressed_code != NONE:
		# The release may never arrive: Godot drops what's held, without an event, when
		# the game loses focus or a controller disconnects. Give up and change nothing.
		if not _is_still_held():
			_finished.emit(NONE)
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
		_pressed_device = event.device
		_press(code)
#endregion

#region Public Functions
## Waits for a key (its physical keycode) or a controller button, and returns it, or
## NONE. asker is the node that wants to know: if it goes away, so does the prompt.
static func ask(asker: Node, action_name: String, setting: StringName, for_controller: bool) -> int:
	var scene: PackedScene = load(SCENE_UID)
	var prompt: BindPrompt = scene.instantiate()
	prompt._action_name = action_name
	prompt._setting = setting
	prompt._for_controller = for_controller
	asker.add_child(prompt)
	var code: int = await prompt._finished
	MenuStack.pop(prompt)
	prompt.queue_free()
	if code == NONE:
		UiSounds.play(UiSoundBank.CANCEL, UiSoundBank.BUS, UiSoundBank.Priority.PROMPT)
	return code


## Tells MenuStack to leave every key and button to this prompt, Confirm and Cancel too,
## since any of them may be the one being bound.
func menu_reads_all_input() -> bool:
	return true
#endregion

#region Private Functions
## The key or button in an event, or NONE if it's not from the right device.
func _code_of(event: InputEvent) -> int:
	if _for_controller and event is InputEventJoypadButton:
		return event.button_index
	if not _for_controller and event is InputEventKey:
		return event.physical_keycode
	return NONE


func _is_still_held() -> bool:
	if _for_controller:
		return Input.is_joy_button_pressed(_pressed_device, _pressed_code)
	return Input.is_physical_key_pressed(_pressed_code)


func _press(code: int) -> void:
	if _for_controller and InputBindings.is_button_reserved(code):
		_problem = GameText.line(reserved_button_message)
	elif not _for_controller and not InputBindings.is_key_usable(code):
		_problem = GameText.line(reserved_button_message)
	elif not _for_controller and InputBindings.is_key_reserved(code):
		_problem = GameText.line(reserved_key_message, {"key": InputLabels.name_of_key(code)})
	elif not InputBindings.can_bind(_setting, code):
		_problem = GameText.line(in_use_message)
	else:
		_pressed_code = code
		return
	_seconds_left = SECONDS_TO_ANSWER
	_show_message()


func _show_message() -> void:
	var question: String = GameText.line(button_question if _for_controller else key_question,
		{"action": _action_name, "seconds": ceili(_seconds_left)})
	%Window.message = question if _problem.is_empty() else _problem + "\n" + question
#endregion
