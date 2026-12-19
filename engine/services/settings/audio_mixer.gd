class_name AudioMixer
extends Node
## Applies the audio settings to the audio buses: volumes, effects and ambient
## sounds. Settings adds one when the game starts.

#region Constants
## The volume setting for each bus. UI Sounds plays through Sound Effects.
const BUS_VOLUMES: Dictionary[StringName, StringName] = {
	&"Master": &"master_volume",
	&"Music": &"music_volume",
	&"Sound Effects": &"sound_effects_volume",
	&"Ambience": &"ambient_volume",
}
const AMBIENCE_BUS: StringName = &"Ambience"
#endregion

#region Engine Callbacks
func _ready() -> void:
	Settings.changed.connect(_on_setting_changed)
	_apply_volumes()
	_apply_processing()
	_apply_ambient_sounds()
#endregion

#region Public Functions
## The bus a volume setting controls, or "" if the setting isn't a volume.
static func bus_for_volume(setting: StringName) -> StringName:
	var bus: Variant = BUS_VOLUMES.find_key(setting)
	return &"" if bus == null else bus
#endregion

#region Private Functions
func _apply_volumes() -> void:
	for bus in BUS_VOLUMES:
		var volume: float = Settings.get_value(BUS_VOLUMES[bus]) / float(Settings.MAX_VOLUME)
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
	AudioServer.set_bus_mute(AudioServer.get_bus_index(AMBIENCE_BUS), not on)
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	if setting in BUS_VOLUMES.values():
		_apply_volumes()
	elif setting == Settings.AUDIO_PROCESSING:
		_apply_processing()
	elif setting == Settings.AMBIENT_SOUNDS:
		_apply_ambient_sounds()
#endregion
