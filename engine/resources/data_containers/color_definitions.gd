@tool
class_name ColorDefinitions
extends Resource
## The game's whole palette. There's one file of these, and Palette reads it: use Palette
## to look colors up.

#region Exports
@export var ramps: Array[ColorRamp] = []
#endregion
