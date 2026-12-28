@tool
extends RefCounted
## Finds where text IDs are used, to tell a copied row from one that shares its text on purpose.
## An instance of a shared scene doesn't store what it takes from that scene, so only what's
## stored counts as a use.

const EXTENSIONS: PackedStringArray = ["tscn", "tres", "gd"]
const SKIPPED_FOLDERS: PackedStringArray = ["res://addons"]
## Text tables list IDs, but don't use them.
const TABLE_HEADER: String = "script_class=\"TextTable\""

## The IDs in each file, along with any other quoted word that could be one, and when that file was last changed.
var _ids_in: Dictionary[String, Dictionary] = {}
var _changed_at: Dictionary[String, int] = {}
var _is_up_to_date: bool = false
var _id_pattern: RegEx = RegEx.create_from_string("[\"']([a-z0-9_]+)\\\\?[\"']")


## Files changed, so look at them again next time.
func forget_files() -> void:
	_is_up_to_date = false


## The open scene as it would be saved now, or null if object isn't a node in it.
func open_scene_with(object: Object) -> SceneState:
	var root: Node = EditorInterface.get_edited_scene_root()
	if not object is Node or root == null or not (object == root or root.is_ancestor_of(object)):
		return null
	var scene: PackedScene = PackedScene.new()
	return scene.get_state() if scene.pack(root) == OK else null


## True if a property's value comes from somewhere else: the scene this is an instance of, or
## the script's default.
func is_inherited(object: Object, property: StringName, scene: SceneState) -> bool:
	if scene == null:
		var script: Script = object.get_script()
		return script != null and object.get(property) == script.get_property_default_value(property)
	var path: NodePath = _path_of(object)
	for node in scene.get_node_count():
		if scene.get_node_path(node) != path:
			continue
		for index in scene.get_node_property_count(node):
			if scene.get_node_property_name(node, index) == property:
				return false
	return true


## Everywhere else an ID is used, described for the author. position is the item's place in a
## list, or 0.
func others(id: StringName, object: Object, property: StringName, position: int, scene: SceneState) -> PackedStringArray:
	var found: PackedStringArray = []
	var own_file: String = ""
	if scene != null:
		own_file = EditorInterface.get_edited_scene_root().scene_file_path
		found.append_array(_others_in_scene(id, _path_of(object), property, position, scene))
	elif object is Resource:
		own_file = object.resource_path.get_slice("::", 0)
	_read_files()
	for file in _ids_in:
		if file != own_file and _ids_in[file].has(id):
			found.append(file.get_file())
	return found


## Every scene, resource and script that has an ID in it, as saved. Text tables don't count.
func files_using(id: StringName) -> PackedStringArray:
	_read_files()
	var found: PackedStringArray = []
	for file in _ids_in:
		if _ids_in[file].has(id):
			found.append(file.get_file())
	return found


## The open scenes and scripts with changes that aren't saved, so files_using can't see them.
func unsaved_files() -> PackedStringArray:
	return EditorInterface.get_unsaved_scenes() + EditorInterface.get_script_editor().get_unsaved_files()


func _others_in_scene(id: StringName, path: NodePath, property: StringName, position: int,
		scene: SceneState) -> PackedStringArray:
	var found: PackedStringArray = []
	for node in scene.get_node_count():
		for index in scene.get_node_property_count(node):
			var name: StringName = scene.get_node_property_name(node, index)
			var value: Variant = scene.get_node_property_value(node, index)
			var ids: Array = value if value is Array else [value]
			for place in ids.size():
				var is_this: bool = scene.get_node_path(node) == path and name == property and place == position
				if ids[place] is StringName and ids[place] == id and not is_this:
					found.append("%s (%s)" % [scene.get_node_name(node), name.capitalize()])
	return found


## A node's path, written the way SceneState writes it.
func _path_of(node: Node) -> NodePath:
	var root: Node = EditorInterface.get_edited_scene_root()
	return ^"." if node == root else NodePath("./%s" % root.get_path_to(node))


func _read_files() -> void:
	if _is_up_to_date:
		return
	_is_up_to_date = true
	var files: PackedStringArray = _files_in("res://")
	for file: String in _ids_in.keys():
		if file not in files:
			_ids_in.erase(file)
			_changed_at.erase(file)
	for file in files:
		var changed_at: int = FileAccess.get_modified_time(file)
		if _changed_at.get(file, -1) != changed_at:
			_changed_at[file] = changed_at
			_ids_in[file] = _ids_of(FileAccess.get_file_as_string(file))


func _files_in(folder: String) -> PackedStringArray:
	var files: PackedStringArray = []
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() in EXTENSIONS:
			files.append(folder.path_join(file))
	for child in DirAccess.get_directories_at(folder):
		var path: String = folder.path_join(child)
		if not child.begins_with(".") and path not in SKIPPED_FOLDERS:
			files.append_array(_files_in(path))
	return files


func _ids_of(contents: String) -> Dictionary:
	var ids: Dictionary = {}
	if contents.get_slice("\n", 0).contains(TABLE_HEADER):
		return ids
	for found in _id_pattern.search_all(contents):
		ids[StringName(found.get_string(1))] = true
	return ids
