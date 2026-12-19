class_name VideoDisplay
extends Node
## Applies the video settings that change the window itself: its mode, scale, vsync
## and shape. Settings adds one when the game starts.

#region Engine Callbacks
func _ready() -> void:
	Settings.changed.connect(_on_setting_changed)
	_apply_vsync()
	_apply_ultrawide()
	_apply_window()
#endregion

#region Public Functions
## The largest window scale that fits on the player's screen.
static func max_window_scale(window: Window) -> int:
	var space: Vector2i = DisplayServer.screen_get_usable_rect(window.current_screen).size
	var view: Vector2i = window.content_scale_size
	return maxi(mini(space.x / view.x, space.y / view.y), 1)
#endregion

#region Private Functions
func _apply_vsync() -> void:
	var on: bool = Settings.get_value(Settings.VSYNC)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if on else DisplayServer.VSYNC_DISABLED)


func _apply_ultrawide() -> void:
	var on: bool = Settings.get_value(Settings.ULTRAWIDE)
	get_window().content_scale_size = Screen.SIZE_HD if on else Screen.SIZE_SD


func _apply_window() -> void:
	# In the editor's Game tab, the window belongs to the editor.
	if Engine.is_embedded_in_editor():
		return
	var window: Window = get_window()
	if Settings.get_value(Settings.WINDOW_MODE) == Settings.WindowMode.FULLSCREEN:
		window.mode = Window.MODE_FULLSCREEN
		return
	window.mode = Window.MODE_WINDOWED
	var window_scale: int = mini(Settings.get_value(Settings.WINDOW_SCALE), max_window_scale(window))
	window.size = window.content_scale_size * window_scale
	window.move_to_center()
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	match setting:
		Settings.VSYNC:
			_apply_vsync()
		Settings.ULTRAWIDE:
			_apply_ultrawide()
			_apply_window()
		Settings.WINDOW_MODE, Settings.WINDOW_SCALE:
			_apply_window()
#endregion
