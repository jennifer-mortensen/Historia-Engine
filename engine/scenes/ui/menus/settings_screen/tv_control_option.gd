@tool
class_name TvControlOption
extends SettingOption
## A slider for one of the TV's own controls, such as Contrast or Bass. Every CRT preset keeps its
## own value, so this always shows and changes the one for the preset in use. It's disabled
## while that preset doesn't have the control.

#region Engine Callbacks
func _ready() -> void:
	control_type = _tv_control_type()
	marks_middle = true  # Where the picture or sound is left as it is.
	super()


## These are always the same, so they aren't in the Inspector or saved in the scene.
func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "control_type", "marks_middle", "starts_empty", "values"]:
		property.usage = PROPERTY_USAGE_NONE
#endregion

#region Public Functions
func refresh_disabled() -> void:
	disabled = not Settings.has_tv_control(setting)
#endregion

#region Hooks
func _tv_control_type() -> ControlType:
	return ControlType.SLIDER


## The choices on a CRT preset, as shown to the player.
func _tv_choices(_preset: CrtPreset) -> PackedStringArray:
	var numbers: PackedStringArray = []
	for value in SETTINGS.MAX_TV_CONTROL + 1:
		numbers.append(str(value))
	return numbers
#endregion

#region Private Functions
## Only for the CRT preset in use, because that's the value this row shows.
func _reset() -> void:
	Settings.reset_tv_control(setting)


func _show_setting() -> void:
	ready_choices = _tv_choices(_shown_preset())
	super()


## The CRT preset in use, or the default one before the settings are there, such as in the editor.
func _shown_preset() -> CrtPreset:
	if Engine.is_editor_hint() or not is_node_ready():
		return CrtPresets.find(CrtPresets.DEFAULT)
	return Settings.current_crt_preset()


func _default_value() -> Variant:
	return SETTINGS.TV_CONTROL_DEFAULTS[setting]


func _stored_value() -> Variant:
	return Settings.get_tv_control(setting)


func _store(value: Variant) -> void:
	Settings.set_tv_control(setting, value)


## Silent on a TV, which makes its own sound, if it has one: see TvOverlay.
func _play_change_sound(direction: int) -> void:
	if not Settings.is_tv_set():
		super(direction)
#endregion

#region Signal Handlers
func _on_setting_changed(changed_setting: StringName) -> void:
	if changed_setting == Settings.CRT_PRESET:
		_show_setting()
	super(changed_setting)
#endregion
