extends Control
## The settings screen: a row of sections, and the open section's list of settings
## below. Changes show at once, but are only kept if the player saves them when asked on
## the way out. To add a section, add a ChoiceList to Lists and give it a Section Name:
## the tabs are made from the lists, in order. One HelpBox, at the bottom, explains the
## open list.
## The tabs and the open list are widgets; MenuStack holds whichever has focus, and this
## screen moves focus between them. Down or A on the tabs goes into the list; up past
## the list's top, or B, comes back to the tabs. B on the tabs leaves. The Previous Tab
## and Next Tab buttons change section from either.
## Video Adjust fades the open list away to show the game inside its frame, with the picture
## controls in a window below. The tabs and the frame stay, so it's clearly still this screen.
## The world is paused (Pause.Reason.SETTINGS) while this is open, except in Video Adjust.

#region Constants
## How long the list takes to fade into the game, or back, in seconds.
const FADE_SECONDS: float = 0.25
#endregion

#region Exports
## Asked on the way out, if anything changed.
@export_multiline var save_question: String = ""
#endregion

#region Variables
## Whether Video Adjust shows what's behind this screen. Whatever opens this turns it off
## when that isn't the game, such as on the title screen. The TV's bar still shows, on black.
var shows_game: bool = true:
	set(value):
		shows_game = value
		%Backdrop.shows_game = value
var _lists: Array[ChoiceList] = []
## The fade between the list and the game, or null before the first one.
var _fade: Tween = null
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
	%Tabs.section_changed.connect(_on_section_changed)
	%Tabs.entered.connect(_on_tabs_entered)
	%Tabs.cancelled.connect(_on_tabs_cancelled)
	%Tabs.focus_requested.connect(_focus.bind(%Tabs))
	_show_section(%Tabs.current)
	Pause.request(Pause.Reason.SETTINGS)
	MenuStack.push(%Tabs)
	UiSounds.play(UiSoundBank.WINDOW_OPEN, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)


## However this closes, even by the scene changing under it, the world carries on.
func _exit_tree() -> void:
	Pause.release(Pause.Reason.SETTINGS)


## Previous Tab and Next Tab. MenuStack leaves them for windows, because changing section
## means something to this screen, not to the widget with focus.
func _unhandled_input(event: InputEvent) -> void:
	if not _has_focus():
		return
	var direction: int = 0
	if event.is_action_pressed(InputActions.PREVIOUS_TAB):
		direction = -1
	elif event.is_action_pressed(InputActions.NEXT_TAB):
		direction = 1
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


func _show_section(index: int) -> void:
	for i in _lists.size():
		_lists[i].visible = i == index
	%HelpBox.follow(_lists[index])


## Fades the open list and the help box away. The game is behind them, inside a frame just
## like the list's, so the frame seems to stay.
func _fade_to_game() -> void:
	%Backdrop.window = _list_area()
	_start_fade(0.0)
	_fade.chain().tween_callback(%VideoAdjust.start_showing_bar)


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
		%Backdrop.window = _list_area()


## Where the open list's frame is on this screen.
func _list_area() -> Rect2:
	return Rect2(%SafeArea.position + %Lists.position, %Lists.size)
#endregion

#region Signal Handlers
func _on_section_changed(index: int) -> void:
	_show_section(index)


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
		match await ConfirmPrompt.ask(self, save_question, ConfirmPrompt.Answer.YES):
			ConfirmPrompt.Answer.YES:
				Settings.save()
			ConfirmPrompt.Answer.NO:
				Settings.revert()
			ConfirmPrompt.Answer.CANCELLED:
				return
	UiSounds.play(UiSoundBank.WINDOW_CLOSE, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)
	queue_free()
#endregion
