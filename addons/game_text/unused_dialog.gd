@tool
extends ConfirmationDialog
## Lists text that nothing uses, and deletes the lines the author leaves ticked.

const TextStore = preload("res://addons/game_text/text_store.gd")
const TextUses = preload("res://addons/game_text/text_uses.gd")
const SIZE: Vector2i = Vector2i(900, 500)
const MESSAGE_WIDTH: int = 600

enum Column { ID, TEXT, REASON }

var _store: TextStore
var _uses: TextUses
var _message: Label = Label.new()
var _tree: Tree = Tree.new()
var _engine_items: Array[TreeItem] = []
var _override_items: Array[TreeItem] = []


func _init(store: TextStore, uses: TextUses) -> void:
	_store = store
	_uses = uses
	title = "Find Unused Text"
	var layout: VBoxContainer = VBoxContainer.new()
	add_child(layout)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Without a width, it wraps at every letter and makes the window as tall as the screen.
	_message.custom_minimum_size.x = MESSAGE_WIDTH * EditorInterface.get_editor_scale()
	layout.add_child(_message)
	_tree.columns = Column.size()
	_tree.hide_root = true
	_tree.column_titles_visible = true
	_tree.set_column_title(Column.ID, "Delete")
	_tree.set_column_title(Column.TEXT, "Text")
	_tree.set_column_title(Column.REASON, "Why")
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree.item_edited.connect(_update_button)
	layout.add_child(_tree)
	confirmed.connect(_on_confirmed)


## Searches the project, then shows what it found.
func search() -> void:
	_tree.clear()
	_engine_items.clear()
	_override_items.clear()
	var unsaved: PackedStringArray = _uses.unsaved_files()
	if unsaved.is_empty():
		_list_unused()
	else:
		_message.text = "Save these first, or text they use could look unused:\n%s" % "\n".join(unsaved)
	_tree.visible = not _engine_items.is_empty() or not _override_items.is_empty()
	_update_button()
	popup_centered(SIZE * EditorInterface.get_editor_scale())


func _list_unused() -> void:
	_uses.forget_files()
	_tree.create_item()
	for id in _store.ids():
		if _uses.files_using(id).is_empty():
			_engine_items.append(_add_item(id, _store.text_of(id), "Nothing uses it.", true))
	for id in _store.leftover_overrides():
		var files: PackedStringArray = _uses.files_using(id)
		var reason: String = "Not in the engine's text."
		if not files.is_empty():
			reason += " Used by %s." % ", ".join(files)
		_override_items.append(_add_item(id, _store.override_of(id), reason, files.is_empty()))
	_message.text = "Ticked lines are deleted, along with this campaign's version of them." \
			if _tree.get_root().get_child_count() > 0 else "All text is in use."


func _add_item(id: StringName, text: String, reason: String, is_ticked: bool) -> TreeItem:
	var item: TreeItem = _tree.create_item()
	item.set_cell_mode(Column.ID, TreeItem.CELL_MODE_CHECK)
	item.set_editable(Column.ID, true)
	item.set_checked(Column.ID, is_ticked)
	item.set_text(Column.ID, id)
	item.set_text(Column.TEXT, text.replace("\n", " "))
	item.set_text(Column.REASON, reason)
	return item


func _ticked_ids(items: Array[TreeItem]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for item in items:
		if item.is_checked(Column.ID):
			ids.append(StringName(item.get_text(Column.ID)))
	return ids


func _update_button() -> void:
	var count: int = _ticked_ids(_engine_items).size() + _ticked_ids(_override_items).size()
	ok_button_text = "Delete %d %s" % [count, "Line" if count == 1 else "Lines"]
	get_ok_button().disabled = count == 0


func _on_confirmed() -> void:
	var engine_ids: Array[StringName] = _ticked_ids(_engine_items)
	var override_ids: Array[StringName] = _ticked_ids(_override_items)
	override_ids.append_array(engine_ids.filter(_store.has_override))
	_store.delete(engine_ids, override_ids)
