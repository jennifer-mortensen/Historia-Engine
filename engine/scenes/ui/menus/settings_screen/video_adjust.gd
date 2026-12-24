class_name VideoAdjust
extends Control
## The window of picture controls at the bottom of the settings screen, open while the game
## shows above it. It has its own list for MenuStack, and B closes it. The settings screen
## fades it in and out, and shows the game.

#region Signals
## The player pressed B. This has already given up focus, but still shows.
signal closed
#endregion

#region Variables
## Whether a TV's bar can show: not until the game has faded in, or it would be drawn over
## the menu.
var _can_show_bar: bool = false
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


## Lets the TV's bar show, starting with the control the player is on. Called once the game
## has faded in.
func start_showing_bar() -> void:
	_can_show_bar = true
	_show_selected_bar()
#endregion

#region Private Functions
## Shows the bar of the selected control, or takes it away on any other row. Only pointing at
## a row with the mouse does nothing.
func _show_selected_bar() -> void:
	var control: TvControlOption = %List.selected_option() as TvControlOption
	if control == null:
		%TvDisplay.hide_bar()
	else:
		_show_bar(control)


## A TV's bar goes just above this window. Other presets have none: see TvDisplay.
func _show_bar(control: TvControlOption) -> void:
	if _can_show_bar:
		%TvDisplay.show_bar(control.setting, control.text, control.current, int(global_position.y))
#endregion

#region Signal Handlers
func _on_list_cancelled() -> void:
	_can_show_bar = false
	%TvDisplay.hide_bar()
	MenuStack.pop(%List)
	UiSounds.play(UiSoundBank.CANCEL)
	closed.emit()


func _on_reset_picture_chosen() -> void:
	Settings.reset_tv_controls()


func _on_selection_changed(_index: int) -> void:
	_show_selected_bar()


func _on_tv_control_changed(_value: int, option: TvControlOption) -> void:
	_show_bar(option)
#endregion
