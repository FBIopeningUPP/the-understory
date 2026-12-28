class_name LevelGenerator
extends RefCounted

const ROOM_W := 1920.0
const ROOM_H := 1080.0
const HALF_W := 960.0
const HALF_H := 540.0
const WALL_T := 96.0
const FLOOR_Y := 448.0
const CEIL_Y := -540.0
const SAFE_SPAWN_X := 550

static func _is_safe_for_hazard(x: float) -> bool:
	return absf(x) < SAFE_SPAWN_X

const DOOR_SCENE := preload("res://scenes/objects/door.tscn")
const SPIKES_SCENE := preload("res://scenes/objects/spikes.tscn")
const LAMP_SCENE := preload("res://scenes/objects/wall_lamp.tscn")
const SLIME_SCENE := preload("res://scenes/entities/slime.tscn")
const BOSS_PRUNER_SCENE := preload("res://scenes/entities/boss_pruner.tscn")
const BOSS_CHOIR_SCENE := preload("res://scenes/entities/boss_choir.tscn")
const BOSS_WARDEN_SCENE := preload("res://scenes/entities/boss_first_warden.tscn")

const ROOM_ORDER := [
	"act1_r01", "act1_r02", "act1_r03", "act1_r04", "act1_r05", "act1_r06",
	"act1_r07", "act1_r08", "act1_r09", "act1_r10", "act1_r11", "act1_r12",
	"act2_r01", "act2_r02", "act2_r03", "act2_r04", "act2_r05", "act2_r06",
	"act2_r07", "act2_r08", "act2_r09", "act2_r10", "act2_r11", "act2_r12",
	"act2_r13", "act2_r14", "act2_r15", "act2_r16",
	"act3_r01", "act3_r02", "act3_r03", "act3_r04", "act3_r05", "act3_r06",
	"act3_r07", "act3_r08", "act3_r09", "act3_r10", "act3_r11", "act3_r12",
]

const SECRET_ORDER := [
	"secret_01", "secret_02", "secret_03", "secret_04", "secret_05", "secret_06",
]

const LAMP_ROOMS := {
	"act1_r02": { "id": "lamp_01", "text": "Oskar. kept the third star" },
	"act1_r06": { "id": "lamp_02", "text": "Do not cut what remembers your name" },
	"act1_r11": { "id": "lamp_03", "text": "The stone does not forget a single blade" },
	"act2_r04": { "id": "lamp_2_01", "text": "Maren hung her lantern on the lowest shelf" },
	"act2_r09": { "id": "lamp_2_02", "text": "Every row is someone's breath" },
	"act2_r14": { "id": "lamp_2_03", "text": "Listen before the bell answers" },
	"act3_r03": { "id": "lamp_3_01", "text": "The room reads back what you leave behind" },
	"act3_r06": { "id": "lamp_3_02", "text": "The first warden grew tired of counting" },
	"act3_r09": { "id": "lamp_3_03", "text": "One flame is enough to wake the stair" },
}

const BOSS_ROOMS := {
	"act1_r12": "pruner",
	"act2_r16": "choir",
	"act3_r10": "warden",
}

const SECRET_ENTRANCES := {
	"act1_r06": { "target": "secret_01", "act": 1 },
	"act2_r13": { "target": "secret_03", "act": 2 },
	"act3_r08": { "target": "secret_05", "act": 3 },
}

enum Archetype { GLADE, TERRACES, CHASM, PILLARS, CANOPY, ARENA, SANCTUARY }

static func generate_room(container: Node2D, seed_text: String, act: int = 1, wall_lamp_scene: PackedScene = null, slime_scene: PackedScene = null) -> void:
	for child in container.get_children():
		child.queue_free()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_text.hash()
	var lamp_sc := wall_lamp_scene if wall_lamp_scene else LAMP_SCENE
	var slime_sc := slime_scene if slime_scene else SLIME_SCENE
	_build_cavern_interior(container, seed_text, act, rng, false, lamp_sc, slime_sc, true)

