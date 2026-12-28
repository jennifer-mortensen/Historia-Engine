extends SubViewportContainer
## Shows the game. The game is drawn at its own small resolution (Screen.SIZE_HD, or
## Screen.SIZE_SD in 4:3 mode) inside a SubViewport, and this scales that picture up by a
## whole number to fit the window, with black bars around it. It's done here, not by the
## window's own stretch setting, so the CRT filter can work at the window's real size and
## draw details finer than one game pixel, such as thin scanlines.
##
## Change scenes with GameView.change_scene_to_file() or change_scene_to_packed(), never
## with get_tree()'s: Godot would start the new scene under the root, outside the view.
## A scene can't simply be moved once it has started, because moving makes it leave the
## tree, and scenes tidy up when they leave (menus close, music stops). So a scene that
## Godot starts under the root (the first scene, a scene run on its own with F6, or a
## get_tree() scene change by mistake) is freed and started again inside the view, before
## anything is drawn.
## The current scene is GameView.scene. get_tree().current_scene is always null, because
## Godot only lets a direct child of the root be the current scene.
## Anything else that shows over the game and outlives a scene change, such as a cutscene,
## goes in with add_overlay(). Never add game nodes to the root yourself: they would be
## drawn at the window's size, outside the view.
##
## This must stay the first autoload, so it's the root's first child. Godot hands input to
## the root's children last to first, so MenuStack reads menu input before the game does.

#region Variables
## The game's resolution: Screen.SIZE_HD, or Screen.SIZE_SD in 4:3 mode. VideoDisplay sets
## it from the Aspect Ratio setting and the CRT preset.
var resolution: Vector2i = Screen.SIZE_HD:
	set(value):
		resolution = value
		_fit()
		_recentre_camera.call_deferred()
## The whole number the game's picture is scaled up by to fit the window.
var view_scale: int:
	get:
		return stretch_shrink
## The scene being played, such as the title screen or an area. Read it, don't set it.
var scene: Node = null
## What the picture is drawn through: the material of a CrtPreset, or null for a
## clean picture. VideoDisplay sets it from the CRT Preset setting.
var crt_preset: ShaderMaterial = null:
	set(value):
		crt_preset = value
		_update_filter()
## How far each of the TV's controls is from its middle, from -1 to 1, by its setting's
## name. VideoDisplay sets it from the settings. Assign a new Dictionary to change it.
var tv_controls: Dictionary[StringName, float] = {}:
	set(value):
		tv_controls = value
		_update_filter()
## What the TV's Color Temp control multiplies red, green and blue light by. Only CRT presets
## use it. VideoDisplay sets it from the settings.
var color_temp: Vector3 = Vector3.ONE:
	set(value):
		color_temp = value
		_update_filter()
## Whether a small TV's picture is drawn as small as the TV, or fills the view like the rest.
## VideoDisplay sets it from the settings.
var use_tv_size: bool = true:
	set(value):
		use_tv_size = value
		_update_filter()
## The TV's own display, drawn over the game's picture at the same size, or null for none.
## The TV's controls don't change it, but the CRT filter does. TvDisplay sets it.
var tv_display: Texture2D = null:
	set(value):
		tv_display = value
		_update_filter()

const _DECODER: Shader = preload("res://engine/shaders/crt/decoder.gdshader")
## The preset settings the decoder draws, passed on to it.
const _DECODER_SETTINGS: Array[StringName] = [&"colour_blur", &"hue", &"red_push"]
## Draws the picture when there's no CRT filter but the TV's controls or display need one.
const _PLAIN_PICTURE: Shader = preload("res://engine/shaders/crt/plain_picture.gdshader")
const _GLOW_BLUR: Shader = preload("res://engine/shaders/crt/glow_blur.gdshader")
const _GLASS_SCATTER: Shader = preload("res://engine/shaders/crt/glass_scatter.gdshader")
const _BREATHING: Shader = preload("res://engine/shaders/crt/breathing.gdshader")
const _SCAN_SAG: Shader = preload("res://engine/shaders/crt/scan_sag.gdshader")
const _PHOSPHOR_MEMORY: Shader = preload("res://engine/shaders/crt/phosphor_memory.gdshader")
const _AFTERGLOW: Shader = preload("res://engine/shaders/crt/afterglow.gdshader")
const _EDGE_GLOW: Shader = preload("res://engine/shaders/crt/edge_glow.gdshader")
## The glass scatter's picture is this many times smaller than the game's.
const _SCATTER_SHRINK: int = 8
## How quickly the breathing follows the picture's brightness, per second. At 5, it gets most
## of the way in about a third of a second.
const _BREATHING_SPEED: float = 5.0
## The passes that ease over time (the breathing and the phosphors' memory) are drawn at most
## about this often, in seconds. More often, each step would be too small for their pixels to
## store, and they would stop short.
const _EASING_SECONDS: float = 1.0 / 60.0
## How long the picture has to stop scrolling before the grille wires start to show, in seconds.
const _WIRES_WAIT: float = 0.3
## How long the grille wires then take to fade in, in seconds.
const _WIRES_FADE: float = 0.5

