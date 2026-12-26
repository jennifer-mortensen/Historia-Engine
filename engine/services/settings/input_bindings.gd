@abstract
class_name InputBindings
extends Object
## Questions and changes about the player's keybinds. Each action has one key and, for
## some, one controller button the player can change: those are settings, and
## InputMapper puts them in the Input Map. Everything set up in Project Settings > Input
## Map (the arrow keys, Enter, the D-pad and sticks) always works, so the menus can't
## become unusable. The rebindable keys and buttons aren't in the Input Map file: their
## defaults are Settings.DEFAULTS.

#region Constants
## The value of a button setting whose action has no button.
const UNBOUND: int = JOY_BUTTON_INVALID
## Controller buttons that can't be chosen: the D-pad, and the one the console or
## computer uses itself.
const RESERVED_BUTTONS: Array[JoyButton] = [JOY_BUTTON_GUIDE, JOY_BUTTON_DPAD_UP,
	JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
#endregion

#region Public Functions
## The setting that holds each action's key.
static func key_settings() -> Dictionary[StringName, StringName]:
	return {
		InputActions.UP: Settings.BIND_KEY_UP,
		InputActions.DOWN: Settings.BIND_KEY_DOWN,
		InputActions.LEFT: Settings.BIND_KEY_LEFT,
		InputActions.RIGHT: Settings.BIND_KEY_RIGHT,
		InputActions.CONFIRM: Settings.BIND_KEY_CONFIRM,
		InputActions.CANCEL: Settings.BIND_KEY_CANCEL,
		InputActions.MENU: Settings.BIND_KEY_MENU,
		InputActions.PREVIOUS_TAB: Settings.BIND_KEY_PREVIOUS_TAB,
		InputActions.NEXT_TAB: Settings.BIND_KEY_NEXT_TAB,
	}


## The setting that holds each action's controller button.
static func button_settings() -> Dictionary[StringName, StringName]:
	return {
		InputActions.CONFIRM: Settings.BIND_BUTTON_CONFIRM,
		InputActions.CANCEL: Settings.BIND_BUTTON_CANCEL,
		InputActions.MENU: Settings.BIND_BUTTON_MENU,
		InputActions.PREVIOUS_TAB: Settings.BIND_BUTTON_PREVIOUS_TAB,
		InputActions.NEXT_TAB: Settings.BIND_BUTTON_NEXT_TAB,
	}


## Gives a keybind setting a new key or button. If another action was using it, that
## one gets the old key or button. Check can_bind first.
static func bind(setting: StringName, code: int) -> void:
	var other: StringName = _setting_using(code, setting)
	if other != &"":
		Settings.set_value(other, Settings.get_value(setting))
	Settings.set_value(setting, code)


## Gives a keybind setting its default key or button. If another action was using it, that
## one swaps, as in bind. If that would leave it with nothing, it goes back to its own
## default instead.
static func reset(setting: StringName) -> void:
	var code: int = Settings.DEFAULTS[setting]
	while not can_bind(setting, code):
		var other: StringName = _setting_using(code, setting)
		bind(other, Settings.DEFAULTS[other])
	bind(setting, code)


## False if binding this would leave an action the player needs, such as Confirm, with
## no button. That happens when an unbound setting takes its button, as there's no old
## button to swap.
static func can_bind(setting: StringName, code: int) -> bool:
	if Settings.get_value(setting) != UNBOUND:
		return true
	return _setting_using(code, setting) in [&"", Settings.BIND_BUTTON_PREVIOUS_TAB,
		Settings.BIND_BUTTON_NEXT_TAB]


## True if a key always does something, so it can't be chosen for something else. That's
## any key in the Input Map besides the ones the player's own keybinds put there. Reset has
## no keybind, so its key is always reserved.
static func is_key_reserved(key: Key) -> bool:
	var settings: Dictionary[StringName, StringName] = key_settings()
	for action: StringName in settings.keys() + [InputActions.RESET]:
		if settings.has(action) and key == Settings.get_value(settings[action]):
			continue  # That's this action's own key, which the player can still move.
		for event in InputMap.action_get_events(action):
			var key_event: InputEventKey = event as InputEventKey
			if key_event != null and key_event.physical_keycode == key:
				return true
	return false


static func is_button_reserved(button: JoyButton) -> bool:
	return button in RESERVED_BUTTONS
#endregion

#region Private Functions
## The other setting for the same device that uses a key or button, or &"" if it's free.
static func _setting_using(code: int, except: StringName) -> StringName:
	var group: Array = button_settings().values()
	if except in key_settings().values():
		group = key_settings().values()
	for setting: StringName in group:
		if setting != except and Settings.get_value(setting) == code:
			return setting
	return &""
#endregion
