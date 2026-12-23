class_name CutscenePlayer
extends CanvasLayer
## Plays a cutscene from a dialogue file. Each line is one section of text,
## shown over a background and advanced by player input.
## It's a menu for MenuStack: it pushes itself when a cutscene plays and pops when
## it ends, so it has focus over anything underneath. A advances; holding A
## fast-forwards the page.

#region Signals
## Emitted after the cutscene has fully faded out.
signal finished
## Emitted when the player presses A while a section is waiting.
signal _advance_pressed
#endregion

#region Constants
## The manual pause tag, as written in dialogue files: [pause=1.5]
const PAUSE_TAG: String = "[pause="
## How many times faster a page (and its continue indicator) appears while A is held.
const FAST_FORWARD_SPEED: float = 8.0
## Space between the bottom of the page's text and the top of the continue arrow.
const ARROW_GAP_PIXELS: float = 2.0
#endregion

#region Exports
## The look of the cutscene. Set the default here in the Inspector.
@export var style: CutsceneStyle

@export_group("Autoplay")
## If set, this dialogue plays as soon as the scene loads. Useful for testing with F6.
@export var autoplay_dialogue: DialogueResource
## The title in the dialogue file to start from.
@export var autoplay_title: String = Dialogue.DIALOGUE_START_TAG
#endregion

#region Variables
var _is_waiting_for_input: bool = false
var _beat_effect: BeatTextEffect = BeatTextEffect.new()
var _reveal_tween: Tween = null
## Waits, then fades the continue indicator in.
var _indicator_tween: Tween = null
## True while A is held down after a press inside the cutscene.
var _is_holding: bool = false
#endregion

#region Dependencies
@onready var screen: Control = %Screen
@onready var background_color: ColorRect = %BackgroundColor
@onready var background_image: TextureRect = %BackgroundImage
@onready var text_window: Control = %TextWindow
@onready var text_label: RichTextLabel = %TextLabel
@onready var continue_prompt: Label = %ContinuePrompt
@onready var continue_arrow: Polygon2D = %ContinueArrow
@onready var page_turn_sound: AudioStreamPlayer = %PageTurnSound
#endregion

#region Engine Callbacks
func _ready() -> void:
	layer = UiLayers.DIALOGUE
	if style == null:
		push_error("CutscenePlayer has no style set.")
		return
	apply_style(style)
	text_label.install_effect(_beat_effect)
	screen.modulate.a = 0.0
	continue_prompt.modulate.a = 0.0
	continue_arrow.modulate.a = 0.0
	text_label.text = ""
	if autoplay_dialogue != null:
		play(autoplay_dialogue, autoplay_title)

## While A is held, the page and its indicator run fast.
func _process(_delta: float) -> void:
	# MenuStack passes on presses, not releases, so check here whether A is still held.
	if _is_holding and not Input.is_action_pressed(InputActions.CONFIRM):
		_is_holding = false
	var speed: float = FAST_FORWARD_SPEED if _is_holding else 1.0
	for tween: Tween in [_reveal_tween, _indicator_tween]:
		if tween != null and tween.is_valid():
			tween.set_speed_scale(speed)

func _unhandled_input(_event: InputEvent) -> void:
	# While a cutscene is on screen, nothing else gets input (Select, for example).
	# A arrives through MenuStack instead.
	get_viewport().set_input_as_handled()
#endregion

#region Public Functions
## Called by MenuStack while the cutscene has focus.
func menu_confirm() -> void:
	# Only presses made inside the cutscene count as a hold, so the press that
	# started it (talking to an NPC, say) doesn't fast-forward the first page.
	_is_holding = true
	if _is_waiting_for_input:
		_is_waiting_for_input = false
		_advance_pressed.emit()


## Plays a cutscene from a dialogue file, starting at the given title.
## Removes itself from the scene when the cutscene ends.
func play(dialogue: DialogueResource, title: String = Dialogue.DIALOGUE_START_TAG) -> void:
	MenuStack.push(self)
	await _fade_screen(1.0, style.fade_in_seconds)
	await get_tree().create_timer(style.opening_delay_seconds).timeout

	var line: DialogueLine = await DialogueManager.get_next_dialogue_line(dialogue, title, [self])
	while line != null:
		if not line.text.is_empty():
			await show_section(line.text, line.get_tag_value("mode") == "scroll")
			await wait_for_advance(_is_last_page(dialogue, line))
			await hide_section()
		line = await DialogueManager.get_next_dialogue_line(dialogue, line.next_id, [self])

	await _fade_screen(0.0, style.fade_out_seconds)
	MenuStack.pop(self)
	finished.emit()
	queue_free()

