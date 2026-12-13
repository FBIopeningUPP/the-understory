extends Node

const DRAIN_RATE: float = 2
const MIN_RADIUS: float = 1.5 * 128
const MAX_RADIUS: float = 6.0 * 128

@onready var point_light: PointLight2D = $PointLight2D

var radius: float = MAX_RADIUS

var fuel: float :
	get:
		return Game.fuel

func _ready() -> void:
	add_to_group("lamp")
	point_light.texture = _create_light_texture()
	_update_light()

func drain(delta: float) -> void:
	if Game.fuel > 0:
		Game.change_fuel(-DRAIN_RATE * delta)
	_update_light()
		
func _update_light() -> void:
	var fuel_ratio = Game.fuel / 100
	radius = lerpf(MIN_RADIUS, MAX_RADIUS, fuel_ratio)
	point_light.texture_scale = radius / 256

func _create_light_texture() -> Texture2D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([
		Color(1, 1, 1, 1),
		Color(1, 1, 1, 0),
	])

	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1, 0.5)
	texture.width = 512
	texture.height = 512
	return texture
