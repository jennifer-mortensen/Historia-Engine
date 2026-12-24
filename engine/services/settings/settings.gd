extends Node
## The player's settings. Every setting is listed in DEFAULTS with its starting
## value. Read one with get_value and change one with set_value: a change applies at
## once and emits changed, so anything showing it can update. It's only written to
## disk by save(); until then, revert() undoes it.
## Code reads settings when it uses them, so changes take effect immediately.

#region Signals
## A setting changed. setting is its name, such as Settings.REPEAT_DELAY.
signal changed(setting: StringName)
#endregion

#region Enums
enum WindowMode { WINDOWED, FULLSCREEN }
## The shape of the game's picture: Screen.SIZE_HD or Screen.SIZE_SD.
enum AspectRatio { WIDESCREEN, FOUR_BY_THREE }
## Off, or one of the CRT presets in CrtPresets, in the same order.
enum CrtPreset { OFF, SCANLINE_FILTER, STUDIO, LIVING_ROOM, MILLENNIUM, BEDROOM }
enum EdgeScrollingFix { FIX_OVERSCAN, CROP_OVERSCAN, OFF }
## Which device's buttons the game shows. AUTO goes by the device in use; the rest always
## show that one's.
enum PromptType { AUTO, MOUSE_AND_KEYBOARD, NES, SNES, PLAYSTATION, XBOX }
#endregion

#region Constants
## TODO: Turn this back on before release. While testing, it's off so every launch starts
## with the default settings. Saving still works, but the file isn't read.
const LOAD_SAVED_SETTINGS: bool = false
const FILE_PATH: String = "user://settings.cfg"
const SECTION: String = "settings"

const REPEAT_DELAY: StringName = &"repeat_delay"
const REPEAT_INTERVAL: StringName = &"repeat_interval"

const WINDOW_MODE: StringName = &"window_mode"
const WINDOW_SCALE: StringName = &"window_scale"
const VSYNC: StringName = &"vsync"
const ASPECT_RATIO: StringName = &"aspect_ratio"
## The shape of the picture on TV_SETS, which share one of their own. See picture_shape.
const TV_ASPECT_RATIO: StringName = &"tv_aspect_ratio"
const CRT_PRESET: StringName = &"crt_preset"
## The knobs of an old TV, which adjust the picture whether or not there's a CRT preset.
## Each holds a list with one value per CrtPreset, in the same order, because every TV
## remembers its own. Use get_tv_control and set_tv_control for the TV in use.
const TV_CONTRAST: StringName = &"tv_contrast"
const TV_BRIGHTNESS: StringName = &"tv_brightness"
const TV_COLOR: StringName = &"tv_color"
const TV_TINT: StringName = &"tv_tint"
const TV_SHARPNESS: StringName = &"tv_sharpness"
## In the order the settings screen shows them.
const TV_CONTROLS: Array[StringName] = [TV_CONTRAST, TV_BRIGHTNESS, TV_COLOR, TV_TINT, TV_SHARPNESS]

const DISABLE_SPRITE_FLICKER: StringName = &"disable_sprite_flicker"
const OUTLINES_ARE_FREE: StringName = &"outlines_are_free"
const AMBIENT_LIGHT: StringName = &"ambient_light"
const DYNAMIC_SHADOWS: StringName = &"dynamic_shadows"
const WEATHER: StringName = &"weather"
const SMOOTH_DAY_NIGHT: StringName = &"smooth_day_night"
const SPRITE_ENHANCEMENTS: StringName = &"sprite_enhancements"
const EDGE_SCROLLING_FIX: StringName = &"edge_scrolling_fix"
## Whether to show buttons, such as "Enter", or name the action, such as "Confirm".
const BUTTON_PROMPTS: StringName = &"button_prompts"

const MASTER_VOLUME: StringName = &"master_volume"
const MUSIC_VOLUME: StringName = &"music_volume"
const SOUND_EFFECTS_VOLUME: StringName = &"sound_effects_volume"
const AMBIENT_VOLUME: StringName = &"ambient_volume"

const MODERN_MUSIC: StringName = &"modern_music"
const AUDIO_PROCESSING: StringName = &"audio_processing"
const AMBIENT_SOUNDS: StringName = &"ambient_sounds"
const MUMBLE_SPEECH: StringName = &"mumble_speech"
const FOOTSTEPS: StringName = &"footsteps"

