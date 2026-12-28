shader_type spatial;
// Specks that can only be seen where some light falls on them.
render_mode blend_add, depth_draw_never, shadows_disabled, ambient_light_disabled, specular_disabled, fog_disabled;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]) * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0, 0, 0), vec4(0, length(MODEL_MATRIX[1].xyz), 0, 0), vec4(0, 0, 1, 0), vec4(0, 0, 0, 1));
}

void fragment() {
	ALBEDO = vec3(1.0);
	ALPHA = smoothstep(0.5, 0.0, length(UV - 0.5)) * COLOR.a;
}

void light() {
	DIFFUSE_LIGHT += min(LIGHT_COLOR * ATTENUATION * 0.12, vec3(0.5));
}
