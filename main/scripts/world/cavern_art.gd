class_name CavernArt
extends RefCounted

const TEX_TILESET := "res://assets/art/mossy_cavern/tiles/Mossy Tileset/Mossy - TileSet.png"
const TEX_PLATFORMS := "res://assets/art/mossy_cavern/tiles/Mossy Tileset/Mossy - FloatingPlatforms.png"
const TEX_HANGING := "res://assets/art/mossy_cavern/tiles/Mossy Tileset/Mossy - Hanging Plants.png"
const TEX_HILLS := "res://assets/art/mossy_cavern/tiles/Mossy Tileset/Mossy - MossyHills.png"
const TEX_BG_DEC := "res://assets/art/mossy_cavern/tiles/Mossy Tileset/Mossy - BackgroundDecoration.png"
const TEX_DEC_HAZ := "res://assets/art/mossy_cavern/tiles/Mossy Tileset/Mossy - Decorations&Hazards.png"

const FLOATING_PLATFORMS := [
	Rect2(480, 35, 1040, 452),     # plat_2w_a
	Rect2(497, 537, 1050, 452),    # plat_2w_b
	Rect2(437, 1094, 1562, 442),   # plat_3w
	Rect2(20, 1536, 2014, 481),    # plat_4w
]

const TILE_TOP_LEFT := Rect2(0, 0, 512, 512)
const TILE_TOP_MID := Rect2(512, 0, 512, 512)
const TILE_TOP_RIGHT := Rect2(1024, 0, 512, 512)
const TILE_SOLID := Rect2(512, 512, 512, 512)
const TILE_STRIP_LEFT := Rect2(0, 1536, 512, 512)
const TILE_STRIP_MID := Rect2(512, 1536, 512, 512)
const TILE_STRIP_RIGHT := Rect2(1024, 1536, 512, 512)

const HANGING_FERNS := [
	Rect2(113, 121, 363, 1177),
	Rect2(517, 115, 507, 976),
	Rect2(1024, 119, 426, 1081),
	Rect2(1380, 117, 420, 820),
]

const HANGING_CURTAINS := [
	Rect2(89, 1400, 466, 1375),
	Rect2(717, 1300, 523, 1475),
]

const HANGING_VINES := [
	Rect2(1140, 1120, 798, 509),
	Rect2(1140, 1726, 844, 509),
	Rect2(1145, 2354, 837, 509),
]

const BOULDERS := [
	Rect2(232, 191, 1284, 707),
	Rect2(1593, 397, 1162, 516),
	Rect2(2892, 8, 1055, 916),
]

const THORNS_LOW := Rect2(3164, 1939, 741, 316)
const THORNS_WIDE := Rect2(124, 960, 1476, 629)
const THORNS_ARCH := Rect2(433, 1633, 920, 853)

const FLOOR_FLORA := [
	Rect2(97, 2640, 289, 258),     # sprout_cluster
	Rect2(657, 2625, 274, 379),    # palm_sprout
	Rect2(70, 3076, 357, 441),     # fernbush_1
	Rect2(1520, 3040, 483, 481),   # tall_grass_1
	Rect2(1599, 3618, 367, 399),   # tall_grass_2
	Rect2(574, 3573, 369, 475),    # glow_stalks
]

const VINE_TRUNKS := [
	Rect2(2113, 2566, 412, 1466),
	Rect2(2607, 2563, 428, 1476),
	Rect2(3109, 2561, 421, 1480),
	Rect2(3721, 2560, 248, 1490),
]

const BG_PILLARS := [
	Rect2(16, 45, 1050, 4029),
	Rect2(1193, 45, 1036, 2346),
]

const BG_ROCKS := [
	Rect2(1214, 2610, 924, 644),
	Rect2(2674, 126, 1087, 1002),
	Rect2(2383, 1410, 1683, 910),
]

const MOSSY_HILLS := [
	Rect2(669, 37, 1177, 475),
	Rect2(62, 1520, 1326, 441),
	Rect2(1445, 1580, 545, 425),
]

