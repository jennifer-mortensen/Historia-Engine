@tool
extends RefCounted
## Writes the engine's text table and the campaign's overrides: new lines, changed ones, and
## the IDs they're found by. Every change can be undone, except making a campaign's table.

## A line in either table changed.
signal changed

## Random letters and digits at the end of an ID, so teammates never make the same one.
const RANDOM_LENGTH: int = 4
const RANDOM_CHARACTERS: String = "abcdefghijklmnopqrstuvwxyz0123456789"
## What an ID typed by hand has to look like. TextUses looks for IDs made of these characters.
const ID_PATTERN: String = "^[a-z][a-z0-9_]*$"
## Where a table made for a campaign goes, starting from its Campaign file's folder.
const OVERRIDES_FILE: String = "ui/game_text.tres"

var table: TextTable = GameText.ENGINE_TABLE
## The overrides being watched for changes. Use overrides() to get the current ones.
var _watched_overrides: TextTable = null
var _unsaved: Array[TextTable] = []


func _init() -> void:
	table.changed.connect(_on_engine_changed)


#region Reading
func has_line(id: StringName) -> bool:
	return table.lines.has(id)


func text_of(id: StringName) -> String:
	return table.lines.get(id, "")


## Every line's ID, in alphabetical order.
func ids() -> Array[StringName]:
	return _sorted_ids(table)


## The current campaign's table, or null if there's no campaign or it has no table.
func overrides() -> TextTable:
	var campaign: Campaign = Campaigns.current()
	var current: TextTable = campaign.text_overrides if campaign != null else null
	if current != _watched_overrides:
		if _watched_overrides != null:
			_watched_overrides.changed.disconnect(_on_overrides_changed)
		_watched_overrides = current
		if current != null:
			current.changed.connect(_on_overrides_changed)
	return current


## True if the campaign changes a line, even to say nothing.
func has_override(id: StringName) -> bool:
	var campaign_table: TextTable = overrides()
	return campaign_table != null and campaign_table.lines.has(id)


func override_of(id: StringName) -> String:
	return overrides().lines[id] if has_override(id) else ""


## The IDs of every line the campaign changes, in alphabetical order.
func override_ids() -> Array[StringName]:
	var campaign_table: TextTable = overrides()
	return [] if campaign_table == null else _sorted_ids(campaign_table)


## The IDs of the campaign's lines that the engine doesn't have, in alphabetical order.
func leftover_overrides() -> Array[StringName]:
	var campaign_table: TextTable = overrides()
	if campaign_table == null:
		return []
	return _sorted_ids(campaign_table).filter(func(id: StringName) -> bool: return not has_line(id))


## What's wrong with an ID typed by hand for a new line, or "" if it can be used.
func problem_with(id: String) -> String:
	if RegEx.create_from_string(ID_PATTERN).search(id) == null:
		return "Use small letters, digits and underscores, starting with a letter."
	if has_line(id):
		return "There's already a line with this ID."
	if has_override(id):
		return "This campaign still overrides an old line with this ID."
	return ""
#endregion


#region Changing
## An ID nothing uses yet, named after what the text is for, such as
## "modern_music_confirm_question_x7f2".
func new_id(object: Object, property: StringName) -> StringName:
	var base: String = ("%s_%s" % [_name_of(object), property]).to_snake_case()
	var id: StringName = &""
	while id.is_empty() or has_line(id) or has_override(id):
		id = StringName("%s_%s" % [base, _random_ending()])
	return id


## Sets a line's text, and the property that shows it, as one step to undo. Typing quickly
## counts as one step too.
func write(object: Object, property: StringName, value: Variant, id: StringName, text: String) -> void:
	var undo: EditorUndoRedoManager = EditorInterface.get_editor_undo_redo()
	undo.create_action("Edit Text '%s'" % id, UndoRedo.MERGE_ENDS, object)
	# A menu draws itself again as soon as its property changes, so the line has to be there
	# first, and has to go last.
	undo.add_do_method(table, &"set_line", id, text)
	undo.add_do_property(object, property, value)
	undo.add_undo_property(object, property, object.get(property))
	_add_restore(table, id)
	undo.commit_action()


## Changes a line of the engine's text, or adds it.
func set_line(id: StringName, text: String) -> void:
	_start_action("Edit Engine Text '%s'" % id, UndoRedo.MERGE_ENDS)
	_add_set(table, id, text)
	EditorInterface.get_editor_undo_redo().commit_action()


## Changes a line for this campaign only. It has to have a table.
func set_override(id: StringName, text: String) -> void:
	_start_action("Edit Campaign Text '%s'" % id, UndoRedo.MERGE_ENDS)
	_add_set(overrides(), id, text)
	EditorInterface.get_editor_undo_redo().commit_action()


## Starts overriding a line, with the engine's text to begin from, or goes back to using the
## engine's.
func toggle_override(id: StringName, is_on: bool) -> void:
	_start_action("%s Text '%s'" % ["Override" if is_on else "Stop Overriding", id], UndoRedo.MERGE_DISABLE)
	if is_on:
		_add_set(overrides(), id, text_of(id))
	else:
		_add_erase(overrides(), id)
	EditorInterface.get_editor_undo_redo().commit_action()


