extends Area2D

@export var trigger_id: String = "act1_mouth"
@export var one_shot: bool = true

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if one_shot and Game.has_seen_trigger(trigger_id):
		return
	var entry: Dictionary = StoryLines.ENTRIES.get(trigger_id, {})
	if entry.is_empty():
		return
	var box := get_tree().get_first_node_in_group("story_box") as StoryBox
	if not box:
		return
	if one_shot:
		Game.mark_trigger_seen(trigger_id)
	var lines: Array[String] = []
	lines.assign(entry.get("lines", []))
	box.show_lines(lines, entry.get("speaker", ""))
