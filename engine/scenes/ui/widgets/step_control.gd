@tool
class_name StepControl
extends ChoiceControl
## Shows every step of a scale, such as a volume or speed, as a row of blocks between
## two white arrows. Left and right move one step, and stop at the ends. Clicking a block goes
## straight to it, and clicking an arrow moves one step.

#region Constants
const ARROW_WIDTH: int = MenuStyle.SIDE_ARROW_WIDTH
const BLOCK_SIZE: Vector2i = Vector2i(4, 8)
## How far apart blocks are, from one's left edge to the next's.
const BLOCK_SPACING: int = 6
## How tall a block is when it isn't filled.
const EMPTY_BLOCK_HEIGHT: int = 2
## Where the first block starts, from the control's left edge.
const BLOCKS_LEFT: int = ARROW_WIDTH + PADDING
#endregion

#region Public Functions
func width(_canvas: Control, option: ChoiceOption) -> int:
	var blocks_width: int = _block_count(option) * BLOCK_SPACING - (BLOCK_SPACING - BLOCK_SIZE.x)
	return BLOCKS_LEFT * 2 + blocks_width


func draw(row: Control, option: ChoiceOption, right: int, variation: StringName) -> void:
	var color: Color = row.get_theme_color(&"font_color", variation)
	var left: int = right - width(row, option)
	var arrow_color: Color = row.get_theme_color(&"font_color", MenuStyle.VARIATION_NORMAL)
	MenuStyle.draw_side_arrow(row, left, -1, arrow_color)
	MenuStyle.draw_side_arrow(row, right - ARROW_WIDTH, 1, arrow_color)

	var top: int = int((row.size.y - BLOCK_SIZE.y) / 2.0)
	var filled: int = option.current + 1 - _empty_steps(option)
	for i in _block_count(option):
		var height: int = BLOCK_SIZE.y if i < filled else EMPTY_BLOCK_HEIGHT
		var block_left: int = left + BLOCKS_LEFT + i * BLOCK_SPACING
		row.draw_rect(Rect2(block_left, top + BLOCK_SIZE.y - height, BLOCK_SIZE.x, height), color)


func move(option: ChoiceOption, direction: int) -> void:
	option.pick(clampi(option.current + direction, 0, option.choice_count() - 1))


func confirm(_option: ChoiceOption) -> void:
	pass  # Every step is already in view, so there's nothing to confirm.


func click(_canvas: Control, option: ChoiceOption, x: float) -> void:
	var block: int = floori((x - BLOCKS_LEFT) / BLOCK_SPACING)
	if block < 0:
		move(option, -1)
	elif block >= _block_count(option):
		move(option, 1)
	else:
		option.pick(block + _empty_steps(option))


func play_change_sound(direction: int, bus: StringName) -> void:
	UiSounds.play(UiSoundBank.SLIDER if direction > 0 else UiSoundBank.SLIDER_DOWN, bus)


func repeats() -> bool:
	return true


## The blocks are in the accent color, unless the option is disabled.
func value_variation(option: ChoiceOption, name_variation: StringName) -> StringName:
	return name_variation if option.disabled else MenuStyle.VARIATION_ACCENT
#endregion

#region Private Functions
func _block_count(option: ChoiceOption) -> int:
	return option.choice_count() - _empty_steps(option)


## How many choices have no block of their own: 1 if the scale starts empty, or 0.
func _empty_steps(option: ChoiceOption) -> int:
	return 1 if option.starts_empty else 0
#endregion