var _viewport: SubViewport = SubViewport.new()
var _plain_picture: ShaderMaterial = ShaderMaterial.new()
## The set's colour decoder: the game's picture as it reaches the tube, at the game's own
## size. Only drawn while the preset uses it; the filter and the glow read it then.
var _decoder_pass: SubViewport = null
var _decoder_rect: ColorRect = null
## The CRT filter's glow: the game's picture blurred across, then down, at its own small
## size, so the filter reads a smooth haze with one lookup. Each pass is a SubViewport
## with one ColorRect drawing it, and each is only drawn while the filter needs it (the
## later passes read the earlier ones). They sit under a plain Node, because this
## container would show any SubViewport that is its direct child.
var _glow_passes: Array[SubViewport] = []
var _glow_rects: Array[ColorRect] = []
## The glass scatter: the haze spread right across the screen, in a tiny picture. The
## breathing and bright-area distortion read it too.
var _scatter_pass: SubViewport = null
var _scatter_rect: ColorRect = null
## The breathing: one pixel holding the picture's brightness, eased over time. It's never
## cleared, so each draw only moves it part of the way: see _process.
var _breathing_pass: SubViewport = null
var _breathing_rect: ColorRect = null
## What the phosphors remember of the picture, for the afterglow. Never cleared, like the
## breathing, so it eases towards what's on screen.
var _memory_pass: SubViewport = null
var _memory_rect: ColorRect = null
## The afterglow: the light left where the picture has just gone darker.
var _afterglow_pass: SubViewport = null
var _afterglow_rect: ColorRect = null
## How long since the passes that ease over time were last drawn, in seconds.
var _easing_time: float = 0.0
## True if the phosphors still remember a picture from before the afterglow was last off.
var _memory_is_stale: bool = true
## The scan sag: a column, one pixel per row of the scatter picture, of how strained the
## set's voltage is by the time the beam reaches that row.
var _sag_pass: SubViewport = null
var _sag_rect: ColorRect = null
## The light the screen casts on the frame around it. It's drawn behind the picture, over the
## whole window, as it reaches into the black bars.
var _edge_glow: ColorRect = ColorRect.new()
## The power light on the front of the TV, just below the picture.
var _power_light: PowerLight = PowerLight.new()
## Finds what the mouse is pointing at on a CRT preset's picture.
var _pointer_map: PointerMap = PointerMap.new()
## Where the world was on screen when last drawn, in whole game pixels.
var _last_scroll: Vector2 = Vector2.ZERO
## How long the picture has gone without scrolling, in seconds.
var _still_time: float = 0.0
## Holds the current scene and the overlays. It pauses with the world. The view itself
## never pauses, so input still reaches the menus that run while the world is paused.
var _game: Node = Node.new()
#endregion

#region Engine Callbacks
func _init() -> void:
	stretch = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	process_mode = Node.PROCESS_MODE_ALWAYS
	_viewport.name = "Viewport"
	_game.name = "Game"
	_game.process_mode = Node.PROCESS_MODE_PAUSABLE
	_plain_picture.shader = _PLAIN_PICTURE
	_viewport.add_child(_game)
	add_child(_viewport)
	_build_glow_passes()
	_build_edge_glow()
	add_child(_power_light)
	_pointer_map.name = "PointerMap"
	add_child(_pointer_map)


func _ready() -> void:
	var root: Window = get_tree().root
	# The window doesn't stretch anything itself: the view does all the scaling.
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	_copy_render_settings(root)
	root.size_changed.connect(_fit)
	get_tree().scene_changed.connect(_on_tree_scene_changed)
	RenderingServer.frame_pre_draw.connect(_on_frame_pre_draw)
	# The first scene is added after the autoloads are ready.
	_restart_root_scene.call_deferred()
	# Dialogue Manager adds its balloons to, and reads variables from, the current scene.
	DialogueManager.get_current_scene = func() -> Node: return scene
	_fit()


