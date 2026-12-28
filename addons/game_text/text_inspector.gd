@tool
extends EditorInspectorPlugin
## Finds every property marked with GameText.BOX and gives it a TextProperty.

const TextProperty = preload("res://addons/game_text/text_property.gd")
const TextStore = preload("res://addons/game_text/text_store.gd")
const TextUses = preload("res://addons/game_text/text_uses.gd")

var _store: TextStore
var _uses: TextUses


func _init(store: TextStore, uses: TextUses) -> void:
	_store = store
	_uses = uses


func _can_handle(_object: Object) -> bool:
	return true


func _parse_property(object: Object, type: Variant.Type, name: String,
		hint_type: PropertyHint, hint_string: String, _usage_flags: int, _wide: bool) -> bool:
	if hint_string != GameText.BOX:
		return false
	if object.is_class("MultiNodeEdit"):
		# Typing here would give every selected node the same line.
		var note: Label = Label.new()
		note.text = "%s: select one node at a time to edit its text." % name.capitalize()
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_custom_control(note)
		return true
	var is_list: bool = type == TYPE_ARRAY and (object.get(name) as Array).get_typed_builtin() == TYPE_STRING_NAME
	if type != TYPE_STRING_NAME and not is_list:
		push_error("Game Text Editor: '%s' on %s is marked as game text, so it has to be a StringName or an Array[StringName]."
			% [name, object])
		return false
	add_property_editor(name, TextProperty.new(_store, _uses, is_list, hint_type == PROPERTY_HINT_MULTILINE_TEXT))
	return true
