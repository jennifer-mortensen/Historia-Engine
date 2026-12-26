@tool
class_name KeybindDeviceOption
extends ChoiceOption
## The Device row in Controls: chooses which device's keybinds the list shows. It isn't a
## setting. It starts on Controller if one is connected. It only reports the choice: the
## screen it's in tells each row that cares, through show_for_device.

#region Signals
## The player chose another device.
signal device_changed(device: Device)
#endregion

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
#endregion

#region Public Functions
## The device the list is showing.
func device() -> Device:
	return current as Device
#endregion

#region Private Functions
func _pick(index: int) -> void:
	super(index)
	device_changed.emit(device())
#endregion