const PROMPT_TYPE: StringName = &"prompt_type"

const BIND_KEY_UP: StringName = &"key_up"
const BIND_KEY_DOWN: StringName = &"key_down"
const BIND_KEY_LEFT: StringName = &"key_left"
const BIND_KEY_RIGHT: StringName = &"key_right"
const BIND_KEY_CONFIRM: StringName = &"key_confirm"
const BIND_KEY_CANCEL: StringName = &"key_cancel"
const BIND_KEY_MENU: StringName = &"key_menu"
const BIND_KEY_PREVIOUS_TAB: StringName = &"key_previous_tab"
const BIND_KEY_NEXT_TAB: StringName = &"key_next_tab"
const BIND_BUTTON_CONFIRM: StringName = &"button_confirm"
const BIND_BUTTON_CANCEL: StringName = &"button_cancel"
const BIND_BUTTON_MENU: StringName = &"button_menu"
const BIND_BUTTON_PREVIOUS_TAB: StringName = &"button_previous_tab"
const BIND_BUTTON_NEXT_TAB: StringName = &"button_next_tab"

const MESSAGE_SPEED: StringName = &"message_speed"
const COMBAT_SPEED: StringName = &"combat_speed"

## The ID of the palette that menu colors come from: see MenuThemes. MenuThemes.CUSTOM
## uses the player's own colors, below. They're kept while another palette is picked.
const MENU_THEME: StringName = &"menu_theme"
const CUSTOM_MENU_COLOR: StringName = &"custom_menu_color"
const CUSTOM_HIGHLIGHT_COLOR: StringName = &"custom_highlight_color"
const CUSTOM_BORDER_COLOR: StringName = &"custom_border_color"
## How see-through menus are, from 0 (solid) to MAX_TRANSPARENCY.
const TRANSPARENCY: StringName = &"transparency"

## Every setting and its default. A setting that isn't listed here doesn't exist.
## Repeat delay is how long a direction is held in a menu before it starts
## repeating; repeat interval is the time between repeats. Both in seconds.
## Keys are physical keycodes: where the key is, whatever letter is printed on it.
## Controller buttons go by position too: JOY_BUTTON_A is the bottom one.
## TV controls go from 0 to 50, and 25 leaves the picture as it is. Each has one value for
## every CrtPreset.
## Volumes go from 0 to 10. Message and combat speed go from 1, the fastest, to 9.
## Colors are palette IDs: see Palette.
const DEFAULTS: Dictionary = {
	REPEAT_DELAY: 0.35,
	REPEAT_INTERVAL: 0.1,

	WINDOW_MODE: WindowMode.WINDOWED,
	WINDOW_SCALE: 3,
	VSYNC: true,
	ASPECT_RATIO: AspectRatio.WIDESCREEN,
	TV_ASPECT_RATIO: AspectRatio.FOUR_BY_THREE,
	CRT_PRESET: CrtPreset.SCANLINE_FILTER,
	TV_CONTRAST: [25, 25, 25, 25, 25, 25],
	TV_BRIGHTNESS: [25, 25, 25, 25, 25, 25],
	TV_COLOR: [25, 25, 25, 25, 25, 25],
	TV_TINT: [25, 25, 25, 25, 25, 25],
	TV_SHARPNESS: [25, 25, 25, 25, 25, 25],

	DISABLE_SPRITE_FLICKER: true,
	OUTLINES_ARE_FREE: true,
	AMBIENT_LIGHT: true,
	DYNAMIC_SHADOWS: true,
	WEATHER: true,
	SMOOTH_DAY_NIGHT: true,
	SPRITE_ENHANCEMENTS: true,
	EDGE_SCROLLING_FIX: EdgeScrollingFix.FIX_OVERSCAN,
	BUTTON_PROMPTS: true,

	MASTER_VOLUME: 10,
	MUSIC_VOLUME: 10,
	SOUND_EFFECTS_VOLUME: 10,
	AMBIENT_VOLUME: 10,

	MODERN_MUSIC: true,
	AUDIO_PROCESSING: true,
	AMBIENT_SOUNDS: true,
	MUMBLE_SPEECH: true,
	FOOTSTEPS: true,

	PROMPT_TYPE: PromptType.AUTO,

	BIND_KEY_UP: KEY_W,
	BIND_KEY_DOWN: KEY_S,
	BIND_KEY_LEFT: KEY_A,
	BIND_KEY_RIGHT: KEY_D,
	BIND_KEY_CONFIRM: KEY_X,
	BIND_KEY_CANCEL: KEY_Z,
	BIND_KEY_MENU: KEY_ESCAPE,
	BIND_KEY_PREVIOUS_TAB: KEY_Q,
	BIND_KEY_NEXT_TAB: KEY_E,
	BIND_BUTTON_CONFIRM: JOY_BUTTON_A,
	BIND_BUTTON_CANCEL: JOY_BUTTON_B,
	BIND_BUTTON_MENU: JOY_BUTTON_BACK,
	BIND_BUTTON_PREVIOUS_TAB: JOY_BUTTON_LEFT_SHOULDER,
	BIND_BUTTON_NEXT_TAB: JOY_BUTTON_RIGHT_SHOULDER,

	MESSAGE_SPEED: 5,
	COMBAT_SPEED: 5,

	MENU_THEME: MenuThemes.DEFAULT,
	CUSTOM_MENU_COLOR: Palette.BLACK,
	CUSTOM_HIGHLIGHT_COLOR: Palette.NAVY,
	CUSTOM_BORDER_COLOR: Palette.WHITE,
	TRANSPARENCY: 0,
}

