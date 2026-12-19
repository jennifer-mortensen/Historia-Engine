extends Control
## The credits. A placeholder for now.

#region Engine Callbacks
func _ready() -> void:
	MenuStack.push(self)
	UiSounds.play(UiSounds.WINDOW_OPEN)
#endregion

#region Public Functions
## Called by MenuStack while this screen has focus. A closes it too.
func menu_confirm() -> void:
	menu_cancel()


## Called by MenuStack while this screen has focus.
func menu_cancel() -> void:
	UiSounds.play(UiSounds.WINDOW_CLOSE)
	queue_free()
#endregion
