extends CharacterBody2D	

const RUN_SPEED := 500
const ACCEL := 3000
const DECEL := 4000
const GRAVITY := 1800
const FALL_MULT := 1.35
const JUMP_FORCE := -900
const JUMP_CUT := .45
const COYOTE := 0.12
const JUMP_BUFFER := .12
const MAX_FALL := 1400.0

const ROLL_SPEED := 800
const ROLL_TIME := .45
const ROLL_COOLDOWN := .35

const ATTACK_RANGE := 160
const ATTACK_TIME := .28
const COMBO_WINDOW := .35
const COMBO_MAX := 3

const CLIMB_SPEED := 220
const WALL_SLIDE_SPEED := 150
const HURT_TIME := .35
const INVULN_TIME := .6
const DEATH_TIME := 1

enum State {IDLE, RUN, JUMP, FALL, ROLL, ATTACK, BLOCK, HURT, WALL_SLIDE, CLIMB, DEATH}

@onready var lamp = $Lamp
@onready var body: ColorRect = $ColorRect

var state: State = State.IDLE
var facing := 1
var invulnerable := false
var is_blocking := false
var spawn_position: Vector2

var _coyote := 0.0
var _jump_buffer := 0.0
var _roll_timer := 0.0
var _roll_cd := 0.0
var _attack_timer := 0.0
var _combo_step := 0
var _combo_timer := 0.0
var _combo_queued := false
var _hurt_timer := 0.0
var _invuln_timer := 0.0
var _death_timer := 0.0

func _grid():
	return get_tree().get_first_node_in_group("moss_grid")

func _ready() -> void:
	add_to_group("player")
	$Hurtbox.hurt.connect(_on_hurt)
	floor_snap_length = 8
	spawn_position = global_position

func _physics_process(delta: float) -> void:
	lamp.drain(delta)
	_tick_timers(delta)
	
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
	

func _tick_timers(delta: float) -> void:
	_coyote	= COYOTE if is_on_floor() else _coyote - delta
	_jump_buffer -= delta
	_roll_cd -= delta
	_attack_timer -= delta
	_combo_timer -= delta
	_hurt_timer -= delta
	_invuln_timer -= delta
	_death_timer -= delta
	
	if _invuln_timer <= 0:
		invulnerable = false
		body.visible = true
	else:
		body.visible = int(_invuln_timer * 20) % 2 == 0
		
	if Input.is_action_just_pressed("jump"):
		_jump_buffer = JUMP_BUFFER
		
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
	if Input.is_action_just_pressed("attack") and _attack_timer <= 0:
		_start_attack()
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
		
	velocity.x = move_toward(velocity.x, dir * RUN_SPEED, ACCEL * 0.7 * delta)
	_apply_gravity(delta)
	
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= JUMP_CUT
	if _jump_buffer > 0 and _coyote > 0:
		_do_jump()
		return
	if _wall_dir() != 0 and velocity.y > 0:
		var grid = _grid()
		if grid == null:
			return
		var cell: Vector2i = grid.world_to_cell(global_position + Vector2(_wall_dir() * 60, 0))
		if grid.is_climbable(cell):
			_set_state(State.CLIMB)
			return
		_set_state(State.WALL_SLIDE)
		return
	if Input.is_action_just_pressed("roll") and _roll_cd <= 0:
		_start_roll()
		return
	
	if Input.is_action_just_pressed("attack") and _attack_timer <= 0:
		_start_attack()
		return

	_set_state(State.JUMP if velocity.y < 0 else State.FALL)

func _state_roll(delta: float) -> void:
	velocity.x = facing * ROLL_SPEED
	_apply_gravity(delta)
	_roll_timer -= delta
	if _roll_timer <= 0:
		invulnerable = false
		_roll_cd = ROLL_COOLDOWN
		_set_state(State.FALL)

func _state_attack(_delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, dir * RUN_SPEED * 0.4, DECEL * 0.5 * _delta)
	_apply_gravity(_delta)
	
	if _attack_timer > 0:
		return
	
	if _combo_queued and _combo_step < COMBO_MAX - 1:
		_combo_queued = false
		_start_attack(_combo_step + 1)
		return
	
	_combo_queued = false
	_combo_timer = COMBO_WINDOW
	_set_state(State.FALL)

func _state_block(_delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, DECEL * _delta)
	_apply_gravity(_delta)
	is_blocking = true
	
	if not Input.is_action_pressed("block"):
		_set_state(State.IDLE)
	
func _state_hurt(_delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, DECEL * 0.5 * _delta)
	_apply_gravity(_delta)
	if _hurt_timer <= 0:
		_set_state(State.IDLE)
		
func _state_wall_slide(_delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, dir * RUN_SPEED * .5, ACCEL * .5 * _delta)
	velocity.y = minf(velocity.y + GRAVITY * _delta, WALL_SLIDE_SPEED)
	
	if Input.is_action_just_pressed("jump") and _wall_dir() != 0:
		velocity = Vector2(-_wall_dir() * RUN_SPEED, JUMP_FORCE * 0.85)
		_set_state(State.JUMP)
		return
	if _wall_dir() == 0:
		_set_state(State.FALL)

func _state_climb(_delta: float) -> void:
	var wall := _wall_dir()
	if wall == 0:
		_set_state(State.FALL)
		return
	var grid = _grid()
	if grid == null:
		return
	var cell: Vector2i = grid.world_to_cell(global_position + Vector2(wall * 60, 0))
	if not grid.is_climbable(cell):
		_set_state(State.FALL)
		return
	
	velocity.x = wall * 40
	velocity.y = Input.get_axis("climb_up", "climb_down") * CLIMB_SPEED
	
	if Input.is_action_just_pressed("jump"):
		velocity = Vector2(-wall * RUN_SPEED, JUMP_FORCE * .85)
		_set_state(State.JUMP)

func _state_death(_delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, DECEL * _delta)
	_apply_gravity(_delta)
	if _death_timer <= 0:
		respawn()

func _after_move() -> void:
	if global_position.y > 2000:
		respawn()
		return
	if not is_on_floor() or velocity.y < 0:
		return
	if state in [State.JUMP, State.FALL, State.WALL_SLIDE, State.CLIMB]:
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
	_set_state(State.JUMP)

func _start_roll() -> void:
	_roll_timer = ROLL_TIME
	invulnerable = true
	velocity.x = facing * ROLL_SPEED
	_set_state(State.ROLL)
	AudioManager.play_sfx("roll")

func _start_attack(step: int = 0) -> void:
	_combo_step = step
	_attack_timer = ATTACK_TIME
	_set_state(State.ATTACK)
	AudioManager.play_sfx("swing")
	var box: Hitbox = $AttackHitbox
	box.position = Vector2(facing * 70, 0)
	box.active = true
	var grid = _grid()
	if grid == null:
		return
	var cell: Vector2i = grid.world_to_cell(global_position + Vector2(facing * ATTACK_RANGE, 0))
	grid.cut(cell)

func _on_hurt(amount: int, from: Vector2) -> void:
	take_damage(amount, sign(from.x - global_position.x))

func take_damage(amount: int, from_dir: float) -> void:
	if invulnerable or state == State.DEATH:
		return
	if is_blocking and sign(from_dir) == facing:
		AudioManager.play_sfx("block")
		return
	Game.damage(amount)
	velocity = Vector2(sign(from_dir) * 400, -300)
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

func _set_state(next: State) -> void:
	if state == next:
		return
	if state == State.ROLL:
		invulnerable = false
	if state == State.BLOCK:
		is_blocking = false
	if state == State.ATTACK and next != State.ATTACK:
		$AttackHitbox.active = false
	state = next
