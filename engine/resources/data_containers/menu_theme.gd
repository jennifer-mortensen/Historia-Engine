@tool
class_name MenuTheme
extends Resource
## A preset for the menus' colors. Save one in MenuThemes.FOLDER and it shows up in the
## settings. Menu text is always white, so keep the menu and highlight colors dark.

#region Exports
## What the settings file calls this preset. It has to be unique. Never change it.
@export var id: StringName = &""
## The name shown to the player.
@export var display_name: String = ""

@export_group("Colors")
## The background of menus and text boxes.
@export var menu_color: StringName = &"black_1"
## The bar behind the selected option.
@export var highlight_color: StringName = &"blue_2"
## The frame around menus and text boxes.
@export var border_color: StringName = &"grey_3"
## Names and settings' values. Pick one that's easy to read on both the menu and the
## highlight, and doesn't look white.
@export var accent_color: StringName = &"brown_4"
#endregion

#region Engine Callbacks
func _validate_property(property: Dictionary) -> void:
	if property.name in ["menu_color", "highlight_color", "border_color", "accent_color"]:
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = Palette.id_list()
#endregion
