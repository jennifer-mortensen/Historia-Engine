extends Control
## The settings menu. A placeholder for now.

#region Engine Callbacks
func _ready() -> void:
	MenuStack.push(self)
#endregion

#region Public Functions
## Called by MenuStack while this screen has focus. A closes it too.
func menu_confirm() -> void:
	queue_free()


## Called by MenuStack while this screen has focus.
func menu_cancel() -> void:
	queue_free()
#endregion
