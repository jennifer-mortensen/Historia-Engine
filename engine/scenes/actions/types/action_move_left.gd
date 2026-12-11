extends Node
## The object moves left.

#region Custom Functions
## Main action handler.
static func main(parent: Node, action: Action, args: Array) -> void:
	await Movement.move(parent, Vector2.LEFT)
	action.action_complete.emit(action)
#endregion
