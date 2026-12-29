shader_type spatial;
render_mode cull_disabled;
#include "common.gdshaderinc"
// One of the shared surfaces from world/textures in the piece's own colour. UV is in metres.
uniform sampler2D look_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D look_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D look_r : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float metres = 1.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float roughness = 1.0;
uniform float metallic = 0.0;
uniform float glow_edge = 0.0; // soft light on the rim of cloth
uniform bool in_world = false; // laid on world position, so that neighbouring pieces line up
varying vec3 world;
varying vec3 world_n;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec2 uv = UV + COLOR.a * vec2(7.3, 13.1);
	if (in_world) {
		vec3 an = abs(world_n);
		uv = an.y > 0.6 ? world.xz : (an.x > 0.6 ? vec2(world.z, -world.y) : vec2(world.x, -world.y));
	}
	uv /= metres;
	vec3 r = texture(look_r, uv).rgb;
	ALBEDO = texture(look_c, uv).rgb / 0.45 * to_linear(COLOR.rgb) * tint;
	if (in_world) { // wide, soft differences in tone, so that the picture does not show its repeat
		ALBEDO *= 0.86 + 0.28 * cloud((world.xz + world.y * vec2(0.7, 1.1)) * 0.13);
	}
	float edge = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.5);
	ALBEDO *= 1.0 + glow_edge * edge;
	ROUGHNESS = clamp(r.g * roughness, 0.05, 1.0);
	METALLIC = metallic;
	AO = r.r;
	AO_LIGHT_AFFECT = 0.35;
	NORMAL = relief(NORMAL, VERTEX, uv, texture(look_n, uv).rgb, 1.0);
}
