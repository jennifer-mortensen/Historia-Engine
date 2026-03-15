#/:://////////////////////////////////////////////
#/:: PauseMenu
#/:://////////////////////////////////////////////
#  Pause Menu
#/:://////////////////////////////////////////////

class_name PauseMenu
extends Control

#//////////////////////////////////////////////////////////////////////
# DEPENDENCIES
#//////////////////////////////////////////////////////////////////////

var menu_functions: MenuFunctions

# PARENT NODES
@onready var game_scene: Node2D = $"../../../../../"

# MAIN NODE
@onready var menu_container: Control = $"."

# CHILDREN NODES
@onready var menu_button_container: MarginContainer = $MenuButtonContainer
@onready var settings_menu: SettingsMenu = $SettingsMenu

#//////////////////////////////////////////////////////////////////////
# PRIMARY FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# PAUSE MENU RESUME BUTTON
func _on_resume_button_pressed() -> void:
	MenuFunctions.open_menu(game_scene, menu_container, false)

# PAUSE MENU SETTINGS BUTTON
func _on_settings_button_pressed() -> void:
	MenuFunctions.open_settings_menu(menu_button_container, settings_menu)

# PAUSE MENU RETURN TO MAIN MENU BUTTON
func _on_main_menu_button_pressed() -> void:
	game_scene.get_tree().change_scene_to_file("uid://dqb8u830d7ykt")
