extends CharacterBody2D

const RUN_SPEED := 500
const ACCEL := 3200
const DECEL := 4200
const GRAVITY := 1800
const FALL_MULT := 1.35
const JUMP_FORCE := -900
const JUMP_CUT := .45
const COYOTE := 0.12
const JUMP_BUFFER := .12
const MAX_FALL := 1400.0

const ROLL_SPEED := 820
const ROLL_TIME := .40
const ROLL_COOLDOWN := .32

const ATTACK_RANGE := 160
const COMBO_DATA := [
	{ "time": 0.22, "damage": 1, "reach": 82.0, "size": Vector2(138, 102), "lunge": 190.0, "sfx": "swing" },
	{ "time": 0.24, "damage": 1, "reach": 88.0, "size": Vector2(150, 110), "lunge": 220.0, "sfx": "swing" },
	{ "time": 0.31, "damage": 2, "reach": 102.0, "size": Vector2(182, 128), "lunge": 290.0, "sfx": "swing_heavy" },
]
const COMBO_WINDOW := .42
const COMBO_MAX := 3

const CLIMB_SPEED := 220
const WALL_SLIDE_SPEED := 150
const HURT_TIME := .32
const INVULN_TIME := .65
const DEATH_TIME := 1.0

enum State {IDLE, RUN, JUMP, FALL, ROLL, ATTACK, BLOCK, HURT, WALL_SLIDE, CLIMB, DEATH}

@onready var lamp = $Lamp
@onready var body: AnimatedSprite2D = $Sprite2D
@onready var attack_box: Hitbox = $AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var cam: Camera2D = $Camera2D

var state: State = State.IDLE
var facing := 1
var invulnerable := false
var is_blocking := false
var _slide_dust_cd := 0.0
var spawn_position: Vector2

var _coyote := 0.0
var _jump_buffer := 0.0
var _roll_timer := 0.0
var _roll_cd := 0.0
var _attack_timer := 0.0
var _combo_step := 0
var _combo_timer := 0.0
var _combo_queued := false
var _attack_buffer := 0.0
var _hurt_timer := 0.0
var _invuln_timer := 0.0
var _death_timer := 0.0
var _shake_strength := 0.0
var _hitstop_active := false

var _crumble_timer: float = 0.0
var _crumble_cell: Vector2i = Vector2i(-999, -999)

func _grid():
	return get_tree().get_first_node_in_group("moss_grid")

const ANIM_SPECS := {
	"idle": ["Idle", "HeroKnight_Idle", 8],
	"run": ["Run", "HeroKnight_Run", 10],
	"jump": ["Jump", "HeroKnight_Jump", 3],
	"fall": ["Fall", "HeroKnight_Fall", 4],
	"attack_1": ["Attack1", "HeroKnight_Attack1", 6],
	"attack_2": ["Attack2", "HeroKnight_Attack2", 6],
	"attack_3": ["Attack3", "HeroKnight_Attack3", 8],
	"block": ["Block", "HeroKnight_Block", 5],
	"block_idle": ["BlockIdle", "HeroKnight_Block Idle", 8],
	"roll": ["Roll", "HeroKnight_Roll", 9],
	"wall_slide": ["WallSlide", "HeroKnight_Slide", 5],
	"ledge_grab": ["LedgeGrab", "HeroKnight_Grab Ledge", 5],
	"hurt": ["Hurt", "HeroKnight_Hurt", 3],
	"death": ["Death", "HeroKnight_Death", 10],
}
const ANIM_BASE := "res://assets/art/hero_knight/Sprites/HeroKnight/"

func _ready() -> void:
	add_to_group("player")
	$Hurtbox.hurt.connect(_on_hurt)
	attack_box.hit_landed.connect(_on_attack_hit_landed)
	attack_box.active = false
	floor_snap_length = 8
	spawn_position = global_position
	body.sprite_frames = _build_frames()
	body.play("idle")

func _build_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	for anim in ANIM_SPECS:
		sf.add_animation(anim)
		var spd := 12.0
		if anim in ["attack_1", "attack_2"]:
			spd = 22.0
		elif anim == "attack_3":
			spd = 20.0
		elif anim == "roll":
			spd = 18.0
		sf.set_animation_speed(anim, spd)
		sf.set_animation_loop(anim, anim in ["idle", "run", "block_idle", "ledge_grab"])
		var spec: Array = ANIM_SPECS[anim]
		for i in int(spec[2]):
			var path := "%s%s/%s_%d.png" % [ANIM_BASE, spec[0], spec[1], i]
			var tex := load(path) as Texture2D
			if tex:
				sf.add_frame(anim, tex)
	return sf

