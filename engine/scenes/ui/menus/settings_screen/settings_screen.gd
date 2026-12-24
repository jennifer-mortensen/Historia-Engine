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

#region Constants
const VIDEO_ADJUST: PackedScene = preload("res://engine/scenes/ui/menus/video_adjust/video_adjust.tscn")
#endregion

#region Exports
## Asked on the way out, if anything changed.
@export_multiline var save_question: String = ""
#endregion

#region Variables
var _lists: Array[ChoiceList] = []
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
	%VideoAdjust.chosen.connect(_on_video_adjust_chosen)
	_show_device(%Device.device())
	%Tabs.section_changed.connect(_on_section_changed)
	%Tabs.entered.connect(_on_tabs_entered)
	%Tabs.cancelled.connect(_on_tabs_cancelled)
	%Tabs.focus_requested.connect(_focus.bind(%Tabs))
	_show_section(%Tabs.current)
	MenuStack.push(%Tabs)
	UiSounds.play(UiSoundBank.WINDOW_OPEN, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)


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


## Asks whether to keep any unsaved changes, before leaving. Returns false if the player
## backs out of the question, and so stays here.
func _settle_changes() -> bool:
	if Settings.has_unsaved_changes():
		match await ConfirmPrompt.ask(self, save_question, ConfirmPrompt.Answer.YES):
			ConfirmPrompt.Answer.YES:
				Settings.save()
			ConfirmPrompt.Answer.NO:
				Settings.revert()
			ConfirmPrompt.Answer.CANCELLED:
				return false
	return true


func _show_section(index: int) -> void:
	for i in _lists.size():
		_lists[i].visible = i == index
	%HelpBox.follow(_lists[index])
#endregion

#region Signal Handlers
func _on_section_changed(index: int) -> void:
	_show_section(index)


func _on_tabs_entered(by_confirm: bool) -> void:
	if _enter_list():
		UiSounds.play(UiSoundBank.SELECT if by_confirm else UiSoundBank.MOVE)


## Video Adjust shows the game itself, so every menu closes and the world carries on.
func _on_video_adjust_chosen() -> void:
	if not await _settle_changes():
		return
	Screens.close_all(get_tree())
	Screens.open(VIDEO_ADJUST, GameView.scene)


## Up past the top of the list, or B in it: back to the tabs.
func _on_list_left() -> void:
	_focus(%Tabs)
	UiSounds.play(UiSoundBank.MOVE)


## B on the tabs: asks about unsaved changes, then leaves.
func _on_tabs_cancelled() -> void:
	if not await _settle_changes():
		return
	UiSounds.play(UiSoundBank.WINDOW_CLOSE, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)
	queue_free()
#endregion
