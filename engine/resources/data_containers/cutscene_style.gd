class_name CutsceneStyle
extends Resource
## Visual parameters for a cutscene: background, text appearance, and timing.

#region Export Variables
@export_group("Background")
## Solid color drawn behind everything.
@export var background_color: Color = Color.BLACK
## Optional image drawn over the background color. Leave empty for a plain color.
@export var background_texture: Texture2D

@export_group("Text")
## Leave empty to use the project theme's default font.
@export var font: Font
@export var font_size: int = 16
@export var font_color: Color = Color.WHITE
## How lines of text are aligned within the text window.
@export var text_alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER
## If on, the text is centered in the window as a block, while its lines keep
## the alignment above. With left alignment, lines share a left edge but the
## page as a whole sits in the middle.
@export var center_text_block: bool = true

@export_group("Text Window")
## Distance in pixels from the left edge of the screen to the text window.
@export var window_margin_left: int = 160
## Distance in pixels from the top edge of the screen to the text window.
@export var window_margin_top: int = 180
## Distance in pixels from the right edge of the screen to the text window.
@export var window_margin_right: int = 160
## Distance in pixels from the bottom edge of the screen to the text window.
@export var window_margin_bottom: int = 180

@export_group("Timing")
## How long the whole cutscene takes to fade in from nothing.
@export var fade_in_seconds: float = 1.5
## Pause after the cutscene has faded in, before the first page appears.
## Gives the player a moment to settle their eyes.
@export var opening_delay_seconds: float = 1.0
@export var fade_out_seconds: float = 0.5
## How fast scrolling text moves, in pixels per second.
@export var scroll_speed: float = 24.0
## Delay before each new beat (each new line of a page) starts fading in.
@export var beat_delay_seconds: float = 0.6
## How long each beat takes to fade in.
@export var beat_fade_seconds: float = 0.5
## Extra delay per character of the previous line, so longer lines get more reading time.
@export var reading_seconds_per_character: float = 0.025

@export_group("Continue Prompt")
## Shown below the text window once a page has fully appeared, while waiting for
## the player. Leave empty to show no prompt.
@export var continue_prompt_text: String = "[Press ACTION to continue.]"
## How long to wait after a page has fully appeared before the prompt fades in.
@export var continue_prompt_delay_seconds: float = 1.5

@export_group("Pauses")
## Characters that add an automatic pause after them. A manual [pause=N] right after one overrides it.
@export var pause_characters: String = "—…"
## How long the automatic pause lasts, in seconds.
@export var pause_character_seconds: float = 1.5
#endregion
