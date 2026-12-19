@tool
extends EditorPlugin
## Adds swatches to the Inspector's palette dropdowns. It's only an editor aid: the saved
## values are the same with or without it.

const PaletteInspector = preload("res://addons/palette_picker/palette_inspector.gd")

var _inspector: EditorInspectorPlugin


func _enter_tree() -> void:
	_inspector = PaletteInspector.new()
	add_inspector_plugin(_inspector)


func _exit_tree() -> void:
	remove_inspector_plugin(_inspector)