## Godot asks this about each event before passing it to the game. On a CRT preset the picture
## can be smaller than the view, bent and crooked, so a mouse event is moved to what the player
## sees under the pointer, and passed on here instead.
## Godot works out mouse_entered and mouse_exited itself, before this, so on a CRT preset they can
## be wrong. Go by the position in the mouse events instead.
func _propagate_input_event(event: InputEvent) -> bool:
	var mouse: InputEventMouse = event as InputEventMouse
	if mouse == null or crt_preset == null:
		return true
	var point: Vector2 = _pointer_map.picture_place(mouse.position / size) * Vector2(resolution)
	# Scaling it as well keeps how far the mouse has moved in game pixels.
	var shrink: float = 1.0 / picture_scale()
	var to_picture: Transform2D = Transform2D(0.0, Vector2(shrink, shrink), 0.0, point - mouse.position * shrink)
	_viewport.push_input(mouse.xformed_by(to_picture), true)
	return false


## Draws the passes that ease over time, when they're due, by how much time has passed. That way
## they look the same at any frame rate. This only runs while the filter needs one of them.
func _process(delta: float) -> void:
	_easing_time += delta
	# A little early is fine, or uneven frames at 60 a second would skip some.
	if _easing_time < _EASING_SECONDS * 0.9:
		return
	if _needs_breathing():
		_ease_pass(_breathing_pass, _breathing_rect, 1.0 - exp(-_BREATHING_SPEED * _easing_time))
	if _preset_uses(&"afterglow"):
		var fade_time: float = maxf(_preset_value(&"afterglow_time", 0.08), 0.001)
		# All the way at first, or an old picture would show as a trail.
		var amount: float = 1.0 if _memory_is_stale else 1.0 - exp(-_easing_time / fade_time)
		_ease_pass(_memory_pass, _memory_rect, amount)
		_memory_is_stale = false
	_easing_time = 0.0
#endregion

#region Public Functions
## Swaps the current scene for the scene at path. Like Godot's own, the swap happens at
## the end of the frame, so it's safe to call from anywhere, such as a physics callback.
func change_scene_to_file(path: String) -> void:
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		push_error("GameView: '%s' isn't a scene." % path)
		return
	change_scene_to_packed(packed)


## Swaps the current scene for a new instance of packed, at the end of the frame.
func change_scene_to_packed(packed: PackedScene) -> void:
	_swap_scene.call_deferred(packed)


## Adds a node over the game that stays when the scene changes, such as a cutscene.
## It pauses with the world unless it says otherwise.
func add_overlay(node: Node) -> void:
	_game.add_child(node)


## How many window pixels one game pixel covers, on a CRT preset whose picture may be smaller
## than the view.
func picture_scale() -> float:
	var tv_size: float = CrtPresets.tv_size(crt_preset) if use_tv_size else 1.0
	return view_scale * _preset_value(&"picture_size", 1.0) * tv_size


## Where a point in the game's picture is in the window. It leaves out the tube's curve, which
## only moves things a little.
func to_window(point: Vector2) -> Vector2:
	var middle: Vector2 = Vector2(resolution) / 2.0
	return position + middle * view_scale + (point - middle) * picture_scale()
#endregion

#region Private Functions
## Scales the view by the largest whole number that fits the window, and centres it.
func _fit() -> void:
	if not is_inside_tree():
		return
	var window_size: Vector2i = get_tree().root.size
	var fits: Vector2i = window_size / resolution
	var new_scale: int = maxi(mini(fits.x, fits.y), 1)
	stretch_shrink = new_scale
	size = resolution * new_scale
	position = (window_size - resolution * new_scale) / 2
	_edge_glow.position = -position
	_edge_glow.size = window_size
	_update_filter()


## Brings the world's camera in line with the picture's new shape. A camera only catches up
## while the world runs, so after Aspect Ratio changes in a menu the paused world would sit
## off-centre behind it, then jump into place when play resumed. With physics
## interpolation on, the camera would also glide there from where it was, so it forgets
## that first.
func _recentre_camera() -> void:
	var camera: Camera2D = _viewport.get_camera_2d()
	if camera != null:
		camera.reset_physics_interpolation()
		camera.force_update_scroll()


