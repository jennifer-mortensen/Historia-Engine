#/:://////////////////////////////////////////////
#/:: Data Library
#/:://////////////////////////////////////////////
# 	Provides standardized methods for interacting
#	with object data.
#/:://////////////////////////////////////////////

class_name Data
extends Node

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

# Member variable names of resources for objects that interact with the data library.
const RESOURCE_APPEARANCE: String = "appearance_data"
const RESOURCE_ENTITY_EVENTS: String = "entity_event_data"
const RESOURCE_DIALOGUE: String = "dialogue_data"
const RESOURCE_INTERACTION: String = "interaction_data"
const RESOURCE_OBJECT: String = "object_data"
const RESOURCE_MOVEMENT: String = "movement_data"

# Variable names contained within resources that interact with the data library.
const RESOURCE_MEMBER_ACTION_QUEUE: String = "action_queue"
const RESOURCE_MEMBER_APPEARANCE: String = "appearance"
const RESOURCE_MEMBER_CURRENT_MOVE_DIRECTION: String = "current_move_direction"
const RESOURCE_MEMBER_ENTITY_EVENT_ON_ACTION: String = "on_action"
const RESOURCE_MEMBER_DIALOGUE_BALLOON_TYPE: String = "balloon_type"
const RESOURCE_MEMBER_DIALOGUE_FACE_SPEAKER: String = "face_speaker"
const RESOURCE_MEMBER_DIALOGUE_FILE: String = "dialogue_file"
const RESOURCE_MEMBER_DIALGOUE_IS_IN_DIALOGUE: String = "is_in_dialogue"
const RESOURCE_MEMBER_DIALOGUE_RESTORE_FACING: String = "restore_facing"
const RESOURCE_MEMBER_DIALOGUE_VOICE: String = "voice"
const RESOURCE_MEMBER_GROUND_SHADOW: String = "ground_shadow"
const RESOURCE_MEMBER_INTERACT_BACK: String = "interact_back"
const RESOURCE_MEMBER_INTERACT_FRONT: String = "interact_front"
const RESOURCE_MEMBER_INTERACT_LEFT: String = "interact_left"
const RESOURCE_MEMBER_INTERACT_RIGHT: String = "interact_right"
const RESOURCE_MEMBER_MOVE_SPEED: String = "move_speed"
const RESOURCE_MEMBER_OBJECT_NAME: String = "name"
const RESOURCE_MEMBER_OBJECT_TAG: String = "tag"
const RESOURCE_MEMBER_ORIENTATION: String = "orientation"
const RESOURCE_MEMBER_TWEEN: String = "tween"

# Standard member names.
const MEMBER_ACTION_TYPE = "action_type"
const MEMBER_INTERACTABLE_SENSOR = "interactable_sensor"
const MEMBER_ANIMATION_PLAYER = "animation_player"
const MEMBER_MOVEMENT_AGENT = "movement_agent"

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

#/:://////////////////////////////////////////////
#/:: GetData
#/:://////////////////////////////////////////////
#	Wrapper for get(). Uses a fallback value
#	if null would be returned.
#/:://////////////////////////////////////////////
static func get_data(object: Node, member_type: String, fallback_value: Variant = null) -> Variant:
	var value: Variant = object.get(member_type)
	if(value == null):
		return fallback_value
	return value

#/:://////////////////////////////////////////////
#/:: GetResourceData
#/:://////////////////////////////////////////////
#	Returns data from the given resource on
#	the object, if applicable. If the data is not
#	found, fallback_value will instead be
#	returned.
#/:://////////////////////////////////////////////
static func get_resource_data(object: Node, resource: String, resource_member: String, fallback_value: Variant = null) -> Variant:
	var data: Variant = object.get(resource)
	if(data == null):
		return fallback_value
	var value: Variant = data.get(resource_member)
	if(value == null):
		return fallback_value
	return value

#/:://////////////////////////////////////////////
#/:: SetResourceData
#/:://////////////////////////////////////////////
#	Sets data for the given resource on the
#	object, if it exists. 
#/:://////////////////////////////////////////////	
static func set_resource_data(object: Node, resource: String, resource_member: String, value: Variant) -> void:
	var data: Variant = object.get(resource)
	if(data == null):
		return
	data.set(resource_member, value)

#/:://////////////////////////////////////////////
#/:: GetClassName
#/:://////////////////////////////////////////////
#	Gets Class Name of Object, and if Object doesn't have any, check script / inherited script for Class Name.
#	object, if it exists. 
#/:://////////////////////////////////////////////	

static func get_class_name(object: Object) -> StringName:
	if object.get_class() == "PackedScene":
		object = object.instantiate()
	var script: Script = object.get_script() as Script
	if script != null && !script.get_global_name().is_empty():
		return script.get_global_name()
	elif script.get_base_script() != null:
		var base_script: Script = script.get_base_script() as Script
		if base_script != null && !base_script.get_global_name().is_empty():
			return base_script.get_global_name()
	return object.get_class()
