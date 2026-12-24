extends Node2D

var grid

var stage_colors: Array[Color] = [
	Color("#4e6a44"),
	Color("#497e41"),
	Color("#3e9745"),
	Color("#32b850"),
	Color("#48e672"),
]

var rim_colors: Array[Color] = [
	Color("#6d8f5d"),
	Color("#70a960"),
	Color("#6ac968"),
	Color("#7be688"),
	Color("#a8ffba"),
]

func _draw() -> void:
	if grid == null:
		return
	var tile := float(Game.TILE)
	for cell in grid.moss:
		var stage: int = grid.get_stage(cell)
		if stage <= 0:
			continue
		var idx := clampi(stage - 1, 0, stage_colors.size() - 1)
		var base_pos := Vector2(cell) * tile
		var center := base_pos + Vector2(tile * 0.5, tile * 0.5)
		var col := stage_colors[idx]
		var rim := rim_colors[idx]
		var fill_scale := lerpf(0.56, 0.96, float(stage) / 5.0)
		var half := tile * 0.5 * fill_scale

		# Soft dark undercut shadow
		draw_rect(Rect2(center - Vector2(half, half) + Vector2(0, 4), Vector2(half * 2.0, half * 2.0)), Color(0.04, 0.08, 0.04, 0.5))
		# Main mossy patch body
		draw_rect(Rect2(center - Vector2(half, half), Vector2(half * 2.0, half * 2.0)), col)

		# Organic leafy tuft bumps seeded deterministically by cell coordinates
		var seed_val := absi(hash(cell))
		var tuft_count := 2 + stage
		for i in tuft_count:
			var t := float(i + 0.5) / float(tuft_count)
			var jitter_x := ((seed_val >> (i * 2)) & 7) - 3.5
			var jitter_y := ((seed_val >> (i * 3)) & 7) - 3.5
			var tx := lerpf(center.x - half * 0.85, center.x + half * 0.85, t) + jitter_x * 2.0
			var ty := center.y - half * 0.72 + jitter_y * 1.5
			var r := lerpf(7.0, 14.0, float(stage) / 5.0) + float((seed_val + i * 17) % 5)
			draw_circle(Vector2(tx, ty), r, rim if i % 2 == 0 else col)

		# Subtle climbable highlight shimmer border for stage 4-5
		if stage >= 4:
			var glow_col := Color(rim.r, rim.g, rim.b, 0.22 if stage == 4 else 0.36)
			draw_rect(Rect2(center - Vector2(half + 4.0, half + 4.0), Vector2((half + 4.0) * 2.0, (half + 4.0) * 2.0)), glow_col, false, 3.0)

func _on_stage_changed(_cell: Vector2i, _stage: int) -> void:
	queue_redraw()
