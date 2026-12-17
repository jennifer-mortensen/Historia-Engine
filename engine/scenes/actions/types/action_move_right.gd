extends Node
## The object moves right.

#region Public Functions
## Main action handler.
static func main(parent: Node, action: Action, args: Array) -> void:
	await Movement.move(parent, Vector2.RIGHT)
	action.action_complete.emit(action)
#endregion
