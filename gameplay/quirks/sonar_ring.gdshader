shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
// The ring of the sonar: a thin green curtain, brightest at the floor, with lines that run up it.
uniform float strength = 0.0;
varying float high;

void vertex() {
	high = VERTEX.y + 0.5;
}

void fragment() {
	float story = fract(high * 2.0);
	float lines = 0.55 + 0.45 * smoothstep(0.75, 1.0, sin((story * 30.0 - TIME * 5.0)) * 0.5 + 0.5);
	float body = 0.16 + 0.75 * pow(1.0 - story, 5.0) + 0.25 * smoothstep(0.93, 1.0, story);
	ALBEDO = vec3(0.3, 1.0, 0.42);
	ALPHA = clamp(body * lines * strength * 0.75, 0.0, 1.0);
}
