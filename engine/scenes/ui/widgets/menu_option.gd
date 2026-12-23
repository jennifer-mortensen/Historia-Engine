@tool
class_name MenuOption
extends Node
## One choice in a menu. Add it as a child of a menu, such as CarouselMenu, which
## draws it. Its event scripts decide when it can be chosen and what it does.

#region Signals
## The text or disabled state changed, so the menu should redraw.
signal changed
## The player chose this option.
signal chosen
#endregion

#region Exports
## The text shown in the menu.
@export var text: String = "":
	set(value):
		if text == value:
			return
		text = value
		changed.emit()
## Disabled options are greyed out and can't be chosen.
@export var disabled: bool = false:
	set(value):
		if disabled == value:
			return
		disabled = value
		changed.emit()
## Whether the selection snaps past this while it's disabled, whatever the menu does with
## other disabled options.
@export var skip_when_disabled: bool = false
## Hidden options aren't in the menu at all, until they're shown again.
@export var hidden: bool = false:
	set(value):
		if hidden == value:
			return
		hidden = value
		changed.emit()
## Explains the option. A HelpBox attached to the menu shows it.
@export_multiline var help_text: String = "":
	set(value):
		if help_text == value:
			return
		help_text = value
		changed.emit()
## Shown in place of the help text while this is disabled, such as how to enable it. Leave
## empty to keep the usual help text.
@export_multiline var disabled_help: String = "":
	set(value):
		if disabled_help == value:
			return
		disabled_help = value
		changed.emit()
## Played when the player chooses this option, such as Cancel for a No. Leave empty for
## no sound.
@export var chosen_sound: AudioStream = UiSoundBank.SELECT

@export_group("Event Scripts")
## Its main() returns true if the option can be chosen. Asked when the menu opens,
## and each time it gets focus back. It has to answer at once, so it can't await.
@export var enabled_when: Script
## Runs when the player chooses this option.
@export var on_chosen: Script
#endregion

#region Engine Callbacks
func _ready() -> void:
	if Engine.is_editor_hint():
		return
	refresh_disabled()
#endregion

#region Public Functions
## Called by the menu when the player confirms this option.
func choose() -> void:
	if disabled:
		return
	_play_chosen_sound()
	chosen.emit()
	Scripting.execute(self, on_chosen)


## The help text to show right now.
func get_help_text() -> String:
	return disabled_help if disabled and not disabled_help.is_empty() else help_text


## Asks enabled_when again whether this can be chosen. Called by the menu when it gets
## focus.
func refresh_disabled() -> void:
	if enabled_when != null:
		disabled = not enabled_when.main(self)
#endregion

#region Private Functions
func _play_chosen_sound() -> void:
	if chosen_sound != null:
		UiSounds.play(chosen_sound)
#endregion
