extends Node

const PATH := "user://save.json"

func save_game() -> void:
	var payload := {
		"cut_count": Game.cut_count,
		"fuel": Game.fuel,
		"room": Rooms.current_id,
		"spawn": Rooms.spawn_name,
		"lit_lamps": Game.lit_lamps,
		"rooms": {},
	}
	for id in Rooms.data:
		payload.rooms[id] = Rooms.data[id].to_dict()
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(payload))
	f.close()

func load_game() -> bool:
	if not FileAccess.file_exists(PATH):
		return false
	var f := FileAccess.open(PATH, FileAccess.READ)
	var payload = JSON.parse_string(f.get_as_text())
	f.close()
	
	if typeof(payload) != TYPE_DICTIONARY:
		return false
	
	Game.cut_count = int(payload.get("cut_count", 0))
	Game.fuel = float(payload.get("fuel", 100))
	Rooms.current_id = str(payload.get("room", ""))
	Rooms.spawn_name = str(payload.get("spawn", "start"))
	Game.lit_lamps.assign(payload.get("lit_lamps", []))
	Rooms.data.clear()
	
	for id in payload.get("rooms", {}):
		Rooms.data[id] = RoomData.from_dict(payload.rooms[id])
	return true