static func build_named_room(room: Node2D, room_id: String) -> void:
	var meta: Dictionary = Rooms.ROOM_META.get(room_id, { "title": room_id, "act": 1 })
	var act: int = int(meta.get("act", 1))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("understory_room_" + room_id)

	var is_boss := BOSS_ROOMS.has(room_id)
	var is_sanctuary := room_id in ["act1_r01", "act1_r06", "act1_r11", "act2_r05", "act3_r09", "act3_r12"]
	var is_signature := room_id in ["act1_r03", "act2_r04", "act2_r06", "act2_r14"]

	for child in room.get_children():
		if child.name in ["Moss", "LightField", "Spawns"]:
			continue
		child.free()

	var geo := Node2D.new()
	geo.name = "CavernGeometry"
	room.add_child(geo)
	room.move_child(geo, 0)

	_build_cavern_interior(geo, room_id, act, rng, is_boss, LAMP_SCENE, SLIME_SCENE, not is_sanctuary and not is_boss, not is_boss and not is_signature)
	
	_add_foreground_framing(geo, act, rng)
	if is_signature:
		_build_signature_room(geo, room_id, act, rng)
	
	if is_boss:
		_build_boss_arena(geo, BOSS_ROOMS[room_id], act, rng)

	var spawns := room.get_node_or_null("Spawns") as Node2D
	if not spawns:
		spawns = Node2D.new()
		spawns.name = "Spawns"
		room.add_child(spawns)
	for child in spawns.get_children():
		child.free()
	_add_marker(spawns, "start", Vector2(-690, 320))
	_add_marker(spawns, "from_prev", Vector2(-690, 320))
	_add_marker(spawns, "from_next", Vector2(690, 320))
	_add_marker(spawns, "from_r01", Vector2(-690, 320))
	_add_marker(spawns, "from_r02", Vector2(690, 320))

	var prev_id := ""
	var next_id := ""
	if room_id in ROOM_ORDER:
		var idx := ROOM_ORDER.find(room_id)
		if idx > 0:
			prev_id = ROOM_ORDER[idx - 1]
		if idx < ROOM_ORDER.size() - 1:
			next_id = ROOM_ORDER[idx + 1]
	elif room_id in SECRET_ORDER:
		var sidx := SECRET_ORDER.find(room_id)
		if sidx > 0:
			prev_id = SECRET_ORDER[sidx - 1]
		if sidx < SECRET_ORDER.size() - 1:
			next_id = SECRET_ORDER[sidx + 1]

	if prev_id != "":
		_add_door(room, Vector2(-815, 320), prev_id, "from_next", act)
	if next_id != "":
		_add_door(room, Vector2(815, 320), next_id, "from_prev", act)

	if SECRET_ENTRANCES.has(room_id):
		var sinfo: Dictionary = SECRET_ENTRANCES[room_id]
		_add_door(room, Vector2(0, 320), str(sinfo.target), "from_prev", 4, int(sinfo.act))

	if LAMP_ROOMS.has(room_id):
		var linfo: Dictionary = LAMP_ROOMS[room_id]
		var lamp := LAMP_SCENE.instantiate()
		lamp.position = Vector2(-220 if is_sanctuary else 0, 304)
		lamp.lamp_id = str(linfo.id)
		lamp.inscription = str(linfo.text)
		room.add_child(lamp)

	if is_boss:
		var boss_type: String = str(BOSS_ROOMS[room_id])
		match boss_type:
			"pruner":
				var b := BOSS_PRUNER_SCENE.instantiate()
				b.position = Vector2(320, 260)
				room.add_child(b)
			"choir":
				var choir_lamps: Array[NodePath] = []
				var lamp_positions := [Vector2(-440, 144), Vector2(0, 9), Vector2(440, 144)]
				for i in 3:
					var l := LAMP_SCENE.instantiate()
					l.name = "ChoirLamp%d" % i
					l.position = lamp_positions[i]
					l.lamp_id = "choir_lamp_%d" % i
					l.inscription = "A note rings down the shelf."
					room.add_child(l)
					choir_lamps.append(NodePath("../ChoirLamp%d" % i))
				var b := BOSS_CHOIR_SCENE.instantiate()
				b.position = Vector2(0, -180)
				b.choir_lamps = choir_lamps
				room.add_child(b)
			"warden":
				var b := BOSS_WARDEN_SCENE.instantiate()
				b.position = Vector2(0, 290)
				room.add_child(b)

	var moss := room.get_node_or_null("Moss")
	if moss:
		var cells: Array[Vector2i] = []
		var patch_count := 6 if not is_boss else 8
		for i in patch_count:
			var cx := rng.randi_range(-6, 6)
			cells.append(Vector2i(cx, 2))
			if rng.randf() < 0.65:
				cells.append(Vector2i(cx + 1, 2))
		moss.starting_cells = cells

