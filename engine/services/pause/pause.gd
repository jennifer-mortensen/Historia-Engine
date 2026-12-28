extends Node
## Whether the world is paused, and why. This is the only place that sets
## get_tree().paused: anything that wants the world to stop asks with request(reason),
## and lets go with release(reason). The world stays paused while any reason is held,
## so two things pausing at once never unpause each other.
## Reasons are a set, not a count: requesting the same reason twice is the same ascc
## once, and one release clears it.

#region Signals
## The world paused (true) or carried on (false).
signal changed(paused: bool)
#endregion

#region Enums
## Why the world is paused. DIALOGUE and DEBUG are for later: nothing uses them yet.
enum Reason { DIALOGUE, MENU, SETTINGS, CUTSCENE, DEBUG }
#endregion

#region Variables
## The reasons held right now. Only the keys matter.
var _reasons: Dictionary[Reason, bool] = {}
#endregion

#region Public Functions
## Pauses the world for a reason, until release is called with the same reason.
func request(reason: Reason) -> void:
	_reasons[reason] = true
	_apply()


## Lets go of a reason. The world carries on once no reason is left.
func release(reason: Reason) -> void:
	_reasons.erase(reason)
	_apply()


## True while the world is paused for any reason.
func is_paused() -> bool:
	return not _reasons.is_empty()


## True while this reason is held.
func is_held(reason: Reason) -> bool:
	return _reasons.has(reason)
#endregion

#region Private Functions
func _apply() -> void:
	# While the game quits, this can leave the tree before the menus that release it.
	if not is_inside_tree():
		return
	var paused: bool = is_paused()

	if get_tree().paused == paused:
		return
	get_tree().paused = paused
	changed.emit(paused)
#endregion
