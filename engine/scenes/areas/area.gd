class_name Area

extends Node2D

@export var static_time: bool = false
@export var static_area: bool = false
## What this area sounds like. Leave empty to keep the previous area's sound.
@export var soundscape: SoundscapeData

func _ready() -> void:
	Soundscape.set_area(soundscape)
