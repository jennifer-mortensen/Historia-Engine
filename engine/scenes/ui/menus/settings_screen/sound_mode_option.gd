@tool
class_name SoundModeOption
extends TvControlOption
## The Sound Mode row. It offers the sound modes the CRT preset in use has, and is disabled if
## there's only one.

#region Constants
## Each mode's name and help, as IDs in GameText.
const NAMES: Dictionary[CrtPreset.SoundMode, StringName] = {
	CrtPreset.SoundMode.STEREO: &"sound_mode_stereo",
	CrtPreset.SoundMode.MONO: &"sound_mode_mono",
	CrtPreset.SoundMode.SURROUND: &"sound_mode_surround",
}
const HELP: Dictionary[CrtPreset.SoundMode, StringName] = {
	CrtPreset.SoundMode.STEREO: &"sound_mode_help_stereo",
	CrtPreset.SoundMode.MONO: &"sound_mode_help_mono",
	CrtPreset.SoundMode.SURROUND: &"sound_mode_help_surround",
}
#endregion

#region Public Functions
func get_help_text() -> String:
	return super() if disabled else GameText.line(HELP[_value_of(current)])
#endregion

#region Hooks
func _tv_control_type() -> ControlType:
	return ControlType.CYCLE


func _tv_choices(preset: CrtPreset) -> PackedStringArray:
	var names: PackedStringArray = []
	for mode in preset.sound_modes:
		names.append(GameText.line(NAMES[mode]))
	return names
#endregion

#region Private Functions
## The choices are only the modes this preset has, so they don't go by the modes' own numbers.
func _value_of(index: int) -> Variant:
	return _shown_preset().sound_modes[index]


func _index_of(value: Variant) -> int:
	return maxi(_shown_preset().sound_modes.find(value), 0)
#endregion
