@tool
@abstract
class_name GameText
extends Object
## Looks up the game's own text, such as its menus', by ID. The campaign's Text Overrides
## come first, then the engine's table, which lists every line. Dialogue isn't here: it has
## its own files.

#region Constants
const ENGINE_TABLE: TextTable = preload("res://data/ui/game_text.tres")
## Marks a property as game text, so the Game Text Editor plugin gives it a box to type the sentence
## in. The property itself holds the ID. It has to be a StringName, or an Array[StringName]:
##   @export_custom(PROPERTY_HINT_NONE, GameText.BOX) var title: StringName = &""
## Use PROPERTY_HINT_MULTILINE_TEXT instead for text that can have more than one line.
const BOX: String = "game_text"
#endregion

#region Public Functions
## The text with an ID. It may be blank, which is a real answer. An empty ID means there's no
## text here, so that's blank too. An ID in neither table is an error, and shows as the ID
## itself, so the mistake is easy to see.
## slots fills in the names in curly brackets: {"section": "Video"} puts Video wherever the line
## says {section}. A line doesn't have to use every slot it's given.
static func line(id: StringName, slots: Dictionary[String, Variant] = {}) -> String:
	if id.is_empty():
		return ""
	for table in _tables():
		if table.lines.has(id):
			return table.lines[id].format(slots)
	push_error("GameText: there's no line '%s' in the campaign's text or the engine's." % id)
	return id


## Several lines at once, such as the names of an option's choices.
static func lines(ids: Array[StringName]) -> PackedStringArray:
	var found: PackedStringArray = []
	for id in ids:
		found.append(line(id))
	return found


## Calls a function each time any line changes, so menus open in the editor can show it. Text
## never changes while the game runs.
static func call_on_change(function: Callable) -> void:
	for table in _tables():
		table.changed.connect(function)
#endregion

#region Private Functions
## The tables to look in, in order.
static func _tables() -> Array[TextTable]:
	var campaign: Campaign = Campaigns.current()
	if campaign == null or campaign.text_overrides == null:
		return [ENGINE_TABLE]
	return [campaign.text_overrides, ENGINE_TABLE]
#endregion
