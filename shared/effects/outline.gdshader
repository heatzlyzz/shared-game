shader_type spatial;
// The item again, a little fatter and inside out, so only a thin edge shows.
render_mode unshaded, cull_front, depth_draw_never, shadows_disabled, fog_disabled;

uniform float strength = 0.0;
uniform float width = 0.007;
uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.55);

void vertex() {
	float far = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	VERTEX += NORMAL * width * clamp(far, 0.5, 2.0) * 0.7;
}

void fragment() {
	// Fades toward the middle, so see-through items are not filled in.
	float edge = 1.0 - abs(dot(NORMAL, VIEW));
	ALBEDO = tint;
	ALPHA = smoothstep(0.25, 0.8, edge) * 0.8 * strength;
}
