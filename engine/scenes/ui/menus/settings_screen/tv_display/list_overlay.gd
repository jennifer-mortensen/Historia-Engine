class_name ListOverlay
extends TvOverlay
## Shows every picture control at once as a plain list of names and numbers, as on a studio
## monitor. It shows nothing for sound, which comes out of speakers with their own dials: see TvDisplay.

#region Constants
## How far apart rows are, from one's top to the next's.
const ROW_HEIGHT: int = 13
## How far in from each side the names start and the numbers end, as a share of the screen.
const SIDE_MARGIN: float = 0.15
#endregion

#region Exports
@export var selected_color: Color = Color.YELLOW
## For a control the TV doesn't have.
@export var unavailable_color: Color = Color.BLUE
#endregion

#region Engine Callbacks
func _draw() -> void:
	var rows: Array[StringName] = Settings.PICTURE_CONTROLS.duplicate()
	rows.append(RESET)
	var height: int = (rows.size() - 1) * ROW_HEIGHT + SMALL_FONT_SIZE
	var baseline: int = int(area.get_center().y - height / 2.0) + SMALL_FONT_SIZE
	var left: int = roundi(size.x * SIDE_MARGIN)
	var right: int = roundi(size.x * (1.0 - SIDE_MARGIN))
	for row in rows:
		var color: Color = _color_of(row)
		_draw_text(_name_of(row), left, baseline, SMALL_FONT, color)
		var value: String = _value_text(row)
		_draw_text(value, right - _text_width(value, SMALL_FONT), baseline, SMALL_FONT, color)
		baseline += ROW_HEIGHT
#endregion

#region Hooks
func shows(what: StringName) -> bool:
	return what in [&"", RESET] or what in Settings.PICTURE_CONTROLS
#endregion

#region Private Functions
func _color_of(row: StringName) -> Color:
	if row != RESET and not Settings.has_tv_control(row):
		return unavailable_color
	return selected_color if row == selected else text_color


func _value_text(row: StringName) -> String:
	if row == RESET or not Settings.has_tv_control(row):
		return ""
	return _color_temp_name() if row == Settings.COLOR_TEMP else str(_value_of(row))
#endregion
