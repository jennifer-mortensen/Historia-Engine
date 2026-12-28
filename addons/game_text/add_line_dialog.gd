@tool
extends ConfirmationDialog
## Asks for the ID of a new line that a script will use. An ID that can't be used is refused.

signal line_wanted(id: StringName)

const TextStore = preload("res://addons/game_text/text_store.gd")
const WIDTH: int = 480

var _store: TextStore
var _id_edit: LineEdit = LineEdit.new()
var _problem_label: Label = Label.new()


func _init(store: TextStore) -> void:
	_store = store
	title = "Add a Line for a Script"
	ok_button_text = "Add"
	var layout: VBoxContainer = VBoxContainer.new()
	add_child(layout)
	var help: Label = Label.new()
	help.text = "Name the line after what it's for. The name can't be changed later. Text on a menu's own node doesn't need this: type it in the Inspector."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.custom_minimum_size.x = WIDTH * EditorInterface.get_editor_scale()
	layout.add_child(help)
	_id_edit.placeholder_text = "reset_setting_question"
	_id_edit.text_changed.connect(_on_id_changed)
	layout.add_child(_id_edit)
	layout.add_child(_problem_label)
	register_text_enter(_id_edit)
	confirmed.connect(func() -> void: line_wanted.emit(StringName(_id_edit.text)))


## Opens with an empty ID.
func ask() -> void:
	_id_edit.clear()
	_on_id_changed("")
	popup_centered()
	_id_edit.grab_focus()


func _on_id_changed(id: String) -> void:
	var problem: String = _store.problem_with(id)
	_problem_label.text = "" if id.is_empty() else problem
	get_ok_button().disabled = not problem.is_empty()