static func _pick_archetype(room_id: String, act: int, is_boss: bool, rng: RandomNumberGenerator) -> int:
	if is_boss:
		return Archetype.ARENA
	if room_id in ["act1_r01", "act1_r06", "act1_r11", "act2_r05", "act3_r09", "act3_r12"]:
		return Archetype.SANCTUARY
	var pool := [
		Archetype.GLADE,
		Archetype.TERRACES,
		Archetype.CHASM,
		Archetype.PILLARS,
		Archetype.CANOPY,
	]
	if act == 2:
		pool.append(Archetype.TERRACES)
		pool.append(Archetype.PILLARS)
	elif act == 3:
		pool.append(Archetype.PILLARS)
		pool.append(Archetype.CHASM)
	return pool[rng.randi_range(0, pool.size() - 1)]

static func _build_cavern_interior(container: Node2D, room_id: String, act: int, rng: RandomNumberGenerator, is_boss: bool, lamp_scene: PackedScene, slime_scene: PackedScene, spawn_enemies: bool, add_archetype_platforms: bool = true) -> void:
	var style := CavernArt.get_act_style(act)
	var arch := _pick_archetype(room_id, act, is_boss, rng)

	var bg_layer := Node2D.new()
	bg_layer.name = "Background"
	bg_layer.z_index = -5
	container.add_child(bg_layer)

	var backdrop := ColorRect.new()
	backdrop.position = Vector2(-HALF_W - 220, CEIL_Y - 120)
	backdrop.size = Vector2(ROOM_W + 440, ROOM_H + 360)
	backdrop.color = style.core.lerp(style.bg, 0.25)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_layer.add_child(backdrop)

	var pillar_count := rng.randi_range(3, 5)
	for i in pillar_count:
		var px := lerpf(-760.0, 760.0, float(i) / maxf(1.0, float(pillar_count - 1))) + rng.randf_range(-90.0, 90.0)
		var region: Rect2 = CavernArt.BG_PILLARS[rng.randi_range(0, CavernArt.BG_PILLARS.size() - 1)]
		var sp := Sprite2D.new()
		sp.texture = CavernArt.make_atlas(CavernArt.TEX_BG_DEC, region)
		var target_h := rng.randf_range(980.0, 1220.0)
		var sc := target_h / region.size.y
		sp.scale = Vector2(sc * rng.randf_range(0.7, 1.05), sc)
		sp.position = Vector2(px, -40.0 + rng.randf_range(-30.0, 30.0))
		sp.modulate = style.bg
		sp.flip_h = rng.randf() < 0.5
		bg_layer.add_child(sp)

	for i in rng.randi_range(2, 4):
		var region: Rect2 = CavernArt.BG_ROCKS[rng.randi_range(0, CavernArt.BG_ROCKS.size() - 1)]
		var sp := Sprite2D.new()
		sp.texture = CavernArt.make_atlas(CavernArt.TEX_BG_DEC, region)
		var sc := rng.randf_range(0.42, 0.72)
		sp.scale = Vector2(sc, sc)
		sp.position = Vector2(rng.randf_range(-740.0, 740.0), FLOOR_Y - region.size.y * sc * 0.42)
		sp.modulate = style.bg
		sp.flip_h = rng.randf() < 0.5
		bg_layer.add_child(sp)

	for i in rng.randi_range(2, 4):
		var region: Rect2 = CavernArt.MOSSY_HILLS[rng.randi_range(0, CavernArt.MOSSY_HILLS.size() - 1)]
		var sp := Sprite2D.new()
		sp.texture = CavernArt.make_atlas(CavernArt.TEX_HILLS, region)
		var sc := rng.randf_range(0.45, 0.75)
		sp.scale = Vector2(sc, sc)
		sp.position = Vector2(rng.randf_range(-700.0, 700.0), FLOOR_Y - 56.0 - region.size.y * sc * 0.34)
		sp.modulate = style.mid_bg
		sp.flip_h = rng.randf() < 0.5
		bg_layer.add_child(sp)

	for i in rng.randi_range(1, 3):
		var region: Rect2 = CavernArt.VINE_TRUNKS[rng.randi_range(0, CavernArt.VINE_TRUNKS.size() - 1)]
		var sp := Sprite2D.new()
		sp.texture = CavernArt.make_atlas(CavernArt.TEX_DEC_HAZ, region)
		var sc := rng.randf_range(0.42, 0.65)
		sp.scale = Vector2(sc, sc)
		sp.position = Vector2(rng.randf_range(-720.0, 720.0), rng.randf_range(-160.0, 80.0))
		sp.modulate = style.mid_bg
		sp.flip_h = rng.randf() < 0.5
		bg_layer.add_child(sp)

	for i in rng.randi_range(2, 3):
		var lx := lerpf(-560.0, 560.0, float(i) / 2.0) + rng.randf_range(-120.0, 120.0)
		var shaft := PointLight2D.new()
		shaft.texture = CavernArt.get_glow_texture()
		shaft.position = Vector2(lx, rng.randf_range(-260.0, 80.0))
		shaft.texture_scale = rng.randf_range(3.6, 5.2)
		shaft.energy = rng.randf_range(0.32, 0.52)
		shaft.color = style.light
		shaft.shadow_enabled = false
		container.add_child(shaft)

	var floor_body := _add_block(container, Vector2(0, FLOOR_Y), Vector2(ROOM_W + 128, 128), act, true, false)
	floor_body.name = "Ground"
	_add_block(container, Vector2(0, CEIL_Y), Vector2(ROOM_W + 128, 128), act, false, true)
	_add_block(container, Vector2(-HALF_W - 24, -140), Vector2(WALL_T, 720), act, false, false)
	_add_block(container, Vector2(HALF_W + 24, -140), Vector2(WALL_T, 720), act, false, false)
	_add_block(container, Vector2(-HALF_W - 72, 300), Vector2(64, 420), act, false, false)
	_add_block(container, Vector2(HALF_W + 72, 300), Vector2(64, 420), act, false, false)

	var platforms: Array[Dictionary] = []
	if add_archetype_platforms:
		match arch:
			Archetype.GLADE:
				platforms = [
					{ "pos": Vector2(-380, 250), "size": Vector2(300, 56) },
					{ "pos": Vector2(0, 125), "size": Vector2(340, 58) },
					{ "pos": Vector2(380, 250), "size": Vector2(280, 56) },
				]
			Archetype.TERRACES:
				platforms = [
					{ "pos": Vector2(-470, 260), "size": Vector2(260, 56) },
					{ "pos": Vector2(-160, 130), "size": Vector2(290, 56) },
					{ "pos": Vector2(160, 10), "size": Vector2(300, 56) },
					{ "pos": Vector2(470, 150), "size": Vector2(260, 56) },
				]
			Archetype.CHASM:
				platforms = [
					{ "pos": Vector2(-480, 250), "size": Vector2(240, 56) },
					{ "pos": Vector2(-170, 175), "size": Vector2(230, 54) },
					{ "pos": Vector2(140, 240), "size": Vector2(250, 56) },
					{ "pos": Vector2(450, 175), "size": Vector2(240, 56) },
					{ "pos": Vector2(-10, 40), "size": Vector2(280, 56) },
				]
			Archetype.PILLARS:
				_add_block(container, Vector2(-320, 150), Vector2(116, 480), act, false, false)
				_add_block(container, Vector2(320, 130), Vector2(116, 520), act, false, false)
				platforms = [
					{ "pos": Vector2(0, 250), "size": Vector2(320, 56) },
					{ "pos": Vector2(0, 90), "size": Vector2(280, 56) },
				]
			Archetype.CANOPY:
				platforms = [
					{ "pos": Vector2(-390, 245), "size": Vector2(340, 58) },
					{ "pos": Vector2(390, 245), "size": Vector2(340, 58) },
					{ "pos": Vector2(0, 105), "size": Vector2(400, 60) },
				]
			Archetype.ARENA:
				platforms = []
			Archetype.SANCTUARY:
				platforms = [
					{ "pos": Vector2(-330, 250), "size": Vector2(300, 56) },
					{ "pos": Vector2(330, 250), "size": Vector2(300, 56) },
				]

	for p in platforms:
		var pos: Vector2 = p.pos
		var sz: Vector2 = p.size
		if not is_boss:
			pos += Vector2(rng.randf_range(-28.0, 28.0), rng.randf_range(-16.0, 16.0))
			sz.x = clampf(sz.x + rng.randf_range(-24.0, 36.0), 210.0, 440.0)
		_add_floating_platform(container, pos, sz, rng, act)
		if rng.randf() < 0.85:
			var px := pos.x + rng.randf_range(-sz.x * 0.3, sz.x * 0.3)
			container.add_child(CavernArt.make_animated_plant(Vector2(px, pos.y - sz.y * 0.5 + 8.0), rng, act, 0.92))
		if rng.randf() < 0.65:
			var hx := pos.x + rng.randf_range(-sz.x * 0.32, sz.x * 0.32)
			var hang := CavernArt.make_hanging_prop(Vector2(hx, pos.y + sz.y * 0.5 - 6.0), rng, act)
			hang.scale *= 0.62
			hang.z_index = -1
			container.add_child(hang)

	var hang_count := rng.randi_range(6, 10)
	for i in hang_count:
		var hx := lerpf(-840.0, 840.0, float(i) / maxf(1.0, float(hang_count - 1))) + rng.randf_range(-65.0, 65.0)
		var hang := CavernArt.make_hanging_prop(Vector2(hx, CEIL_Y + 52.0), rng, act)
		hang.z_index = -2
		container.add_child(hang)

	var flora_layer := Node2D.new()
	flora_layer.name = "Flora"
	flora_layer.z_index = -1
	container.add_child(flora_layer)

	for i in rng.randi_range(2, 4):
		var bx := rng.randf_range(-620.0, 620.0)
		var region: Rect2 = CavernArt.BOULDERS[rng.randi_range(0, CavernArt.BOULDERS.size() - 1)]
		var sc := rng.randf_range(0.16, 0.25)
		var b := Sprite2D.new()
		b.texture = CavernArt.make_atlas(CavernArt.TEX_DEC_HAZ, region)
		b.scale = Vector2(sc, sc)
		b.flip_h = rng.randf() < 0.5
		b.position = Vector2(bx, FLOOR_Y - 62.0 - region.size.y * sc * 0.42)
		b.modulate = style.mid_bg
		flora_layer.add_child(b)

	for i in rng.randi_range(5, 9):
		var fx := rng.randf_range(-740.0, 740.0)
		var region: Rect2 = CavernArt.FLOOR_FLORA[rng.randi_range(0, CavernArt.FLOOR_FLORA.size() - 1)]
		var sc := rng.randf_range(0.22, 0.34)
		var f := Sprite2D.new()
		f.texture = CavernArt.make_atlas(CavernArt.TEX_DEC_HAZ, region)
		f.scale = Vector2(sc, sc)
		f.flip_h = rng.randf() < 0.5
		f.position = Vector2(fx, FLOOR_Y - 58.0 - region.size.y * sc * 0.42)
		f.modulate = style.plant
		flora_layer.add_child(f)

	for i in rng.randi_range(4, 7):
		var ax := rng.randf_range(-680.0, 680.0)
		flora_layer.add_child(CavernArt.make_animated_plant(Vector2(ax, FLOOR_Y - 54.0), rng, act, rng.randf_range(0.85, 1.15)))

	container.add_child(CavernArt.make_ambient_spores(Rect2(-HALF_W, CEIL_Y + 60, ROOM_W, ROOM_H - 120), act))

	if spawn_enemies:
		var spike_count := 1 if act == 1 else (2 if act >= 2 else 1)
		if arch == Archetype.CHASM:
			spike_count += 1
		for i in spike_count:
			var sx := rng.randf_range(-420.0, 420.0)
			if not _is_safe_for_hazard(sx):
				continue
			var sp := SPIKES_SCENE.instantiate()
			sp.position = Vector2(sx, FLOOR_Y - 76.0)
			container.add_child(sp)

		if slime_scene:
			var enemy_count := rng.randi_range(1, 2) if act == 1 else rng.randi_range(2, 3)
			for i in enemy_count:
				var sl := slime_scene.instantiate()
				var variant_roll := rng.randf()
				if act >= 2 and variant_roll < 0.28:
					sl.variant = 2
					sl.max_hp = 6
					sl.move_speed = 55.0
					sl.hop_force = 0.0
				elif variant_roll < 0.58:
					sl.variant = 1
					sl.max_hp = 4
					sl.move_speed = 135.0
				else:
					sl.variant = 0
				if i < platforms.size() and rng.randf() < 0.45 and _is_safe_for_hazard(platforms[i].pos.x):
					var pp: Vector2 = platforms[i].pos
					sl.position = Vector2(pp.x, pp.y - 78.0)
				else:
					sl.position = Vector2(rng.randf_range(-380.0, 380.0), 330.0)
				container.add_child(sl)

	if lamp_scene and room_id.is_empty():
		var lamp := lamp_scene.instantiate()
		lamp.position = Vector2(0, 304)
		container.add_child(lamp)
	

