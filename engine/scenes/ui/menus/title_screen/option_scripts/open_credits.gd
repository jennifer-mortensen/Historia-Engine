extends Object
## Opens the credits on top of the current scene.

#region Constants
const CREDITS_SCREEN: PackedScene = preload("res://engine/scenes/ui/menus/credits_screen/credits_screen.tscn")
#endregion

#region Public Functions
static func main(object_self: Node) -> void:
	object_self.get_tree().current_scene.add_child(CREDITS_SCREEN.instantiate())
#endregion
