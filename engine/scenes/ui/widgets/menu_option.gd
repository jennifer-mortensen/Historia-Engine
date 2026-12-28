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
## The text shown in the menu. Use get_text to read it.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var text: StringName = &"":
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
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var help_text: StringName = &"":
	set(value):
		if help_text == value:
			return
		help_text = value
		changed.emit()
## Shown in place of the help text while this is disabled, such as how to enable it. Leave
## empty to keep the usual help text.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var disabled_help: StringName = &"":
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

#region Variables
## Finished text to show in place of Text, for an option made by a script from text that isn't
## the game's own, such as a line of dialogue.
var ready_text: String = "":
	set(value):
		if ready_text == value:
			return
		ready_text = value
		changed.emit()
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


## The text to show in the menu.
func get_text() -> String:
	return GameText.line(text) if ready_text.is_empty() else ready_text


## The help text to show right now.
func get_help_text() -> String:
	return GameText.line(disabled_help if disabled and not disabled_help.is_empty() else help_text)


## The player's settings this changes, by name, so a screen can reset them. None by default.
func get_settings() -> Array[StringName]:
	return []


## Asks the player whether to put this back to its default, and does it if they say yes. Does
## nothing while disabled, or if there's nothing to reset.
func ask_to_reset() -> void:
	if disabled or not _can_reset():
		return
	var question: String = GameText.line(&"reset_setting_question", {"setting": get_text()})
	if await ConfirmPrompt.ask(self, question) == ConfirmPrompt.Answer.YES:
		_reset()


## Asks enabled_when again whether this can be chosen. Called by the menu when it gets
## focus.
func refresh_disabled() -> void:
	if enabled_when != null:
		disabled = not enabled_when.main(self)
#endregion

#region Private Functions
## Whether this has a default to go back to.
func _can_reset() -> bool:
	return not get_settings().is_empty()


## Puts this back to its default, once the player has agreed. Override this along with
## get_settings, or with _can_reset if the settings belong to other options.
func _reset() -> void:
	Settings.reset(get_settings())


func _play_chosen_sound() -> void:
	if chosen_sound != null:
		UiSounds.play(chosen_sound)
#endregion
