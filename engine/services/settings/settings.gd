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
const FILE_PATH: String = "user://settings.cfg"
const SECTION: String = "settings"

const REPEAT_DELAY: StringName = &"repeat_delay"
const REPEAT_INTERVAL: StringName = &"repeat_interval"

const WINDOW_MODE: StringName = &"window_mode"
const WINDOW_SCALE: StringName = &"window_scale"
const VSYNC: StringName = &"vsync"
## The most frames a second the game draws, or UNLIMITED.
const MAX_FRAME_RATE: StringName = &"max_frame_rate"
## The same, while another window has focus. It never raises Max Frame Rate.
const BACKGROUND_FRAME_RATE: StringName = &"background_frame_rate"
const ASPECT_RATIO: StringName = &"aspect_ratio"
## The shape of the picture on TV_SETS, which share one of their own. See picture_shape.
const TV_ASPECT_RATIO: StringName = &"tv_aspect_ratio"
const CRT_PRESET: StringName = &"crt_preset"
## Whether a TV smaller than the rest is drawn at its own size, or fills the screen.
const USE_TV_SIZE: StringName = &"use_tv_size"
## TODO: Nothing reads this yet. Anything that flashes or flickers over and over should
## flash only once while it's on.
const REDUCE_FLASHING: StringName = &"reduce_flashing"
## The knobs of an old TV, which adjust the picture whether or not there's a CRT preset.
## Each holds a list with one value per CrtPreset, in the same order, because every TV
## remembers its own. Use get_tv_control and set_tv_control for the TV in use.
const CONTRAST: StringName = &"contrast"
const BRIGHTNESS: StringName = &"brightness"
const SATURATION: StringName = &"saturation"
const HUE: StringName = &"hue"
const SHARPNESS: StringName = &"sharpness"
## Which of the TV's own choices, counted from 0: see ColorTemps.
const COLOR_TEMP: StringName = &"color_temp"
## In the order the settings screen shows them.
const PICTURE_CONTROLS: Array[StringName] = [CONTRAST, BRIGHTNESS, SATURATION, HUE, SHARPNESS,
	COLOR_TEMP]
## How the TV sounds, remembered by each CRT preset like the picture controls.
## TvSound applies them.
## Whether both speakers play the same: 0 is stereo, and 1 is mono.
const SOUND_MODE: StringName = &"sound_mode"
const BASS: StringName = &"bass"
const TREBLE: StringName = &"treble"
const BALANCE: StringName = &"balance"
## 0 is off, and 1 is on. It needs stereo.
const SURROUND: StringName = &"surround"
const SOUND_CONTROLS: Array[StringName] = [SOUND_MODE, SURROUND, BASS, TREBLE, BALANCE]

## Whether any number of sprites can share a row of the screen without flickering.
const REMOVE_SPRITE_LIMIT: StringName = &"remove_sprite_limit"
## Whether outlines count towards the sprite limit.
const OUTLINES_ADD_FLICKER: StringName = &"outlines_add_flicker"
const AMBIENT_LIGHT: StringName = &"ambient_light"
const DYNAMIC_SHADOWS: StringName = &"dynamic_shadows"
const WEATHER: StringName = &"weather"
const SMOOTH_DAY_NIGHT: StringName = &"smooth_day_night"
const SPRITE_ENHANCEMENTS: StringName = &"sprite_enhancements"
const EDGE_SCROLLING_FIX: StringName = &"edge_scrolling_fix"

const MASTER_VOLUME: StringName = &"master_volume"
const MUSIC_VOLUME: StringName = &"music_volume"
const SOUND_EFFECTS_VOLUME: StringName = &"sound_effects_volume"
const AMBIENT_VOLUME: StringName = &"ambient_volume"
## Whether the game is silent while another window has focus.
const MUTE_IN_BACKGROUND: StringName = &"mute_in_background"

const MODERN_MUSIC: StringName = &"modern_music"
const AUDIO_PROCESSING: StringName = &"audio_processing"
const AMBIENT_SOUNDS: StringName = &"ambient_sounds"
const MUMBLE_SPEECH: StringName = &"mumble_speech"
const FOOTSTEPS: StringName = &"footsteps"

