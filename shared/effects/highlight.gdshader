shader_type spatial;
// Soft warm rim with a slow sheen, laid over the item the player looks at.
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;

uniform float strength = 0.0;
uniform vec3 tint : source_color = vec3(1.0, 0.82, 0.45);
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float sweep = fract((world.x + world.z) * 0.5 + world.y * 0.9 - TIME * 0.35);
	float sheen = smoothstep(0.0, 0.1, sweep) * smoothstep(0.22, 0.1, sweep);
	ALBEDO = tint;
	ALPHA = (rim * 0.4 + sheen * 0.09 + 0.02) * strength;
}
