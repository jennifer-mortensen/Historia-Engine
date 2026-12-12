class_name Area
extends Node2D
## Base script for every area (a town, a dungeon floor, a house interior).

#region Export Variables
@export var static_time: bool = false
@export var static_area: bool = false
## What this area sounds like. Leave empty to keep the previous area's sound.
@export var soundscape: SoundscapeData
#endregion

#region Primary Functions
func _ready() -> void:
	Soundscape.set_area(soundscape)
#endregion
