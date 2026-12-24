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
	# The label can be taller than the window, so this hides whatever doesn't fit.
	var clip: Control = Control.new()
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.set_anchors_preset(Control.PRESET_FULL_RECT)
	clip.offset_left = PADDING
	clip.offset_top = PADDING
	clip.offset_right = -PADDING
	clip.offset_bottom = -PADDING
	add_child(clip, false, Node.INTERNAL_MODE_FRONT)
	_label = Label.new()
	_label.theme_type_variation = MenuStyle.VARIATION_NORMAL
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_label.text = message
	clip.add_child(_label)
#endregion
