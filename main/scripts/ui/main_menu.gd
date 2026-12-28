extends Control

const WORLD_SCENE := "res://scenes/world/world.tscn"

@onready var continue_btn: Button = $MenuMargin/VBox/ContinueBtn
@onready var slot_btn: Button = $MenuMargin/VBox/SlotBtn
@onready var backdrop_cam: Camera2D = $LiveBackdrop/SubViewport/BackdropWorld/Camera2D
@onready var warm_glow: PointLight2D = $LiveBackdrop/SubViewport/BackdropWorld/WarmGlow
@onready var room_holder: Node2D = $LiveBackdrop/SubViewport/BackdropWorld/RoomHolder
@onready var cave_parallax: ParallaxBackground = $LiveBackdrop/SubViewport/BackdropWorld/CaveParallax

var slot: int = 0
var _t: float = 0.0

func _ready() -> void:
	Save.current_slot = slot
	continue_btn.pressed.connect(_on_continue)
	$MenuMargin/VBox/NewGameBtn.pressed.connect(_on_new_game)
	$MenuMargin/VBox/QuitBtn.pressed.connect(func(): get_tree().quit())
	$MenuMargin/VBox/ReadingsBtn.pressed.connect(_on_readings)
	slot_btn.pressed.connect(_cycle_slot)
	_refresh_slot_ui()
	_setup_live_backdrop()
	if continue_btn.disabled:
		$MenuMargin/VBox/NewGameBtn.grab_focus()
	else:
		continue_btn.grab_focus()

func _setup_live_backdrop() -> void:
	cave_parallax.set_act(1)
	warm_glow.texture = CavernArt.get_glow_texture()
	LevelGenerator.build_named_room(room_holder, "act1_r01")
	for child in room_holder.get_children():
		if child.name == "Spawns":
			child.queue_free()
		elif child is Area2D:
			child.monitoring = false
			child.monitorable = false

func _process(delta: float) -> void:
	_t += delta
	if backdrop_cam:
		backdrop_cam.position = Vector2(sin(_t * 0.14) * 110.0, cos(_t * 0.11) * 24.0 + 40.0)
	if warm_glow:
		warm_glow.energy = 1.1 + sin(_t * 2.1) * 0.12 + sin(_t * 4.7) * 0.05

func _cycle_slot() -> void:
	Save.current_slot = (Save.current_slot + 1) % 3
	_refresh_slot_ui()

func _refresh_slot_ui() -> void:
	var exists := Save.slot_exists(Save.current_slot)
	slot_btn.text = "Slot %d (%s)" % [Save.current_slot + 1, "Saved" if exists else "empty"]
	continue_btn.disabled = not exists

func _on_continue() -> void:
	Save.load_game()
	Game.readings_mode = false
	get_tree().change_scene_to_file(WORLD_SCENE)

func _on_new_game() -> void:
	Game.cut_count = 0
	Game.fuel = 100
	Game.lit_lamps.clear()
	Rooms.data.clear()
	Rooms.current_id = ""
	Game.seen_triggers.clear()
	Game.run_time = 0.0
	Game.timer_running = true
	Game.act_splits.clear()
	Game.max_hp = 5
	Game.reset_hp()
	Game.readings_mode = false
	get_tree().change_scene_to_file(WORLD_SCENE)

func _on_readings() -> void:
	Game.readings_mode = true
	Game.cut_count = 0
	Game.fuel = 100
	Rooms.data.clear()
	Rooms.current_id = Game.READINGS_ROOMS[0]
	get_tree().change_scene_to_file(WORLD_SCENE)
