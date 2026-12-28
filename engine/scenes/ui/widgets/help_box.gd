@tool
class_name HelpBox
extends MessageWindow
## A window that explains a menu's highlighted option. A screen with one of these tells
## it which menu to explain with follow, and places it with its anchors. It shows the
## option's help text, and stays on screen, empty, if there isn't any.
## Text too long for the window scrolls slowly to its end, then starts again from the top.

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
#endregion

#region Variables
## Finished text to show in place of Idle Text, for a screen that works it out.
var ready_idle_text: String = "":
	set(value):
		ready_idle_text = value
		_show_help()
var _menu: ScrollList = null
## How long this text has been showing since it was last at the top, in seconds.
var _scroll_time: float = 0.0
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	_show_help()
	if Engine.is_editor_hint():
		GameText.call_on_change(_show_help)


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
func _show_help() -> void:
	var option: MenuOption = null if _menu == null else _menu.highlighted_option()
	var text: String = _idle_help() if option == null else option.get_help_text()
	# The same text again, such as when a setting changes, carries on from where it was.
	if text != message:
		message = text
		_scroll_time = 0.0


func _idle_help() -> String:
	return GameText.line(idle_text) if ready_idle_text.is_empty() else ready_idle_text


## How far the text has to scroll to show its last line, in pixels. 0 if it all fits.
func _scroll_distance() -> int:
	var line_height: int = _label.get_line_height() + _label.get_theme_constant(&"line_spacing")
	var space: float = (_label.get_parent() as Control).size.y
	# The space under the last line may stick out: there's nothing in it to see.
	var lines_shown: int = roundi(space / line_height)
	return maxi(_label.get_line_count() - lines_shown, 0) * line_height
#endregion
