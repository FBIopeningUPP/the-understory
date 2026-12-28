extends Node2D

signal died 
signal slab_dropped(spawn_pos: Vector2)

@export var choir_lamps: Array[NodePath] = []
@export var snuff_interval: float = 4.5

const ROUND_ORDERS := [
	[0, 1, 2],
	[2, 0, 1],
	[1, 2, 0],
]
const BELL_PITCHES := [0.85, 1, 1.25]

var current_round : int = 0
var step_index: int = 0
var showing_sequence: bool = false
var lamps: Array[Node] = []

@onready var bell_timer: Timer = $BellTimer
@onready var snuff_timer: Timer = $SnuffTimer
@onready var bell_player: AudioStreamPlayer = $BellPlayer

func _ready() -> void:
	for path in choir_lamps:
		var lamp := get_node_or_null(path)
		if lamp:
			lamps.append(lamp)
			if lamp.has_signal("lit"):
				lamp.lit.connect(on_lamp_lit)
	snuff_timer.timeout.connect(_on_snuff_timeout)
	var bb := get_tree().get_first_node_in_group("boss_bar") as BossBar
	if bb:
		bb.start_boss("The Choir", ROUND_ORDERS.size())
	_start_round()

func _start_round() -> void:
	if current_round >= ROUND_ORDERS.size():
		snuff_timer.stop()
		var bb := get_tree().get_first_node_in_group("boss_bar") as BossBar
		if bb:
			bb.finish_boss()
		Game.increase_max_hp(1)
		died.emit()
		queue_free()
		return
	step_index = 0
	showing_sequence = true
	snuff_timer.stop()
	_reset_all_lamps()
	await _play_sequence(ROUND_ORDERS[current_round])
	showing_sequence = false
	snuff_timer.start(snuff_interval)

func _play_sequence(order: Array) -> void:
	for idx in order:
		if idx < lamps.size():
			bell_player.pitch_scale = BELL_PITCHES[idx]
			bell_player.play()
			lamps[idx].modulate = Color(1.5, 1.2, 0.7)
			bell_timer.start(0.55)
			await bell_timer.timeout
			lamps[idx].modulate = Color(1, 1, 1)
			bell_timer.start(0.25)
			await bell_timer.timeout

func on_lamp_lit(lamp: Node) -> void:
	if showing_sequence:
		return
	var idx := lamps.find(lamp)
	if idx == -1:
		return
	
	var expected: int = ROUND_ORDERS[current_round][step_index]
	if idx == expected:
		bell_player.pitch_scale = BELL_PITCHES[idx]
		bell_player.play()
		step_index += 1
		if step_index >= ROUND_ORDERS[current_round].size():
			current_round += 1
			var bb := get_tree().get_first_node_in_group("boss_bar") as BossBar
			if bb:
				bb.update_hp(ROUND_ORDERS.size() - current_round)
			_start_round()
	else:
		_on_wrong_order()

func _on_wrong_order() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		slab_dropped.emit(player.global_position + Vector2(0, -400))
	step_index = 0
	Game.shake(10, 0.22)
	AudioManager.play_sfx("block", 0.08, -2)
	_reset_all_lamps()

func _on_snuff_timeout() -> void:
	if showing_sequence or step_index == 0:
		snuff_timer.start(snuff_interval)
		return
	var target_idx: int = ROUND_ORDERS[current_round][maxi(step_index - 1, 0)]
	if target_idx < lamps.size():
		var lamp = lamps[target_idx]
		bell_player.pitch_scale = 0.55
		bell_player.play()
		lamp.modulate = Color(1.6, 0.8, 0.5)
		await get_tree().create_timer(0.35).timeout
		lamp.modulate = Color.WHITE
		if showing_sequence or step_index == 0:
			snuff_timer.start(snuff_interval)
			return
		step_index = maxi(step_index - 1, 0)
		lamp.is_lit = false
		lamp._update_visuals()
		Game.shake(4, 0.12)
	snuff_timer.start(snuff_interval)

func _reset_all_lamps() -> void:
	for lamp in lamps:
		lamp.is_lit = false
		lamp._update_visuals()
