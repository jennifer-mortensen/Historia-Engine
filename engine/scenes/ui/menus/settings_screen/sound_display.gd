class_name SoundDisplay
extends Node
## Shows the TV's own display for a moment when the player changes its volume or a sound
## control in the list. It's drawn over Display Area, and says when it's showing so that the
## screen can clear that space. CRT presets that show nothing for sound never show.

#region Signals
## The display appeared or went away. May repeat the same value.
signal showing_changed(showing: bool)
#endregion

#region Constants
## How long the display stays after the last change, in seconds.
const SHOW_SECONDS: float = 2.0
#endregion

#region Exports
## The list with the sound controls.
@export var list: ScrollList
## The space on screen the display takes.
@export var display_area: Control
#endregion

#region Engine Callbacks
func _ready() -> void:
	%Timer.wait_time = SHOW_SECONDS
	%Timer.timeout.connect(_hide_display)
	for child in list.get_children():
		var option: SettingOption = child as SettingOption
		if option != null and (option is TvControlOption or option.setting == Settings.MASTER_VOLUME):
			option.choice_changed.connect(_on_sound_changed.bind(option.setting))
	list.selection_changed.connect(_on_selection_changed)
	MenuStack.focus_changed.connect(_on_focus_changed)
#endregion

#region Private Functions
func _hide_display() -> void:
	%Timer.stop()
	if %TvDisplay.is_showing():
		%TvDisplay.hide_overlay()
	showing_changed.emit(false)
#endregion

#region Signal Handlers
func _on_sound_changed(_index: int, setting: StringName) -> void:
	%TvDisplay.show_overlay(setting, Rect2i(display_area.get_global_rect()))
	if not %TvDisplay.is_showing():
		return
	%TvDisplay.play_change_sound(setting)
	showing_changed.emit(true)
	%Timer.start()


func _on_selection_changed(_index: int) -> void:
	_hide_display()


## The player left the list, such as for the tabs.
func _on_focus_changed(_menu: Node) -> void:
	if not MenuStack.has_focus(list):
		_hide_display()
#endregion
