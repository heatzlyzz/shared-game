shader_type spatial;
render_mode unshaded, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;
// A beating heart with rings of sound, always facing the camera and never behind a wall.
uniform vec3 color : source_color = vec3(1.0, 0.6, 0.75);
uniform float beat = 0.0;
uniform float strength = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(2.0, -2.0);
	float thump = exp(-beat * 9.0) + 0.7 * exp(-abs(beat - 0.28) * 16.0);
	vec2 h = p / (0.36 + 0.07 * thump) + vec2(0.0, 0.08);
	float d = h.x * h.x + pow(h.y - 0.75 * sqrt(abs(h.x)) * 0.9, 2.0);
	float heart = smoothstep(1.0, 0.86, d);
	float edge = smoothstep(1.5, 1.36, d) - heart;
	float ring = smoothstep(0.045, 0.0, abs(length(p) - (0.4 + beat * 0.55))) * (1.0 - beat);
	ALBEDO = mix(color, vec3(1.0, 0.95, 0.85), edge) * (0.85 + 0.35 * thump);
	ALPHA = max(max(heart, edge), ring * 0.7) * strength * 0.92;
}
