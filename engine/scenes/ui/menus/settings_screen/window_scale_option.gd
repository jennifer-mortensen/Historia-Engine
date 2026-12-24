@tool
class_name WindowScaleOption
extends SettingOption
## The Window Scale row. Only offers the sizes that fit on the player's screen.

#region Engine Callbacks
func _ready() -> void:
	super()
	if not Engine.is_editor_hint():
		_list_scales()
#endregion

#region Private Functions
func _list_scales() -> void:
	var scales: Array = range(1, Screen.max_window_scale(get_window(), VideoDisplay.window_resolution()) + 1)
	var names: PackedStringArray = []
	for window_scale: int in scales:
		names.append("%dx" % window_scale)
	choices = names
	values = scales
#endregion

#region Signal Handlers
func _on_setting_changed(changed_setting: StringName) -> void:
	if changed_setting in [Settings.ASPECT_RATIO, Settings.TV_ASPECT_RATIO]:
		_list_scales()  # A 4:3 window is narrower, so more sizes may fit.
	super(changed_setting)
#endregion
