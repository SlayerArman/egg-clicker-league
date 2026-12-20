extends Node

var tap_sfx: AudioStream = null
var crack_sfx: AudioStream = null
var break_sfx: AudioStream = null

var is_muted: bool = false
var _players: Array[AudioStreamPlayer] = []
const POOL_SIZE: int = 8


func _ready() -> void:
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	
	if ResourceLoader.exists("res://assets/audio/tap.wav"):
		tap_sfx = load("res://assets/audio/tap.wav")
	if ResourceLoader.exists("res://assets/audio/crack.wav"):
		crack_sfx = load("res://assets/audio/crack.wav")
	if ResourceLoader.exists("res://assets/audio/break.wav"):
		break_sfx = load("res://assets/audio/break.wav")


func play_tap() -> void:
	_play(tap_sfx, randf_range(0.92, 1.12), -6.0)


func play_crack() -> void:
	_play(crack_sfx, randf_range(0.95, 1.05), -2.0)


func play_break() -> void:
	_play(break_sfx, 1.0, 0.0)


func toggle_mute() -> bool:
	is_muted = not is_muted
	var bus_idx: int = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus_idx, is_muted)
	return is_muted


func _play(stream: AudioStream, pitch: float, volume_db: float) -> void:
	if is_muted or stream == null:
		return
	
	for p in _players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = pitch
			p.volume_db = volume_db
			p.play()
			return
	
	_players[0].stream = stream
	_players[0].pitch_scale = pitch
	_players[0].volume_db = volume_db
	_players[0].play()
