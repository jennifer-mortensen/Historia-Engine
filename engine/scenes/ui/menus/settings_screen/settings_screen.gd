class_name SettingsScreen
extends Control
## The settings screen: a row of sections, and the open section's list of settings
## below. Changes show at once, but are only kept if the player saves them when asked on
## the way out. To add a section, add a ChoiceList to Lists and give it a Section Name:
## the tabs are made from the lists, in order. One HelpBox, at the bottom, explains the
## open list.
## The tabs and the open list are widgets; MenuStack holds whichever has focus, and this
## screen moves focus between them. Down or A on the tabs goes into the list; up past
## the list's top, or B, comes back to the tabs. B on the tabs leaves. The Previous Tab
## and Next Tab buttons change section from either. Reset asks to put things back to their
## defaults: the whole open section on the tabs, or only the selected row in the list. A
## section with Can Reset Section off, because its presets already do that, only resets rows.
## Video Adjust fades the open list away to show the game inside its frame, with the picture
## controls in a window below. The tabs and the frame stay, so it's clearly still this screen.
## The world is paused (Pause.Reason.SETTINGS) while this is open, except in Video Adjust.

#region Constants
## How long the list takes to fade into the game, or back, in seconds.
const FADE_SECONDS: float = 0.25
#endregion

#region Exports
## Asked on the way out, if anything changed.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var save_question: StringName = &""
## Asked before resetting the open section. {section} is the section's name.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var reset_question: StringName = &""
## Help on the tabs.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var tabs_help: StringName = &""
## Added below it in a section that can be reset. {key} is the key, and {button} the controller
## button.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var reset_help: StringName = &""
#endregion

#region Variables
## Whether Video Adjust shows what's behind this screen. Whatever opens this turns it off
## when that isn't the game, such as on the title screen. The TV's display still shows, on black.
var shows_game: bool = true:
	set(value):
		shows_game = value
		%Backdrop.shows_game = value
var _lists: Array[ChoiceList] = []
## The fade between the list and the game, or null before the first one.
var _fade: Tween = null
## Held because the sound display still reports while this screen is leaving the tree, when
## it can no longer be looked up by name.
@onready var _help_box: HelpBox = %HelpBox
#endregion

#region Engine Callbacks
func _ready() -> void:
	for child in %Lists.get_children():
		var list: ChoiceList = child as ChoiceList
		list.exited_top.connect(_on_list_left)
		list.cancelled.connect(_on_list_left)
		list.focus_requested.connect(_enter_list)
		_lists.append(list)
	var names: PackedStringArray = []
	for list in _lists:
		names.append(list.get_section_name())
	%Tabs.sections = names
	%Device.device_changed.connect(_show_device)
	%VideoAdjustOption.chosen.connect(_on_video_adjust_chosen)
	%VideoAdjust.closed.connect(_on_video_adjust_closed)
	%VideoAdjust.modulate.a = 0.0
	# Picking a TV can change the screen's shape while the game shows.
	%SafeArea.item_rect_changed.connect(_move_window)
	_show_device(%Device.device())
	%SoundDisplay.showing_changed.connect(_on_sound_display_showing_changed)
	%Tabs.section_changed.connect(_on_section_changed)
	%Tabs.entered.connect(_on_tabs_entered)
	%Tabs.cancelled.connect(_on_tabs_cancelled)
	%Tabs.focus_requested.connect(_focus.bind(%Tabs))
	_show_section(%Tabs.current)
	Settings.changed.connect(_on_setting_changed)
	Pause.request(Pause.Reason.SETTINGS)
	MenuStack.push(%Tabs)
	UiSounds.play(UiSoundBank.WINDOW_OPEN, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)


## However this closes, even by the scene changing under it, the world carries on.
func _exit_tree() -> void:
	Pause.release(Pause.Reason.SETTINGS)


## Previous Tab, Next Tab and Reset. MenuStack leaves them for windows, because they
## mean something to this screen, not to the widget with focus.
func _unhandled_input(event: InputEvent) -> void:
	if not _has_focus():
		return
	var direction: int = 0
	if event.is_action_pressed(InputActions.PREVIOUS_TAB):
		direction = -1
	elif event.is_action_pressed(InputActions.NEXT_TAB):
		direction = 1
	elif event.is_action_pressed(InputActions.RESET):
		get_viewport().set_input_as_handled()
		if MenuStack.has_focus(%Tabs):
			if _list().can_reset_section:
				_ask_to_reset()
		else:
			_list().selected_option().ask_to_reset()
		return
	else:
		return
	get_viewport().set_input_as_handled()
	var was_in_list: bool = MenuStack.has_focus(_list())
	%Tabs.change_section(direction)
	# The player stays in the list if they were in one, unless the new one is empty.
	if was_in_list and not _enter_list():
		_focus(%Tabs)
#endregion

#region Private Functions
## Tells every option that cares which device's keybinds are showing. Each decides what that
## means for itself, such as hiding or locking.
func _show_device(device: KeybindDeviceOption.Device) -> void:
	for list in _lists:
		for option in list.get_children():
			if option.has_method(&"show_for_device"):
				option.show_for_device(device)


## The open section's list.
func _list() -> ChoiceList:
	return _lists[%Tabs.current]


## True while the tabs or the open list has focus, rather than a prompt over them.
func _has_focus() -> bool:
	return MenuStack.has_focus(%Tabs) or MenuStack.has_focus(_list())


