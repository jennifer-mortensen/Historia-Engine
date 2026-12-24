class_name GameMenu
extends Control
## The menu that opens on Select or Escape: Settings, Suspend, Load Adventure and the
## two Quits. Open it with Screens.open(scene, parent, UiLayers.MENU). The world is
## paused (Pause.Reason.MENU) while it's open, except in the settings' Video Adjust.
## Its list is the menu for MenuStack. B closes the window; the list doesn't know that.

#region Constants
const SETTINGS_SCREEN: PackedScene = preload("res://engine/scenes/ui/menus/settings_screen/settings_screen.tscn")
const TITLE_SCREEN: PackedScene = preload("res://engine/scenes/ui/menus/title_screen/title_screen.tscn")
#endregion

#region Exports
@export_group("Questions")
@export_multiline var load_question: String = ""
@export_multiline var quit_to_menu_question: String = ""
@export_multiline var quit_to_desktop_question: String = ""
#endregion

#region Engine Callbacks
func _ready() -> void:
	%List.cancelled.connect(_close)
	%Settings.chosen.connect(_on_settings_chosen)
	%LoadAdventure.chosen.connect(_on_load_adventure_chosen)
	%QuitToMenu.chosen.connect(_on_quit_to_menu_chosen)
	%QuitToDesktop.chosen.connect(_on_quit_to_desktop_chosen)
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


func _confirmed(question: String) -> bool:
	return await ConfirmPrompt.ask(self, question) == ConfirmPrompt.Answer.YES
#endregion

#region Signal Handlers
## The settings can show the game behind them, so this gets out of the way meanwhile.
func _on_settings_chosen() -> void:
	hide()
	var settings: Node = Screens.open(SETTINGS_SCREEN, self)
	settings.tree_exited.connect(show)
	settings.connect(&"game_watched", _on_game_watched)


## The world runs while the player watches it in Video Adjust. They can't act in it, because
## MenuStack uses up the input.
func _on_game_watched(is_watched: bool) -> void:
	if is_watched:
		Pause.release(Pause.Reason.MENU)
	else:
		Pause.request(Pause.Reason.MENU)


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
