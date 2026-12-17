class_name SoundscapeChannel
extends Node
## One looping background track, such as music or ambience, that crossfades.
## Two players take turns: the new track fades in on one while the old track
## fades out on the other.

#region Variables
var _players: Array[AudioStreamPlayer] = []
## Which of the two players holds the current track.
var _active: int = 0
## Each player's running fade, so a new fade can cancel the old one.
var _fades: Array[Tween] = [null, null]
#endregion

#region Engine Callbacks
## Creates the channel's two players, both routed to the given audio bus.
func _init(bus_name: StringName) -> void:
	for i in 2:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = bus_name
		add_child(player)
		_players.append(player)
#endregion

#region Public Functions
## Crossfades to a track at the given volume. A null track fades to silence.
## Asking for the track that's already playing only adjusts its volume, so it
## carries on without restarting.
func play(stream: AudioStream, volume_db: float, fade_seconds: float) -> void:
	var volume: float = db_to_linear(volume_db)
	if stream != null and _is_playing(_active, stream):
		_fade(_active, volume, fade_seconds)
		return

	_fade(_active, 0.0, fade_seconds, true)
	if stream == null:
		return

	_active = 1 - _active
	# If the other player is still fading out this same track, bring it back
	# rather than starting it over.
	if not _is_playing(_active, stream):
		_players[_active].stream = stream
		_players[_active].volume_linear = 0.0
		_players[_active].play()
	_fade(_active, volume, fade_seconds)
#endregion

#region Private Functions
func _is_playing(index: int, stream: AudioStream) -> bool:
	return _players[index].playing and _players[index].stream == stream

## Fades one player to a volume, stopping it afterwards if asked.
func _fade(index: int, volume: float, seconds: float, stop_after: bool = false) -> void:
	if _fades[index] != null:
		_fades[index].kill()
	var player: AudioStreamPlayer = _players[index]
	var tween: Tween = create_tween()
	tween.tween_property(player, "volume_linear", volume, seconds)
	if stop_after:
		tween.tween_callback(player.stop)
	_fades[index] = tween
#endregion
