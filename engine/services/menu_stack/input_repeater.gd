class_name InputRepeater
extends RefCounted
## Turns held directions into steady moves, the same on every device: one move
## when a direction is first pressed, then repeats after a delay while it's held.
## Watches whether a direction is held, not input events, so a thumbstick's stream
## of small movements and the keyboard's own key repeat are both ignored.
## It holds state, so it isn't a library: MenuStack owns one, and passes in the delay
## and repeat speed each time (from the player's settings), so changes apply at once.

#region Variables
var _held: StringName = &""
var _time_to_next: float = 0.0
#endregion

#region Public Functions
## Call once per frame with the actions to watch. Returns the action to move by
## this frame, or &"" for no move. delay is how long a held direction waits before
## it repeats, and interval how long between repeats, in seconds.
## While busy, a held direction waits; the next repeat comes one interval after.
func update(delta: float, actions: Array[StringName], delay: float, interval: float,
		busy: bool = false) -> StringName:
	var held: StringName = _find_held(actions)
	if held != _held:
		# Newly pressed (a move now), or released (no move).
		_held = held
		_time_to_next = delay
		return held
	if held == &"":
		return &""
	_time_to_next -= delta
	if busy:
		_time_to_next = maxf(_time_to_next, interval)
	if _time_to_next > 0.0:
		return &""
	_time_to_next += interval
	return held


## Treats whatever direction is held now as already pressed, so it only repeats after
## delay. MenuStack uses this when focus moves, so a direction held from before
## doesn't count as a fresh press in the menu that now has focus.
func hold_current(actions: Array[StringName], delay: float) -> void:
	_held = _find_held(actions)
	_time_to_next = delay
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
