class_name VideoAdjust
extends Control
## The TV's own picture controls, as if the player had picked up its remote. Up and down
## pick a control, left and right change it, and B closes it and keeps the changes. Open it
## with Screens.open, as a child of the current scene, once the menus are closed.
## The game carries on behind it. The player's character stays put, because MenuStack uses
## up the input.
## It's silent on purpose, because it's the TV and not the game.
## The bar is drawn in a picture of its own, which GameView adds after the controls have
## changed the game's picture and before the CRT filter. So the controls never change the
## bar, but it gets scanlines and glow like everything else on the tube.

#region Constants
## What each control in Settings.TV_CONTROLS is called on screen. Most sets show it in
## capitals: see TvDisplayStyle.all_capitals.
const TITLES: Dictionary[StringName, String] = {
	Settings.TV_CONTRAST: "Contrast",
	Settings.TV_BRIGHTNESS: "Brightness",
	Settings.TV_COLOR: "Color",
	Settings.TV_TINT: "Tint",
	Settings.TV_SHARPNESS: "Sharpness",
}
const DEFAULT: TvDisplayStyle = preload("res://engine/scenes/ui/menus/video_adjust/styles/default.tres")
const SHARP: TvDisplayStyle = preload("res://engine/scenes/ui/menus/video_adjust/styles/sharp.tres")
const WEGA: TvDisplayStyle = preload("res://engine/scenes/ui/menus/video_adjust/styles/wega.tres")
## The colors of the TV each CRT filter stands for. Any other filter uses DEFAULT.
const STYLES: Dictionary[int, TvDisplayStyle] = {
	Settings.CrtFilter.LIVING_ROOM: SHARP,
	Settings.CrtFilter.MILLENNIUM: WEGA,
}
#endregion

#region Variables
## Which control is showing, counted from 0 in Settings.TV_CONTROLS.
var _current: int = 0
#endregion

#region Engine Callbacks
func _ready() -> void:
	%Display.size = GameView.resolution
	GameView.tv_display = %Display.get_texture()
	MenuStack.push(self)
	_show_control()


## However it closes, the changes are kept.
func _exit_tree() -> void:
	GameView.tv_display = null
	Settings.save_only(Settings.TV_CONTROLS)


## Clicking or dragging along the bar goes straight to a value.
func _gui_input(event: InputEvent) -> void:
	var mouse: InputEventMouse = event as InputEventMouse
	if mouse == null or not mouse.button_mask & MOUSE_BUTTON_MASK_LEFT:
		return
	var value: int = %Bar.value_at(mouse.position)
	if value >= 0:
		_set_value(value)
	accept_event()
#endregion

#region Public Functions
## Called by MenuStack while this has focus.
func menu_navigate(direction: Vector2i) -> void:
	if direction.y != 0:
		_current = posmod(_current + direction.y, Settings.TV_CONTROLS.size())
		_show_control()
	else:
		_set_value(Settings.get_value(_setting()) + direction.x)


## Called by MenuStack while this has focus.
func menu_cancel() -> void:
	queue_free()
#endregion

#region Private Functions
func _setting() -> StringName:
	return Settings.TV_CONTROLS[_current]


func _set_value(value: int) -> void:
	Settings.set_value(_setting(), clampi(value, 0, Settings.MAX_TV_CONTROL))
	_show_control()


func _show_control() -> void:
	var style: TvDisplayStyle = STYLES.get(Settings.get_value(Settings.CRT_FILTER), DEFAULT)
	%Bar.show_control(_setting(), TITLES[_setting()], Settings.get_value(_setting()), style)
#endregion
