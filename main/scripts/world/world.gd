extends Node2D

func _ready() -> void:
	Rooms.set_holder($RoomHolder)
	Save.load_game()
	Rooms.goto_room(Rooms.current_id if Rooms.current_id != "" else "act1_r01", Rooms.spawn_name)
