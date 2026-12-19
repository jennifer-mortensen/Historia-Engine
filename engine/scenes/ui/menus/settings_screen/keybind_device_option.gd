@tool
class_name KeybindDeviceOption
extends ChoiceOption
## The top row in Keybinds: chooses which device's keybinds the list shows. It isn't a
## setting. It starts on Controller if one is connected.

#region Constants
## Its choices, in order.
enum Device { KEYBOARD, CONTROLLER }
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	current = Device.KEYBOARD if Input.get_connected_joypads().is_empty() else Device.CONTROLLER
	_show_device()
#endregion

#region Private Functions
func _pick(index: int) -> void:
	super(index)
	_show_device()


## Hides the keybinds that belong to the other device, and locks the controller preset
## for the keyboard.
func _show_device() -> void:
	var on_controller: bool = current == Device.CONTROLLER
	for sibling in get_parent().get_children():
		if sibling is BindOption:
			sibling.hidden = sibling.for_controller != on_controller
		elif sibling is ControllerPresetOption:
			sibling.disabled = not on_controller
#endregion
