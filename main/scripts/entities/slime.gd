class_name Slime
extends CharacterBody2D

const GRAVITY := 1800.0
const MAX_FALL := 1400.0

enum Variant { NORMAL, PRUNER, BLOATER, SPORE }
enum State { PATROL, CHASE, HOP, HURT, DEAD }

@export var variant: Variant = Variant.NORMAL
@export var max_hp: int = 3
@export var move_speed: float = 110.0
@export var hop_force: float = -520.0
@export var aggro_range: float = 560.0
@export var patrol_range: float = 220.0
@export var contact_damage: int = 1
@export var tint: Color = Color(0.62, 0.86, 0.35)
@export var prune_range: float = 320.0
@export var prune_cooldown: float = 3.0
@export var spore_count: int = 3
@export var spore_speed: float = 70.0
@export var spore_lifetime: float = 12.0

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var body: ColorRect = $ColorRect

var state: State = State.PATROL
var hp: int
var facing := 1
var home_x := 0.0
var hop_timer := 1.6
var hurt_timer := 0.0
var dead_timer := 0.0
var prune_cd := 0.0
var spore_life := 0.0


func _ready() -> void:
	hp = max_hp
	home_x = global_position.x
	body.color = tint
	hitbox.damage = contact_damage
	hitbox.active = true
	hurtbox.hurt.connect(_on_hurt)
	prune_cd = prune_cooldown
	spore_life = spore_lifetime


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		dead_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		if variant == Variant.SPORE:
			velocity.y = move_toward(velocity.y, 0.0, 400.0 * delta)
		else:
			velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		move_and_slide()
		if dead_timer <= 0.0:
			queue_free()
		return

	if variant == Variant.SPORE:
		_physics_spore(delta)
		return

	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)

	var player := get_tree().get_first_node_in_group("player")
	var to_player := 0.0
	if player:
		to_player = player.global_position.x - global_position.x

	match state:
		State.HURT:
			hurt_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 700.0 * delta)
			if hurt_timer <= 0.0:
				state = State.CHASE
		State.PATROL:
			velocity.x = facing * move_speed * 0.5
			if is_on_wall():
				facing = -facing
			if absf(global_position.x - home_x) > patrol_range:
				facing = -int(sign(global_position.x - home_x))
			if player and absf(to_player) < aggro_range:
				state = State.CHASE
		State.CHASE, State.HOP:
			if not player or absf(to_player) > aggro_range * 1.4:
				state = State.PATROL
				hop_timer = 1.6
			else:
				if absf(to_player) > 8.0:
					facing = int(sign(to_player))
				velocity.x = facing * move_speed
				hop_timer -= delta
				if hop_timer <= 0.0 and is_on_floor() and hop_force < 0.0:
					hop_timer = randf_range(1.2, 2.2)
					velocity.y = hop_force
					state = State.HOP
				elif is_on_floor() and velocity.y >= 0.0:
					state = State.CHASE

	if variant == Variant.PRUNER:
		prune_cd -= delta
		_try_prune(player, to_player)

	move_and_slide()


func _physics_spore(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	var dir := Vector2.ZERO
	if player:
		dir = (player.global_position - global_position).normalized()

	velocity = dir * move_speed + Vector2(0.0, sin(Time.get_ticks_msec() / 400.0) * 40.0)
	spore_life -= delta

	if spore_life <= 0.0:
		_die(false)

	move_and_slide()


func _on_hurt(amount: int, from: Vector2) -> void:
	if state == State.DEAD:
		return

	hp -= amount
	body.modulate = Color(2.0, 2.0, 2.0)

	var flash := create_tween()
	flash.tween_property(body, "modulate", Color.WHITE, 0.2)

	if hp <= 0:
		_die()
		return

	if variant == Variant.BLOATER:
		return

	velocity = Vector2(sign(global_position.x - from.x) * 260.0, -220.0)
	hurt_timer = 0.25
	state = State.HURT


func _die(pay_fuel: bool = true) -> void:
	if state == State.DEAD:
		return

	state = State.DEAD
	dead_timer = 0.6
	hitbox.active = false
	body.color = Color(0.25, 0.35, 0.22)

	if pay_fuel:
		Game.change_fuel(3)

	if variant == Variant.BLOATER:
		_spawn_spores()


func _spawn_spores() -> void:
	var scene: PackedScene = load("res://scenes/entities/slime.tscn")
	var room := get_parent()

	for i in spore_count:
		var spore = scene.instantiate()
		spore.variant = Variant.SPORE
		spore.tint = Color(0.75, 0.85, 0.55)
		spore.move_speed = spore_speed
		spore.max_hp = 1
		spore.scale = Vector2(0.6, 0.6)
		room.add_child(spore)
		spore.global_position = global_position + Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0))


func _try_prune(player: Node, to_player: float) -> void:
	if player == null or prune_cd > 0.0:
		return
	if absf(to_player) > prune_range:
		return

	var grid = get_tree().get_first_node_in_group("moss_grid")
	if grid == null:
		return

	var cell: Vector2i = grid.world_to_cell(player.global_position)
	if grid.get_stage(cell) <= 0:
		return

	grid.cut(cell, true)
	prune_cd = prune_cooldown
	body.modulate = Color(1.7, 0.55, 0.55)

	var t := create_tween()
	t.tween_property(body, "modulate", Color.WHITE, 0.25)
