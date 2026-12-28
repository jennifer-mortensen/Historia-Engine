@tool
extends EditorProperty
## Edits game text: a TextBox for a property that holds one ID, or a row of them with buttons
## to add, move and remove for one that holds a list. The property only ever stores IDs.

const TextBox = preload("res://addons/game_text/text_box.gd")
const TextStore = preload("res://addons/game_text/text_store.gd")
const TextUses = preload("res://addons/game_text/text_uses.gd")

var _store: TextStore
var _uses: TextUses
var _is_list: bool
var _allows_new_lines: bool
var _rows: VBoxContainer = VBoxContainer.new()
var _boxes: Array[TextBox] = []
## The IDs the notes were last worked out for. That reads the whole scene, so it isn't done
## again for each letter typed.
var _noted_ids: Array[StringName] = []
var _has_notes: bool = false
var _is_inherited: bool = false


func _init(store: TextStore, uses: TextUses, is_list: bool, allows_new_lines: bool) -> void:
	_store = store
	_uses = uses
	_is_list = is_list
	_allows_new_lines = allows_new_lines
	var layout: VBoxContainer = VBoxContainer.new()
	add_child(layout)
	set_bottom_editor(layout)
	layout.add_child(_rows)
	if is_list:
		var add_button: Button = Button.new()
		add_button.text = "Add"
		add_button.pressed.connect(_on_add_pressed)
		layout.add_child(add_button)
		add_focusable(add_button)


func _enter_tree() -> void:
	_store.changed.connect(_refresh)


func _exit_tree() -> void:
	_store.changed.disconnect(_refresh)


func _update_property() -> void:
	_refresh()


func _refresh() -> void:
	var ids: Array[StringName] = _ids()
	if _boxes.size() != ids.size():
		_build_rows(ids.size())
		_has_notes = false
	for index in ids.size():
		_boxes[index].show_line(ids[index], _store.text_of(ids[index]))
		_boxes[index].show_override(_store.has_override(ids[index]), _store.override_of(ids[index]))
	if not _has_notes or ids != _noted_ids:
		_noted_ids = ids
		_has_notes = true
		_show_notes(ids)


## The IDs the property holds. A copy, so changing it doesn't change the property.
func _ids() -> Array[StringName]:
	var value: Variant = get_edited_object().get(get_edited_property())
	var ids: Array[StringName] = []
	if _is_list:
		ids.assign(value)
	else:
		ids.append(value)
	return ids


## What the property should hold for a set of IDs.
func _value_of(ids: Array[StringName]) -> Variant:
	return ids if _is_list else ids[0]


func _show_notes(ids: Array[StringName]) -> void:
	var object: Object = get_edited_object()
	var property: StringName = get_edited_property()
	var scene: SceneState = _uses.open_scene_with(object)
	_is_inherited = _uses.is_inherited(object, property, scene)
	for index in ids.size():
		var id: StringName = ids[index]
		if id.is_empty():
			_boxes[index].show_note("", false)
		elif not _store.has_line(id):
			_boxes[index].show_note("The engine's text has no line with this ID. Type here to add it.", false)
		elif _is_inherited:
			_boxes[index].show_note("This text is shared. Typing here gives this one its own.", false)
		else:
			var others: PackedStringArray = _uses.others(id, object, property, index, scene)
			var note: String = "Changing this also changes: %s." % ", ".join(others)
			_boxes[index].show_note("" if others.is_empty() else note, not others.is_empty())


func _build_rows(count: int) -> void:
	for row in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	_boxes.clear()
	for index in count:
		var box: TextBox = TextBox.new(_allows_new_lines)
		box.typed.connect(_on_typed.bind(index))
		box.fill_in_allowed.connect(_give_new_line.bind(index))
		box.own_line_wanted.connect(_give_new_line.bind(index))
		add_focusable(box.focus_target())
		_boxes.append(box)
		_rows.add_child(_list_row(box, index, count) if _is_list else box)


## A box in a list, with its number, counted from 0, and its buttons.
func _list_row(box: TextBox, index: int, count: int) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	var number: Label = Label.new()
	number.text = str(index)
	number.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(number)
	row.add_child(box)
	_add_list_button(row, &"MoveUp", "Move up", _move.bind(index, index - 1)).disabled = index == 0
	_add_list_button(row, &"MoveDown", "Move down", _move.bind(index, index + 1)).disabled = index == count - 1
	_add_list_button(row, &"Remove", "Remove", _remove.bind(index))
	return row


func _add_list_button(row: HBoxContainer, icon: StringName, tooltip: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.icon = EditorInterface.get_editor_theme().get_icon(icon, &"EditorIcons")
	button.tooltip_text = tooltip
	button.flat = true
	button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	button.pressed.connect(action)
	row.add_child(button)
	return button


## Gives an item a new ID, and keeps its text.
func _give_new_line(index: int) -> void:
	_write(index, _store.text_of(_ids()[index]), true)


func _write(index: int, text: String, needs_new_id: bool) -> void:
	var ids: Array[StringName] = _ids()
	if needs_new_id:
		ids[index] = _store.new_id(get_edited_object(), get_edited_property())
	_store.write(get_edited_object(), get_edited_property(), _value_of(ids), ids[index], text)


func _move(from: int, to: int) -> void:
	var ids: Array[StringName] = _ids()
	var id: StringName = ids[from]
	ids.remove_at(from)
	ids.insert(to, id)
	emit_changed(get_edited_property(), ids)


func _remove(index: int) -> void:
	var ids: Array[StringName] = _ids()
	ids.remove_at(index)
	emit_changed(get_edited_property(), ids)


func _on_add_pressed() -> void:
	var ids: Array[StringName] = _ids()
	ids.append(&"")
	emit_changed(get_edited_property(), ids)


func _on_typed(text: String, index: int) -> void:
	var id: StringName = _ids()[index]
	_write(index, text, id.is_empty() or (_is_inherited and _store.has_line(id)))
