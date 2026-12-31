@abstract
class_name InputBindings
extends Object
## Questions and changes about the player's keybinds. Each action has one key and, for
## some, one controller button the player can change: those are settings, and
## InputMapper puts them in the Input Map. Each controller has its own buttons, and these always
## mean those of the one in use: see Controllers.layout. Everything set up in Project Settings > Input
## Map (the arrow keys, Enter, the D-pad and sticks) always works, so the menus can't
## become unusable. The rebindable keys and buttons aren't in the Input Map file: their
## defaults are in Settings.DEFAULTS and each ControllerProfile.

#region Constants
## The value of a button setting whose action has no button.
const UNBOUND: int = JOY_BUTTON_INVALID
## The actions that can be left with no button, because no menu needs them.
const OPTIONAL_ACTIONS: Array[StringName] = [InputActions.PREVIOUS_TAB, InputActions.NEXT_TAB]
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


## The setting that holds the controller button an action is on, or &"" if it hasn't one. Reset
## shares Menu's: see InputMapper.
static func button_setting_for(action: StringName) -> StringName:
	var shared: StringName = InputActions.MENU if action == InputActions.RESET else action
	return button_settings().get(shared, &"")


## True if a setting holds an action's controller buttons, rather than its key.
static func is_button_setting(setting: StringName) -> bool:
	return setting in button_settings().values()


## True if a saved button makes sense: the controller has it, or the action can do without one.
static func is_valid_button(setting: StringName, controller: Variant, button: Variant) -> bool:
	if not (controller is StringName and button is int):
		return false
	var profile: ControllerProfile = Controllers.find(controller)
	if profile == null:
		return true  # For a controller that's gone. It does no harm.
	if button == UNBOUND:
		return button_settings().find_key(setting) in OPTIONAL_ACTIONS
	return profile.button_at(button) != null


## The key or button a keybind setting is on right now, or UNBOUND.
static func code_of(setting: StringName) -> int:
	if not is_button_setting(setting):
		return Settings.get_value(setting)
	return Settings.get_value(setting).get(Controllers.layout().id, default_code(setting))


## The key or button a keybind setting starts on, or UNBOUND.
static func default_code(setting: StringName) -> int:
	if not is_button_setting(setting):
		return Settings.default_of(setting)
	return Controllers.layout().default_button(button_settings().find_key(setting))


## True while the key or button a keybind setting is on is down, on any controller.
static func is_held(setting: StringName) -> bool:
	var code: int = code_of(setting)
	if code == UNBOUND:
		return false
	if not is_button_setting(setting):
		return Input.is_physical_key_pressed(code)
	return Input.get_connected_joypads().any(func(device: int) -> bool:
		return Input.is_joy_button_pressed(device, code))


## Gives a keybind setting a new key or button. If another action was using it, that
## one gets the old key or button. Check can_bind first.
static func bind(setting: StringName, code: int) -> void:
	var other: StringName = _setting_using(code, setting)
	if other != &"":
		_store(other, code_of(setting))
	_store(setting, code)


## Gives a keybind setting its default key or button. If another action was using it, that
## one swaps, as in bind. If that would leave it with nothing, it goes back to its own
## default instead.
static func reset(setting: StringName) -> void:
	var code: int = default_code(setting)
	while not can_bind(setting, code):
		var other: StringName = _setting_using(code, setting)
		bind(other, default_code(other))
	bind(setting, code)


## False if binding this would leave an action the player needs, such as Confirm, with
## no button. That happens when an unbound setting takes its button, as there's no old
## button to swap.
static func can_bind(setting: StringName, code: int) -> bool:
	if code_of(setting) != UNBOUND:
		return true
	var other: StringName = _setting_using(code, setting)
	return other.is_empty() or button_settings().find_key(other) in OPTIONAL_ACTIONS


## False for a key players can't choose for anything, because there's no picture of it for prompts:
## Pause, the Windows key and media keys, for example. To allow one, add its picture: see
## InputIcons.
static func is_key_usable(key: Key) -> bool:
	return InputIcons.has_key(key)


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


## True if a button can't be chosen, because the controller in use doesn't have it. That goes for
## the D-pad too, which always does the same thing.
static func is_button_reserved(button: JoyButton) -> bool:
	return Controllers.layout().button_at(button) == null
#endregion

#region Private Functions
## Changes a keybind setting. A button is only kept if it isn't the controller's default.
static func _store(setting: StringName, code: int) -> void:
	if not is_button_setting(setting):
		Settings.set_value(setting, code)
		return
	# A copy, because Settings compares it with the old one to see if it changed.
	var buttons: Dictionary = Settings.get_value(setting).duplicate()
	if code == default_code(setting):
		buttons.erase(Controllers.layout().id)
	else:
		buttons[Controllers.layout().id] = code
	Settings.set_value(setting, buttons)


## The other setting for the same device that uses a key or button, or &"" if it's free. Any
## number of actions can be unbound.
static func _setting_using(code: int, except: StringName) -> StringName:
	if code == UNBOUND:
		return &""
	var group: Array = button_settings().values()
	if except in key_settings().values():
		group = key_settings().values()
	for setting: StringName in group:
		if setting != except and code_of(setting) == code:
			return setting
	return &""
#endregion
