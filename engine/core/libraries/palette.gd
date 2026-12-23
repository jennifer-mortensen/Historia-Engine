@tool
@abstract
class_name Palette
extends Object
## Looks up the game's colors. Every color has an ID made of its ramp and its shade,
## counted from 1, the darkest: "blue_4" is the lightest blue. Refer to colors by ID, never
## by value, so changing one in the palette file updates everything that uses it.

#region Constants
const DEFINITIONS: ColorDefinitions = preload("res://data/palette/color_definitions.tres")
## Colors that code needs by name.
const BLACK: StringName = &"black_1"
const DARK_GREY: StringName = &"grey_1"
const GREY: StringName = &"grey_2"
const WHITE: StringName = &"grey_3"
const GOLD: StringName = &"brown_4"
const NAVY: StringName = &"blue_2"
## What a missing color shows as, so mistakes are easy to see.
const MISSING: Color = Color.MAGENTA
#endregion

#region Public Functions
static func has_color(id: StringName) -> bool:
	return _ramp_of(id) != null


static func color_of(id: StringName) -> Color:
	var ramp: ColorRamp = _ramp_of(id)
	if ramp == null:
		push_error("Palette: there's no color '%s'." % id)
		return MISSING
	return ramp.colors[_shade_of(ramp, id)]


## A color's name, as shown to the player.
static func name_of(id: StringName) -> String:
	var ramp: ColorRamp = _ramp_of(id)
	if ramp == null:
		push_error("Palette: there's no color '%s'." % id)
		return id
	return ramp.names[_shade_of(ramp, id)]


## The next darker shade in the same ramp, or the color itself if it's the darkest.
static func darker(id: StringName) -> StringName:
	var ramp: ColorRamp = _ramp_of(id)
	return id if ramp == null else ramp.color_id(maxi(_shade_of(ramp, id) - 1, 0))


## The lightest shade in the same ramp.
static func lightest(id: StringName) -> StringName:
	var ramp: ColorRamp = _ramp_of(id)
	return id if ramp == null else ramp.color_id(ramp.colors.size() - 1)


## How well two colors stand out from each other, from 1 (not at all) to 21 (black on
## white). It's the standard formula for checking that text is readable.
static func contrast(id: StringName, other_id: StringName) -> float:
	var brightness: float = color_of(id).srgb_to_linear().get_luminance()
	var other_brightness: float = color_of(other_id).srgb_to_linear().get_luminance()
	return (maxf(brightness, other_brightness) + 0.05) / (minf(brightness, other_brightness) + 0.05)


## Every ID, separated by commas, for dropdowns in the inspector.
static func id_list() -> String:
	var ids: PackedStringArray = []
	for ramp in DEFINITIONS.ramps:
		for index in ramp.colors.size():
			ids.append(ramp.color_id(index))
	return ",".join(ids)
#endregion

#region Private Functions
## The ramp a color is in, or null if there's no such color.
static func _ramp_of(id: StringName) -> ColorRamp:
	for ramp in DEFINITIONS.ramps:
		if _shade_of(ramp, id) >= 0:
			return ramp
	return null


## A color's position in a ramp, counted from 0, or -1 if it isn't in it.
static func _shade_of(ramp: ColorRamp, id: StringName) -> int:
	for index in ramp.colors.size():
		if ramp.color_id(index) == id:
			return index
	return -1
#endregion
