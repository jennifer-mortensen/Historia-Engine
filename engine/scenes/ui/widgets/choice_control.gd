@tool
@abstract
class_name ChoiceControl
extends RefCounted
## How a ChoiceOption's value looks, and how the player changes it. ChoiceRow draws
## with it, and ChoiceList passes the player's input to it. It remembers nothing
## itself: the option holds the value.

#region Constants
## The space between the parts of a control.
const PADDING: int = Screen.UI_HALF_UNIT
#endregion

#region Public Functions
## The width the control needs, whatever its value. canvas supplies the theme.
@abstract func width(canvas: Control, option: ChoiceOption) -> int


## Draws the control on a row, with its right edge at right. Call it from the row's
## _draw. variation is one of MenuStyle's text styles.
@abstract func draw(row: Control, option: ChoiceOption, right: int, variation: StringName) -> void


## The player pressed left (-1) or right (1).
@abstract func move(option: ChoiceOption, direction: int) -> void


## The player pressed confirm.
@abstract func confirm(option: ChoiceOption) -> void


## The player clicked the control. x is measured from its left edge. canvas supplies the theme.
@abstract func click(canvas: Control, option: ChoiceOption, x: float) -> void


## Plays the sound for a change the player made. direction is 1 if the choice went up the
## list, or -1 if it went down. bus is the audio bus to play it on.
@abstract func play_change_sound(direction: int, bus: StringName) -> void


## True if holding left or right should keep changing the value.
@abstract func repeats() -> bool


## The text style to draw the value in. name_variation is the style of the option's name:
## by default the value matches it, so the whole row looks the same.
func value_variation(_option: ChoiceOption, name_variation: StringName) -> StringName:
	return name_variation
#endregion
