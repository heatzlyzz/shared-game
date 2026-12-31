shader_type spatial;
// The faint cone of light in the air in front of the flashlight.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 tint : source_color = vec3(1.0, 0.93, 0.78);
uniform float strength = 0.05;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float along = UV.y; // 0 at the lens
	float edge = pow(clamp(abs(dot(normalize(NORMAL), VIEW)), 0.001, 1.0), 1.6);
	float fade = smoothstep(0.0, 0.04, along) * pow(max(1.0 - along, 0.001), 1.8);
	float drift = 0.8 + 0.2 * sin(world.x * 5.0 + TIME * 0.4) * sin(world.y * 7.0 - TIME * 0.3 + world.z * 4.0);
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_texture, SCREEN_UV).r, 1.0);
	float room = clamp((VERTEX.z - behind.z / behind.w) / 0.35, 0.0, 1.0);
	ALBEDO = tint;
	ALPHA = edge * fade * drift * room * strength;
}
