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
## STATIC is a simple shadow under each character and object. DYNAMIC adds the shadows lights cast,
## so with Ambient Light off it looks the same as STATIC.
enum Shadows { OFF, STATIC, DYNAMIC }
enum ButtonPrompts { ICONS, TEXT }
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
## The shape of the picture on the TVs, which share one of their own. See picture_shape.
const TV_ASPECT_RATIO: StringName = &"tv_aspect_ratio"
## The ID of the CRT preset in use: see CrtPresets. current_crt_preset finds the preset.
const CRT_PRESET: StringName = &"crt_preset"
## Whether a TV smaller than the rest is drawn at its own size, or fills the screen.
const USE_TV_SIZE: StringName = &"use_tv_size"
## TODO: Nothing reads this yet. Anything that flashes or flickers over and over should
## flash only once while it's on.
const REDUCE_FLASHING: StringName = &"reduce_flashing"
## The knobs of an old TV, which adjust the picture whether or not there's a CRT preset.
## Every CRT preset remembers its own, so each holds only the values the player has changed, by
## the preset's ID. Use get_tv_control and set_tv_control for the preset in use.
const CONTRAST: StringName = &"contrast"
const BRIGHTNESS: StringName = &"brightness"
const SATURATION: StringName = &"saturation"
const HUE: StringName = &"hue"
const SHARPNESS: StringName = &"sharpness"
## Which of the TV's own choices, counted from 0: see CrtPreset.color_temps.
const COLOR_TEMP: StringName = &"color_temp"
## In the order the settings screen shows them.
const PICTURE_CONTROLS: Array[StringName] = [CONTRAST, BRIGHTNESS, SATURATION, HUE, SHARPNESS,
	COLOR_TEMP]
## How the TV sounds, remembered by each CRT preset like the picture controls.
## TvSound applies them.
## Which CrtPreset.SoundMode the speakers are in. Each preset lists the ones it has.
const SOUND_MODE: StringName = &"sound_mode"
const BASS: StringName = &"bass"
const TREBLE: StringName = &"treble"
const BALANCE: StringName = &"balance"
const SOUND_CONTROLS: Array[StringName] = [SOUND_MODE, BASS, TREBLE, BALANCE]

## Whether any number of sprites can share a row of the screen without flickering.
const REMOVE_SPRITE_LIMIT: StringName = &"remove_sprite_limit"
## Whether outlines count towards the sprite limit.
const OUTLINES_ADD_FLICKER: StringName = &"outlines_add_flicker"
const AMBIENT_LIGHT: StringName = &"ambient_light"
const SHADOWS: StringName = &"shadows"
const WEATHER: StringName = &"weather"
const SMOOTH_DAY_NIGHT: StringName = &"smooth_day_night"
const SPRITE_ENHANCEMENTS: StringName = &"sprite_enhancements"
## Whether the scrolling artifacts at the edge of the screen are hidden.
const EDGE_SCROLLING_FIX: StringName = &"edge_scrolling_fix"

const MASTER_VOLUME: StringName = &"master_volume"
const MUSIC_VOLUME: StringName = &"music_volume"
const SOUND_EFFECTS_VOLUME: StringName = &"sound_effects_volume"
## Everything heard when characters talk.
const SPEECH_VOLUME: StringName = &"speech_volume"
const AMBIENT_VOLUME: StringName = &"ambient_volume"
## Whether the game is silent while another window has focus.
const MUTE_IN_BACKGROUND: StringName = &"mute_in_background"

const MODERN_MUSIC: StringName = &"modern_music"
const AUDIO_PROCESSING: StringName = &"audio_processing"
const AMBIENT_SOUNDS: StringName = &"ambient_sounds"
const MUMBLE_SPEECH: StringName = &"mumble_speech"
const FOOTSTEPS: StringName = &"footsteps"

