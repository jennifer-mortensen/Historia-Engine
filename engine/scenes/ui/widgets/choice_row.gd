@tool
class_name ChoiceRow
extends Control
## Draws one ChoiceOption: its name on the left, and its control on the right. It only
## draws; ChoiceList makes the rows and handles the player's input.

#region Constants
## The space at each end of the row, and between the name and the control.
const PADDING: int = Screen.UI_HALF_UNIT
#endregion

#region Variables
## The option to draw, or null for an empty row. An ordinary MenuOption is drawn as
## just its name.
var option: MenuOption = null
## True while the menu's selection bar is on this row.
var selected: bool = false
#endregion

#region Engine Callbacks
func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		queue_redraw()


func _draw() -> void:
	if option == null:
		return
	var variation: StringName = MenuStyle.text_variation(option.disabled, selected)
	MenuStyle.draw_text(self, option.text, PADDING, variation)
	if has_control(option):
		var choice_option: ChoiceOption = option as ChoiceOption
		choice_option.control().draw(self, choice_option, int(size.x) - PADDING, _value_variation(choice_option))
#endregion

#region Public Functions
## True if an option has a value to show and change.
static func has_control(for_option: MenuOption) -> bool:
	var choice_option: ChoiceOption = for_option as ChoiceOption
	return choice_option != null and not choice_option.choices.is_empty()


## How wide a row has to be to fit an option. canvas supplies the theme.
static func width_for(canvas: Control, for_option: MenuOption) -> int:
	var width: int = PADDING + MenuStyle.text_width(canvas, for_option.text) + PADDING
	if has_control(for_option):
		var choice_option: ChoiceOption = for_option as ChoiceOption
		width += choice_option.control().width(canvas, choice_option) + PADDING
	return width
#endregion

#region Private Functions
## The style for an option's value: in color, or white if it's switched off. A disabled
## option usually only greys its name, so its value still shows whether it's off.
func _value_variation(choice_option: ChoiceOption) -> StringName:
	if choice_option.has_grey_value():
		return MenuStyle.text_variation(true, selected)
	if choice_option.is_off():
		return MenuStyle.text_variation(false, selected)
	return MenuStyle.VARIATION_ACCENT
#endregion
