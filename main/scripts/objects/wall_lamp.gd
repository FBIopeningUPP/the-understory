extends Area2D

signal lit(lamp: Node)

@export var lamp_id: String = "lamp_01"
@export_multiline var inscription: String = "Oskar. kept the third star"

var is_lit: bool = false
var player_in_range: bool = false

@onready var light: PointLight2D = $PointLight2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var prompt_label: Label = $PromptLabel

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	is_lit = Game.is_lamp_lit(lamp_id)
	_update_visuals()

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range:
		return
	if event.is_action_pressed("interact"):
		if not is_lit:
			_light_lamp()
		else:
			_read_inscription()

func _light_lamp() -> void:
	is_lit = true
	Game.light_lamp(lamp_id)
	Game.reset_hp()
	Game.change_fuel(25.0)
	Save.save_game()
	_update_visuals()
	_read_inscription()
	lit.emit(self)

func _read_inscription() -> void:
	Game.show_inscription(inscription)

func _update_visuals() -> void:
	light.enabled = is_lit
	sprite.modulate = Color(1, 0.85, 0.6) if is_lit else Color(0.35, 0.35, 0.35)
	prompt_label.visible = player_in_range

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		_update_visuals()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		_update_visuals()
