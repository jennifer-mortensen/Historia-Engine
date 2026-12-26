class_name AudioMixer
extends Node
## Applies the audio settings to the audio buses: volumes, effects, ambient sounds and
## silence in the background. Settings adds one when the game starts. Which setting controls which bus is in
## AudioBuses.

#region Variables
## True while another window has focus.
var _in_background: bool = false
#endregion

#region Engine Callbacks
func _ready() -> void:
	Settings.changed.connect(_on_setting_changed)
	_apply_volumes()
	_apply_processing()
	_apply_ambient_sounds()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_in_background = what == NOTIFICATION_APPLICATION_FOCUS_OUT
		_apply_background_mute()
#endregion

#region Private Functions
func _apply_volumes() -> void:
	for bus in AudioBuses.VOLUMES:
		var volume: float = Settings.get_value(AudioBuses.VOLUMES[bus]) / float(Settings.MAX_VOLUME)
		AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), volume)


## Switches the game's own effects, such as reverb, on or off. The Master bus only has the
## TV's, which aren't the game's: see TvSound.
func _apply_processing() -> void:
	var on: bool = Settings.get_value(Settings.AUDIO_PROCESSING)
	for bus_index in AudioServer.bus_count:
		if AudioServer.get_bus_name(bus_index) != TvSound.BUS:
			AudioServer.set_bus_bypass_effects(bus_index, not on)


## Mutes the ambience, rather than changing its volume, so the two settings are
## independent.
func _apply_ambient_sounds() -> void:
	var on: bool = Settings.get_value(Settings.AMBIENT_SOUNDS)
	AudioServer.set_bus_mute(AudioServer.get_bus_index(AudioBuses.AMBIENCE), not on)


## Mutes everything, rather than changing the Master volume, so the two are independent.
func _apply_background_mute() -> void:
	var muted: bool = _in_background and Settings.get_value(Settings.MUTE_IN_BACKGROUND)
	AudioServer.set_bus_mute(AudioServer.get_bus_index(TvSound.BUS), muted)
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	if setting in AudioBuses.VOLUMES.values():
		_apply_volumes()
	elif setting == Settings.AUDIO_PROCESSING:
		_apply_processing()
	elif setting == Settings.AMBIENT_SOUNDS:
		_apply_ambient_sounds()
	elif setting == Settings.MUTE_IN_BACKGROUND:
		_apply_background_mute()
#endregion
