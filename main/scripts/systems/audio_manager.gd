extends Node

@onready var ambience_player := AudioStreamPlayer.new()
@onready var music_player := AudioStreamPlayer.new()

var reverb_effect: AudioEffectReverb

func _ready() -> void:
	add_child(ambience_player)
	add_child(music_player)
	
	var ambience_stream := load("res://assets/audio/ambience/caverns.ogg")
	if ambience_stream:
		ambience_player.stream = ambience_stream
		ambience_player.volume_db = -18
		ambience_player.play()
	reverb_effect = AudioEffectReverb.new()
	AudioServer.add_bus_effect(0, reverb_effect)
	set_act_audio(1)

func set_act_audio(act: int) -> void:
	match act:
		1:
			reverb_effect.room_size = 0.25
			reverb_effect.damping =  0.6
			reverb_effect.wet = 0.15
			music_player.pitch_scale = 1
		2:
			reverb_effect.room_size = 0.55
			reverb_effect.damping = 0.45
			reverb_effect.wet = 0.28
			music_player.pitch_scale = 0.90
		3:
			reverb_effect.room_size = 0.88
			reverb_effect.damping = 0.25
			reverb_effect.wet = 0.2
			music_player.pitch_scale = 0.80
		4:
			reverb_effect.room_size = 0.4
			reverb_effect.wet = 0.2
			music_player.stop()

func play_music(stream: AudioStream, volume_db: float = -8) -> void:
	if music_player.stream == stream and music_player.playing:
		return
	music_player.stream = stream
	music_player.volume_db = volume_db
	music_player.play()

func stop_music() -> void:
	music_player.stop()
