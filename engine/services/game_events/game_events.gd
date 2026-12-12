extends Node
## Singleton to handle functions occuring during game events

#region Dependencies
var dialogue_manager: DialogueManager
var game_time: GameTime
#endregion

#region Constant Definitions
static var last_actor: Node
static var last_pc_speaker: Node
static var last_npc_speaker: Node
#endregion

#region Member Variables
## The dialogue of the conversation currently in progress, if any.
var _active_conversation: DialogueResource = null
## The soundscape the current conversation pushed, if any, to pop when it ends.
var _conversation_soundscape: SoundscapeData = null
#endregion

#region Primary Functions
func _ready() -> void:
	DialogueManager.dialogue_ended.connect(dialogue_finished)
#endregion

#region Custom Functions
func action_started(actor: Node) -> void:
	last_actor = actor

func dialogue_started(resource: DialogueResource, pc_speaker: Node, npc_speaker: Node) -> void:
	_active_conversation = resource
	last_pc_speaker = pc_speaker
	last_npc_speaker = npc_speaker
	Dialogue.pre_dialogue_events(npc_speaker, pc_speaker)
	GameTime.freeze_time(true)
	_conversation_soundscape = Data.get_resource_data(npc_speaker, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_SOUNDSCAPE, null)
	Soundscape.push(_conversation_soundscape)

func dialogue_finished(resource: DialogueResource) -> void:
	if resource != _active_conversation:
		return
	_active_conversation = null
	GameTime.freeze_time(false)
	Soundscape.pop(_conversation_soundscape)
	_conversation_soundscape = null
	Dialogue.post_dialogue_events(last_npc_speaker, last_pc_speaker)
#endregion
