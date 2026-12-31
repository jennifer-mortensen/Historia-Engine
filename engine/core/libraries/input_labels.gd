@abstract
class_name InputLabels
extends Object
## Functions for showing input bindings to the player, such as "Press Enter".

#region Constants
## Shown for an action with no button.
const UNBOUND: String = "--"
## The actions a prompt can name, such as {confirm}: see PromptLabel.
const PROMPT_ACTIONS: Array[StringName] = [InputActions.CONFIRM, InputActions.CANCEL,
	InputActions.MENU, InputActions.PREVIOUS_TAB, InputActions.NEXT_TAB, InputActions.RESET]
## Windows reports the bracket keys as what they type with Shift. This puts them right.
const UNSHIFTED: Dictionary[Key, Key] = {
	KEY_BRACELEFT: KEY_BRACKETLEFT,
	KEY_BRACERIGHT: KEY_BRACKETRIGHT,
}
#endregion

#region Public Functions
## What a prompt should call an action right now, such as "A" or "Enter": the key or button it's
## on, for the controller the player chose or, on Auto, the device they're using. To show one on
## screen, use a PromptLabel, which keeps up with changes and can show its picture instead.
static func name_for(action: StringName) -> String:
	if Controllers.shown() == null:
		return name_of_key(key_for(action))
	var setting: StringName = InputBindings.button_setting_for(action)
	if setting.is_empty():
		push_error("InputLabels: '%s' has no controller button to name." % action)
		return UNBOUND
	return name_of_button(InputBindings.code_of(setting))


## True if an action's button is further right on the controller than another's, so a prompt can
## show them in the order they're really in. Always false for keys.
static func is_right_of(action: StringName, other: StringName) -> bool:
	var controller: ControllerProfile = Controllers.shown()
	if controller == null:
		return false
	var button: ControllerButton = controller.button_at(
		InputBindings.code_of(InputBindings.button_setting_for(action)))
	var other_button: ControllerButton = controller.button_at(
		InputBindings.code_of(InputBindings.button_setting_for(other)))
	return button != null and other_button != null and button.column() > other_button.column()


## The key the player chose for an action (its physical keycode). If it isn't one they can choose,
## the first key it has in the Input Map.
static func key_for(action: StringName) -> Key:
	var settings: Dictionary[StringName, StringName] = InputBindings.key_settings()
	if settings.has(action):
		return Settings.get_value(settings[action])
	for event in InputMap.action_get_events(action):
		var key_event: InputEventKey = event as InputEventKey
		if key_event != null and key_event.physical_keycode != KEY_NONE:
			return key_event.physical_keycode
	push_error("InputLabels: '%s' has no key." % action)
	return KEY_NONE


## The name of a key, given where it is on the keyboard (its physical keycode).
static func name_of_key(key: Key) -> String:
	return OS.get_keycode_string(printed_key(key))


## What's printed on a key on the player's own keyboard, given where it is (its physical keycode).
static func printed_key(key: Key) -> Key:
	if key >= KEY_KP_MULTIPLY and key <= KEY_KP_9:
		return key  # Windows would call these by what they do with Num Lock off, such as Insert.
	var printed: Key = DisplayServer.keyboard_get_keycode_from_physical(key)
	return UNSHIFTED.get(printed, printed)


## The name of a button on the controller in use: see Controllers.layout.
static func name_of_button(button: int) -> String:
	if button == InputBindings.UNBOUND:
		return UNBOUND
	var found: ControllerButton = Controllers.layout().button_at(button)
	return "Button %d" % button if found == null else found.label
#endregion
