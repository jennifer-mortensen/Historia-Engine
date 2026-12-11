class_name Cutscene
extends Node
## Starts cutscenes over the current game.

#region Constant Definitions
const PLAYER_SCENE: PackedScene = preload("res://engine/scenes/ui/cutscenes/cutscene_player.tscn")
#endregion

#region Custom Functions
## Plays a cutscene from a dialogue file over the current game, pausing the world
## underneath. Await it to wait until the cutscene has ended. If no style is
## given, the cutscene player's default style is used.
static func play(dialogue: DialogueResource, title: String = Dialogue.DIALOGUE_START_TAG, style: CutsceneStyle = null) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var cutscene: CutscenePlayer = PLAYER_SCENE.instantiate()
	if style != null:
		cutscene.style = style

	var was_paused: bool = tree.paused
	tree.paused = true
	tree.root.add_child(cutscene)
	await cutscene.play(dialogue, title)
	tree.paused = was_paused
#endregion