## Picks what the picture is drawn with, and tells the CRT filter what it can't know by
## itself: the picture's size and scale, the TV's controls, and the amounts every preset
## shares.
func _update_filter() -> void:
	_update_glow_passes()
	_update_edge_glow()
	_update_power_light()
	var contrast: float = TvControls.contrast(_tv_level(Settings.CONTRAST))
	# The filter reads sharp game pixels itself, and uses smooth filtering only for its
	# glow. Without a filter, the picture must be drawn sharp.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if crt_preset else CanvasItem.TEXTURE_FILTER_NEAREST
	if crt_preset == null:
		# No shader at all, unless the TV's controls or display need one.
		material = _plain_picture if _needs_decoder() or contrast != 1.0 else null
		_plain_picture.set_shader_parameter(&"signal_texture", _signal_texture())
		_plain_picture.set_shader_parameter(&"contrast", contrast)
		_pointer_map.update(null, resolution)
		return
	material = crt_preset
	crt_preset.set_shader_parameter(&"signal_texture", _signal_texture())
	crt_preset.set_shader_parameter(&"game_picture", _viewport.get_texture())
	crt_preset.set_shader_parameter(&"contrast", contrast)
	crt_preset.set_shader_parameter(&"color_temp", color_temp)
	crt_preset.set_shader_parameter(&"use_tv_size", use_tv_size)
	crt_preset.set_shader_parameter(&"glow_texture", _glow_passes.back().get_texture())
	crt_preset.set_shader_parameter(&"scatter_texture", _scatter_pass.get_texture())
	crt_preset.set_shader_parameter(&"breathing_texture", _breathing_pass.get_texture())
	crt_preset.set_shader_parameter(&"sag_texture", _sag_pass.get_texture())
	crt_preset.set_shader_parameter(&"afterglow_texture", _afterglow_pass.get_texture())
	crt_preset.set_shader_parameter(&"game_size", Vector2(resolution))
	crt_preset.set_shader_parameter(&"view_scale", float(stretch_shrink))
	crt_preset.set_shader_parameter(&"curvature", CrtPresets.CURVATURE)
	crt_preset.set_shader_parameter(&"corner_radius", CrtPresets.CORNER_RADIUS)
	# Last, as it reads the preset.
	_pointer_map.update(crt_preset, resolution)


## Makes the decoder, which reads the game's picture, then the glow's two blur passes (the
## first reads the picture as it reaches the tube, the second reads the first), then the
## glass scatter, which reads the second, then the breathing and the scan sag, which both
## read the scatter, then the phosphors' memory and the afterglow, which reads it. The decoder
## comes first, so it's drawn before the passes that read it.
func _build_glow_passes() -> void:
	var holder: Node = Node.new()
	holder.name = "Glow"
	add_child(holder)
	_decoder_rect = _add_pass(holder, "Decoder", _DECODER)
	(_decoder_rect.material as ShaderMaterial).set_shader_parameter(&"source", _viewport.get_texture())
	_decoder_pass = _decoder_rect.get_parent() as SubViewport
	# Keeps the alpha the decoder writes, which marks the TV's own display.
	_decoder_pass.transparent_bg = true
	# The first blur's source is set in _update_glow_passes(), as it depends on the decoder.
	var source: Texture2D = null
	for direction: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
		var rect: ColorRect = _add_pass(holder, "BlurAcross" if direction == Vector2.RIGHT else "BlurDown", _GLOW_BLUR)
		var blur: ShaderMaterial = rect.material as ShaderMaterial
		blur.set_shader_parameter(&"source", source)
		blur.set_shader_parameter(&"direction", direction)
		_glow_rects.append(rect)
		_glow_passes.append(rect.get_parent() as SubViewport)
		source = _glow_passes.back().get_texture()
	_scatter_rect = _add_pass(holder, "GlassScatter", _GLASS_SCATTER)
	(_scatter_rect.material as ShaderMaterial).set_shader_parameter(&"source", source)
	_scatter_pass = _scatter_rect.get_parent() as SubViewport
	_breathing_rect = _add_pass(holder, "Breathing", _BREATHING)
	(_breathing_rect.material as ShaderMaterial).set_shader_parameter(&"source", _scatter_pass.get_texture())
	_breathing_rect.size = Vector2.ONE
	_breathing_pass = _breathing_rect.get_parent() as SubViewport
	_breathing_pass.size = Vector2i.ONE
	_breathing_pass.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	_sag_rect = _add_pass(holder, "ScanSag", _SCAN_SAG)
	(_sag_rect.material as ShaderMaterial).set_shader_parameter(&"source", _scatter_pass.get_texture())
	_sag_pass = _sag_rect.get_parent() as SubViewport
	# What these two read of the picture is set in _update_glow_passes(), like the first blur's.
	_memory_rect = _add_pass(holder, "PhosphorMemory", _PHOSPHOR_MEMORY)
	_memory_pass = _memory_rect.get_parent() as SubViewport
	_memory_pass.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	_afterglow_rect = _add_pass(holder, "Afterglow", _AFTERGLOW)
	(_afterglow_rect.material as ShaderMaterial).set_shader_parameter(&"memory", _memory_pass.get_texture())
	_afterglow_pass = _afterglow_rect.get_parent() as SubViewport


