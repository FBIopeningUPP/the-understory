extends Camera2D

@export var pan_speed: float = 500
@export var hud_path: NodePath

var active: bool = false
var _saved_pos: Vector2
var _saved_zoom: Vector2

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	enabled = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("photo_mode"):
		_toggle()
		return
	
func _toggle() -> void:
	active = not active
	get_tree().paused = active
	enabled = active
	var hud := get_node_or_null(hud_path) as CanvasLayer
	if hud:
		hud.visible = not active
	if active:
		var player := get_tree().get_first_node_in_group("player") as Node2D
		global_position = player.global_position if player else Vector2.ZERO
		zoom = Vector2.ONE
