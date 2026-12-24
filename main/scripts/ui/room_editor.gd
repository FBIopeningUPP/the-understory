extends CanvasLayer

enum Brush {MOSS, LAMP, SLIME, ERASE}

@export var wall_lamp_scene: PackedScene
@export var slime_scene: PackedScene

var active: bool = false
var brush: Brush = Brush.MOSS

@onready var mode_label: Label = $Panel/HBox/ModeLabel

func _ready() -> void:
	visible = false
	$Panel/HBox/MossBtn.pressed.connect(func(): _set_brush(Brush.MOSS, "Moss"))
	$Panel/HBox/LampBtn.pressed.connect(func(): _set_brush(Brush.LAMP, "Lamp"))
	$Panel/HBox/SlimeBtn.pressed.connect(func(): _set_brush(Brush.SLIME, "Slime"))
	$Panel/HBox/EraseBtn.pressed.connect(func(): _set_brush(Brush.ERASE, "Erase"))
	$Panel/HBox/SaveBtn.pressed.connect(_on_save_pressed)
	$Panel/HBox/GenBtn.pressed.connect(_on_generate_pressed)
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("editor_toggle"):
		active = not active
		visible = active
		get_tree().paused = active
		return
	if not active:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_apply_brush_at(get_viewport().get_mouse_position())
	
func _set_brush(new_brush: Brush, label_name: String) -> void:
	brush = new_brush
	mode_label.text = "EDITOR [%s]" % label_name

func _apply_brush_at(screen_pos: Vector2) -> void:
	var cam := get_viewport().get_camera_2d()
	var world_pos := cam.get_screen_center_position() - get_viewport().get_visible_rect().size * 0.5 + screen_pos if cam else screen_pos
	var moss_grid := get_tree().get_first_node_in_group("moss_grid")
	
	match brush:
		Brush.MOSS:
			if moss_grid:
				var cell: Vector2i = moss_grid.world_to_cell(world_pos)
				moss_grid.set_stage(cell, 2)
		Brush.ERASE:
			if moss_grid:
				var cell: Vector2i = moss_grid.world_to_cell(world_pos)
				moss_grid.cut(cell, true)
		Brush.LAMP:
			if wall_lamp_scene:
				var lamp := wall_lamp_scene.instantiate()
				lamp.global_position = world_pos.snapped(Vector2(128, 128))
				get_tree().current_scene.add_child(lamp)
		Brush.SLIME:
			if slime_scene:
				var slime := slime_scene.instantiate()
				slime.global_position = world_pos.snapped(Vector2(128, 128))
				get_tree().current_scene.add_child(slime)

func _on_save_pressed() -> void:
	Save.save_game()
	print("room state saved form editor")

func _on_generate_pressed() -> void:
	var seed_text: String = ($Panel/HBox/SeedInput as LineEdit).text.strip_edges()
	if seed_text.is_empty():
		seed_text = str(randi() % 999999)
		($Panel/HBox/SeedInput as LineEdit).text = seed_text
	generate_from_seed(seed_text)

func generate_from_seed(seed_text: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(seed_text)
	
	var moss_grid := get_tree().get_first_node_in_group("moss_grid")
	if moss_grid:
		for i in 12:
			var cell := Vector2i(rng.randi_range(1, 13), rng.randi_range(1, 7))
			moss_grid.set_stage(cell, rng.randi_range(1, 3))
	if wall_lamp_scene:
		var lamp := wall_lamp_scene.instantiate()
		lamp.global_position = Vector2(rng.randi_range(2, 12) * 128, rng.randi_range(2, 6) * 128)
		get_tree().current_scene.add_child(lamp)
	if slime_scene:
		for i in rng.randi_range(1, 3):
			var slime := slime_scene.instantiate()
			slime.global_position = Vector2(rng.randi_range(2, 12) * 128, rng.randi_range(2, 6) * 128)
			get_tree().current_scene.add_child(slime)
