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
@export var tint: Color = Color.WHITE
@export var prune_range: float = 320.0
@export var prune_cooldown: float = 3.0
@export var spore_count: int = 3
@export var spore_speed: float = 70.0
@export var spore_lifetime: float = 12.0

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var body: AnimatedSprite2D = $Sprite2D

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
	body.sprite_frames = _build_frames()
	body.play("default")
	hp = max_hp
	home_x = global_position.x
	body.modulate = _variant_tint()
	hitbox.damage = contact_damage
	hitbox.active = true
	hurtbox.hurt.connect(_on_hurt)
	prune_cd = prune_cooldown
	spore_life = spore_lifetime


func _build_frames() -> SpriteFrames:
	var dir := "res://assets/art/mossy_cavern/slimes/SlimeOrange/" if variant in [Variant.PRUNER, Variant.BLOATER] else "res://assets/art/mossy_cavern/slimes/SlimeGreen/"
	var prefix := "SlimeOrange_" if variant in [Variant.PRUNER, Variant.BLOATER] else "SlimeBasic_"
	var sf := SpriteFrames.new()
	for i in 30:
		var tex := load("%s%s%05d.png" % [dir, prefix, i]) as Texture2D
		if tex:
			sf.add_frame("default", tex)
	return sf

func _variant_tint() -> Color:
	if tint != Color.WHITE:
		return tint
	match variant:
		Variant.PRUNER:
			return Color(1.0, 0.55, 0.35)
		Variant.BLOATER:
			return Color(0.85, 0.88, 0.92)
		Variant.SPORE:
			return Color(0.6, 0.95, 0.5)
	return Color(0.62, 0.86, 0.35)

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
	body.modulate = Color(2.4, 2.4, 2.2)

	var base_tint := _variant_tint()
	var flash := create_tween()
	flash.tween_property(body, "modulate", base_tint, 0.18)

	# Squash-and-stretch punch on hit
	var base_scale := Vector2(0.25, 0.25)
	body.scale = Vector2(0.32, 0.19)
	var sq := create_tween()
	sq.tween_property(body, "scale", base_scale, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_spawn_damage_number(amount)

	if hp <= 0:
		_die()
		return

	if variant == Variant.BLOATER:
		velocity.x = sign(global_position.x - from.x) * 110.0
		return

	velocity = Vector2(sign(global_position.x - from.x) * 310.0, -240.0)
	hurt_timer = 0.22
	state = State.HURT


func _die(pay_fuel: bool = true) -> void:
	if state == State.DEAD:
		return

	state = State.DEAD
	dead_timer = 0.42
	hitbox.active = false
	hurtbox.monitorable = false
	AudioManager.play_sfx("enemy_die", 0.12, -3)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(body, "scale", Vector2(0.36, 0.08), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(body, "modulate", Color(0.2, 0.35, 0.2, 0.0), 0.36)

	var p := CPUParticles2D.new()
	p.global_position = global_position
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 14
	p.lifetime = 0.45
	p.spread = 180.0
	p.gravity = Vector2(0, 360)
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 190.0
	p.scale_amount_min = 3.5
	p.scale_amount_max = 8.0
	p.color = _variant_tint()
	p.z_index = 8
	get_tree().current_scene.add_child(p)
	get_tree().create_timer(0.6).timeout.connect(p.queue_free)

	if pay_fuel:
		Game.change_fuel(4)

	if variant == Variant.BLOATER:
		_spawn_spores()

func _spawn_damage_number(amount: int) -> void:
	var lbl := Label.new()
	lbl.text = str(amount)
	lbl.global_position = global_position + Vector2(randf_range(-16, 16), -48)
	lbl.modulate = Color(1.0, 0.92, 0.55, 1.0) if amount >= 2 else Color(1.0, 1.0, 1.0, 0.95)
	lbl.scale = Vector2(1.4, 1.4) if amount >= 2 else Vector2(1.15, 1.15)
	lbl.z_index = 15
	get_tree().current_scene.add_child(lbl)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 44.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.55)
	tw.chain().tween_callback(lbl.queue_free)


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
	t.tween_property(body, "modulate", _variant_tint(), 0.25)
