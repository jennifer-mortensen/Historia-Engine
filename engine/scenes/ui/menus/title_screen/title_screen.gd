extends Control
## The title screen: the campaign's title, and the main menu as a carousel. This script
## decides what each option does. How the screen looks and sounds comes from the
## campaign's TitleScreenStyle; with no campaign, it's a plain screen with New Adventure
## greyed out.

#region Constants
const SETTINGS_SCREEN: PackedScene = preload("res://engine/scenes/ui/menus/settings_screen/settings_screen.tscn")
const CREDITS_SCREEN: PackedScene = preload("res://engine/scenes/ui/menus/credits_screen/credits_screen.tscn")
## A path, not a preload: Game leads back here through the Game menu, and scenes that preload
## each other in a loop give errors.
const GAME: String = "res://engine/scenes/game/game.tscn"
#endregion

#region Variables
var _campaign: Campaign = null
## The soundscape this screen pushed, popped again when it closes.
var _soundscape: SoundscapeData = null
#endregion

#region Engine Callbacks
func _ready() -> void:
	_campaign = Campaigns.current()
	if _campaign != null:
		_apply_style(_campaign.title_screen)
	# The options that need a saved adventure.
	var has_saves: bool = SaveSystem.has_saves()
	for option: MenuOption in [%Continue, %LoadAdventure, %DeleteAdventure]:
		option.disabled = not has_saves
	%NewAdventure.disabled = _campaign == null or _campaign.starting_area.is_empty()
	%NewAdventure.chosen.connect(_on_new_adventure_chosen)
	%Settings.chosen.connect(_on_settings_chosen)
	%Credits.chosen.connect(_on_credits_chosen)
	%Quit.chosen.connect(_on_quit_chosen)
	MenuStack.push(%Carousel)


func _exit_tree() -> void:
	Soundscape.pop(_soundscape)
#endregion

#region Private Functions
## Shows the style's text, fonts, art and sound. Anything it leaves empty stays hidden.
func _apply_style(style: TitleScreenStyle) -> void:
	if style == null:
		return
	_set_label(%Title, style.title, style.title_font, style.title_font_size)
	_set_label(%Subtitle, style.subtitle, style.subtitle_font, style.subtitle_font_size)
	_set_label(%CopyrightText, style.copyright, style.copyright_font, style.copyright_font_size)
	%Copyright.visible = not style.copyright.is_empty()
	%BackgroundArt.texture = style.background_art
	for cloth: TextureRect in [%BannerLeft, %BannerRight]:
		cloth.texture = style.banner_pattern
	_soundscape = style.soundscape
	Soundscape.push(_soundscape)


func _set_label(label: Label, text: String, font: Font, font_size: int) -> void:
	label.text = text
	label.visible = not text.is_empty()
	if font != null:
		label.add_theme_font_override(&"font", font)
	if font_size > 0:
		label.add_theme_font_size_override(&"font_size", font_size)
#endregion

#region Signal Handlers
func _on_new_adventure_chosen() -> void:
	# Out of the way while the campaign's script runs, so it can't be chosen twice.
	MenuStack.pop(%Carousel)
	await Scripting.execute(self, _campaign.on_new_adventure)
	GameView.change_scene_to_file(GAME)


func _on_settings_chosen() -> void:
	var settings: SettingsScreen = Screens.open(SETTINGS_SCREEN, self) as SettingsScreen
	settings.shows_game = false


func _on_credits_chosen() -> void:
	Screens.open(CREDITS_SCREEN, self)


func _on_quit_chosen() -> void:
	get_tree().quit()
#endregion
