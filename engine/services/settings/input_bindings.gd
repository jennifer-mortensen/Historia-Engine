class_name InputBindings
extends Node
## Applies the player's keybinds to the Input Map. Settings adds one when the game
## starts. Each action has one key and, for some, one controller button the player can
## change. Everything else set up in Project Settings > Input Map (the arrow keys,
## Enter, the D-pad and sticks) always works, so the menus can't become unusable.

#region Constants
## The value of a button setting whose action has no button.
const UNBOUND: int = JOY_BUTTON_INVALID
## Controller buttons that can't be chosen: the D-pad, and the one the console or
## computer uses itself.
const RESERVED_BUTTONS: Array[JoyButton] = [JOY_BUTTON_GUIDE, JOY_BUTTON_DPAD_UP,
	JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
#endregion

#region Variables
## Keys that always do the same thing, so they can't be chosen for something else.
static var _reserved_keys: Array[Key] = []

## Each action's events that always work.
var _fixed_events: Dictionary[StringName, Array] = {}
#endregion

#region Engine Callbacks
func _ready() -> void:
	_collect_fixed_events()
	_apply()
	Settings.changed.connect(_on_setting_changed)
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


## False if binding this would leave an action the player needs, such as Confirm, with
## no button. That happens when an unbound setting takes its button, as there's no old
## button to swap.
static func can_bind(setting: StringName, code: int) -> bool:
	if Settings.get_value(setting) != UNBOUND:
		return true
	return _setting_using(code, setting) in [&"", Settings.BIND_BUTTON_PREVIOUS_TAB,
		Settings.BIND_BUTTON_NEXT_TAB]


static func is_key_reserved(key: Key) -> bool:
	return key in _reserved_keys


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


## Sorts the Input Map's events into the ones that always work and the ones the
## settings replace.
func _collect_fixed_events() -> void:
	for action in key_settings():
		_fixed_events[action] = []
		var default_key: int = Settings.DEFAULTS[key_settings()[action]]
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				if event.physical_keycode == default_key:
					continue
				_reserved_keys.append(event.physical_keycode)
			elif event is InputEventJoypadButton and button_settings().has(action):
				continue
			_fixed_events[action].append(event)


func _apply() -> void:
	for action in _fixed_events:
		InputMap.action_erase_events(action)
		for event: InputEvent in _fixed_events[action]:
			InputMap.action_add_event(action, event)
		var key: InputEventKey = InputEventKey.new()
		key.device = -1  # Any device.
		key.physical_keycode = Settings.get_value(key_settings()[action])
		InputMap.action_add_event(action, key)
		if button_settings().has(action) and Settings.get_value(button_settings()[action]) != UNBOUND:
			var button: InputEventJoypadButton = InputEventJoypadButton.new()
			button.device = -1
			button.button_index = Settings.get_value(button_settings()[action])
			InputMap.action_add_event(action, button)
		# If its old button is down right now, letting go of it won't count any more.
		Input.action_release(action)
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	if setting in key_settings().values() or setting in button_settings().values():
		_apply()
#endregion
