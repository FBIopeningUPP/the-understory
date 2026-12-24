extends Node

signal fuel_changed(value: float)
signal stats_changed
signal inscription_requested(text: String)
signal settings_changed

var screen_shake: bool = true
var no_flash: bool = false
var cut_counter_always_visible: bool = false
var darkness_floor: float = 0.10

const TILE: int = 128

var fuel: float = 100.0
var current_room: String = ""

var cut_count: int = 0
var grown_count: int = 0

var max_hp: int = 5
var hp: int = 5
var lit_lamps: Array[String] = []

var run_time: float = 0
var timer_running: bool = false
var act_splits: Dictionary = {}

var timer_label: Label
var crt_enabled: bool = false
var readings_mode: bool = false
const READINGS_ROOMS := [
	"act1_r03", "act1_r06", "act1_r11",
	"act2_r04", "act2_r08", "act2_r11", "act2_r14",
	"act3_r03", "act3_r05", "secret_04",
]

const ACT_LAMPS := {
	1: ["lamp_01", "lamp_02", "lamp_03"],
	2: ["lamp_2_01", "lamp_2_02", "lamp_2_03"],
	3: ["lamp_3_01", "lamp_3_02", "lamp_3_03"],
}

func is_secret_unlocked(act: int) -> bool:
	var required: Array = ACT_LAMPS.get(act, [])
	for id in required:
		if not id in lit_lamps:
			return false
	return not required.is_empty()

func _process(delta: float) -> void:
	if not is_instance_valid(timer_label):
		timer_label = get_tree().root.find_child("TimerLabel", true, false)
	if is_instance_valid(timer_label):
		timer_label.text = format_time(run_time)
	if timer_running and not get_tree().paused:
		run_time += delta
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

func is_lamp_lit(lamp_id: String) -> bool:
	return lamp_id in lit_lamps

func light_lamp(lamp_id: String) -> void:
	if not lamp_id in lit_lamps:
		lit_lamps.append(lamp_id)

func show_inscription(text: String) -> void:
	inscription_requested.emit(text)

func set_setting(key: String, value: Variant) -> void:
	set(key, value)
	settings_changed.emit()

func record_split(act: int) -> void:
	if not act_splits.has(act):
		act_splits[act] = run_time

func format_time(t: float) -> String:
	var mins := int(t) / 60
	var secs := int(t) % 60
	var ms := int(fmod(t, 1) * 100)
	return "%02d:%02d.%02d" % [mins, secs,ms]
