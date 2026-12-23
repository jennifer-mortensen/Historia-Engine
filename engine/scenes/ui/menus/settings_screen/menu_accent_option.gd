@tool
class_name MenuAccentOption
extends ChoiceOption
## The Accent Color row in Theme. It only shows the accent color in use. The player can't
## change it, so it's always disabled: see MenuPalette.accent_in_use.

#region Engine Callbacks
func _ready() -> void:
	super()
	disabled = true
	if Engine.is_editor_hint():
		return
	Settings.changed.connect(_on_setting_changed)
	_show_accent()


func _validate_property(property: Dictionary) -> void:
	if property.name in ["choices", "current", "disabled", "enabled_when"]:
		property.usage = PROPERTY_USAGE_NONE  # There's only the accent color to show.
#endregion

#region Private Functions
func _show_accent() -> void:
	choices = [Palette.name_of(MenuPalette.accent_in_use())]
#endregion

#region Signal Handlers
func _on_setting_changed(_setting: StringName) -> void:
	_show_accent()
#endregion
