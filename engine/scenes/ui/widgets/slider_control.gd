@tool
class_name SliderControl
extends ChoiceControl
## Shows a scale with many steps, such as 0 to 50, as its number and a long bar between two
## white arrows. Left and right move one step, and stop at the ends. Clicking the bar goes
## straight to that step, and clicking an arrow moves one step.
## The choices are the numbers, in order, and the first one shows as an empty bar.

#region Constants
const ARROW_WIDTH: int = MenuStyle.SIDE_ARROW_WIDTH
## The same for every slider. At 50, a 0 to 50 slider moves exactly one pixel per step.
const BAR_WIDTH: int = 50
const BAR_HEIGHT: int = 8
## How tall the bar is past the current step.
const EMPTY_HEIGHT: int = 2
## How far the middle's mark sticks out above and below the bar, so it shows on a full one.
const MIDDLE_OVERHANG: int = 1
#endregion

#region Public Functions
func width(canvas: Control, option: ChoiceOption) -> int:
	return _number_width(canvas, option) + PADDING + _slider_width()


func draw(row: Control, option: ChoiceOption, right: int, variation: StringName) -> void:
	var color: Color = row.get_theme_color(&"font_color", variation)
	var arrow_color: Color = row.get_theme_color(&"font_color", MenuStyle.VARIATION_NORMAL)
	var left: int = right - _slider_width()
	var number: String = option.current_text()
	MenuStyle.draw_text(row, number, left - PADDING - MenuStyle.text_width(row, number), variation)
	MenuStyle.draw_side_arrow(row, left, -1, arrow_color)
	MenuStyle.draw_side_arrow(row, right - ARROW_WIDTH, 1, arrow_color)

	var bar_left: int = left + ARROW_WIDTH + PADDING
	var bottom: int = int((row.size.y + BAR_HEIGHT) / 2.0)
	var filled: int = roundi(BAR_WIDTH * option.current / float(_last_step(option)))
	row.draw_rect(Rect2(bar_left, bottom - EMPTY_HEIGHT, BAR_WIDTH, EMPTY_HEIGHT), color)
	row.draw_rect(Rect2(bar_left, bottom - BAR_HEIGHT, filled, BAR_HEIGHT), color)
	if option.marks_middle:
		# White like the arrows, but grey with the rest of a disabled slider.
		row.draw_rect(Rect2(bar_left + floori(BAR_WIDTH / 2.0), bottom - BAR_HEIGHT - MIDDLE_OVERHANG,
			1, BAR_HEIGHT + MIDDLE_OVERHANG * 2), color if option.disabled else arrow_color)


func move(option: ChoiceOption, direction: int) -> void:
	option.pick(clampi(option.current + direction, 0, _last_step(option)))


func confirm(_option: ChoiceOption) -> void:
	pass  # The whole scale is already in view, so there's nothing to confirm.


func click(option: ChoiceOption, x: float) -> void:
	var on_bar: float = x - _bar_left_of(option)
	if on_bar < 0.0:
		if on_bar >= -(ARROW_WIDTH + PADDING):
			move(option, -1)
	elif on_bar > BAR_WIDTH:
		move(option, 1)
	else:
		option.pick(roundi(on_bar / BAR_WIDTH * _last_step(option)))


func play_change_sound(direction: int, bus: StringName) -> void:
	UiSounds.play(UiSoundBank.SLIDER if direction > 0 else UiSoundBank.SLIDER_DOWN, bus)


func repeats() -> bool:
	return true


## The slider is in the accent color, like a StepControl's blocks, unless it's disabled.
func value_variation(option: ChoiceOption, name_variation: StringName) -> StringName:
	return name_variation if option.disabled else MenuStyle.VARIATION_ACCENT
#endregion

#region Private Functions
func _last_step(option: ChoiceOption) -> int:
	return maxi(option.choices.size() - 1, 1)


## The bar and its arrows, without the number.
func _slider_width() -> int:
	return (ARROW_WIDTH + PADDING) * 2 + BAR_WIDTH


func _number_width(canvas: Control, option: ChoiceOption) -> int:
	var widest: int = 0
	for choice in option.choices:
		widest = maxi(widest, MenuStyle.text_width(canvas, choice))
	return widest


## Where the bar starts, from the control's left edge. The option's list supplies the theme.
func _bar_left_of(option: ChoiceOption) -> int:
	return _number_width(option.get_parent() as Control, option) + PADDING + ARROW_WIDTH + PADDING
#endregion