## Whether to show buttons, such as "Enter", or name the action, such as "Confirm".
const BUTTON_PROMPTS: StringName = &"button_prompts"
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
## TV controls go from 0 to 50, and 25 leaves the picture or sound as it is. Color Temp
## is one of the choices in ColorTemps instead, and Sound Mode and Surround are one of
## two choices. Each has one value for every CrtPreset.
## Volumes go from 0 to 50. Message and combat speed go from 0, the fastest, to 10.
## Colors are palette IDs: see Palette.
const DEFAULTS: Dictionary = {
	REPEAT_DELAY: 0.35,
	REPEAT_INTERVAL: 0.1,

	WINDOW_MODE: WindowMode.FULLSCREEN,
	WINDOW_SCALE: 3,
	VSYNC: true,
	MAX_FRAME_RATE: 60,
	BACKGROUND_FRAME_RATE: 30,
	ASPECT_RATIO: AspectRatio.WIDESCREEN,
	TV_ASPECT_RATIO: AspectRatio.FOUR_BY_THREE,
	CRT_PRESET: CrtPreset.SCANLINE_FILTER,
	USE_TV_SIZE: true,
	REDUCE_FLASHING: false,
	CONTRAST: [25, 25, 25, 25, 25, 25],
	BRIGHTNESS: [25, 25, 25, 25, 25, 25],
	SATURATION: [25, 25, 25, 25, 25, 25],
	HUE: [25, 25, 25, 25, 25, 25],
	SHARPNESS: [25, 25, 25, 25, 25, 25],
	COLOR_TEMP: [0, 0, 0, 0, 2, 0],
	SOUND_MODE: [0, 0, 0, 0, 0, 1],
	BASS: [25, 25, 25, 25, 25, 25],
	TREBLE: [25, 25, 25, 25, 25, 25],
	BALANCE: [25, 25, 25, 25, 25, 25],
	SURROUND: [0, 0, 0, 0, 0, 0],

	REMOVE_SPRITE_LIMIT: true,
	OUTLINES_ADD_FLICKER: false,
	AMBIENT_LIGHT: true,
	DYNAMIC_SHADOWS: true,
	WEATHER: true,
	SMOOTH_DAY_NIGHT: true,
	SPRITE_ENHANCEMENTS: true,
	EDGE_SCROLLING_FIX: EdgeScrollingFix.FIX_OVERSCAN,

	MASTER_VOLUME: 50,
	MUSIC_VOLUME: 50,
	SOUND_EFFECTS_VOLUME: 50,
	AMBIENT_VOLUME: 50,
	MUTE_IN_BACKGROUND: false,

	MODERN_MUSIC: true,
	AUDIO_PROCESSING: true,
	AMBIENT_SOUNDS: true,
	MUMBLE_SPEECH: true,
	FOOTSTEPS: true,

	BUTTON_PROMPTS: true,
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
const MAX_VOLUME: int = 50
const MAX_TV_CONTROL: int = 50
## A frame rate setting that sets no limit. It's also what Engine.max_fps uses for that.
const UNLIMITED: int = 0
## The CRT presets that stand for a whole TV. These are meant to be 4:3, so they
## go by TV_ASPECT_RATIO, and show the TV's own display when its controls change.
const TV_SETS: Array[CrtPreset] = [CrtPreset.STUDIO, CrtPreset.LIVING_ROOM,
	CrtPreset.MILLENNIUM, CrtPreset.BEDROOM]
## The TV controls some CRT presets don't have, or can't change, as on the real sets. They're
## greyed out, and stay at their defaults.
## Color Temp goes by ColorTemps instead.
const MISSING_TV_CONTROLS: Dictionary[CrtPreset, Array] = {
	CrtPreset.LIVING_ROOM: [SOUND_MODE],
	CrtPreset.MILLENNIUM: [SOUND_MODE],
	CrtPreset.BEDROOM: [SHARPNESS, SOUND_MODE, BASS, TREBLE, BALANCE, SURROUND],
}
## The slowest message or combat speed. 0 is the fastest.
const MAX_SPEED: int = 10
const MAX_WINDOW_SCALE: int = 16
## The most see-through menus can be. See MenuColors.TRANSPARENCY_STEP.
const MAX_TRANSPARENCY: int = 20

## The settings that must be one of an enum's values, and which enum.
const ENUM_SETTINGS: Dictionary = {
	WINDOW_MODE: WindowMode,
	ASPECT_RATIO: AspectRatio,
	TV_ASPECT_RATIO: AspectRatio,
	CRT_PRESET: CrtPreset,
	EDGE_SCROLLING_FIX: EdgeScrollingFix,
	PROMPT_TYPE: PromptType,
}
## The settings that must be one of a list of numbers, and the list, in the order the
## settings screen shows them.
const NUMBER_CHOICES: Dictionary = {
	MAX_FRAME_RATE: [60, 120, 144, 165, 240, UNLIMITED],
	BACKGROUND_FRAME_RATE: [15, 30, 60, UNLIMITED],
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
	MESSAGE_SPEED: Vector2(0, MAX_SPEED),
	COMBAT_SPEED: Vector2(0, MAX_SPEED),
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
	_load()
	add_child(VideoDisplay.new())
	add_child(AudioMixer.new())
	add_child(TvSound.new())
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


## True if a setting is one of the TV's own controls, so every CRT preset has its own value.
func is_tv_control(setting: StringName) -> bool:
	return setting in PICTURE_CONTROLS or setting in SOUND_CONTROLS


## The value of a TV control for the CRT preset in use.
func get_tv_control(control: StringName) -> int:
	return get_value(control)[get_value(CRT_PRESET)]


## Changes a TV control for the CRT preset in use, and no other.
func set_tv_control(control: StringName, value: int) -> void:
	# A new list, so the saved values and the defaults never change with it.
	var values: Array = get_value(control).duplicate()
	values[get_value(CRT_PRESET)] = clampi(value, 0, tv_control_max(control, get_value(CRT_PRESET)))
	set_value(control, values)


## True if the sound is in mono, because the player chose it or the TV has one speaker.
func is_mono() -> bool:
	return get_tv_control(SOUND_MODE) == 1


## True if the CRT preset in use has this TV control, and the player can change it.
func has_tv_control(control: StringName) -> bool:
	var preset: CrtPreset = get_value(CRT_PRESET)
	if control == COLOR_TEMP:
		return ColorTemps.has_choices(preset)
	if control == SURROUND and is_mono():
		return false
	return control not in MISSING_TV_CONTROLS.get(preset, [])


## The highest value a TV control can have on a CRT preset. The lowest is 0.
func tv_control_max(control: StringName, preset: CrtPreset) -> int:
	if control == COLOR_TEMP:
		return maxi(ColorTemps.names(preset).size() - 1, 0)
	if control in [SOUND_MODE, SURROUND]:
		return 1
	return MAX_TV_CONTROL


## Puts these settings back to their defaults, on every CRT preset. Like any change, it's only
## kept by save().
func reset(settings: Array[StringName]) -> void:
	for setting: StringName in settings:
		set_value(setting, DEFAULTS[setting])


## Puts every picture control back to its default, for the CRT preset in use only.
func reset_picture() -> void:
	for control: StringName in PICTURE_CONTROLS:
		reset_tv_control(control)


## Puts a TV control back to its default, for the CRT preset in use only.
func reset_tv_control(control: StringName) -> void:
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
	if is_tv_control(setting):
		return value.size() == CrtPreset.size() and range(value.size()).all(func(preset: int) -> bool:
			var level: Variant = value[preset]
			return level is int and level >= 0 and level <= tv_control_max(setting, preset))
	if ENUM_SETTINGS.has(setting):
		return value in ENUM_SETTINGS[setting].values()
	if NUMBER_CHOICES.has(setting):
		return value in NUMBER_CHOICES[setting]
	if COLOR_SETS.has(setting):
		return COLOR_SETS[setting].colors.has(value)
	if setting == MENU_THEME:
		return value == MenuThemes.CUSTOM or MenuThemes.find(value) != null
	if RANGES.has(setting):
		var limits: Vector2 = RANGES[setting]
		return value >= limits.x and value <= limits.y
	return true
#endregion
