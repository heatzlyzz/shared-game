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
	float side = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.8);
	ALBEDO = tint;
	ALPHA = strength * 0.34 * side * pow(1.0 - along, 1.4) * smoothstep(0.0, 0.04, along);
}
