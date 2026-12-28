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

var seen_triggers: Array[String] = []

const SETTINGS_PATH := "user://settings.cfg"

var volume_db: float = 0

func _ready() -> void:
	load_settings()
	get_tree().root.theme = UITheme.build()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("game", "screen_shake", screen_shake)
	cfg.set_value("game", "no_flash", no_flash)
	cfg.set_value("game", "cut_counter_always_visible", cut_counter_always_visible)
	cfg.set_value("game", "darkness_floor", darkness_floor)
	cfg.set_value("game", "crt_enabled", crt_enabled)
	cfg.set_value("game", "volume_db", volume_db)
	cfg.save(SETTINGS_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	screen_shake = cfg.get_value("game", "screen_shake", true)
	no_flash = cfg.get_value("game", "no_flash", false)
	cut_counter_always_visible = cfg.get_value("game", "cut_counter_always_visible", false)
	darkness_floor = cfg.get_value("game", "darkness_floor", 0.10)
	crt_enabled = cfg.get_value("game", "crt_enabled", false)
	volume_db = cfg.get_value("game", "volume_db", 0)
	AudioServer.set_bus_volume_db(0, volume_db)

func has_seen_trigger(id: String) -> bool:
	return id in seen_triggers

func mark_trigger_seen(id: String) -> void:
	if not id in seen_triggers:
		seen_triggers.append(id)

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

func increase_max_hp(amount: int = 1) -> void:
	max_hp += amount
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
	save_settings()

func record_split(act: int) -> void:
	if not act_splits.has(act):
		act_splits[act] = run_time

func format_time(t: float) -> String:
	var mins := int(t) / 60
	var secs := int(t) % 60
	var ms := int(fmod(t, 1) * 100)
	return "%02d:%02d.%02d" % [mins, secs,ms]

var _hitstop_active: bool = false

func hitstop(duration: float = 0.045, time_scale: float = 0.08) -> void:
	if _hitstop_active:
		return
	_hitstop_active = true
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1
	_hitstop_active = false

func shake(strength: float = 8, duration: float = 0.14) -> void:
	if not screen_shake:
		return
	var cam := get_viewport().get_camera_2d()
	if not cam:
		return
	var tw := create_tween()
	var steps := 5
	for i in steps:
		var fade := 1 - float(i) / float(steps)
		var offset := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * fade
		tw.tween_property(cam , "offset", offset, duration / float(steps))
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.04)

func spawn_fx(effect_name: String, world_pos: Vector2, flip_x: bool = false) -> void:
	if effect_name == "BlockFlash" and no_flash:
		return
	var sf := SpriteFrames.new()
	sf.set_animation_speed("default", 144)
	sf.set_animation_loop("default", false)
	for i in 5:
		var path := "res://assets/art/hero_knight/Sprites/Effects/%s/%s_%d.png" % [effect_name, effect_name, i]
		var tex := load(path) as Texture2D
		if tex:
			sf.add_frame("default", tex)
	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = sf
	anim.scale = Vector2(2, 2)
	anim.flip_h = flip_x
	anim.global_position = world_pos
	anim.animation_finished.connect(anim.queue_free)
	get_tree().current_scene.add_child(anim)
	anim.play("default")
