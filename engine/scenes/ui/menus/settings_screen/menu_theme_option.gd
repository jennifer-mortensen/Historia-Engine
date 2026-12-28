@tool
class_name MenuThemeOption
extends SettingOption
## The Palette row in Theme. It offers every preset in MenuThemes, then Custom: the
## player's own colors.

#region Engine Callbacks
func _ready() -> void:
	var names: Array[StringName] = []
	var ids: Array[StringName] = []
	var help: Array[StringName] = []
	for theme in MenuThemes.all():
		names.append(theme.display_name)
		ids.append(theme.id)
		help.append(theme.description)
	names.append(SettingPresets.CUSTOM_NAME)
	ids.append(MenuThemes.CUSTOM)
	help.append(&"")  # Custom shows the row's own help text.
	choices = names
	values = ids
	choice_help = help
	super()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "values", "choice_help"]:
		property.usage = PROPERTY_USAGE_NONE  # They come from the presets.
#endregion

#region Private Functions
## Picking a palette does the same as resetting would.
func _can_reset() -> bool:
	return false
#endregion