static func _add_block(parent: Node2D, pos: Vector2, size: Vector2, act: int, show_top_moss: bool, is_ceiling: bool) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0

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
		Vector2(h.x, h.y), Vector2(-h.x, h.y),
	])
	occ.occluder = poly
	body.add_child(occ)

	body.add_child(CavernArt.make_mossy_slab_visual(size, act, show_top_moss, is_ceiling))
	parent.add_child(body)
	return body

static func _add_floating_platform(parent: Node2D, pos: Vector2, size: Vector2, rng: RandomNumberGenerator, act: int) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	col.shape = rect
	col.one_way_collision = true
	col.one_way_collision_margin = 12
	body.add_child(col)

	var occ := LightOccluder2D.new()
	var poly := OccluderPolygon2D.new()
	var h := size * 0.42
	poly.polygon = PackedVector2Array([
		Vector2(-h.x, -h.y), Vector2(h.x, -h.y),
		Vector2(h.x, h.y), Vector2(-h.x, h.y),
	])
	occ.occluder = poly
	body.add_child(occ)

	body.add_child(CavernArt.make_floating_platform_visual(size.x, size.y, rng, act))
	parent.add_child(body)
	return body

static func _add_marker(parent: Node2D, marker_name: String, pos: Vector2) -> void:
	var m := Marker2D.new()
	m.name = marker_name
	m.position = pos
	parent.add_child(m)

