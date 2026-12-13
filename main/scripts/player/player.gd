extends CharacterBody2D

const RUN_SPEED: float = 500.0
const JUMP_FORCE: float = -830.0
const GRAVITY: float = 1800.0

const ATTACK_RANGE: float = 1.25 * 128

@export var moss_grid_path: NodePath = NodePath("../Moss")
@onready var moss_grid = get_node(moss_grid_path)
@onready var lamp = $Lamp

var facing: int = 1
var _attack_cooldown: float = 0.0

func _ready() -> void:
	floor_snap_length = 8

func _physics_process(delta: float) -> void:
	lamp.drain(delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_FORCE

	var direction := Input.get_axis("move_left", "move_right")
	
	if direction != 0:
		facing = int(sign(direction))
	
	velocity.x = direction * RUN_SPEED

	move_and_slide()

	if Input.is_action_just_pressed("attack") and _attack_cooldown <= 0.0:
		_attack()
		_attack_cooldown = 0.25
	_attack_cooldown -= delta

func _attack() -> void:
	var cell = moss_grid.world_to_cell(global_position + Vector2(facing * ATTACK_RANGE, 0))
	moss_grid.cut(cell)
