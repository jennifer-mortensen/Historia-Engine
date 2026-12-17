extends Node
## The object moves up.

#region Public Functions
## Main action handler.
static func main(parent: Node, action: Action, args: Array) -> void:
	await Movement.move(parent, Vector2.UP)
	action.action_complete.emit(action)
#endregion
