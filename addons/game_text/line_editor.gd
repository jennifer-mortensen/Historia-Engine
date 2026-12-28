@tool
extends VBoxContainer
## Edits one line of the engine's text, beside this campaign's version of it. It only shows
## what it's given, and reports what the author does. The engine's text is locked until the
## author ticks a box, so it isn't changed by mistake in place of the campaign's.

## The author changed the engine's text.
signal engine_text_typed(text: String)
## The author wants this campaign to have its own version, or to stop having one.
signal override_toggled(is_on: bool)
## The author changed this campaign's version.
signal override_typed(text: String)

const SMALLEST_BOX: Vector2 = Vector2(0, 80)

var _id: StringName = &""
## Can be selected and copied, to use in a script.
var _id_field: LineEdit = LineEdit.new()
var _engine_check: CheckBox = CheckBox.new()
var _engine_edit: TextEdit = _new_edit()
var _override_check: CheckBox = CheckBox.new()
var _override_edit: TextEdit = _new_edit()


func _init() -> void:
	_id_field.editable = false
	_id_field.tooltip_text = "This line's ID. Scripts use it to find the line."
	add_child(_id_field)
	var engine_label: Label = Label.new()
	engine_label.text = "Engine's Text"
	add_child(engine_label)
	_engine_check.text = "Edit the Engine's Text"
	_engine_check.tooltip_text = "Changes this line for every campaign that doesn't override it. To change it for this campaign only, use the override below. Locks again when you leave this tab."
	add_child(_engine_check)
	add_child(_engine_edit)
	_engine_edit.editable = false
	_override_check.text = "Override in This Campaign"
	_override_check.tooltip_text = "Gives this campaign its own version. Leave it blank to say nothing: a blank question isn't asked, and counts as Yes."
	add_child(_override_check)
	add_child(_override_edit)
	_engine_check.toggled.connect(func(is_on: bool) -> void: _engine_edit.editable = is_on)
	_engine_edit.text_changed.connect(func() -> void: engine_text_typed.emit(_engine_edit.text))
	_override_check.toggled.connect(override_toggled.emit)
	_override_edit.text_changed.connect(func() -> void: override_typed.emit(_override_edit.text))


## Shows a line. can_override is false if the campaign has no table to put its version in.
func show_line(id: StringName, engine_text: String, can_override: bool, is_overridden: bool,
		override_text: String) -> void:
	var is_new: bool = id != _id
	_id = id
	_id_field.text = id
	_set_text(_engine_edit, engine_text, is_new)
	_override_check.disabled = not can_override
	_override_check.set_pressed_no_signal(is_overridden)
	_override_edit.editable = is_overridden
	_override_edit.placeholder_text = "Says nothing" if is_overridden else "Uses the engine's text"
	_set_text(_override_edit, override_text, is_new)


## Stops the engine's text from being changed until the author ticks the box again.
func lock_engine_text() -> void:
	_engine_check.button_pressed = false


## Unlocks the engine's text and puts the cursor in it, for a line that was just added.
func start_typing() -> void:
	_engine_check.button_pressed = true
	_engine_edit.grab_focus()


func _new_edit() -> TextEdit:
	var edit: TextEdit = TextEdit.new()
	edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	edit.tab_input_mode = false
	edit.custom_minimum_size = SMALLEST_BOX * EditorInterface.get_editor_scale()
	edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return edit


## Text that's already right isn't touched, so the cursor stays put. Another line's typing
## can't be undone into this one.
func _set_text(edit: TextEdit, text: String, is_new_line: bool) -> void:
	if edit.text != text:
		edit.text = text
	if is_new_line:
		edit.clear_undo_history()
