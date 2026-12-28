class_name GameMenu
extends Control
## The menu that opens on Select or Escape: Settings, Suspend, Load Adventure and the
## two Quits. Open it with Screens.open(scene, parent, UiLayers.MENU). The world is
## paused (Pause.Reason.MENU) while it's open.
## Its list is the menu for MenuStack. B closes the window; the list doesn't know that.

#region Constants
const SETTINGS_SCREEN: PackedScene = preload("res://engine/scenes/ui/menus/settings_screen/settings_screen.tscn")
const TITLE_SCREEN: PackedScene = preload("res://engine/scenes/ui/menus/title_screen/title_screen.tscn")
#endregion

#region Exports
@export_group("Questions")
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var load_question: StringName = &""
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var quit_to_menu_question: StringName = &""
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var quit_to_desktop_question: StringName = &""
#endregion

#region Engine Callbacks
func _ready() -> void:
	%List.cancelled.connect(_close)
	%Settings.chosen.connect(_on_settings_chosen)
	%LoadAdventure.chosen.connect(_on_load_adventure_chosen)
	%QuitToMenu.chosen.connect(_on_quit_to_menu_chosen)
	%QuitToDesktop.chosen.connect(_on_quit_to_desktop_chosen)
	# The options that need saving. Suspending can't be done at all yet.
	%SuspendAdventure.disabled = true
	%LoadAdventure.disabled = not SaveSystem.has_saves()
	Pause.request(Pause.Reason.MENU)
	MenuStack.push(%List)
	UiSounds.play(UiSoundBank.WINDOW_OPEN, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)


## However it closes, even by the scene changing under it, the world carries on.
func _exit_tree() -> void:
	Pause.release(Pause.Reason.MENU)


## Select or Escape closes it too. MenuStack doesn't swallow that action.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.MENU) and MenuStack.has_focus(%List):
		_close()
		get_viewport().set_input_as_handled()
#endregion

#region Private Functions
func _close() -> void:
	UiSounds.play(UiSoundBank.WINDOW_CLOSE, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)
	queue_free()


## Asks one of the questions above, by its ID.
func _confirmed(question: StringName) -> bool:
	return await ConfirmPrompt.ask(self, GameText.line(question)) == ConfirmPrompt.Answer.YES
#endregion

#region Signal Handlers
## The settings take this menu's place, so leaving them goes straight back to the game. They
## belong to the scene, because this is about to go. No closing sound: they play their own.
func _on_settings_chosen() -> void:
	Screens.open(SETTINGS_SCREEN, GameView.scene)
	queue_free()


func _on_load_adventure_chosen() -> void:
	if await _confirmed(load_question):
		pass  # TODO: Open the load screen when the save system exists.


func _on_quit_to_menu_chosen() -> void:
	if await _confirmed(quit_to_menu_question):
		GameView.change_scene_to_packed(TITLE_SCREEN)


func _on_quit_to_desktop_chosen() -> void:
	if await _confirmed(quit_to_desktop_question):
		get_tree().quit()
#endregion
