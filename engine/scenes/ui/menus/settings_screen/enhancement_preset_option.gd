@tool
class_name EnhancementPresetOption
extends PresetOption
## The Preset row in Enhancements. The presets themselves are in EnhancementPresets.

#region Preset Hooks
func _preset_names() -> PackedStringArray:
	return EnhancementPresets.NAMES


func _apply_preset(index: int) -> void:
	EnhancementPresets.apply(index)


func _find_preset() -> int:
	return EnhancementPresets.find_current()
#endregion
