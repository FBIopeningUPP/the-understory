extends Node2D

var grid

var stage_colors: Array[Color] = [
	Color("#777777"),
	Color("#657d55"),
	Color("#56894b"),
	Color("#3e9b42"),
	Color("#28c94a")
]

func _draw() -> void:
	if grid == null:
		return
	for cell in grid.moss:
		var stage = grid.get_stage(cell)
		if stage <= 0:
			continue
		var position = Vector2(cell) * Game.TILE
		var rect = Rect2(
			position + Vector2(2, 2),
			Vector2(Game.TILE - 4, Game.TILE - 4)
		)
		draw_rect(rect, stage_colors[stage - 1])

func _on_stage_changed(_cell: Vector2i, _stage: int) -> void:
	queue_redraw()
