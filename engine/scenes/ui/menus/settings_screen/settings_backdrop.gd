class_name SettingsBackdrop
extends Control
## The black behind the settings screen. It can have a framed window in it, where the game
## itself shows through. That's the real game and not a copy, so it looks just as it will
## in play. It still catches every click, so nothing behind it can be clicked.

#region Constants
## How far the frame's line is inside its edge, in pixels.
const FRAME_INSET: int = 1
#endregion

#region Variables
## Where the window is, or an empty rectangle for none.
var window: Rect2 = Rect2():
	set(value):
		if window == value:
			return
		window = value
		queue_redraw()
## Whether the game shows through the window. If not, the window is black inside its frame.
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
## The menus' frame, with nothing inside it.
func _empty_frame() -> StyleBox:
	var frame: StyleBox = get_theme_stylebox(&"panel", MenuStyle.VARIATION_FRAME).duplicate()
	frame.set(&"draw_center", false)
	return frame
#endregion
