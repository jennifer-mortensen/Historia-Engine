class_name VideoAdjust
extends Control
## The window of picture controls at the bottom of the settings screen, open while the game
## shows above it. It has its own list for MenuStack, and B closes it. The settings screen
## fades it in and out, and shows the game. Reset asks to put the selected row back to its default.

#region Signals
## The player pressed B. This has already given up focus, but still shows.
signal closed
#endregion

#region Constants
const RESET_PICTURE_QUESTION: String = "Reset the picture to its defaults?"
#endregion

#region Variables
## Where the game shows on this screen. The TV's display stays inside it, above this window.
## The settings screen sets it.
var game_area: Rect2 = Rect2():
	set(value):
		game_area = value
		_update_overlay()
## Whether a TV's display can show: not until the game has faded in, or it would be drawn
## over the menu.
var _can_show_overlay: bool = false
#endregion

#region Engine Callbacks
func _ready() -> void:
	%List.cancelled.connect(_on_list_cancelled)
	%List.selection_changed.connect(_on_selection_changed)
	%ResetPicture.chosen.connect(_on_reset_picture_chosen)
	for option in %List.get_children():
		if option is TvControlOption:
			option.choice_changed.connect(_on_tv_control_changed)
	Settings.changed.connect(_on_setting_changed)
	MenuStack.focus_changed.connect(_on_focus_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.RESET) and MenuStack.has_focus(%List):
		get_viewport().set_input_as_handled()
		%List.selected_option().ask_to_reset()
#endregion

#region Public Functions
## Shows this and gives it focus. The list always opens on its Start On row, which is past the
## rows that are also in the Video list, because the player has just come down past those.
func open() -> void:
	show()
	%List.select_start()
	MenuStack.push(%List)


## The settings this window's rows change.
func get_settings() -> Array[StringName]:
	var found: Array[StringName] = []
	for child in %List.get_children():
		found.append_array((child as MenuOption).get_settings())
	return found


## Lets the TV's display show, starting with the row the player is on. Called once the game
## has faded in.
func start_showing_overlay() -> void:
	# The player may have closed this during the fade.
	_can_show_overlay = MenuStack.has(%List)
	_update_overlay()
#endregion

#region Private Functions
## Shows the TV's display for the selected row. CRT Preset has none, so the player gets a clear
## look at each preset. It hides while a prompt is open, because it would cover the prompt.
## Only pointing at a row with the mouse does nothing.
func _update_overlay() -> void:
	if not _can_show_overlay:
		return
	if not MenuStack.has_focus(%List):
		%TvDisplay.hide_overlay()
		return
	var row: SettingOption = %List.selected_option() as SettingOption
	if row != null and row.setting == Settings.CRT_PRESET:
		%TvDisplay.hide_overlay()
		return
	var area: Rect2 = game_area
	area.end.y = minf(area.end.y, global_position.y)
	%TvDisplay.show_overlay(_selected_control(), Rect2i(area))


## The selected control's setting, TvOverlay.RESET, or empty for any other row, or a control
## this TV doesn't have.
func _selected_control() -> StringName:
	var option: MenuOption = %List.selected_option()
	if option == %ResetPicture:
		return TvOverlay.RESET
	var control: TvControlOption = option as TvControlOption
	return &"" if control == null or control.disabled else control.setting
#endregion

#region Signal Handlers
func _on_list_cancelled() -> void:
	_can_show_overlay = false
	%TvDisplay.hide_overlay()
	MenuStack.pop(%List)
	UiSounds.play(UiSoundBank.CANCEL)
	closed.emit()


func _on_reset_picture_chosen() -> void:
	if await ConfirmPrompt.ask(self, RESET_PICTURE_QUESTION) == ConfirmPrompt.Answer.YES:
		Settings.reset_picture()


func _on_selection_changed(_index: int) -> void:
	_update_overlay()


## A prompt opened over this, or closed.
func _on_focus_changed(_menu: Node) -> void:
	_update_overlay()


## The player changed one, rather than the settings changing by themselves.
func _on_tv_control_changed(_index: int) -> void:
	%TvDisplay.play_change_sound(_selected_control())


func _on_setting_changed(setting: StringName) -> void:
	if setting in Settings.PICTURE_CONTROLS or setting in [Settings.CRT_PRESET, Settings.TV_ASPECT_RATIO]:
		_update_overlay()
#endregion
