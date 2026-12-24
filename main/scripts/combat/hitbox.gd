class_name Hitbox
extends Area2D

signal hit_landed(hurtbox: Hurtbox, hit_pos: Vector2)

const REPEAT_MS := 400

@export var damage: int = 1
@export var active: bool = true

var _last_hit: Dictionary = {}

func reset_hits() -> void:
	_last_hit.clear()

func _physics_process(_delta: float) -> void:
	if not active:
		return

	var now := Time.get_ticks_msec()
	for area in get_overlapping_areas():
		if not (area is Hurtbox):
			continue
		var id := area.get_instance_id()
		if now - int(_last_hit.get(id, -100000)) < REPEAT_MS:
			continue
		_last_hit[id] = now
		area.hit(damage, global_position)
		hit_landed.emit(area, area.global_position)
