@tool
@abstract
class_name MenuThemes
extends Object
## Finds the presets for the menus' colors. Every MenuTheme file in FOLDER, or in the
## campaign's own CAMPAIGN_FOLDER (next to its Campaign file), is one, so adding a preset
## takes no code and nothing to register.

#region Constants
## The presets every campaign has.
const FOLDER: String = "res://data/ui/menu_themes"
## The name of the folder next to a campaign's Campaign file that holds its own presets.
const CAMPAIGN_FOLDER: String = "menu_themes"
## The ID of the preset the game starts with. It's listed first.
const DEFAULT: StringName = &"historia"
## The ID that means the player's own colors. It's always last, and has no MenuTheme file,
## so find returns null for it.
const CUSTOM: StringName = &"custom"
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
	_load_folder(FOLDER)
	var campaign_folder: String = Campaigns.folder(CAMPAIGN_FOLDER)
	if not campaign_folder.is_empty() and DirAccess.dir_exists_absolute(campaign_folder):
		_load_folder(campaign_folder)
	_themes.sort_custom(_comes_first)


static func _load_folder(folder: String) -> void:
	for file in ResourceLoader.list_directory(folder):
		if file.ends_with("/"):
			continue  # A folder.
		var path: String = folder.path_join(file)
		var theme: MenuTheme = load(path) as MenuTheme
		if theme == null:
			push_error("MenuThemes: %s isn't a MenuTheme." % path)
		elif _themes.any(func(other: MenuTheme) -> bool: return other.id == theme.id):
			push_error("MenuThemes: %s has the same ID as another preset, '%s'." % [path, theme.id])
		else:
			_themes.append(theme)


static func _comes_first(theme: MenuTheme, other: MenuTheme) -> bool:
	if theme.id == DEFAULT or other.id == DEFAULT:
		return theme.id == DEFAULT and other.id != DEFAULT
	return theme.display_name.naturalnocasecmp_to(other.display_name) < 0
#endregion
