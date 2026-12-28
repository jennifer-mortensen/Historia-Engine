@tool
class_name CycleControl
extends ChoiceControl
## Shows the current choice as text, against the right edge. Confirming or clicking it
## moves to the next choice, and the last one goes back to the first. Left and right
## work too.

#region Public Functions
## The width of the longest choice, so the place to click doesn't move as it changes.
func width(canvas: Control, option: ChoiceOption) -> int:
	var widest: int = 0
	for choice in option.choice_texts():
		widest = maxi(widest, MenuStyle.text_width(canvas, choice))
	return widest


func draw(row: Control, option: ChoiceOption, right: int, variation: StringName) -> void:
	var text: String = option.current_text()
	MenuStyle.draw_text(row, text, right - MenuStyle.text_width(row, text), variation)


func move(option: ChoiceOption, direction: int) -> void:
	option.cycle(direction)


func confirm(option: ChoiceOption) -> void:
	option.cycle(1)


func click(_canvas: Control, option: ChoiceOption, _x: float) -> void:
	option.choose()  # The same as confirming it.


func play_change_sound(_direction: int, bus: StringName) -> void:
	UiSounds.play(UiSoundBank.TICK, bus)


func repeats() -> bool:
	return false
#endregion
