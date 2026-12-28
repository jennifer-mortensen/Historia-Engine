@abstract
class_name EnhancementPresets
extends Object
## The named sets of enhancements. A preset only changes the settings it lists, so the
## standard video and audio settings (Aspect Ratio and CRT Preset included) aren't touched.
## Neither are Modern Music and Button Prompts.

#region Constants
const SETTINGS: Script = preload("res://engine/services/settings/settings.gd")

## The IDs of the presets' names in GameText.
const NAMES: Array[StringName] = [&"enhancement_preset_enhanced", &"enhancement_preset_classic",
	&"enhancement_preset_purist"]
## Each preset's values, in the same order as NAMES.
const VALUES: Array[Dictionary] = [
	{
		SETTINGS.REMOVE_SPRITE_LIMIT: true,
		SETTINGS.OUTLINES_ADD_FLICKER: false,
		SETTINGS.AMBIENT_LIGHT: true,
		SETTINGS.DYNAMIC_SHADOWS: true,
		SETTINGS.WEATHER: true,
		SETTINGS.SMOOTH_DAY_NIGHT: true,
		SETTINGS.SPRITE_ENHANCEMENTS: true,
		SETTINGS.EDGE_SCROLLING_FIX: SETTINGS.EdgeScrollingFix.FIX_OVERSCAN,
		SETTINGS.AUDIO_PROCESSING: true,
		SETTINGS.AMBIENT_SOUNDS: true,
		SETTINGS.MUMBLE_SPEECH: true,
		SETTINGS.FOOTSTEPS: true,
	},
	{
		SETTINGS.REMOVE_SPRITE_LIMIT: true,
		SETTINGS.OUTLINES_ADD_FLICKER: true,
		SETTINGS.AMBIENT_LIGHT: false,
		SETTINGS.DYNAMIC_SHADOWS: false,
		SETTINGS.WEATHER: false,
		SETTINGS.SMOOTH_DAY_NIGHT: false,
		SETTINGS.SPRITE_ENHANCEMENTS: false,
		SETTINGS.EDGE_SCROLLING_FIX: SETTINGS.EdgeScrollingFix.FIX_OVERSCAN,
		SETTINGS.AUDIO_PROCESSING: true,
		SETTINGS.AMBIENT_SOUNDS: false,
		SETTINGS.MUMBLE_SPEECH: false,
		SETTINGS.FOOTSTEPS: false,
	},
	{
		SETTINGS.REMOVE_SPRITE_LIMIT: false,
		SETTINGS.OUTLINES_ADD_FLICKER: true,
		SETTINGS.AMBIENT_LIGHT: false,
		SETTINGS.DYNAMIC_SHADOWS: false,
		SETTINGS.WEATHER: false,
		SETTINGS.SMOOTH_DAY_NIGHT: false,
		SETTINGS.SPRITE_ENHANCEMENTS: false,
		SETTINGS.EDGE_SCROLLING_FIX: SETTINGS.EdgeScrollingFix.OFF,
		SETTINGS.AUDIO_PROCESSING: false,
		SETTINGS.AMBIENT_SOUNDS: false,
		SETTINGS.MUMBLE_SPEECH: false,
		SETTINGS.FOOTSTEPS: false,
	},
]
#endregion

#region Public Functions
## Changes the settings to match a preset.
static func apply(index: int) -> void:
	SettingPresets.apply(VALUES[index])


## Which preset the settings match right now, or SettingPresets.CUSTOM.
static func find_current() -> int:
	# Outlines Add Flicker does nothing without a sprite limit, so it doesn't count then.
	var ignored: Array[StringName] = []
	if Settings.get_value(SETTINGS.REMOVE_SPRITE_LIMIT):
		ignored.append(SETTINGS.OUTLINES_ADD_FLICKER)
	return SettingPresets.find(VALUES, ignored)
#endregion
