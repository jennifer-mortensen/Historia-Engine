class_name Interactable
extends Node2D
## Defines an interactable node, which allows other objects to interact with
## the object this node is attached to.

#region Signals
signal execute_action
#endregion

#region Dependencies
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
#endregion

#region Custom Functions
## Emits the action signal, triggering the parent object to take action.
func action(actor: Node) -> void:
	GameEvents.action_started(actor)
	execute_action.emit()


## Checks for interactable colliders, and triggers an action with the actor
## if it exists. Will clear the actor's input buffer, if it exists, when
## clear_buffer is set to true.
static func check_interactions(interactable_sensor: RayCast2D, actor: Node2D, clear_buffer: bool = true) -> bool:
	var interactable: Interactable
	interactable_sensor.force_raycast_update()
	interactable = interactable_sensor.get_collider()
	if interactable == null or not (interactable is Interactable):
		return false
	if clear_buffer and actor.has_method("clear_input_buffer"):
		actor.clear_input_buffer()
	interactable.action(actor)
	return true

## Sets the disabled flag which will prevent this object from emitting
## signals.
func set_disabled(disabled: bool) -> void:
	collision_shape_2d.set_deferred("disabled", disabled)
#endregion
