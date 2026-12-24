extends ParallaxBackground

const LAYER_COUNT := 8
const BASE_PATH := "res://assets/art/parallax_caves/%d.png"

var _sprites: Array[Sprite2D] = []

func _ready() -> void:
	for i in range(LAYER_COUNT - 1, -1, -1):
		var tex := load(BASE_PATH % i) as Texture2D
		if not tex:
			continue
		var layer := ParallaxLayer.new()
		var depth := 1.0 - float(i) / float(LAYER_COUNT)
		layer.motion_scale = Vector2(lerpf(0.05, 0.36, depth), lerpf(0.02, 0.14, depth))
		layer.motion_mirroring = Vector2(1920, 0)
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.centered = false
		sprite.scale = Vector2(5.0, 5.0)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.modulate = Color(0.28, 0.38, 0.32, lerpf(0.45, 0.85, depth))
		layer.add_child(sprite)
		add_child(layer)
		_sprites.append(sprite)
	set_act(1)

func set_act(act: int) -> void:
	visible = true
	var style := CavernArt.get_act_style(act)
	for idx in _sprites.size():
		var depth := float(idx + 1) / float(maxf(1.0, float(_sprites.size())))
		var base_col: Color = style.core.lerp(style.bg, lerpf(0.35, 0.9, depth))
		base_col.a = lerpf(0.42, 0.88, depth)
		_sprites[idx].modulate = base_col
