@tool
class_name MenuThemeOption
extends SettingOption
## The Palette row in Theme. It offers every preset in MenuThemes, then Custom: the
## player's own colors.

#region Engine Callbacks
func _ready() -> void:
	var names: PackedStringArray = []
	var ids: Array[StringName] = []
	for theme in MenuThemes.all():
		names.append(theme.display_name)
		ids.append(theme.id)
	names.append(MenuThemes.CUSTOM_NAME)
	ids.append(MenuThemes.CUSTOM)
	choices = names
	values = ids
	super()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "values"]:
		property.usage = PROPERTY_USAGE_NONE  # They come from the presets.
#endregion
