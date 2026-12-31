@tool
class_name BindControl
extends CycleControl
## Shows a BindOption's key or button: a picture of it, or its name if there's no picture or the
## player prefers names.

#region Public Functions
func width(canvas: Control, option: ChoiceOption) -> int:
	var icon: Texture2D = (option as BindOption).icon
	return super(canvas, option) if icon == null else InputIcons.width_of(icon)


func draw(row: Control, option: ChoiceOption, right: int, variation: StringName) -> void:
	var bind_option: BindOption = option as BindOption
	if bind_option.icon == null:
		super(row, option, right, variation)
		return
	var place: Vector2 = Vector2(right - InputIcons.width_of(bind_option.icon),
		roundf((row.size.y - InputIcons.HEIGHT) / 2.0))
	InputIcons.draw(row, bind_option.icon, place, bind_option.is_held)
#endregion
