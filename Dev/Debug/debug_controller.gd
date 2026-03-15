#/:://////////////////////////////////////////////
#/::
#/:://////////////////////////////////////////////
# 
#/:://////////////////////////////////////////////

class_name DebugController
extends Control

#//////////////////////////////////////////////////////////////////////
# DEPENDENCIES
#//////////////////////////////////////////////////////////////////////

# MAIN NODE
@onready var debug_controller: Control = $"."

# CHILDREN NODES
@onready var label: Label = $Label

#//////////////////////////////////////////////////////////////////////
# MEMBER VARIABLES
#//////////////////////////////////////////////////////////////////////

var debug_info: Array = []

#//////////////////////////////////////////////////////////////////////
# PRIMARY FUNCTIONS
#//////////////////////////////////////////////////////////////////////

func _ready() -> void:
	label.text = print_debug_info()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("DEBUG"):
		if label.visible == true:
			label.hide()
		else:
			label.show()

	label.text = print_debug_info()

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# Print debug information
func print_debug_info() -> String:
	var debug_string: String = " Current viewport size: %.0v\n Current window size: %.0v\n Scaling factor: %.2f\n Current fps: %s"

	return debug_string % get_debug_info()

# Get debug information
func get_debug_info() -> Array:
	var viewport_size: Vector2i = get_viewport_rect().size
	var window_size: Vector2i = get_window().get_size()
	var scaling_factor: float = float(viewport_size.x+viewport_size.y)/float(window_size.x+window_size.y)
	var fps: float = Engine.get_frames_per_second()

	return [viewport_size,window_size,scaling_factor,fps]
