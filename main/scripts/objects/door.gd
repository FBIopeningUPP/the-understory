extends Area2D

@export var target_room: String = ""
@export var target_spawn: String = "start"
@export var requires_act_lamps: int = 0
func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	if requires_act_lamps > 0 and not Game.is_secret_unlocked(requires_act_lamps):
		Game.show_inscription("The margin is still shut.")
		return
	Rooms.goto_room(target_room, target_spawn)