## Whether prompts show a picture of the button, or its name. See InputIcons.
const BUTTON_PROMPTS: StringName = &"button_prompts"
## What the player is playing with: a ControllerProfile's ID, Controllers.AUTO or
## Controllers.MOUSE_AND_KEYBOARD. It decides the buttons they have, what prompts call them, and
## which bindings the settings show.
const CONTROLLER: StringName = &"controller"

const BIND_KEY_UP: StringName = &"key_up"
const BIND_KEY_DOWN: StringName = &"key_down"
const BIND_KEY_LEFT: StringName = &"key_left"
const BIND_KEY_RIGHT: StringName = &"key_right"
const BIND_KEY_CONFIRM: StringName = &"key_confirm"
const BIND_KEY_CANCEL: StringName = &"key_cancel"
const BIND_KEY_MENU: StringName = &"key_menu"
const BIND_KEY_PREVIOUS_TAB: StringName = &"key_previous_tab"
const BIND_KEY_NEXT_TAB: StringName = &"key_next_tab"
## Every controller remembers its own buttons, so each of these holds only the ones the player has
## changed, by the controller's ID. Use InputBindings to read and change them.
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
## Controller buttons start with nothing changed: each ControllerProfile says where they start.
## TV controls start with nothing changed: TV_CONTROL_DEFAULTS and each CrtPreset say where
## they start.
## Volumes go from 0 to 50. Message and combat speed go from 0, the fastest, to 10.
## Colors are palette IDs: see Palette.
## The menu theme is empty here because the campaign picks it: ask default_of for the real one.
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
	CRT_PRESET: CrtPresets.DEFAULT,
	USE_TV_SIZE: true,
	REDUCE_FLASHING: false,
	CONTRAST: {},
	BRIGHTNESS: {},
	SATURATION: {},
	HUE: {},
	SHARPNESS: {},
	COLOR_TEMP: {},
	SOUND_MODE: {},
	BASS: {},
	TREBLE: {},
	BALANCE: {},

	REMOVE_SPRITE_LIMIT: true,
	OUTLINES_ADD_FLICKER: false,
	AMBIENT_LIGHT: true,
	SHADOWS: Shadows.DYNAMIC,
	WEATHER: true,
	SMOOTH_DAY_NIGHT: true,
	SPRITE_ENHANCEMENTS: true,
	EDGE_SCROLLING_FIX: true,

	MASTER_VOLUME: MAX_VOLUME,
	MUSIC_VOLUME: MAX_VOLUME,
	SOUND_EFFECTS_VOLUME: MAX_VOLUME,
	SPEECH_VOLUME: MAX_VOLUME,
	AMBIENT_VOLUME: MAX_VOLUME,
	MUTE_IN_BACKGROUND: false,

	MODERN_MUSIC: true,
	AUDIO_PROCESSING: true,
	AMBIENT_SOUNDS: true,
	MUMBLE_SPEECH: true,
	FOOTSTEPS: true,

	BUTTON_PROMPTS: ButtonPrompts.ICONS,
	CONTROLLER: Controllers.AUTO,

	BIND_KEY_UP: KEY_W,
	BIND_KEY_DOWN: KEY_S,
	BIND_KEY_LEFT: KEY_A,
	BIND_KEY_RIGHT: KEY_D,
	BIND_KEY_CONFIRM: KEY_X,
	BIND_KEY_CANCEL: KEY_Z,
	BIND_KEY_MENU: KEY_ESCAPE,
	BIND_KEY_PREVIOUS_TAB: KEY_Q,
	BIND_KEY_NEXT_TAB: KEY_E,
	BIND_BUTTON_CONFIRM: {},
	BIND_BUTTON_CANCEL: {},
	BIND_BUTTON_MENU: {},
	BIND_BUTTON_PREVIOUS_TAB: {},
	BIND_BUTTON_NEXT_TAB: {},

	MESSAGE_SPEED: 5,
	COMBAT_SPEED: 5,

	MENU_THEME: &"",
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
## Every TV control, and where it starts unless the CRT preset says otherwise in its
## control_defaults. They go from 0 to MAX_TV_CONTROL, and the middle leaves the picture or
## sound as it is. Color Temp and Sound Mode pick from a short list instead.
const TV_CONTROL_DEFAULTS: Dictionary[StringName, int] = {
	CONTRAST: 25,
	BRIGHTNESS: 25,
	SATURATION: 25,
	HUE: 25,
	SHARPNESS: 25,
	COLOR_TEMP: 0,
	SOUND_MODE: CrtPreset.SoundMode.STEREO,
	BASS: 25,
	TREBLE: 25,
	BALANCE: 25,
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
	SHADOWS: Shadows,
	BUTTON_PROMPTS: ButtonPrompts,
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
	SPEECH_VOLUME: Vector2(0, MAX_VOLUME),
	AMBIENT_VOLUME: Vector2(0, MAX_VOLUME),
	MESSAGE_SPEED: Vector2(0, MAX_SPEED),
	COMBAT_SPEED: Vector2(0, MAX_SPEED),
	TRANSPARENCY: Vector2(0, MAX_TRANSPARENCY),
	REPEAT_DELAY: Vector2(0.05, 2.0),
	REPEAT_INTERVAL: Vector2(0.02, 1.0),
}
#endregion

