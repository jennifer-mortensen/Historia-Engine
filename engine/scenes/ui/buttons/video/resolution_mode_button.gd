#/:://////////////////////////////////////////////
#/:: ResolutionModeButton
#/:://////////////////////////////////////////////
# Resolution Mode Button
#/:://////////////////////////////////////////////

class_name ResolutionModeButton
extends Control

#//////////////////////////////////////////////////////////////////////
# DEPENDENCIES
#//////////////////////////////////////////////////////////////////////

var screen_functions: ScreenFunctions

@onready var option_button: OptionButton = $ButtonContainer/OptionButton as OptionButton

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

# Dictionary containing all the different resolutions
const RESOLUTION_DICTIONARY: Dictionary = {
	"1280 x 720": Vector2i(1280,720),
	"1366 x 768": Vector2i(1366,768),
	"1600 x 900": Vector2i(1600,900),
	"1920 x 1080": Vector2i(1920,1080),
	"2560 x 1440": Vector2i(2560,1440),
	"3840 x 2160": Vector2i(3840,2160)
}

#//////////////////////////////////////////////////////////////////////
# PRIMARY FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# Runs on initialization
func _ready() -> void:
	add_resolution_items()
	
	# Find current window size and preselect option
	var current_window_size: Vector2i = get_window().get_size()
	option_button.select(RESOLUTION_DICTIONARY.values().find(current_window_size))
	
	# Connect OptionButton to change resolution
	option_button.item_selected.connect(on_resolution_selected)
	
#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# Add resolutions from RESOLUTION_DICTIONARY to the OptionButton
func add_resolution_items() -> void:
	for resolution_size_text: String in RESOLUTION_DICTIONARY:
		option_button.add_item(resolution_size_text)

# Change resolution to selected resolution
func on_resolution_selected(index: int) -> void:
	get_window().set_size(RESOLUTION_DICTIONARY.values()[index])
	get_window().move_to_center()
	#ScreenFunctions.center_window()
