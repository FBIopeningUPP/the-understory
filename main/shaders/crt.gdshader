shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float scanline_strength : hint_range(0.0, 0.5) = 0.14;
uniform float vignette_strength : hint_range(0.0, 0.8) = 0.25;

void fragment() {
	vec4 col = texture(screen_texture, SCREEN_UV);
	float scan = sin(SCREEN_UV.y * 1080.0 * 3.14159) * 0.5 + 0.5;
	col.rgb *= 1.0 - scan * scanline_strength;
	vec2 uv = SCREEN_UV - 0.5;
	float vig = dot(uv, uv);
	col.rgb *= 1.0 - vig * vignette_strength;
	COLOR = col;
}
