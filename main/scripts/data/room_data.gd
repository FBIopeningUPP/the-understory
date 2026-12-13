class_name RoomData extends Resource

@export var room_id: String = ""
@export var moss: Dictionary = {} 
@export var cut_cells: Array[Vector2i] = []
@export var spawn_points: Dictionary = {}
@export var visited: bool = false

func to_dict() -> Dictionary:
	var moss_data: Dictionary = {}
	for cell in moss:
		moss_data["%d,%d" % [cell.x, cell.y]] = moss[cell]

	var cut_data: Array = []
	for cell in cut_cells:
		cut_data.append([cell.x, cell.y])

	var spawn_data: Dictionary = {}
	for spawn_name in spawn_points:
		var point: Vector2 = spawn_points[spawn_name]
		spawn_data[spawn_name] = [point.x, point.y]

	return {
		"room_id": room_id,
		"moss": moss_data,
		"cut_cells": cut_data,
		"spawn_points": spawn_data,
		"visited": visited
	}

static func from_dict(data: Dictionary) -> RoomData:
	var room := RoomData.new()
	room.room_id = data.get("room_id", "")
	room.visited = bool(data.get("visited", false))

	var moss_data: Dictionary = data.get("moss", {})
	for key in moss_data:
		var coords := str(key).split(",")
		if coords.size() == 2:
			room.moss[Vector2i(int(coords[0]), int(coords[1]))] = int(moss_data[key])

	var cut_data: Array = data.get("cut_cells", [])
	for coords in cut_data:
		if coords.size() == 2:
			room.cut_cells.append(Vector2i(int(coords[0]), int(coords[1])))

	var spawn_data: Dictionary = data.get("spawn_points", {})
	for spawn_name in spawn_data:
		var point: Array = spawn_data[spawn_name]
		if point.size() == 2:
			room.spawn_points[spawn_name] = Vector2(float(point[0]), float(point[1]))

	return room
