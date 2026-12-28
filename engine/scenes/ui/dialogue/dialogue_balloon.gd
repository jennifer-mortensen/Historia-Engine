class_name DialogueBalloon extends CanvasLayer
## The game's dialogue balloon. Started as a copy of Dialogue Manager's example
## balloon (addons/dialogue_manager/example_balloon), kept outside the addon so
## updating the addon never overwrites it.
## It's a menu for MenuStack: it pushes itself when dialogue starts and pops when it
## ends. A advances, and B skips the typing. While there are responses to pick from,
## their list goes on MenuStack above the balloon, and pops once one is chosen. The
## mouse can click too.
## It looks like the menus: the same frame, text and selection bar. A line too
## long for the window is split into pages, and A turns the page. The responses sit just
## above the window, on the right.

#region Config Parameters
## How much longer each letter takes to appear for each step of the Message Speed
## setting, in seconds.
const SECONDS_PER_SPEED_STEP: float = 0.004
## How long the progress arrow shows, then hides, in milliseconds.
const PROGRESS_BLINK_MSEC: int = 400
## How many pixel rows tall the progress arrow is.
const PROGRESS_ARROW_HEIGHT: int = 4
## The gap between the progress arrow and the window's bottom edge, in pixels.
const PROGRESS_ARROW_BOTTOM_GAP: int = 1
## The dialogue tag that names a voice line to play.
const TAG_VOICE: String = "voice"
## The dialogue tag that hides a response when it's "true".
const TAG_HIDE_IF: String = "hide_if"
#endregion

#region Exports
## The dialogue resource
@export var dialogue_resource: DialogueResource

## Start from a given cue when using balloon as a [Node] in a scene.
@export var start_from_cue: String = ""

## If running as a [Node] in a scene then auto start the dialogue.
@export var auto_start: bool = false

## If all other input is blocked as long as dialogue is shown.
@export var will_block_other_input: bool = true
#endregion

#region Variables
## Temporary game states
var temporary_game_states: Array = []

## See if we are waiting for the player
var is_waiting_for_input: bool = false

## See if we are running a long mutation and should hide the balloon
var will_hide_balloon: bool = false

## A dictionary to store any ephemeral variables
var locals: Dictionary = {}

var _locale: String = TranslationServer.get_locale()

## The current line
var dialogue_line: DialogueLine:
	set(value):
		if value:
			dialogue_line = value
			apply_dialogue_line()
		else:
			# The dialogue has finished so close the balloon
			_hide_responses()
			MenuStack.pop(self)
			if owner == null:
				queue_free()
			else:
				hide()
	get:
		return dialogue_line

## A cooldown timer for delaying the balloon hide when encountering a mutation.
var mutation_cooldown: Timer = Timer.new()

#endregion

#region Dependencies
## A sound player for voice lines (if they exist).
@onready var audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer

## The base balloon anchor
@onready var balloon: Control = %Balloon

## The label showing the name of the currently speaking character
@onready var character_label: Label = %CharacterLabel

## The label showing the currently spoken dialogue
@onready var dialogue_label: PagedDialogueLabel = %DialogueLabel

## The window the dialogue is in.
@onready var window: PanelContainer = %Window

## The menu of responses
@onready var responses_menu: ResponseList = %Responses

## Indicator to show that player can progress dialogue.
@onready var progress: Control = %Progress
#endregion


#region Engine Callbacks
func _ready() -> void:
	layer = UiLayers.DIALOGUE
	balloon.hide()
	progress.draw.connect(_draw_progress)
	Engine.get_singleton("DialogueManager").mutated.connect(_on_mutated)

	mutation_cooldown.timeout.connect(_on_mutation_cooldown_timeout)
	add_child(mutation_cooldown)

	if auto_start:
		if not is_instance_valid(dialogue_resource):
			assert(false, DMConstants.get_error_message(DMConstants.ERR_MISSING_RESOURCE_FOR_AUTOSTART))
		start()


func _process(_delta: float) -> void:
	if is_instance_valid(dialogue_line):
		var can_progress: bool = not dialogue_label.is_typing and dialogue_line.responses.size() == 0 and not dialogue_line.has_tag(TAG_VOICE)
		# The last line has nothing to move on to, so no arrow.
		can_progress = can_progress and not DialogueLines.is_last_line(dialogue_resource, dialogue_line)
		can_progress = can_progress or dialogue_label.is_waiting_for_page
		progress.visible = can_progress and (Time.get_ticks_msec() / PROGRESS_BLINK_MSEC) % 2 == 0
		if progress.visible:
			progress.queue_redraw()  # The page may have changed size since it last drew.


func _unhandled_input(_event: InputEvent) -> void:
	# Only the balloon is allowed to handle input while it's showing
	if will_block_other_input:
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	## Detect a change of locale and update the current dialogue line to show the new language
	if what == NOTIFICATION_TRANSLATION_CHANGED and _locale != TranslationServer.get_locale() and is_instance_valid(dialogue_label):
		_locale = TranslationServer.get_locale()
		var visible_ratio: float = dialogue_label.visible_ratio
		await dialogue_line.refresh()
		if visible_ratio < 1:
			dialogue_label.skip_typing()
#endregion


