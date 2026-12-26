class_name CrtPresets
## The CRT presets, and the amounts they all share. Each preset is a
## ShaderMaterial in this folder using crt.gdshader; GameView wears one as its material.
## Tune a preset by opening its .tres in the Inspector.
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

## The presets, in the order of Settings.CrtPreset (after Off).
const ALL: Array[ShaderMaterial] = [
	preload("res://engine/shaders/crt/scanline_filter.tres"),
	preload("res://engine/shaders/crt/studio_monitor.tres"),
	preload("res://engine/shaders/crt/living_room_tv.tres"),
	preload("res://engine/shaders/crt/millennium.tres"),
	preload("res://engine/shaders/crt/bedroom_tv.tres"),
]
#endregion

#region Public Functions
## How big a preset's TV is next to the biggest one, which fills the screen at 1. Also 1 with no
## preset, or for one that isn't a TV.
static func tv_size(preset: ShaderMaterial) -> float:
	if preset == null:
		return 1.0
	var size: Variant = preset.get_shader_parameter(&"tv_size")
	return 1.0 if size == null else float(size)
#endregion
