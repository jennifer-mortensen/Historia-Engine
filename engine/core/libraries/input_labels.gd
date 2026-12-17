@abstract
class_name InputLabels
extends Object
## Functions for showing input bindings to the player, such as "Press Enter".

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
#endregion
