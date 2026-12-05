extends Node

class_name AudioManager

@export var music_volume: float = 0.5
@export var sfx_volume: float = 0.8

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var current_music: String = ""

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	for i in range(8):
		var sfx = AudioStreamPlayer.new()
		sfx.bus = "SFX"
		add_child(sfx)
		sfx_players.append(sfx)

func play_music(music_name: String, fade_time: float = 1.0) -> void:
	if current_music == music_name:
		return
	var stream = preload("res://assets/audio/music/%s.ogg" % music_name)
	if stream:
		if music_player.playing:
			music_player.stream = stream
			music_player.volume_db = linear_to_db(music_volume)
			music_player.play()
		else:
			music_player.stream = stream
			music_player.volume_db = linear_to_db(music_volume)
			music_player.play()
		current_music = music_name

func stop_music(fade_time: float = 1.0) -> void:
	music_player.stop()
	current_music = ""

func play_sfx(sfx_name: String, position: Vector2 = Vector2.ZERO, pitch: float = 1.0) -> void:
	var stream = preload("res://assets/audio/sfx/%s.ogg" % sfx_name)
	if not stream:
		return
	for sfx in sfx_players:
		if not sfx.playing:
			sfx.stream = stream
			sfx.volume_db = linear_to_db(sfx_volume)
			sfx.pitch_scale = pitch
			sfx.play()
			return
	sfx_players[0].stream = stream
	sfx_players[0].volume_db = linear_to_db(sfx_volume)
	sfx_players[0].pitch_scale = pitch
	sfx_players[0].play()

func set_music_volume(vol: float) -> void:
	music_volume = clamp(vol, 0.0, 1.0)
	if music_player.playing:
		music_player.volume_db = linear_to_db(music_volume)

func set_sfx_volume(vol: float) -> void:
	sfx_volume = clamp(vol, 0.0, 1.0)