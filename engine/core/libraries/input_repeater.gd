class_name InputRepeater
extends RefCounted
## Turns held directions into steady moves, the same on every device: one move
## when a direction is first pressed, then repeats after a delay while it's held.
## Watches whether a direction is held, not input events, so a thumbstick's stream
## of small movements and the keyboard's own key repeat are both ignored.
## The delay and repeat speed are player settings (Settings.REPEAT_DELAY and
## Settings.REPEAT_INTERVAL), read each time, so changes apply at once.

#region Variables
var _held: StringName = &""
var _time_to_next: float = 0.0
#endregion

#region Public Functions
## Call once per frame with the actions to watch. Returns the action to move by
## this frame, or &"" for no move.
## While busy, a held direction waits; the next repeat comes one interval after.
func update(delta: float, actions: Array[StringName], busy: bool = false) -> StringName:
	var held: StringName = _find_held(actions)
	if held != _held:
		# Newly pressed (a move now), or released (no move).
		_held = held
		_time_to_next = Settings.get_value(Settings.REPEAT_DELAY)
		return held
	if held == &"":
		return &""
	_time_to_next -= delta
	if busy:
		_time_to_next = maxf(_time_to_next, Settings.get_value(Settings.REPEAT_INTERVAL))
	if _time_to_next > 0.0:
		return &""
	_time_to_next += Settings.get_value(Settings.REPEAT_INTERVAL)
	return held
#endregion

#region Private Functions
## The action being held. Sticks with the current one while it's still held,
## so pressing a second direction doesn't interrupt the first.
func _find_held(actions: Array[StringName]) -> StringName:
	if _held != &"" and Input.is_action_pressed(_held):
		return _held
	for action in actions:
		if Input.is_action_pressed(action):
			return action
	return &""
#endregion
