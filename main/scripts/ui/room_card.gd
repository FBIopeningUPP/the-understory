extends CanvasLayer

@onready var label: Label = $Label

func _ready() -> void:
	label.modulate.a = 0
	Rooms.room_changed.connect(_on_room_changed)

func _on_room_changed(_id: String, epitaph: String) -> void:
	if epitaph.is_empty():
		return
	label.text = epitaph
	var t := create_tween()
	t.tween_property(label, "modulate:a", 1, .6)
	t.tween_interval(1.6)
	t.tween_property(label, "modulate:a", 0, .8)
	
