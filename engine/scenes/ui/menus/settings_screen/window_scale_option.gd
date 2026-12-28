@tool
class_name WindowScaleOption
extends SettingOption
## The Window Scale row. Only offers the sizes that fit on the player's screen.

#region Constants
## What the row offers in the editor, where there's no game window to measure.
const EDITOR_SCALES: Array = [1, 2, 3, 4]
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		_show_scales(EDITOR_SCALES)
	else:
		_list_scales()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "values"]:
		property.usage = PROPERTY_USAGE_NONE  # They come from the size of the player's screen.
#endregion

#region Private Functions
func _list_scales() -> void:
	_show_scales(range(1, Screen.max_window_scale(get_window(), VideoDisplay.window_resolution()) + 1))


func _show_scales(scales: Array) -> void:
	var names: PackedStringArray = []
	for window_scale: int in scales:
		names.append("%dx" % window_scale)
	ready_choices = names
	values = scales
#endregion

#region Signal Handlers
func _on_setting_changed(changed_setting: StringName) -> void:
	if changed_setting in [Settings.ASPECT_RATIO, Settings.TV_ASPECT_RATIO]:
		_list_scales()  # A 4:3 window is narrower, so more sizes may fit.
	super(changed_setting)
#endregion
