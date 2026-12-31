shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// A chunky cartoon flame in purple, always turned to the camera: three tongues, each licking in its own time.

uniform float strength : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	// turns round its own upright line only
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));
	mat4 stand = mat4(vec4(side * length(MODEL_MATRIX[0].xyz), 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(cross(side, vec3(0.0, 1.0, 0.0)), 0.0), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * stand;
}

// How deep inside one tongue: 1 in the middle, 0 at the edge.
float tongue(vec2 at, float middle, float wide, float high, float beat) {
	high *= 0.86 + 0.14 * sin(TIME * beat + middle * 9.0);
	float up = at.y / high;
	float sway = 0.16 * up * up * sin(TIME * beat * 0.8 + middle * 5.0 - at.y * 3.0);
	float body = clamp(1.0 - up, 0.0, 1.0);
	float reach = wide * pow(body, 0.8) * sqrt(clamp(at.y * 5.0 + 0.1, 0.0, 1.0));
	return up < 1.0 ? (1.0 - abs(at.x - middle * (1.0 - 0.3 * up) - sway) / max(reach, 0.001)) * sqrt(body) : -1.0;
}

void fragment() {
	vec2 at = vec2((UV.x - 0.5) * 2.0, 1.0 - UV.y);
	float deep = max(tongue(at, 0.0, 0.66, 0.97, 5.3), max(tongue(at, -0.42, 0.42, 0.66, 7.1), tongue(at, 0.46, 0.4, 0.56, 6.3)));
	vec3 paint = mix(vec3(0.13, 0.03, 0.42), vec3(0.36, 0.1, 0.95), smoothstep(0.1, 0.16, deep));
	paint = mix(paint, vec3(0.62, 0.36, 1.0), smoothstep(0.38, 0.43, deep - at.y * 0.12));
	paint = mix(paint, vec3(0.93, 0.86, 1.0), smoothstep(0.66, 0.71, deep - at.y * 0.3));
	ALBEDO = paint;
	ALPHA = smoothstep(0.0, 0.05, deep) * 0.95 * smoothstep(0.0, 0.3, strength);
}
