shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
// The dusty air inside the lighthouse beam: bright at the window, gone at the far end, soft at the sides.
uniform vec3 tint : source_color = vec3(1.0, 0.8, 0.36);
uniform float strength = 0.0;
varying float along;

void vertex() {
	along = clamp(0.5 - VERTEX.y / 5.5, 0.0, 1.0);
}

void fragment() {
	float side = pow(clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.001, 1.0), 1.8); // never 0: that drew black dots
	ALBEDO = tint;
	ALPHA = strength * 0.34 * side * pow(max(1.0 - along, 0.001), 1.4) * smoothstep(0.0, 0.04, along);
}
