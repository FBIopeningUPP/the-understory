extends CPUParticles2D

const ACT_COLORS := {
	1: Color(0.55, 0.85, 0.62, 0.35),
	2: Color(0.95, 0.78, 0.45, 0.30), # 
	3: Color(0.75, 0.75, 0.80, 0.22), # 
	4: Color(0.75, 0.38, 0.40, 0.28), # 
}

func set_act(act: int) -> void:
	color = ACT_COLORS.get(act, ACT_COLORS[1])
	gravity = Vector2(0, -14 if act == 1 else -4)
