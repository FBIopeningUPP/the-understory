extends Node

signal room_changed(room_id: String, epitaph: String)

const ROOMS := {
	"act1_r01": "res://scenes/rooms/act1_r01.tscn",
	"act1_r02": "res://scenes/rooms/act1_r02.tscn",
}

var current_id: String = ""
var current_room: Node = null
var spawn_name: String = "start"
var data: Dictionary = {}
var holder: Node2D = null

func set_holder(node: Node2D) -> void:
	holder = node

func get_room_data(id: String) -> RoomData:
	if not data.has(id):
		data[id] = RoomData.new()
		data[id].room_id = id
	return data[id]
	
func goto_room(id: String, spawn: String = "start") -> void:
	if not ROOMS.has(id):
		push_error("Unknown room: %s" % id)
		return
	if current_room:
		data[current_id] = current_room.save_data()
		current_room.queue_free()
		current_room = null
	
	spawn_name = spawn
	current_room = load(ROOMS[id]).instantiate()
	holder.add_child(current_room)
	
	current_id = id
	Game.current_room = id
	current_room.load_data(get_room_data(id))
	room_changed.emit(id, current_room.epitaph)
	Save.save_game()

func reload_room() -> void:
	goto_room(current_id, "start")
