@tool
@abstract
class_name MenuThemes
extends Object
## Finds the presets for the menus' colors. Every MenuTheme file in FOLDER is one, so
## adding a preset takes no code.

#region Constants
const FOLDER: String = "res://data/ui/menu_themes"
## The ID of the preset the game starts with. It's listed first.
const DEFAULT: StringName = &"historia"
## The ID that means the player's own colors. It's always last, and has no MenuTheme file,
## so find returns null for it.
const CUSTOM: StringName = &"custom"
## What the Palette row calls it.
const CUSTOM_NAME: String = "Custom"
#endregion

#region Variables
## Loaded the first time it's needed: see all.
static var _themes: Array[MenuTheme] = []
#endregion

#region Public Functions
## Every preset: the default, then the rest by name.
static func all() -> Array[MenuTheme]:
	if _themes.is_empty():
		_load()
	return _themes


## The preset with an ID, or null if there isn't one.
static func find(id: StringName) -> MenuTheme:
	for theme in all():
		if theme.id == id:
			return theme
	return null
#endregion

#region Private Functions
static func _load() -> void:
	for file in ResourceLoader.list_directory(FOLDER):
		if file.ends_with("/"):
			continue  # A folder.
		var theme: MenuTheme = load(FOLDER.path_join(file)) as MenuTheme
		if theme == null:
			push_error("MenuThemes: %s isn't a MenuTheme." % file)
		elif _themes.any(func(other: MenuTheme) -> bool: return other.id == theme.id):
			push_error("MenuThemes: %s has the same ID as another preset, '%s'." % [file, theme.id])
		else:
			_themes.append(theme)
	_themes.sort_custom(_comes_first)


static func _comes_first(theme: MenuTheme, other: MenuTheme) -> bool:
	if theme.id == DEFAULT or other.id == DEFAULT:
		return theme.id == DEFAULT and other.id != DEFAULT
	return theme.display_name.naturalnocasecmp_to(other.display_name) < 0
#endregion
