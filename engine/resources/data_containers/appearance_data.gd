@tool

class_name AppearanceData
extends Resource
## Contains data about an object's appearance.

#region Export Variables
## The appearance of the object as a texture.
@export var appearance: Texture2D = null:
	set(value):
		appearance = value
		emit_changed()
@export var ground_shadow: bool = true:
	set(value):
		ground_shadow = value
		emit_changed()
#endregion

#region Primary Functions
## Standard constructor.
func _init(p_appearance: Texture2D = null, p_ground_shadow: bool = true) -> void:
	self.appearance = p_appearance
	self.ground_shadow = p_ground_shadow
#endregion
