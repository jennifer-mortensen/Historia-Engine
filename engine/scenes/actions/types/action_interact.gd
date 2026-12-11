extends Node
## The object attempts to interact with a neighboring object.

#region Custom Functions
## Main action handler.
static func main(parent: Node, action: Action, args: Array) -> void:
	var interactable_sensor: RayCast2D = parent.get(Data.MEMBER_INTERACTABLE_SENSOR)
	if(interactable_sensor != null):
		Interactable.check_interactions(interactable_sensor, parent)
	action.action_complete.emit(action)
#endregion