const PLANT_SETS := [
	{ "dir": "Plant 1", "prefix": "Plant1", "frames": 90, "step": 3 },
	{ "dir": "Plant 2", "prefix": "Plant2", "frames": 90, "step": 3 },
	{ "dir": "Plant 3", "prefix": "Plant3", "frames": 90, "step": 3 },
	{ "dir": "Plant 4", "prefix": "Plant4", "frames": 60, "step": 2 },
	{ "dir": "Plant 5", "prefix": "Plant5", "frames": 60, "step": 2 },
	{ "dir": "Plant 6", "prefix": "Plant6", "frames": 60, "step": 2 },
	{ "dir": "Plant 7", "prefix": "Plant7", "frames": 60, "step": 2 },
	{ "dir": "BlueFlower1", "prefix": "BlueFlower", "frames": 60, "step": 2 },
	{ "dir": "BlueFlower2", "prefix": "BluePlantClosed", "frames": 60, "step": 2 },
	{ "dir": "Plant Wind 1", "prefix": "Plant Wind 1", "frames": 30, "step": 1 },
]

const ACT_TINTS := {
	1: {
		"fg": Color(0.88, 1.0, 0.86, 1.0),
		"bg": Color(0.32, 0.42, 0.34, 0.72),
		"mid_bg": Color(0.45, 0.56, 0.46, 0.88),
		"plant": Color(0.95, 1.05, 0.9, 1.0),
		"spore": Color(0.55, 0.95, 0.62, 0.6),
		"ambient": Color(0.24, 0.29, 0.28, 1.0),
		"core": Color(0.05, 0.08, 0.06, 1.0),
		"light": Color(0.58, 1.0, 0.68, 1.0),
	},
	2: {
		"fg": Color(1.0, 0.86, 0.66, 1.0),
		"bg": Color(0.38, 0.3, 0.22, 0.75),
		"mid_bg": Color(0.52, 0.4, 0.28, 0.88),
		"plant": Color(1.05, 0.88, 0.62, 1.0),
		"spore": Color(1.0, 0.8, 0.45, 0.55),
		"ambient": Color(0.26, 0.22, 0.19, 1.0),
		"core": Color(0.09, 0.06, 0.04, 1.0),
		"light": Color(1.0, 0.76, 0.42, 1.0),
	},
	3: {
		"fg": Color(0.76, 0.82, 0.86, 1.0),
		"bg": Color(0.24, 0.27, 0.32, 0.75),
		"mid_bg": Color(0.34, 0.38, 0.44, 0.85),
		"plant": Color(0.75, 0.86, 0.95, 0.95),
		"spore": Color(0.72, 0.84, 1.0, 0.5),
		"ambient": Color(0.18, 0.2, 0.25, 1.0),
		"core": Color(0.04, 0.05, 0.07, 1.0),
		"light": Color(0.72, 0.84, 1.0, 1.0),
	},
	4: {
		"fg": Color(1.0, 0.68, 0.72, 1.0),
		"bg": Color(0.34, 0.18, 0.2, 0.75),
		"mid_bg": Color(0.48, 0.24, 0.28, 0.88),
		"plant": Color(1.05, 0.62, 0.68, 1.0),
		"spore": Color(1.0, 0.45, 0.52, 0.58),
		"ambient": Color(0.24, 0.15, 0.18, 1.0),
		"core": Color(0.08, 0.03, 0.04, 1.0),
		"light": Color(1.0, 0.48, 0.55, 1.0),
	},
}

static var _tex_cache: Dictionary = {}
static var _atlas_cache: Dictionary = {}
static var _plant_frames_cache: Dictionary = {}
static var _glow_tex: Texture2D = null

static func get_act_style(act: int) -> Dictionary:
	return ACT_TINTS.get(act, ACT_TINTS[1])

static func get_tex(path: String) -> Texture2D:
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path) as Texture2D
	return _tex_cache[path]

