class_name TvDisplay
extends Node
## Shows a TV's own bar for a moment when one of its controls changes, then takes it away,
## as a real TV does. The settings screen says when.
## The bar is drawn in a picture of its own, which GameView adds after the controls have
## changed the game's picture and before the CRT filter. So the controls never change the
## bar, but it gets scanlines and glow like everything else on the tube.

#region Constants
const DEFAULT: TvDisplayStyle = preload("res://engine/scenes/ui/menus/settings_screen/tv_display/styles/default.tres")
const SHARP: TvDisplayStyle = preload("res://engine/scenes/ui/menus/settings_screen/tv_display/styles/sharp.tres")
const WEGA: TvDisplayStyle = preload("res://engine/scenes/ui/menus/settings_screen/tv_display/styles/wega.tres")
## The look of the TV each CRT preset stands for. Any other TV uses DEFAULT.
const STYLES: Dictionary[int, TvDisplayStyle] = {
	Settings.CrtPreset.LIVING_ROOM: SHARP,
	Settings.CrtPreset.MILLENNIUM: WEGA,
}
#endregion

#region Variables
## The control whose bar is showing, or empty for none.
var showing: StringName = &""
#endregion

#region Engine Callbacks
func _ready() -> void:
	%HideTimer.timeout.connect(hide_bar)


func _exit_tree() -> void:
	hide_bar()
#endregion

#region Public Functions
## Shows a control's bar, or keeps it showing for longer. control is one of
## Settings.TV_CONTROLS, title its name on screen, and bottom how far down the screen the
## bar can go. Does nothing if the CRT preset isn't a TV.
func show_bar(control: StringName, title: String, value: int, bottom: int) -> void:
	if not Settings.is_tv_set():
		return
	showing = control
	%Display.size = GameView.resolution
	%Display.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	%Bar.bottom = bottom
	%Bar.show_control(control, title, value, STYLES.get(Settings.get_value(Settings.CRT_PRESET), DEFAULT))
	GameView.tv_display = %Display.get_texture()
	%HideTimer.start()


func hide_bar() -> void:
	if showing.is_empty():
		return
	showing = &""
	GameView.tv_display = null
	%Display.render_target_update_mode = SubViewport.UPDATE_DISABLED
	%HideTimer.stop()
#endregion
