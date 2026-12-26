@tool
@abstract
class_name ColorTemps
extends Object
## The colors of white a TV's Color Temp control picks from. Only some CRT presets have one,
## as on the real sets.

#region Constants
## Each preset's choices, in the order of Settings.CrtPreset. Empty for a preset without the
## control. name is what the TV calls it, kelvin its temperature, and light how much red,
## green and blue light white has.
const ALL: Array[Array] = [
	[],
	[],
	# Studio: D65, D93 and D56.
	[
		{"name": "STD", "kelvin": 6500, "light": Vector3(1.0, 1.0, 1.0)},
		{"name": "COL1", "kelvin": 9300, "light": Vector3(0.63, 0.753, 1.0)},
		{"name": "COL2", "kelvin": 5600, "light": Vector3(1.0, 0.874, 0.776)},
	],
	[],
	# Millennium: the temperatures are estimates.
	[
		{"name": "Cool", "kelvin": 11000, "light": Vector3(0.571, 0.664, 1.0)},
		{"name": "Neutral", "kelvin": 8000, "light": Vector3(0.766, 0.802, 1.0)},
		{"name": "Warm", "kelvin": 6500, "light": Vector3(1.0, 1.0, 1.0)},
	],
	[],
]
## How bright red, green and blue light each look.
const LUMINANCE: Vector3 = Vector3(0.2126, 0.7152, 0.0722)
#endregion

#region Public Functions
## True if a preset has the control.
static func has_choices(preset: int) -> bool:
	return not ALL[preset].is_empty()


## What the TV calls each of a preset's choices.
static func names(preset: int) -> PackedStringArray:
	var found: PackedStringArray = []
	for choice: Dictionary in ALL[preset]:
		found.append(choice.name)
	return found


## The temperature of each of a preset's choices, such as 6500K.
static func temperatures(preset: int) -> PackedStringArray:
	var found: PackedStringArray = []
	for choice: Dictionary in ALL[preset]:
		found.append("%dK" % choice.kelvin)
	return found


## What to multiply the picture's red, green and blue light by. Balanced so white stays as
## bright, and only its color changes.
static func light(preset: int, choice: int) -> Vector3:
	if choice >= ALL[preset].size():
		return Vector3.ONE
	var white: Vector3 = ALL[preset][choice].light
	return white / white.dot(LUMINANCE)
#endregion
