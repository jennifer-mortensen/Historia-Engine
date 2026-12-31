@tool
class_name HelpBox
extends MessageWindow
## A window that explains a menu's highlighted option. A screen with one of these tells
## it which menu to explain with follow, and places it with its anchors. It shows the
## option's help text, and stays on screen, empty, if there isn't any.
## Help text too long for the window scrolls slowly to its end, then starts again from the top.
## Idle text can name buttons, such as {confirm}: see PromptLabel. It doesn't wrap or scroll, so
## it has to fit.

#region Constants
## How long it waits before scrolling, and again at the end, in seconds.
const SCROLL_WAIT_SECONDS: float = 2.5
## How fast it scrolls, in pixels per second.
const SCROLL_SPEED: float = 8.0
#endregion

#region Exports
## Shown while no option is highlighted.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var idle_text: StringName = &"":
	set(value):
		idle_text = value
		_show_help()
## Shown with Idle Text, against the right edge, starting on the first line. If the two don't
## fit side by side, such as when a key has a long name, this goes below instead.
## If both name a button, the two swap sides when that's the order they're in on the controller.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var idle_text_right: StringName = &"":
	set(value):
		idle_text_right = value
		_show_help()
#endregion

#region Variables
## Text to show in place of Idle Text, for a screen that works it out. It can name buttons too.
var ready_idle_text: String = "":
	set(value):
		ready_idle_text = value
		_show_help()
## Show the idle text, while the window's own label shows an option's help.
var _idle_label: PromptLabel = null
var _right_label: PromptLabel = null
var _menu: ScrollList = null
## How long this text has been showing since it was last at the top, in seconds.
var _scroll_time: float = 0.0
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	_idle_label = _add_prompt_label(HORIZONTAL_ALIGNMENT_LEFT)
	_right_label = _add_prompt_label(HORIZONTAL_ALIGNMENT_RIGHT)
	_show_help()
	resized.connect(_show_help)  # Idle text may fit side by side now, or no longer.
	if Engine.is_editor_hint():
		GameText.call_on_change(_show_help)
		return
	InputDevice.changed.connect(_show_help)
	Settings.changed.connect(_on_setting_changed)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var distance: int = _scroll_distance()
	_scroll_time += delta
	if distance == 0 or _scroll_time > SCROLL_WAIT_SECONDS * 2.0 + distance / SCROLL_SPEED:
		_scroll_time = 0.0
	var scrolled: float = (_scroll_time - SCROLL_WAIT_SECONDS) * SCROLL_SPEED
	_label.position.y = -floorf(clampf(scrolled, 0.0, distance))
#endregion

#region Public Functions
## Explains this menu's options from now on, in place of the last one's. Null explains
## none.
func follow(menu: ScrollList) -> void:
	if _menu != null:
		_menu.highlight_changed.disconnect(_show_help)
	_menu = menu
	if _menu != null:
		_menu.highlight_changed.connect(_show_help)
	_show_help()
#endregion

#region Private Functions
func _add_prompt_label(alignment: HorizontalAlignment) -> PromptLabel:
	var label: PromptLabel = PromptLabel.new()
	label.alignment = alignment
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.get_parent().add_child(label)
	return label


func _show_help() -> void:
	if _right_label == null:
		return  # Set before _ready, which shows it.
	var option: MenuOption = null if _menu == null else _menu.highlighted_option()
	_idle_label.visible = option == null
	_right_label.visible = option == null
	if option == null:
		_show_idle_text()
	var text: String = "" if option == null else option.get_help_text()
	# The same text again, such as when a setting changes, carries on from where it was.
	if text != message:
		message = text
		_scroll_time = 0.0


func _show_idle_text() -> void:
	_idle_label.text = GameText.line(idle_text) if ready_idle_text.is_empty() else ready_idle_text
	_right_label.text = GameText.line(idle_text_right)
	if not _fits_side_by_side():
		_idle_label.text += "\n" + _right_label.text
		_right_label.text = ""
	elif _is_out_of_order():
		var lines: PackedStringArray = _idle_label.text.split("\n")
		var right_text: String = _right_label.text
		_right_label.text = lines[0]
		lines[0] = right_text
		_idle_label.text = "\n".join(lines)


## True if the button on the left is really to the right of the other, such as A and B on an NES
## controller.
func _is_out_of_order() -> bool:
	if Engine.is_editor_hint():
		return false  # The editor has no player's settings.
	var left: StringName = _idle_label.first_action()
	var right: StringName = _right_label.first_action()
	return not left.is_empty() and not right.is_empty() and InputLabels.is_right_of(left, right)


## True if every idle line has room for the one beside it, with a gap between.
func _fits_side_by_side() -> bool:
	var left: PackedInt32Array = _idle_label.line_widths()
	var right: PackedInt32Array = _right_label.line_widths()
	for i in mini(left.size(), right.size()):
		if right[i] > 0 and left[i] + PADDING + right[i] > size.x - PADDING * 2:
			return false
	return true


## How far the text has to scroll to show its last line, in pixels. 0 if it all fits.
func _scroll_distance() -> int:
	var line_height: int = _label.get_line_height() + _label.get_theme_constant(&"line_spacing")
	var space: float = (_label.get_parent() as Control).size.y
	# The space under the last line may stick out: there's nothing in it to see.
	var lines_shown: int = roundi(space / line_height)
	return maxi(_label.get_line_count() - lines_shown, 0) * line_height
#endregion

#region Signal Handlers
## Many settings change how wide the buttons are, such as Controller.
func _on_setting_changed(_setting: StringName) -> void:
	_show_help()
#endregion
