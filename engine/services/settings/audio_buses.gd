@abstract
class_name AudioBuses
extends Object
## Which audio bus each volume setting controls. AudioMixer applies the volumes.

#region Constants
## The volume setting for each bus. UI Sounds plays through Sound Effects.
const VOLUMES: Dictionary[StringName, StringName] = {
	&"Master": Settings.MASTER_VOLUME,
	&"Music": Settings.MUSIC_VOLUME,
	&"Sound Effects": Settings.SOUND_EFFECTS_VOLUME,
	&"Speech": Settings.SPEECH_VOLUME,
	&"Ambience": Settings.AMBIENT_VOLUME,
}
const AMBIENCE: StringName = &"Ambience"
#endregion

#region Public Functions
## The bus a volume setting controls, or "" if the setting isn't a volume.
static func bus_for_volume(setting: StringName) -> StringName:
	var bus: Variant = VOLUMES.find_key(setting)
	return &"" if bus == null else bus
#endregion
