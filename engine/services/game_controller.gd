class_name GameController
extends Node
## Main Game Controller

#region Dependencies
var game_time: GameTime
var menu_functions: MenuFunctions

## PARENT NODES
@onready var game_scene: Node2D = $"../"
@onready var pause_menu: PauseMenu = game_scene.find_child("PauseMenu")
@onready var pause_menu_buttons: MarginContainer = pause_menu.find_child("MenuButtonContainer")

## MAIN NODE
@onready var game_controller: GameController = $"."
#endregion

#region Primary Functions
## Runs on initialization
func _ready() -> void:
	pass

## Handles game-wide keys. Uses _unhandled_input so that anything on top (such
## as a cutscene) can block these keys by marking the input as handled.
func _unhandled_input(event: InputEvent) -> void:
	# Open / Close Pause menu
	if event.is_action_pressed("ESC"):
		if game_scene.get_tree().paused == false:
			MenuFunctions.open_menu(game_scene, pause_menu, true)
		else:
			if pause_menu_buttons.visible == true:
				MenuFunctions.open_menu(game_scene, pause_menu, false)

	# Toggle time on / off
	elif event.is_action_pressed("toggle_time"):
		if GameTime.game_time_active != 0:
			GameTime.freeze_time(true)
		else:
			GameTime.freeze_time(false)
#endregion
