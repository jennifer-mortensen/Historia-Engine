class_name TvDisplayStyle
extends Resource
## The colors a TV draws its own text and bars in: see VideoAdjust. These don't have to be
## on the NES palette, because it's the TV drawing them, not the game.

#region Exports
@export var text_color: Color = Color.WHITE
## Whether names are all in capitals, such as COLOR, or written like Color.
@export var all_capitals: bool = true
## The bar's color, for any control without its own below.
@export var bar_color: Color = Color.WHITE
## How tall the bars are, in pixels: up to the current value, and after it.
@export_range(2, 18, 2) var tall_height: int = 16
@export_range(2, 18, 2) var short_height: int = 6
## A bar color for some controls, by setting, such as tv_contrast.
@export var bar_colors: Dictionary[StringName, Color] = {}
## The Tint bar's colors from left to right, each covering an equal share of it. Leave
## empty for one color all the way across.
@export var tint_colors: PackedColorArray = []
## How many bars the Tint bar's marker is made of. Two are a little thinner, to fit.
@export_range(1, 2) var tint_marker_bars: int = 1
## Whether a marker of two bars is one solid block, with nothing between them.
@export var tint_marker_solid: bool = false
## Letters at the two ends of the Tint bar, such as R and G. Leave empty for none.
@export var tint_low_text: String = ""
@export var tint_low_color: Color = Color.WHITE
@export var tint_high_text: String = ""
@export var tint_high_color: Color = Color.WHITE
#endregion

#region Public Functions
## The color of one bar in a control's row. along is how far across it is, from 0 to 1.
func color_at(setting: StringName, along: float) -> Color:
	if setting == Settings.TV_TINT and not tint_colors.is_empty():
		return tint_colors[mini(int(along * tint_colors.size()), tint_colors.size() - 1)]
	return bar_colors.get(setting, bar_color)
#endregion
