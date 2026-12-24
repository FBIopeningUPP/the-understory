extends Control

const WORLD_SCENE := "res://scenes/world/world.tscn"

@onready var continue_btn: Button = $Center/VBox/ContinueBtn

func _ready() -> void:
	continue_btn.disabled = not FileAccess.file_exists(Save.PATH)
	continue_btn.pressed.connect(_on_continue)
	$Center/VBox/NewGameBtn.pressed.connect(_on_new_game)
	$Center/VBox/QuitBtn.pressed.connect(func(): get_tree().quit())

func _on_continue() -> void:
	Save.load_game()
	get_tree().change_scene_to_file(WORLD_SCENE)

func _on_new_game() -> void:
	Game.cut_count = 0
	Game.fuel = 100
	Game.lit_lamps.clear()
	Rooms.data.clear()
	Rooms.cuurent_id = ""
	get_tree().change_scene_to_file(WORLD_SCENE)