static func make_atlas(path: String, region: Rect2) -> AtlasTexture:
	var key := "%s|%s" % [path, str(region)]
	if _atlas_cache.has(key):
		return _atlas_cache[key]
	var tex := get_tex(path)
	if not tex:
		return null
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = region
	at.filter_clip = true
	_atlas_cache[key] = at
	return at

static func get_glow_texture() -> Texture2D:
	if _glow_tex:
		return _glow_tex
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 1),
		Color(1, 1, 1, 0.35),
		Color(1, 1, 1, 0),
	])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 256
	gt.height = 256
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	_glow_tex = gt
	return _glow_tex

static func get_plant_frames(index: int) -> SpriteFrames:
	var p: Dictionary = PLANT_SETS[posmod(index, PLANT_SETS.size())]
	var key: String = p.dir
	if _plant_frames_cache.has(key):
		return _plant_frames_cache[key]
	var sf := SpriteFrames.new()
	sf.set_animation_speed("default", 12.0)
	sf.set_animation_loop("default", true)
	var step: int = int(p.get("step", 2))
	var i := 0
	while i < int(p.frames):
		var path := "res://assets/art/mossy_cavern/plants/Plant Animations/%s/%s_%05d.png" % [p.dir, p.prefix, i]
		var tex := load(path) as Texture2D
		if tex:
			sf.add_frame("default", tex)
		i += step
	_plant_frames_cache[key] = sf
	return sf

static func make_sprite(path: String, region: Rect2, target_size: Vector2, tint: Color = Color.WHITE) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = make_atlas(path, region)
	s.modulate = tint
	if region.size.x > 0.0 and region.size.y > 0.0:
		s.scale = Vector2(target_size.x / region.size.x, target_size.y / region.size.y)
	return s

static func make_floating_platform_visual(width: float, height: float, rng: RandomNumberGenerator, act: int) -> Node2D:
	var root := Node2D.new()
	var style := get_act_style(act)
	var idx := 0
	if width >= 420.0:
		idx = 3
	elif width >= 300.0:
		idx = 2
	else:
		idx = rng.randi_range(0, 1)
	var region: Rect2 = FLOATING_PLATFORMS[idx]
	var sprite := Sprite2D.new()
	sprite.texture = make_atlas(TEX_PLATFORMS, region)
	var draw_w := width * 1.12
	var draw_h := maxf(height * 1.55, 86.0)
	sprite.scale = Vector2(draw_w / region.size.x, draw_h / region.size.y)
	sprite.position = Vector2(0, 6)
	sprite.modulate = style.fg
	sprite.flip_h = rng.randf() < 0.5
	root.add_child(sprite)
	return root

static func make_mossy_slab_visual(size: Vector2, act: int, show_top_moss: bool = true, is_ceiling: bool = false) -> Node2D:
	var root := Node2D.new()
	var style := get_act_style(act)

	# Dark inner rock core
	var core := ColorRect.new()
	core.position = -size * 0.5
	core.size = size
	core.color = style.core
	core.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(core)

	# Tiled mossy grass/stone cap along exposed edge
	if size.x >= size.y:
		var cap_h := minf(size.y * 1.35, 118.0)
		var tile_w := maxf(cap_h * 1.15, 112.0)
		var count := maxi(1, int(ceil(size.x / tile_w)))
		var actual_w := size.x / float(count)
		for i in count:
			var sp := Sprite2D.new()
			sp.texture = make_atlas(TEX_TILESET, TILE_TOP_MID)
			sp.scale = Vector2((actual_w + 4.0) / 512.0, cap_h / 512.0)
			sp.modulate = style.fg
			var cx := -size.x * 0.5 + actual_w * (i + 0.5)
			if is_ceiling:
				sp.flip_v = true
				sp.position = Vector2(cx, size.y * 0.5 - cap_h * 0.32)
			elif show_top_moss:
				sp.position = Vector2(cx, -size.y * 0.5 + cap_h * 0.32)
			root.add_child(sp)
	else:
		# Vertical wall: mossy edge facing inward on both sides
		var cap_w := minf(size.x * 1.15, 96.0)
		var tile_h := maxf(cap_w * 1.15, 112.0)
		var count := maxi(1, int(ceil(size.y / tile_h)))
		var actual_h := size.y / float(count)
		for i in count:
			var cy := -size.y * 0.5 + actual_h * (i + 0.5)
			var left_edge := Sprite2D.new()
			left_edge.texture = make_atlas(TEX_TILESET, Rect2(0, 512, 512, 512))
			left_edge.scale = Vector2(cap_w / 512.0, (actual_h + 4.0) / 512.0)
			left_edge.position = Vector2(-size.x * 0.5 + cap_w * 0.34, cy)
			left_edge.modulate = style.fg
			root.add_child(left_edge)

			var right_edge := Sprite2D.new()
			right_edge.texture = make_atlas(TEX_TILESET, Rect2(1024, 512, 512, 512))
			right_edge.scale = Vector2(cap_w / 512.0, (actual_h + 4.0) / 512.0)
			right_edge.position = Vector2(size.x * 0.5 - cap_w * 0.34, cy)
			right_edge.modulate = style.fg
			root.add_child(right_edge)

	return root

