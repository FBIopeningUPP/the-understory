extends Node

signal room_changed(room_id: String, epitaph: String)

const ROOMS := {
	"act1_r03": "res://scenes/rooms/act1_r03.tscn",
	"act1_r04": "res://scenes/rooms/act1_r04.tscn",
	"act1_r05": "res://scenes/rooms/act1_r05.tscn",
	"act1_r06": "res://scenes/rooms/act1_r06.tscn",
	"act1_r07": "res://scenes/rooms/act1_r07.tscn",
	"act1_r08": "res://scenes/rooms/act1_r08.tscn",
	"act1_r09": "res://scenes/rooms/act1_r09.tscn",
	"act1_r10": "res://scenes/rooms/act1_r10.tscn",
	"act1_r11": "res://scenes/rooms/act1_r11.tscn",
	"act1_r12": "res://scenes/rooms/act1_r12.tscn",
	"act2_r01": "res://scenes/rooms/act2_r01.tscn",
	"act2_r02": "res://scenes/rooms/act2_r02.tscn",
	"act2_r03": "res://scenes/rooms/act2_r03.tscn",
	"act2_r04": "res://scenes/rooms/act2_r04.tscn",
	"act2_r05": "res://scenes/rooms/act2_r05.tscn",
	"act2_r06": "res://scenes/rooms/act2_r06.tscn",
	"act2_r07": "res://scenes/rooms/act2_r07.tscn",
	"act2_r08": "res://scenes/rooms/act2_r08.tscn",
	"act2_r09": "res://scenes/rooms/act2_r09.tscn",
	"act2_r10": "res://scenes/rooms/act2_r10.tscn",
	"act2_r11": "res://scenes/rooms/act2_r11.tscn",
	"act2_r12": "res://scenes/rooms/act2_r12.tscn",
	"act2_r13": "res://scenes/rooms/act2_r13.tscn",
	"act2_r14": "res://scenes/rooms/act2_r14.tscn",
	"act2_r15": "res://scenes/rooms/act2_r15.tscn",
	"act2_r16": "res://scenes/rooms/act2_r16.tscn",
	"act3_r01": "res://scenes/rooms/act3_r01.tscn",
	"act3_r02": "res://scenes/rooms/act3_r02.tscn",
	"act3_r03": "res://scenes/rooms/act3_r03.tscn",
	"act3_r04": "res://scenes/rooms/act3_r04.tscn",
	"act3_r05": "res://scenes/rooms/act3_r05.tscn",
	"act3_r06": "res://scenes/rooms/act3_r06.tscn",
	"act3_r07": "res://scenes/rooms/act3_r07.tscn",
	"act3_r08": "res://scenes/rooms/act3_r08.tscn",
	"act3_r09": "res://scenes/rooms/act3_r09.tscn",
	"act3_r10": "res://scenes/rooms/act3_r10.tscn",
	"act3_r11": "res://scenes/rooms/act3_r11.tscn",
	"act3_r12": "res://scenes/rooms/act3_r12.tscn",
	"secret_01": "res://scenes/rooms/secret_01.tscn",
	"secret_02": "res://scenes/rooms/secret_02.tscn",
	"secret_03": "res://scenes/rooms/secret_03.tscn",
	"secret_04": "res://scenes/rooms/secret_04.tscn",
	"secret_05": "res://scenes/rooms/secret_05.tscn",
	"secret_06": "res://scenes/rooms/secret_06.tscn",
	"act1_r01": "res://scenes/rooms/act1_r01.tscn",
	"act1_r02": "res://scenes/rooms/act1_r02.tscn",
}

const ROOM_META := {
	# Act 1: The Green Stair (1-12)
	"act1_r01": { "title": "the mouth", "act": 1 },
	"act1_r02": { "title": "first light", "act": 1 },
	"act1_r03": { "title": "the wettest wall", "act": 1 },
	"act1_r04": { "title": "the pruner's garden", "act": 1 },
	"act1_r05": { "title": "the leaning tree", "act": 1 },
	"act1_r06": { "title": "oskar's shelf", "act": 1 },
	"act1_r07": { "title": "the dry stretch", "act": 1 },
	"act1_r08": { "title": "the wrong turn", "act": 1 },
	"act1_r09": { "title": "the drowned stair", "act": 1 },
	"act1_r10": { "title": "the long fall", "act": 1 },
	"act1_r11": { "title": "the stone (vision)", "act": 1 },
	"act1_r12": { "title": "the pruner", "act": 1 },
	# Act 2: The Shelves (13-28)
	"act2_r01": { "title": "the doorway that is a shelf", "act": 2 },
	"act2_r02": { "title": "rows", "act": 2 },
	"act2_r03": { "title": "the archivist's aisle", "act": 2 },
	"act2_r04": { "title": "the dead knight", "act": 2 },
	"act2_r05": { "title": "the quiet garden", "act": 2 },
	"act2_r06": { "title": "the amber room", "act": 2 },
	"act2_r07": { "title": "the choir's antechamber", "act": 2 },
	"act2_r08": { "title": "the bell that cuts back", "act": 2 },
	"act2_r09": { "title": "the ladder of names", "act": 2 },
	"act2_r10": { "title": "the flooded index", "act": 2 },
	"act2_r11": { "title": "the room that reads you", "act": 2 },
	"act2_r12": { "title": "the shelf of wardens", "act": 2 },
	"act2_r13": { "title": "the missing ninth", "act": 2 },
	"act2_r14": { "title": "the spore hall", "act": 2 },
	"act2_r15": { "title": "the long shelf", "act": 2 },
	"act2_r16": { "title": "the choir", "act": 2 },
	# Act 3: The Reading Room (29-40)
	"act3_r01": { "title": "the turning of the page", "act": 3 },
	"act3_r02": { "title": "the first room", "act": 3 },
	"act3_r03": { "title": "the pulse", "act": 3 },
	"act3_r04": { "title": "the ceiling that watches", "act": 3 },
	"act3_r05": { "title": "the library of you", "act": 3 },
	"act3_r06": { "title": "the heart's corridor", "act": 3 },
	"act3_r07": { "title": "the warden's hand", "act": 3 },
	"act3_r08": { "title": "the garden of the first", "act": 3 },
	"act3_r09": { "title": "the last lamp", "act": 3 },
	"act3_r10": { "title": "the first warden", "act": 3 },
	"act3_r11": { "title": "the stone, again", "act": 3 },
	"act3_r12": { "title": "after", "act": 3 },
	# Secret Depth: The Margins (6 rooms)
	"secret_01": { "title": "the margin", "act": 4 },
	"secret_02": { "title": "the second reading", "act": 4 },
	"secret_03": { "title": "the spoiled page", "act": 4 },
	"secret_04": { "title": "the reader", "act": 4 },
	"secret_05": { "title": "the unshelved", "act": 4 },
	"secret_06": { "title": "the blank", "act": 4 },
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
