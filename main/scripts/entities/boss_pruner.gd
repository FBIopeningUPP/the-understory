extends CharacterBody2D

signal died

enum State {IDLE, CHASE, SWING}

@export var max_hp: int = 20
@export var move_speed: float = 160
@export var swing_range: float = 140

var hp: int
var phase: int = 1
var state: State = State.IDLE
var state_timer: float = 0.8
var swings_left: int = 0

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var moss_cut_area: Area2D = $MossCutArea

func _ready() -> void:
	hp = max_hp
	hitbox_shape.disabled = true
	
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += 980 * delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		move_and_slide()
		return
	
	var dist := global_position.distance_to(player.global_position)
	var dir := signf(player.global_position.x - global_position.x)
	if dir != 0:
		sprite.flip_h = dir < 0
		$Hitbox.scale.x = dir
	
	state_timer -= delta
	
	match state:
		State.IDLE:
			velocity.x = move_toward(velocity.x, 0, 600 * delta)
			if state_timer <= 0:
				state = State.CHASE
		State.CHASE:
			velocity.x = dir * (move_speed if phase == 1 else move_speed * 1.35)
			if dist <= swing_range:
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
					state_timer = 0.6 if phase == 1 else 0.4
	move_and_slide()

func _start_swing() -> void:
	state = State.SWING
	swings_left = 1 if phase == 1 else 2
	_do_swing_pulse()

func _do_swing_pulse() -> void:
	state_timer = 0.35
	hitbox_shape.disabled = false
	_cut_moss_under_swing()

func _cut_moss_under_swing() -> void:
	var moss_grid := get_tree().get_first_node_in_group("moss_grid")
	if moss_grid and moss_grid.has_method("cut_moss_in_rect"):
		var shape := $MossCutArea/CollisionShape2D.shape as RectangleShape2D
		if shape:
			var rect := Rect2(moss_cut_area.global_position - shape.size * 0.5, shape.size)
			moss_grid.cut_moss_in_rect(rect)

func take_damage(amount: int) -> void:
	hp -= amount
	if hp <= max_hp / 2 and phase == 1:
		phase = 2
		sprite.modulate = Color(1, 0.6, 0.6)
	if hp <= 0:
		died.emit()
		queue_free()
