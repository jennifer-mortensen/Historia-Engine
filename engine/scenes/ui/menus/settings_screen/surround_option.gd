@tool
class_name SurroundOption
extends TvControlOption
## The Surround row, which is off or on.

#region Hooks
func _tv_control_type() -> ControlType:
	return ControlType.CYCLE


func _tv_choices(_preset: CrtPreset) -> PackedStringArray:
	return GameText.lines([&"choice_off", &"choice_on"])
#endregion
