class_name VideoDisplay
extends Node
## Applies the video settings that change the window itself: its mode, scale, vsync
## and shape, and the CRT preset and TV controls the picture is drawn through. Settings adds one when the
## game starts.

#region Variables
## The window_resolution the window was last sized for.
var _window_resolution: Vector2i = Vector2i.ZERO
#endregion

#region Engine Callbacks
func _ready() -> void:
	Settings.changed.connect(_on_setting_changed)
	_apply_vsync()
	_apply_aspect_ratio()
	_apply_window()
	_apply_crt_preset()
	_apply_tv_controls()
#endregion

#region Public Functions
## The game's size in the wider of the player's two shapes: Aspect Ratio, and the TVs' own.
## The window goes by this, even while a 4:3 picture leaves its sides black, so it doesn't
## jump about as they flick through the CRT presets.
static func window_resolution() -> Vector2i:
	var normal: Vector2i = _size_of(Settings.get_value(Settings.ASPECT_RATIO))
	return normal.max(_size_of(Settings.get_value(Settings.TV_ASPECT_RATIO)))
#endregion

#region Private Functions
static func _size_of(shape: Settings.AspectRatio) -> Vector2i:
	return Screen.SIZE_HD if shape == Settings.AspectRatio.WIDESCREEN else Screen.SIZE_SD


func _apply_vsync() -> void:
	var on: bool = Settings.get_value(Settings.VSYNC)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if on else DisplayServer.VSYNC_DISABLED)


func _apply_aspect_ratio() -> void:
	var resolution: Vector2i = _size_of(Settings.picture_shape())
	if GameView.resolution != resolution:
		GameView.resolution = resolution


func _apply_crt_preset() -> void:
	var preset: int = Settings.get_value(Settings.CRT_PRESET)
	GameView.crt_preset = null if preset == Settings.CrtPreset.OFF else CrtPresets.ALL[preset - 1]


func _apply_tv_controls() -> void:
	var middle: float = Settings.MAX_TV_CONTROL / 2.0
	var levels: Dictionary[StringName, float] = {}
	for setting: StringName in Settings.TV_CONTROLS:
		levels[setting] = (Settings.get_tv_control(setting) - middle) / middle
	GameView.tv_controls = levels


func _apply_window() -> void:
	# In the editor's Game tab, the window belongs to the editor.
	if Engine.is_embedded_in_editor():
		return
	var window: Window = get_window()
	if Settings.get_value(Settings.WINDOW_MODE) == Settings.WindowMode.FULLSCREEN:
		window.mode = Window.MODE_FULLSCREEN
		return
	window.mode = Window.MODE_WINDOWED
	_window_resolution = window_resolution()
	var window_scale: int = mini(Settings.get_value(Settings.WINDOW_SCALE),
		Screen.max_window_scale(window, _window_resolution))
	window.size = _window_resolution * window_scale
	window.move_to_center()
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	match setting:
		Settings.VSYNC:
			_apply_vsync()
		Settings.ASPECT_RATIO, Settings.TV_ASPECT_RATIO:
			_apply_aspect_ratio()
			# Only a window at its chosen size changes shape. A maximized or fullscreen one
			# stays as it is, and GameView refits the picture inside it.
			if get_window().mode == Window.MODE_WINDOWED \
					and _window_resolution != window_resolution():
				_apply_window()
		Settings.WINDOW_MODE, Settings.WINDOW_SCALE:
			_apply_window()
		Settings.CRT_PRESET:
			# Each preset has its own TV controls, and a TV has its own shape.
			_apply_aspect_ratio()
			_apply_crt_preset()
			_apply_tv_controls()
		_ when setting in Settings.TV_CONTROLS:
			_apply_tv_controls()
#endregion
