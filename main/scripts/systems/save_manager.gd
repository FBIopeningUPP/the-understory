extends Node

var current_slot: int = 0

func get_slot_path(slot:int =current_slot) -> String:
	return "user://save_%d.json" % slot
	
func slot_exists(slot: int) -> bool:
	return FileAccess.file_exists(get_slot_path(slot))

func save_game() -> void:
	var payload := {
		"cut_count": Game.cut_count,
		"fuel": Game.fuel,
		"room": Rooms.current_id,
		"spawn": Rooms.spawn_name,
		"lit_lamps": Game.lit_lamps,
		"seen_triggers": Game.seen_triggers,
		"max_hp": Game.max_hp,
		"rooms": {},
	}
	for id in Rooms.data:
		payload.rooms[id] = Rooms.data[id].to_dict()
	var f := FileAccess.open(get_slot_path(), FileAccess.WRITE)
	f.store_string(JSON.stringify(payload))
	f.close()

func load_game() -> bool:
	if not FileAccess.file_exists(get_slot_path()):
		return false
	var f := FileAccess.open(get_slot_path(), FileAccess.READ)
	var payload = JSON.parse_string(f.get_as_text())
	f.close()
	
	if typeof(payload) != TYPE_DICTIONARY:
		return false
	
	Game.cut_count = int(payload.get("cut_count", 0))
	Game.fuel = float(payload.get("fuel", 100))
	Rooms.current_id = str(payload.get("room", ""))
	Rooms.spawn_name = str(payload.get("spawn", "start"))
	Game.lit_lamps.assign(payload.get("lit_lamps", []))
	Game.seen_triggers.assign(payload.get("seen_triggers", []))
	Game.max_hp = int(payload.get("max_hp", 5))
	Game.hp = mini(Game.hp, Game.max_hp)
	Rooms.data.clear()
	
	for id in payload.get("rooms", {}):
		Rooms.data[id] = RoomData.from_dict(payload.rooms[id])
	return true
