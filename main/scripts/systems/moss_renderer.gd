extends Node2D

var grid

const STAGE_SPRITES := [
	{ "path": CavernArt.TEX_DEC_HAZ, "region": Rect2(1579, 2734, 442, 181), "scale": 0.24 },
	{ "path": CavernArt.TEX_PLATFORMS, "region": Rect2(112, 1109, 368, 316), "scale": 0.28 },
	{ "path": CavernArt.TEX_DEC_HAZ, "region": Rect2(1599, 3618, 367, 399), "scale": 0.30 },
	{ "path": CavernArt.TEX_DEC_HAZ, "region": Rect2(1520, 3040, 483, 481), "scale": 0.31 },
	{ "path": CavernArt.TEX_PLATFORMS, "region": Rect2(36, 541, 392, 370), "scale": 0.38 },
]

const ALT_TUFT := { "path": CavernArt.TEX_DEC_HAZ, "region": Rect2(574, 3573, 369, 475), "scale": 0.23 }
const SIDE_FERN := { "path": CavernArt.TEX_DEC_HAZ, "region": Rect2(70, 3076, 357, 441), "scale": 0.22 }

const STAGE_TINTS: Array[Color] = [
	Color(0.75, 0.88, 0.68, 0.92),
	Color(0.84, 0.96, 0.76, 0.98),
	Color(0.92, 1.04, 0.82, 1.0),
	Color(1.02, 1.22, 0.9, 1.0),
	Color(1.16, 1.38, 1.04, 1.0),
]

var _sprites: Dictionary = {}
var _needs_sync: bool = true

func _ready() -> void:
	set_physics_process(true)

func _on_stage_changed(cell: Vector2i, stage: int) -> void:
	if not is_inside_tree():
		_needs_sync = true
		return
	_update_cell_sprite(cell, stage)

func _physics_process(_delta: float) -> void:
	if grid == null:
		return
	if _needs_sync or _sprites.size() != grid.moss.size():
		_needs_sync = false
		_sync_all()

func _sync_all() -> void:
	if grid == null:
		return
	for existing in _sprites.keys().duplicate():
		if not grid.moss.has(existing):
			var node: Node2D = _sprites[existing]
			if is_instance_valid(node):
				node.queue_free()
			_sprites.erase(existing)
	for cell in grid.moss:
		_update_cell_sprite(cell, grid.get_stage(cell))

func _update_cell_sprite(cell: Vector2i, stage: int) -> void:
	if stage <= 0:
		if _sprites.has(cell):
			var old: Node2D = _sprites[cell]
			if is_instance_valid(old):
				old.queue_free()
			_sprites.erase(cell)
		return

	var holder: Node2D
	if _sprites.has(cell) and is_instance_valid(_sprites[cell]):
		holder = _sprites[cell]
		for child in holder.get_children():
			child.queue_free()
	else:
		holder = Node2D.new()
		add_child(holder)
		_sprites[cell] = holder

	var idx := clampi(stage - 1, 0, STAGE_SPRITES.size() - 1)
	var entry: Dictionary = STAGE_SPRITES[idx]
	var tex := CavernArt.make_atlas(str(entry.path), entry.region)
	if not tex:
		return

	var tile := float(Game.TILE)
	var center := (Vector2(cell) + Vector2(0.5, 0.5)) * tile
	var seed_val := absi(hash(cell))
	var rot := _surface_rotation(cell)
	var base_sc: float = float(entry.scale) * lerpf(0.92, 1.12, float(seed_val % 10) / 9.0)
	var tint := STAGE_TINTS[idx]

	holder.position = center
	holder.rotation = rot

	var main := Sprite2D.new()
	main.texture = tex
	main.flip_h = (seed_val & 1) == 1
	main.scale = Vector2(base_sc, base_sc)
	var half_h: float = entry.region.size.y * base_sc * 0.5
	main.position = Vector2(0, tile * 0.5 - half_h + 6.0)
	main.modulate = tint
	holder.add_child(main)

	if stage >= 4:
		var side_info: Dictionary = ALT_TUFT if (seed_val & 2) == 0 else SIDE_FERN
		var side_tex := CavernArt.make_atlas(str(side_info.path), side_info.region)
		if side_tex:
			var side := Sprite2D.new()
			side.texture = side_tex
			var ssc: float = float(side_info.scale) * (1.12 if stage == 5 else 0.9)
			side.scale = Vector2(ssc, ssc)
			side.flip_h = (seed_val & 4) != 0
			var side_dir := 1.0 if (seed_val & 8) == 0 else -1.0
			var shh: float = side_info.region.size.y * ssc * 0.5
			side.position = Vector2(side_dir * tile * 0.24, tile * 0.5 - shh + 8.0)
			side.modulate = tint
			holder.add_child(side)

	if stage == 5:
		var top_tex := CavernArt.make_atlas(CavernArt.TEX_DEC_HAZ, Rect2(1520, 3040, 483, 481))
		if top_tex:
			var top := Sprite2D.new()
			top.texture = top_tex
			var tsc := 0.24
			top.scale = Vector2(tsc, tsc)
			top.flip_h = (seed_val & 16) != 0
			var thh: float = 481.0 * tsc * 0.5
			top.position = Vector2(0, tile * 0.5 - thh - 4.0)
			top.modulate = tint
			holder.add_child(top)

func _surface_rotation(cell: Vector2i) -> float:
	if grid == null:
		return 0.0
	var space := get_world_2d().direct_space_state
	if space == null:
		return 0.0
	if _is_point_solid(space, cell + Vector2i.DOWN):
		return 0.0
	if _is_point_solid(space, cell + Vector2i.LEFT):
		return PI * 0.5
	if _is_point_solid(space, cell + Vector2i.RIGHT):
		return -PI * 0.5
	if _is_point_solid(space, cell + Vector2i.UP):
		return PI
	return 0.0

func _is_point_solid(space: PhysicsDirectSpaceState2D, cell: Vector2i) -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = (Vector2(cell) + Vector2(0.5, 0.5)) * float(Game.TILE)
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	return not space.intersect_point(query, 1).is_empty()
