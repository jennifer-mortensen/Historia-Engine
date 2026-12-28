@tool
class_name BindOption
extends ChoiceOption
## A menu option for one of the player's actions, such as Confirm. It shows the action's key or
## its controller button, whichever device the list is showing, and is hidden if the player
## can't change that one. Choosing it waits for a new key or button. InputBindings says which
## settings hold them.

#region Exports
## The action this is for. It has to be one of those in InputBindings.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var action: StringName = &""
#endregion

#region Variables
## Whether this shows the action's controller button, rather than its key.
var _for_controller: bool = false
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	if get_settings().is_empty():
		push_error("BindOption: %s is for '%s', which isn't an action in InputBindings." % [get_path(), action])
	Settings.changed.connect(_on_setting_changed)
	_show_binding()


func _validate_property(property: Dictionary) -> void:
	if property.name in ["choices", "current", "control_type", "starts_empty"]:
		property.usage = PROPERTY_USAGE_NONE  # There's only the keybind to show.
#endregion

#region Public Functions
## Both devices' settings, so resetting the whole section resets both.
func get_settings() -> Array[StringName]:
	var found: Array[StringName] = []
	for settings: Dictionary in [InputBindings.key_settings(), InputBindings.button_settings()]:
		if settings.has(action):
			found.append(settings[action])
	return found


## Switches to the action's key or its controller button.
func show_for_device(device: KeybindDeviceOption.Device) -> void:
	_for_controller = device == KeybindDeviceOption.Device.CONTROLLER
	_show_binding()


func choose() -> void:
	if disabled:
		return
	super()
	var setting: StringName = _shown_setting()
	var code: int = await BindPrompt.ask(self, get_text(), setting, _for_controller)
	if code != BindPrompt.NONE:
		UiSounds.play(UiSoundBank.TICK)
		InputBindings.bind(setting, code)
#endregion

#region Private Functions
## Only for the device that's showing, because that's the keybind the player sees.
func _reset() -> void:
	InputBindings.reset(_shown_setting())


## The setting that holds the key or button this is showing, or &"" if the player can't change
## the action on that device.
func _shown_setting() -> StringName:
	var settings: Dictionary[StringName, StringName] = \
		InputBindings.button_settings() if _for_controller else InputBindings.key_settings()
	return settings.get(action, &"")


func _show_binding() -> void:
	var setting: StringName = _shown_setting()
	hidden = setting.is_empty()
	if hidden:
		return
	var code: int = Settings.get_value(setting)
	ready_choices = [InputLabels.name_of_button(code) if _for_controller else InputLabels.name_of_key(code)]
#endregion

#region Signal Handlers
func _on_setting_changed(_setting: StringName) -> void:
	_show_binding()  # Prompt Type changes the name too, so any setting counts.
#endregion
