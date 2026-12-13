extends Node2D

@export var epitaph: String = ""

func load_data(d: RoomData) -> void:
	$Moss.load_room(d)

	var p := get_tree().get_first_node_in_group("player")
	var marker := get_node_or_null("Spawns/" + Rooms.spawn_name)
	if p and marker:
		p.global_position = marker.global_position
		p.spawn_position = marker.global_position

func save_data() -> RoomData:
	return $Moss.to_room_data()
