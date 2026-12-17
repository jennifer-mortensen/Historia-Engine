@tool
class_name SafeArea
extends Control
## The central 4:3 area that all UI sits inside: always 288×216, centred on
## the screen. On a 16:9 screen the sides are left to the world; in 4:3 mode
## it fills the screen. Put menus, the HUD and dialogue inside one of these.

#region Engine Callbacks
func _ready() -> void:
	# Layout only: never catch mouse clicks meant for whatever is behind it.
	mouse_filter = MOUSE_FILTER_IGNORE
	_fit_to_safe_area()
#endregion

#region Private Functions
## Anchors this node to the centre of its parent and sizes it to the safe area.
## Anchoring to the centre (not stretching) keeps it 288×216 whatever the
## screen's width, which is what makes the 4:3 mode work.
func _fit_to_safe_area() -> void:
	var half_size: Vector2 = Vector2(Screen.SIZE_SAFE_AREA) / 2.0
	set_anchors_preset(PRESET_CENTER)
	offset_left = -half_size.x
	offset_top = -half_size.y
	offset_right = half_size.x
	offset_bottom = half_size.y
#endregion
