extends Node
## The player's settings. Holds each one with its default, loads them when the
## game starts, and saves when one changes. Change a setting by assigning it:
## it saves at once and emits changed, so anything showing it can update.
## Code reads settings when it uses them, so changes take effect immediately.

#region Signals
## A setting changed. setting is its name, such as &"repeat_delay".
signal changed(setting: StringName)
#endregion

#region Constants
const FILE_PATH: String = "user://settings.cfg"
const SECTION_INPUT: String = "input"
#endregion

#region Variables
## How long a direction is held in a menu before it starts repeating, in seconds.
var repeat_delay: float = 0.35:
	set(value):
		repeat_delay = value
		_on_setting_changed(&"repeat_delay")
## The time between repeats once they've started, in seconds.
var repeat_interval: float = 0.1:
	set(value):
		repeat_interval = value
		_on_setting_changed(&"repeat_interval")

## True while loading, so loading doesn't save and announce each setting.
var _loading: bool = false
#endregion

#region Engine Callbacks
func _ready() -> void:
	_load()
#endregion

#region Private Functions
## Reads the settings file. Anything missing keeps its default.
func _load() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(FILE_PATH) != OK:
		return  # No file yet (first run): keep the defaults.
	_loading = true
	repeat_delay = file.get_value(SECTION_INPUT, "repeat_delay", repeat_delay)
	repeat_interval = file.get_value(SECTION_INPUT, "repeat_interval", repeat_interval)
	_loading = false

func _save() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.set_value(SECTION_INPUT, "repeat_delay", repeat_delay)
	file.set_value(SECTION_INPUT, "repeat_interval", repeat_interval)
	var error: Error = file.save(FILE_PATH)
	if error != OK:
		push_warning("Settings: couldn't save to %s (error %d)." % [FILE_PATH, error])

func _on_setting_changed(setting: StringName) -> void:
	if _loading:
		return
	_save()
	changed.emit(setting)
#endregion
