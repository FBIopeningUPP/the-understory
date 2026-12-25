extends CanvasLayer

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"

@export var total_moss_in_world: int = 200

@onready var stone_label: Label = $StoneLabel
@onready var sub_label: Label = $SubLabel
@onready var moss_overlay: ColorRect = $MossOverlay

func _ready() -> void:
	var cut_ratio := float(Game.cut_count) / maxf(float(total_moss_in_world), 1)
	if cut_ratio < 0.40:
		_play_remembered_ending()
	else:
		_play_forgotten_ending()

func _play_remembered_ending() -> void:
	stone_label.text = "IX. THE NINTH WARDEN"
	sub_label.text = "The stone keeps your name"
	
	var tween := create_tween()
	tween.tween_interval(2)
	tween.tween_property(stone_label, "modulate:a", 1, 4)
	tween.tween_interval(4)
	tween.tween_property(sub_label, "modulate:a", 1, 3)
	tween.tween_interval(22)
	tween.tween_property(stone_label, "modulate:a", 0, 5)
	tween.parallel().tween_property(sub_label, "modulate:a", 0, 5)
	
	Game.timer_running = false
	tween.tween_callback(_show_return)

func _play_forgotten_ending() -> void:
	stone_label.text = "-"
	sub_label.text = "The stone is blank"
	
	var tween := create_tween()
	tween.tween_interval(2)
	tween.tween_property(stone_label, "modulate:a", 1, 4)
	tween.tween_interval(4)
	tween.tween_property(sub_label, "modulate:a", 1, 3)
	tween.tween_interval(6)
	tween.tween_property(moss_overlay, "modulate:a", 0.85, 16)
	tween.tween_interval(5)
	
	Game.timer_running = false
	tween.tween_callback(_show_return)

func _show_return() -> void:
	sub_label.text = "Cut: %d  Lamps: %d  Time: %s\n[E] Return" % [
		Game.cut_count,
		Game.lit_lamps.size(),
		Game.format_time(Game.run_time),
	]
	var tw := create_tween()
	tw.tween_property(sub_label, "modulate:a", 1, 1.5)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
		get_tree().change_scene_to_file(MAIN_MENU)
