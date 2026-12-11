extends Node
## The object does nothing.

#region Custom Functions
## Main action handler.
static func main(parent: Node, action: Action, args: Array) -> void:
	action.action_complete.emit(action)
#endregion