#region Variables
## The current value of each setting, keyed by name. Starts with the defaults.
var _values: Dictionary = _all_defaults()
## The values as they were last saved or loaded: what revert() goes back to.
var _saved_values: Dictionary = _values.duplicate()
#endregion

#region Engine Callbacks
func _ready() -> void:
	_check_crt_presets()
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

## The value a setting starts with, and goes back to when it's reset.
func default_of(setting: StringName) -> Variant:
	return MenuThemes.default_id() if setting == MENU_THEME else DEFAULTS[setting]


## True if a value makes sense for a setting. The settings file can be edited by hand
## or come from another version, so nothing in it is trusted.
func is_valid(setting: StringName, value: Variant) -> bool:
	if is_tv_control(setting):
		return value.keys().all(func(id: Variant) -> bool:
			var preset: CrtPreset = CrtPresets.find(id) if id is StringName else null
			if preset == null:
				return id is StringName  # From a preset that's gone. It does no harm.
			var level: Variant = value[id]
			if setting == SOUND_MODE:
				return level in preset.sound_modes
			return level is int and level >= 0 and level <= tv_control_max(setting, preset))
	if InputBindings.is_button_setting(setting):
		return value.keys().all(func(controller: Variant) -> bool:
			return InputBindings.is_valid_button(setting, controller, value[controller]))
	if setting == CONTROLLER:
		return value in [Controllers.AUTO, Controllers.MOUSE_AND_KEYBOARD] or Controllers.find(value) != null
	if setting == CRT_PRESET:
		return CrtPresets.find(value) != null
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


## The CRT preset in use.
func current_crt_preset() -> CrtPreset:
	return CrtPresets.find(get_value(CRT_PRESET))


## True if the CRT preset in use stands for a whole TV, rather than just a filter.
func is_tv_set() -> bool:
	return current_crt_preset().is_tv


## The shape of the picture with the CRT preset in use. The TVs have a shape of their own,
## so stretching them leaves the other presets alone, and the other way round.
func picture_shape() -> AspectRatio:
	return get_value(TV_ASPECT_RATIO if is_tv_set() else ASPECT_RATIO)


## True if a setting is one of the TV's own controls, so every CRT preset has its own value.
func is_tv_control(setting: StringName) -> bool:
	return TV_CONTROL_DEFAULTS.has(setting)


## The value of a TV control for the CRT preset in use.
func get_tv_control(control: StringName) -> int:
	var preset: CrtPreset = current_crt_preset()
	return get_value(control).get(preset.id, tv_control_default(control, preset))


