#/:://////////////////////////////////////////////
#/:: WindowModeButton
#/:://////////////////////////////////////////////
# Window Mode Button
#/:://////////////////////////////////////////////

class_name WindowModeButton
extends Control

#//////////////////////////////////////////////////////////////////////
# DEPENDENCIES
#//////////////////////////////////////////////////////////////////////

# CHILDREN NODES
@onready var option_button: OptionButton = $ButtonContainer/OptionButton as OptionButton

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

# Array containing all the different window modes
const WINDOW_MODE_ARRAY: Array[String] = [
	"Windowed",
	"Borderless Windowed",
	"Fullscreen",
	"Borderless Fullscreen"
]

#//////////////////////////////////////////////////////////////////////
# PRIMARY FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# Runs on initialization
func _ready() -> void:
	get_window().transient = true
	get_window().exclusive = true
	
	add_window_mode_items()
	
	# Find current window mode and preselect option
	# Check if window is windowed mode
	if DisplayServer.window_get_mode() == 0:
		# Check for borderless
		if DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS) == false:
			option_button.select(0)
		else:
			option_button.select(1)
	# Else window is fullscreen
	else:
		# Check for borderless
		if DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS) == false:
			option_button.select(2)
		else:
			option_button.select(3)
			
	# Connect OptionButton to change window mode
	option_button.item_selected.connect(on_window_mode_selected)

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# Add window modes from WINDOW_MODE_ARRAY to the OptionButton
func add_window_mode_items() -> void:
	for window_mode in WINDOW_MODE_ARRAY:
		option_button.add_item(window_mode)

# Change window mode to selected window mode using index of OptionButton
func on_window_mode_selected(index: int) -> void:
	#var screen_size: Vector2 = DisplayServer.screen_get_size()
	# Save current window size
	var current_window_size: Vector2i = get_window().get_size()
	
	match index:
		0: #Window Mode
			get_window().set_mode(Window.MODE_WINDOWED)
			get_window().set_flag(Window.FLAG_BORDERLESS, false)
		1: #Borderless Window
			get_window().set_mode(Window.MODE_WINDOWED)
			get_window().set_flag(Window.FLAG_BORDERLESS, true)
		2: #Fullscreen
			get_window().set_mode(Window.MODE_FULLSCREEN)
			get_window().set_flag(Window.FLAG_BORDERLESS, false)
		3: #Borderless Fullscreen
			get_window().set_mode(Window.MODE_FULLSCREEN)
			get_window().set_flag(Window.FLAG_BORDERLESS, true)
	
	# Resize window back to correct screen size
	await get_tree().create_timer(.1).timeout
	get_window().set_size(current_window_size)
	#get_viewport().content_scale_size = (current_window_size)
	#get_window().content_scale_factor = float(screen_size.x+screen_size.y)/float(current_window_size.x+current_window_size.y)
	
	get_window().move_to_center()
	#ScreenFunctions.center_window()
