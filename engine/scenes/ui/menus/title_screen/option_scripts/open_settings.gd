extends Object
## Opens the settings on top of the current scene.

#region Constants
const SETTINGS_SCREEN: PackedScene = preload("res://engine/scenes/ui/menus/settings_screen/settings_screen.tscn")
#endregion

#region Public Functions
static func main(object_self: Node) -> void:
	object_self.get_tree().current_scene.add_child(SETTINGS_SCREEN.instantiate())
#endregion
