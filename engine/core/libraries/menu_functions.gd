#/:://////////////////////////////////////////////
#/:: MenuFunctions
#/:://////////////////////////////////////////////
#  Contains functions related to menus
#/:://////////////////////////////////////////////

class_name MenuFunctions
extends Node

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# PAUSE MENU -------------------------------------------------------------------

# General menu control
static func open_menu(scene: Node2D, menu: Control, open: bool) -> void:
	if open:
		menu.show()
		scene.get_tree().paused = true
	else:
		menu.hide()
		scene.get_tree().paused = false

# SETTINGS MENU ----------------------------------------------------------------

# Go from main / pause menu to settings menu
static func open_settings_menu(parent_menu: Control, settings_menu: Control) -> void:
	# Hide all elements of the menu
	parent_menu.hide()
	for obj in settings_menu.find_child("SettingGroups").get_children():
		obj.hide()
	
	# Show Settings Menu and Video Settings
	settings_menu.show()
	settings_menu.find_child("VideoSettings").show()
	
	# Disable Video Settings button and enable the others
	for obj in settings_menu.find_child("GroupButtonContainer").get_children():
		if obj.name == "VideoButton":
			obj.disabled = true
		else:
			obj.disabled = false

# Go from settings menu to main / pause menu
static func close_settings_menu(settings_menu: Control, setting_groups: Control, parent_menu: Control) -> void:
	settings_menu.hide()
	for obj in setting_groups.get_children():
		obj.hide()
		
	parent_menu.show()

# Hide all children nodes of node and show all scene of array scenes
static func settings_menu_swap(setting_groups: Control, setting_buttons: Control, scene: Control, button: Control) -> void:
	# Show the selected settings
	for obj in setting_groups.get_children():
		if obj != scene:
			obj.hide()
	scene.show()
	
	# Disable button of selected settings and enable the others
	for obj in setting_buttons.get_children():
		if obj != button:
			obj.disabled = false
	button.disabled = true

# ------------------------------------------------------------------------------
