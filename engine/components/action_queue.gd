class_name ActionQueue
extends Node
## Defines an ActionQueue, which manages actions queued to an object.

#region Variables
var actions: Array[Action] = []
var parent: Node = null
var queue_locked: bool = false
var queue_frozen: bool = false
#endregion

#region Public Functions
## Adds the given action to the action queue.
func add(action: Action, bypass_lock: bool = false) -> void:
	if parent == null:
		push_warning("Could not assign action to an action queue due to null parent.")
		return
	if queue_locked and not bypass_lock:
		return
	action.parent = parent
	action.action_complete.connect(_on_action_complete)
	actions.append(action)

## Clears all actions from the action queue. If bypass_active_check is not
## set to TRUE, then active actions will not be cleared.
func clear(bypass_lock: bool = false, bypass_active_check: bool = false) -> void:
	if queue_locked and not bypass_lock:
		return
	if bypass_active_check:
		actions.clear()
	else:
		# Builds a new array rather than erasing while looping, which would skip items.
		actions = actions.filter(func(action: Action) -> bool: return action.is_active)

## Freezes the queue so that actions will not be processed.
func freeze_queue(frozen: bool) -> void:
	queue_frozen = frozen

## Gets the action being processed if it exists.
func get_active_action() -> Action:
	if actions.is_empty():
		return null
	if actions.front().is_active:
		return actions.front()
	return null

## Returns the action at the specified position in queue. Returns null on
## error.
func get_action(queue_position: int, include_active: bool = false) -> Action:
	if actions.is_empty():
		return null
	if actions.front().is_active and not include_active:
		queue_position += 1
	if queue_position > actions.size() - 1:
		return null
	return actions[queue_position]

## Initializes the queue so that it is prepared to take actions.
func initialize(p_parent: Node) -> void:
	parent = p_parent

## Returns TRUE if the action queue is not being processed.
func is_frozen() -> bool:
	return queue_frozen

## Returns TRUE if the action queue is locked and cannot be modified.
func is_locked() -> bool:
	return queue_locked

## Locks the action queue so that it cannot be modified.
func lock_queue(locked: bool) -> void:
	queue_locked = locked

## Processes the action queue, beginning the next action after the current
## one finishes.
func process() -> void:
	if parent == null or actions.is_empty() or queue_frozen or get_active_action() != null:
		return
	actions.front().execute()
#endregion

#region Signal Handlers
## Deletes the action once it is finished.
func _on_action_complete(action: Action) -> void:
	actions.erase(action)
#endregion
