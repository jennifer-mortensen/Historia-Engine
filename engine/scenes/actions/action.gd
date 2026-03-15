#/:://////////////////////////////////////////////
#/:: Action Node
#/:://////////////////////////////////////////////
# 	Defines behavior for an Action node, which
#	can be added to an object's action queue
#	to define upcoming behavior for the object.
#/:://////////////////////////////////////////////

class_name Action
extends Node

#//////////////////////////////////////////////////////////////////////
# EXPORT VARIABLES
#//////////////////////////////////////////////////////////////////////

@export var args: Array
@export var action_script: Script
@export var action_type: ActionType

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

signal action_complete(action: Action)

enum ActionType {
	None,
	MoveDown,
	MoveLeft,
	MoveRight,
	MoveUp,
	Interact
	}

#//////////////////////////////////////////////////////////////////////
# MEMBER VARIABLES
#//////////////////////////////////////////////////////////////////////

var is_active: bool = false
var parent: Variant = null

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

#/:://////////////////////////////////////////////
#/:: Create
#/:://////////////////////////////////////////////
# 	Instantiates and returns an action of
#	the given type. Returns an action of type
#	none on error.
#/:://////////////////////////////////////////////	
static func create(type: ActionType) -> Action:
	var resource: String = "uid://c421660iymtbi" #action_none.tscn
	match(type):
		ActionType.Interact:
			resource = "uid://qtyvt8rdu4qu"
		ActionType.MoveDown:
			resource = "uid://b4a8r53vwdjca"
		ActionType.MoveLeft:
			resource = "uid://c7wq3ixpy2vgc"
		ActionType.MoveRight:
			resource = "uid://dlh12cqd36v42"
		ActionType.MoveUp:
			resource = "uid://bqbcv1v75u3ba"
	return load(resource).instantiate()

#/:://////////////////////////////////////////////
#/:: Execute
#/:://////////////////////////////////////////////
# 	Flags the action as active and executes its
#	behavior. Note that complete() must be called
#	at the end of the action behavior script,
#	or the action will never be removed from
#	the queue.
#/:://////////////////////////////////////////////
func execute() -> void:
	if(is_active):
		return
	is_active = true
	if(action_script == null):
		print_debug("Attempted to initiate action but the action_script was null.")
		return
	if(parent == null):
		print_debug("Attempted to initiative action but the parent was null.")
		return
	action_script.main(parent, self, args)	