## Adds the edge glow behind the picture.
func _build_edge_glow() -> void:
	var glow: ShaderMaterial = ShaderMaterial.new()
	glow.shader = _EDGE_GLOW
	_edge_glow.name = "EdgeGlow"
	_edge_glow.material = glow
	_edge_glow.show_behind_parent = true
	_edge_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_glow.hide()
	add_child(_edge_glow)


## Shows the edge glow if the preset has one, and tells it where the tube is and how bright
## its glass is.
func _update_edge_glow() -> void:
	_edge_glow.visible = _preset_uses(&"edge_glow")
	if not _edge_glow.visible:
		return
	var glow: ShaderMaterial = _edge_glow.material as ShaderMaterial
	for setting: StringName in [&"edge_glow", &"glass_scatter", &"glass_level", &"vignette"]:
		glow.set_shader_parameter(setting, _preset_value(setting, 0.0))
	glow.set_shader_parameter(&"scatter_texture", _scatter_pass.get_texture())
	glow.set_shader_parameter(&"glow_texture", _glow_passes.back().get_texture())
	glow.set_shader_parameter(&"game_size", Vector2(resolution))
	glow.set_shader_parameter(&"window_size", _edge_glow.size)
	glow.set_shader_parameter(&"picture_middle", position + size / 2.0)
	glow.set_shader_parameter(&"scale", picture_scale())
	glow.set_shader_parameter(&"curve", CrtPresets.CURVATURE * _preset_value(&"curvature_amount", 0.0))
	glow.set_shader_parameter(&"vertical_curve", _preset_value(&"vertical_curve", 1.0))
	glow.set_shader_parameter(&"corner_radius",
		CrtPresets.CORNER_RADIUS * _preset_value(&"corner_roundness", 0.0))
	glow.set_shader_parameter(&"tint", color_temp)
	glow.set_shader_parameter(&"contrast", TvControls.contrast(_tv_level(Settings.CONTRAST)))
	glow.set_shader_parameter(&"contrast_limit", _preset_value(&"contrast_limit", 0.0))
	glow.set_shader_parameter(&"breathing_texture", _breathing_pass.get_texture())


## Turns on the power light if the preset has one, and places it below the picture.
func _update_power_light() -> void:
	var picture_size: Vector2 = Vector2(resolution) * picture_scale()
	var picture: Rect2 = Rect2((size - picture_size) / 2.0, picture_size)
	var window: Rect2 = Rect2(_edge_glow.position, _edge_glow.size)
	_power_light.update(_preset_value(&"power_light", 0.0), picture, window, picture_scale())


## Adds a SubViewport to holder holding one ColorRect drawn with shader, and returns the
## ColorRect. It isn't drawn until _update_glow_passes() says so.
func _add_pass(holder: Node, pass_name: String, shader: Shader) -> ColorRect:
	var pass_material: ShaderMaterial = ShaderMaterial.new()
	pass_material.shader = shader
	var rect: ColorRect = ColorRect.new()
	rect.material = pass_material
	var pass_viewport: SubViewport = SubViewport.new()
	pass_viewport.name = pass_name
	pass_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	pass_viewport.add_child(rect)
	holder.add_child(pass_viewport)
	return rect


