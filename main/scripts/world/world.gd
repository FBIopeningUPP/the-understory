extends Node2D

const ACT_PALETTES := {
	1: Color("#0d1a12"),
	2: Color("#1c1408"),
	3: Color("#08080a"),
	4: Color("#2b1416"),
}

func set_act_palette(act: int) -> void:
	var rect := $PaletteLayer/PaletteRect as ColorRect
	var mat := rect.material as ShaderMaterial
	mat.set_shader_parameter("act_tint", ACT_PALETTES.get(act, ACT_PALETTES[1]))
	if has_node("CaveParallax"):
		$CaveParallax.set_act(act)

func _ready() -> void:
	Rooms.set_holder($RoomHolder)
	Save.load_game()
	Rooms.goto_room(Rooms.current_id if Rooms.current_id != "" else "act1_r01", Rooms.spawn_name)
