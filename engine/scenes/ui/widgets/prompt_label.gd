@tool
class_name PromptLabel
extends Control
## Text that can name buttons, such as "{confirm}: Select". Each name in curly brackets is one of
## InputLabels.PROMPT_ACTIONS, and shows as a picture of the button, or its name, whichever the
## player chose. It keeps up as they change device or settings, and a picture goes down while its
## button is held. Lines don't wrap.
## A colon right after a button only shows with its name ("A: Select"). A picture has a small gap
## in place of the colon and its space.
## It uses the theme's Label font and colors, or its own overrides.

#region Constants
## How long the button stays up, then down, while it invites a press, in seconds.
const INVITE_SECONDS: float = 0.6
## The gap after a picture, in place of a colon, in pixels. The picture's own edge adds a little.
const PICTURE_GAP: int = 4
#endregion

#region Exports
@export_multiline var text: String = "":
	set(value):
		if text == value:
			return
		text = value
		_rebuild()
@export var alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT:
	set(value):
		alignment = value
		queue_redraw()
## Whether the lines sit in the middle from top to bottom, rather than at the top.
@export var is_centered_vertically: bool = false:
	set(value):
		is_centered_vertically = value
		queue_redraw()
## Whether the pictures go up and down by themselves, to invite the player to press the button.
@export var invites_press: bool = false
#endregion

#region Variables
## Each line's parts, in order.
var _lines: Array[Array] = []
## The actions whose pictures are showing pressed.
var _pressed: Array[StringName] = []
var _invite_time: float = 0.0
#endregion

#region Engine Callbacks
func _init() -> void:
	theme_type_variation = MenuStyle.VARIATION_NORMAL
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_rebuild()
	if Engine.is_editor_hint():
		return
	InputDevice.changed.connect(_rebuild)
	Settings.changed.connect(_on_setting_changed)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not is_visible_in_tree():
		return
	_invite_time = fmod(_invite_time + delta, INVITE_SECONDS * 2.0)
	var is_inviting: bool = invites_press and _invite_time >= INVITE_SECONDS
	var pressed: Array[StringName] = []
	for line in _lines:
		for part: Part in line:
			if part.icon != null and (is_inviting or Input.is_action_pressed(part.action)):
				pressed.append(part.action)
	if pressed != _pressed:
		_pressed = pressed
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var font: Font = get_theme_font(&"font")
	var font_size: int = get_theme_font_size(&"font_size")
	var color: Color = get_theme_color(&"font_color")
	var line_height: int = _line_height()
	var top: float = roundf((size.y - line_height * _lines.size()) / 2.0) if is_centered_vertically else 0.0
	# Text is placed by its baseline (the line letters sit on), not its top.
	var baseline: float = roundf(font.get_ascent(font_size))
	if _uses_icons():
		baseline = roundf((line_height - font.get_height(font_size)) / 2.0 + font.get_ascent(font_size))
	for line in _lines:
		var left: float = 0.0
		match alignment:
			HORIZONTAL_ALIGNMENT_CENTER:
				left = floorf((size.x - _width_of(line)) / 2.0)
			HORIZONTAL_ALIGNMENT_RIGHT:
				left = size.x - _width_of(line)
		for part: Part in line:
			if part.icon != null:
				InputIcons.draw(self, part.icon, Vector2(left, top), part.action in _pressed)
			else:
				draw_string(font, Vector2(left, top + baseline), part.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
					font_size, color)
			left += _width_of_part(part)
		top += line_height
#endregion

#region Public Functions
## How wide each line is, in pixels.
func line_widths() -> PackedInt32Array:
	_rebuild()  # Whoever asks may have heard about a change before this did.
	var widths: PackedInt32Array = []
	for line in _lines:
		widths.append(_width_of(line))
	return widths


## The first button the text names, or &"" if it names none.
func first_action() -> StringName:
	return StringName(text.get_slice("{", 1).get_slice("}", 0)) if "{" in text else &""
#endregion

#region Private Functions
## Splits the text into lines, and each line into plain text and buttons.
func _rebuild() -> void:
	if not is_node_ready():
		return
	_lines.clear()
	for line in text.split("\n"):
		var parts: Array[Part] = []
		# Every second piece was inside brackets.
		var pieces: PackedStringArray = line.replace("}", "{").split("{")
		for i in pieces.size():
			if i % 2 == 1:
				parts.append(_button_part(StringName(pieces[i])))
			else:
				var plain: String = pieces[i]
				if plain.begins_with(":") and not parts.is_empty() and parts.back().icon != null:
					plain = plain.trim_prefix(":").strip_edges(true, false)
					parts.back().space_after = PICTURE_GAP
				if not plain.is_empty():
					parts.append(Part.new(plain))
		_lines.append(parts)
	queue_redraw()


func _button_part(action: StringName) -> Part:
	if Engine.is_editor_hint():
		return Part.new("{%s}" % action)  # The editor has no player's settings.
	if action not in InputLabels.PROMPT_ACTIONS:
		push_error("PromptLabel: %s names '%s', which isn't in InputLabels.PROMPT_ACTIONS." % [get_path(), action])
		return Part.new("{%s}" % action)
	var icon: Texture2D = InputIcons.icon_for(action) if InputIcons.are_on() else null
	return Part.new(InputLabels.name_for(action), action, icon)


func _uses_icons() -> bool:
	return not Engine.is_editor_hint() and InputIcons.are_on()


## Lines are taller with pictures on, even ones without a picture, so labels side by side line up.
func _line_height() -> int:
	if _uses_icons():
		return InputIcons.HEIGHT
	var font_height: float = get_theme_font(&"font").get_height(get_theme_font_size(&"font_size"))
	return ceili(font_height) + get_theme_constant(&"line_spacing", MenuStyle.TYPE_TEXT)


func _width_of(line: Array) -> int:
	var width: int = 0
	for part: Part in line:
		width += _width_of_part(part)
	return width


func _width_of_part(part: Part) -> int:
	if part.icon != null:
		return InputIcons.width_of(part.icon) + part.space_after
	return ceili(get_theme_font(&"font").get_string_size(part.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		get_theme_font_size(&"font_size")).x)
#endregion

#region Signal Handlers
func _on_setting_changed(_setting: StringName) -> void:
	_rebuild()  # Keybinds, Controller and Button Prompts all matter.
#endregion

#region Inner Classes
## A piece of a line: some text, or a button.
class Part:
	var text: String
	## The action a button is for, or &"" for plain text.
	var action: StringName
	## The button's picture, or null to show the text.
	var icon: Texture2D
	## Empty space to leave after the picture, in pixels.
	var space_after: int = 0

	func _init(part_text: String, part_action: StringName = &"", part_icon: Texture2D = null) -> void:
		text = part_text
		action = part_action
		icon = part_icon
#endregion