func _sync_anim() -> void:
	var want := "idle"
	match state:
		State.IDLE:
			want = "idle" if absf(velocity.x) < 5.0 else "run"
		State.RUN:
			want = "run"
		State.JUMP:
			want = "jump"
		State.FALL:
			want = "fall"
		State.ROLL:
			want = "roll"
		State.ATTACK:
			want = "attack_%d" % clampi(_combo_step + 1, 1, 3)
		State.BLOCK:
			want = "block"
		State.HURT:
			want = "hurt"
		State.WALL_SLIDE, State.CLIMB:
			want = "wall_slide"
		State.DEATH:
			want = "death"
	if body.animation != want or (state == State.ATTACK and body.frame == 0 and not body.is_playing()):
		body.play(want)
	elif not body.is_playing() and state in [State.IDLE, State.RUN]:
		body.play(want)
	body.flip_h = facing < 0

func _physics_process(delta: float) -> void:
	lamp.drain(delta)
	_tick_timers(delta)
	_update_shake(delta)

	match state:
		State.IDLE, State.RUN:
			_state_ground(delta)
		State.JUMP, State.FALL:
			_state_air(delta)
		State.ROLL:
			_state_roll(delta)
		State.ATTACK:
			_state_attack(delta)
		State.BLOCK:
			_state_block(delta)
		State.HURT:
			_state_hurt(delta)
		State.WALL_SLIDE:
			_state_wall_slide(delta)
		State.CLIMB:
			_state_climb(delta)
		State.DEATH:
			_state_death(delta)
	move_and_slide()
	_after_move()
	_sync_anim()

func _tick_timers(delta: float) -> void:
	_coyote = COYOTE if is_on_floor() else _coyote - delta
	_jump_buffer -= delta
	_attack_buffer -= delta
	_roll_cd -= delta
	_attack_timer -= delta
	_combo_timer -= delta
	_hurt_timer -= delta
	_invuln_timer -= delta
	_death_timer -= delta

	if _combo_timer <= 0.0 and state != State.ATTACK:
		_combo_step = 0

	if _invuln_timer <= 0:
		invulnerable = false
		body.visible = true
	else:
		body.visible = int(_invuln_timer * 20) % 2 == 0

	if Input.is_action_just_pressed("jump"):
		_jump_buffer = JUMP_BUFFER
	if Input.is_action_just_pressed("attack"):
		_attack_buffer = 0.14
		if state == State.ATTACK and _combo_step < COMBO_MAX - 1:
			_combo_queued = true

func _update_shake(delta: float) -> void:
	if not cam:
		return
	if _shake_strength > 0.1 and Game.screen_shake:
		cam.offset = Vector2(randf_range(-_shake_strength, _shake_strength), randf_range(-_shake_strength, _shake_strength))
		_shake_strength = move_toward(_shake_strength, 0.0, 52.0 * delta)
	else:
		cam.offset = Vector2.ZERO
		_shake_strength = 0.0

func add_shake(amount: float) -> void:
	if Game.screen_shake:
		_shake_strength = maxf(_shake_strength, amount)

func _do_hitstop(duration: float) -> void:
	if _hitstop_active or duration <= 0.0:
		return
	_hitstop_active = true
	Engine.time_scale = 0.06
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
	_hitstop_active = false

func _state_ground(delta: float) -> void:
	is_blocking = false
	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0:
		facing = int(sign(dir))
	velocity.x = move_toward(velocity.x, dir * RUN_SPEED, (ACCEL if dir != 0 else DECEL) * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)

	if _jump_buffer > 0 and _coyote > 0:
		_do_jump()
		return
	if Input.is_action_just_pressed("roll") and _roll_cd <= 0:
		_start_roll()
		return
	if _attack_buffer > 0 and _attack_timer <= 0:
		var next_step := (_combo_step + 1) % COMBO_MAX if _combo_timer > 0.0 else 0
		_start_attack(next_step)
		return
	if Input.is_action_pressed("block"):
		_set_state(State.BLOCK)
		return

	_set_state(State.RUN if absf(velocity.x) > 10 else State.IDLE)