## Changes several lines of the campaign's text, or of the engine's, as one step to undo.
func replace(texts: Dictionary[StringName, String], in_campaign: bool) -> void:
	_start_action("Replace Text", UndoRedo.MERGE_DISABLE)
	for id in texts:
		_add_set(overrides() if in_campaign else table, id, texts[id])
	EditorInterface.get_editor_undo_redo().commit_action()


## Deletes lines from the engine's text and from the campaign's, as one step to undo.
func delete(engine_ids: Array[StringName], override_ids: Array[StringName]) -> void:
	_start_action("Delete Unused Text", UndoRedo.MERGE_DISABLE)
	for id in engine_ids:
		_add_erase(table, id)
	for id in override_ids:
		_add_erase(overrides(), id)
	EditorInterface.get_editor_undo_redo().commit_action()


## Makes an empty table for the current campaign, which has to have none. Returns what went
## wrong, or "" if it worked.
func create_overrides() -> String:
	var campaign: Campaign = Campaigns.current()
	var path: String = campaign.resource_path.get_base_dir().path_join(OVERRIDES_FILE)
	if FileAccess.file_exists(path):
		return "%s already exists. If it's this campaign's text, choose it as Text Overrides in %s." \
				% [path, campaign.resource_path]
	var error: Error = DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if error != OK:
		return "Couldn't make the folder %s (%s)." % [path.get_base_dir(), error_string(error)]
	var made: TextTable = TextTable.new()
	error = ResourceSaver.save(made, path)
	if error != OK:
		return "Couldn't save %s (%s)." % [path, error_string(error)]
	EditorInterface.get_resource_filesystem().update_file(path)
	made.take_over_path(path)
	campaign.text_overrides = made
	error = ResourceSaver.save(campaign)
	if error != OK:
		return "Made %s, but couldn't save %s (%s)." % [path, campaign.resource_path, error_string(error)]
	changed.emit()
	return ""
#endregion


## Saves the tables that changed.
func save() -> void:
	for unsaved in _unsaved.duplicate():
		if unsaved.resource_path.is_empty():
			push_error("Game Text Editor: the campaign's Text Overrides has no file yet. Save the Campaign, then save again.")
			continue
		# In alphabetical order, so lines that teammates add rarely land in the same place.
		var lines: Dictionary[StringName, String] = {}
		for id in _sorted_ids(unsaved):
			lines[id] = unsaved.lines[id]
		unsaved.lines = lines
		# A table made inside another file is saved with that file.
		var path: String = unsaved.resource_path.get_slice("::", 0)
		var error: Error = ResourceSaver.save(load(path), path)
		if error != OK:
			push_error("Game Text Editor: couldn't save %s (%s)." % [path, error_string(error)])
			continue
		_unsaved.erase(unsaved)


func _sorted_ids(from: TextTable) -> Array[StringName]:
	var sorted: Array[StringName] = from.lines.keys()
	sorted.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return sorted


## Starts a step to undo that isn't part of any scene. The tables save themselves, so it
## doesn't mark anything as unsaved.
func _start_action(name: String, merge_mode: UndoRedo.MergeMode) -> void:
	EditorInterface.get_editor_undo_redo().create_action(name, merge_mode, table, false, false)


func _add_set(target: TextTable, id: StringName, text: String) -> void:
	EditorInterface.get_editor_undo_redo().add_do_method(target, &"set_line", id, text)
	_add_restore(target, id)


func _add_erase(target: TextTable, id: StringName) -> void:
	EditorInterface.get_editor_undo_redo().add_do_method(target, &"erase_line", id)
	_add_restore(target, id)


## Makes undoing put a line back as it is now.
func _add_restore(target: TextTable, id: StringName) -> void:
	var undo: EditorUndoRedoManager = EditorInterface.get_editor_undo_redo()
	if target.lines.has(id):
		undo.add_undo_method(target, &"set_line", id, target.lines[id])
	else:
		undo.add_undo_method(target, &"erase_line", id)


## What an ID calls the object its text is on: a node's name, or a resource's file name. Only
## plain letters and digits, so an ID is easy to type and search for.
func _name_of(object: Object) -> String:
	var name: String = "text"
	if object is Node:
		name = object.name
	elif object is Resource and not object.resource_path.contains("::"):
		name = object.resource_path.get_file().get_basename()
	return RegEx.create_from_string("[^A-Za-z0-9_]+").sub(name, "_", true)


func _random_ending() -> String:
	var ending: String = ""
	for _index in RANDOM_LENGTH:
		ending += RANDOM_CHARACTERS[randi() % RANDOM_CHARACTERS.length()]
	return ending


func _on_engine_changed() -> void:
	_mark_changed(table)


func _on_overrides_changed() -> void:
	_mark_changed(_watched_overrides)


func _mark_changed(target: TextTable) -> void:
	if target not in _unsaved:
		_unsaved.append(target)
	changed.emit()
