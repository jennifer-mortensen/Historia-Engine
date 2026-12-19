@abstract
class_name InputLabels
extends Object
## Functions for showing input bindings to the player, such as "Press Enter".

#region Constants
## Button names for each kind of controller. Each button is named by where it is, so the
## bottom one is A on an Xbox controller and B on an SNES one.
const XBOX: Dictionary[JoyButton, String] = {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_BACK: "View", JOY_BUTTON_START: "Menu",
}
const PLAYSTATION: Dictionary[JoyButton, String] = {
	JOY_BUTTON_A: "Cross", JOY_BUTTON_B: "Circle", JOY_BUTTON_X: "Square", JOY_BUTTON_Y: "Triangle",
	JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1",
	JOY_BUTTON_BACK: "Share", JOY_BUTTON_START: "Options",
}
const SNES: Dictionary[JoyButton, String] = {
	JOY_BUTTON_A: "B", JOY_BUTTON_B: "A", JOY_BUTTON_X: "Y", JOY_BUTTON_Y: "X",
	JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R",
	JOY_BUTTON_BACK: "Select", JOY_BUTTON_START: "Start",
}
## An NES controller only has A and B. They sit on the bottom and left buttons, as in
## the Classic preset.
const NES: Dictionary[JoyButton, String] = {
	JOY_BUTTON_A: "A", JOY_BUTTON_X: "B",
	JOY_BUTTON_BACK: "Select", JOY_BUTTON_START: "Start",
}
## Names that don't belong to any one controller.
const PLAIN: Dictionary[JoyButton, String] = {
	JOY_BUTTON_A: "Bottom", JOY_BUTTON_B: "Right", JOY_BUTTON_X: "Left", JOY_BUTTON_Y: "Top",
	JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R",
	JOY_BUTTON_LEFT_STICK: "L Stick", JOY_BUTTON_RIGHT_STICK: "R Stick",
	JOY_BUTTON_BACK: "Select", JOY_BUTTON_START: "Start",
}
## Shown for an action with no button.
const UNBOUND: String = "--"
#endregion

#region Public Functions
## Returns the display name of the first keyboard key bound to the action,
## such as "Enter". Returns the fallback if the action has no keyboard key.
static func get_key_name(action: StringName, fallback: String = "confirm") -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key: Key = event.keycode
			# Keys bound by physical position have no keycode; ask which key
			# sits at that position on the player's keyboard layout.
			if key == KEY_NONE:
				key = DisplayServer.keyboard_get_keycode_from_physical(event.physical_keycode)
			return OS.get_keycode_string(key)
	return fallback


## The name of a key, given where it is on the keyboard (its physical keycode).
static func name_of_key(key: Key) -> String:
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(key))


## The name of a controller button, for the controller in the Prompt Type
## setting. If that isn't a controller, it goes by the one that's connected.
static func name_of_button(button: JoyButton) -> String:
	if button == InputBindings.UNBOUND:
		return UNBOUND
	var names: Dictionary[JoyButton, String] = _button_names()
	if names.has(button):
		return names[button]
	return PLAIN.get(button, "Button %d" % button)
#endregion

#region Private Functions
static func _button_names() -> Dictionary[JoyButton, String]:
	match Settings.get_value(Settings.PROMPT_TYPE):
		Settings.PromptType.NES:
			return NES
		Settings.PromptType.SNES:
			return SNES
		Settings.PromptType.PLAYSTATION:
			return PLAYSTATION
		Settings.PromptType.XBOX:
			return XBOX
	return _detect_button_names()


## Guesses from the name of the first connected controller. Most others copy Xbox's.
static func _detect_button_names() -> Dictionary[JoyButton, String]:
	var pads: Array[int] = Input.get_connected_joypads()
	var pad_name: String = "" if pads.is_empty() else Input.get_joy_name(pads[0]).to_lower()
	for word: String in ["playstation", "dualsense", "dualshock", "sony", "ps3", "ps4", "ps5"]:
		if word in pad_name:
			return PLAYSTATION
	for word: String in ["nintendo", "switch", "joy-con"]:
		if word in pad_name:
			return SNES
	return XBOX
#endregion