#region Public Functions
## Start some dialogue
func start(with_dialogue_resource: DialogueResource = null, cue: String = "", extra_game_states: Array = []) -> void:
	temporary_game_states = [self] + extra_game_states
	is_waiting_for_input = false
	MenuStack.push(self)
	if is_instance_valid(with_dialogue_resource):
		dialogue_resource = with_dialogue_resource
	if not cue.is_empty():
		start_from_cue = cue
	dialogue_line = await dialogue_resource.get_next_dialogue_line(start_from_cue, temporary_game_states)
	show()


## Apply any changes to the balloon given a new [DialogueLine].
func apply_dialogue_line() -> void:
	mutation_cooldown.stop()

	progress.hide()
	is_waiting_for_input = false

	character_label.visible = not dialogue_line.character.is_empty()
	character_label.text = tr(dialogue_line.character, "dialogue")

	dialogue_label.hide()
	dialogue_label.dialogue_line = dialogue_line

	_hide_responses()

	# Show our balloon
	balloon.show()
	will_hide_balloon = false

	dialogue_label.show()
	if not dialogue_line.text.is_empty():
		dialogue_label.seconds_per_step = SECONDS_PER_SPEED_STEP * Settings.get_value(Settings.MESSAGE_SPEED)
		dialogue_label.type_out()
		await dialogue_label.finished_typing

	# Wait for next line
	if dialogue_line.has_tag(TAG_VOICE):
		audio_stream_player.stream = load(dialogue_line.get_tag_value(TAG_VOICE))
		audio_stream_player.play()
		await audio_stream_player.finished
		next(dialogue_line.next_id)
	elif dialogue_line.responses.size() > 0:
		_show_responses()
	elif dialogue_line.time != "":
		var time: float = dialogue_line.text.length() * 0.02 if dialogue_line.time == "auto" else dialogue_line.time.to_float()
		await get_tree().create_timer(time).timeout
		next(dialogue_line.next_id)
	else:
		is_waiting_for_input = true


## Go to the next line
func next(next_id: String) -> void:
	dialogue_line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)


## Called by MenuStack while the balloon has focus: A turns the page, or moves on to the
## next line once this one has finished.
func menu_confirm() -> void:
	if dialogue_label.is_waiting_for_page:
		dialogue_label.next_page()
	elif is_waiting_for_input:
		next(dialogue_line.next_id)


## Called by MenuStack while the balloon has focus: B shows the rest of the page at once.
func menu_cancel() -> void:
	if dialogue_label.is_typing:
		dialogue_label.skip_typing()
#endregion


#region Private Functions
## Fills the menu of responses and puts it just above the window, on the right.
func _show_responses() -> void:
	var options: Array[MenuOption] = []
	for response in dialogue_line.responses:
		if response.get_tag_value(TAG_HIDE_IF) == "true":
			continue
		var option: MenuOption = MenuOption.new()
		option.ready_text = response.text
		option.disabled = not response.is_allowed
		option.chosen.connect(_on_response_chosen.bind(response))
		options.append(option)
	var window_top: float = window.position.y
	# No wider than the window, so the two line up.
	responses_menu.max_width = int(window.size.x)
	responses_menu.set_options(options, int(window_top))
	var window_right: float = window.position.x + window.size.x
	responses_menu.position = Vector2(window_right - responses_menu.size.x, window_top - responses_menu.size.y)
	responses_menu.show()
	MenuStack.push(responses_menu)
	UiSounds.play(UiSoundBank.WINDOW_OPEN, UiSoundBank.BUS, UiSoundBank.Priority.SCREEN)


func _hide_responses() -> void:
	responses_menu.hide()
	MenuStack.pop(responses_menu)
#endregion


#region Signal Handlers
func _on_mutation_cooldown_timeout() -> void:
	if will_hide_balloon:
		will_hide_balloon = false
		balloon.hide()


func _on_mutated(mutation: Dictionary) -> void:
	if not mutation.is_inline:
		is_waiting_for_input = false
		will_hide_balloon = true
		mutation_cooldown.start(0.1)


## Draws a ▼ inside the window, on the middle of its bottom edge. Progress sits on that
## edge, so the arrow is drawn just above it.
func _draw_progress() -> void:
	var top: int = -PROGRESS_ARROW_HEIGHT - PROGRESS_ARROW_BOTTOM_GAP
	var center_x: int = int(progress.size.x / 2.0)
	var color: Color = progress.get_theme_color(&"font_color", MenuStyle.VARIATION_NORMAL)
	for line in PROGRESS_ARROW_HEIGHT:
		progress.draw_rect(Rect2(center_x - 3 + line, top + line, 7 - line * 2, 1), color)


## Mouse only: controller and keyboard input comes through MenuStack.
func _on_balloon_gui_input(event: InputEvent) -> void:
	var mouse_was_clicked: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()
	if not mouse_was_clicked or not MenuStack.has_focus(self):
		return
	get_viewport().set_input_as_handled()
	if dialogue_label.is_typing:
		menu_cancel()  # A click while typing shows the rest of the page at once.
	else:
		menu_confirm()


func _on_response_chosen(response: DialogueResponse) -> void:
	_hide_responses()
	next(response.next_id)
#endregion
