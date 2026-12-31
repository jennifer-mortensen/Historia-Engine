@tool
class_name ControllerButton
extends Resource
## One button on a controller: where it is, what it's called and what it looks like. It's part of
## a ControllerProfile.

#region Enums
## Where a button is. It goes by its place, not what's printed on it: A is at the bottom on an
## Xbox controller, but on the right on a Nintendo one. The D-pad isn't here, because it can't be
## changed.
enum Position {
	BOTTOM = JOY_BUTTON_A,
	RIGHT = JOY_BUTTON_B,
	LEFT = JOY_BUTTON_X,
	TOP = JOY_BUTTON_Y,
	SELECT = JOY_BUTTON_BACK,
	START = JOY_BUTTON_START,
	LEFT_SHOULDER = JOY_BUTTON_LEFT_SHOULDER,
	RIGHT_SHOULDER = JOY_BUTTON_RIGHT_SHOULDER,
	LEFT_TRIGGER = TriggerButtons.LEFT,
	RIGHT_TRIGGER = TriggerButtons.RIGHT,
	LEFT_STICK = JOY_BUTTON_LEFT_STICK,
	RIGHT_STICK = JOY_BUTTON_RIGHT_STICK,
	EXTRA = JOY_BUTTON_MISC1,
	TOUCHPAD = JOY_BUTTON_TOUCHPAD,
	RIGHT_PADDLE_1 = JOY_BUTTON_PADDLE1,
	LEFT_PADDLE_1 = JOY_BUTTON_PADDLE2,
	RIGHT_PADDLE_2 = JOY_BUTTON_PADDLE3,
	LEFT_PADDLE_2 = JOY_BUTTON_PADDLE4,
}
#endregion

#region Constants
## How far right each position is, counted from the left. The top and bottom ones are level.
const COLUMNS: Dictionary[Position, int] = {
	Position.LEFT_TRIGGER: 0, Position.LEFT_SHOULDER: 0,
	Position.LEFT_PADDLE_1: 1, Position.LEFT_PADDLE_2: 1, Position.LEFT_STICK: 1,
	Position.SELECT: 2, Position.TOUCHPAD: 3, Position.EXTRA: 3, Position.START: 4,
	Position.RIGHT_STICK: 5, Position.LEFT: 6, Position.BOTTOM: 7, Position.TOP: 7, Position.RIGHT: 8,
	Position.RIGHT_PADDLE_1: 8, Position.RIGHT_PADDLE_2: 8,
	Position.RIGHT_SHOULDER: 9, Position.RIGHT_TRIGGER: 9,
}
#endregion

#region Exports
## Where the button is on the controller.
@export var position: Position = Position.BOTTOM
## What prompts call it, such as "A" or "Start".
@export var label: String = ""
## Its picture: 16 pixels tall, with two frames side by side, the button up and then pressed.
@export var icon: Texture2D = null
## What it does until the player changes it, such as "confirm". Leave empty for nothing.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var starting_action: StringName = &""
#endregion

#region Public Functions
func column() -> int:
	return COLUMNS[position]
#endregion
