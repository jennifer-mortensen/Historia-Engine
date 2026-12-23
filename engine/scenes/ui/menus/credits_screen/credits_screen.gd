extends Control
## The credits. A placeholder for now. Open it with Screens.open.

#region Engine Callbacks
func _ready() -> void:
	MenuStack.push(self)
	UiSounds.play(UiSoundBank.WINDOW_OPEN, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)
#endregion

#region Public Functions
## Called by MenuStack while this screen has focus. A closes it too.
func menu_confirm() -> void:
	menu_cancel()


## Called by MenuStack while this screen has focus.
func menu_cancel() -> void:
	UiSounds.play(UiSoundBank.WINDOW_CLOSE, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)
	queue_free()
#endregion
