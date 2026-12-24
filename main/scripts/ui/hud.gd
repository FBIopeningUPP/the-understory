extends CanvasLayer

@onready var fuel_bar: ProgressBar = $MarginContainer/VBoxContainer/FuelBar
@onready var cut_label: Label = $MarginContainer/VBoxContainer/CutLabel
@onready var grown_label: Label = $MarginContainer/VBoxContainer/GrownLabel
@onready var hp_label: Label = $MarginContainer/VBoxContainer/HpLabel
@onready var inscription_label: Label = $InscriptionLabel
var _inscription_tween: Tween
func _ready() -> void:
	Game.fuel_changed.connect(_update_fuel)
	Game.stats_changed.connect(_update_stats)
	Game.inscription_requested.connect(_show_inscription)
	inscription_label.modulate = 0
	Game.settings_changed.connect(_update_stats)
	_update_fuel(Game.fuel)
	_update_stats()
	
func _update_fuel(value: float) -> void:
	fuel_bar.value = value
	
func _update_stats() -> void:
	cut_label.text = "Cut: %d" % Game.cut_count
	grown_label.text = "Grown: %d" % Game.grown_count
	hp_label.text = "HP %d/%d" % [Game.hp, Game.max_hp]
	cut_label.visible = Game.cut_counter_always_visible

func _show_inscription(text: String) -> void:
	inscription_label.text = text
	if _inscription_tween:
		_inscription_tween.kill()
	_inscription_tween = create_tween()
	_inscription_tween.tween_property(inscription_label, "modulate:a", 1, 0.3)
	_inscription_tween.tween_interval(3.5)
	_inscription_tween.tween_property(inscription_label, "modulate:a", 0, 0.6)
