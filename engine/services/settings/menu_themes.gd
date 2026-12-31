@tool
@abstract
class_name MenuThemes
extends Object
## Finds the presets for the menus' colors. Every MenuTheme file in FOLDER is one, so adding a
## preset takes no code and nothing to register.

#region Constants
const FOLDER: String = "res://data/ui/menu_themes"
## The preset the game starts with if the campaign doesn't choose one.
const FALLBACK: MenuTheme = preload("res://data/ui/menu_themes/classic.tres")
## The ID that means the player's own colors. It's always last, and has no MenuTheme file,
## so find returns null for it.
const CUSTOM: StringName = &"custom"
## What the help box says while Custom is picked. A campaign can override it.
const CUSTOM_DESCRIPTION: StringName = &"menu_theme_custom_description"
#endregion

#region Variables
## Loaded the first time it's needed: see all.
static var _themes: Array[MenuTheme] = []
## Worked out along with them: see default_id.
static var _default_id: StringName = &""
#endregion

#region Public Functions
## Every preset: the default, then the rest by name.
static func all() -> Array[MenuTheme]:
	if _themes.is_empty():
		_load()
	return _themes


## The ID of the preset the game starts with: the campaign's Default Menu Theme, or
## FALLBACK if it has none.
static func default_id() -> StringName:
	all()
	return _default_id


## The preset with an ID, or null if there isn't one.
static func find(id: StringName) -> MenuTheme:
	for theme in all():
		if theme.id == id:
			return theme
	return null
#endregion

#region Private Functions
static func _load() -> void:
	_load_presets()
	_default_id = FALLBACK.id
	_use_campaign_default()
	_themes.sort_custom(_comes_first)


static func _use_campaign_default() -> void:
	var campaign: Campaign = Campaigns.current()
	if campaign == null or campaign.default_menu_theme == null:
		return
	if campaign.default_menu_theme in _themes:
		_default_id = campaign.default_menu_theme.id
	else:
		push_error("MenuThemes: the Default Menu Theme in %s, '%s', isn't one of the presets."
			% [campaign.resource_path, campaign.default_menu_theme.resource_path])


static func _load_presets() -> void:
	for file in ResourceLoader.list_directory(FOLDER):
		if file.ends_with("/"):
			continue  # A folder.
		var path: String = FOLDER.path_join(file)
		var theme: MenuTheme = load(path) as MenuTheme
		if theme == null:
			push_error("MenuThemes: %s isn't a MenuTheme." % path)
		elif _themes.any(func(other: MenuTheme) -> bool: return other.id == theme.id):
			push_error("MenuThemes: %s has the same ID as another preset, '%s'." % [path, theme.id])
		else:
			_themes.append(theme)


static func _comes_first(theme: MenuTheme, other: MenuTheme) -> bool:
	if theme.id == _default_id or other.id == _default_id:
		return theme.id == _default_id and other.id != _default_id
	return GameText.line(theme.display_name).naturalnocasecmp_to(GameText.line(other.display_name)) < 0
#endregion
