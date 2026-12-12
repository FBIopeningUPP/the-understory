extends CharacterBody2D

const RUN_SPEED: float = 500.0
const JUMP_FORCE: float = -830.0
const GRAVITY: float = 1800.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_FORCE

	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * RUN_SPEED

	move_and_slide()
