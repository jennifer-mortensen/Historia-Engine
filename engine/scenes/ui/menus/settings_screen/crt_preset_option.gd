@tool
class_name CrtPresetOption
extends SettingOption
## The CRT Preset row. It offers every preset in CrtPresets.

#region Engine Callbacks
func _ready() -> void:
	var names: PackedStringArray = []
	var ids: Array[StringName] = []
	var help: PackedStringArray = []
	for preset in CrtPresets.ALL:
		names.append(preset.display_name)
		ids.append(preset.id)
		help.append(preset.description)
	choices = names
	values = ids
	choice_help = help
	super()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "values", "choice_help"]:
		property.usage = PROPERTY_USAGE_NONE  # They come from the presets.
#endregion
