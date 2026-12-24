extends Control

const WORLD_SCENE := "res://scenes/world/world.tscn"

@onready var continue_btn: Button = $Center/VBox/ContinueBtn
@onready var slot_btn: Button = $Center/VBox/SlotBtn

var slot: int = 1

func _ready() -> void:
	Save.current_slot = slot
	continue_btn.pressed.connect(_on_continue)
	$Center/VBox/NewGameBtn.pressed.connect(_on_new_game)
	$Center/VBox/QuitBtn.pressed.connect(func(): get_tree().quit())
	$Center/VBox/ReadingsBtn.pressed.connect(_on_readings)
	slot_btn.pressed.connect(_cycle_slot)
	_refresh_slot_ui()

func _cycle_slot() -> void:
	Save.current_slot = (Save.current_slot + 1) % 3
	_refresh_slot_ui()

func _refresh_slot_ui() -> void:
	var exists := Save.slot_exists(Save.current_slot)
	slot_btn.text = "Slot %d (%s)" % [Save.current_slot + 1, "Saved" if exists else "empty"]
	continue_btn.disabled = not exists

func _on_continue() -> void:
	Save.load_game()
	get_tree().change_scene_to_file(WORLD_SCENE)
	Game.readings_mode = false

func _on_new_game() -> void:
	Game.cut_count = 0
	Game.fuel = 100
	Game.lit_lamps.clear()
	Rooms.data.clear()
	Rooms.current_id = ""
	get_tree().change_scene_to_file(WORLD_SCENE)
	Game.readings_mode = false

func _on_readings() -> void:
	Game.readings_mode = false
	Game.cut_count = 0
	Game.fuel = 100
	Rooms.data.clear()
	Rooms.current_id = Game.READINGS_ROOMS[0]
	get_tree().change_scene_to_file(WORLD_SCENE)
