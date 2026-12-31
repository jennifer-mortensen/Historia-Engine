@abstract
class_name TvOverlay
extends Control
## A TV's own display of its volume and controls. Every TV has one in tv_display.tscn,
## which decides what it shows and how it looks. Its colors don't have to be on the NES
## palette, because it's the TV drawing them, not the game.

#region Constants
## What's selected when it's the reset, rather than a control.
const RESET: StringName = &"reset"
## Thin letters and digits, like the ones a TV draws. Both fonts have only letters, digits
## and a full stop (the small one also has a hyphen), and each is only drawn at its own size.
const FONT: Font = preload("res://assets/fonts/tv_text.fnt")
const FONT_SIZE: int = 13
const SMALL_FONT: Font = preload("res://assets/fonts/tv_text_small.fnt")
const SMALL_FONT_SIZE: int = 7
## Goes round everything, so it can be seen over any part of the game.
const OUTLINE: Color = Color.BLACK
#endregion

#region Exports
## The CRT preset whose TV this belongs to.
@export var preset: CrtPreset = null
## Whether this shows only the volume and the sound controls, for a TV whose sound comes from
## somewhere else. The TV has another display for its picture.
@export var sound_only: bool = false
## What this TV calls each of its controls, and its volume (master_volume), by setting. Leave
## out any it doesn't have.
@export var names: Dictionary[StringName, String] = {}
## A name color for some controls, by setting. The rest use Text Color.
@export var name_colors: Dictionary[StringName, Color] = {}
## What this TV calls each of its sound modes. Only needed if Names has Sound Mode.
@export var sound_mode_names: Dictionary[CrtPreset.SoundMode, String] = {}
## What this TV calls resetting its picture.
@export var reset_name: String = "RESET"
@export var text_color: Color = Color.WHITE
## The sound this TV makes when a control changes, such as a dial's click. Leave empty for
## none.
@export var change_sound: AudioStream = null
#endregion

#region Variables
## A TV control's setting, Settings.MASTER_VOLUME, RESET, or empty for none of them.
var selected: StringName = &""
## The part of the screen this can draw in.
var area: Rect2i = Rect2i()
#endregion

#region Hooks
## Shows what's selected, in this part of the screen. Called again whenever a control changes.
func update(what: StringName, new_area: Rect2i) -> void:
	selected = what
	area = new_area
	queue_redraw()


## Whether this is part of the picture on the tube, so the CRT filter changes it too.
func is_on_tube() -> bool:
	return true


## True if there's anything to show while this is selected.
func shows(what: StringName) -> bool:
	return what == RESET or names.has(what)
#endregion

#region Private Functions
## What this TV calls a control, or its reset.
func _name_of(what: StringName) -> String:
	return reset_name if what == RESET else names.get(what, "")


func _name_color(what: StringName) -> Color:
	return name_colors.get(what, text_color)


## The value of a control, or of the volume.
static func _value_of(what: StringName) -> int:
	return Settings.get_value(what) if what == Settings.MASTER_VOLUME else Settings.get_tv_control(what)


static func _highest_value_of(what: StringName) -> int:
	return Settings.MAX_VOLUME if what == Settings.MASTER_VOLUME else Settings.MAX_TV_CONTROL


## What this TV calls each choice of a control that picks from a list. Empty for one that
## doesn't.
func _choice_names(what: StringName) -> PackedStringArray:
	match what:
		Settings.COLOR_TEMP:
			return Settings.current_crt_preset().color_temp_names()
		Settings.SOUND_MODE:
			var modes: PackedStringArray = []
			for mode in Settings.current_crt_preset().sound_modes:
				modes.append(sound_mode_names.get(mode, ""))
			return modes
	return PackedStringArray()


## What this TV calls the choice in use, for a control that picks from a list.
func _choice_name(what: StringName) -> String:
	var index: int = _value_of(what)
	if what == Settings.SOUND_MODE:
		index = Settings.current_crt_preset().sound_modes.find(index)
	return _choice_names(what)[index]


static func _size_of(font: Font) -> int:
	return SMALL_FONT_SIZE if font == SMALL_FONT else FONT_SIZE


## How wide text is, without the space the font leaves after the last letter.
static func _text_width(text: String, font: Font) -> int:
	if text.is_empty():
		return 0
	var gap: int = 1 if font == SMALL_FONT else 2
	return int(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _size_of(font)).x) - gap


func _draw_text(text: String, left: int, baseline: int, font: Font, color: Color) -> void:
	for x in [-1, 0, 1]:
		for y in [-1, 0, 1]:
			if x != 0 or y != 0:
				draw_string(font, Vector2(left + x, baseline + y), text, HORIZONTAL_ALIGNMENT_LEFT,
					-1, _size_of(font), OUTLINE)
	draw_string(font, Vector2(left, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		_size_of(font), color)


func _draw_centered_text(text: String, baseline: int, font: Font, color: Color) -> void:
	_draw_text(text, int(area.get_center().x - _text_width(text, font) / 2.0), baseline, font, color)
#endregion
