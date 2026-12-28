class_name PointerMap
extends Node
## Finds which part of the game's picture shows at a place on a CRT preset's screen, so the
## mouse points at what the player sees, however small or bent the picture is.
##
## The graphics card works it out with the CRT filter's own shape code (picture_shape.gdshaderinc),
## so that code only exists once. It draws a map (see pointer_map.gdshader) when the shape
## changes. This reads the map back once, then only looks places up in it.

#region Variables
const _SHADER: Shader = preload("res://engine/shaders/crt/pointer_map.gdshader")
## The map holds places from START to START + RANGE, where the game's picture is 0 to 1. The
## rest is room for the black border round a small picture. The shader is told both.
const _START: float = -0.5
const _RANGE: float = 2.0

var _viewport: SubViewport = SubViewport.new()
var _rect: ColorRect = ColorRect.new()
var _material: ShaderMaterial = ShaderMaterial.new()
## The map, or null when there's no preset, or its first map isn't drawn yet.
var _map: Image = null
## The value of each of the shader's settings when the map was last drawn.
var _shape: Array[Variant] = []
#endregion

#region Engine Callbacks
func _init() -> void:
	_material.shader = _SHADER
	_rect.material = _material
	_viewport.name = "Viewport"
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	# Keeps the alpha the shader writes, which holds part of each place.
	_viewport.transparent_bg = true
	_viewport.add_child(_rect)
	add_child(_viewport)
#endregion

#region Public Functions
## Draws a new map if the preset's shape has changed. preset is null for no CRT filter. The map
## has one pixel for each of the game's, so resolution is the game's.
func update(preset: ShaderMaterial, resolution: Vector2i) -> void:
	if preset == null:
		_map = null
		_shape.clear()
		return
	var shape: Array[Variant] = [resolution]
	for uniform: Dictionary in _SHADER.get_shader_uniform_list():
		shape.append(preset.get_shader_parameter(uniform.name))
	if shape == _shape:
		return
	_shape = shape
	# A setting the preset leaves alone is null, which gives the shader's own default.
	for uniform: Dictionary in _SHADER.get_shader_uniform_list():
		_material.set_shader_parameter(uniform.name, preset.get_shader_parameter(uniform.name))
	_material.set_shader_parameter(&"start", _START)
	_material.set_shader_parameter(&"range", _RANGE)
	_viewport.size = resolution
	_rect.size = Vector2(resolution)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	# Until it's drawn, the last map is still the best guess.
	if not RenderingServer.frame_post_draw.is_connected(_read_map):
		RenderingServer.frame_post_draw.connect(_read_map, CONNECT_ONE_SHOT)


## Which part of the game's picture shows at a place on the view. Both are 0 to 1 across and
## down. Outside that, the place is on the black border, where there's no picture.
func picture_place(view_place: Vector2) -> Vector2:
	if _map == null:
		return view_place
	# Places are stored at the middle of each pixel, so blend between the nearest four. Past the
	# outermost middles, this carries on in a straight line.
	var point: Vector2 = view_place * Vector2(_map.get_size()) - Vector2(0.5, 0.5)
	var corner: Vector2i = Vector2i(point.floor()).clamp(Vector2i.ZERO, _map.get_size() - Vector2i(2, 2))
	var part: Vector2 = point - Vector2(corner)
	var top: Vector2 = _stored(corner).lerp(_stored(corner + Vector2i.RIGHT), part.x)
	var bottom: Vector2 = _stored(corner + Vector2i.DOWN).lerp(_stored(corner + Vector2i.ONE), part.x)
	return top.lerp(bottom, part.y)
#endregion

#region Private Functions
## The place one pixel of the map holds.
func _stored(pixel: Vector2i) -> Vector2:
	var colour: Color = _map.get_pixelv(pixel)
	# The shader splits each place into a coarse and a fine part.
	var packed: Vector2 = Vector2(colour.r8 * 256 + colour.g8, colour.b8 * 256 + colour.a8) / 65535.0
	return packed * _RANGE + Vector2(_START, _START)
#endregion

#region Signal Handlers
func _read_map() -> void:
	# The filter was turned off before the map was drawn.
	if _shape.is_empty():
		return
	_map = _viewport.get_texture().get_image()
	if _map == null or _map.is_empty():
		_map = null
		push_error("PointerMap: the map couldn't be read back, so the mouse won't follow the CRT picture's shape.")
#endregion
