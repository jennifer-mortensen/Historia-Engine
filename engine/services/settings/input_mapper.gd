class_name InputMapper
extends Node
## Puts the player's keybinds in the Input Map, and keeps them there as they change.
## Settings adds one when the game starts. What's already in the Input Map when the game
## starts always works; the keybinds are added to it. See InputBindings.
## On a controller, Reset is whatever button Menu is on. Menu does nothing in the settings,
## where Reset is used, so the two never clash, and no other action can take Reset's button.

#region Variables
## Each action's events that always work.
var _fixed_events: Dictionary[StringName, Array] = {}
## The controller whose buttons are in the Input Map.
var _layout: ControllerProfile = null
#endregion

#region Engine Callbacks
func _ready() -> void:
	for action: StringName in InputBindings.key_settings().keys() + [InputActions.RESET]:
		_fixed_events[action] = InputMap.action_get_events(action)
	_apply()
	Settings.changed.connect(_on_setting_changed)
	InputDevice.changed.connect(_apply_new_layout)
#endregion

#region Private Functions
## Switches to another controller's buttons, if that's what's in use now.
func _apply_new_layout() -> void:
	if Controllers.layout() != _layout:
		_apply()


func _apply() -> void:
	_layout = Controllers.layout()
	var keys: Dictionary[StringName, StringName] = InputBindings.key_settings()
	for action in _fixed_events:
		var events: Array[InputEvent] = []
		events.assign(_fixed_events[action])
		if keys.has(action):
			var key: InputEventKey = InputEventKey.new()
			key.device = -1  # Any device.
			key.physical_keycode = Settings.get_value(keys[action])
			events.append(key)
		var button_setting: StringName = InputBindings.button_setting_for(action)
		if button_setting != &"" and InputBindings.code_of(button_setting) != InputBindings.UNBOUND:
			var button: InputEventJoypadButton = InputEventJoypadButton.new()
			button.device = -1
			button.button_index = InputBindings.code_of(button_setting) as JoyButton
			events.append(button)
		if _are_same(events, InputMap.action_get_events(action)):
			continue  # So a direction the player is holding isn't let go.
		InputMap.action_erase_events(action)
		for event in events:
			InputMap.action_add_event(action, event)
		# If its old button is down right now, letting go of it won't count any more.
		Input.action_release(action)


func _are_same(events: Array[InputEvent], others: Array[InputEvent]) -> bool:
	if events.size() != others.size():
		return false
	for i in events.size():
		if not events[i].is_match(others[i]):
			return false
	return true
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	if setting in InputBindings.key_settings().values() or setting in InputBindings.button_settings().values():
		_apply()
	elif setting == Settings.CONTROLLER:
		_apply_new_layout()
#endregion
