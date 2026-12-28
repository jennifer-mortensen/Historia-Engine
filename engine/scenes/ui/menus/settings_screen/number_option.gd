@tool
class_name NumberOption
extends SettingOption
## A row that picks one of a setting's own list of numbers: see Settings.NUMBER_CHOICES.

#region Exports
## What the choice for Settings.UNLIMITED is called.
@export_custom(PROPERTY_HINT_NONE, GameText.BOX) var unlimited_text: StringName = &"number_unlimited"
#endregion

#region Engine Callbacks
func _ready() -> void:
	var numbers: Array = SETTINGS.NUMBER_CHOICES.get(setting, [])
	var names: PackedStringArray = []
	for number: int in numbers:
		names.append(GameText.line(unlimited_text) if number == SETTINGS.UNLIMITED else str(number))
	ready_choices = names
	values = numbers
	super()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "values"]:
		property.usage = PROPERTY_USAGE_NONE  # They come from Settings.
#endregion
