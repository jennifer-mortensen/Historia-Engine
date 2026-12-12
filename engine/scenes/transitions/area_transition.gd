class_name AreaTransition
extends Area2D
## An exit to another area. Its TransitionAgent does the actual switch.

#region Dependencies
@onready var transition_agent: TransitionAgent = $TransitionAgent
#endregion

#region Export Variables
@export var object_data: ObjectData
#endregion
