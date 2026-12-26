@tool
class_name ChoiceOption
extends MenuOption
## A menu option with a value, picked from a list of choices. Add it as a child of a
## ChoiceList, which draws it. Control Type decides how it looks and is changed.

#region Signals
## The player changed the choice. index is the new one.
signal choice_changed(index: int)
#endregion

#region Enums
## CYCLE shows the choice's name, and confirming moves to the next: see CycleControl.
## STEPS shows a scale, such as a volume, as a row of blocks: see StepControl.
## SLIDER shows a scale with too many steps for that, as a number and a bar: see SliderControl.
enum ControlType { CYCLE, STEPS, SLIDER }
#endregion

#region Exports
@export_group("Choices")
## The choices, as shown to the player. STEPS only shows how many there are.
@export var choices: PackedStringArray = []:
	set(value):
		if choices == value:
			return
		choices = value
		changed.emit()
## Which choice is showing, counted from 0.
@export var current: int = 0:
	set(value):
		if current == value:
			return
		current = value
		changed.emit()
@export var control_type: ControlType = ControlType.CYCLE:
	set(value):
		if control_type == value:
			return
		control_type = value
		_control = null
		changed.emit()
## For STEPS: whether the first choice shows as no blocks at all, such as a volume of 0.
@export var starts_empty: bool = false:
	set(value):
		if starts_empty == value:
			return
		starts_empty = value
		changed.emit()
## For SLIDER: whether to mark the middle, for a scale where that means no change, such as
## Balance.
@export var marks_middle: bool = false:
	set(value):
		if marks_middle == value:
			return
		marks_middle = value
		changed.emit()
## Help text for each choice, in the same order, for when they need explaining one by
## one. Leave empty to use Help Text for all of them, or leave one line empty to use Help
## Text for that choice only.
@export var choice_help: PackedStringArray = []
#endregion

#region Variables
## Made the first time it's needed: see control.
var _control: ChoiceControl = null
#endregion

#region Engine Callbacks
## Hides Chosen Sound from the Inspector: confirming is silent, see _play_chosen_sound.
func _validate_property(property: Dictionary) -> void:
	if property.name == "chosen_sound":
		property.usage = PROPERTY_USAGE_NO_EDITOR
#endregion

#region Public Functions
## The control that draws this option's value and handles the player's input.
func control() -> ChoiceControl:
	if _control == null:
		match control_type:
			ControlType.STEPS:
				_control = StepControl.new()
			ControlType.SLIDER:
				_control = SliderControl.new()
			_:
				_control = CycleControl.new()
	return _control


func choose() -> void:
	if disabled:
		return
	super()
	control().confirm(self)


## Moves to the next choice (1) or the previous one (-1), going round at the ends. Does
## nothing while disabled, or with fewer than two choices.
func cycle(direction: int) -> void:
	if choices.size() < 2:
		return
	pick(posmod(current + direction, choices.size()))


## Goes straight to a choice, as the player. Does nothing while disabled.
func pick(index: int) -> void:
	if not disabled and index != current:
		_pick(index)


## The text of the choice that's showing, or "" if there isn't one.
func current_text() -> String:
	return choices[current] if current >= 0 and current < choices.size() else ""


func get_help_text() -> String:
	var explains_disabled: bool = disabled and not disabled_help.is_empty()
	if not explains_disabled and current >= 0 and current < choice_help.size() \
			and not choice_help[current].is_empty():
		return choice_help[current]
	return super()
#endregion

#region Private Functions
## Changes the choice, as the player.
func _pick(index: int) -> void:
	_play_change_sound(signi(index - current))
	current = index
	choice_changed.emit(index)


## Plays the sound for changing the choice. direction is 1 for a later one, -1 for an earlier.
func _play_change_sound(direction: int) -> void:
	control().play_change_sound(direction, _change_sound_bus())


## The audio bus the change sound comes out of.
func _change_sound_bus() -> StringName:
	return UiSoundBank.BUS


## Confirming is silent by itself, whatever Chosen Sound says: a sound plays only if the
## choice changes.
func _play_chosen_sound() -> void:
	pass
#endregion
