class_name MossGrid
extends Node2D

signal state_changed(cell: Vector2i, stage: int)

const MAX_STAGE: int = 5
const GROWTH_THRESHOLD: float = .35
const NAMES := [
	"oskar", "maren", "halvor", "sunniva", "tore", "ingrid", "bram", "kari",
	"leif", "astrid", "nils", "signe", "rolf", "freja", "gunnar", "ylva",
]
@export var starting_cells: Array[Vector2i] = [
	Vector2i(2, 2)
]

@export var debug_scan_bounds: Rect2i = Rect2i(
	Vector2i(-2, -2),
	Vector2i(6, 8)
)
var moss: Dictionary = {}
var frontier: Dictionary = {}
var cut_cells: Dictionary = {}
var _solid_cache: Dictionary = {}
var light_field: Node = null
@onready var growth_timer: Timer = $GrowthTimer

func _ready() -> void:
	add_to_group("moss_grid")
	var renderer = get_node("MossRenderer")
	renderer.grid = self
	state_changed.connect(renderer._on_stage_changed)
	growth_timer.timeout.connect(_on_growth_tick)
	growth_timer.wait_time = .25
	growth_timer.one_shot = false
	growth_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	for cell in starting_cells:
		set_stage(cell, 1)
	growth_timer.start()

func get_stage(cell: Vector2i) -> int:
	return int(moss.get(cell, 0))

func set_stage(cell: Vector2i, stage: int) -> void:
	stage = clampi(stage, 0, MAX_STAGE)
	if stage == 0:
		moss.erase(cell)
	else:
		moss[cell] = stage
		frontier.erase(cell)
	state_changed.emit(cell, stage)
	Game.update_grown_count(moss.size())
	if stage > 0:
		_add_neighbours(cell)

func is_climbable(cell: Vector2i) -> bool:
	return get_stage(cell) >= 4
	
func cut(cell: Vector2i, by_enemy: bool = false) -> bool:
	var stage = get_stage(cell)
	if stage == 0:
		return false
	moss.erase(cell)
	cut_cells[cell] = true
	state_changed.emit(cell, 0)
	Game.update_grown_count(moss.size())
	AudioManager.play_sfx("moss_cut")
	if not by_enemy:
		_spawn_floating_name(cell)
		Game.update_cut_count()
		Game.change_fuel(stage * 3)
		Game.shake(4, 0.1)
	_add_neighbours(cell)
	return true

func cut_moss_in_rect(rect: Rect2) -> void:
	var top_left := world_to_cell(rect.position)
	var bottom_right := world_to_cell(rect.end)
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			cut(Vector2i(x, y), true)

func _add_neighbours(cell: Vector2i) -> void:
	var directions = [
		Vector2i.UP,
		Vector2i.DOWN,
		Vector2i.LEFT,
		Vector2i.RIGHT
	]
	for direction in directions:
		var neighbour = cell + direction
		if get_stage(neighbour) == 0 and not cut_cells.has(neighbour):
			frontier[neighbour] = true

func cell_to_world(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * Game.TILE

func world_to_cell(position: Vector2) -> Vector2i:
	return Vector2i(
		floori(position.x / Game.TILE),
		floori(position.y / Game.TILE)
	)

func _is_solid_cell(cell: Vector2i) -> bool:
	if _solid_cache.has(cell):
		return _solid_cache[cell]
	var query := PhysicsPointQueryParameters2D.new()
	query.position = cell_to_world(cell)
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	
	var result := get_world_2d().direct_space_state.intersect_point(query, 1)
	var solid := not result.is_empty()
	_solid_cache[cell] = solid
	return solid

func is_mossable(cell: Vector2i) -> bool:
	if _is_solid_cell(cell):
		return false
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if _is_solid_cell(cell + d):
			return true
	return false

func _has_light_or_bounce(cell: Vector2i) -> bool:
	if light_field.sample(cell) >= GROWTH_THRESHOLD:
		return true
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			if dx == 0 and dy == 0:
				continue
			var n := cell + Vector2i(dx, dy)
			if get_stage(n) >= 2 and light_field.sample(n) >= GROWTH_THRESHOLD:
				return true
	return false

func _on_growth_tick() -> void:
	if light_field == null or not is_instance_valid(light_field):
		light_field = get_tree().get_first_node_in_group("light_field")
		if light_field == null:
			return
	for cell in moss.keys().duplicate():
		var stage = get_stage(cell)
		if stage >= MAX_STAGE:
			continue
		if not is_mossable(cell):
			continue
		if _has_light_or_bounce(cell):
			set_stage(cell, stage + 1)
	for cell in frontier.keys().duplicate():
		if not is_mossable(cell):
			continue
		if light_field.sample(cell) < GROWTH_THRESHOLD:
			continue
		set_stage(cell, 1)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F3:
			var total = 0
			for x in range(
				debug_scan_bounds.position.x,
				debug_scan_bounds.end.x
			):
				for y in range(
					debug_scan_bounds.position.y,
					debug_scan_bounds.end.y
				):
					if _is_solid_cell(Vector2i(x, y)):
						total += 1
			print("Cut cells: ", cut_cells.size(),
				" / Mossable cells: ", total)

func to_room_data() -> RoomData:
	var data := RoomData.new()
	data.room_id = Game.current_room
	data.moss = moss.duplicate()
	data.visited = true
	for cell in cut_cells:
		data.cut_cells.append(cell)
	return data

func load_room(data: RoomData) -> void:
	moss.clear()
	cut_cells.clear()
	frontier.clear()
	_solid_cache.clear()
	for cell in data.moss:
		moss[cell] = data.moss[cell]
	if not data.visited:
		for cell in starting_cells:
			moss[cell] = 1
		data.visited = true
	for cell in data.cut_cells:
		cut_cells[cell] = true
	for cell in moss.keys().duplicate():
		_add_neighbours(cell)
	get_node("MossRenderer").queue_redraw()

func _spawn_floating_name(cell: Vector2i) -> void:
	var lbl := Label.new()
	var idx := absi(hash(cell)) % NAMES.size()
	lbl.text = NAMES[idx]
	lbl.global_position = cell_to_world(cell) + Vector2(-24, -32)
	lbl.modulate = Color(0.95, 0.9, 0.8, 1)
	get_tree().current_scene.add_child(lbl)
	var tween := lbl.create_tween()
	tween.tween_property(lbl, "position:y", lbl.position.y - 48, 1.4)
	tween.parallel().tween_property(lbl, "modulate:a", 0, 1.4)
	tween.tween_callback(lbl.queue_free)
