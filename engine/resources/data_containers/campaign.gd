@tool
class_name Campaign
extends Resource
## A campaign's own properties, like a Neverwinter Nights module's: where a new
## adventure starts, its title screen and its campaign-wide events. Each campaign has one,
## saved at the root of its folder. The engine finds the one in use through
## Campaigns.current(), never by a folder name.

#region Exports
## The area a new adventure starts in.
@export_file("*.tscn") var starting_area: String = ""
## The arrival point in the starting area where the party is placed. Does nothing yet:
## arrival points come with the Game scene (Refactor Plan, Phase 2).
@export var start_tag: String = ""
## How the title screen looks and sounds. Leave empty for a plain title screen.
@export var title_screen: TitleScreenStyle
## The menu colors players start with, and go back to when they reset. It has to be one of the
## presets in MenuThemes.FOLDER. Leave empty for MenuThemes.FALLBACK. To call a preset
## something else in this campaign, override its name in Text Overrides.
@export var default_menu_theme: MenuTheme
## The lines of the engine's own text this campaign changes, such as a menu's question. Leave
## empty to change none.
@export var text_overrides: TextTable

@export_group("Events")
## Runs when the player starts a new adventure, before the starting area loads. Use it
## for an intro cutscene. A CampaignScript with a static main(object_self); object_self
## is the title screen, so don't change it.
@export var on_new_adventure: Script
#endregion
