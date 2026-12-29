@tool
extends VBoxContainer
## The Game Text Editor tab: every line of the engine's text beside this campaign's version, with a
## search, and an editor for the selected line.

const TextStore = preload("res://addons/game_text/text_store.gd")
const TextUses = preload("res://addons/game_text/text_uses.gd")
const LineEditor = preload("res://addons/game_text/line_editor.gd")
const AddLineDialog = preload("res://addons/game_text/add_line_dialog.gd")
const ReplaceDialog = preload("res://addons/game_text/replace_dialog.gd")
const UnusedDialog = preload("res://addons/game_text/unused_dialog.gd")

enum Column { ID, ENGINE, CAMPAIGN }

const BLANK: String = "(says nothing)"
const FADED: Color = Color(1.0, 1.0, 1.0, 0.4)
const NORMAL: Color = Color(1.0, 1.0, 1.0, 0.85)
const EDITOR_WIDTH: int = 360
## The script editor's own shortcuts, so these follow any keys the author has changed.
const FIND_SHORTCUT: String = "script_text_editor/find"
const REPLACE_SHORTCUT: String = "script_text_editor/replace"

var _store: TextStore
## The IDs the list was last built from, and each one's row. Some may be hidden by the search.
var _built_ids: Array[StringName] = []
var _items: Dictionary[StringName, TreeItem] = {}
var _selected: StringName = &""
var _find_shortcut: Shortcut = EditorInterface.get_editor_settings().get_shortcut(FIND_SHORTCUT)

var _search: LineEdit = LineEdit.new()
var _campaign_label: Label = Label.new()
var _create_button: Button = Button.new()
var _tree: Tree = Tree.new()
var _line_editor: LineEditor = LineEditor.new()
var _add_dialog: AddLineDialog
var _replace_dialog: ReplaceDialog
var _unused_dialog: UnusedDialog
var _error_dialog: AcceptDialog = AcceptDialog.new()


func _init(store: TextStore, uses: TextUses) -> void:
	_store = store
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_add_dialog = AddLineDialog.new(store)
	_replace_dialog = ReplaceDialog.new(store)
	_unused_dialog = UnusedDialog.new(store, uses)
	add_child(_add_dialog)
	add_child(_replace_dialog)
	add_child(_unused_dialog)
	add_child(_error_dialog)
	_build_toolbar()
	_build_campaign_row()
	_build_columns()
	_add_dialog.line_wanted.connect(_on_line_wanted)
	store.changed.connect(_on_store_changed)


func _notification(what: int) -> void:
	if what != NOTIFICATION_VISIBILITY_CHANGED:
		return
	if is_visible_in_tree():
		refresh()
		_search.grab_focus()  # The shortcuts only work while the focus is in this tab.
	else:
		_line_editor.lock_engine_text()


## Moves to the search box, but only while the author is working in this tab.
func _shortcut_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused == null or not is_ancestor_of(focused):
		return
	if _find_shortcut.matches_event(event):
		_search.grab_focus()
		_search.select_all()
		accept_event()


## Shows the tables as they are now. The rows are only rebuilt when lines come or go, so
## typing doesn't lose its place.
func refresh() -> void:
	_show_campaign()
	if _store.ids() != _built_ids:
		_build_rows()
	else:
		for id in _items:
			_show_row(id)
	_show_selected()


#region Building
func _build_toolbar() -> void:
	var toolbar: HBoxContainer = HBoxContainer.new()
	add_child(toolbar)
	_search.placeholder_text = "Search text and IDs"
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.text_changed.connect(_on_search_changed)
	toolbar.add_child(_search)
	var replace_button: Button = Button.new()
	replace_button.text = "Find and Replace"
	replace_button.shortcut = EditorInterface.get_editor_settings().get_shortcut(REPLACE_SHORTCUT)
	replace_button.shortcut_context = self
	replace_button.pressed.connect(_replace_dialog.ask)
	toolbar.add_child(replace_button)
	var add_button: Button = Button.new()
	add_button.text = "Add Line for a Script"
	add_button.pressed.connect(_add_dialog.ask)
	toolbar.add_child(add_button)
	var unused_button: Button = Button.new()
	unused_button.text = "Find Unused Text"
	unused_button.pressed.connect(_unused_dialog.search)
	toolbar.add_child(unused_button)


