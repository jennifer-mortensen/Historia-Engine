@tool
class_name MenuColorOption
extends SettingOption
## One of the custom menu color rows. It offers the colors in its setting's ColorSet: see
## Settings.COLOR_SETS. Unless the palette is Custom, it shows the preset's color instead.

#region Engine Callbacks
func _ready() -> void:
	var color_set: ColorSet = SETTINGS.COLOR_SETS.get(setting)
	if color_set != null:
		ready_choices = color_set.color_names()
		values = color_set.colors
	super()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "values"]:
		property.usage = PROPERTY_USAGE_NONE  # They come from the ColorSet.
#endregion

#region Public Functions
## The preset's color might not be one of the choices, so this goes by what's in use.
func current_text() -> String:
	if Engine.is_editor_hint():
		return super()
	return Palette.name_of(MenuPalette.color_in_use(setting))
#endregion

#region Signal Handlers
func _on_setting_changed(changed_setting: StringName) -> void:
	super(changed_setting)
	if changed_setting == Settings.MENU_THEME:
		changed.emit()
#endregion