## Waits until the player presses A, showing the style's
## continue indicator (text prompt or arrow) while waiting.
func wait_for_advance(is_last_page: bool = false) -> void:
	var indicator: CanvasItem = _prepare_indicator(is_last_page)
	var bob_tween: Tween = null
	if indicator != null:
		_indicator_tween = create_tween()
		_indicator_tween.tween_interval(style.continue_prompt_delay_seconds)
		_indicator_tween.tween_property(indicator, "modulate:a", 1.0, style.beat_fade_seconds)
		if indicator == continue_arrow:
			bob_tween = _start_arrow_bob()

	_is_waiting_for_input = true
	await _advance_pressed
	# No sound on the last page: the press ends the cutscene rather than turning a page.
	if not is_last_page and page_turn_sound.stream != null:
		page_turn_sound.play()

	for tween: Tween in [_indicator_tween, bob_tween]:
		if tween != null:
			tween.kill()
	_indicator_tween = null
	continue_prompt.modulate.a = 0.0
	continue_arrow.modulate.a = 0.0

## Applies a style's background, text appearance and window layout.
func apply_style(new_style: CutsceneStyle) -> void:
	style = new_style

	background_color.color = style.background_color
	background_image.texture = style.background_texture

	text_label.add_theme_color_override("default_color", style.font_color)
	_set_font_overrides(text_label, "normal_font", "normal_font_size")
	text_label.horizontal_alignment = style.text_alignment

	text_window.offset_left = style.window_margin_left
	text_window.offset_top = style.window_margin_top
	text_window.offset_right = -style.window_margin_right
	text_window.offset_bottom = -style.window_margin_bottom

	# The prompt is centered in the space between the text window and the
	# bottom of the screen, using the same font settings as the page text.
	continue_prompt.offset_top = -style.window_margin_bottom
	continue_prompt.add_theme_color_override("font_color", style.font_color)
	_set_font_overrides(continue_prompt, "font", "font_size")

	continue_arrow.color = style.font_color
	continue_arrow.scale = Vector2.ONE * style.continue_arrow_scale

	page_turn_sound.stream = style.page_turn_sound
	page_turn_sound.volume_db = style.page_turn_volume_db

## Shows a page of text, revealing it beat by beat, or scrolling it into view if
## asked to or if it's too tall for the text window.
func show_section(text: String, force_scroll: bool = false) -> void:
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
	text_label.position.x = _get_block_offset()

	var window_height: float = text_window.size.y
	var text_height: float = text_label.size.y
	# Where a page that fits rests, by the style's vertical alignment.
	var rest_y: float = (window_height - text_height) / 2.0
	match style.vertical_alignment:
		VERTICAL_ALIGNMENT_TOP:
			rest_y = 0.0
		VERTICAL_ALIGNMENT_BOTTOM:
			rest_y = window_height - text_height

	if force_scroll or text_height > window_height:
		# Stop at the resting place if the page fits, or with its last line at the bottom if not.
		await _scroll_section(minf(rest_y, window_height - text_height))
	else:
		text_label.position.y = rest_y
		await _reveal_beats(beats)

## Fades the current section out.
func hide_section() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(text_label, "modulate:a", 0.0, style.fade_out_seconds)
	await tween.finished
#endregion

#region Private Functions
## Sets up whichever indicator the style uses and returns it, or returns null if
## nothing should be shown (the arrow on the last page, or an empty text prompt).
func _prepare_indicator(is_last_page: bool) -> CanvasItem:
	if style.continue_indicator == CutsceneStyle.ContinueIndicator.Arrow:
		if is_last_page:
			return null
		continue_arrow.position = _get_arrow_position()
		return continue_arrow

	var prompt_text: String = style.exit_prompt_text if is_last_page else style.continue_prompt_text
	if prompt_text.is_empty():
		return null
	var key_name: String = InputLabels.get_key_name(InputActions.CONFIRM)
	continue_prompt.text = prompt_text.replace("{key}", key_name)
	return continue_prompt

## Returns where the arrow goes: just below the bottom-right corner of the page's
## text, with the arrow's right edge lined up with the text's right edge.
func _get_arrow_position() -> Vector2:
	# Where the text's right edge sits inside the label, which depends on alignment.
	var label_width: float = text_label.size.x
	var content_width: float = text_label.get_content_width()
	var text_right: float = content_width
	match style.text_alignment:
		HORIZONTAL_ALIGNMENT_CENTER:
			text_right = (label_width + content_width) / 2.0
		HORIZONTAL_ALIGNMENT_RIGHT:
			text_right = label_width

	# The arrow's size is 20 x 10 at scale 1, centered on its position.
	var half_arrow: Vector2 = Vector2(10.0, 5.0) * style.continue_arrow_scale
	var text_bottom_right: Vector2 = text_window.position + text_label.position + Vector2(text_right, text_label.size.y)
	return text_bottom_right + Vector2(-half_arrow.x, half_arrow.y + ARROW_GAP_PIXELS)

## Starts the arrow bobbing up and down, forever, until the returned tween is killed.
func _start_arrow_bob() -> Tween:
	var rest_y: float = continue_arrow.position.y
	var bob_tween: Tween = create_tween().set_loops()
	bob_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob_tween.tween_property(continue_arrow, "position:y", rest_y - style.continue_arrow_bob_pixels, 0.5)
	bob_tween.tween_property(continue_arrow, "position:y", rest_y, 0.5)
	return bob_tween

## Returns true if no further page can follow the given line, by looking ahead
## in the dialogue file without running anything. Jumps, cues and "do" lines
## are skipped over. Anything uncertain (such as a condition) counts as "not last",
## so at worst the prompt says "continue" on the final page.
func _is_last_page(dialogue: DialogueResource, line: DialogueLine) -> bool:
	# A next_id looks like "resource@line_id", optionally followed by "|..." when
	# Dialogue Manager has somewhere to return to afterwards.
	var parts: PackedStringArray = line.next_id.split("|")
	if parts.size() > 1 and not parts[1].is_empty():
		return false
	var next_id: String = parts[0].get_slice("@", 1) if "@" in parts[0] else parts[0]

	# The limit stops a looping dialogue file from looping here forever.
	var end_ids: Array[String] = [String(DMConstants.ID_END), String(DMConstants.ID_END_CONVERSATION), ""]
	var skipped_types: Array[String] = [String(DMConstants.TYPE_GOTO), String(DMConstants.TYPE_CUE), String(DMConstants.TYPE_MUTATION)]
	for _step in 100:
		if next_id in end_ids:
			return true
		var data: Dictionary = dialogue.lines.get(next_id, {})
		if str(data.get("type", "")) in skipped_types:
			next_id = str(data.get("next_id", ""))
		else:
			return false
	return false

## Gives a control the style's font and font size, or, where the style leaves
## them unset, removes any earlier override so the theme's font and size apply.
func _set_font_overrides(control: Control, font_name: StringName, size_name: StringName) -> void:
	if style.font != null:
		control.add_theme_font_override(font_name, style.font)
	else:
		control.remove_theme_font_override(font_name)

	if style.font_size > 0:
		control.add_theme_font_size_override(size_name, style.font_size)
	else:
		control.remove_theme_font_size_override(size_name)

## Reveals a page's beats in order: wait, fade in, wait, fade in...
func _reveal_beats(beats: Array) -> void:
	_reveal_tween = create_tween()
	for i in beats.size():
		var delay: float = beats[i][1]
		if delay > 0.0:
			_reveal_tween.tween_interval(delay)
		_reveal_tween.tween_method(_set_beat_alpha.bind(i), 0.0, 1.0, style.beat_fade_seconds)
	await _reveal_tween.finished
	_reveal_tween = null

## Scrolls the page up from below the text window until it reaches end_y.
func _scroll_section(end_y: float) -> void:
	# The scroll is the reveal, so every beat is visible from the start.
	_beat_effect.alphas.fill(1.0)
	text_label.position.y = text_window.size.y

	var distance: float = text_label.position.y - end_y
	_reveal_tween = create_tween()
	_reveal_tween.tween_property(text_label, "position:y", end_y, distance / style.scroll_speed)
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

		# Line break: the new line is a new beat. Blank lines are free: a break
		# right after another break joins the next line's beat, adding space but
		# no time.
		if character == "\n" and not current.strip_edges().is_empty():
			beats.append([current, delay])
			delay = style.beat_delay_seconds + current.strip_edges().length() * style.reading_seconds_per_character
			current = ""

		current += character
		i += 1

		# Automatic pause after characters like an em dash.
		if style.pause_characters.contains(character) and _earns_auto_pause(text, i - 1):
			beats.append([current, delay])
			current = ""
			delay = style.pause_character_seconds

	if current != "":
		beats.append([current, delay])
	return beats

## Returns true if the pause character at the given position gets an automatic
## pause after it. It doesn't if:
## - the line ends right after it, or a manual [pause=N] follows;
## - the same character follows, as in "——": the run pauses once, after its last one;
## - it echoes the same character earlier, with only whitespace or line breaks
##   between them, as in "watches…\n\n…cold": the earlier pause already covered it.
func _earns_auto_pause(text: String, index: int) -> bool:
	var character: String = text[index]
	var next: int = index + 1
	if next >= text.length() or text[next] == "\n" or _read_pause_tag(text, next) >= 0.0:
		return false
	if text[next] == character:
		return false

	var previous: int = index - 1
	while previous >= 0 and text[previous].strip_edges().is_empty():
		previous -= 1
	var is_echo: bool = previous >= 0 and previous < index - 1 and text[previous] == character
	return not is_echo

## If a [pause=N] tag starts at the given position, returns N. Otherwise returns -1.
func _read_pause_tag(text: String, position: int) -> float:
	if text.substr(position, PAUSE_TAG.length()) != PAUSE_TAG:
		return -1.0
	var close: int = text.find("]", position)
	if close < 0:
		return -1.0
	var start: int = position + PAUSE_TAG.length()
	return text.substr(start, close - start).to_float()

## Fades the whole cutscene (background and text) to the given opacity.
func _fade_screen(target_alpha: float, seconds: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(screen, "modulate:a", target_alpha, seconds)
	await tween.finished
#endregion
