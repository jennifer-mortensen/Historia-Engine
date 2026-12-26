@abstract
class_name TvSpeakers
extends Object
## The speakers built into each CRT preset's TV: how much of the sound they can play. TvSound
## applies them. To tune a TV's sound, change its numbers here.

#region Constants
## Each preset's speakers, in the order of Settings.CrtPreset. Empty for one with none, which
## plays the sound as it is: Studio's sound comes out of good speakers beside it.
## Whether a TV is in mono is in Settings.DEFAULTS, under SOUND_MODE.
## lowest and highest: the pitches it can reach, in hertz. Sound beyond them fades out.
## boxiness: how much its case hums along near its lowest pitch, as a filter's resonance. 0.7
## is not at all, and 1.2 is a lot.
const ALL: Array[Dictionary] = [
	{},
	{},
	{},
	# Living Room: a big mid-90s set, with a fair-sized speaker at each side.
	{"lowest": 90.0, "highest": 11000.0, "boxiness": 0.8},
	# Millennium: deeper and clearer.
	{"lowest": 55.0, "highest": 15000.0, "boxiness": 0.7},
	# Bedroom: one small speaker. Kept gentle, because it's heard for hours.
	{"lowest": 220.0, "highest": 5000.0, "boxiness": 1.1},
]
#endregion