## Sizes the passes to the game's picture and gives them the preset's glow radius. Each is
## only drawn while the filter needs it, so it costs nothing otherwise.
func _update_glow_passes() -> void:
	var radius: float = _preset_value(&"glow_radius", 10.0)
	var needs_breathing: bool = _needs_breathing()
	var needs_afterglow: bool = _preset_uses(&"afterglow")
	var needs_sag: bool = _preset_uses(&"scan_sag")
	var needs_scatter: bool = needs_breathing or needs_sag or _preset_uses(&"glass_scatter")
	var needs_glow: bool = needs_scatter or _preset_uses(&"glow")
	_decoder_pass.size = resolution
	_decoder_pass.render_target_update_mode = _update_mode(_needs_decoder())
	_decoder_rect.size = Vector2(resolution)
	var decoder: ShaderMaterial = _decoder_rect.material as ShaderMaterial
	for setting: StringName in _DECODER_SETTINGS:
		decoder.set_shader_parameter(setting, _preset_value(setting, 0.0))
	decoder.set_shader_parameter(&"hue",
		_preset_value(&"hue", 0.0) + TvControls.hue(_tv_level(Settings.HUE)))
	decoder.set_shader_parameter(&"saturation", TvControls.saturation(_tv_level(Settings.SATURATION)))
	decoder.set_shader_parameter(&"brightness", TvControls.brightness(_tv_level(Settings.BRIGHTNESS)))
	decoder.set_shader_parameter(&"sharpness", TvControls.sharpness(_tv_level(Settings.SHARPNESS)))
	decoder.set_shader_parameter(&"tv_display", tv_display)
	(_glow_rects[0].material as ShaderMaterial).set_shader_parameter(&"source", _signal_texture())
	for i: int in _glow_passes.size():
		_glow_passes[i].size = resolution
		_glow_passes[i].render_target_update_mode = _update_mode(needs_glow)
		_glow_rects[i].size = Vector2(resolution)
		(_glow_rects[i].material as ShaderMaterial).set_shader_parameter(&"radius", radius)
	var scatter_size: Vector2i = resolution / _SCATTER_SHRINK
	_scatter_pass.size = scatter_size
	_scatter_pass.render_target_update_mode = _update_mode(needs_scatter)
	set_process(needs_breathing or needs_afterglow)
	_scatter_rect.size = Vector2(scatter_size)
	(_scatter_rect.material as ShaderMaterial).set_shader_parameter(&"game_size", Vector2(resolution))
	_sag_pass.size = Vector2i(1, scatter_size.y)
	_sag_pass.render_target_update_mode = _update_mode(needs_sag)
	_sag_rect.size = Vector2(1.0, scatter_size.y)
	var sag: ShaderMaterial = _sag_rect.material as ShaderMaterial
	sag.set_shader_parameter(&"rows", scatter_size.y)
	sag.set_shader_parameter(&"recovery", _preset_value(&"scan_sag_recovery", 0.5))
	if not needs_afterglow or _memory_pass.size != resolution:
		_memory_is_stale = true
	for rect: ColorRect in [_memory_rect, _afterglow_rect]:
		(rect.get_parent() as SubViewport).size = resolution
		rect.size = Vector2(resolution)
		(rect.material as ShaderMaterial).set_shader_parameter(&"source", _signal_texture())
	_afterglow_pass.render_target_update_mode = _update_mode(needs_afterglow)


## True if the preset uses anything that follows the whole picture's brightness.
func _needs_breathing() -> bool:
	return _preset_uses(&"breathing") or _preset_uses(&"bright_distortion") \
			or _preset_uses(&"brightness_limit") or _preset_uses(&"contrast_limit")


## Draws a pass that eases over time once, amount of the way to what it's following.
func _ease_pass(pass_viewport: SubViewport, rect: ColorRect, amount: float) -> void:
	(rect.material as ShaderMaterial).set_shader_parameter(&"ease_amount", amount)
	pass_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


## How far one of the TV's controls is from its middle, from -1 to 1.
func _tv_level(setting: StringName) -> float:
	return tv_controls.get(setting, 0.0)


## True if anything uses the decoder: the TV's display, any of its controls but White
## Level and Color Temp (which the filters apply), or the CRT preset.
func _needs_decoder() -> bool:
	if tv_display != null:
		return true
	for setting: StringName in Settings.PICTURE_CONTROLS:
		if setting != Settings.CONTRAST and _tv_level(setting) != 0.0:
			return true
	if crt_preset == null:
		return false
	for setting: StringName in _DECODER_SETTINGS:
		# The hue can turn either way, so any value but 0 counts.
		if _preset_value(setting, 0.0) != 0.0:
			return true
	return false


