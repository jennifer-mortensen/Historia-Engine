class_name UiSounds
extends Node
## Plays the menus' sounds. Call it from anywhere: UiSounds.play(UiSounds.TICK).
## MenuStack adds one when the game starts, so a sound carries on after the menu that
## asked for it closes. In the editor there isn't one, so play does nothing.
## One press can ask for several sounds, such as Select, then Window Open for the screen
## it opens. Only the last one asked for plays, so they never pile up, unless
## keep_current says otherwise.

#region Constants
const BUS: StringName = &"UI Sounds"

## A new screen opened, such as the settings.
const WINDOW_OPEN: AudioStream = preload("res://assets/audio/sfx/ui/window_open.wav")
## The player left a screen.
const WINDOW_CLOSE: AudioStream = preload("res://assets/audio/sfx/ui/window_close.wav")
## A setting changed.
const TICK: AudioStream = preload("res://assets/audio/sfx/ui/tick.wav")
## Another tab opened.
const TAB: AudioStream = preload("res://assets/audio/sfx/ui/tab.wav")
## A scale, such as a volume, went up. For now, up and down both sound like Move.
const SLIDER: AudioStream = preload("res://assets/audio/sfx/ui/move_soft.wav")
## A scale went down.
const SLIDER_DOWN: AudioStream = preload("res://assets/audio/sfx/ui/move_soft.wav")
## The selection moved. Lists play this themselves, as their Move Sound.
const MOVE: AudioStream = preload("res://assets/audio/sfx/ui/move_soft.wav")
## The arrow moved between answers.
const SELECT_SOFT: AudioStream = preload("res://assets/audio/sfx/ui/select_soft.wav")
## The player confirmed something.
const SELECT: AudioStream = preload("res://assets/audio/sfx/ui/select.wav")
## A question appeared.
const NOTICE: AudioStream = preload("res://assets/audio/sfx/ui/notice.wav")
## The player backed out of something.
const CANCEL: AudioStream = preload("res://assets/audio/sfx/ui/cancel.wav")
#endregion

#region Variables
static var _instance: UiSounds = null

var _player: AudioStreamPlayer
## The sound to play next, or null if none is waiting.
var _next_sound: AudioStream = null
var _next_bus: StringName = BUS
## True while the waiting sound can't be replaced: see keep_current.
var _is_kept: bool = false
#endregion

#region Engine Callbacks
func _enter_tree() -> void:
	_instance = self


func _exit_tree() -> void:
	_instance = null


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	add_child(_player)
#endregion

#region Public Functions
## Plays a sound, cutting off the one before it. bus is the audio bus it comes out of.
static func play(sound: AudioStream, bus: StringName = BUS) -> void:
	if _instance != null:
		_instance._request(sound, bus)


## Keeps the last sound asked for, whatever else the same press asks for.
static func keep_current() -> void:
	if _instance != null and _instance._next_sound != null:
		_instance._is_kept = true
#endregion

#region Private Functions
## Waits until the current press has been dealt with, in case it asks for another sound.
func _request(sound: AudioStream, bus: StringName) -> void:
	if _is_kept:
		return
	if _next_sound == null:
		_play_next.call_deferred()
	_next_sound = sound
	_next_bus = bus


func _play_next() -> void:
	_player.stream = _next_sound
	_player.bus = _next_bus
	_next_sound = null
	_is_kept = false
	_player.play()
#endregion
