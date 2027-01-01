class_name Area
extends Node2D
## Base script for every area (a town, a dungeon floor, a house interior).

#region Exports
@export var static_time: bool = false
@export var static_area: bool = false
## What this area sounds like. Leave empty to keep the previous area's sound.
@export var soundscape: SoundscapeData
#endregion

#region Engine Callbacks
func _ready() -> void:
	Soundscape.set_area(soundscape)
#endregion

#region Public Functions
## The first waypoint with this tag, or null if the area has none.
func find_waypoint(tag: String) -> Waypoint:
	for waypoint: Waypoint in find_children("*", "Waypoint"):
		if waypoint.object_data != null and waypoint.object_data.tag == tag:
			return waypoint
	return null
#endregion
