extends Node
## Plays the game's background sound on two channels, music and ambience.
## Areas, cutscenes and dialogues give it a SoundscapeData. It keeps a stack:
## the area's sound at the bottom, with anything pushed later (a cutscene, a
## dialogue) on top, and each track plays whatever the top-most soundscape that
## changes it asks for.

#region Constants
const DEFAULT_FADE_SECONDS: float = 1.75
#endregion

#region Variables
var _music: SoundscapeChannel
var _ambience: SoundscapeChannel
## The bottom of the stack: the last area soundscapes that changed each track.
var _base_music: SoundscapeData = null
var _base_ambience: SoundscapeData = null
## Soundscapes pushed on top of the area's, most recent last.
var _stack: Array[SoundscapeData] = []
#endregion

#region Engine Callbacks
func _ready() -> void:
	# Cutscenes and the pause menu pause the game, and the sound must keep going.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music = SoundscapeChannel.new(&"Music")
	_music.name = "Music"
	add_child(_music)
	_ambience = SoundscapeChannel.new(&"Ambience")
	_ambience.name = "Ambience"
	add_child(_ambience)
#endregion

#region Public Functions
## Sets an area's sound, at the bottom of the stack. A null soundscape, or a
## track whose Change switch is off, leaves that track as the last area had it.
func set_area(data: SoundscapeData, fade_seconds: float = DEFAULT_FADE_SECONDS) -> void:
	if data == null:
		return
	if data.change_music:
		_base_music = data
	if data.change_ambience:
		_base_ambience = data
	_refresh(fade_seconds)

## Puts a soundscape on top of the stack, for example while a cutscene runs.
## Call pop with the same soundscape when it's done.
func push(data: SoundscapeData, fade_seconds: float = DEFAULT_FADE_SECONDS) -> void:
	if data == null:
		return
	_stack.append(data)
	_refresh(fade_seconds)

## Removes a pushed soundscape, and the sound returns to whatever is below it.
func pop(data: SoundscapeData, fade_seconds: float = DEFAULT_FADE_SECONDS) -> void:
	var index: int = _stack.rfind(data)
	if index == -1:
		return
	_stack.remove_at(index)
	_refresh(fade_seconds)
#endregion

#region Private Functions
## Makes both channels play what the stack currently asks for.
func _refresh(fade_seconds: float) -> void:
	var music: SoundscapeData = _find_top(true)
	if music == null:
		_music.play(null, 0.0, fade_seconds)
	else:
		_music.play(music.music, music.music_volume_db, fade_seconds)

	var ambience: SoundscapeData = _find_top(false)
	if ambience == null:
		_ambience.play(null, 0.0, fade_seconds)
	else:
		_ambience.play(ambience.ambience, ambience.ambience_volume_db, fade_seconds)

## Returns the top-most soundscape that changes the music (or the ambience),
## falling back to the area's. Null means nothing has asked for that track.
func _find_top(is_music: bool) -> SoundscapeData:
	for i in range(_stack.size() - 1, -1, -1):
		var data: SoundscapeData = _stack[i]
		if (data.change_music if is_music else data.change_ambience):
			return data
	return _base_music if is_music else _base_ambience
#endregion
