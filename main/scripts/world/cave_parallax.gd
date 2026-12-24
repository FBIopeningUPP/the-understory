extends ParallaxBackground

const LAYER_COUNT := 7
const BASE_PATH := "res://assets/art/parallax_caves/%d.png"

func _ready() -> void:
	for i in LAYER_COUNT:
		var tex := load(BASE_PATH % i) as Texture2D
		if not tex:
			continue
		var layer := ParallaxLayer.new()
		var depth := float(i+1) / float(LAYER_COUNT)
		layer.motion_scale = Vector2(lerpf(0.4, 0.32, depth), lerpf(0.02, 0.16, depth))
		layer.motion_mirroring = Vector2(1920, 0)
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.centered = false
		sprite.scale = Vector2(5, 5)
		sprite.modulate = Color(0.14, 0.14, 0.16, 0.85)
		layer.add_child(sprite)
		add_child(layer)
	visible = false

func set_act(act: int) -> void:
	visible = (act == 2 or act == 3)
