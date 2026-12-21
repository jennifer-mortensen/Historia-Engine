class_name MenuColors
extends Node
## Applies the player's menu colors to the game's theme, so every menu changes at once.
## The colors come from a preset (see MenuThemes), or from the player's own choices while
## the palette is Custom. The rest follow from those, so they're always easy to read.
## Settings adds one when the game starts. The theme file itself never changes.

#region Constants
## The settings that change how menus look.
const SETTINGS_USED: Array[StringName] = [
	Settings.MENU_THEME,
	Settings.CUSTOM_MENU_COLOR,
	Settings.CUSTOM_HIGHLIGHT_COLOR,
	Settings.CUSTOM_BORDER_COLOR,
	Settings.TRANSPARENCY,
]

## Disabled text uses the first of these that's readable on what's behind it.
const DISABLED_ON_MENU: Array[StringName] = [Palette.DARK_GREY, Palette.GREY]
const DISABLED_ON_HIGHLIGHT: Array[StringName] = [Palette.BLACK, Palette.DARK_GREY, Palette.GREY]
## The least contrast disabled text can have. It's low, because it's meant to look faded:
## just low enough for dark grey on Navy.
const DISABLED_CONTRAST: float = 2.35

## How much opacity each point of Transparency takes off a menu's background, from 0 to 1.
const TRANSPARENCY_STEP: float = 0.02

## The colors in the frame's image that stand for its border and corners. Every other
## solid pixel is background.
const IMAGE_BORDER: Color = Color("#FFFFFF")
const IMAGE_CORNER: Color = Color("#686868")
#endregion

#region Variables
var _theme: Theme = ThemeDB.get_project_theme()
## The frame's image as it was drawn, to recolor from each time.
var _frame_image: Image
var _frame_style: StyleBoxTexture
var _bar_style: StyleBoxFlat
#endregion

#region Engine Callbacks
func _ready() -> void:
	# Copies, so other things that share these styles keep their own look.
	_frame_style = _theme.get_stylebox(&"panel", MenuStyle.VARIATION_FRAME).duplicate()
	_frame_image = _frame_style.texture.get_image()
	_frame_image.convert(Image.FORMAT_RGBA8)
	_bar_style = _theme.get_stylebox(&"panel", MenuStyle.VARIATION_BAR).duplicate()
	_theme.set_stylebox(&"panel", MenuStyle.VARIATION_FRAME, _frame_style)
	_theme.set_stylebox(&"panel", MenuStyle.VARIATION_BAR, _bar_style)

	Settings.changed.connect(_on_setting_changed)
	_apply()
#endregion

#region Public Functions
## True while the palette is Custom: the player's own colors.
static func is_custom() -> bool:
	return Settings.get_value(Settings.MENU_THEME) == MenuThemes.CUSTOM


## The palette ID of the color in use for one of the custom color settings, such as
## Settings.CUSTOM_MENU_COLOR. Unless the palette is Custom, that's the preset's color.
static func color_in_use(setting: StringName) -> StringName:
	if is_custom():
		return Settings.get_value(setting)
	var preset: MenuTheme = MenuThemes.find(Settings.get_value(Settings.MENU_THEME))
	match setting:
		Settings.CUSTOM_MENU_COLOR:
			return preset.menu_color
		Settings.CUSTOM_HIGHLIGHT_COLOR:
			return preset.highlight_color
		_:
			return preset.border_color


## The palette ID of the accent color in use. A preset has its own. Custom colors use the
## lightest shade of the menu's own ramp, so it always suits the menu. Black has no other
## shades, so it uses gold.
static func accent_in_use() -> StringName:
	if not is_custom():
		return MenuThemes.find(Settings.get_value(Settings.MENU_THEME)).accent_color
	var menu: StringName = color_in_use(Settings.CUSTOM_MENU_COLOR)
	return Palette.GOLD if menu == Palette.BLACK else Palette.lightest(menu)
#endregion

#region Private Functions
func _apply() -> void:
	var menu: StringName = color_in_use(Settings.CUSTOM_MENU_COLOR)
	var highlight: StringName = color_in_use(Settings.CUSTOM_HIGHLIGHT_COLOR)
	var border: StringName = color_in_use(Settings.CUSTOM_BORDER_COLOR)

	_theme.set_color(MenuStyle.COLOR_FILL, MenuStyle.VARIATION_FRAME, Palette.color_of(menu))
	_theme.set_color(MenuStyle.COLOR_BORDER, MenuStyle.VARIATION_FRAME, Palette.color_of(border))
	_bar_style.bg_color = Palette.color_of(highlight)
	_set_text_color(MenuStyle.VARIATION_ACCENT, accent_in_use())
	_set_text_color(MenuStyle.VARIATION_DISABLED, _first_readable(DISABLED_ON_MENU, menu))
	_set_text_color(MenuStyle.VARIATION_DISABLED_SELECTED, _first_readable(DISABLED_ON_HIGHLIGHT, highlight))
	_draw_frame(menu, border)


func _set_text_color(variation: StringName, id: StringName) -> void:
	_theme.set_color(&"font_color", variation, Palette.color_of(id))


## The first color that can be read on a background, or the last if none can.
func _first_readable(ids: Array[StringName], background: StringName) -> StringName:
	for id in ids:
		if Palette.contrast(id, background) >= DISABLED_CONTRAST:
			return id
	return ids.back()


## Recolors the frame's image.
func _draw_frame(menu: StringName, border: StringName) -> void:
	var fill_color: Color = Palette.color_of(menu)
	fill_color.a = 1.0 - TRANSPARENCY_STEP * Settings.get_value(Settings.TRANSPARENCY)
	var border_color: Color = Palette.color_of(border)
	# A darker shade rounds off the corners. The shade below white is too light for that.
	var corner: StringName = Palette.DARK_GREY if border == Palette.WHITE else Palette.darker(border)
	var corner_color: Color = Palette.color_of(corner)

	var image: Image = _frame_image.duplicate()
	for y in image.get_height():
		for x in image.get_width():
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a == 0.0:
				continue
			if pixel.is_equal_approx(IMAGE_BORDER):
				image.set_pixel(x, y, border_color)
			elif pixel.is_equal_approx(IMAGE_CORNER):
				image.set_pixel(x, y, corner_color)
			else:
				image.set_pixel(x, y, fill_color)
	_frame_style.texture = ImageTexture.create_from_image(image)
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	if SETTINGS_USED.has(setting):
		_apply()
#endregion
