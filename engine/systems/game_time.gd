#/:://////////////////////////////////////////////
#/:: GameTime
#/:://////////////////////////////////////////////
# Singleton to control the in game time
#/:://////////////////////////////////////////////

extends Node

#//////////////////////////////////////////////////////////////////////
# DEPENDENCIES
#//////////////////////////////////////////////////////////////////////

var minutes_per_hour: int = TimeConstants.MINUTES_PER_HOUR
var minutes_per_day: int = TimeConstants.MINUTES_PER_DAY

var in_game_to_real_minute_duration: float = TimeConstants.IN_GAME_TO_REAL_MINUTE_DURATION 

#//////////////////////////////////////////////////////////////////////
# EXPORT VARIABLES
#//////////////////////////////////////////////////////////////////////

@export var in_game_speed: float = 10.0
@export var initial_hour: int = 24:
	set(h):
		initial_hour = h
		time = in_game_to_real_minute_duration * initial_hour * minutes_per_hour

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

signal time_tick(day:int, hour:int, minute:int)

#//////////////////////////////////////////////////////////////////////
# MEMBER VARIABLES
#//////////////////////////////////////////////////////////////////////

var game_time_active: int = 1
var time: float = 0.0
var last_message_sent: int = -1

#//////////////////////////////////////////////////////////////////////
# PRIMARY FUNCTIONS
#//////////////////////////////////////////////////////////////////////

func _ready() -> void:
	time = in_game_to_real_minute_duration * initial_hour * minutes_per_hour

func _process(delta: float) -> void:
	time += delta * in_game_to_real_minute_duration * in_game_speed * game_time_active
	
	_calculate_time()

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

# Function to freeze time
func freeze_time(freeze: bool) -> void:
	if freeze:
		game_time_active = 0
	else:
		game_time_active = 1

# Function to calculate the current in game time in days, hours, minutes
func _calculate_time() -> void:
	
	var total_minutes: int = int(time / in_game_to_real_minute_duration)
	var current_day_minutes: int = total_minutes % minutes_per_day
	
	var day: int = int(total_minutes / minutes_per_day)
	var hour: int = int(current_day_minutes / minutes_per_hour)
	var minute: int = int(current_day_minutes % minutes_per_hour)
	
	if last_message_sent != minute:
		last_message_sent = minute
		time_tick.emit(day, hour, minute)