## Changes a TV control for the CRT preset in use, and no other.
func set_tv_control(control: StringName, value: int) -> void:
	var preset: CrtPreset = current_crt_preset()
	var level: int = clampi(value, 0, tv_control_max(control, preset))
	# A new Dictionary, so the saved values and the defaults never change with it.
	var levels: Dictionary = get_value(control).duplicate()
	if level == tv_control_default(control, preset):
		levels.erase(preset.id)
	else:
		levels[preset.id] = level
	set_value(control, levels)


## True if the sound is in mono, because the player chose it or the TV has one speaker.
func is_mono() -> bool:
	return get_tv_control(SOUND_MODE) == CrtPreset.SoundMode.MONO


## True if the CRT preset in use has this TV control, and the player can change it.
func has_tv_control(control: StringName) -> bool:
	var preset: CrtPreset = current_crt_preset()
	if control == COLOR_TEMP:
		return not preset.color_temps.is_empty()
	if control == SOUND_MODE:
		return preset.sound_modes.size() > 1
	return control not in preset.missing_controls


## Where a TV control starts on a CRT preset.
func tv_control_default(control: StringName, preset: CrtPreset) -> int:
	return preset.control_defaults.get(control, TV_CONTROL_DEFAULTS[control])


## The highest value a TV control can have on a CRT preset. The lowest is 0.
func tv_control_max(control: StringName, preset: CrtPreset) -> int:
	if control == COLOR_TEMP:
		return maxi(preset.color_temps.size() - 1, 0)
	if control == SOUND_MODE:
		return CrtPreset.SoundMode.size() - 1
	return MAX_TV_CONTROL


## Puts these settings back to their defaults, on every CRT preset. Like any change, it's only
## kept by save().
func reset(settings: Array[StringName]) -> void:
	for setting: StringName in settings:
		set_value(setting, default_of(setting))


## Puts every picture control back to its default, for the CRT preset in use only.
func reset_picture() -> void:
	for control: StringName in PICTURE_CONTROLS:
		reset_tv_control(control)


## Puts a TV control back to its default, for the CRT preset in use only.
func reset_tv_control(control: StringName) -> void:
	set_tv_control(control, tv_control_default(control, current_crt_preset()))
#endregion

#region Private Functions
func _all_defaults() -> Dictionary:
	var defaults: Dictionary = {}
	for setting: StringName in DEFAULTS:
		defaults[setting] = default_of(setting)
	return defaults


## Reports mistakes in the CRT preset files, which would otherwise only show up as a control
## that does nothing, or a preset that can't be picked.
func _check_crt_presets() -> void:
	var ids: Array[StringName] = []
	for preset in CrtPresets.ALL:
		if preset.id.is_empty():
			push_error("Settings: the CRT preset %s has no ID." % preset.resource_path)
		elif preset.id in ids:
			push_error("Settings: the CRT preset %s has the same ID as another, '%s'." % [preset.resource_path, preset.id])
		ids.append(preset.id)
		for control: StringName in preset.missing_controls + preset.control_defaults.keys():
			if not is_tv_control(control):
				push_error("Settings: the CRT preset %s names '%s', which isn't a TV control." % [preset.resource_path, control])
		if tv_control_default(SOUND_MODE, preset) not in preset.sound_modes:
			push_error("Settings: the CRT preset %s starts in a sound mode that isn't in its Sound Modes." % preset.resource_path)
	if CrtPresets.DEFAULT not in ids:
		push_error("Settings: no CRT preset has the default ID, '%s'." % CrtPresets.DEFAULT)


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
		var saved: Variant = file.get_value(SECTION, setting, _values[setting])
		if typeof(saved) == typeof(DEFAULTS[setting]) and is_valid(setting, saved):
			_values[setting] = saved
		else:
			push_warning("Settings: ignored a bad saved value for '%s'." % setting)
	_saved_values = _values.duplicate()
#endregion