static func _add_door(parent: Node2D, pos: Vector2, target_room: String, target_spawn: String, act: int, requires_lamps: int = 0) -> void:
	var d := DOOR_SCENE.instantiate()
	d.position = pos
	d.target_room = target_room
	d.target_spawn = target_spawn
	d.requires_act_lamps = requires_lamps
	var style := CavernArt.get_act_style(act)
	var glow := d.get_node_or_null("PointLight2D") as PointLight2D
	if glow:
		glow.color = style.light
	parent.add_child(d)

static func _build_boss_arena(container: Node2D, boss_key: String, act: int, rng: RandomNumberGenerator) -> void:
	match boss_key:
		"pruner":
			_add_floating_platform(container, Vector2(-500, 245), Vector2(300, 48), rng, act)
			_add_floating_platform(container, Vector2(500, 245), Vector2(300, 48), rng, act)
			_add_floating_platform(container, Vector2(0, 110), Vector2(280, 48), rng, act)
		"choir":
			_add_floating_platform(container, Vector2(-440, 250), Vector2(280, 48), rng, act)
			_add_floating_platform(container, Vector2(0, 115), Vector2(280, 48), rng, act)
			_add_floating_platform(container, Vector2(440, 250), Vector2(280, 48), rng, act)
		"warden":
			_add_floating_platform(container, Vector2(-260, 260), Vector2(280, 48), rng, act)
			_add_floating_platform(container, Vector2(180, 130), Vector2(280, 48), rng, act)
			_add_floating_platform(container, Vector2(-180, 0), Vector2(280, 48), rng, act)
			_add_floating_platform(container, Vector2(180, -130), Vector2(280, 48), rng, act)
			_add_floating_platform(container, Vector2(0, -240), Vector2(320, 48), rng, act)

