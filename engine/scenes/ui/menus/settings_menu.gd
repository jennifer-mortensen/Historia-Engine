#/:://////////////////////////////////////////////
#/:: SettingsMenu
#/:://////////////////////////////////////////////
# Settings Menu
#/:://////////////////////////////////////////////

class_name SettingsMenu
extends Control

#//////////////////////////////////////////////////////////////////////
# DEPENDENCIES
#//////////////////////////////////////////////////////////////////////

var menu_functions: MenuFunctions

# PARENT NODES
@onready var menu_button_container: MarginContainer = $"../MenuButtonContainer"

# MAIN NODE
@onready var settings_menu: Control = $"."

# CHILDREN NODES
@onready var setting_buttons: HBoxContainer = $SettingButtons/GroupButtonContainer
@onready var video_button: Button = $SettingButtons/GroupButtonContainer/VideoButton
@onready var audio_button: Button = $SettingButtons/GroupButtonContainer/AudioButton

@onready var setting_groups: Control = $SettingGroups
@onready var video_settings: Control = $SettingGroups/VideoSettings
@onready var audio_settings: Control = $SettingGroups/AudioSettings

#//////////////////////////////////////////////////////////////////////
# PRIMARY FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# Runs every delta
func _process(_delta: float) -> void:
	# Close Settings menu if its visible and esc has been pressed
	if Input.is_action_just_pressed("ESC"):
		if settings_menu.visible == true:
			MenuFunctions.close_settings_menu(settings_menu, setting_groups, menu_button_container)

# SETTINGS MENU VIDEO SETTINGS BUTTON
func _on_video_button_pressed() -> void:
	MenuFunctions.settings_menu_swap(setting_groups, setting_buttons, video_settings, video_button)

# SETTINGS MENU AUDIO SETTINGS BUTTON
func _on_audio_button_pressed() -> void:
	MenuFunctions.settings_menu_swap(setting_groups, setting_buttons, audio_settings, audio_button)

# SETTINGS MENU RETURN BUTTON
func _on_return_button_pressed() -> void:
	MenuFunctions.close_settings_menu(settings_menu, setting_groups, menu_button_container)
