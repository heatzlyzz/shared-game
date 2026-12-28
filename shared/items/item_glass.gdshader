shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// Clear in the middle, bright at the rim, with a window mirrored in it.

uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.1);
uniform float mirror_strength = 1.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	vec3 mirror = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float around = atan(mirror.x, mirror.z);
	float pane = smoothstep(0.18, 0.24, mirror.y) * smoothstep(0.8, 0.74, mirror.y);
	pane *= smoothstep(0.55, 0.7, sin(around * 2.0 + 1.9));
	pane *= smoothstep(0.012, 0.03, abs(mirror.y - 0.5)); // window bar
	float bright = clamp(rim * 0.55 + pane * 0.16, 0.0, 1.0) * mirror_strength;
	ALBEDO = mix(tint.rgb, vec3(0.93, 0.97, 1.0), bright);
	ALPHA = clamp(tint.a + bright, 0.0, 1.0);
	ROUGHNESS = 0.05;
	SPECULAR = 0.8;
}
