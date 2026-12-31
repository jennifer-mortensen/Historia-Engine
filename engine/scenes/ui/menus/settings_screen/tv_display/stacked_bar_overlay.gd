class_name StackedBarOverlay
extends BarOverlay
## A BarOverlay that shows every picture control at once, names on the left, until one is selected.
## Then it hides the rest, and shows that one at the bottom.

#region Constants
## Fewer than a control has by itself, to leave room for the names.
const STACK_BAR_COUNT: int = 25
const STACK_TALL_HEIGHT: int = 10
const STACK_SHORT_HEIGHT: int = 4
const STACK_MARKER_WIDTH: int = 3
## How far apart rows are, from one's middle to the next's.
const STACK_ROW_HEIGHT: int = 16
## The space between the longest name and the bars.
const NAME_GAP: int = 8
#endregion

#region Exports
## The reset's name, while it's the one selected.
@export var selected_color: Color = Color.WHITE
#endregion

#region Engine Callbacks
func _draw() -> void:
	if selected == RESET or selected.is_empty():
		_draw_stack()
	else:
		_draw_selected()
#endregion

#region Hooks
func shows(_what: StringName) -> bool:
	return true
#endregion

#region Private Functions
func _draw_stack() -> void:
	var rows: Array[StringName] = Settings.PICTURE_CONTROLS.duplicate()
	rows.append(RESET)
	var name_width: int = 0
	for row in rows:
		name_width = maxi(name_width, _text_width(_name_of(row), SMALL_FONT))
	var width: int = name_width + NAME_GAP + _row_width(STACK_BAR_COUNT)
	var left: int = int(area.get_center().x - width / 2.0)
	var bars_left: int = left + name_width + NAME_GAP
	var middle: int = int(area.get_center().y - (rows.size() - 1) * STACK_ROW_HEIGHT / 2.0)
	for row in rows:
		var baseline: int = middle + ceili(SMALL_FONT_SIZE / 2.0)
		var color: Color = selected_color if row == selected else text_color
		_draw_text(_name_of(row), left, baseline, SMALL_FONT, color)
		if row == Settings.COLOR_TEMP:
			_draw_text(_choice_name(Settings.COLOR_TEMP), bars_left, baseline, SMALL_FONT, text_color)
		elif row != RESET:
			_draw_bars(row, Vector2i(bars_left, middle), STACK_BAR_COUNT, STACK_TALL_HEIGHT,
				STACK_SHORT_HEIGHT, STACK_MARKER_WIDTH)
		middle += STACK_ROW_HEIGHT
#endregion
