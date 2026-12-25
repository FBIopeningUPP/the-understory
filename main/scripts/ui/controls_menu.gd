extends CanvasLayer

const SETTINGS_PATH := "user://settings.cfg"
const ACTIONS := [
	{ "action": "move_left", "label": "Move Left" },
	{ "action": "move_right", "label": "Move Right" },
	{ "action": "jump", "label": "Jump" },
	{ "action": "attack", "label": "Attack" },
	{ "action": "block", "label": "Block" },
	{ "action": "roll", "label": "Roll" },
	{ "action": "interact", "label": "Interact / Light" },
	{ "action": "dim_lamp", "label": "Lower / Dim Lamp" },
	{ "action": "photo_mode", "label": "Photo Mode" },
]

var _listening_action: String = ""
var _action_buttons: Dictionary = {}
var _defaults: Dictionary = {}
@onready var rows: VBoxContainer = $Center/Panel/Margin/VBox/Scroll/Rows

func _ready() -> void:
	visible = false
	for entry in ACTIONS:
		var a: String = entry.action
		_defaults[a] = InputMap.action_get_events(a).duplicate()
	_load_bindings()
	_build_rows()
	$Center/Panel/Margin/VBox/Buttons/ResetBtn.pressed.connect(_reset_defaults)
	$Center/Panel/Margin/VBox/Buttons/CloseBtn.pressed.connect(func(): visible = false)

func _build_rows() -> void:
	for child in rows.get_children():
		child.queue_free()
	_action_buttons.clear()
	
	for entry in ACTIONS:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = entry.label
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(200, 0)
		btn.text = _get_binding_text(entry.action)
		var action_name: String = entry.action
		btn.pressed.connect(func(): _start_listening(action_name))
		row.add_child(btn)
		
		rows.add_child(row)
		_action_buttons[entry.action] = btn

func _start_listening(action: String) -> void:
	_listening_action = action
	for a in _action_buttons:
		_action_buttons[a].text = "[Press Key...]" if a == action else _get_binding_text(a)

func _input(event: InputEvent) -> void:
	if not visible or _listening_action.is_empty():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		_rebind(_listening_action, event)
	elif event is InputEventJoypadButton and event.pressed:
		get_viewport().set_input_as_handled()
		_rebind(_listening_action, event)

func _rebind(action: String, event: InputEvent) -> void:
	InputMap.action_erase_events(action)
	InputMap.action_add_event(action, event)
	_listening_action = ""
	_save_bindings()
	_refresh_labels()

func _refresh_labels() -> void:
	for a in _action_buttons:
		_action_buttons[a].text = _get_binding_text(a)

func _get_binding_text(action: String) -> String:
	var events := InputMap.action_get_events(action)
	if events.is_empty():
		return "Unbound"
	return events[0].as_text().trim_suffix(" (Physical)")

func _save_bindings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	for entry in ACTIONS:
		var a: String = entry.action
		var events := InputMap.action_get_events(a)
		if not events.is_empty():
			cfg.set_value("controls", a, events[0])
	cfg.save(SETTINGS_PATH)
	
func _load_bindings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	for entry in ACTIONS:
		var a: String = entry.action
		var ev = cfg.get_value("controls", a, null)
		if ev is InputEvent:
			InputMap.action_erase_events(a)
			InputMap.action_add_event(a, ev)

func _reset_defaults() -> void:
	for a in _defaults:
		InputMap.action_erase_events(a)
		for ev in _defaults[a]:
			InputMap.action_add_event(a, ev)
	_listening_action = ""
	_save_bindings()
	_refresh_labels()
