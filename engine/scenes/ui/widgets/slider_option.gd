@tool
class_name SliderOption
extends SettingOption
## A setting shown as a slider numbered from 0. Its steps are every whole number in the
## setting's range (see Settings.RANGES), so changing the range there changes the slider too.
## A setting whose steps aren't whole numbers, or aren't even, lists them in Values instead:
## turn on Use Custom Values.

#region Exports
## Whether to list the steps in Values, in the order the slider shows them, instead of using
## the setting's range.
@export var use_custom_values: bool = false:
	set(value):
		use_custom_values = value
		notify_property_list_changed()
		_show_setting()
## Whether the slider starts at the range's highest number, for a setting where a lower number
## means more, such as a speed where 0 is the fastest.
@export var reversed: bool = false:
	set(value):
		reversed = value
		_show_setting()
#endregion

#region Engine Callbacks
func _ready() -> void:
	control_type = ControlType.SLIDER
	super()
	if not Engine.is_editor_hint():
		_check_steps()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name in ["choices", "control_type", "starts_empty"]:
		property.usage = PROPERTY_USAGE_NONE  # Always the same, or worked out from the steps.
	elif property.name == "values" and not use_custom_values:
		property.usage = PROPERTY_USAGE_NONE  # They come from Settings.
	elif property.name == "reversed" and use_custom_values:
		property.usage = PROPERTY_USAGE_NONE  # The list is already in order.
#endregion

#region Private Functions
func _show_setting() -> void:
	# Before then, the scene is still filling in the properties this depends on.
	if is_node_ready():
		if not use_custom_values:
			var steps: Array = _steps_in_range()
			if values != steps:
				values = steps  # Which calls this again.
				return
		var numbers: PackedStringArray = []
		for step in values.size():
			numbers.append(str(step))
		ready_choices = numbers
	super()


## Every whole number in the setting's range, in the order the slider shows them. Empty if
## the setting has no range, or isn't a whole number.
func _steps_in_range() -> Array:
	if not SETTINGS.RANGES.has(setting) or not SETTINGS.DEFAULTS[setting] is int:
		return []
	var limits: Vector2 = SETTINGS.RANGES[setting]
	var steps: Array = range(int(limits.x), int(limits.y) + 1)
	if reversed:
		steps.reverse()
	return steps


## Reports mistakes in how this row is set up, which would otherwise only show up as a slider
## that's stuck, shows the wrong step, or picks values that are lost at the next launch.
func _check_steps() -> void:
	if not SETTINGS.DEFAULTS.has(setting):
		return  # SettingOption reports that.
	if values.size() < 2:
		push_error("SliderOption: %s needs at least two steps. %s" % [get_path(),
			"Add them to Values." if use_custom_values
			else "'%s' has no range of whole numbers in Settings.RANGES, so turn on Use Custom Values." % setting])
		return
	var default: Variant = SETTINGS.DEFAULTS[setting]
	for value: Variant in values:
		if typeof(value) != typeof(default) or not Settings.is_valid(setting, value):
			push_error("SliderOption: %s has the step %s, which '%s' doesn't allow." % [get_path(), value, setting])
			return
	if not values.any(func(value: Variant) -> bool: return is_equal_approx(value, default)):
		push_error("SliderOption: %s has no step for the default of '%s', %s." % [get_path(), setting, default])
#endregion
