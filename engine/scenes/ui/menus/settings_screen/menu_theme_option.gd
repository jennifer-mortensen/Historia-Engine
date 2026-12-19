@tool
class_name MenuThemeOption
extends SettingOption
## The Preset row in Theme. It offers every preset in MenuThemes, and shows "Custom" while
## the player uses their own colors.

#region Engine Callbacks
func _ready() -> void:
	var names: PackedStringArray = []
	var ids: Array[StringName] = []
	for theme in MenuThemes.all():
		names.append(theme.display_name)
		ids.append(theme.id)
	choices = names
	values = ids
	super()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "values"]:
		property.usage = PROPERTY_USAGE_NONE  # They come from the presets.
#endregion

#region Public Functions
## While Use Custom is on, no preset applies. Settings still remembers the last one.
func current_text() -> String:
	if not Engine.is_editor_hint() and Settings.get_value(Settings.USE_CUSTOM_COLORS):
		return PresetOption.CUSTOM_TEXT
	return super()
#endregion
