@tool
class_name SettingOption
extends ChoiceOption
## A ChoiceOption that shows and changes one of the player's settings. It stays in
## step with Settings, whatever changes it. Its enabled_when script is asked again
## each time any setting changes.

#region Constants
## The Settings script, for its constants. The autoload itself isn't there in the editor.
const SETTINGS: Script = preload("res://engine/services/settings/settings.gd")
#endregion

#region Exports
## Which setting this is.
@export var setting: StringName = &"":
	set(value):
		setting = value
		update_configuration_warnings()
		_show_setting()
## The value each choice stands for, in the same order. Leave empty for on/off
## settings (off first) and enums, which go by the order of the choices.
@export var values: Array = []:
	set(value):
		values = value
		_show_setting()

@export_group("Confirmation")
## The choice that asks the player to confirm first, counted from 0. -1 for none.
@export var confirm_choice: int = -1
## What it asks.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var confirm_question: StringName = &""
#endregion

#region Engine Callbacks
func _ready() -> void:
	if not Engine.is_editor_hint() and not SETTINGS.DEFAULTS.has(setting):
		push_error("SettingOption: %s shows '%s', which isn't a setting. Was it renamed?" % [get_path(), setting])
	super()
	_show_setting()
	if not Engine.is_editor_hint():
		Settings.changed.connect(_on_setting_changed)


## Marks the row in the Scene dock if its setting is gone, such as after being renamed. An empty
## one is fine there: that's a blueprint, for each menu to fill in.
func _get_configuration_warnings() -> PackedStringArray:
	if setting.is_empty() or SETTINGS.DEFAULTS.has(setting):
		return []
	return ["'%s' isn't a setting. If it was renamed, pick its new name in Setting." % setting]


func _validate_property(property: Dictionary) -> void:
	if property.name == "setting":
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(PackedStringArray(SETTINGS.DEFAULTS.keys()))
	elif property.name == "current":
		property.usage = PROPERTY_USAGE_NONE  # It comes from the setting.
#endregion

#region Public Functions
func get_settings() -> Array[StringName]:
	return [setting]
#endregion

#region Private Functions
func _pick(index: int) -> void:
	if _asks_first(index):
		var answer: ConfirmPrompt.Answer = await ConfirmPrompt.ask(self,
			GameText.line(confirm_question), ConfirmPrompt.Answer.NO)
		if answer != ConfirmPrompt.Answer.YES:
			return
	super(index)
	_store(_value_of(index))


## True if the player must confirm before this choice is picked.
func _asks_first(index: int) -> bool:
	return index == confirm_choice


## A volume's sound comes out of the bus it controls, so the player hears the new volume.
func _change_sound_bus() -> StringName:
	var bus: StringName = AudioBuses.bus_for_volume(setting)
	return super() if bus.is_empty() else bus


## Shows the setting's current value. In the editor, that's its default.
func _show_setting() -> void:
	if not SETTINGS.DEFAULTS.has(setting):
		return
	if Engine.is_editor_hint() or not is_node_ready():
		current = _index_of(_default_value())
	else:
		current = _index_of(_stored_value())


## The value to show before the settings are there, such as in the editor. This and the next
## two are for options whose setting isn't simply one value.
func _default_value() -> Variant:
	return SETTINGS.DEFAULTS[setting]


## The value to show.
func _stored_value() -> Variant:
	return Settings.get_value(setting)


## Changes the setting, as the player.
func _store(value: Variant) -> void:
	Settings.set_value(setting, value)


## The value a choice stands for.
func _value_of(index: int) -> Variant:
	if not values.is_empty():
		return values[index]
	if SETTINGS.DEFAULTS[setting] is bool:
		return index == 1
	return index


## The choice that stands for a value. If values doesn't list it, this is the nearest
## number, or the first choice if it isn't a number.
func _index_of(value: Variant) -> int:
	if values.is_empty():
		return int(value)
	if not (value is int or value is float):
		return maxi(values.find(value), 0)
	var nearest: int = 0
	for index in values.size():
		if absf(values[index] - value) < absf(values[nearest] - value):
			nearest = index
	return nearest
#endregion

#region Signal Handlers
func _on_setting_changed(changed_setting: StringName) -> void:
	if changed_setting == setting:
		_show_setting()
	refresh_disabled()
#endregion
