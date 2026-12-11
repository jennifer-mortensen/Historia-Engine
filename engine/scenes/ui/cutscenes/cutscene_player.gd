class_name CutscenePlayer
extends CanvasLayer
## Plays a cutscene from a dialogue file. Each line is one section of text,
## shown over a background and advanced by player input.

#region Signals
## Emitted after the cutscene has fully faded out.
signal finished
## Emitted when the player presses the advance action while a section is waiting.
signal _advance_pressed
#endregion

#region Export Variables
## The look of the cutscene. Set the default here in the Inspector.
@export var style: CutsceneStyle
## The input action that moves on to the next section.
@export var advance_action: StringName = &"ui_accept"

@export_group("Autoplay")
## If set, this dialogue plays as soon as the scene loads. Useful for testing with F6.
@export var autoplay_dialogue: DialogueResource
## The title in the dialogue file to start from.
@export var autoplay_title: String = Dialogue.DIALOGUE_START_TAG
#endregion

#region Dependencies
@onready var screen: Control = %Screen
@onready var background_color: ColorRect = %BackgroundColor
@onready var background_image: TextureRect = %BackgroundImage
@onready var text_window: Control = %TextWindow
@onready var text_label: RichTextLabel = %TextLabel
@onready var continue_prompt: Label = %ContinuePrompt
#endregion

#region Constant Definitions
## The manual pause tag, as written in dialogue files: [pause=1.5]
const PAUSE_TAG: String = "[pause="
## How far to fast-forward a reveal when the player skips it.
const SKIP_SECONDS: float = 999.0
#endregion

#region Member Variables
var _is_waiting_for_input: bool = false
var _beat_effect: BeatTextEffect = BeatTextEffect.new()
var _reveal_tween: Tween = null
#endregion

#region Primary Functions
func _ready() -> void:
	if style == null:
		push_error("CutscenePlayer has no style set.")
		return
	apply_style(style)
	text_label.install_effect(_beat_effect)	
	screen.modulate.a = 0.0
	continue_prompt.modulate.a = 0.0
	text_label.text = ""
	if autoplay_dialogue != null:
		play(autoplay_dialogue, autoplay_title)

func _unhandled_input(event: InputEvent) -> void:
	# While a cutscene is on screen, it keeps all input for itself.
	get_viewport().set_input_as_handled()
	if not event.is_action_pressed(advance_action):
		return
	if _reveal_tween != null and _reveal_tween.is_running():
		_reveal_tween.custom_step(SKIP_SECONDS)
	elif _is_waiting_for_input:
		_is_waiting_for_input = false
		_advance_pressed.emit()
#endregion

#region Custom Functions
## Plays a cutscene from a dialogue file, starting at the given title.
## Removes itself from the scene when the cutscene ends.
func play(dialogue: DialogueResource, title: String = Dialogue.DIALOGUE_START_TAG) -> void:
	await _fade_screen(1.0, style.fade_in_seconds)
	await get_tree().create_timer(style.opening_delay_seconds).timeout

	var line: DialogueLine = await DialogueManager.get_next_dialogue_line(dialogue, title, [self])
	while line != null:
		if not line.text.is_empty():
			await show_section(line.text)
			await wait_for_advance()
			await hide_section()
		line = await DialogueManager.get_next_dialogue_line(dialogue, line.next_id, [self])

	await _fade_screen(0.0, style.fade_out_seconds)
	finished.emit()
	queue_free()

## Waits until the player presses the advance action, showing the continue
## prompt (if the style has one) while waiting.
func wait_for_advance() -> void:
	var prompt_tween: Tween = null
	if not style.continue_prompt_text.is_empty():
		prompt_tween = create_tween()
		prompt_tween.tween_interval(style.continue_prompt_delay_seconds)
		prompt_tween.tween_property(continue_prompt, "modulate:a", 1.0, style.beat_fade_seconds)

	_is_waiting_for_input = true
	await _advance_pressed

	if prompt_tween != null:
		prompt_tween.kill()
	continue_prompt.modulate.a = 0.0

## Applies a style's background, text appearance and window layout.
func apply_style(new_style: CutsceneStyle) -> void:
	style = new_style

	background_color.color = style.background_color
	background_image.texture = style.background_texture

	text_label.add_theme_color_override("default_color", style.font_color)
	text_label.add_theme_font_size_override("normal_font_size", style.font_size)
	if style.font != null:
		text_label.add_theme_font_override("normal_font", style.font)
	text_label.horizontal_alignment = style.text_alignment

	text_window.offset_left = style.window_margin_left
	text_window.offset_top = style.window_margin_top
	text_window.offset_right = -style.window_margin_right
	text_window.offset_bottom = -style.window_margin_bottom

	# The prompt is centered in the space between the text window and the
	# bottom of the screen, using the same font settings as the page text.
	continue_prompt.text = style.continue_prompt_text
	continue_prompt.offset_top = -style.window_margin_bottom
	continue_prompt.add_theme_color_override("font_color", style.font_color)
	continue_prompt.add_theme_font_size_override("font_size", style.font_size)
	if style.font != null:
		continue_prompt.add_theme_font_override("font", style.font)

