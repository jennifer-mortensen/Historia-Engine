extends Node
## Plays every UI sound. Call it from anywhere: UiSounds.play(UiSoundBank.TICK).
## It's an autoload, so a sound carries on after the menu that asked for it closes.
## One press can ask for several sounds, such as Select, then Window Open for the screen
## it opens. Only one of them plays, so they never pile up: the one with the highest
## UiSoundBank.Priority, or the last one asked for if they're equal. Which sound plays
## never depends on the order scripts happen to run in.
## The sounds themselves are in UiSoundBank.

#region Variables
var _player: AudioStreamPlayer
## The sound to play next, or null if none is waiting.
var _next_sound: AudioStream = null
var _next_bus: StringName = UiSoundBank.BUS
var _next_priority: UiSoundBank.Priority = UiSoundBank.Priority.MOVE
#endregion

#region Engine Callbacks
func _ready() -> void:
	# Menus are used while the game is paused, so this keeps playing then too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	add_child(_player)
#endregion

#region Public Functions
## Plays a sound once the current press has been dealt with, cutting off the one before
## it. bus is the audio bus it comes out of. If the same press asks for another sound,
## priority decides which plays: see UiSoundBank.Priority.
func play(sound: AudioStream, bus: StringName = UiSoundBank.BUS,
		priority: UiSoundBank.Priority = UiSoundBank.Priority.NORMAL) -> void:
	if _next_sound == null:
		_play_next.call_deferred()
	elif priority < _next_priority:
		return
	_next_sound = sound
	_next_bus = bus
	_next_priority = priority
#endregion

#region Private Functions
## Waits until the current press has been dealt with, in case it asks for another sound.
func _play_next() -> void:
	_player.stream = _next_sound
	_player.bus = _next_bus
	_next_sound = null
	_player.play()
#endregion
