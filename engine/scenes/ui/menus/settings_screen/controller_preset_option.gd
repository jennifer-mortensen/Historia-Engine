@tool
class_name ControllerPresetOption
extends PresetOption
## The Preset row in Controls. It only changes controller buttons, so it's disabled while
## the list shows the keyboard: see show_for_device.

#region Constants
## The IDs of the presets' names in GameText.
const NAMES: Array[StringName] = [&"controller_preset_modern", &"controller_preset_classic"]
#endregion

#region Public Functions
## Locks the row while the list shows the keyboard.
func show_for_device(device: KeybindDeviceOption.Device) -> void:
	disabled = device != KeybindDeviceOption.Device.CONTROLLER


## Each preset's buttons, in the same order as NAMES. Buttons go by where they are:
## JOY_BUTTON_A is the bottom one, B the right one and X the left one.
## Modern is the settings' own defaults. Classic is an NES controller: B and A side by
## side, and no L and R, so no tab buttons. B from a list goes back up to the sections,
## where left and right change section.
static func presets() -> Array[Dictionary]:
	var modern: Dictionary = {}
	for setting: StringName in InputBindings.button_settings().values():
		modern[setting] = Settings.DEFAULTS[setting]
	var classic: Dictionary = modern.merged({
		Settings.BIND_BUTTON_CANCEL: JOY_BUTTON_X,
		Settings.BIND_BUTTON_PREVIOUS_TAB: InputBindings.UNBOUND,
		Settings.BIND_BUTTON_NEXT_TAB: InputBindings.UNBOUND,
	}, true)
	return [modern, classic]
#endregion

#region Preset Hooks
func _preset_names() -> Array[StringName]:
	return NAMES


func _apply_preset(index: int) -> void:
	SettingPresets.apply(presets()[index])


func _find_preset() -> int:
	return SettingPresets.find(presets())
#endregion
