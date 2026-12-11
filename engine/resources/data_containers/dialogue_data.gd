class_name DialogueData
extends Resource
## Contains dialogue parameters for an object.

#region Export Variables
## The default dialogue file for the object.
@export var dialogue_file: DialogueResource
## The default balloon type that will be used to initialize dialogue for the object.
@export var balloon_type: Dialogue.BalloonType = Dialogue.BalloonType.Default
## If set TRUE, the object will face whoever it is speaking with.
@export var face_speaker: bool = true
## If set TRUE, the object will restore its previous facing after dialogue.
@export var restore_facing: bool = true
## The audio file used for dialogue blips.
@export var voice: AudioStream
## Optional. What plays while this dialogue runs, as a conversation or as a
## cutscene. Leave empty to keep the current sound.
@export var soundscape: SoundscapeData
#endregion

#region Member Variables
var previous_orientation: Vector2 = Vector2.ZERO
var is_in_dialogue: bool = false
#endregion

#region Primary Functions
## Standard constructor.
func _init(p_dialogue_file: DialogueResource = null, p_balloon_type: Dialogue.BalloonType = Dialogue.BalloonType.Default, 
		   p_face_speaker: bool = true, p_restore_facing: bool = true, p_voice: AudioStream = null) -> void:
	self.dialogue_file = p_dialogue_file
	self.balloon_type = p_balloon_type
	self.face_speaker = p_face_speaker
	self.restore_facing = p_restore_facing
	self.voice = p_voice
#endregion
