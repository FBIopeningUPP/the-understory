class_name UITheme
extends RefCounted

const FONT_PATH := "res://assets/fonts/EB_Garamond/static/EBGaramond-Regular.ttf"

static func build() -> Theme:
	var t := Theme.new()
	var font := load(FONT_PATH) as Font
	if font:
		t.default_font = font
		t.default_font_size = 24
	
	var panel := _box(Color(0.04, 0.045, 0.048, 0.90), Color(0.30, 0.26, 0.21, 0.85), 1, 0)
	t.set_stylebox("panel", "PanelContainer", panel)
	
	var btn_normal := _box(Color(0.07, 0.075, 0.08, 0.85), Color(0.28, 0.25, 0.20, 0.9), 1, 2)
	var btn_hover := _box(Color(0.14, 0.12, 0.09, 0.95), Color(0.78, 0.66, 0.46, 0.95), 1, 2)
	var btn_pressed := _box(Color(0.20, 0.16, 0.11, 1.0), Color(0.90, 0.78, 0.56, 1.0), 1, 2)
	var btn_disabled := _box(Color(0.05, 0.05, 0.05, 0.5), Color(0.18, 0.17, 0.16, 0.5), 1, 2)
	
	t.set_stylebox("normal", "Button", btn_normal)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("focus", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_pressed)
	t.set_stylebox("disabled", "Button", btn_disabled)
	t.set_color("font_color", "Button", Color(0.9, 0.85, 0.75))
	t.set_color("font_hover_color", "Button", Color(1, 0.95, 0.84))
	t.set_color("font_disabled_color", "Button", Color(0.45, 0.43, 0.4))
	
	var bar_bg := _box(Color(0.06, 0.06, 0.07, 0.9), Color(0.32, 0.28, 0.22, 0.8), 1, 0)
	var bar_fill := _box(Color(0.72, 0.52, 0.30, 0.95), Color.TRANSPARENT, 0, 0)
	t.set_stylebox("background", "ProgressBar", bar_bg)
	t.set_stylebox("fill", "ProgresBar", bar_fill)
	
	t.set_color("font_color", "Label", Color(0.9, 0.85, 0.76))
	t.set_color("default_color", "RichTextLabel", Color(0.9, 0.85, 0.76))
	
	return t

static func _box(bg: Color, border: Color, bw: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb
