extends CanvasLayer

@onready var volume_slider: HSlider = $Center/VBox/VolumeSlider

func _ready() -> void:
	visible = false
	$Center/VBox/ResumeBtn.pressed.connect(_toggle)
	$Center/VBox/ControlsBtn.pressed.connect(func(): $ControlsMenu.visible = true)
	$Center/VBox/SaveBtn.pressed.connect(func(): Save.save_game())
	$Center/VBox/QuitBtn.pressed.connect(func(): get_tree().quit())
	$Center/VBox/ShakeCheck.toggled.connect(func(v): Game.set_setting("screen_shake", v))
	$Center/VBox/NoFlashCheck.toggled.connect(func(v): Game.set_setting("no_flash", v))
	$Center/VBox/CutCounterCheck.toggled.connect(func(v): Game.set_setting("cut_counter_always_visible", v))
	$Center/VBox/DarknessSlider.value_changed.connect(func(v): Game.set_setting("darkness_floor", v))
	$Center/VBox/CRTCheck.toggled.connect(func(v): Game.set_setting("crt_enabled", v))
	volume_slider.value_changed.connect(_on_volume_changed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle()

func _toggle() -> void:
	visible = not visible 
	get_tree().paused = visible

func _on_volume_changed(db: float) -> void:
	AudioServer.set_bus_volume_db(0, db)
