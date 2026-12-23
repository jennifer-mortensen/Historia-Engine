extends Node
## Singleton to control the in game time

#region Signals
signal time_tick(day: int, hour: int, minute: int)
#endregion

#region Constants
## TODO: Turn this off when testing is done. While it's on, the clock stays at noon, so
## the day/night cycle shows full daylight (no tint) and every scene is lit the same,
## which makes the CRT filter easier to judge. The time still ticks once, at noon.
const ALWAYS_NOON: bool = true
const NOON: int = 12
#endregion

#region Exports
@export var in_game_speed: float = 10.0
@export var initial_hour: int = 24:
	set(h):
		initial_hour = h
		time = in_game_to_real_minute_duration * initial_hour * minutes_per_hour
#endregion

#region Variables
var game_time_active: int = 1
var time: float = 0.0
var last_message_sent: int = -1

var minutes_per_hour: int = TimeConstants.MINUTES_PER_HOUR
var minutes_per_day: int = TimeConstants.MINUTES_PER_DAY

var in_game_to_real_minute_duration: float = TimeConstants.IN_GAME_TO_REAL_MINUTE_DURATION
#endregion

#region Engine Callbacks
func _ready() -> void:
	var start_hour: int = NOON if ALWAYS_NOON else initial_hour
	time = in_game_to_real_minute_duration * start_hour * minutes_per_hour

func _process(delta: float) -> void:
	if not ALWAYS_NOON:
		time += delta * in_game_to_real_minute_duration * in_game_speed * game_time_active

	_calculate_time()
#endregion

#region Public Functions
## Function to freeze time
func freeze_time(freeze: bool) -> void:
	if freeze:
		game_time_active = 0
	else:
		game_time_active = 1
#endregion

#region Private Functions
## Function to calculate the current in game time in days, hours, minutes
func _calculate_time() -> void:

	var total_minutes: int = int(time / in_game_to_real_minute_duration)
	var current_day_minutes: int = total_minutes % minutes_per_day

	var day: int = int(total_minutes / minutes_per_day)
	var hour: int = int(current_day_minutes / minutes_per_hour)
	var minute: int = int(current_day_minutes % minutes_per_hour)

	if last_message_sent != minute:
		last_message_sent = minute
		time_tick.emit(day, hour, minute)
#endregion
