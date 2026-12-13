extends Node

signal fuel_changed(value: float)
signal stats_changed

const TILE: int = 128

var fuel: float = 100.0
var current_room: String = ""

var cut_count: int = 0
var grown_count: int = 0

var max_hp: int = 5
var hp: int = 5

func damage(amount: int) -> void:
	hp = maxi(hp - amount, 0)
	stats_changed.emit()

func reset_hp() -> void:
	hp = max_hp
	stats_changed.emit()

func change_fuel(amount: float) -> void:
	var new_fuel = clampf(fuel + amount, 0, 100)
	if is_equal_approx(new_fuel, fuel):
		return
	fuel = new_fuel
	fuel_changed.emit(fuel)

func update_grown_count(amount: int) -> void:
	if grown_count == amount:
		return
	grown_count = amount
	stats_changed.emit()
	
func update_cut_count() -> void:
	cut_count += 1
	stats_changed.emit()
