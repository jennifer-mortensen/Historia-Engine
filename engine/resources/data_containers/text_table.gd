@tool
class_name TextTable
extends Resource
## Lines of the game's own text, such as its menus', each found by an ID. The engine has one
## that lists every line. A campaign can have its own, holding only the lines it changes.
## Use GameText to look lines up.

#region Exports
## Each line's text, by its ID. A blank line is a real answer: it means "say nothing".
@export var lines: Dictionary[StringName, String] = {}
#endregion

#region Public Functions
## Adds a line, or changes it. For editor tools: the game only reads its text.
func set_line(id: StringName, text: String) -> void:
	lines[id] = text
	emit_changed()


## Removes a line. For editor tools, like set_line.
func erase_line(id: StringName) -> void:
	lines.erase(id)
	emit_changed()
#endregion
