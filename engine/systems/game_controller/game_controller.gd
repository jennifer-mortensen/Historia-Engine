class_name GameController
extends Node
## Main Game Controller

#region Constants
const SETTINGS_SCREEN: PackedScene = preload("res://engine/scenes/ui/menus/settings_screen/settings_screen.tscn")
## Above the HUD, and below prompts such as ConfirmPrompt.
const SETTINGS_LAYER: int = 5
#endregion

#region Engine Callbacks
## Handles game-wide keys. Uses _unhandled_input so that anything on top (such
## as a cutscene) can block these keys by marking the input as handled.
func _unhandled_input(event: InputEvent) -> void:
	# Toggle time on / off
	if event.is_action_pressed(InputActions.TOGGLE_TIME):
		if GameTime.game_time_active != 0:
			GameTime.freeze_time(true)
		else:
			GameTime.freeze_time(false)
	# Not while another menu or a conversation is open.
	elif event.is_action_pressed(InputActions.MENU) and MenuStack.is_empty():
		_open_settings()
		get_viewport().set_input_as_handled()
#endregion

#region Private Functions
## Opens the settings over the world, and pauses it until they close.
## TODO: A stopgap until there's a real pause menu.
func _open_settings() -> void:
	# Its own layer, so it stays on the screen instead of moving with the camera.
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = SETTINGS_LAYER
	var screen: Node = SETTINGS_SCREEN.instantiate()
	screen.tree_exited.connect(_on_settings_closed.bind(layer))
	layer.add_child(screen)
	get_tree().paused = true
	add_child(layer)
#endregion

#region Signal Handlers
func _on_settings_closed(layer: CanvasLayer) -> void:
	layer.queue_free()
	if is_inside_tree():  # It isn't if the whole game is closing.
		get_tree().paused = false
#endregion
