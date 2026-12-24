extends CanvasLayer

@onready var volume_slider: HSlider = $Center/VBox/VolumeLabel

func _ready() -> void:
	visible = false
	$Center/VBox/ResumeBtn.pressed.connect(_toggle)
	$Center/VBox/SaveBtn.pressed.connect(func(): Save.save_game())
	$Center/VBox/QuitBtn.pressed.connect(func(): get_tree().quit())
	volume_slider.value_changed.connect(_on_volume_changed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle()

func _toggle() -> void:
	visible = not visible 
	get_tree().paused = visible

func _on_volume_changed(db: float) -> void:
	AudioServer.set_bus_volume_db(0, db)
