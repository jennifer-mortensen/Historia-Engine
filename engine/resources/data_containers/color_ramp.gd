@tool
class_name ColorRamp
extends Resource
## One family of colors in the palette, from dark to light, such as the blues. Its colors
## are meant to be used together for shading. See ColorDefinitions.

#region Exports
## The start of each color's ID, such as "blue". Never change it: saves refer to it.
@export var id: StringName = &"":
	set(value):
		id = value
		resource_name = value  # So the inspector shows which ramp this is.
## Each color's name, as shown to the player, in the same order as Colors.
@export var names: PackedStringArray = []
## The colors, from dark to light. The first one's ID is "blue_1", and so on, so don't
## remove or reorder them. Changing a color is fine, and updates everything that uses it.
@export var colors: PackedColorArray = []
#endregion

#region Public Functions
## The ID of the color at a position in Colors, counted from 0.
func color_id(index: int) -> StringName:
	return StringName("%s_%d" % [id, index + 1])
#endregion
