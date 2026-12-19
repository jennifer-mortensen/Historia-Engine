@tool
class_name HelpBox
extends MessageWindow
## A window that explains a menu's highlighted option. Attach it to any ScrollList
## (or CarouselMenu) by making it a child, and place it with its anchors. It shows the
## option's help text, and stays on screen, empty, if there isn't any.

#region Exports
## Shown while no option is highlighted.
@export_multiline var idle_text: String = "":
	set(value):
		idle_text = value
		_show_help()
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	var menu: ScrollList = get_parent() as ScrollList
	if menu != null:
		menu.highlight_changed.connect(_show_help)
		if not menu.is_node_ready():
			# Children are ready before their parent: wait for the menu's options.
			menu.ready.connect(_show_help, CONNECT_ONE_SHOT)
	_show_help()


func _get_configuration_warnings() -> PackedStringArray:
	if get_parent() is ScrollList:
		return []
	return ["A HelpBox has to be the child of a menu, such as a ScrollList."]
#endregion

#region Private Functions
func _show_help() -> void:
	var menu: ScrollList = get_parent() as ScrollList
	var option: MenuOption = null if menu == null else menu.highlighted_option()
	message = idle_text if option == null else option.get_help_text()
#endregion
