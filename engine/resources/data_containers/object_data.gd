@tool

class_name ObjectData
extends Resource
## Contains basic object data universal to most game objects.

#region Export Variables
## The object's in-game name, not to be confused with the node's name in the editor.
@export var name: String:
	set(value): 
		name = value
		emit_changed()
## The object's tag used as a reference variable to fetch it from other scripts. Not necessarily unique.
@export var tag: String
#endregion

#region Member Variables
var action_queue: ActionQueue = ActionQueue.new()
#endregion

#region Custom Functions
## Initializes object data with a reference to its parent. Without this
## call, the action queue will not work.
func initialize(p_parent: Node) -> void:
	action_queue.initialize(p_parent)
	
## Processes the object's action queue. Need not be called if the object
## should not have an action queue.
func process_action_queue() -> void:
	action_queue.process()
#endregion

#region Primary Functions
## Standard constructor.
func _init(p_name: String = "", p_tag: String = "") -> void:
	self.name = p_name
	self.tag = p_tag
#endregion