func _build_campaign_row() -> void:
	var row: HBoxContainer = HBoxContainer.new()
	add_child(row)
	row.add_child(_campaign_label)
	_create_button.text = "Create Its Text File"
	_create_button.pressed.connect(_on_create_pressed)
	row.add_child(_create_button)


func _build_columns() -> void:
	var columns: HSplitContainer = HSplitContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(columns)
	_tree.columns = Column.size()
	_tree.hide_root = true
	_tree.column_titles_visible = true
	_tree.select_mode = Tree.SELECT_ROW
	_tree.set_column_title(Column.ID, "ID")
	_tree.set_column_title(Column.ENGINE, "Engine's Text")
	_tree.set_column_title(Column.CAMPAIGN, "This Campaign's Text")
	for column: int in Column.values():
		_tree.set_column_title_alignment(column, HORIZONTAL_ALIGNMENT_LEFT)
		_tree.set_column_clip_content(column, true)
	_tree.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tree.item_selected.connect(_on_item_selected)
	columns.add_child(_tree)
	_line_editor.custom_minimum_size.x = EDITOR_WIDTH * EditorInterface.get_editor_scale()
	_line_editor.engine_text_typed.connect(func(text: String) -> void: _store.set_line(_selected, text))
	_line_editor.override_typed.connect(func(text: String) -> void: _store.set_override(_selected, text))
	_line_editor.override_toggled.connect(func(is_on: bool) -> void: _store.toggle_override(_selected, is_on))
	columns.add_child(_line_editor)
#endregion


#region Showing
func _show_campaign() -> void:
	var campaign: Campaign = Campaigns.current()
	_create_button.visible = campaign != null and _store.overrides() == null
	if campaign == null:
		_campaign_label.text = "No campaign to override text in. Choose one in Project Settings > %s." % Campaigns.SETTING
	elif _store.overrides() == null:
		_campaign_label.text = "%s has no text of its own yet." % campaign.resource_path
	else:
		_campaign_label.text = "Campaign: %s" % campaign.resource_path


## Makes a row for each line that fits the search. The selected line stays selected if it
## still has a row.
func _build_rows() -> void:
	_built_ids = _store.ids()
	_items.clear()
	_tree.clear()
	_tree.create_item()
	for id in _built_ids:
		if _fits_search(id):
			_items[id] = _tree.create_item()
			_items[id].set_text(Column.ID, id)
			_show_row(id)
	if _items.has(_selected):
		_items[_selected].select(Column.ID)
		_tree.scroll_to_item(_items[_selected])
	else:
		_selected = &""


func _fits_search(id: StringName) -> bool:
	if _search.text.is_empty():  # No text counts as containing "".
		return true
	for text: String in [id, _store.text_of(id), _store.override_of(id)]:
		if text.containsn(_search.text):
			return true
	return false


func _show_row(id: StringName) -> void:
	_show_cell(_items[id], Column.ENGINE, true, _store.text_of(id))
	_show_cell(_items[id], Column.CAMPAIGN, _store.has_override(id), _store.override_of(id))


## Text that's there but blank is spelled out, to tell it from a line that isn't overridden.
func _show_cell(item: TreeItem, column: Column, exists: bool, text: String) -> void:
	var is_blank: bool = exists and text.is_empty()
	item.set_text(column, BLANK if is_blank else text.replace("\n", " "))
	item.set_custom_color(column, FADED if is_blank else NORMAL)


func _show_selected() -> void:
	_line_editor.visible = not _selected.is_empty()
	if _line_editor.visible:
		_line_editor.show_line(_selected, _store.text_of(_selected), _store.overrides() != null,
				_store.has_override(_selected), _store.override_of(_selected))
#endregion


#region Signals
func _on_store_changed() -> void:
	if is_visible_in_tree():
		refresh()


func _on_search_changed(_text: String) -> void:
	_build_rows()
	_show_selected()


func _on_item_selected() -> void:
	_selected = StringName(_tree.get_selected().get_text(Column.ID))
	_show_selected()


func _on_line_wanted(id: StringName) -> void:
	_search.clear()
	_selected = id
	_store.set_line(id, "")
	_line_editor.start_typing()


func _on_create_pressed() -> void:
	var problem: String = _store.create_overrides()
	if not problem.is_empty():
		_error_dialog.dialog_text = problem
		_error_dialog.popup_centered()
#endregion
