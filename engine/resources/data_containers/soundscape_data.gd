class_name SoundscapeData
extends Resource
## The background sound of a place or a moment: a music track and an ambience
## track, both looping. Attach one to an area, a cutscene or a dialogue to set
## what plays while it's active. Neither slot cares what the sound is: wind can
## be a scene's ambience, or its "music", if that's what you want.

#region Export Variables
@export_group("Music")
## Off: leave whatever music is already playing alone.
## On: play the track below, or fade to silence if it's empty.
@export var change_music: bool = true
@export var music: AudioStream
## Adjusts this track's loudness, so quiet and loud recordings can match.
@export_range(-40.0, 6.0, 0.5, "suffix:dB") var music_volume_db: float = 0.0

@export_group("Ambience")
## Off: leave whatever ambience is already playing alone.
## On: play the track below, or fade to silence if it's empty.
@export var change_ambience: bool = true
## Environmental sound such as wind, rain or birds.
@export var ambience: AudioStream
## Adjusts this track's loudness, so quiet and loud recordings can match.
@export_range(-40.0, 6.0, 0.5, "suffix:dB") var ambience_volume_db: float = 0.0
#endregion
