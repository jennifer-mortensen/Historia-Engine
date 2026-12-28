@abstract
class_name SettingPresets
extends Object
## Functions for presets: named sets of settings, each a dictionary of setting names and
## values. A preset only changes the settings it lists.

#region Constants
## What find returns when the settings match no preset.
const CUSTOM: int = -1
## What a preset row shows while the settings match none of its presets, as an ID in GameText.
const CUSTOM_NAME: StringName = &"preset_custom"
#endregion

#region Public Functions
## Changes the settings to match a preset.
static func apply(preset: Dictionary) -> void:
	for setting: StringName in preset:
		Settings.set_value(setting, preset[setting])


## True if every setting a preset lists has its value, except the settings in ignored.
static func matches(preset: Dictionary, ignored: Array[StringName] = []) -> bool:
	for setting: StringName in preset:
		if not ignored.has(setting) and Settings.get_value(setting) != preset[setting]:
			return false
	return true


## The index of the first preset the settings match, or CUSTOM.
static func find(presets: Array[Dictionary], ignored: Array[StringName] = []) -> int:
	for index in presets.size():
		if matches(presets[index], ignored):
			return index
	return CUSTOM
#endregion
