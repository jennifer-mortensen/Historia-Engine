@tool
class_name BindOption
extends ChoiceOption
## A menu option for one of the player's actions, such as Confirm. It shows the action's key or
## its controller button, for whatever Controllers says to show, and is hidden if the player
## can't change that one. Choosing it waits for a new key or button. InputBindings says which
## settings hold them.

#region Exports
## The action this is for. It has to be one of those in InputBindings.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var action: StringName = &""
#endregion

#region Variables
## The picture of the key or button, or null to show its name.
var icon: Texture2D = null:
	set(value):
		if icon == value:
			return
		icon = value
		changed.emit()
## Whether that key or button is down.
var is_held: bool = false:
	set(value):
		if is_held == value:
			return
		is_held = value
		changed.emit()
## Whether this shows the action's controller button, rather than its key.
var _for_controller: bool = false
## The setting the player was asked about resetting. They may answer on another device, which can
## change what this shows.
var _setting_to_reset: StringName = &""
#endregion

#region Engine Callbacks
func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	if get_settings().is_empty():
		push_error("BindOption: %s is for '%s', which isn't an action in InputBindings." % [get_path(), action])
	Settings.changed.connect(_on_setting_changed)
	InputDevice.changed.connect(_show_binding)
	_show_binding()


func _process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		is_held = icon != null and InputBindings.is_held(_shown_setting())


func _validate_property(property: Dictionary) -> void:
	if property.name in ["choices", "current", "control_type", "starts_empty"]:
		property.usage = PROPERTY_USAGE_NONE  # There's only the keybind to show.
#endregion

#region Public Functions
func control() -> ChoiceControl:
	if _control == null:
		_control = BindControl.new()
	return _control


## Both devices' settings, so resetting the whole section resets both.
func get_settings() -> Array[StringName]:
	var found: Array[StringName] = []
	for settings: Dictionary in [InputBindings.key_settings(), InputBindings.button_settings()]:
		if settings.has(action):
			found.append(settings[action])
	return found


func ask_to_reset() -> void:
	_setting_to_reset = _shown_setting()
	await super()


func choose() -> void:
	if disabled:
		return
	super()
	var setting: StringName = _shown_setting()
	var code: int = await BindPrompt.ask(self, get_text(), setting, _for_controller)
	if code != BindPrompt.NONE:
		UiSounds.play(UiSoundBank.TICK)
		InputBindings.bind(setting, code)
#endregion

#region Private Functions
## Only for the device that's showing, because that's the keybind the player sees.
func _reset() -> void:
	InputBindings.reset(_setting_to_reset)


## The setting that holds the key or button this is showing, or &"" if the player can't change
## the action on that device.
func _shown_setting() -> StringName:
	var settings: Dictionary[StringName, StringName] = \
		InputBindings.button_settings() if _for_controller else InputBindings.key_settings()
	return settings.get(action, &"")


func _show_binding() -> void:
	_for_controller = Controllers.shown() != null
	var setting: StringName = _shown_setting()
	hidden = setting.is_empty()
	if hidden:
		icon = null  # Or it would keep watching a button it no longer has.
		return
	var code: int = InputBindings.code_of(setting)
	if not InputIcons.are_on():
		icon = null
	else:
		icon = InputIcons.icon_of_button(code) if _for_controller else InputIcons.icon_of_key(code)
	ready_choices = [InputLabels.name_of_button(code) if _for_controller else InputLabels.name_of_key(code)]
#endregion

#region Signal Handlers
func _on_setting_changed(_setting: StringName) -> void:
	_show_binding()  # Other settings change it too, such as Controller.
#endregion
