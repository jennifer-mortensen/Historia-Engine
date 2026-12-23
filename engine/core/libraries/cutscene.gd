@abstract
class_name Cutscene
extends Object
## Starts cutscenes over the current game.

#region Constants
const PLAYER_SCENE: PackedScene = preload("res://engine/scenes/ui/cutscenes/cutscene_player.tscn")
#endregion

#region Public Functions
## Plays a cutscene from a dialogue file over the current game, pausing the world
## underneath. Await it to wait until the cutscene has ended. If no style is
## given, the cutscene player's default style is used. If a soundscape is given,
## it plays during the cutscene and the previous sound returns afterwards.
static func play(dialogue: DialogueResource, title: String = Dialogue.DIALOGUE_START_TAG, style: CutsceneStyle = null, soundscape: SoundscapeData = null) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var cutscene: CutscenePlayer = PLAYER_SCENE.instantiate()
	if style != null:
		cutscene.style = style

	Pause.request(Pause.Reason.CUTSCENE)
	Soundscape.push(soundscape)
	tree.root.add_child(cutscene)
	await cutscene.play(dialogue, title)
	Soundscape.pop(soundscape)
	Pause.release(Pause.Reason.CUTSCENE)
#endregion
