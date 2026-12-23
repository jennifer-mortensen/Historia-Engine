@abstract
class_name MenuPalette
extends Object
## Which colors the menus are using right now: a preset's, or the player's own while the
## palette is Custom. MenuColors applies them; this only answers questions about them.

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
