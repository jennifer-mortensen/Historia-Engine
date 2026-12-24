class_name VideoDisplay
extends Node
## Applies the video settings that change the window itself: its mode, scale, vsync
## and shape, and the CRT filter and TV controls the picture is drawn through. Settings adds one when the
## game starts.

#region Engine Callbacks
func _ready() -> void:
	Settings.changed.connect(_on_setting_changed)
	_apply_vsync()
	_apply_aspect_ratio()
	_apply_window()
	_apply_crt_filter()
	_apply_tv_controls()
#endregion

#region Private Functions
func _apply_vsync() -> void:
	var on: bool = Settings.get_value(Settings.VSYNC)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if on else DisplayServer.VSYNC_DISABLED)


func _apply_aspect_ratio() -> void:
	var widescreen: bool = Settings.get_value(Settings.ASPECT_RATIO) == Settings.AspectRatio.WIDESCREEN
	GameView.resolution = Screen.SIZE_HD if widescreen else Screen.SIZE_SD


func _apply_crt_filter() -> void:
	var filter: int = Settings.get_value(Settings.CRT_FILTER)
	GameView.crt_filter = null if filter == Settings.CrtFilter.OFF else CrtFilters.PRESETS[filter - 1]


func _apply_tv_controls() -> void:
	var middle: float = Settings.MAX_TV_CONTROL / 2.0
	var levels: Dictionary[StringName, float] = {}
	for setting: StringName in Settings.TV_CONTROLS:
		levels[setting] = (Settings.get_value(setting) - middle) / middle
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
	var window_scale: int = mini(Settings.get_value(Settings.WINDOW_SCALE),
		Screen.max_window_scale(window, GameView.resolution))
	window.size = GameView.resolution * window_scale
	window.move_to_center()
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	match setting:
		Settings.VSYNC:
			_apply_vsync()
		Settings.ASPECT_RATIO:
			_apply_aspect_ratio()
			# Only a window at its chosen size changes shape. A maximized or fullscreen one
			# stays as it is, and GameView refits the picture inside it.
			if get_window().mode == Window.MODE_WINDOWED:
				_apply_window()
		Settings.WINDOW_MODE, Settings.WINDOW_SCALE:
			_apply_window()
		Settings.CRT_FILTER:
			_apply_crt_filter()
		_ when setting in Settings.TV_CONTROLS:
			_apply_tv_controls()
#endregion
