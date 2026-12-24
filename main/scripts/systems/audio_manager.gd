extends Node

const ACT_MUSIC := {
	1: "res://assets/audio/music/Ironchest_dungeon001.ogg",
	2: "res://assets/audio/music/Ironchest_dungeon002.ogg",
	3: "res://assets/audio/music/Ironchest_dungeon003.ogg",
}
const BOSS_MUSIC := "res://assets/audio/music/Ironchest_dungeon004.ogg"
const SFX := {
	"swing": "res://assets/audio/sfx/rpg/knifeSlice.ogg",
	"swing_heavy": "res://assets/audio/sfx/rpg/knifeSlice2.ogg",
	"hit": "res://assets/audio/sfx/impact/impactPunch_medium_000.ogg",
	"hit_heavy": "res://assets/audio/sfx/impact/impactPunch_heavy_001.ogg",
	"hurt": "res://assets/audio/sfx/impact/impactSoft_heavy_000.ogg",
	"enemy_die": "res://assets/audio/sfx/impact/impactSoft_medium_002.ogg",
	"jump": "res://assets/audio/sfx/rpg/cloth2.ogg",
	"land": "res://assets/audio/sfx/impact/footstep_grass_001.ogg",
	"roll": "res://assets/audio/sfx/rpg/cloth1.ogg",
	"block": "res://assets/audio/sfx/rpg/metalPot1.ogg",
	"moss_cut": "res://assets/audio/sfx/impact/impactGeneric_light_000.ogg",
	"step": "res://assets/audio/sfx/impact/footstep_concrete_000.ogg",
}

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
	if ACT_MUSIC.has(act):
		var track := load(ACT_MUSIC[act]) as AudioStream
		if track:
			play_music(track, -10)

func play_music(stream: AudioStream, volume_db: float = -8) -> void:
	if music_player.stream == stream and music_player.playing:
		return
	music_player.stream = stream
	music_player.volume_db = volume_db
	music_player.play()

func stop_music() -> void:
	music_player.stop()

func play_sfx(key_or_path: String, pitch_jitter: float = 0.08, volume_db: float = -4) -> void:
	var path: String = SFX.get(key_or_path, key_or_path)
	var stream := load(path) as AudioStream
	if not stream:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = randf_range(1 - pitch_jitter, 1 + pitch_jitter)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

func play_boss_music() -> void:
	var stream := load(BOSS_MUSIC) as AudioStream
	if stream:
		play_music(stream, -6)
