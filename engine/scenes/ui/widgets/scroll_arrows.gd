@tool
class_name ScrollArrows
extends Control
## The ▲ and ▼ that show a ScrollList has more options than fit. The list makes one,
## stretched over itself, and tells it what to show; this only draws.

#region Enums
## BESIDE is a pair outside the frame's right side, always shown. ON_FRAME is one on
## the frame's top edge and one on its bottom edge, each shown only while there's more
## to see that way.
enum Placement { BESIDE, ON_FRAME, NONE }
#endregion

#region Config Parameters
## The gap between the frame's right edge and the arrows.
const GAP: int = Screen.UI_HALF_UNIT
## How many pixel rows tall an arrow is. Its widest line is twice this, minus one.
const HEIGHT: int = 4
## The gap between the ▲ and the ▼, in pixels.
const SPACING: int = 4
#endregion

#region Variables
var placement: Placement = Placement.BESIDE:
	set(value):
		placement = value
		queue_redraw()
## False hides both arrows: every option is in view, so there's nothing to scroll to.
var can_scroll: bool = false:
	set(value):
		can_scroll = value
		queue_redraw()
## True while there are options above the top row.
var more_above: bool = false:
	set(value):
		more_above = value
		queue_redraw()
## True while there are options below the bottom row.
var more_below: bool = false:
	set(value):
		more_below = value
		queue_redraw()
## The space between the frame's edge and the rows, in pixels.
var frame_padding: int = Screen.UI_HALF_UNIT:
	set(value):
		frame_padding = value
		queue_redraw()
## The height of the area the rows show in, in pixels. A BESIDE pair is centred on it.
var area_height: int = 0:
	set(value):
		area_height = value
		queue_redraw()
#endregion

#region Engine Callbacks
func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		queue_redraw()


func _draw() -> void:
	if not can_scroll:
		return
	match placement:
		Placement.BESIDE:
			_draw_beside()
		Placement.ON_FRAME:
			_draw_on_frame()
#endregion

#region Private Functions
## Draws a ▲ above a ▼ as a pair, centred on the rows, just outside the frame's right
## side. (Drawing past a control's edge is allowed.)
func _draw_beside() -> void:
	var center_x: int = int(size.x) + GAP + HEIGHT - 1
	var pair_height: int = HEIGHT * 2 + SPACING
	var top: int = frame_padding + int((area_height - pair_height) / 2.0)
	_draw_arrow(center_x, top, -1)
	_draw_arrow(center_x, top + HEIGHT + SPACING, 1)


func _draw_on_frame() -> void:
	var center_x: int = int(size.x / 2.0)
	if more_above:
		_cut_frame(center_x, 0)
		_draw_arrow(center_x, 0, -1)
	if more_below:
		_cut_frame(center_x, int(size.y) - HEIGHT)
		_draw_arrow(center_x, int(size.y) - HEIGHT, 1)


## Blanks out a piece of the frame's edge, so an arrow on it stands out.
func _cut_frame(center_x: int, top: int) -> void:
	var half: int = HEIGHT + 2
	var color: Color = get_theme_color(MenuStyle.COLOR_FILL, MenuStyle.VARIATION_FRAME)
	draw_rect(Rect2(center_x - half, top, half * 2 + 1, HEIGHT), color)


## Draws a ▲ (direction -1) or ▼ (direction 1), one line of pixels at a time.
func _draw_arrow(center_x: int, top: int, direction: int) -> void:
	var color: Color = get_theme_color(&"font_color", MenuStyle.VARIATION_NORMAL)
	for line in HEIGHT:
		# The up arrow widens going down; the down arrow narrows.
		var half: int = line if direction < 0 else HEIGHT - 1 - line
		draw_rect(Rect2(center_x - half, top + line, half * 2 + 1, 1), color)
#endregion