## The highest volume setting, which plays sounds as they were made.
const MAX_VOLUME: int = 10
const MAX_TV_CONTROL: int = 50
## The CRT presets that stand for a whole TV. These are meant to be 4:3, so they
## go by TV_ASPECT_RATIO, and show the TV's own bar when its controls change.
const TV_SETS: Array[CrtPreset] = [CrtPreset.STUDIO, CrtPreset.LIVING_ROOM,
	CrtPreset.MILLENNIUM, CrtPreset.BEDROOM]
## The slowest message or combat speed. 1 is the fastest.
const MAX_SPEED: int = 9
const MAX_WINDOW_SCALE: int = 16
## The most see-through menus can be. See MenuColors.TRANSPARENCY_STEP.
const MAX_TRANSPARENCY: int = 10

## The settings that must be one of an enum's values, and which enum.
const ENUM_SETTINGS: Dictionary = {
	WINDOW_MODE: WindowMode,
	ASPECT_RATIO: AspectRatio,
	TV_ASPECT_RATIO: AspectRatio,
	CRT_PRESET: CrtPreset,
	EDGE_SCROLLING_FIX: EdgeScrollingFix,
	PROMPT_TYPE: PromptType,
}
## The settings that must be a color, and the set of colors the player can pick from.
const COLOR_SETS: Dictionary = {
	CUSTOM_MENU_COLOR: preload("res://data/palette/color_sets/colors_menu.tres"),
	CUSTOM_HIGHLIGHT_COLOR: preload("res://data/palette/color_sets/colors_highlight.tres"),
	CUSTOM_BORDER_COLOR: preload("res://data/palette/color_sets/colors_border.tres"),
}
## The settings that must be a number from the first value to the second, both included.
const RANGES: Dictionary = {
	WINDOW_SCALE: Vector2(1, MAX_WINDOW_SCALE),
	MASTER_VOLUME: Vector2(0, MAX_VOLUME),
	MUSIC_VOLUME: Vector2(0, MAX_VOLUME),
	SOUND_EFFECTS_VOLUME: Vector2(0, MAX_VOLUME),
	AMBIENT_VOLUME: Vector2(0, MAX_VOLUME),
	MESSAGE_SPEED: Vector2(1, MAX_SPEED),
	COMBAT_SPEED: Vector2(1, MAX_SPEED),
	TRANSPARENCY: Vector2(0, MAX_TRANSPARENCY),
	REPEAT_DELAY: Vector2(0.05, 2.0),
	REPEAT_INTERVAL: Vector2(0.02, 1.0),
}
#endregion

#region Variables
## The current value of each setting, keyed by name. Starts as a copy of DEFAULTS.
var _values: Dictionary = DEFAULTS.duplicate()
## The values as they were last saved or loaded: what revert() goes back to.
var _saved_values: Dictionary = DEFAULTS.duplicate()
#endregion