func _state_air(delta: float) -> void:
	is_blocking = false
	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0:
		facing = int(sign(dir))

	velocity.x = move_toward(velocity.x, dir * RUN_SPEED, ACCEL * 0.72 * delta)
	_apply_gravity(delta)

	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= JUMP_CUT
	if _jump_buffer > 0 and _coyote > 0:
		_do_jump()
		return
	if _wall_dir() != 0 and velocity.y > 0:
		var grid = _grid()
		if grid != null:
			var cell: Vector2i = grid.world_to_cell(global_position + Vector2(_wall_dir() * 60, 0))
			if grid.is_climbable(cell):
				_set_state(State.CLIMB)
				return
		_set_state(State.WALL_SLIDE)
		return
	if Input.is_action_just_pressed("roll") and _roll_cd <= 0:
		_start_roll()
		return
	if _attack_buffer > 0 and _attack_timer <= 0:
		_start_attack(0)
		return

	_set_state(State.JUMP if velocity.y < 0 else State.FALL)

func _state_roll(delta: float) -> void:
	velocity.x = facing * ROLL_SPEED
	_apply_gravity(delta)
	_roll_timer -= delta
	if _roll_timer <= 0:
		invulnerable = false
		_roll_cd = ROLL_COOLDOWN
		_set_state(State.IDLE if is_on_floor() else State.FALL)

func _state_attack(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, dir * RUN_SPEED * 0.35, DECEL * 0.55 * delta)
	_apply_gravity(delta)

	var step_info: Dictionary = COMBO_DATA[clampi(_combo_step, 0, COMBO_MAX - 1)]
	var total_t: float = float(step_info.time)
	var elapsed := total_t - _attack_timer
	attack_box.active = elapsed >= 0.03 and elapsed <= total_t - 0.04

	if _attack_timer > 0:
		return

	if (_combo_queued or _attack_buffer > 0.0) and _combo_step < COMBO_MAX - 1:
		if dir != 0:
			facing = int(sign(dir))
		_combo_queued = false
		_start_attack(_combo_step + 1)
		return

	_combo_queued = false
	_combo_timer = COMBO_WINDOW
	_set_state(State.IDLE if is_on_floor() else State.FALL)

func _state_block(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, DECEL * delta)
	_apply_gravity(delta)
	is_blocking = true

	if _attack_buffer > 0.0:
		_set_state(State.IDLE)
		_start_attack(0)
		return
	if Input.is_action_just_pressed("roll") and _roll_cd <= 0.0:
		_start_roll()
		return
	if not Input.is_action_pressed("block"):
		_set_state(State.IDLE)

func _state_hurt(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, DECEL * 0.45 * delta)
	_apply_gravity(delta)
	if _hurt_timer <= 0:
		_set_state(State.IDLE if is_on_floor() else State.FALL)

func _state_wall_slide(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, dir * RUN_SPEED * .5, ACCEL * .5 * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, WALL_SLIDE_SPEED)
	_slide_dust_cd -= delta
	if _slide_dust_cd <= 0.0:
		Game.spawn_fx("SlideDust", global_position + Vector2(facing * 20.0, 20.0), facing < 0)
		_slide_dust_cd = 0.18

	if Input.is_action_just_pressed("jump") and _wall_dir() != 0:
		facing = -_wall_dir()
		velocity = Vector2(facing * RUN_SPEED, JUMP_FORCE * 0.88)
		AudioManager.play_sfx("jump")
		_set_state(State.JUMP)
		return
	if _wall_dir() == 0:
		_set_state(State.FALL)

func _state_climb(delta: float) -> void:
	var wall := _wall_dir()
	var grid = _grid()
	var climb_input := Input.get_axis("climb_up","climb_down")
	
	if wall == 0:
		if climb_input < 0:
			velocity.y = JUMP_FORCE * 0.5
			velocity.x = facing * RUN_SPEED * 0.45
			_set_state(State.JUMP)
		else:
			_set_state(State.FALL)
		return
	
	if grid == null:
		return
	
	var cell: Vector2i = grid.world_to_cell(global_position + Vector2(wall * 60, 0))
	if not grid.is_climbable(cell):
		if climb_input < 0:
			velocity.y = JUMP_FORCE * 0.52
			_set_state(State.JUMP)
		else:
			_set_state(State.FALL)
		return
	
	var stage: int = grid.get_stage(cell)
	
	if stage >= 4:
		if cell != _crumble_cell:
			_crumble_cell = cell
			_crumble_timer = 0.65
		_crumble_timer -= delta
		if _crumble_timer <= 0:
			grid.cut(cell, true)
			Game.shake(5, 0.1)
			_crumble_cell = Vector2i(-999, -999)
			_set_state(State.FALL)
			return
	else:
		_crumble_cell = Vector2i(-999, -999)
	
	velocity.x = wall * 40
	velocity.y = climb_input * CLIMB_SPEED
	
	if Input.is_action_just_pressed("jump"):
		var bounce: float = 1.18 if stage == 3 else 1
		facing = -wall
		velocity = Vector2(facing * RUN_SPEED, JUMP_FORCE * 0.88 * bounce)
		AudioManager.play_sfx("jump")
		_crumble_cell = Vector2i(-999, -999)
		_set_state(State.JUMP)
	
