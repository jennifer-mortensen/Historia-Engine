class_name BarOverlay
extends TvOverlay
## Shows the selected control at the bottom: its name, and a row of bars, tall up to the
## current value. Hue and Balance have a marker instead, because more of either means nothing.

#region Constants
## A marker made of two bars: how wide it is in all, and each of its bars.
const DOUBLE_MARKER_WIDTH: int = 8
const DOUBLE_MARKER_BAR_WIDTH: int = 3
## How wide a large marker is.
const LARGE_MARKER_WIDTH: int = 6
## How far the middle of the bars is above the bottom: enough for the tallest bars, and a gap.
const ROW_BOTTOM: int = 16
## The space between the text and the bars. Letters such as g and p hang 3 pixels into it.
const TEXT_GAP: int = 6
## The space between the bars and the letters at the ends of a bar.
const END_GAP: int = 2
## The space between a name and its choice, such as Warm, when they share a line.
const CHOICE_GAP: int = 16
## The letters at the ends of the Balance bar.
const BALANCE_LOW_TEXT: String = "L"
const BALANCE_HIGH_TEXT: String = "R"
#endregion

#region Exports
@export var shows_number: bool = true
## The bars' color, for any control without its own below.
@export var bar_color: Color = Color.WHITE
## A bar color for some controls, by setting, such as contrast.
@export var bar_colors: Dictionary[StringName, Color] = {}
## How tall the bars are, in pixels: up to the current value, and after it.
@export_range(2, 18, 2) var tall_height: int = 16
@export_range(2, 18, 2) var short_height: int = 6
## How many bars there are. None are tall at 0, and all of them are at the highest value. Hue
## and Balance have one more if this is even, so their marker can sit in the middle.
@export_range(1, 50) var bar_count: int = 25
@export_range(1, 8) var bar_width: int = 4
## How far apart bars are, from one's left edge to the next's.
@export_range(2, 12) var bar_spacing: int = 10

@export_group("Hue")
## The Hue bar's colors from left to right, each covering an equal share of it. Leave empty
## for one color all the way across.
@export var hue_colors: PackedColorArray = []
## Whether the marker is two thin bars side by side, rather than one large one.
@export var double_marker: bool = false
## Letters at the two ends of the Hue bar, such as R and G. Leave empty for none.
@export var hue_low_text: String = ""
@export var hue_low_color: Color = Color.WHITE
@export var hue_high_text: String = ""
@export var hue_high_color: Color = Color.WHITE
#endregion

#region Engine Callbacks
func _draw() -> void:
	_draw_selected()
#endregion

#region Private Functions
## Draws the selected control, or the reset's name, at the bottom.
func _draw_selected() -> void:
	var middle: int = area.end.y - ROW_BOTTOM
	var row_baseline: int = middle + ceili(FONT_SIZE / 2.0)
	if not _choice_names(selected).is_empty():
		_draw_choice(row_baseline)
		return
	var baseline: int = middle - tall_height / 2 - TEXT_GAP
	_draw_centered_text(_name_of(selected), baseline, FONT, _name_color(selected))
	if selected == RESET:
		return
	var count: int = bar_count
	if _has_marker(selected) and count % 2 == 0:
		count += 1
	var width: int = _row_width(count)
	var left: int = int(area.get_center().x - width / 2.0)
	_draw_bars(selected, Vector2i(left, middle), count, tall_height, short_height,
		LARGE_MARKER_WIDTH)
	if shows_number:
		var number: String = str(_value_of(selected))
		_draw_text(number, left + width - _text_width(number, FONT), baseline, FONT, text_color)
	if selected == Settings.HUE:
		_draw_end_texts(left, width, row_baseline, baseline, hue_low_text, hue_low_color, hue_high_text, hue_high_color)
	elif selected == Settings.BALANCE:
		_draw_end_texts(left, width, row_baseline, baseline, BALANCE_LOW_TEXT, text_color, BALANCE_HIGH_TEXT, text_color)


## Hue and Balance turn from one end to the other, rather than filling up.
static func _has_marker(control: StringName) -> bool:
	return control in [Settings.HUE, Settings.BALANCE]


