@tool
class_name ResponseList
extends ScrollList
## A ScrollList for things the player can say, or any other options with long text. It
## fits its options up to a width, then wraps them. If any needs a second line, every
## row gets one.

#region Config Parameters
## The widest the list gets, frame included.
const MAX_WIDTH: int = Screen.SIZE_SAFE_AREA.x
## The space above and below a row's text, added together.
const ROW_PADDING: int = Screen.UI_UNIT
#endregion

#region Engine Callbacks
func _init() -> void:
	move_sound = UiSounds.SELECT_SOFT
#endregion

#region Public Functions
## Replaces every option, in a list no taller than max_height. It scrolls if they
## don't all fit.
func set_options(options: Array[MenuOption], max_height: int) -> void:
	for old_option in _collect_options():
		remove_child(old_option)
		old_option.queue_free()
	for option in options:
		add_child(option)
	row_height = _fit_row_height(options)
	visible_rows = clampi((max_height - frame_padding * 2) / row_height, 1, maxi(options.size(), 1))
	rebuild()
	# Shrink back to fit: a control only ever grows by itself.
	size = custom_minimum_size
#endregion

#region Row Hooks
func _make_row() -> Control:
	var label: Label = super() as Label
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	# An empty style with side margins, so the text doesn't touch the bar's ends.
	var margins: StyleBoxEmpty = StyleBoxEmpty.new()
	margins.content_margin_left = SIDE_PADDING
	margins.content_margin_right = SIDE_PADDING
	label.add_theme_stylebox_override(&"normal", margins)
	return label


func _option_width(option: MenuOption) -> int:
	return mini(super(option), MAX_WIDTH - frame_padding * 2)
#endregion

#region Private Functions
func _fit_row_height(options: Array[MenuOption]) -> int:
	var font: Font = get_theme_font(&"font", MenuStyle.TYPE_TEXT)
	var font_size: int = get_theme_font_size(&"font_size", MenuStyle.TYPE_TEXT)
	var line_height: int = ceili(font.get_height(font_size))
	var text_width: int = MAX_WIDTH - (frame_padding + SIDE_PADDING) * 2
	var lines: int = 1
	for option in options:
		var text_height: float = font.get_multiline_string_size(option.text, HORIZONTAL_ALIGNMENT_LEFT, text_width, font_size).y
		lines = maxi(lines, roundi(text_height / line_height))
	if lines == 1:
		return MenuStyle.ROW_HEIGHT
	var spacing: int = get_theme_constant(&"line_spacing", MenuStyle.TYPE_TEXT)
	return lines * (line_height + spacing) - spacing + ROW_PADDING
#endregion
