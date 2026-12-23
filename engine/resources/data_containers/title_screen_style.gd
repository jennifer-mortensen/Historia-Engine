@tool
class_name TitleScreenStyle
extends Resource
## How a campaign's title screen looks and sounds. Set one as the Campaign's Title Screen.
## Any line left empty isn't shown.

#region Exports
@export_group("Text")
@export var title: String = ""
@export var subtitle: String = ""
## Shown after the © symbol at the bottom, such as "2026 Starcrossed".
@export var copyright: String = ""

@export_group("Fonts")
## Leave a font empty to use the project theme's. Leave a size at 0 to use the theme's.
## Pixel fonts only look crisp at their own size, so set a size only together with a
## font.
@export var title_font: Font
@export var title_font_size: int = 0
@export var subtitle_font: Font
@export var subtitle_font_size: int = 0
@export var copyright_font: Font
@export var copyright_font_size: int = 0

@export_group("Art")
## A picture that fills the screen, behind everything else.
@export var background_art: Texture2D
## A pattern tiled on both sides of the title, mirrored on the right.
@export var banner_pattern: Texture2D

@export_group("Sound")
## What plays on the title screen: music, ambience, or both.
@export var soundscape: SoundscapeData
#endregion
