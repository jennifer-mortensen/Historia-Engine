extends CampaignScript
## The default script called on an interactable. Initiates dialogue if it
## exists.

#region Custom Functions
## Initiates dialogue.
static func main(object_self: Node) -> void:
	begin_conversation(object_self, get_last_actor(), get_dialogue_face_speaker_flag(object_self))
#endregion
