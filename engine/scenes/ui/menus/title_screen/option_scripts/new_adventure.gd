extends Object
## Starts a new adventure.

#region Constants
## Testington, for now. The Campaign resource will decide this later.
const START_AREA: String = "uid://7yg4q1dcai5t"
#endregion

#region Public Functions
static func main(object_self: Node) -> void:
	object_self.get_tree().change_scene_to_file(START_AREA)
#endregion
