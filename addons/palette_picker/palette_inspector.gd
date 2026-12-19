@tool
extends EditorInspectorPlugin
## Finds every property whose dropdown is the whole palette (see Palette.id_list) and gives
## it a PalettePicker. Other dropdowns are left alone.

const PalettePicker = preload("res://addons/palette_picker/palette_picker.gd")


func _can_handle(_object: Object) -> bool:
	return true


func _parse_property(_object: Object, type: Variant.Type, name: String,
		hint_type: PropertyHint, hint_string: String, _usage_flags: int, _wide: bool) -> bool:
	if type != TYPE_STRING_NAME or hint_type != PROPERTY_HINT_ENUM:
		return false
	if hint_string != Palette.id_list():
		return false
	add_property_editor(name, PalettePicker.new())
	return true
