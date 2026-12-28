extends Node2D

const ACT_PALETTES := {
	1: Color("#0d1a12"),
	2: Color("#1c1408"),
	3: Color("#08080a"),
	4: Color("#2b1416"),
}

var _current_act: int = -1
var _ending_started: bool = false

func set_act_palette(act: int) -> void:
	var rect := $PaletteLayer/PaletteRect as ColorRect
	var mat := rect.material as ShaderMaterial
	mat.set_shader_parameter("act_tint", ACT_PALETTES.get(act, ACT_PALETTES[1]))
	var style := CavernArt.get_act_style(act)
	$CanvasModulate.color = style.ambient
	if has_node("CaveParallax"):
		$CaveParallax.set_act(act)
	if has_node("AmbientParticles"):
		$AmbientParticles.set_act(act)
	if _current_act != act:
		_current_act = act
		AudioManager.set_act_audio(act)

func _on_room_changed(room_id: String, _epitaph: String) -> void:
	var meta: Dictionary = Rooms.ROOM_META.get(room_id, { "act": 1 })
	set_act_palette(int(meta.get("act", 1)))
	_camera_apply_bounds()
	if room_id == "act3_r12" and not _ending_started:
		_ending_started = true
		Game.record_split(3)
		Game.timer_running = false
		AudioManager.stop_music()
		var tw := create_tween()
		tw.tween_interval(2.0)
		tw.tween_property($TransitionLayer/FadeRect, "modulate:a", 1.0, 2.0)
		tw.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/ui/ending.tscn"))

func _ready() -> void:
	Rooms.room_changed.connect(_on_room_changed)
	Rooms.set_holder($RoomHolder)
	Save.load_game()
	Rooms.goto_room(Rooms.current_id if Rooms.current_id != "" else "act1_r01", Rooms.spawn_name)

func _camera_apply_bounds(half_w: float = 960, half_h: float = 540) -> void:
	var cam := get_viewport().get_camera_2d()
	if not cam:
		return
	cam.limit_left = int(-half_w)
	cam.limit_right = int(half_w)
	cam.limit_top = int(-half_h)
	cam.limit_bottom = int(half_h)

var _transitioning: bool = false

func fade_transition(on_mid: Callable, out_time: float = 0.22, in_time: float = 0.35) -> void:
	if _transitioning:
		return
	_transitioning = true
	var rect := $TransitionLayer/FadeRect as ColorRect
	var tw := create_tween()
	tw.tween_property(rect, "modulate:a", 1, out_time)
	tw.tween_callback(on_mid)
	tw.tween_interval(0.06)
	tw.tween_property(rect, "modulate:a", 0, in_time)
	tw.tween_callback(func(): _transitioning = false)
