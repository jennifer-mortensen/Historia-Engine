@tool
class_name ColorTempOption
extends TvControlOption
## The Color Temp row. Each TV that has the control has its own list of choices: see
## ColorTemps. This shows their temperatures, and the TV's display shows the TV's own names.
## Without the control, it's disabled.

#region Constants
## Shown while the CRT preset doesn't have the control.
const NONE_TEXT: String = "--"
#endregion

#region Hooks
func _tv_control_type() -> ControlType:
	return ControlType.CYCLE


func _tv_choices(preset: int) -> PackedStringArray:
	return ColorTemps.temperatures(preset) if ColorTemps.has_choices(preset) else PackedStringArray([NONE_TEXT])
#endregion
