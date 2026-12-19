@tool
class_name ColorSet
extends Resource
## A list of palette colors to choose from, such as the skin colors a player may pick.

#region Exports
## The colors' palette IDs, in the order they're offered.
@export var colors: Array[StringName] = []
#endregion

#region Engine Callbacks
func _validate_property(property: Dictionary) -> void:
	if property.name == "colors":
		# Gives each entry in the list a dropdown of every color.
		property.hint = PROPERTY_HINT_TYPE_STRING
		property.hint_string = "%d/%d:%s" % [TYPE_STRING_NAME, PROPERTY_HINT_ENUM, Palette.id_list()]
#endregion

#region Public Functions
## The colors' names, as shown to the player, in the same order.
func color_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for id in colors:
		names.append(Palette.name_of(id))
	return names
#endregion
