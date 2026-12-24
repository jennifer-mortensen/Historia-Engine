class_name TvBar
extends Control
## Draws a TV's own picture-control display: the control's name, its number, and a row of
## bars, one for every two values, tall up to the current one. It only draws, and says
## which value a point is on.

#region Constants
## Thin letters and digits, like the ones a TV draws. It has no other characters.
const FONT: Font = preload("res://assets/fonts/tv_text.fnt")
## The size the font is drawn at. It has no other.
const FONT_SIZE: int = 13
## The space the font leaves after each letter.
const LETTER_GAP: int = 2
const VALUES_PER_BAR: int = 2
const BAR_COUNT: int = Settings.MAX_TV_CONTROL / VALUES_PER_BAR
const BAR_WIDTH: int = 4
## How far apart bars are, from one's left edge to the next's.
const BAR_SPACING: int = 10
## A Tint marker made of two bars: how wide it is in all, each of its bars, and how wide it
## is as one solid block.
const MARKER_WIDTH: int = 8
const MARKER_BAR_WIDTH: int = 3
const SOLID_MARKER_WIDTH: int = 6
const ROW_WIDTH: int = BAR_COUNT * BAR_SPACING - (BAR_SPACING - BAR_WIDTH)
## How far the middle of the bars is above the bottom of the safe area.
const ROW_BOTTOM: int = 10
## The space between the text and the bars. Letters such as g and p hang 3 pixels into it.
const TEXT_GAP: int = 6
## The space between the bars and the letters at the ends of the Tint bar.
const END_GAP: int = 7
## Goes round the text and every bar, so they can be seen over anything. The bars are far
## enough apart that the game still shows between them.
const OUTLINE: Color = Color.BLACK
#endregion

#region Variables
var _setting: StringName = &""
var _title: String = ""
var _value: int = 0
var _style: TvDisplayStyle = null
#endregion

#region Engine Callbacks
func _draw() -> void:
	if _style == null:
		return
	var row: Vector2i = _row_position()
	for i in BAR_COUNT:
		# Measured at the bar's middle, so the colors are even on both sides.
		var color: Color = _style.color_at(_setting, (i + 0.5) / BAR_COUNT)
		for bar in _bar_rects(i, row):
			draw_rect(bar.grow(1.0), OUTLINE)
			draw_rect(bar, color)
	var baseline: int = row.y - _style.tall_height / 2 - TEXT_GAP
	var number: String = str(_value)
	_draw_text(_title, int((size.x - _text_width(_title)) / 2.0), baseline, _style.text_color)
	_draw_text(number, row.x + ROW_WIDTH - _text_width(number), baseline, _style.text_color)
	if _setting == Settings.TV_TINT:
		var end_baseline: int = row.y + ceili(FONT_SIZE / 2.0)
		_draw_text(_style.tint_low_text, row.x - END_GAP - _text_width(_style.tint_low_text),
			end_baseline, _style.tint_low_color)
		_draw_text(_style.tint_high_text, row.x + ROW_WIDTH + END_GAP, end_baseline,
			_style.tint_high_color)
#endregion

#region Public Functions
## Shows a control. setting is its name in Settings, and title its name on screen.
func show_control(setting: StringName, title: String, value: int, style: TvDisplayStyle) -> void:
	_setting = setting
	_title = title.to_upper() if style.all_capitals else title
	_value = value
	_style = style
	queue_redraw()


## The value at a point, or -1 if it isn't on the bars.
func value_at(point: Vector2) -> int:
	var from_row: Vector2 = point - Vector2(_row_position())
	if _style == null or absf(from_row.y) > _style.tall_height / 2.0:
		return -1
	# A little past either end still counts, so 0 can be clicked too.
	if from_row.x < -BAR_SPACING or from_row.x > ROW_WIDTH + BAR_SPACING:
		return -1
	return clampi(ceili(from_row.x * VALUES_PER_BAR / BAR_SPACING), 0, Settings.MAX_TV_CONTROL)
#endregion

#region Private Functions
## The left end of the row of bars, halfway up it.
func _row_position() -> Vector2i:
	return Vector2i(int((size.x - ROW_WIDTH) / 2.0),
		int((size.y + Screen.SIZE_SAFE_AREA.y) / 2.0) - ROW_BOTTOM)


## What to draw for one bar: itself, or the two bars or solid block of a Tint marker, which
## are centred on it. row is where the row of bars starts.
func _bar_rects(index: int, row: Vector2i) -> Array[Rect2]:
	var is_tall: bool = _is_tall(index)
	var height: int = _style.tall_height if is_tall else _style.short_height
	var bar: Rect2 = Rect2(row.x + index * BAR_SPACING, row.y - height / 2, BAR_WIDTH, height)
	if _setting != Settings.TV_TINT or not is_tall or _style.tint_marker_bars == 1:
		return [bar]
	var marker_width: int = SOLID_MARKER_WIDTH if _style.tint_marker_solid else MARKER_WIDTH
	var extra: int = (marker_width - BAR_WIDTH) / 2
	var block: Rect2 = bar.grow_individual(extra, 0, extra, 0)
	if _style.tint_marker_solid:
		return [block]
	var left: Rect2 = Rect2(block.position, Vector2(MARKER_BAR_WIDTH, height))
	var right: Rect2 = left
	right.position.x = block.end.x - MARKER_BAR_WIDTH
	return [left, right]


## Every bar up to the value is tall, except for Tint: more tint means nothing, so only
## the marker at the value is. A bar fills at the first of its two values, so the middle
## value reaches the middle bar.
func _is_tall(index: int) -> bool:
	var filled: int = ceili(_value / float(VALUES_PER_BAR))
	if _setting == Settings.TV_TINT:
		return index == maxi(filled - 1, 0)
	return index < filled


func _text_width(text: String) -> int:
	if text.is_empty():
		return 0
	return int(FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x) - LETTER_GAP


func _draw_text(text: String, left: int, baseline: int, color: Color) -> void:
	for x in [-1, 0, 1]:
		for y in [-1, 0, 1]:
			if x != 0 or y != 0:
				draw_string(FONT, Vector2(left + x, baseline + y), text, HORIZONTAL_ALIGNMENT_LEFT,
					-1, FONT_SIZE, OUTLINE)
	draw_string(FONT, Vector2(left, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color)
#endregion
