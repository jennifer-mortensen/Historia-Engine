class_name AudioMixer
extends Node
## Applies the audio settings to the audio buses: volumes, effects and ambient
## sounds. Settings adds one when the game starts. Which setting controls which bus is in
## AudioBuses.

#region Engine Callbacks
func _ready() -> void:
	Settings.changed.connect(_on_setting_changed)
	_apply_volumes()
	_apply_processing()
	_apply_ambient_sounds()
#endregion

#region Private Functions
func _apply_volumes() -> void:
	for bus in AudioBuses.VOLUMES:
		var volume: float = Settings.get_value(AudioBuses.VOLUMES[bus]) / float(Settings.MAX_VOLUME)
		AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), volume)


## Switches every bus's effects, such as reverb, on or off.
func _apply_processing() -> void:
	var on: bool = Settings.get_value(Settings.AUDIO_PROCESSING)
	for bus_index in AudioServer.bus_count:
		AudioServer.set_bus_bypass_effects(bus_index, not on)


## Mutes the ambience, rather than changing its volume, so the two settings are
## independent.
func _apply_ambient_sounds() -> void:
	var on: bool = Settings.get_value(Settings.AMBIENT_SOUNDS)
	AudioServer.set_bus_mute(AudioServer.get_bus_index(AudioBuses.AMBIENCE), not on)
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	if setting in AudioBuses.VOLUMES.values():
		_apply_volumes()
	elif setting == Settings.AUDIO_PROCESSING:
		_apply_processing()
	elif setting == Settings.AMBIENT_SOUNDS:
		_apply_ambient_sounds()
#endregion
