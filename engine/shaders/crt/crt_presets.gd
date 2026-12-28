@tool
@abstract
class_name CrtPresets
extends Object
## The CRT presets, and the amounts their filters share. Each is a CrtPreset file in
## data/crt_presets. Tune how one looks by opening its material in the Inspector; GameView
## wears that material.
##
## The curvature and corner radius live here, not in the presets, because the curvature
## guide reads them too: keeping them in one place means the guide and the shader never
## disagree. A preset only picks how much of the curvature it uses (its curvature_amount,
## from 0 to 1), so the guide shows the full amount, the most any preset hides.

#region Constants
## How far the picture bends at a curvature_amount of 1. 0.015 pushes the middle of the
## left and right edges out by 0.75% of the width, and the corners by twice that. A real
## TV's amount; never exaggerate it.
const CURVATURE: Vector2 = Vector2(0.015, 0.02)
## The rounded corners' radius, in game pixels: the roundest an early-80s tube's corners,
## at a preset's corner_roundness of 1. Later, flatter tubes use a fraction of it.
const CORNER_RADIUS: float = 10.0

## The ID of the preset the game starts with.
const DEFAULT: StringName = &"scanline_filter"
## Every preset, in the order the settings show them. Nothing else depends on the order.
const ALL: Array[CrtPreset] = [
	preload("res://data/crt_presets/off.tres"),
	preload("res://data/crt_presets/scanline_filter.tres"),
	preload("res://data/crt_presets/studio.tres"),
	preload("res://data/crt_presets/living_room.tres"),
	preload("res://data/crt_presets/millennium.tres"),
	preload("res://data/crt_presets/bedroom.tres"),
]
#endregion

#region Public Functions
## The preset with an ID, or null if there isn't one.
static func find(id: StringName) -> CrtPreset:
	for preset in ALL:
		if preset.id == id:
			return preset
	return null


## How big a preset's TV is next to the biggest one, which fills the screen at 1. Goes by the
## preset's material. Also 1 with no material, or for one that isn't a TV.
static func tv_size(material: ShaderMaterial) -> float:
	if material == null:
		return 1.0
	var size: Variant = material.get_shader_parameter(&"tv_size")
	return 1.0 if size == null else float(size)
#endregion
