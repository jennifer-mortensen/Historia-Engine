@tool
class_name ControllerPresetOption
extends PresetOption
## The Preset row in Keybinds. It only changes controller buttons, so KeybindDeviceOption
## disables it while the list shows the keyboard.

#region Constants
const NAMES: PackedStringArray = ["Modern", "Classic"]
## Each preset's buttons, in the same order as NAMES. Buttons go by where they are:
## JOY_BUTTON_A is the bottom one, B the right one and X the left one.
## Classic is an NES controller: B and A side by side, and no L and R, so Select is
## Next Tab.
const VALUES: Array[Dictionary] = [
	{
		&"button_confirm": JOY_BUTTON_A,
		&"button_cancel": JOY_BUTTON_B,
		&"button_menu": JOY_BUTTON_START,
		&"button_previous_tab": JOY_BUTTON_LEFT_SHOULDER,
		&"button_next_tab": JOY_BUTTON_RIGHT_SHOULDER,
	},
	{
		&"button_confirm": JOY_BUTTON_A,
		&"button_cancel": JOY_BUTTON_X,
		&"button_menu": JOY_BUTTON_START,
		&"button_previous_tab": InputBindings.UNBOUND,
		&"button_next_tab": JOY_BUTTON_BACK,
	},
]
#endregion

#region Public Functions
## While it's disabled, no preset applies, so its value is grey too.
func has_grey_value() -> bool:
	return disabled
#endregion

#region Preset Hooks
func _preset_names() -> PackedStringArray:
	return NAMES


func _apply_preset(index: int) -> void:
	SettingPresets.apply(VALUES[index])


func _find_preset() -> int:
	return SettingPresets.find(VALUES)
#endregion
