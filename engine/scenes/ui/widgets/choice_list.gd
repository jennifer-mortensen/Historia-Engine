@tool
class_name ChoiceList
extends ScrollList
## A ScrollList of ChoiceOptions, each drawn as a name and a control that changes its
## value: a CycleControl or a StepControl. Left, right, confirm and clicks on the
## control go to it. Clicking a name only selects it. An option with no value, such as one
## that opens a screen, works as in any other list.

#region Exports
## The name of this list's tab, when it's one section of a screen with SectionTabs.
## Leave empty to use the node's name.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var section_name: StringName = &""
## Whether the player can reset this whole section at once. Turn it off if a row of presets
## already does that.
@export var can_reset_section: bool = true
#endregion

#region Variables
## True after a left or right move that shouldn't repeat while the direction is held, so
## most values change once per press.
var _sideways_is_done: bool = false
#endregion

#region Public Functions
## The name of this list's tab.
func get_section_name() -> String:
	return str(name) if section_name.is_empty() else GameText.line(section_name)


func menu_navigate(direction: Vector2i) -> void:
	_sideways_is_done = direction.x != 0 and not repeats_sideways()
	if direction.x == 0:
		super(direction)
		return
	var option: ChoiceOption = selected_option() as ChoiceOption
	if option != null:
		option.control().move(option, direction.x)


## Called by MenuStack: a held direction waits after a sideways move that doesn't repeat.
func menu_is_busy() -> bool:
	return _sideways_is_done or super()


## True if holding left or right should keep changing the selected option.
func repeats_sideways() -> bool:
	var option: ChoiceOption = selected_option() as ChoiceOption
	return option != null and option.control().repeats()
#endregion

#region Hooks
func _make_row() -> Control:
	return ChoiceRow.new()


func _show_option(row: Control, option: MenuOption, selected: bool) -> void:
	var choice_row: ChoiceRow = row as ChoiceRow
	choice_row.option = option
	choice_row.selected = selected
	choice_row.queue_redraw()


func _option_width(option: MenuOption) -> int:
	return ChoiceRow.width_for(self, option)


## Clicking a row selects it. Clicking its control uses that too: the row says where
## its control is.
func _click_option(index: int, row: Control, point: Vector2) -> void:
	if not can_select(index):
		return
	if not get_option(index) is ChoiceOption:
		super(index, row, point)
		return
	# Asked before selecting, while the row still shows this option.
	var x: float = (row as ChoiceRow).control_x_at(point)
	select(index)
	var option: ChoiceOption = get_option(index) as ChoiceOption
	if option != null and x >= 0.0:
		option.control().click(row, option, x)
#endregion
