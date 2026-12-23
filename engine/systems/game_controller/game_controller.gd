class_name GameController
extends Node
## Main Game Controller

#region Constants
const GAME_MENU: PackedScene = preload("res://engine/scenes/ui/menus/game_menu/game_menu.tscn")
#endregion

#region Engine Callbacks
## Handles game-wide keys. Uses _unhandled_input so that anything on top (such
## as a cutscene) can block these keys by marking the input as handled.
func _unhandled_input(event: InputEvent) -> void:
	# Toggle time on / off
	if event.is_action_pressed(InputActions.TOGGLE_TIME):
		if GameTime.game_time_active != 0:
			GameTime.freeze_time(true)
		else:
			GameTime.freeze_time(false)
	# Not while another menu or a conversation is open: whatever is on MenuStack has the
	# player's attention. (Pausing is safe either way: Pause keeps each reason separate,
	# so closing the Game menu never unpauses a cutscene.)
	elif event.is_action_pressed(InputActions.MENU) and MenuStack.is_empty():
		_open_game_menu()
		get_viewport().set_input_as_handled()
#endregion

#region Private Functions
## Opens the Game menu over the world. It pauses the world while it's open.
func _open_game_menu() -> void:
	Screens.open(GAME_MENU, self, UiLayers.MENU)
#endregion
