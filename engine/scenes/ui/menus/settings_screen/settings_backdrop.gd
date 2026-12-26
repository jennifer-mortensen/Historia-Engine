class_name SettingsBackdrop
extends Control
## The black behind the settings screen. It can have a framed window in it, where the game
## itself shows through. That's the real game and not a copy, so it looks just as it will
## in play. It still catches every click, so nothing behind it can be clicked. When there's no
## game to show, such as on the title screen, the window has a TV station's color bars instead.

#region Constants
## How far the frame's line is inside its edge, in pixels.
const FRAME_INSET: int = 1
## The color bars, from left to right: the palette's nearest to a real test pattern's.
const BARS: Array[StringName] = [&"ash_2", &"olive_3", &"teal_3", &"green_2", &"magenta_2",
	&"red_2", &"indigo_1"]
## The strip under them, for judging contrast and brightness.
const GREYS: Array[StringName] = [&"black_1", &"grey_1", &"grey_2", &"grey_3"]
## How much of the window's height the bars take. The strip takes the rest.
const BARS_HEIGHT: float = 0.7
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
	var bars: Rect2 = area
	bars.size.y = roundf(area.size.y * BARS_HEIGHT)
	_draw_stripes(bars, BARS)
	_draw_stripes(Rect2(area.position.x, bars.end.y, area.size.x, area.end.y - bars.end.y), GREYS)


## Fills an area with side-by-side stripes, all as near the same width as whole pixels allow.
func _draw_stripes(area: Rect2, colors: Array[StringName]) -> void:
	for index in colors.size():
		var left: float = roundf(area.size.x * index / colors.size())
		var right: float = roundf(area.size.x * (index + 1) / colors.size())
		draw_rect(Rect2(area.position.x + left, area.position.y, right - left, area.size.y),
			Palette.color_of(colors[index]))


## The menus' frame, with nothing inside it.
func _empty_frame() -> StyleBox:
	var frame: StyleBox = get_theme_stylebox(&"panel", MenuStyle.VARIATION_FRAME).duplicate()
	frame.set(&"draw_center", false)
	return frame
#endregion
