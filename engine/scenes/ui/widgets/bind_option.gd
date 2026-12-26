@tool
class_name BindOption
extends ChoiceOption
## A menu option that shows one of the player's keybinds. Choosing it waits for a new
## key or controller button.

#region Exports
## The Settings keybind this shows, such as key_confirm or button_confirm.
@export var setting: StringName = &"":
	set(value):
		setting = value
		update_configuration_warnings()
## Whether it's a controller button, rather than a key.
@export var for_controller: bool = false
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	Settings.changed.connect(_on_setting_changed)
	_show_binding()


func _validate_property(property: Dictionary) -> void:
	if property.name in ["choices", "current", "control_type", "starts_empty"]:
		property.usage = PROPERTY_USAGE_NONE  # There's only the keybind to show.
#endregion

#region Public Functions
func get_settings() -> Array[StringName]:
	return [setting]


## Shows this keybind only while the list is showing its device.
func show_for_device(device: KeybindDeviceOption.Device) -> void:
	hidden = for_controller != (device == KeybindDeviceOption.Device.CONTROLLER)


func choose() -> void:
	if disabled:
		return
	super()
	var code: int = await BindPrompt.ask(self, text, setting, for_controller)
	if code != BindPrompt.NONE:
		UiSounds.play(UiSoundBank.TICK)
		InputBindings.bind(setting, code)
#endregion

#region Private Functions
func _reset() -> void:
	InputBindings.reset(setting)


func _show_binding() -> void:
	var code: int = Settings.get_value(setting)
	choices = [InputLabels.name_of_button(code) if for_controller else InputLabels.name_of_key(code)]
#endregion

#region Signal Handlers
func _on_setting_changed(_setting: StringName) -> void:
	_show_binding()  # Prompt Type changes the name too, so any setting counts.
#endregion
