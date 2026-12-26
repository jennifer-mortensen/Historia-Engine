@abstract
class_name MenuStyle
extends Object
## The look shared by every menu: the row size and the theme styles.

#region Constants
## The height of one menu row, in pixels.
const ROW_HEIGHT: int = Screen.UI_UNIT * 2
## How many pixels wide a ◀ or ▶ is. Its tallest line is twice this, minus one.
const SIDE_ARROW_WIDTH: int = 4

## The bar behind the selected row.
const VARIATION_BAR: StringName = &"MenuSelection"
const VARIATION_NORMAL: StringName = &"MenuOptionLabel"
const VARIATION_SELECTED: StringName = &"MenuOptionLabelSelected"
const VARIATION_DISABLED: StringName = &"MenuOptionLabelDisabled"
## Disabled text on the selection bar.
const VARIATION_DISABLED_SELECTED: StringName = &"MenuOptionLabelDisabledSelected"
## Text in the accent color, which stands out from what's around it, such as who's talking,
## or a setting's value, or a heading.
const VARIATION_ACCENT: StringName = &"MenuAccent"
## The text of a conversation, which is a RichTextLabel.
const VARIATION_DIALOGUE: StringName = &"DialogueText"
## The window frame around menus and text boxes.
const VARIATION_FRAME: StringName = &"MenuFrame"
## The frame's colors, for things that are drawn to match it.
const COLOR_FILL: StringName = &"fill_color"
const COLOR_BORDER: StringName = &"border_color"
## Where the font comes from. The text styles above only change the colour, and only a
## real Label could look the font up through them.
const TYPE_TEXT: StringName = &"Label"
#endregion

#region Public Functions
## The style for an option's text.
static func text_variation(disabled: bool, selected: bool) -> StringName:
	if disabled:
		return VARIATION_DISABLED_SELECTED if selected else VARIATION_DISABLED
	return VARIATION_SELECTED if selected else VARIATION_NORMAL


## The style for the text of an option, which may be null, or a heading: those stand out in the
## accent color.
static func option_variation(option: MenuOption, selected: bool) -> StringName:
	if option is MenuHeading:
		return VARIATION_ACCENT
	return text_variation(option != null and option.disabled, selected)


## How wide a piece of menu text is, in pixels. control supplies the theme.
static func text_width(control: Control, text: String) -> int:
	var font: Font = control.get_theme_font(&"font", TYPE_TEXT)
	var font_size: int = control.get_theme_font_size(&"font_size", TYPE_TEXT)
	return ceili(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)


## Draws menu text on a control, starting at left and centred from top to bottom. Call
## it from the control's _draw. variation is one of the text styles above.
static func draw_text(control: Control, text: String, left: int, variation: StringName) -> void:
	var font: Font = control.get_theme_font(&"font", TYPE_TEXT)
	var font_size: int = control.get_theme_font_size(&"font_size", TYPE_TEXT)
	# Text is placed by its baseline (the line letters sit on), not its top.
	var text_top: float = (control.size.y - font.get_height(font_size)) / 2.0
	var baseline: float = roundf(text_top + font.get_ascent(font_size))
	control.draw_string(font, Vector2(left, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		font_size, control.get_theme_color(&"font_color", variation))


## Draws ◀ (direction -1) or ▶ (direction 1) on a control, centred from top to bottom.
## Call it from the control's _draw.
static func draw_side_arrow(control: Control, left: int, direction: int, color: Color) -> void:
	var middle: int = int(control.size.y / 2.0)
	for column in SIDE_ARROW_WIDTH:
		var half: int = column if direction < 0 else SIDE_ARROW_WIDTH - 1 - column
		control.draw_rect(Rect2(left + column, middle - half, 1, half * 2 + 1), color)
#endregion
