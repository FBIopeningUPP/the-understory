class_name BossBar
extends CanvasLayer

@onready var name_label: Label = $VBox/NameLabel
@onready var bar: ProgressBar = $VBox/Bar

var _tween: Tween

func _ready() -> void:
	visible = false
	add_to_group("boss_bar")

func start_boss(boss_name: String, max_hp: int) -> void:
	name_label.text = boss_name.to_upper()
	bar.max_value = max_hp
	bar.value = max_hp
	visible = true
	AudioManager.play_boss_music()
	modulate_fade(1, 0.5)

func update_hp(hp: int) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(bar, "value", maxf(hp, 0), 0.18)
	
func finish_boss() -> void:
	AudioManager.stop_music()
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(0.6)
	_tween.tween_property($VBox, "modulate:a", 0, 1.2)
	_tween.tween_callback(func(): visible = false)
	
func modulate_fade(target_alpha: float, duration: float) -> void:
	$VBox.modulate.a = 0 if target_alpha > 0.5 else 1
	var tw := create_tween()
	tw.tween_property($VBox, "modulate:a", target_alpha, duration)
