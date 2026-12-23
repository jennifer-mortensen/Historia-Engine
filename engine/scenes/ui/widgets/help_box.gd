@tool
class_name HelpBox
extends MessageWindow
## A window that explains a menu's highlighted option. A screen with one of these tells
## it which menu to explain with follow, and places it with its anchors. It shows the
## option's help text, and stays on screen, empty, if there isn't any.

#region Exports
## Shown while no option is highlighted.
@export_multiline var idle_text: String = "":
	set(value):
		idle_text = value
		_show_help()
#endregion

#region Variables
var _menu: ScrollList = null
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	_show_help()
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
	message = idle_text if option == null else option.get_help_text()
#endregion
