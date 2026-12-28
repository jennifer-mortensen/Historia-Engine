@tool
class_name ChoiceRow
extends Control
## Draws one ChoiceOption: its name on the left, and its control on the right. It only
## draws, and says where its control is; ChoiceList makes the rows and handles the
## player's input.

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
	var variation: StringName = MenuStyle.option_variation(option, selected)
	MenuStyle.draw_text(self, option.get_text(), PADDING, variation)
	if has_control(option):
		var choice_option: ChoiceOption = option as ChoiceOption
		var control: ChoiceControl = choice_option.control()
		control.draw(self, choice_option, _control_right(), control.value_variation(choice_option, variation))
#endregion

#region Public Functions
## True if an option has a value to show and change.
static func has_control(for_option: MenuOption) -> bool:
	var choice_option: ChoiceOption = for_option as ChoiceOption
	return choice_option != null and choice_option.choice_count() > 0


## How wide a row has to be to fit an option. canvas supplies the theme.
static func width_for(canvas: Control, for_option: MenuOption) -> int:
	var width: int = PADDING + MenuStyle.text_width(canvas, for_option.get_text()) + PADDING
	if has_control(for_option):
		var choice_option: ChoiceOption = for_option as ChoiceOption
		width += choice_option.control().width(canvas, choice_option) + PADDING
	return width


## Where a point (in this row's coordinates) is on the control, measured from the
## control's left edge. -1 if the point isn't on the control, or there isn't one.
func control_x_at(point: Vector2) -> float:
	if option == null or not has_control(option):
		return -1.0
	var choice_option: ChoiceOption = option as ChoiceOption
	var x: float = point.x - (_control_right() - choice_option.control().width(self, choice_option))
	return x if x >= 0.0 else -1.0
#endregion

#region Private Functions
## Where the control's right edge is.
func _control_right() -> int:
	return int(size.x) - PADDING
#endregion
