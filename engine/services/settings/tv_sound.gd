class_name TvSound
extends Node
## Plays the whole game through the TV: the CRT preset's speakers (see TvSpeakers), and the
## TV's Sound Mode, Bass, Treble, Balance and Surround. Settings adds one when the game starts. It adds
## its effects to the Master bus, after the game's own mix, and turns off any it doesn't
## need, so with no TV and every control in the middle, the sound isn't touched.
## AudioMixer applies the volumes.

#region Constants
const BUS: StringName = &"Master"
const MONO_WIDTH: float = 0.0
const NORMAL_WIDTH: float = 1.0
## Surround pushes the two sides apart, and adds a faint, slightly late copy of the sound that
## seems to come from around the TV.
const SURROUND_WIDTH: float = 1.5
const SURROUND_AMOUNT: float = 0.35
const SURROUND_DELAY_MSEC: float = 12.0
## How long silence plays through the effects when the game starts, in seconds. See _clear_width.
const CLEAR_SECONDS: float = 0.1
## The pitches Bass and Treble work below and above, in hertz.
const BASS_HZ: float = 250.0
const TREBLE_HZ: float = 3000.0
## The most Bass and Treble turn those pitches up or down, in decibels.
const TONE_RANGE_DB: float = 9.0
## A filter resonance that lets everything it keeps through evenly.
const EVEN_RESONANCE: float = 0.7
## Turning things up could make the sound crackle, so anything louder than this, in decibels, is
## held down to about here. This uses a compressor, because Godot 4.8's Hard Limiter stays a
## little too quiet for good after a loud moment.
const CEILING_DB: float = -1.0
## Holds loud sound level at the ceiling. A higher ratio would push it well below that, because
## Godot's compressor works about twice as hard as its ratio says.
const CEILING_RATIO: float = 1.92
const CEILING_ATTACK_USEC: float = 20.0
const CEILING_RELEASE_MSEC: float = 100.0
#endregion

#region Variables
var _width: AudioEffectStereoEnhance = AudioEffectStereoEnhance.new()
var _bass: AudioEffectLowShelfFilter = AudioEffectLowShelfFilter.new()
var _treble: AudioEffectHighShelfFilter = AudioEffectHighShelfFilter.new()
var _low_cut: AudioEffectHighPassFilter = AudioEffectHighPassFilter.new()
var _high_cut: AudioEffectLowPassFilter = AudioEffectLowPassFilter.new()
var _balance: AudioEffectPanner = AudioEffectPanner.new()
var _limiter: AudioEffectCompressor = AudioEffectCompressor.new()
## True once _width is safe to use for Surround: see _clear_width.
var _width_cleared: bool = false
#endregion

#region Engine Callbacks
func _ready() -> void:
	_bass.cutoff_hz = BASS_HZ
	_treble.cutoff_hz = TREBLE_HZ
	_low_cut.db = AudioEffectFilter.FILTER_6DB
	_high_cut.db = AudioEffectFilter.FILTER_6DB
	_high_cut.resonance = EVEN_RESONANCE
	_limiter.threshold = CEILING_DB
	_limiter.ratio = CEILING_RATIO
	_limiter.attack_us = CEILING_ATTACK_USEC
	_limiter.release_ms = CEILING_RELEASE_MSEC
	# The sound goes through them in this order.
	for effect: AudioEffect in [_width, _bass, _treble, _low_cut, _high_cut, _balance, _limiter]:
		AudioServer.add_bus_effect(_bus(), effect)
	Settings.changed.connect(_on_setting_changed)
	_apply()
	_clear_width()
#endregion

#region Private Functions
func _bus() -> int:
	return AudioServer.get_bus_index(BUS)


func _apply() -> void:
	var speakers: Dictionary = TvSpeakers.ALL[Settings.get_value(Settings.CRT_PRESET)]
	var bass: float = _level(Settings.BASS)
	var treble: float = _level(Settings.TREBLE)
	var balance: float = _level(Settings.BALANCE)
	var surround: bool = _width_cleared and Settings.has_tv_control(Settings.SURROUND) \
			and Settings.get_tv_control(Settings.SURROUND) == 1
	var mono: bool = Settings.is_mono()

	_width.pan_pullout = MONO_WIDTH if mono else SURROUND_WIDTH if surround else NORMAL_WIDTH
	_width.surround = SURROUND_AMOUNT if surround else 0.0
	_width.time_pullout_ms = SURROUND_DELAY_MSEC if surround else 0.0
	# Halved, because Godot's shelf filters apply their gain twice.
	_bass.gain = db_to_linear(bass * TONE_RANGE_DB / 2.0)
	_treble.gain = db_to_linear(treble * TONE_RANGE_DB / 2.0)
	_balance.pan = balance
	if not speakers.is_empty():
		_low_cut.cutoff_hz = speakers.lowest
		_low_cut.resonance = speakers.boxiness
		_high_cut.cutoff_hz = speakers.highest

	_use(_width, mono or surround or not _width_cleared)
	_use(_bass, bass != 0.0)
	_use(_treble, treble != 0.0)
	_use(_low_cut, not speakers.is_empty())
	_use(_high_cut, not speakers.is_empty())
	_use(_balance, balance != 0.0)
	# Only these can make the sound louder.
	_use(_limiter, surround or bass > 0.0 or treble > 0.0 or balance != 0.0 or not speakers.is_empty())


## Plays a moment of silence through _width before Surround can use it. In Godot 4.8 its delay starts
## out full of leftover memory instead of silence. Surround would play that as a burst of noise,
## and the numbers can be bad enough to silence _limiter for good.
func _clear_width() -> void:
	var silence: AudioStreamWAV = AudioStreamWAV.new()
	silence.format = AudioStreamWAV.FORMAT_16_BITS
	var bytes: PackedByteArray = []
	bytes.resize(int(silence.mix_rate * CLEAR_SECONDS) * 2)  # Two bytes a sample, all zero.
	silence.data = bytes
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = silence
	player.bus = BUS
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(player)
	player.play()
	await player.finished
	player.queue_free()
	_width_cleared = true
	_apply()


## How far a control is from its middle, from -1 to 1. 0 if the TV doesn't have it.
func _level(control: StringName) -> float:
	if not Settings.has_tv_control(control):
		return 0.0
	var middle: float = Settings.MAX_TV_CONTROL / 2.0
	return (Settings.get_tv_control(control) - middle) / middle


## Turns one of this node's effects on or off.
func _use(effect: AudioEffect, on: bool) -> void:
	for index in AudioServer.get_bus_effect_count(_bus()):
		if AudioServer.get_bus_effect(_bus(), index) == effect:
			AudioServer.set_bus_effect_enabled(_bus(), index, on)
#endregion

#region Signal Handlers
func _on_setting_changed(setting: StringName) -> void:
	if setting == Settings.CRT_PRESET or setting in Settings.SOUND_CONTROLS:
		_apply()
#endregion
