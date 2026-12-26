extends Node

const DRAIN_RATE: float = 2
const MIN_RADIUS: float = 1.5 * 128
const MAX_RADIUS: float = 6.0 * 128

@onready var point_light: PointLight2D = $PointLight2D

var radius: float = MAX_RADIUS
var _flicker_t: float = 0
var fuel: float :
	get:
		return Game.fuel

func _ready() -> void:
	add_to_group("lamp")
	point_light.texture = _create_light_texture()
	_update_light()

func drain(delta: float) -> void:
	if Game.fuel > 0:
		var rate: float = DRAIN_RATE * (0.4 if Input.is_action_pressed("dim_lamp") else 1)
		Game.change_fuel(-rate * delta)
	_update_light()
	_flicker_t += delta
		
func _update_light() -> void:
	var fuel_ratio: float = clampf(Game.fuel / 100, 0, 1)
	var dim_mult: float = 0.45 if Input.is_action_pressed("dim_lamp") else 1
	radius = lerpf(MIN_RADIUS, MAX_RADIUS, fuel_ratio) * dim_mult
	point_light.texture_scale = radius / 256
	point_light.energy = lerpf(0.45, 1.35, fuel_ratio) * dim_mult
	point_light.color = Color(0.85, 0.45, 0.25).lerp(Color(1, 0.85, 0.6), fuel_ratio)
	if not Game.no_flash:
		var low_mult := 2.4 if fuel_ratio < 0.25 else 1.0
		var flicker := (sin(_flicker_t * 11) * 0.03 + sin(_flicker_t * 23) * 0.02) * low_mult
		point_light.energy = maxf(point_light.energy + flicker, 0.2)
		point_light.texture_scale *= 1 + flicker * 0.35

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
