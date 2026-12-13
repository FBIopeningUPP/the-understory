class_name LightField
extends Node2D

@export var lamp_path: NodePath = NodePath("../Player/Lamp")
@onready var lamp = get_node(lamp_path)

func sample(cell: Vector2i) -> float:
	var target: Vector2 = (Vector2(cell) + Vector2(0.5, 0.5)) * Game.TILE
	var distance: float = lamp.global_position.distance_to(target)
	var radius: float = lamp.radius

	if radius <= 0.0 or distance >= radius:
		return 0.0

	var intensity: float = 1.0 - (distance / radius)
	var query := PhysicsRayQueryParameters2D.create(
		lamp.global_position,
		target,
		1,
		[lamp.get_parent().get_rid()]
	)

	var space := get_world_2d().direct_space_state
	var hit := space.intersect_ray(query)

	if not hit.is_empty() and hit.position.distance_to(target) > Game.TILE:
		return 0.0

	return clampf(intensity, 0.0, 1.0)
