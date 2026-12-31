@tool
class_name ControllerOption
extends SettingOption
## The Controller row. Its Choices are Auto, then Mouse + Keyboard, and it adds every controller
## in Controllers after them, each with its own Help Text if it has any.

#region Engine Callbacks
func _ready() -> void:
	var names: PackedStringArray = GameText.lines(choices)
	var ids: Array[StringName] = [Controllers.AUTO, Controllers.MOUSE_AND_KEYBOARD]
	for profile in Controllers.all():
		names.append(profile.display_name)
		ids.append(profile.id)
	ready_choices = names
	values = ids
	super()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name == "values":
		property.usage = PROPERTY_USAGE_NONE  # They come from the controllers.
#endregion

#region Public Functions
func get_help_text() -> String:
	var index: int = current - choices.size()
	if index >= 0 and not Controllers.all()[index].help_text.is_empty():
		return GameText.line(Controllers.all()[index].help_text)
	return super()
#endregion
