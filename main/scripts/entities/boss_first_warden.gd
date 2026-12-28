extends Node2D

signal died
signal phase_changed(new_phase: int)

@export var max_hp: int = 3
@export var reclaim_intervals := [2, 1.2, 0.7]
@export var shaft_eat_speed: float = 90

var hp: int 
var phase: int = 1
var eat_line_y: float = 0

@onready var reclaim_timer: Timer = $ReclaimTimer
@onready var heart: Area2D = $Heart

func _ready() -> void:
	hp = max_hp
	reclaim_timer.timeout.connect(_on_reclaim_tick)
	heart.hurt.connect(_on_hurt)
	var bb := get_tree().get_first_node_in_group("boss_bar") as BossBar
	if bb:
		bb.start_boss("The First Warden", max_hp)
	_start_phase(1)

func _on_hurt(amount: int, _from: Vector2) -> void:
	take_damage(amount)

func _process(delta: float) -> void:
	if phase == 3:
		eat_line_y -= shaft_eat_speed * delta
		_eat_moss_below(eat_line_y)

func _start_phase(new_phase: int) -> void:
	phase = new_phase
	phase_changed.emit(phase)
	reclaim_timer.wait_time = reclaim_intervals[clampi(phase - 1, 0, 2)]
	reclaim_timer.start()
	if phase == 3:
		var player := get_tree().get_first_node_in_group("player") as Node2D
		eat_line_y = (player.global_position.y + 300) if player else 900

func _on_reclaim_tick() -> void:
	var moss_grid := get_tree().get_first_node_in_group("moss_grid")
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not moss_grid or not player:
		return
	
	var heart_sprite := heart.get_node_or_null("Sprite2D") as CanvasItem
	if heart_sprite:
		var tw := create_tween()
		tw.tween_property(heart_sprite, "modulate", Color(1.6, 0.4, 0.4), 0.15)
		tw.tween_property(heart_sprite, "modulate", Color.WHITE, 0.15)
	Game.shake(5, 0.15)
	await get_tree().create_timer(0.3).timeout
	
	var target_pos := player.global_position + Vector2(randf_range(-200, 200), randf_range(-100, 100))
	var rect := Rect2(target_pos - Vector2(128, 128), Vector2(256, 256))
	moss_grid.cut_moss_in_rect(rect)

func _eat_moss_below(y_threshold: float) -> void:
	var moss_grid := get_tree().get_first_node_in_group("moss_grid")
	if moss_grid and moss_grid.has_method("cut_moss_in_rect"):
		var rect := Rect2(Vector2(-2000, y_threshold), Vector2(4000, 256))
		moss_grid.cut_moss_in_rect(rect)

func take_damage(amount: int) -> void:
	hp -= amount
	var bb := get_tree().get_first_node_in_group("boss_bar") as BossBar
	if bb:
		bb.update_hp(hp)
	if hp <= 0:
		reclaim_timer.stop()
		if bb:
			bb.finish_boss()
		Game.increase_max_hp(1)
		died.emit()
		queue_free()
	else:
		_start_phase(phase + 1)
