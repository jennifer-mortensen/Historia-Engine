#/:://////////////////////////////////////////////
#/:: DynamicLight
#/:://////////////////////////////////////////////
# Base script for dynamic light sources
#/:://////////////////////////////////////////////

class_name DynamicLight
extends Node2D

#//////////////////////////////////////////////////////////////////////
# DEPENDENCIES
#//////////////////////////////////////////////////////////////////////

var game_time: GameTime

var dawn_start_hour: int = TimeConstants.DAWN_START_HOUR
var dusk_start_hour: int = TimeConstants.DUSK_START_HOUR

# CHILDREN NODES
@onready var shadow_light: PointLight2D = $ShadowLight
@onready var sprite_light: PointLight2D = $SpriteLight

#//////////////////////////////////////////////////////////////////////
# EXPORT VARIABLES
#//////////////////////////////////////////////////////////////////////

@export var min_intensity: float = 0.0
@export var max_intensity: float = 1.0

#//////////////////////////////////////////////////////////////////////
# PRIMARY FUNCTIONS
#//////////////////////////////////////////////////////////////////////

func _ready() -> void:
	light_intensity(min_intensity) # Set light intensity to min when light is loaded into the scene
	GameTime.time_tick.connect(turn_on_light)

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# Adjust the energy of both the sprite light and shadow light at the same time
func light_intensity(intensity: float) -> void:
	sprite_light.energy = intensity
	shadow_light.energy = intensity

# Control when the light is on and off
func turn_on_light(_day: int, hour: int, minute: int) -> void:
	if hour > dawn_start_hour and hour < dusk_start_hour: # IF DAYTIME ENERGY IS MIN
		light_intensity(min_intensity)
	elif hour < dawn_start_hour or hour > dusk_start_hour: # IF NIGHTTIME ENERGY IS MAX
		light_intensity(max_intensity)
	elif hour == dusk_start_hour: # LINEAR INCREASE IN LIGHT ENERGY DURING FIRST HOUR OF DUSK
		light_intensity(max_intensity/60.0*minute)
	elif hour == dawn_start_hour: # LINEAR DECREASE IN LIGHT ENERGY DURING FIRST HOUR OF DAWN
		light_intensity(max_intensity-(max_intensity/60.0*minute))
