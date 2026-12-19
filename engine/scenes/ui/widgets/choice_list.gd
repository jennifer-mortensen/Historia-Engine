@tool
class_name ChoiceList
extends ScrollList
## A ScrollList of ChoiceOptions, each drawn as a name and a control that changes its
## value: a CycleControl or a StepControl. Left, right, confirm and clicks on the
## control go to it. Clicking a name only selects it.

#region Public Functions
func menu_navigate(direction: Vector2i) -> void:
	if direction.x == 0:
		super(direction)
		return
	var option: ChoiceOption = selected_option() as ChoiceOption
	if option != null:
		option.control().move(option, direction.x)


## True if holding left or right should keep changing the selected option.
func repeats_sideways() -> bool:
	var option: ChoiceOption = selected_option() as ChoiceOption
	return option != null and option.control().repeats()
#endregion

#region Row Hooks
func _make_row() -> Control:
	return ChoiceRow.new()


func _show_option(row: Control, option: MenuOption, selected: bool) -> void:
	var choice_row: ChoiceRow = row as ChoiceRow
	choice_row.option = option
	choice_row.selected = selected
	choice_row.queue_redraw()


func _option_width(option: MenuOption) -> int:
	return ChoiceRow.width_for(self, option)
#endregion

#region Private Functions
## Clicking a row selects it. Clicking its control uses that too.
func _click(point: Vector2) -> void:
	var index: int = _option_at(point)
	if index < 0 or not _can_select(index):
		return
	_select(index)
	if not ChoiceRow.has_control(_options[index]):
		return
	var option: ChoiceOption = _options[index] as ChoiceOption
	var control_right: float = size.x - frame_padding - ChoiceRow.PADDING
	var x: float = point.x - (control_right - option.control().width(self, option))
	if x >= 0.0:
		option.control().click(option, x)
#endregion
