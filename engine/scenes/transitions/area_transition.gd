class_name AreaTransition
extends Area2D
## An exit to another area. Its TransitionAgent does the actual switch.

#region Exports
@export var object_data: ObjectData
#endregion

#region Dependencies
@onready var transition_agent: TransitionAgent = $TransitionAgent
#endregion
