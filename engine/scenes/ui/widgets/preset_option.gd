@tool
@abstract
class_name PresetOption
extends ChoiceOption
## A menu option that cycles through presets: named sets of settings. It shows
## "Custom" while the settings match none of them. Custom is only ever shown: it can't
## be picked. It can't be reset, because picking a preset does the same. Extend it, and override the functions in Preset Hooks.

#region Constants
## What _find_preset returns when the settings match no preset.
const CUSTOM: int = SettingPresets.CUSTOM
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	var names: Array[StringName] = _preset_names().duplicate()
	names.append(SettingPresets.CUSTOM_NAME)
	choices = names
	if Engine.is_editor_hint():
		return
	Settings.changed.connect(_on_setting_changed)
	_show_preset()


func _validate_property(property: Dictionary) -> void:
	if property.name in ["choices", "current"]:
		property.usage = PROPERTY_USAGE_NONE  # They come from the presets.
#endregion

#region Public Functions
## Goes round the presets, leaving out Custom. Does nothing while disabled.
func cycle(direction: int) -> void:
	if disabled:
		return
	var last: int = _preset_names().size() - 1
	var preset: int = _find_preset()
	if preset == CUSTOM:
		_pick(0 if direction > 0 else last)
	else:
		_pick(posmod(preset + direction, last + 1))
#endregion

#region Preset Hooks
## The IDs of the presets' names in GameText, in order.
@abstract func _preset_names() -> Array[StringName]


## Changes the settings to match a preset.
@abstract func _apply_preset(index: int) -> void


## Which preset the settings match right now, or CUSTOM.
@abstract func _find_preset() -> int
#endregion

#region Private Functions
func _pick(index: int) -> void:
	_apply_preset(index)
	super(index)


func _show_preset() -> void:
	var preset: int = _find_preset()
	current = _preset_names().size() if preset == CUSTOM else preset
#endregion

#region Signal Handlers
func _on_setting_changed(_setting: StringName) -> void:
	_show_preset()
#endregion
