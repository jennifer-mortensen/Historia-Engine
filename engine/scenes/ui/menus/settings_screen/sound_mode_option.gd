@tool
class_name SoundModeOption
extends TvControlOption
## The Sound Mode row: stereo or mono. A TV with speakers of its own can't change it.

#region Hooks
func _tv_control_type() -> ControlType:
	return ControlType.CYCLE


func _tv_choices(_preset: CrtPreset) -> PackedStringArray:
	return GameText.lines([&"sound_mode_stereo", &"sound_mode_mono"])
#endregion
