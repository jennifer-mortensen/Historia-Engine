extends Node
## Contains functions related to the screen

#region Custom Functions
func center_window() -> void:
	var center_screen: Vector2 = DisplayServer.screen_get_position()+DisplayServer.screen_get_size()/2
	var window_size: Vector2 = get_window().get_size_with_decorations()
	get_window().set_position(center_screen-window_size/2)
#endregion
