@tool
class_name TvSpeakers
extends Resource
## The speakers built into a TV: how much of the sound they can play. A CrtPreset has one,
## and TvSound applies it.

#region Exports
## The lowest pitch it can reach, in hertz. Sound below it fades out.
@export var lowest: float = 90.0
## The highest pitch it can reach, in hertz. Sound above it fades out.
@export var highest: float = 11000.0
## How much its case hums along near its lowest pitch, as a filter's resonance. 0.7 is not
## at all, and 1.2 is a lot.
@export var boxiness: float = 0.7
#endregion