## The game's picture as it reaches the tube: the decoder's, while it's drawn, or the
## game's own.
func _signal_texture() -> Texture2D:
	return _decoder_pass.get_texture() if _needs_decoder() else _viewport.get_texture()


## True if there's a CRT filter and its preset turns parameter on (above 0).
func _preset_uses(parameter: StringName) -> bool:
	return crt_preset != null and _preset_value(parameter, 0.0) > 0.0


## Hides the grille wires while the picture scrolls, and fades them in once it's still. They're
## fixed to the screen, so the world sliding past behind them would look like a flicker.
func _update_grille_wires() -> void:
	if not _preset_uses(&"grille_wires"):
		return
	# Rounded the way the view snaps its picture to whole pixels.
	var scroll: Vector2 = (_viewport.canvas_transform.origin + Vector2(0.5, 0.5)).floor()
	_still_time = _still_time + get_process_delta_time() if scroll == _last_scroll else 0.0
	_last_scroll = scroll
	crt_preset.set_shader_parameter(&"wires_shown",
		clampf((_still_time - _WIRES_WAIT) / _WIRES_FADE, 0.0, 1.0))


## Drawn every frame while needed, otherwise not at all.
func _update_mode(needed: bool) -> SubViewport.UpdateMode:
	return SubViewport.UPDATE_ALWAYS if needed else SubViewport.UPDATE_DISABLED


## A value from the CRT preset, or fallback if there's no filter or the preset
## leaves it at the shader's default.
func _preset_value(parameter: StringName, fallback: float) -> float:
	if crt_preset == null:
		return fallback
	var value: Variant = crt_preset.get_shader_parameter(parameter)
	return fallback if value == null else float(value)


## Frees the current scene and starts a new instance of packed inside the view. The old
## scene leaves the tree before the new one starts, as with Godot's own scene changes.
func _swap_scene(packed: PackedScene) -> void:
	if is_instance_valid(scene):
		_game.remove_child(scene)
		scene.queue_free()
	scene = packed.instantiate()
	_game.add_child(scene)


## Replaces a scene Godot started under the root with a fresh one inside the view.
## Returns false if there was none.
func _restart_root_scene() -> bool:
	var root_scene: Node = get_tree().current_scene
	if root_scene == null or root_scene.get_parent() != get_tree().root:
		return false
	var path: String = root_scene.scene_file_path
	get_tree().root.remove_child(root_scene)
	root_scene.queue_free()
	if path.is_empty():
		push_error("GameView: the scene '%s' wasn't loaded from a file, so it can't be restarted in the view." % root_scene.name)
		return true
	_swap_scene(load(path))
	return true


## The root reads these from the project settings; a SubViewport doesn't.
func _copy_render_settings(root: Window) -> void:
	_viewport.snap_2d_transforms_to_pixel = root.snap_2d_transforms_to_pixel
	_viewport.snap_2d_vertices_to_pixel = root.snap_2d_vertices_to_pixel
	_viewport.canvas_item_default_texture_filter = root.canvas_item_default_texture_filter
	_viewport.canvas_item_default_texture_repeat = root.canvas_item_default_texture_repeat
	_viewport.physics_object_picking = root.physics_object_picking
	_viewport.msaa_2d = root.msaa_2d
	_viewport.use_hdr_2d = root.use_hdr_2d
#endregion

#region Signal Handlers
## Tells the CRT filter where the world is, so the teeth on colour edges scroll with it, and the
## grille wires hide while it moves. It's done just before drawing, once the camera has moved, or
## they would be a frame behind.
func _on_frame_pre_draw() -> void:
	_update_grille_wires()
	if not _preset_uses(&"edge_sawtooth"):
		return
	# Rounded the way the view snaps its picture to whole pixels.
	var world_top: int = floori(_viewport.canvas_transform.origin.y + 0.5)
	crt_preset.set_shader_parameter(&"world_top", world_top)


## Someone changed scene with get_tree() instead of GameView.
func _on_tree_scene_changed() -> void:
	if _restart_root_scene():
		push_warning("GameView: change scenes with GameView.change_scene_to_file(), not get_tree(). The scene was started twice.")
#endregion