func _state_death(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, DECEL * delta)
	_apply_gravity(delta)
	if _death_timer <= 0:
		respawn()

func _after_move() -> void:
	if global_position.y > 2000:
		respawn()
		return
	if not is_on_floor() or velocity.y < 0:
		return
	if state in [State.JUMP, State.FALL, State.WALL_SLIDE, State.CLIMB]:
		AudioManager.play_sfx("land", 0.12, -10)
		_spawn_dust(global_position + Vector2(0, 52), Color(0.58, 0.72, 0.56, 0.55), 6)
		_set_state(State.IDLE)

func _apply_gravity(delta: float) -> void:
	var g := GRAVITY * (FALL_MULT if velocity.y > 0.0 else 1.0)
	velocity.y = minf(velocity.y + g * delta, MAX_FALL)

func _wall_dir() -> int:
	if not is_on_wall_only():
		return 0
	return -int(sign(get_wall_normal().x))

func _do_jump() -> void:
	velocity.y = JUMP_FORCE
	_jump_buffer = 0
	_coyote = 0
	AudioManager.play_sfx("jump", 0.08, -7)
	_spawn_dust(global_position + Vector2(0, 52), Color(0.62, 0.76, 0.58, 0.5), 5)
	_set_state(State.JUMP)

func _start_roll() -> void:
	_roll_timer = ROLL_TIME
	invulnerable = true
	velocity.x = facing * ROLL_SPEED
	_spawn_dust(global_position + Vector2(-facing * 18, 46), Color(0.68, 0.8, 0.65, 0.5), 7)
	_set_state(State.ROLL)
	AudioManager.play_sfx("roll")

func _start_attack(step: int = 0) -> void:
	_combo_step = clampi(step, 0, COMBO_MAX - 1)
	var step_info: Dictionary = COMBO_DATA[_combo_step]
	_attack_timer = float(step_info.time)
	_attack_buffer = 0.0
	_combo_queued = false
	_combo_timer = COMBO_WINDOW

	attack_box.damage = int(step_info.damage)
	attack_box.position = Vector2(facing * float(step_info.reach), -6)
	var rect := attack_shape.shape as RectangleShape2D
	if rect:
		rect.size = step_info.size
	attack_box.reset_hits()
	attack_box.active = false

	velocity.x = facing * float(step_info.lunge)

	_set_state(State.ATTACK)
	body.frame = 0
	body.play("attack_%d" % (_combo_step + 1))
	AudioManager.play_sfx(str(step_info.sfx), 0.1, -3 if _combo_step == 2 else -5)
	_spawn_slash_arc(_combo_step)

	var grid = _grid()
	if grid != null:
		var reach: float = float(ATTACK_RANGE) + (28.0 if _combo_step == 2 else 0.0)
		var cell: Vector2i = grid.world_to_cell(global_position + Vector2(facing * reach * 0.78, 0))
		grid.cut(cell)
		if _combo_step == 2:
			grid.cut(cell + Vector2i(0, -1))

func _on_attack_hit_landed(_hurtbox: Hurtbox, hit_pos: Vector2) -> void:
	var is_heavy := _combo_step == 2
	AudioManager.play_sfx("hit_heavy" if is_heavy else "hit", 0.1, -1 if is_heavy else -3)
	add_shake(10.5 if is_heavy else 5.5)
	_do_hitstop(0.068 if is_heavy else 0.036)
	_spawn_hit_sparks(hit_pos, is_heavy)
	velocity.x = -facing * (120.0 if is_heavy else 65.0)

