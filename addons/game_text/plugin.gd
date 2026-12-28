@tool
extends EditorPlugin
## Gives properties marked with GameText.BOX a box in the Inspector for typing their text, and
## adds a Game Text Editor tab that lists every line beside the campaign's version. It's only an editor
## aid: the game looks text up with GameText, and never needs this.

const TextInspector = preload("res://addons/game_text/text_inspector.gd")
const TextList = preload("res://addons/game_text/text_list.gd")
const TextStore = preload("res://addons/game_text/text_store.gd")
const TextUses = preload("res://addons/game_text/text_uses.gd")

## How long after the last change the tables are saved, in seconds.
const SAVE_DELAY: float = 0.5

var _inspector: EditorInspectorPlugin
var _store: TextStore
var _uses: TextUses
var _list: TextList
var _save_timer: Timer = Timer.new()


func _enter_tree() -> void:
	_store = TextStore.new()
	_uses = TextUses.new()
	_inspector = TextInspector.new(_store, _uses)
	add_inspector_plugin(_inspector)
	_save_timer.one_shot = true
	_save_timer.wait_time = SAVE_DELAY
	_save_timer.timeout.connect(_store.save)
	add_child(_save_timer)
	_store.changed.connect(_save_timer.start)
	_list = TextList.new(_store, _uses)
	EditorInterface.get_editor_main_screen().add_child(_list)
	_make_visible(false)
	EditorInterface.get_resource_filesystem().filesystem_changed.connect(_uses.forget_files)
	scene_saved.connect(_on_file_saved)
	resource_saved.connect(_on_file_saved)


func _exit_tree() -> void:
	remove_inspector_plugin(_inspector)
	_list.queue_free()
	_store.changed.disconnect(_save_timer.start)
	EditorInterface.get_resource_filesystem().filesystem_changed.disconnect(_uses.forget_files)
	_store.save()


func _has_main_screen() -> bool:
	return true


func _get_plugin_name() -> String:
	return "Game Text Editor"


func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_editor_theme().get_icon(&"RichTextLabel", &"EditorIcons")


func _make_visible(is_visible: bool) -> void:
	_list.visible = is_visible


## Saving a scene, or running the game, saves its text straight away.
func _save_external_data() -> void:
	_store.save()


func _on_file_saved(_file: Variant) -> void:
	_uses.forget_files()