static func make_animated_plant(pos: Vector2, rng: RandomNumberGenerator, act: int, scale_mult: float = 1.0) -> AnimatedSprite2D:
	var idx := rng.randi_range(0, PLANT_SETS.size() - 1)
	var anim := AnimatedSprite2D.new()
	var style := get_act_style(act)
	anim.sprite_frames = get_plant_frames(idx)
	var sc := rng.randf_range(0.22, 0.34) * scale_mult
	# BlueFlower sprites are 768x768 instead of 512x512
	if idx == 7 or idx == 8:
		sc *= 0.68
	anim.scale = Vector2(sc, sc)
	anim.flip_h = rng.randf() < 0.5
	anim.position = pos + Vector2(0, -140.0 * sc)
	anim.modulate = style.plant
	anim.play("default")
	anim.frame = rng.randi_range(0, maxi(0, anim.sprite_frames.get_frame_count("default") - 1))
	anim.speed_scale = rng.randf_range(0.75, 1.2)
	return anim

static func make_hanging_prop(pos: Vector2, rng: RandomNumberGenerator, act: int) -> Sprite2D:
	var style := get_act_style(act)
	var roll := rng.randf()
	var region: Rect2
	var target_h: float
	if roll < 0.5:
		region = HANGING_FERNS[rng.randi_range(0, HANGING_FERNS.size() - 1)]
		target_h = rng.randf_range(130.0, 230.0)
	elif roll < 0.82:
		region = HANGING_CURTAINS[rng.randi_range(0, HANGING_CURTAINS.size() - 1)]
		target_h = rng.randf_range(150.0, 260.0)
	else:
		region = HANGING_VINES[rng.randi_range(0, HANGING_VINES.size() - 1)]
		target_h = rng.randf_range(95.0, 150.0)
	var s := Sprite2D.new()
	s.texture = make_atlas(TEX_HANGING, region)
	var sc := target_h / region.size.y
	s.scale = Vector2(sc, sc)
	s.flip_h = rng.randf() < 0.5
	s.position = pos + Vector2(0, target_h * 0.44)
	s.modulate = style.mid_bg
	return s

static func make_ambient_spores(rect: Rect2, act: int) -> CPUParticles2D:
	var style := get_act_style(act)
	var p := CPUParticles2D.new()
	p.position = rect.position + rect.size * 0.5
	p.amount = 34
	p.lifetime = 6.5
	p.preprocess = 4.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = rect.size * 0.5
	p.direction = Vector2(0.15, -1.0)
	p.spread = 55.0
	p.gravity = Vector2(4.0, -6.0)
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 26.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 5.5
	p.color = style.spore
	p.z_index = 2
	return p
