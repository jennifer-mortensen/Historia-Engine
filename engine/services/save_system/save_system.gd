extends Node
## Saving and loading. Placeholder: saving does nothing yet (see bug B9).

#region Variables
## Placeholder player name, shown in the test dialogue.
var playername: String = "Player"
#endregion

#region Public Functions
## Returns the player's name.
func get_playername() -> String:
	return playername
	
## True if there's at least one saved adventure. Always false until saving exists.
func has_saves() -> bool:
	return false	

## Saves the game. Not implemented yet.
func save_game() -> void:
	push_warning("save_game() isn't implemented yet.")
#endregion
