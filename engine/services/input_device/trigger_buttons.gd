class_name TriggerButtons
extends Node
## Makes a controller's triggers work like its buttons. Godot reports how far a trigger is
## pulled, over and over, so this sends one button press when it's pulled and one release when
## it's let go. They can then be bound, held and named like any other button.
## InputDevice adds one when the game starts.

#region Constants
## The buttons this sends. Godot has no button with these numbers.
const LEFT: int = 100
const RIGHT: int = 101
const BUTTONS: Dictionary[JoyAxis, int] = {
	JOY_AXIS_TRIGGER_LEFT: LEFT,
	JOY_AXIS_TRIGGER_RIGHT: RIGHT,
}
## How far a trigger is pulled when it counts as pressed, and then as let go, from 0 to 1. The gap
## stops one that's held right at the edge from pressing over and over.
const PRESS_AT: float = 0.5
const RELEASE_AT: float = 0.35
#endregion

#region Variables
## The triggers that are held, as (controller, button).
var _held: Dictionary[Vector2i, bool] = {}
#endregion

#region Engine Callbacks
func _ready() -> void:
	get_window().window_input.connect(_on_window_input)
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
#endregion

#region Private Functions
func _send(device: int, button: int, pressed: bool) -> void:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.device = device
	event.button_index = button as JoyButton
	event.pressed = pressed
	event.pressure = 1.0 if pressed else 0.0
	Input.parse_input_event(event)
#endregion

#region Signal Handlers
func _on_window_input(event: InputEvent) -> void:
	var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
	if motion == null or not BUTTONS.has(motion.axis):
		return
	var trigger: Vector2i = Vector2i(motion.device, BUTTONS[motion.axis])
	if not _held.has(trigger) and motion.axis_value >= PRESS_AT:
		_held[trigger] = true
		_send(trigger.x, trigger.y, true)
	elif _held.has(trigger) and motion.axis_value < RELEASE_AT:
		_held.erase(trigger)
		_send(trigger.x, trigger.y, false)


## Godot lets go of a removed controller's buttons itself.
func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		return
	for button: int in BUTTONS.values():
		_held.erase(Vector2i(device, button))
#endregion
