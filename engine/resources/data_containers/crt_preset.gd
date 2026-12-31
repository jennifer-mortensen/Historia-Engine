@tool
class_name CrtPreset
extends Resource
## One choice of the CRT Preset setting, and everything about the TV it stands for: its
## picture, its speakers, and which controls it has. To add one, save it in
## data/crt_presets, add it to CrtPresets.ALL, and if it's a TV, give it a TvOverlay in
## tv_display.tscn.
## Controls are named by their setting, such as sharpness: see Settings.PICTURE_CONTROLS and
## Settings.SOUND_CONTROLS.

#region Enums
## How the speakers share the sound: each its own, both the same, or spread out past them. The
## settings file saves these numbers, so add new ones at the end.
enum SoundMode { STEREO, MONO, SURROUND }
#endregion

#region Exports
## What the settings file calls this preset. It has to be unique. Never change it.
@export var id: StringName = &""
## The name shown to the player.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var display_name: StringName = &""
## Shown in the help box while this preset is picked.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var description: StringName = &""
## Whether this stands for a whole TV, rather than just a filter. TVs are meant to be 4:3, so
## they share a picture shape of their own, and each shows its own display when its controls
## change.
@export var is_tv: bool = false
## Why the values are what they are. Only for us: the game never shows it.
@export_multiline var notes: String = ""

@export_group("Picture")
## The CRT filter, using crt.gdshader. Leave empty for a clean picture.
@export var material: ShaderMaterial = null
## What the Color Temp control picks from. Leave empty if there's no such control.
@export var color_temps: Array[ColorTemp] = []

@export_group("Sound")
## Leave empty to play the sound as it is.
@export var speakers: TvSpeakers = null
## The sound modes the player can pick from, in the order the settings show them. With only one,
## the player can't change it. The one it starts in has to be here: see Control Defaults.
@export var sound_modes: Array[SoundMode] = [SoundMode.MONO, SoundMode.STEREO, SoundMode.SURROUND]

@export_group("Controls")
## Where a control starts, for those that don't start at Settings.TV_CONTROL_DEFAULTS.
@export var control_defaults: Dictionary[StringName, int] = {}
## The controls this doesn't have, or can't change, as on the real set. They're greyed out,
## and stay at their defaults. Color Temp goes by Color Temps
## instead, and Sound Mode by Sound Modes.
@export var missing_controls: Array[StringName] = []
#endregion

#region Public Functions
## What the TV calls each of its color temperatures.
func color_temp_names() -> PackedStringArray:
	var found: PackedStringArray = []
	for color_temp in color_temps:
		found.append(color_temp.display_name)
	return found


## What to multiply the picture's red, green and blue light by, for one of the color
## temperatures. No change if there isn't one.
func color_temp_light(choice: int) -> Vector3:
	return color_temps[choice].balanced_light() if choice < color_temps.size() else Vector3.ONE
#endregion
