@tool
class_name MessageWindow
extends Panel
## A framed window with a few lines of text in it.

#region Constants
const PADDING: int = Screen.UI_UNIT
#endregion

#region Variables
## The text to show. Long lines wrap.
var message: String = "":
	set(value):
		message = value
		if _label != null:
			_label.text = value

var _label: Label
#endregion

#region Engine Callbacks
func _ready() -> void:
	theme_type_variation = MenuStyle.VARIATION_FRAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.theme_type_variation = MenuStyle.VARIATION_NORMAL
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.clip_text = true
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.offset_left = PADDING
	_label.offset_top = PADDING
	_label.offset_right = -PADDING
	_label.offset_bottom = -PADDING
	_label.text = message
	add_child(_label, false, Node.INTERNAL_MODE_FRONT)
#endregion
