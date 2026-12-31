@abstract
class_name InputIcons
extends Object
## Functions for the pictures of keys and controller buttons. The keys' are in FOLDER, and each
## ControllerProfile has its buttons'. Each picture holds two frames side
## by side: the button up, then pressed.

#region Constants
const FOLDER: String = "res://assets/textures/ui/buttons/"
## How tall every picture is, in pixels.
const HEIGHT: int = Screen.UI_UNIT * 2
#endregion

#region Public Functions
## True if the player wants pictures of the buttons, rather than their names.
static func are_on() -> bool:
	return Settings.get_value(Settings.BUTTON_PROMPTS) == Settings.ButtonPrompts.ICONS


## The picture for what an action is on right now, as in InputLabels.name_for. Null if there's
## none: show its name instead.
static func icon_for(action: StringName) -> Texture2D:
	if Controllers.shown() != null:
		return icon_of_button(InputBindings.code_of(InputBindings.button_setting_for(action)))
	return icon_of_key(InputLabels.key_for(action))


## The picture of a key, given where it is on the keyboard (its physical keycode). Null if there's
## none. Players can't bind such a key, but one may turn up if they change keyboard layout.
static func icon_of_key(key: Key) -> Texture2D:
	return load(_path_of_key(key)) if has_key(key) else null


## True if there's a picture of a key, given where it is on the keyboard.
static func has_key(key: Key) -> bool:
	return ResourceLoader.exists(_path_of_key(key))


## The picture of a button on the controller in use, or null if it's InputBindings.UNBOUND.
static func icon_of_button(button: int) -> Texture2D:
	if button == InputBindings.UNBOUND:
		return null
	var found: ControllerButton = Controllers.layout().button_at(button)
	if found == null:
		push_error("InputIcons: %s has no button %d." % [Controllers.layout().resource_path, button])
		return null
	return found.icon


static func width_of(icon: Texture2D) -> int:
	return int(icon.get_width() / 2.0)


## Draws one frame of a picture. Call it from the canvas's _draw.
static func draw(canvas: CanvasItem, icon: Texture2D, place: Vector2, pressed: bool) -> void:
	var frame: Vector2 = Vector2(width_of(icon), icon.get_height())
	canvas.draw_texture_rect_region(icon, Rect2(place, frame),
		Rect2(Vector2(frame.x if pressed else 0.0, 0.0), frame))
#endregion

#region Private Functions
## The files are named after what Godot calls each key: Page Up is key_pageup.
static func _path_of_key(key: Key) -> String:
	return FOLDER + "key_%s.png" % InputLabels.name_of_key(key).to_lower().replace(" ", "_")
#endregion
