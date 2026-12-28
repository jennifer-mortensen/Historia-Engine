@tool
extends VBoxContainer
## One line of text to type in, with its ID below it, and a note and buttons when they're
## needed. It only shows what it's given, and reports what the author does.

## The author changed the text.
signal typed(text: String)
## The author wants campaigns to be able to fill in this blank line.
signal fill_in_allowed
## The author wants this to stop sharing its line.
signal own_line_wanted

const ID_COLOR: Color = Color(1.0, 1.0, 1.0, 0.5)

var _allows_new_lines: bool
var _edit: TextEdit = TextEdit.new()
var _id_label: Label = Label.new()
var _override_label: Label = Label.new()
var _note_label: Label = Label.new()
var _fill_in_button: Button = Button.new()
var _own_line_button: Button = Button.new()


func _init(allows_new_lines: bool) -> void:
	_allows_new_lines = allows_new_lines
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_edit.scroll_fit_content_height = true
	_edit.text_changed.connect(_on_text_changed)
	_edit.gui_input.connect(_on_edit_input)
	add_child(_edit)
	_id_label.modulate = ID_COLOR
	_id_label.clip_text = true
	_id_label.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_id_label)
	_override_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_override_label)
	_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_note_label)
	_own_line_button.text = "Give This Its Own Text"
	_own_line_button.tooltip_text = "Makes a new line with the same text, so changing one doesn't change the other."
	_own_line_button.pressed.connect(own_line_wanted.emit)
	add_child(_own_line_button)
	_fill_in_button.text = "Let Campaigns Fill This In"
	_fill_in_button.tooltip_text = "Keeps this blank, but gives it an ID, so a campaign can put its own text here."
	_fill_in_button.pressed.connect(fill_in_allowed.emit)
	add_child(_fill_in_button)


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		_override_label.add_theme_color_override(&"font_color", get_theme_color(&"warning_color", &"Editor"))
		_note_label.add_theme_color_override(&"font_color", get_theme_color(&"warning_color", &"Editor"))


## The text box itself, for the Inspector to give focus to.
func focus_target() -> Control:
	return _edit


## Shows a line's text. The box isn't touched if it's already right, so the cursor stays put.
func show_line(id: StringName, text: String) -> void:
	if _edit.text != text:
		_edit.text = text
	_id_label.text = id
	_id_label.tooltip_text = id
	_id_label.visible = not id.is_empty()
	_fill_in_button.visible = id.is_empty()


## Warns that the campaign's own version of this line is what its players see.
func show_override(is_overridden: bool, text: String) -> void:
	_override_label.visible = is_overridden
	_override_label.text = "This campaign overrides this line, so its players see %s." \
			% ("nothing" if text.is_empty() else "\"%s\" instead" % text)


## Shows a note below the text, or none if it's blank.
func show_note(note: String, can_have_own_line: bool) -> void:
	_note_label.text = note
	_note_label.visible = not note.is_empty()
	_own_line_button.visible = can_have_own_line


func _on_text_changed() -> void:
	if not _allows_new_lines and _edit.text.contains("\n"):  # Pasted.
		var column: int = _edit.get_caret_column()
		for line in _edit.get_caret_line():
			column += _edit.get_line(line).length() + 1
		_edit.text = _edit.text.replace("\n", " ")
		_edit.set_caret_column(column)
	typed.emit(_edit.text)


## Tab moves on instead of typing a tab, and so does Enter in text that has only one line.
func _on_edit_input(event: InputEvent) -> void:
	var moves_back: bool = event.is_action_pressed(&"ui_focus_prev", true, true)
	var moves_on: bool = event.is_action_pressed(&"ui_focus_next", true, true) \
			or (not _allows_new_lines and event.is_action_pressed(&"ui_text_newline", true))
	if not moves_back and not moves_on:
		return
	_edit.accept_event()
	var next: Control = _edit.find_prev_valid_focus() if moves_back else _edit.find_next_valid_focus()
	if next != null:
		next.grab_focus()