## Draws letters at the two ends of a bar that starts at left. If they don't fit beside it,
## they go above its ends instead, on the name's line.
func _draw_end_texts(left: int, width: int, baseline: int, name_baseline: int, low_text: String,
		low_color: Color, high_text: String, high_color: Color) -> void:
	var low_left: int = left - END_GAP - _text_width(low_text, FONT)
	var high_left: int = left + width + END_GAP
	# Each letter's outline sticks out by a pixel.
	if low_left - 1 < area.position.x or high_left + _text_width(high_text, FONT) + 1 > area.end.x:
		low_left = left
		high_left = left + width - _text_width(high_text, FONT)
		baseline = name_baseline
	_draw_text(low_text, low_left, baseline, FONT, low_color)
	_draw_text(high_text, high_left, baseline, FONT, high_color)


## Draws the name and the TV's choice on one line. The name stays put as the choice changes.
func _draw_choice(baseline: int) -> void:
	var widest: int = 0
	for choice in _choice_names(selected):
		widest = maxi(widest, _text_width(choice, FONT))
	var title: String = _name_of(selected)
	var value_offset: int = _text_width(title, FONT) + CHOICE_GAP
	var left: int = int(area.get_center().x - (value_offset + widest) / 2.0)
	_draw_text(title, left, baseline, FONT, _name_color(selected))
	_draw_text(_choice_names(selected)[_value_of(selected)], left + value_offset, baseline, FONT, text_color)


func _row_width(count: int) -> int:
	return (count - 1) * bar_spacing + bar_width


## Draws a control's row of bars, count of them. start is its left end, halfway up it.
## marker_width is how wide a large marker is.
func _draw_bars(control: StringName, start: Vector2i, count: int, tall: int, short: int,
		marker_width: int) -> void:
	# Rounded up, so any value above 0 fills at least one bar.
	var filled: int = ceili(_value_of(control) * count / float(_highest_value_of(control)))
	var marker: int = maxi(filled - 1, 0) if _has_marker(control) else -1
	for i in count:
		if i == marker:
			continue
		var height: int = tall if marker < 0 and i < filled else short
		_draw_bar(Rect2(start.x + i * bar_spacing, start.y - height / 2, bar_width, height),
			_bar_color(control, i, count))
	if marker >= 0:
		_draw_marker(control, marker, count,
			Rect2(start.x + marker * bar_spacing, start.y - tall / 2, bar_width, tall), marker_width)


func _draw_bar(bar: Rect2, color: Color) -> void:
	draw_rect(bar.grow(1.0), OUTLINE)
	draw_rect(bar, color)


## Draws a Hue or Balance marker at a bar, in place of it. bar is where a tall one would go.
func _draw_marker(control: StringName, index: int, count: int, bar: Rect2, large_width: int) -> void:
	var color: Color = _bar_color(control, index, count)
	if double_marker:
		var extra: float = (DOUBLE_MARKER_WIDTH - bar.size.x) / 2.0
		var both: Rect2 = bar.grow_individual(extra, 0, extra, 0)
		var half: Rect2 = Rect2(both.position, Vector2(DOUBLE_MARKER_BAR_WIDTH, bar.size.y))
		_draw_bar(half, color)
		half.position.x = both.end.x - DOUBLE_MARKER_BAR_WIDTH
		_draw_bar(half, color)
		return
	# One large bar. Beside a change of color, its third away from the middle takes the color
	# next to it.
	var block: Rect2 = bar
	block.position.x -= floorf((large_width - bar.size.x) / 2.0)
	block.size.x = large_width
	_draw_bar(block, color)
	var outward: int = signi(index - count / 2)
	if outward == 0:
		return
	var outer: Rect2 = block
	outer.size.x = roundf(block.size.x / 3.0)
	if outward > 0:
		outer.position.x = block.end.x - outer.size.x
	draw_rect(outer, _bar_color(control, clampi(index + outward, 0, count - 1), count))


## The color of one bar in a control's row of count.
func _bar_color(control: StringName, index: int, count: int) -> Color:
	if control == Settings.HUE and not hue_colors.is_empty():
		# Measured at the bar's middle, so the colors are even on both sides.
		return hue_colors[int((index + 0.5) / count * hue_colors.size())]
	return bar_colors.get(control, bar_color)
#endregion
