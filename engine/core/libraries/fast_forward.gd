class_name FastForward
extends RefCounted
## Speeds text up while the player holds Confirm or the left mouse button. Whatever shows the text
## has one: it calls press when it gets a press, and goes by speed every frame.
## Only presses it's told about count, so the press that opened the text, such as talking to an
## NPC, doesn't speed up the first page.

#region Constants
## How many times faster text appears while held.
const SPEED: float = 8.0
#endregion

#region Variables
var _is_holding: bool = false
#endregion

#region Public Functions
func press() -> void:
	_is_holding = true


## How many times faster than usual to go right now. 1 while nothing is held.
func speed() -> float:
	# MenuStack passes on presses, not releases, so this checks whether it's still held.
	if not (Input.is_action_pressed(InputActions.CONFIRM) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		_is_holding = false
	return SPEED if _is_holding else 1.0
#endregion
