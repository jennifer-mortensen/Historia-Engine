extends Node
## Saving and loading. Placeholder: saving does nothing yet (see bug B9).

#region Member Variables
## Placeholder player name, shown in the test dialogue.
var playername: String = "Player"
#endregion

#region Custom Functions
## Returns the player's name.
func get_playername() -> String:
	return playername

## Saves the game. Not implemented yet.
func save_game() -> void:
	push_warning("save_game() isn't implemented yet.")
#endregion
