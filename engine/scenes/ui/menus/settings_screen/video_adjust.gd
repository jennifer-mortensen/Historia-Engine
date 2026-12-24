class_name VideoAdjust
extends Control
## The window of picture controls at the bottom of the settings screen, open while the game
## shows above it. It has its own list for MenuStack, and B closes it. The settings screen
## fades it in and out, and shows the game.

#region Signals
## The player pressed B. This has already given up focus, but still shows.
signal closed
#endregion

#region Engine Callbacks
func _ready() -> void:
	%List.cancelled.connect(_on_list_cancelled)
	%List.selection_changed.connect(_on_selection_changed)
	%ResetPicture.chosen.connect(_on_reset_picture_chosen)
	for option in %List.get_children():
		if option is TvControlOption:
			option.choice_changed.connect(_on_tv_control_changed.bind(option))
#endregion

#region Public Functions
## Shows this and gives it focus. It starts just past CRT Preset, because the player has just
## come down past that row in the settings.
func open() -> void:
	show()
	%List.select_at_once(%Contrast.get_index())
	MenuStack.push(%List)
#endregion

#region Signal Handlers
func _on_list_cancelled() -> void:
	%TvDisplay.hide_bar()
	MenuStack.pop(%List)
	UiSounds.play(UiSoundBank.CANCEL)
	closed.emit()


func _on_selection_changed(_index: int) -> void:
	%TvDisplay.hide_bar()


func _on_reset_picture_chosen() -> void:
	Settings.reset_tv_controls()


## A TV shows its own bar when the player changes its picture. It goes just above this.
func _on_tv_control_changed(value: int, option: TvControlOption) -> void:
	%TvDisplay.show_bar(option.setting, option.text, value, int(global_position.y))
#endregion
