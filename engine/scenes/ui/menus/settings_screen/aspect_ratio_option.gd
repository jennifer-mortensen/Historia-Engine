@tool
class_name AspectRatioOption
extends SettingOption
## The Aspect Ratio row. While the CRT preset is a TV, it shows and changes the shape the TVs
## share instead: see Settings.picture_shape. The TVs are meant to be 4:3, so Confirm Choice
## only asks on a TV.

#region Exports
@export_group("TVs")
## Help text for each choice while the CRT preset is a TV, in the same order.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var tv_choice_help: Array[StringName] = []
#endregion

#region Public Functions
func get_settings() -> Array[StringName]:
	return [setting, Settings.TV_ASPECT_RATIO]


func get_help_text() -> String:
	if not Engine.is_editor_hint() and Settings.is_tv_set() and current < tv_choice_help.size():
		return GameText.line(tv_choice_help[current])
	return super()
#endregion

#region Private Functions
## The setting this shows right now.
func _setting_in_use() -> StringName:
	return Settings.TV_ASPECT_RATIO if Settings.is_tv_set() else setting


func _reset() -> void:
	Settings.reset([_setting_in_use()])


func _stored_value() -> Variant:
	return Settings.picture_shape()


func _store(value: Variant) -> void:
	Settings.set_value(_setting_in_use(), value)


func _asks_first(index: int) -> bool:
	return Settings.is_tv_set() and super(index)
#endregion

#region Signal Handlers
func _on_setting_changed(changed_setting: StringName) -> void:
	if changed_setting in [Settings.CRT_PRESET, Settings.TV_ASPECT_RATIO]:
		_show_setting()
	super(changed_setting)
#endregion
