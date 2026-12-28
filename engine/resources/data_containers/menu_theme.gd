@tool
class_name MenuTheme
extends Resource
## A preset for the menus' colors. Save one in MenuThemes.FOLDER and it shows up in the
## settings. Menu text is always white, so keep the menu and highlight colors dark.

#region Exports
## What the settings file calls this preset. It has to be unique. Never change it.
@export var id: StringName = &""
## The name shown to the player. A campaign can override it.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var display_name: StringName = &""
## Shown in the help box while this preset is picked. Leave empty to show the Palette
## row's own help text.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var description: StringName = &""

@export_group("Colors")
## The background of menus and text boxes.
@export var menu_color: StringName = Palette.BLACK
## The bar behind the selected option.
@export var highlight_color: StringName = Palette.NAVY
## The frame around menus and text boxes.
@export var border_color: StringName = Palette.WHITE
## Names and settings' values. Pick one that's easy to read on both the menu and the
## highlight, and doesn't look white.
@export var accent_color: StringName = Palette.GOLD
#endregion

#region Engine Callbacks
func _validate_property(property: Dictionary) -> void:
	if property.name in ["menu_color", "highlight_color", "border_color", "accent_color"]:
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = Palette.id_list()
#endregion
