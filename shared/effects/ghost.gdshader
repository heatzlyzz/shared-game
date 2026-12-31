shader_type spatial;
// See-through copy of the held item, standing where it will land.
render_mode unshaded, depth_draw_always, shadows_disabled, fog_disabled;

uniform float strength = 1.0;
uniform vec3 tint : source_color = vec3(0.55, 1.0, 0.75);
varying vec3 spot;

void vertex() {
	spot = VERTEX;
}

void fragment() {
	float rim = pow(clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.001, 1.0), 1.6);
	float up = NORMAL.y * 0.5 + 0.5;
	float scan = smoothstep(0.08, 0.0, abs(fract(spot.y * 1.6 - TIME * 0.3) - 0.5));
	ALBEDO = tint * (0.55 + 0.45 * up + scan * 0.3);
	ALPHA = clamp(0.27 + rim * 0.55 + scan * 0.1, 0.0, 0.8) * strength;
}
