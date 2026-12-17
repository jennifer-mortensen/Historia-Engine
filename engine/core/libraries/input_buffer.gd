class_name InputBuffer
extends RefCounted
## Input buffer class, which tracks current input but returns the most
## recent.

#region Variables
var buffer: Array[StringName] = []
#endregion

#region Public Functions
## Adds the given action to the input buffer.
func add(action: StringName) -> void:
	if not buffer.has(action):
		buffer.append(action)

## Clears the input buffer.
func clear() -> void:
	buffer.clear()

## Returns the most recent action input into the buffer.
func get_input_action() -> StringName:
	if buffer.size() > 0:
		return buffer.back()
	return &""

## Removes the given action from the input buffer.
func remove(action: StringName) -> void:
	buffer.erase(action)

## Updates the current input state of all actions included within the given
## array.
func update(event: InputEvent, actions: Array[StringName]) -> void:
	for a in actions:
		if event.is_action_pressed(a):
			add(a)
		elif event.is_action_released(a):
			remove(a)
#endregion
