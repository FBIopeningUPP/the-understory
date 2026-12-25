class_name StoryBox
extends CanvasLayer

signal sequence_finished

@export var chars_per_seconds: float = 34
@export var tick_sfx: String = "res://assets/audio/sfx/impact/impactGeneric_light_000.ogg"

var _queue: Array[String] = []
var _current_text: String = ""
var _visible_chars: float = 0
var _is_typing: bool = false
var _tick_cooldown: float = 0

@onready var speaker_label: Label = $Panel/Margin/VBox/SpeakerLabel
@onready var text_label: RichTextLabel = $Panel/Margin/VBox/TextLabel
@onready var hint_label: Label = $Panel/Margin/VBox/HintLabel

func _ready() -> void:
	visible = false
	add_to_group("story_box")

func show_lines(lines: Array[String], speaker: String = "") -> void:
	if lines.is_empty():
		return
	_queue = lines.duplicate()
	speaker_label.text = speaker.to_upper()
	speaker_label.visible = not speaker.is_empty()
	visible = true
	get_tree().paused = true
	_next_line()

func _next_line() -> void:
	if _queue.is_empty():
		_close()
		return
	_current_text = _queue.pop_front()
	text_label.text = _current_text
	text_label._visible_characters = 0
	_visible_chars = 0
	_is_typing = true
	hint_label.visible = false

func _process(delta: float) -> void:
	if not visible or not _is_typing:
		return
	_visible_chars += chars_per_seconds * delta
	var whole := int(_visible_chars)
	if whole > text_label.visible_characters:
		text_label.visible_characters = whole
		_tick_cooldown -= delta
		if _tick_cooldown <= 0 and _current_text.substr(mini(whole - 1, _current_text.length() - 1), 1) != "":
			AudioManager.play_sfx(tick_sfx, 0.12, -22)
			_tick_cooldown = 0.06
	if text_label.visible_characters >= _current_text.length():
		_finish_line()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("jump"):
		get_viewport().set_input_as_handled()
		if _is_typing:
			text_label.visible_characters = _current_text.length()
			_finish_line()
		else:
			_next_line()

func _finish_line() -> void:
	_is_typing = false
	hint_label.visible = true

func _close() -> void:
	visible = false
	get_tree().paused = false
	sequence_finished.emit()