## Shows a page of text, centered in the text window, revealing it beat by beat.
func show_section(text: String) -> void:
	var beats: Array = _split_into_beats(text)

	# Wrap each beat in its own [beat] tag, starting invisible.
	var bbcode: String = ""
	_beat_effect.alphas.clear()
	for i in beats.size():
		bbcode += "[beat id=%d]%s[/beat]" % [i, beats[i][0]]
		_beat_effect.alphas.append(0.0)
	text_label.text = bbcode
	text_label.modulate.a = 1.0

	# Shrink the label so Fit Content can resize it to exactly this page's text.
	text_label.size.y = 0.0
	# Wait one frame so the label can resize itself to fit the new text.
	await get_tree().process_frame
	text_label.position.y = (text_window.size.y - text_label.size.y) / 2.0
	text_label.position.x = _get_block_offset()

	# One tween reveals every beat in order: wait, fade in, wait, fade in...
	_reveal_tween = create_tween()
	for i in beats.size():
		var delay: float = beats[i][1]
		if delay > 0.0:
			_reveal_tween.tween_interval(delay)
		_reveal_tween.tween_method(_set_beat_alpha.bind(i), 0.0, 1.0, style.beat_fade_seconds)
	await _reveal_tween.finished
	_reveal_tween = null

## Returns how far to shift the label sideways so the page sits centered in the
## window as a block. Centered lines are already in the middle, so only left- and
## right-aligned text needs shifting.
func _get_block_offset() -> float:
	if not style.center_text_block:
		return 0.0
	var spare_width: float = text_window.size.x - text_label.get_content_width()
	match style.text_alignment:
		HORIZONTAL_ALIGNMENT_LEFT:
			return spare_width / 2.0
		HORIZONTAL_ALIGNMENT_RIGHT:
			return -spare_width / 2.0
	return 0.0

## Sets one beat's opacity. Called by the reveal tween.
func _set_beat_alpha(alpha: float, id: int) -> void:
	_beat_effect.alphas[id] = alpha

## Splits a page into beats. Each beat is [text, seconds to wait before it appears].
## A new beat starts at each line break, at each [pause=N] tag, and after each
## pause character set in the style.
func _split_into_beats(text: String) -> Array:
	var beats: Array = []
	var current: String = ""
	var delay: float = 0.0
	var i: int = 0

	while i < text.length():
		# Manual pause: [pause=N]
		var pause_seconds: float = _read_pause_tag(text, i)
		if pause_seconds >= 0.0:
			if current != "":
				beats.append([current, delay])
				current = ""
			delay = pause_seconds
			i = text.find("]", i) + 1
			continue

		var character: String = text[i]

		# Line break: the new line is a new beat.
		if character == "\n" and current != "":
			beats.append([current, delay])
			delay = style.beat_delay_seconds + current.strip_edges().length() * style.reading_seconds_per_character
			current = ""

		current += character
		i += 1

		# Automatic pause after characters like an em dash, unless the line ends
		# here or a manual pause follows.
		var is_line_end: bool = i >= text.length() or text[i] == "\n"
		if style.pause_characters.contains(character) and not is_line_end and _read_pause_tag(text, i) < 0.0:
			beats.append([current, delay])
			current = ""
			delay = style.pause_character_seconds

	if current != "":
		beats.append([current, delay])
	return beats

## If a [pause=N] tag starts at the given position, returns N. Otherwise returns -1.
func _read_pause_tag(text: String, position: int) -> float:
	if text.substr(position, PAUSE_TAG.length()) != PAUSE_TAG:
		return -1.0
	var close: int = text.find("]", position)
	if close < 0:
		return -1.0
	var start: int = position + PAUSE_TAG.length()
	return text.substr(start, close - start).to_float()

## Fades the current section out.
func hide_section() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(text_label, "modulate:a", 0.0, style.fade_out_seconds)
	await tween.finished

## Fades the whole cutscene (background and text) to the given opacity.
func _fade_screen(target_alpha: float, seconds: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(screen, "modulate:a", target_alpha, seconds)
	await tween.finished
#endregion
