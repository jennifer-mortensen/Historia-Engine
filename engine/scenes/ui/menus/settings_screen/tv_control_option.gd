@tool
class_name TvControlOption
extends SettingOption
## A slider for one of Settings.TV_CONTROLS, such as Contrast. Every CRT preset keeps its
## own value, so this always shows and changes the one for the preset in use.

#region Engine Callbacks
func _ready() -> void:
	var numbers: PackedStringArray = []
	for value in SETTINGS.MAX_TV_CONTROL + 1:
		numbers.append(str(value))
	choices = numbers
	control_type = ControlType.SLIDER
	super()


## These are always the same, so they aren't in the Inspector or saved in the scene.
func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "control_type", "starts_empty", "values"]:
		property.usage = PROPERTY_USAGE_NONE
#endregion

#region Private Functions
func _default_value() -> Variant:
	return SETTINGS.DEFAULTS[setting][SETTINGS.DEFAULTS[SETTINGS.CRT_PRESET]]


func _stored_value() -> Variant:
	return Settings.get_tv_control(setting)


func _store(value: Variant) -> void:
	Settings.set_tv_control(setting, value)
#endregion

#region Signal Handlers
func _on_setting_changed(changed_setting: StringName) -> void:
	if changed_setting == Settings.CRT_PRESET:
		_show_setting()
	super(changed_setting)
#endregion