func _on_hurt(amount: int, from: Vector2) -> void:
	take_damage(amount, sign(from.x - global_position.x))

func take_damage(amount: int, from_dir: float) -> void:
	if invulnerable or state == State.DEATH:
		return
	var incoming_sign := float(sign(from_dir))
	if is_blocking and (incoming_sign == 0.0 or incoming_sign == float(facing)):
		AudioManager.play_sfx("block", 0.06, -2)
		Game.spawn_fx("BlockFlash", global_position + Vector2(facing * 28.0, -24.0), facing < 0)
		add_shake(5.0)
		velocity.x = -facing * 240.0
		_spawn_hit_sparks(global_position + Vector2(facing * 36, -8), false, Color(1.0, 0.9, 0.55))
		return
	Game.damage(amount)
	AudioManager.play_sfx("hurt", 0.08, -2)
	add_shake(11.0)
	var knock_away := -incoming_sign if incoming_sign != 0.0 else float(-facing)
	velocity = Vector2(knock_away * 420.0, -310.0)
	invulnerable = true
	_invuln_timer = INVULN_TIME

	if Game.hp <= 0:
		_death_timer = DEATH_TIME
		_set_state(State.DEATH)
		return
	_hurt_timer = HURT_TIME
	_set_state(State.HURT)

func respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	invulnerable = false
	_invuln_timer = 0
	body.visible = true
	Game.reset_hp()
	_set_state(State.IDLE)
	Rooms.reload_room()

func _spawn_slash_arc(step: int) -> void:
	var arc := Node2D.new()
	arc.position = Vector2(facing * (54.0 + step * 10.0), -8.0)
	arc.scale = Vector2(facing, 1.0 if step != 1 else -1.0)
	arc.z_index = 6
	var is_heavy := step == 2
	var radius := 86.0 if is_heavy else 66.0
	var width := 24.0 if is_heavy else 14.0
	var col := Color(1.0, 0.9, 0.62, 0.95) if is_heavy else Color(0.88, 0.98, 0.9, 0.9)
	var line := Line2D.new()
	line.width = width
	line.default_color = col
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	var pts := PackedVector2Array()
	var segs := 10
	for i in segs + 1:
		var t := float(i) / float(segs)
		var ang := lerpf(-1.2, 1.05, t)
		pts.append(Vector2(cos(ang) * radius, sin(ang) * radius * 0.85))
	line.points = pts
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.15))
	curve.add_point(Vector2(0.55, 1.0))
	curve.add_point(Vector2(1.0, 0.1))
	line.width_curve = curve
	arc.add_child(line)
	add_child(arc)
	var tw := arc.create_tween()
	tw.set_parallel(true)
	tw.tween_property(arc, "scale", Vector2(facing * 1.18, arc.scale.y * 1.12), 0.14)
	tw.tween_property(line, "modulate:a", 0.0, 0.16)
	tw.chain().tween_callback(arc.queue_free)

func _spawn_hit_sparks(pos: Vector2, heavy: bool, color: Color = Color(1.0, 0.95, 0.72)) -> void:
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 18 if heavy else 10
	p.lifetime = 0.28 if heavy else 0.2
	p.spread = 180.0
	p.gravity = Vector2(0, 420)
	p.initial_velocity_min = 140.0 if heavy else 90.0
	p.initial_velocity_max = 360.0 if heavy else 240.0
	p.scale_amount_min = 3.5 if heavy else 2.5
	p.scale_amount_max = 7.0 if heavy else 5.0
	p.color = color
	p.z_index = 10
	get_tree().current_scene.add_child(p)
	get_tree().create_timer(0.45).timeout.connect(p.queue_free)

func _spawn_dust(pos: Vector2, color: Color, amount: int) -> void:
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = amount
	p.lifetime = 0.35
	p.direction = Vector2(0, -1)
	p.spread = 70.0
	p.gravity = Vector2(0, -40)
	p.initial_velocity_min = 25.0
	p.initial_velocity_max = 85.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = color
	p.z_index = 4
	get_tree().current_scene.add_child(p)
	get_tree().create_timer(0.5).timeout.connect(p.queue_free)

func _set_state(next: State) -> void:
	if state == next:
		return
	if state == State.ROLL:
		invulnerable = false
	if state == State.BLOCK:
		is_blocking = false
	if state == State.ATTACK and next != State.ATTACK:
		attack_box.active = false
	state = next
