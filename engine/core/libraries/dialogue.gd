#/:://////////////////////////////////////////////
#/:: Dialogue
#/:///////////////////////////////////////////////
#	 Defines dialogue constants and beh avior
#/::///////////////////////////////////////////////

class_name Dialogue
extends Node

#//////////////////////////////////////////////////////////////////////
# CONFIG PARAMETERS
#//////////////////////////////////////////////////////////////////////

# The amount of time to wait before restoring an object's facing
# after dialogue.
const RESTORE_FACING_DELAY_SECONDS: float = 1.0

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

const DIALOGUE_BALLOON_DEFAULT: PackedScene = preload("uid://73jm5qjy52vq") #example_balloon.tscn
const DIALOGUE_START_TAG: String = "start"

enum BalloonType { Undefined, Default }

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

#/:://////////////////////////////////////////////
#/:: GetDialogueScene
#/:://////////////////////////////////////////////
#	Returns a reference to the dialogue scene
#	correlated with the given balloon type.
#/:://////////////////////////////////////////////
static func get_dialogue_scene(balloonType: BalloonType) -> PackedScene:
	match balloonType:
		BalloonType.Default:
			return DIALOGUE_BALLOON_DEFAULT
	return null

#/:://////////////////////////////////////////////
#/:: GetIsStoredPreDialogueOrientationValid
#/:://////////////////////////////////////////////
#	Returns TRUE if the object has a valid
#	stored pre dialogue orientation (i.e.
#	neither null nor Orientation.Undefined)
#/:://////////////////////////////////////////////	
static func get_is_stored_pre_dialogue_orientation_valid(object: Node) -> bool:
	var data: DialogueData = object.get("dialogue_data")
	if(data == null):
		return false	
	var orientation: Variant = data.get("previous_orientation")
	
	if(orientation == null || orientation == Vector2.ZERO):
		return false
	return true

#/:://////////////////////////////////////////////
#/:: GetPreDialogueOrientation
#/:://////////////////////////////////////////////
#	Gets the orientation that was stored for
#	the object prior to dialogue.
#/:://////////////////////////////////////////////	
static func get_pre_dialogue_orientation(object: Node) -> Variant:
	var data: DialogueData = object.get("dialogue_data")
	if(data == null):
		return Vector2.ZERO
	return data.get("previous_orientation")

#/:://////////////////////////////////////////////
#/:: StartDialogue
#/:://////////////////////////////////////////////
#	Begins a new dialogue with the given
#	parameters. To use default parameters and
#   enable face target, use begin_conversation
#   in the QScript library instead.
#/:://////////////////////////////////////////////
static func start_dialogue(npc_speaker: Node, pc_speaker: Node2D, dialogue: DialogueResource, balloon_type: BalloonType) -> void:
	var dialogueScene: Node = get_dialogue_scene(balloon_type).instantiate()
	
	if(dialogueScene == null):
		print("WARNING: Attempted to load invalid dialogue scene.")
		return
		
	pc_speaker.get_tree().current_scene.add_child(dialogueScene)
	GameEvents.dialogue_started(dialogue, pc_speaker, npc_speaker)
	dialogueScene.start(dialogue, DIALOGUE_START_TAG)	
	
#/:://////////////////////////////////////////////
#/:: SetIsInDialogue
#/:://////////////////////////////////////////////
#	Sets the IsInDialogue flag for the object.
#/:://////////////////////////////////////////////		
static func set_is_in_dialogue(object: Node, is_in_dialogue: bool) -> void:
	var data: DialogueData = object.get("dialogue_data")
	if(data == null):
		return
	data.set("is_in_dialogue", is_in_dialogue)
	
#/:://////////////////////////////////////////////
#/:: SetPreDialogueOrientation
#/:://////////////////////////////////////////////
#	Gets the orientation that was stored for
#	the object prior to dialogue.
#/:://////////////////////////////////////////////	
static func set_pre_dialogue_orientation(object: Node, orientation: Vector2) -> void:
	var data: DialogueData = object.get("dialogue_data")
	if(data == null):
		return	
	data.set("previous_orientation", orientation)

#/:://////////////////////////////////////////////
#/:: PreDialogueEvents
#/:://////////////////////////////////////////////
#	Handles pre-dialogue events for each
#	speaker, including flagging them as in
#	dialogue and storing their previous
#	orientations.
#/:://////////////////////////////////////////////
static func pre_dialogue_events(npc_speaker: Node, pc_speaker: Node2D) -> void:
	set_is_in_dialogue(npc_speaker, true)
	set_is_in_dialogue(pc_speaker, true)
	if(!get_is_stored_pre_dialogue_orientation_valid(npc_speaker)):
		set_pre_dialogue_orientation(npc_speaker, gamescript.get_orientation(npc_speaker))
		
#/:://////////////////////////////////////////////
#/:: PostDialogueEvents
#/:://////////////////////////////////////////////
#	Handles post-dialogue events for each speaker,
#	including flagging them as not in dialogue
#	and restoring previous orientations
#	(if applicable).
#/:://////////////////////////////////////////////
static func post_dialogue_events(npc_speaker: Node, pc_speaker: Node2D) -> void:
	set_is_in_dialogue(npc_speaker, false)
	set_is_in_dialogue(pc_speaker, false)	
	
	if(gamescript.get_dialogue_restore_facing_flag(npc_speaker) == false || !get_is_stored_pre_dialogue_orientation_valid(npc_speaker)):
		return	
	
	var previous_orientation: Vector2 = get_pre_dialogue_orientation(npc_speaker)
	await npc_speaker.get_tree().create_timer(RESTORE_FACING_DELAY_SECONDS).timeout
	if(gamescript.get_is_in_dialogue(npc_speaker)):
		return
	gamescript.set_orientation(npc_speaker, previous_orientation)
