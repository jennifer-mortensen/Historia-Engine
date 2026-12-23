class_name InputMapper
extends Node
## Puts the player's keybinds in the Input Map, and keeps them there as they change.
## Settings adds one when the game starts. What's already in the Input Map when the game
## starts always works; the keybinds are added to it. See InputBindings.

#region Variables
## Each action's events that always work.
var _fixed_events: Dictionary[StringName, Array] = {}
#endregion

#region Engine Callbacks
func _ready() -> void:
	for action in InputBindings.key_settings():
		_fixed_events[action] = InputMap.action_get_events(action)
	_apply()
	Settings.changed.connect(_on_setting_changed)
#endregion

#region Private Functions
func _apply() -> void:
	var keys: Dictionary[StringName, StringName] = InputBindings.key_settings()
	var buttons: Dictionary[StringName, StringName] = InputBindings.button_settings()
	for action in _fixed_events:
		InputMap.action_erase_events(action)
		for event: InputEvent in _fixed_events[action]:
			InputMap.action_add_event(action, event)
		var key: InputEventKey = InputEventKey.new()
		key.device = -1  # Any device.
		key.physical_keycode = Settings.get_value(keys[action])
		InputMap.action_add_event(action, key)
		if buttons.has(action) and Settings.get_value(buttons[action]) != InputBindings.UNBOUND:
			var button: InputEventJoypadButton = InputEventJoypadButton.new()
			button.device = -1
			button.button_index = Settings.get_value(buttons[action])
			InputMap.action_add_event(action, button)
		# If its old button is down right now, letting go of it won't count any more.
		Input.action_release(action)
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	if setting in InputBindings.key_settings().values() or setting in InputBindings.button_settings().values():
		_apply()
#endregion
