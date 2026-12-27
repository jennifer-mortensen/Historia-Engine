class_name PowerLight
extends ColorRect
## A TV's small red power light, just below its picture. It's part of the TV, not of the
## picture, so the CRT filter and the TV's controls don't change it. GameView makes it, and a
## preset turns it on with its power_light. It hides when there isn't room for it.
## Distances are in game pixels, at the size the TV shows them.

#region Constants
const _SHADER: Shader = preload("res://engine/shaders/crt/power_light.gdshader")
## Where the light's middle is from the picture's bottom right corner. It's level with the
## wood strip under the screen's frame on the Sears that Bedroom is modelled on.
const OFFSET: Vector2 = Vector2(-28.0, 28.0)
const RADIUS: float = 1.2
## How far the glow reaches past the light. The shader fades it out by then.
const GLOW_REACH: float = 16.0
#endregion

#region Engine Callbacks
func _init() -> void:
	name = "PowerLight"
	var light: ShaderMaterial = ShaderMaterial.new()
	light.shader = _SHADER
	light.set_shader_parameter(&"radius", RADIUS)
	light.set_shader_parameter(&"glow_reach", GLOW_REACH)
	material = light
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
#endregion

#region Public Functions
## Puts the light below the picture, or hides it if it's off (0) or doesn't fit in the window.
## picture and window are in the parent's coordinates, and picture_scale is how many window
## pixels a game pixel covers.
func update(light_level: float, picture: Rect2, window: Rect2, picture_scale: float) -> void:
	var area: Vector2 = Vector2.ONE * (RADIUS + GLOW_REACH) * 2.0 * picture_scale
	position = (picture.end + OFFSET * picture_scale - area / 2.0).round()
	size = area.round()
	visible = light_level > 0.0 and window.encloses(get_rect())
	var light: ShaderMaterial = material as ShaderMaterial
	light.set_shader_parameter(&"light_level", light_level)
	light.set_shader_parameter(&"picture_scale", picture_scale)
#endregion
