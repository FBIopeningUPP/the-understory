extends CharacterBody2D

signal died

enum State {IDLE, CHASE, WINDUP, SWING}

@export var max_hp: int = 20
@export var move_speed: float = 165
@export var swing_range: float = 220

var hp: int
var phase: int = 1
var state: State = State.IDLE
var state_timer: float = 0.8
var swings_left: int = 0
var _facing: float = 1.0
var _base_tint: Color = Color(0.85, 0.68, 0.56, 1)

@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var hitbox: Hitbox = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var moss_cut_area: Area2D = $MossCutArea

func _ready() -> void:
	hp = max_hp
	hitbox_shape.disabled = true
	hitbox.damage = 2
	$Hurtbox.hurt.connect(_on_hurt)
	var sf := SpriteFrames.new()
	for i in 30:
		var tex := load("res://assets/art/mossy_cavern/slimes/SlimeOrange/SlimeOrange_%05d.png" % i) as Texture2D
		if tex:
			sf.add_frame("default", tex)
	sprite.sprite_frames = sf
	sprite.modulate = _base_tint
	sprite.play("default")
	var bb := get_tree().get_first_node_in_group("boss_bar") as BossBar
	if bb:
		bb.start_boss("The Pruner", max_hp)

func _on_hurt(amount: int, from: Vector2) -> void:
	take_damage(amount, from)
	
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += 1200 * delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		move_and_slide()
		return
	
	var dist := global_position.distance_to(player.global_position)
	var dir := signf(player.global_position.x - global_position.x)
	if dir != 0 and state != State.SWING:
		_facing = dir
		sprite.flip_h = dir < 0
		$Hitbox.scale.x = dir
	
	state_timer -= delta
	
	match state:
		State.IDLE:
			velocity.x = move_toward(velocity.x, 0, 600 * delta)
			if state_timer <= 0:
				state = State.CHASE
		State.CHASE:
			velocity.x = _facing * (move_speed if phase == 1 else move_speed * 1.38)
			if dist <= swing_range:
				_start_windup()
		State.WINDUP:
			velocity.x = move_toward(velocity.x, 0, 900 * delta)
			if state_timer <= 0:
				_start_swing()
		State.SWING:
			velocity.x = move_toward(velocity.x, 0, 800 * delta)
			if state_timer <= 0:
				hitbox_shape.disabled = true
				swings_left -= 1
				if swings_left > 0:
					_do_swing_pulse()
				else:
					state = State.IDLE
					state_timer = 0.55 if phase == 1 else 0.35
	move_and_slide()

func _start_windup() -> void:
	state = State.WINDUP
	state_timer = 0.34 if phase == 1 else 0.24
	sprite.modulate = Color(1.4, 0.9, 0.5)
	var tw := create_tween()
	tw.tween_property(sprite, "scale", Vector2(0.94, 0.68), state_timer)

func _start_swing() -> void:
	state = State.SWING
	swings_left = 1 if phase == 1 else 2
	_do_swing_pulse()

func _do_swing_pulse() -> void:
	state_timer = 0.28
	hitbox.reset_hits()
	hitbox_shape.disabled = false
	velocity.x = _facing * 240.0
	sprite.scale = Vector2(0.82, 0.82)
	sprite.modulate = _base_tint
	AudioManager.play_sfx("swing_heavy", 0.1, -2)
	_cut_moss_under_swing()
	Game.shake(9, 0.16)

func _cut_moss_under_swing() -> void:
	var moss_grid := get_tree().get_first_node_in_group("moss_grid")
	if moss_grid and moss_grid.has_method("cut_moss_in_rect"):
		var shape := $MossCutArea/CollisionShape2D.shape as RectangleShape2D
		if shape:
			var rect := Rect2(moss_cut_area.global_position - shape.size * 0.5, shape.size)
			moss_grid.cut_moss_in_rect(rect)

func take_damage(amount: int, from: Vector2 = Vector2.ZERO) -> void:
	hp -= amount
	if hp <= 0:
		var bb := get_tree().get_first_node_in_group("boss_bar") as BossBar
		if bb:
			bb.finish_boss()
		Game.increase_max_hp(1)
	else:
		var bb := get_tree().get_first_node_in_group("boss_bar") as BossBar
		if bb:
			bb.update_hp(hp)
	sprite.modulate = Color(2.4, 2.2, 2.0)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", _base_tint, 0.16)
	if from != Vector2.ZERO:
		velocity.x = signf(global_position.x - from.x) * 140.0
	if hp <= max_hp / 2 and phase == 1:
		phase = 2
		_base_tint = Color(1.15, 0.52, 0.48)
		sprite.modulate = _base_tint
	if hp <= 0:
		AudioManager.play_sfx("enemy_die", 0.15, 0)
		died.emit()
		queue_free()
