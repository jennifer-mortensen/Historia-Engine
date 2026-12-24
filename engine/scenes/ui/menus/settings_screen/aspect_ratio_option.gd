@tool
class_name AspectRatioOption
extends SettingOption
## The Aspect Ratio row. While the CRT preset is a TV, it shows that TV's own shape. The
## player's choice is kept, and comes back with a preset that isn't a TV. Its enabled_when
## script locks it meanwhile.

#region Private Functions
func _stored_value() -> Variant:
	return Settings.picture_shape()
#endregion

#region Signal Handlers
func _on_setting_changed(changed_setting: StringName) -> void:
	if changed_setting == Settings.CRT_PRESET:
		_show_setting()
	super(changed_setting)
#endregion
