class_name SettingsBackdrop
extends Control
## The black behind the settings screen. It can have a framed window in it, where the game
## itself shows through. That's the real game and not a copy, so it looks just as it will
## in play. It still catches every click, so nothing behind it can be clicked. When there's no
## game to show, such as on the title screen, the window has a TV station's color bars instead.

#region Constants
## How far the frame's line is inside its edge, in pixels.
const FRAME_INSET: int = 1
## The test pattern is the SMPTE color bars that US stations broadcast. It stands for something
## on the TV, not in the game, so its colors are the real ones and not the palette's.
## The levels below are parts of full brightness. Black is a touch above 0, as in a real
## signal, so there's room for something darker.
const BLACK: Color = Color(0.02, 0.02, 0.02)
## The tall bars, from left to right: grey, yellow, cyan, green, magenta, red and blue, all at
## 75%. For judging Hue and Saturation.
const BARS: Array[Color] = [Color(0.75, 0.75, 0.75), Color(0.75, 0.75, 0.0),
	Color(0.0, 0.75, 0.75), Color(0.0, 0.75, 0.0), Color(0.75, 0.0, 0.75),
	Color(0.75, 0.0, 0.0), Color(0.0, 0.0, 0.75)]
## The thin row under them: the bars that have blue in them, in reverse order, with black
## between. Seen in blue alone, each matches the bar above it when Hue and Saturation are right.
const REVERSED_BARS: Array[Color] = [Color(0.0, 0.0, 0.75), BLACK, Color(0.75, 0.0, 0.75),
	BLACK, Color(0.0, 0.75, 0.75), BLACK, Color(0.75, 0.75, 0.75)]
## The bottom row: a dark blue (-I), full white, a dark purple (+Q), black, the three PLUGE
## bars, and black. The blue and purple are the signal's own color axes. White is for judging
## Contrast. The PLUGE bars are darker than black, black, and lighter than black: Brightness is
## right when the first can't be seen and the last only just can.
const BOTTOM_ROW: Array[Color] = [Color8(0, 33, 76), Color.WHITE, Color8(50, 0, 106), BLACK,
	Color(0.0, 0.0, 0.0), BLACK, Color(0.06, 0.06, 0.06), BLACK]
## How wide each part of the bottom row is, in bars. The PLUGE bars are all under the red bar.
const BOTTOM_WIDTHS: Array[float] = [1.25, 1.25, 1.25, 1.25, 1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0, 1.0]
## How much of the window's height the tall bars and the thin row take. The bottom row takes
## the rest.
const BARS_HEIGHT: float = 0.67
const REVERSED_HEIGHT: float = 0.08
#endregion

#region Variables
## Where the window is, or an empty rectangle for none.
var window: Rect2 = Rect2():
	set(value):
		if window == value:
			return
		window = value
		queue_redraw()
## Whether the game shows through the window. If not, the window shows the color bars.
## TODO: Maybe show a still picture of an area instead, once there are finished ones to pick from.
var shows_game: bool = true:
	set(value):
		shows_game = value
		queue_redraw()
#endregion

#region Engine Callbacks
func _draw() -> void:
	if not window.has_area() or not shows_game:
		draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
		if window.has_area():
			_draw_color_bars(window.grow(-FRAME_INSET))
			draw_style_box(_empty_frame(), window)
		return
	# The frame's line is just inside its edge, so the black comes in to meet it.
	var hole: Rect2 = window.grow(-FRAME_INSET)
	draw_rect(Rect2(0, 0, size.x, hole.position.y), Color.BLACK)
	draw_rect(Rect2(0, hole.end.y, size.x, size.y - hole.end.y), Color.BLACK)
	draw_rect(Rect2(0, hole.position.y, hole.position.x, hole.size.y), Color.BLACK)
	draw_rect(Rect2(hole.end.x, hole.position.y, size.x - hole.end.x, hole.size.y), Color.BLACK)
	draw_style_box(_empty_frame(), window)
#endregion

#region Private Functions
func _draw_color_bars(area: Rect2) -> void:
	var even: Array[float] = []
	even.resize(BARS.size())
	even.fill(1.0)
	var reversed_top: float = roundf(area.size.y * BARS_HEIGHT)
	var bottom_top: float = roundf(area.size.y * (BARS_HEIGHT + REVERSED_HEIGHT))
	_draw_row(area, 0.0, reversed_top, BARS, even)
	_draw_row(area, reversed_top, bottom_top, REVERSED_BARS, even)
	_draw_row(area, bottom_top, area.size.y, BOTTOM_ROW, BOTTOM_WIDTHS)


## Fills the part of an area from top to bottom (counted from the area's top) with side-by-side
## colors. widths is how wide each is, in bars, as near as whole pixels allow.
func _draw_row(area: Rect2, top: float, bottom: float, colors: Array[Color], widths: Array[float]) -> void:
	var bar_width: float = area.size.x / BARS.size()
	var start: float = 0.0
	for index: int in colors.size():
		var end: float = start + widths[index]
		var left: float = roundf(start * bar_width)
		var right: float = roundf(end * bar_width)
		draw_rect(Rect2(area.position + Vector2(left, top), Vector2(right - left, bottom - top)), colors[index])
		start = end


## The menus' frame, with nothing inside it.
func _empty_frame() -> StyleBox:
	var frame: StyleBox = get_theme_stylebox(&"panel", MenuStyle.VARIATION_FRAME).duplicate()
	frame.set(&"draw_center", false)
	return frame
#endregion
