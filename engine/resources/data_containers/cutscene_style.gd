class_name CutsceneStyle
extends Resource
## Visual parameters for a cutscene: background, text appearance, and timing.

#region Constants
## What is shown while a page waits for the player.
enum ContinueIndicator {
	## A written prompt, such as "[Press Enter to continue]".
	Text,
	## A small bobbing arrow, like the dialogue balloon's. Nothing on the last page.
	Arrow,
}
#endregion

#region Exports
@export_group("Background")
## Solid color drawn behind everything.
@export var background_color: Color = Color.BLACK
## Optional image drawn over the background color. Leave empty for a plain color.
@export var background_texture: Texture2D

@export_group("Text")
## Leave empty to use the project theme's default font.
@export var font: Font
## Leave at 0 to use the project theme's default font size. Pixel fonts only
## look crisp at their native size (or exact multiples), so set this only
## together with a font of its own.
@export var font_size: int = 0
@export var font_color: Color = Color.WHITE
## How lines of text are aligned within the text window.
@export var text_alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER
## If on, the text is centered in the window as a block, while its lines keep
## the alignment above. With left alignment, lines share a left edge but the
## page as a whole sits in the middle.
@export var center_text_block: bool = true
## Where a page that fits sits in the text window, top to bottom. Top starts
## every page at the same height, so short and long pages line up; the text
## window's top margin is the padding above it.
@export var vertical_alignment: VerticalAlignment = VERTICAL_ALIGNMENT_TOP

@export_group("Text Window")
## Distance in pixels from the left edge of the screen to the text window.
@export var window_margin_left: int = 48
## Distance in pixels from the top edge of the screen to the text window.
@export var window_margin_top: int = 24
## Distance in pixels from the right edge of the screen to the text window.
@export var window_margin_right: int = 48
## Distance in pixels from the bottom edge of the screen to the text window.
@export var window_margin_bottom: int = 24

@export_group("Timing")
## How long the whole cutscene takes to fade in from nothing.
@export var fade_in_seconds: float = 1.5
## Pause after the cutscene has faded in, before the first page appears.
## Gives the player a moment to settle their eyes.
@export var opening_delay_seconds: float = 0.5
@export var fade_out_seconds: float = 0.5
## How fast scrolling text moves, in pixels per second.
@export var scroll_speed: float = 7.2
## Delay before each new beat (each new line of a page) starts fading in.
@export var beat_delay_seconds: float = 0.6
## How long each beat takes to fade in.
@export var beat_fade_seconds: float = 0.5
## Extra delay per character of the previous line, so longer lines get more reading time.
@export var reading_seconds_per_character: float = 0.025

@export_group("Continue Prompt")
## What is shown below the text window once a page has fully appeared.
@export var continue_indicator: ContinueIndicator = ContinueIndicator.Arrow
## Size of the arrow, as a multiple of its base size of 20 x 10 pixels.
@export var continue_arrow_scale: float = 0.5
## How far the arrow bobs up and down, in pixels.
@export var continue_arrow_bob_pixels: float = 2.0
## Text indicator only. {key} is replaced with the key or button that continues. A colon after it
## only shows with a name, not a picture: see PromptLabel.
## Leave empty to show no prompt.
@export var continue_prompt_text: String = "{key}: Continue"
## Text indicator only. Shown in place of the continue prompt on the last page,
## since continuing ends the cutscene. {key} works the same way.
@export var exit_prompt_text: String = "{key}: Exit"
## How long to wait after a page has fully appeared before the prompt or arrow fades in.
@export var continue_prompt_delay_seconds: float = 1.5

@export_group("Sound")
## Played when the player turns to the next page. Not played on the last page,
## where the press ends the cutscene. Leave empty for no sound.
@export var page_turn_sound: AudioStream
@export_range(-40.0, 6.0, 0.5, "suffix:dB") var page_turn_volume_db: float = 0.0

@export_group("Pauses")
## Characters that add an automatic pause after them. A manual [pause=N] right after one overrides it.
@export var pause_characters: String = "—…"
## How long the automatic pause lasts, in seconds.
@export var pause_character_seconds: float = 1.5
#endregion
