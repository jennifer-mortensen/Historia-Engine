extends Control
## The settings screen: a row of sections, and the open section's list of settings
## below. Up from the first setting reaches the sections. Changes show at once, but
## are only kept if the player saves them when asked on the way out. The Previous Tab and
## Next Tab buttons change section from anywhere.
## To add a section, add a ChoiceList to Lists and its name to Tabs, in the same order.

#region Constants
const SAVE_QUESTION: String = "Save your changes?"
#endregion

#region Variables
var _lists: Array[ChoiceList] = []
## True while the player is choosing a section, rather than a setting.
var _on_tabs: bool = true
## True after a left or right move that shouldn't repeat while the direction is held, so
## sections and most values change once per press.
var _sideways_is_done: bool = false
#endregion

#region Engine Callbacks
func _ready() -> void:
	for child in %Lists.get_children():
		var list: ChoiceList = child as ChoiceList
		list.host = self
		list.mouse_used.connect(_set_on_tabs.bind(false))
		_lists.append(list)
	if _lists.size() != %Tabs.sections.size():
		push_error("SettingsScreen: Tabs needs one name for each list in Lists.")
	%Tabs.section_clicked.connect(_on_section_clicked)
	_open_section(0)
	_set_on_tabs(true)
	MenuStack.push(self)
	UiSounds.play(UiSounds.WINDOW_OPEN)
#endregion

#region Public Functions
## Called by MenuStack while this screen has focus.
func menu_navigate(direction: Vector2i) -> void: 
	_sideways_is_done = direction.x != 0 and (_on_tabs or not _list().repeats_sideways())
	if _on_tabs:
		if direction.x != 0:
			menu_change_tab(direction.x)
		elif direction.y > 0:
			_set_on_tabs(false)
			if not _on_tabs:  # An empty list can't be entered.
				UiSounds.play(UiSounds.MOVE)
	elif direction.y < 0 and _list().is_at_start():
		_set_on_tabs(true)
		UiSounds.play(UiSounds.MOVE)
	else:
		_list().menu_navigate(direction)


## Called by MenuStack.
func menu_is_busy() -> bool:
	return _sideways_is_done or _list().menu_is_busy()


## Called by MenuStack while this screen has focus.
func menu_confirm() -> void:
	if _on_tabs:
		_set_on_tabs(false)
		if not _on_tabs:  # An empty list can't be entered.
			UiSounds.play(UiSounds.SELECT)
	else:
		_list().menu_confirm()


## Called by MenuStack while this screen has focus.
func menu_cancel() -> void:
	if Settings.has_unsaved_changes():
		match await ConfirmPrompt.ask(self, SAVE_QUESTION, ConfirmPrompt.Answer.YES):
			ConfirmPrompt.Answer.YES:
				Settings.save()
			ConfirmPrompt.Answer.NO:
				Settings.revert()
			ConfirmPrompt.Answer.CANCELLED:
				return
	UiSounds.play(UiSounds.WINDOW_CLOSE)
	queue_free()

## Called by MenuStack while this screen has focus. The player stays in the list if they
## were in one.
func menu_change_tab(direction: int) -> void:
	_open_section(posmod(%Tabs.current + direction, _lists.size()))
	UiSounds.play(UiSounds.TAB)
	_set_on_tabs(_on_tabs)
#endregion

#region Private Functions
## The open section's list.
func _list() -> ChoiceList:
	return _lists[%Tabs.current]


func _open_section(index: int) -> void:
	%Tabs.current = index
	for i in _lists.size():
		_lists[i].visible = i == index


## Moves the player to the sections (true) or into the open list (false). An empty list
## can't be entered.
func _set_on_tabs(on_tabs: bool) -> void:
	_on_tabs = on_tabs or _list().selected_option() == null
	%Tabs.active = _on_tabs
	for list in _lists:
		list.active = not _on_tabs
#endregion

#region Signal Handlers
func _on_section_clicked(index: int) -> void:
	if not MenuStack.has_focus(self):
		return
	if index != %Tabs.current:
		UiSounds.play(UiSounds.TAB)
	_open_section(index)
	_set_on_tabs(true)
#endregion