#region Engine Callbacks
func _ready() -> void:
	if LOAD_SAVED_SETTINGS:
		_load()
	add_child(VideoDisplay.new())
	add_child(AudioMixer.new())
	add_child(InputMapper.new())
	add_child(MenuColors.new())
#endregion

#region Public Functions
## Returns the current value of a setting, such as Settings.CRT_PRESET.
func get_value(setting: StringName) -> Variant:
	if not DEFAULTS.has(setting):
		push_error("Settings: unknown setting '%s'." % setting)
		return null
	return _values[setting]

## Changes a setting and emits changed, unless the value is the same. Call save() to
## keep it.
func set_value(setting: StringName, value: Variant) -> void:
	if not DEFAULTS.has(setting):
		push_error("Settings: unknown setting '%s'." % setting)
		return
	if _values[setting] == value:
		return
	_values[setting] = value
	changed.emit(setting)


## Writes every setting to the settings file.
func save() -> void:
	_write(_values.duplicate())


## Undoes every change made since the last save.
func revert() -> void:
	for setting: StringName in DEFAULTS:
		set_value(setting, _saved_values[setting])


## True if a setting has changed since the last save.
func has_unsaved_changes() -> bool:
	return _values != _saved_values


## True if the CRT preset in use stands for a whole TV, rather than just scanlines.
func is_tv_set() -> bool:
	return get_value(CRT_PRESET) in TV_SETS


## The shape of the picture with the CRT preset in use. The TVs have a shape of their own,
## so stretching them leaves the other presets alone, and the other way round.
func picture_shape() -> AspectRatio:
	return get_value(TV_ASPECT_RATIO if is_tv_set() else ASPECT_RATIO)


## The value of one of TV_CONTROLS for the CRT preset in use.
func get_tv_control(control: StringName) -> int:
	return get_value(control)[get_value(CRT_PRESET)]


## Changes one of TV_CONTROLS for the CRT preset in use, and no other.
func set_tv_control(control: StringName, value: int) -> void:
	# A new list, so the saved values and the defaults never change with it.
	var values: Array = get_value(control).duplicate()
	values[get_value(CRT_PRESET)] = clampi(value, 0, MAX_TV_CONTROL)
	set_value(control, values)


## Puts every TV control back to its default, for the CRT preset in use only.
func reset_tv_controls() -> void:
	for control: StringName in TV_CONTROLS:
		set_tv_control(control, DEFAULTS[control][get_value(CRT_PRESET)])
#endregion

#region Private Functions
## Writes these values to the settings file, and remembers them as the saved ones.
func _write(values: Dictionary) -> void:
	var file: ConfigFile = ConfigFile.new()
	for setting: StringName in DEFAULTS:
		file.set_value(SECTION, setting, values[setting])
	var error: Error = file.save(FILE_PATH)
	if error != OK:
		push_warning("Settings: couldn't save to %s (error %d)." % [FILE_PATH, error])
		return
	_saved_values = values


## Reads the settings file. Anything missing or of the wrong type keeps its default.
func _load() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(FILE_PATH) != OK:
		return  # No file yet (first run): keep the defaults.
	for setting: StringName in DEFAULTS:
		var saved: Variant = file.get_value(SECTION, setting, DEFAULTS[setting])
		if typeof(saved) == typeof(DEFAULTS[setting]) and _is_valid(setting, saved):
			_values[setting] = saved
		else:
			push_warning("Settings: ignored a bad saved value for '%s'." % setting)
	_saved_values = _values.duplicate()


## True if a value makes sense for a setting. The settings file can be edited by hand
## or come from another version, so nothing in it is trusted.
func _is_valid(setting: StringName, value: Variant) -> bool:
	if setting in TV_CONTROLS:
		return value.size() == CrtPreset.size() and value.all(func(level: Variant) -> bool:
			return level is int and level >= 0 and level <= MAX_TV_CONTROL)
	if ENUM_SETTINGS.has(setting):
		return value in ENUM_SETTINGS[setting].values()
	if COLOR_SETS.has(setting):
		return COLOR_SETS[setting].colors.has(value)
	if setting == MENU_THEME:
		return value == MenuThemes.CUSTOM or MenuThemes.find(value) != null
	if RANGES.has(setting):
		var limits: Vector2 = RANGES[setting]
		return value >= limits.x and value <= limits.y
	return true
#endregion
