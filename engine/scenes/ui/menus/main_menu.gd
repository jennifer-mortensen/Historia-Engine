#/:://////////////////////////////////////////////
#/:: MainMenu
#/:://////////////////////////////////////////////
#  Main Menu
#/:://////////////////////////////////////////////

class_name MainMenu
extends Control

#//////////////////////////////////////////////////////////////////////
# DEPENDENCIES
#//////////////////////////////////////////////////////////////////////

var menu_functions: MenuFunctions

# MAIN NODE
@onready var menu_container: Control = $"."

# CHILDREN NODES
@onready var menu_button_container: MarginContainer = $MenuButtonContainer
@onready var settings_menu: SettingsMenu = $SettingsMenu

#//////////////////////////////////////////////////////////////////////
# PRIMARY FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# Runs on initialization
func _ready() -> void:
	menu_container.get_tree().paused = false
	RenderingServer.set_default_clear_color(Color.BLACK)

# MAIN MENU PLAY BUTTON
func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("uid://7yg4q1dcai5t")

# MAIN MENU SETTINGS BUTTON
func _on_settings_button_pressed() -> void:
	MenuFunctions.open_settings_menu(menu_button_container, settings_menu)

# MAIN MENU EXIT BUTTON
func _on_exit_button_pressed() -> void:
	get_tree().quit()
