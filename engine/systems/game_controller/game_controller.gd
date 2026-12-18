class_name GameController
extends Node
## Main Game Controller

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
#endregion
