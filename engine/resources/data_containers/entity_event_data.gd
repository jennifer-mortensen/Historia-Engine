class_name EntityEventData
extends Resource
## Contains information about an entity's event-driven behaviors.

#region Export Variables
@export var on_action: Script
@export var on_action_failed: Script
#endregion

#region Primary Functions
## Standard constructor.
func _init(p_on_action: Script = null, p_on_action_failed: Script = null) -> void:
	self.on_action = p_on_action
	self.on_action_failed = p_on_action_failed
#endregion
