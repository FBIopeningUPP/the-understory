extends CanvasLayer

@onready var volume_slider: HSlider = $Center/Panel/Margin/VBox/VolumeSlider
@onready var stats_label: Label = $Center/Panel/Margin/VBox/StatsLabel

func _ready() -> void:
	visible = false
	$Center/Panel/Margin/VBox/ResumeBtn.pressed.connect(_toggle)
	$Center/Panel/Margin/VBox/ControlsBtn.pressed.connect(func(): $ControlsMenu.visible = true)
	$Center/Panel/Margin/VBox/SaveBtn.pressed.connect(func(): Save.save_game())
	$Center/Panel/Margin/VBox/QuitBtn.pressed.connect(func(): get_tree().quit())
	$Center/Panel/Margin/VBox/MenuBtn.pressed.connect(func():
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	)
	$Center/Panel/Margin/VBox/ShakeCheck.toggled.connect(func(v): Game.set_setting("screen_shake", v))
	$Center/Panel/Margin/VBox/NoFlashCheck.toggled.connect(func(v): Game.set_setting("no_flash", v))
	$Center/Panel/Margin/VBox/CutCounterCheck.toggled.connect(func(v): Game.set_setting("cut_counter_always_visible", v))
	$Center/Panel/Margin/VBox/DarknessSlider.value_changed.connect(func(v): Game.set_setting("darkness_floor", v))
	$Center/Panel/Margin/VBox/CRTCheck.toggled.connect(func(v): Game.set_setting("crt_enabled", v))
	volume_slider.value_changed.connect(_on_volume_changed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle()

func _toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	if visible:
		var meta: Dictionary = Rooms.ROOM_META.get(Rooms.current_id, { "title": Rooms.current_id })
		stats_label.text = "%s  ·  Lamps: %d  ·  %s" % [
			meta.get("title", ""),
			Game.lit_lamps.size(),
			Game.format_time(Game.run_time),
		]

func _on_volume_changed(db: float) -> void:
	AudioServer.set_bus_volume_db(0, db)
