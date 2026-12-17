extends Control
## The title screen: the game's name, and the main menu as a carousel.

#region Engine Callbacks
func _ready() -> void:
	MenuStack.push(%Carousel)
#endregion
