@tool
extends ConfirmationDialog
## Finds words in the engine's text or this campaign's, shows each line before and after, and
## replaces them in the lines the author leaves ticked. IDs never change, and neither do slots
## such as {section}, because scripts fill those in by name.

const TextStore = preload("res://addons/game_text/text_store.gd")
const SIZE: Vector2i = Vector2i(1000, 600)
## How much of a long line shows before its first change, in letters.
const LEAD_IN: int = 15

enum Column { ID, BEFORE, AFTER }
## Whose text to change, in the order Where lists them.
enum Where { CAMPAIGN, ENGINE }

var _store: TextStore
var _find_edit: LineEdit = LineEdit.new()
var _replace_edit: LineEdit = LineEdit.new()
var _where: OptionButton = OptionButton.new()
var _match_case: CheckBox = CheckBox.new()
var _tree: Tree = Tree.new()
## What each line found would become, and its row.
var _new_texts: Dictionary[StringName, String] = {}
var _items: Dictionary[StringName, TreeItem] = {}


func _init(store: TextStore) -> void:
	_store = store
	title = "Find and Replace"
	var layout: VBoxContainer = VBoxContainer.new()
	add_child(layout)
	var fields: HBoxContainer = HBoxContainer.new()
	layout.add_child(fields)
	_find_edit.placeholder_text = "Find"
	_replace_edit.placeholder_text = "Replace with"
	for edit: LineEdit in [_find_edit, _replace_edit]:
		edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		edit.text_changed.connect(func(_text: String) -> void: _show_matches())
		fields.add_child(edit)
	_match_case.text = "Match Case"
	_match_case.button_pressed = true
	_match_case.toggled.connect(func(_is_on: bool) -> void: _show_matches())
	fields.add_child(_match_case)
	_where.add_item("In This Campaign's Text", Where.CAMPAIGN)
	_where.add_item("In the Engine's Text", Where.ENGINE)
	_where.tooltip_text = "This campaign's text only has the lines it overrides. The engine's is used by every campaign that doesn't override it."
	_where.item_selected.connect(func(_index: int) -> void: _show_matches())
	fields.add_child(_where)
	_tree.columns = Column.size()
	_tree.hide_root = true
	_tree.column_titles_visible = true
	_tree.set_column_title(Column.ID, "Replace")
	_tree.set_column_title(Column.BEFORE, "Before")
	_tree.set_column_title(Column.AFTER, "After")
	for column: int in Column.values():
		_tree.set_column_title_alignment(column, HORIZONTAL_ALIGNMENT_LEFT)
		_tree.set_column_clip_content(column, true)
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree.item_edited.connect(_update_button)
	layout.add_child(_tree)
	confirmed.connect(_on_confirmed)


## Opens on the campaign's text, if it has any, so the engine's is only changed on purpose.
func ask() -> void:
	var has_campaign: bool = _store.overrides() != null
	_where.set_item_disabled(Where.CAMPAIGN, not has_campaign)
	_where.select(Where.CAMPAIGN if has_campaign else Where.ENGINE)
	_show_matches()
	popup_centered(SIZE * EditorInterface.get_editor_scale())
	_find_edit.grab_focus()
	_find_edit.select_all()


func _is_in_campaign() -> bool:
	return _where.selected == Where.CAMPAIGN


func _show_matches() -> void:
	_tree.clear()
	_new_texts.clear()
	_items.clear()
	_tree.create_item()
	for id: StringName in _store.override_ids() if _is_in_campaign() else _store.ids():
		var text: String = _store.override_of(id) if _is_in_campaign() else _store.text_of(id)
		var new_text: String = _replaced(text)
		if new_text != text:
			_new_texts[id] = new_text
			_items[id] = _add_item(id, text, new_text)
	_update_button()


func _add_item(id: StringName, before: String, after: String) -> TreeItem:
	var item: TreeItem = _tree.create_item()
	item.set_cell_mode(Column.ID, TreeItem.CELL_MODE_CHECK)
	item.set_editable(Column.ID, true)
	item.set_checked(Column.ID, true)
	item.set_text(Column.ID, id)
	var change: int = 0
	while change < mini(before.length(), after.length()) and before[change] == after[change]:
		change += 1
	_show_from(item, Column.BEFORE, before, change - LEAD_IN)
	_show_from(item, Column.AFTER, after, change - LEAD_IN)
	return item


## Shows a line from a letter onwards, so a change late in a long line isn't cut off. Its
## tooltip has the whole line.
func _show_from(item: TreeItem, column: Column, text: String, start: int) -> void:
	item.set_text(column, (text if start <= 0 else "…" + text.substr(start)).replace("\n", " "))
	item.set_tooltip_text(column, text)


## A line with every match replaced, apart from any inside a slot.
func _replaced(text: String) -> String:
	var wanted: String = _find_edit.text
	if wanted.is_empty():
		return text
	var result: String = ""
	var start: int = 0
	while true:
		var found: int = text.find(wanted, start) if _match_case.button_pressed else text.findn(wanted, start)
		if found < 0:
			break
		var slot: int = text.find("{", start)
		var slot_end: int = text.find("}", slot) if slot >= 0 else -1
		if slot_end >= 0 and slot < found:
			# Keep everything up to the end of the slot, then look again after it.
			result += text.substr(start, slot_end + 1 - start)
			start = slot_end + 1
			continue
		result += text.substr(start, found - start) + _replace_edit.text
		start = found + wanted.length()
	return result + text.substr(start)


func _ticked_texts() -> Dictionary[StringName, String]:
	var ticked: Dictionary[StringName, String] = {}
	for id in _items:
		if _items[id].is_checked(Column.ID):
			ticked[id] = _new_texts[id]
	return ticked


func _update_button() -> void:
	var count: int = _ticked_texts().size()
	ok_button_text = "Replace in %d %s" % [count, "Line" if count == 1 else "Lines"]
	get_ok_button().disabled = count == 0


func _on_confirmed() -> void:
	_store.replace(_ticked_texts(), _is_in_campaign())
