class_name LightField
extends Node2D

var lamp: Node = null

func _ready() -> void:
	add_to_group("light_field")

func _get_lamp() -> Node:
	if lamp == null or not is_instance_valid(lamp):
		lamp = get_tree().get_first_node_in_group("lamp")
	return lamp

func sample(cell: Vector2i) -> float:
	var lamp_node := _get_lamp()
	if lamp_node == null:
		return 0.0

	var target: Vector2 = (Vector2(cell) + Vector2(0.5, 0.5)) * Game.TILE
	var distance: float = lamp_node.global_position.distance_to(target)
	var radius: float = lamp_node.radius

	if radius <= 0.0 or distance >= radius:
		return 0.0

	var intensity: float = 1.0 - (distance / radius)
	var query := PhysicsRayQueryParameters2D.create(
		lamp_node.global_position,
		target,
		1,
		[lamp_node.get_parent().get_rid()]
	)

	var space := get_world_2d().direct_space_state
	var hit := space.intersect_ray(query)

	if not hit.is_empty() and hit.position.distance_to(target) > Game.TILE:
		return 0.0

	return clampf(intensity, 0.0, 1.0)