## Gives focus to one of this screen's widgets, in place of whichever of them had it.
## Does nothing while something else, such as a prompt, has focus.
func _focus(widget: Control) -> void:
	var top: Node = MenuStack.top()
	if top == %Tabs or top in _lists:
		MenuStack.swap(top, widget)


## Moves focus into the open list. An empty list can't be entered: returns false then.
func _enter_list() -> bool:
	if _list().selected_option() == null:
		return false
	_focus(_list())
	return true


## Asks to put every setting in the open section back to its default. Like any other change,
## it isn't saved until the player leaves.
func _ask_to_reset() -> void:
	var list: ChoiceList = _list()
	var answer: ConfirmPrompt.Answer = await ConfirmPrompt.ask(self,
		GameText.line(reset_question, {"section": list.get_section_name()}))
	if answer == ConfirmPrompt.Answer.YES:
		Settings.reset(_settings_in(list))


## Every setting a section changes, hidden rows included. Video's include Video Adjust's.
func _settings_in(list: ChoiceList) -> Array[StringName]:
	var found: Array[StringName] = []
	for child in list.get_children():
		found.append_array((child as MenuOption).get_settings())
	if %VideoAdjustOption.get_parent() == list:
		found.append_array(%VideoAdjust.get_settings())
	return found


func _show_section(index: int) -> void:
	for i in _lists.size():
		_lists[i].visible = i == index
	_show_tabs_help()
	%HelpBox.follow(_lists[index])


## Explains the buttons that work on the tabs, by the names of what they're bound to.
func _show_tabs_help() -> void:
	var help: PackedStringArray = [GameText.line(tabs_help)]
	if _list().can_reset_section:
		var button: JoyButton = Settings.get_value(Settings.BIND_BUTTON_MENU)
		help.append(GameText.line(reset_help, {
			"key": InputLabels.get_key_name(InputActions.RESET),
			"button": InputLabels.name_of_button(button),
		}))
	%HelpBox.ready_idle_text = "\n".join(help).strip_edges()  # Either may be blank.


## Fades the open list and the help box away. The game is behind them, inside a frame just
## like the list's, so the frame seems to stay.
func _fade_to_game() -> void:
	_place_window()
	_start_fade(0.0)
	_fade.chain().tween_callback(%VideoAdjust.start_showing_overlay)


func _fade_to_list() -> void:
	_start_fade(1.0)
	_fade.chain().tween_callback(_close_window)


## Fades the list and the help box to an opacity, and Video Adjust to the opposite.
func _start_fade(list_opacity: float) -> void:
	if _fade != null:
		_fade.kill()
	_fade = create_tween().set_parallel()
	_fade.tween_property(%Lists, ^"modulate:a", list_opacity, FADE_SECONDS)
	_fade.tween_property(%HelpBox, ^"modulate:a", list_opacity, FADE_SECONDS)
	_fade.tween_property(%VideoAdjust, ^"modulate:a", 1.0 - list_opacity, FADE_SECONDS)


func _close_window() -> void:
	%Backdrop.window = Rect2()
	%VideoAdjust.hide()


func _move_window() -> void:
	if %Backdrop.window.has_area():
		_place_window()


## Puts the game's window where the open list's frame is.
func _place_window() -> void:
	%Backdrop.window = _list_area()
	%VideoAdjust.game_area = _list_area()


## Where the open list's frame is on this screen.
func _list_area() -> Rect2:
	return Rect2(%SafeArea.position + %Lists.position, %Lists.size)
#endregion

#region Signal Handlers
func _on_section_changed(index: int) -> void:
	_show_section(index)


## The TV's display takes the help box's place, so it never covers the row being changed.
func _on_sound_display_showing_changed(showing: bool) -> void:
	_help_box.visible = not showing


## Rebinding Menu, or changing Prompt Type, changes what Reset's button is called.
func _on_setting_changed(setting: StringName) -> void:
	if setting in [Settings.BIND_BUTTON_MENU, Settings.PROMPT_TYPE]:
		_show_tabs_help()


func _on_tabs_entered(by_confirm: bool) -> void:
	if _enter_list():
		UiSounds.play(UiSoundBank.SELECT if by_confirm else UiSoundBank.MOVE)


## The world runs meanwhile, so the player sees the picture in motion. They can't act in it,
## because MenuStack uses up the input.
func _on_video_adjust_chosen() -> void:
	%VideoAdjust.open()
	_fade_to_game()
	Pause.release(Pause.Reason.SETTINGS)


func _on_video_adjust_closed() -> void:
	_fade_to_list()
	Pause.request(Pause.Reason.SETTINGS)


## Up past the top of the list, or B in it: back to the tabs.
func _on_list_left() -> void:
	_focus(%Tabs)
	UiSounds.play(UiSoundBank.MOVE)


## B on the tabs: asks about unsaved changes, then leaves.
func _on_tabs_cancelled() -> void:
	if Settings.has_unsaved_changes():
		match await ConfirmPrompt.ask(self, GameText.line(save_question), ConfirmPrompt.Answer.YES):
			ConfirmPrompt.Answer.YES:
				Settings.save()
			ConfirmPrompt.Answer.NO:
				Settings.revert()
			ConfirmPrompt.Answer.CANCELLED:
				return
	UiSounds.play(UiSoundBank.WINDOW_CLOSE, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)
	queue_free()
#endregion
