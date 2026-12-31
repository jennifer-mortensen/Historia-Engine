extends Node
## Which device the player is using: whichever they last pressed, or clearly moved. With several
## controllers connected, that includes which one.
## Button prompts follow this, through InputLabels.
## It watches the game's window, so it sees all input, even what a menu uses up.

#region Signals
## The player switched device or controller, or a controller was connected or removed. Either can change
## what the buttons should be called.
signal changed
#endregion

#region Enums
enum Kind { KEYBOARD_AND_MOUSE, CONTROLLER }
#endregion

#region Constants
## How far a stick or trigger has to be pushed to count, from 0 to 1. A resting stick is
## never quite still.
const AXIS_THRESHOLD: float = 0.5
## How far the mouse has to get from where it started to count, as a fraction of the window's
## height, and how long it has to get there, in seconds. A nudged desk doesn't.
const MOUSE_DISTANCE: float = 0.15
const MOUSE_SECONDS: float = 0.5
#endregion

#region Variables
## The device in use. Until there's any input, that's a controller if one is connected.
var current: Kind = Kind.KEYBOARD_AND_MOUSE
## The number Godot gives the controller that was last used. Until one is, that's the first one
## connected.
var controller: int = 0
## False until the player has used anything, so current is still a guess.
var _is_known: bool = false
## How far the mouse has got in this movement, in pixels, and when the movement started, in
## milliseconds.
var _mouse_moved: Vector2 = Vector2.ZERO
var _mouse_started: int = 0
#endregion

#region Engine Callbacks
func _ready() -> void:
	current = _guess()
	controller = _connected_controller()
	add_child(TriggerButtons.new())
	get_window().window_input.connect(_on_window_input)
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
#endregion

#region Private Functions
func _guess() -> Kind:
	return Kind.KEYBOARD_AND_MOUSE if Input.get_connected_joypads().is_empty() else Kind.CONTROLLER


## The controller last used if it's still connected, or else the first one that is.
func _connected_controller() -> int:
	var connected: Array[int] = Input.get_connected_joypads()
	return controller if connected.is_empty() or controller in connected else connected[0]


## Switches to a kind of device. For a controller, which_controller is its number.
func _use(kind: Kind, which_controller: int = controller) -> void:
	_is_known = true
	_mouse_moved = Vector2.ZERO
	if current == kind and controller == which_controller:
		return
	current = kind
	controller = which_controller
	changed.emit()


## True once the mouse has moved far enough, quickly enough, to be on purpose. Only the
## distance from the start counts, so shaking in place never adds up.
func _is_mouse_in_use(motion: InputEventMouseMotion) -> bool:
	var now: int = Time.get_ticks_msec()
	if now - _mouse_started > MOUSE_SECONDS * 1000.0:
		_mouse_started = now
		_mouse_moved = Vector2.ZERO
	_mouse_moved += motion.screen_relative
	return _mouse_moved.length() >= get_window().size.y * MOUSE_DISTANCE
#endregion

#region Signal Handlers
func _on_window_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		if event.is_pressed():
			_use(Kind.CONTROLLER, event.device)
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) >= AXIS_THRESHOLD:
			_use(Kind.CONTROLLER, event.device)
	elif event is InputEventMouseMotion:
		if current != Kind.KEYBOARD_AND_MOUSE and _is_mouse_in_use(event as InputEventMouseMotion):
			_use(Kind.KEYBOARD_AND_MOUSE)
	elif event is InputEventKey or event is InputEventMouseButton:
		if event.is_pressed() and not event.is_echo():
			_use(Kind.KEYBOARD_AND_MOUSE)


## With no controller left, the player can only be on the keyboard and mouse.
func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	if not _is_known or Input.get_connected_joypads().is_empty():
		current = _guess()
	controller = _connected_controller()
	changed.emit()
#endregion
