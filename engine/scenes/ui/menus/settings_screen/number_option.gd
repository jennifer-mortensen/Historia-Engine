@tool
class_name NumberOption
extends SettingOption
## A row that picks one of a setting's own list of numbers: see Settings.NUMBER_CHOICES.

#region Exports
## What the choice for Settings.UNLIMITED is called.
@export var unlimited_text: String = "Unlimited"
#endregion

#region Engine Callbacks
func _ready() -> void:
	var numbers: Array = SETTINGS.NUMBER_CHOICES.get(setting, [])
	var names: PackedStringArray = []
	for number: int in numbers:
		names.append(unlimited_text if number == SETTINGS.UNLIMITED else str(number))
	choices = names
	values = numbers
	super()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "values"]:
		property.usage = PROPERTY_USAGE_NONE  # They come from Settings.
#endregion
