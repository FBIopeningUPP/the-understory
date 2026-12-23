shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 act_tint : source_color = vec4(0.051, 0.102, 0.071, 1.0); // Act 1: #0d1a12
uniform float tint_strength : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	vec4 tex = texture(screen_texture, SCREEN_UV);
	float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	// Shadows get the act tint; bright lit areas stay warm and clear
	float shadow_mask = 1.0 - smoothstep(0.05, 0.55, luma);
	vec3 tinted = mix(tex.rgb, act_tint.rgb, shadow_mask * tint_strength);
	COLOR = vec4(tinted, tex.a);
}
