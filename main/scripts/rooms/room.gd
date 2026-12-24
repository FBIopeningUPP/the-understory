extends Node2D

@export var epitaph: String = ""

func load_data(d: RoomData) -> void:
	var room_id := d.room_id if d.room_id != "" else Rooms.current_id
	if room_id != "":
		LevelGenerator.build_named_room(self, room_id)
	$Moss.load_room(d)

	var p := get_tree().get_first_node_in_group("player")
	var marker := get_node_or_null("Spawns/" + Rooms.spawn_name)
	if not marker:
		marker = get_node_or_null("Spawns/start")
	if p and marker:
		p.global_position = marker.global_position
		p.spawn_position = marker.global_position

func save_data() -> RoomData:
	return $Moss.to_room_data()
