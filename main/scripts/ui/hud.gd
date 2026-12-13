extends CanvasLayer

@onready var fuel_bar: ProgressBar = $MarginContainer/VBoxContainer/FuelBar
@onready var cut_label: Label = $MarginContainer/VBoxContainer/CutLabel
@onready var grown_label: Label = $MarginContainer/VBoxContainer/GrownLabel
@onready var hp_label: Label = $MarginContainer/VBoxContainer/HpLabel

func _ready() -> void:
	Game.fuel_changed.connect(_update_fuel)
	Game.stats_changed.connect(_update_stats)
	
	_update_fuel(Game.fuel)
	_update_stats()
	
func _update_fuel(value: float) -> void:
	fuel_bar.value = value
	
func _update_stats() -> void:
	cut_label.text = "Cut: %d" % Game.cut_count
	grown_label.text = "Grown: %d" % Game.grown_count
	hp_label.text = "HP %d/%d" % [Game.hp, Game.max_hp]
