class_name LevelGenerator
extends RefCounted

const ROOM_W := 1920
const ROOM_H := 1080
const WALL_T := 64

static func generate_room(container: Node2D, seed_text: String, act: int = 1, wall_lamp_scene: PackedScene = null, slime_scene: PackedScene = null) -> void:
	for child in container.get_children():
		child.queue_free()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_text.hash()
	
	_add_block(container, Vector2(ROOM_W * 0.5, ROOM_H - WALL_T * 0.5), Vector2(ROOM_W, WALL_T))
	_add_block(container, Vector2(ROOM_W * 0.5, WALL_T * 0.5), Vector2(ROOM_W, WALL_T))
	_add_block(container, Vector2(WALL_T * 0.5, ROOM_H * 0.3), Vector2(WALL_T, ROOM_H * 0.6))
	_add_block(container, Vector2(ROOM_W - WALL_T * 0.5, ROOM_H * 0.3), Vector2(WALL_T, ROOM_H * 0.6))
	
	var platform_count := 5 if act == 1 else (7 if act == 2 else 6)
	for i in platform_count:
		var w := rng.randf_range(220, 420)
		var h := 48 if act == 2 else 64
		var x := rng.randf_range(240, ROOM_W - 240)
		var y := (220.0 + i * 110.0) if act == 2 else rng.randf_range(260.0, ROOM_H - 220.0)
		_add_block(container, Vector2(x, y), Vector2(w, h))
		
		if wall_lamp_scene and i == 1:
			var lamp := wall_lamp_scene.instantiate()
			lamp.position = Vector2(x, y - 96)
			container.add_child(lamp)
		if slime_scene and rng.randf() < 0.45:
			var slime := slime_scene.instantiate()
			slime.position = Vector2(x, y - 96)
			container.add_child(slime)
	var moss_grid := container.get_tree().get_first_node_in_group("moss_grid")
	if moss_grid:
		for i in 10:
			var cell := Vector2i(rng.randi_range(1, 13), rng.randi_range(2, 7))
			moss_grid.set_stage(cell, rng.randi_range(1, 3))

static func _add_block(parent: Node2D, pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	col.shape = rect
	body.add_child(col)
	
	var occ := LightOccluder2D.new()
	var poly := OccluderPolygon2D.new()
	var h := size * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(-h.x, -h.y), Vector2(h.x, -h.y),
		Vector2(h.x, h.y), Vector2(-h.x, h.y)
	])
	occ.occluder = poly
	body.add_child(occ)
	
	var vis := ColorRect.new()
	vis.size = size
	vis.color = Color(0.14, 0.16, 0.15)
	body.add_child(vis)
	
	parent.add_child(body)
