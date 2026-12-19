@abstract
class_name EnhancementPresets
extends Object
## The named sets of enhancements. A preset only changes the settings it lists, so the
## standard video and audio settings aren't touched. Neither is Modern Music.

#region Constants
const SETTINGS: Script = preload("res://engine/services/settings/settings.gd")

const NAMES: PackedStringArray = ["Enhanced", "Classic (Ultrawide)", "Classic", "Purist"]
## Each preset's values, in the same order as NAMES.
const VALUES: Array[Dictionary] = [
	{
		SETTINGS.ULTRAWIDE: true,
		SETTINGS.DISABLE_SPRITE_FLICKER: true,
		SETTINGS.OUTLINES_ARE_FREE: true,
		SETTINGS.AMBIENT_LIGHT: true,
		SETTINGS.DYNAMIC_SHADOWS: true,
		SETTINGS.WEATHER: true,
		SETTINGS.SMOOTH_DAY_NIGHT: true,
		SETTINGS.SPRITE_ENHANCEMENTS: true,
		SETTINGS.EDGE_SCROLLING_FIX: SETTINGS.EdgeScrollingFix.FIX_OVERSCAN,
		SETTINGS.BUTTON_PROMPTS: true,
		SETTINGS.AUDIO_PROCESSING: true,
		SETTINGS.AMBIENT_SOUNDS: true,
		SETTINGS.MUMBLE_SPEECH: true,
		SETTINGS.FOOTSTEPS: true,
	},
	{
		SETTINGS.ULTRAWIDE: true,
		SETTINGS.DISABLE_SPRITE_FLICKER: true,
		SETTINGS.OUTLINES_ARE_FREE: false,
		SETTINGS.AMBIENT_LIGHT: false,
		SETTINGS.DYNAMIC_SHADOWS: false,
		SETTINGS.WEATHER: false,
		SETTINGS.SMOOTH_DAY_NIGHT: false,
		SETTINGS.SPRITE_ENHANCEMENTS: false,
		SETTINGS.EDGE_SCROLLING_FIX: SETTINGS.EdgeScrollingFix.FIX_OVERSCAN,
		SETTINGS.BUTTON_PROMPTS: true,
		SETTINGS.AUDIO_PROCESSING: true,
		SETTINGS.AMBIENT_SOUNDS: false,
		SETTINGS.MUMBLE_SPEECH: false,
		SETTINGS.FOOTSTEPS: false,
	},
	{
		SETTINGS.ULTRAWIDE: false,
		SETTINGS.DISABLE_SPRITE_FLICKER: true,
		SETTINGS.OUTLINES_ARE_FREE: false,
		SETTINGS.AMBIENT_LIGHT: false,
		SETTINGS.DYNAMIC_SHADOWS: false,
		SETTINGS.WEATHER: false,
		SETTINGS.SMOOTH_DAY_NIGHT: false,
		SETTINGS.SPRITE_ENHANCEMENTS: false,
		SETTINGS.EDGE_SCROLLING_FIX: SETTINGS.EdgeScrollingFix.CROP_OVERSCAN,
		SETTINGS.BUTTON_PROMPTS: true,
		SETTINGS.AUDIO_PROCESSING: true,
		SETTINGS.AMBIENT_SOUNDS: false,
		SETTINGS.MUMBLE_SPEECH: false,
		SETTINGS.FOOTSTEPS: false,
	},
	{
		SETTINGS.ULTRAWIDE: false,
		SETTINGS.DISABLE_SPRITE_FLICKER: false,
		SETTINGS.OUTLINES_ARE_FREE: false,
		SETTINGS.AMBIENT_LIGHT: false,
		SETTINGS.DYNAMIC_SHADOWS: false,
		SETTINGS.WEATHER: false,
		SETTINGS.SMOOTH_DAY_NIGHT: false,
		SETTINGS.SPRITE_ENHANCEMENTS: false,
		SETTINGS.EDGE_SCROLLING_FIX: SETTINGS.EdgeScrollingFix.OFF,
		SETTINGS.BUTTON_PROMPTS: false,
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
	# Outlines Are Free does nothing while flicker is disabled, so it doesn't count then.
	var ignored: Array[StringName] = []
	if Settings.get_value(SETTINGS.DISABLE_SPRITE_FLICKER):
		ignored.append(SETTINGS.OUTLINES_ARE_FREE)
	return SettingPresets.find(VALUES, ignored)
#endregion