static func _add_foreground_framing(container: Node2D, act:int, rng: RandomNumberGenerator) -> void:
	var col := Color(0.02, 0.04, 0.03, 0.85) if act == 1 else (Color(0.05, 0.03, 0.01, 0.85) if act == 2 else Color(0.02, 0.02, 0.03, 0.9))
	for side in [-1, 1]:
		var pillar := ColorRect.new()
		pillar.size = Vector2(rng.randf_range(56, 110), rng.randf_range(220, 420))
		pillar.position = Vector2(side * HALF_W - (0 if side < 0 else pillar.size.x), CEIL_Y)
		pillar.color = col
		pillar.z_index = 10
		pillar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		container.add_child(pillar)

static func _build_signature_room(container: Node2D, room_id: String, act: int, rng: RandomNumberGenerator) -> bool:
	match room_id:
		"act1_r03":
			for i in 4:
				_add_floating_platform(container, Vector2(-240 + i * 180, 255 - i * 130), Vector2(230, 48), rng, act)
			return true
		"act2_r04":
			_add_floating_platform(container, Vector2(0, 250), Vector2(360, 48), rng, act)
			var knight := ColorRect.new()
			knight.size = Vector2(54, 140)
			knight.position = Vector2(-27, 86)
			knight.color = Color(0.14, 0.24, 0.16, 0.92)
			container.add_child(knight)
			return true
		"act2_r06":
			_add_floating_platform(container, Vector2(-420, 245), Vector2(280, 48), rng, act)
			_add_floating_platform(container, Vector2(0, 185), Vector2(300, 48), rng, act)
			_add_floating_platform(container, Vector2(420, 245), Vector2(280, 48), rng, act)
			return true
		"act2_r14":
			for i in 5:
				_add_floating_platform(container, Vector2(-480 + i * 240, 255 - (i % 2) * 120), Vector2(220, 48), rng, act)
			return true
		_:
			return false
