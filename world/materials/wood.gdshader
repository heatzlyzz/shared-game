shader_type spatial;
#include "common.gdshaderinc"
// Polished wood. UV.x runs along the grain, in metres.
uniform float roughness = 0.42;

void fragment() {
	vec2 uv = UV + COLOR.a * vec2(7.3, 13.1);
	float warp = cloud(uv * vec2(0.22, 0.9));
	float rings = 0.5 + 0.5 * sin((uv.y * 14.0 + warp * 9.0) * 6.2832);
	float fibre = cloud(uv * vec2(0.5, 9.0));
	float tone = 0.72 + 0.26 * rings * fibre + 0.4 * (fibre - 0.4) + 0.22 * (COLOR.a - 0.5);
	ALBEDO = to_linear(COLOR.rgb) * tone;
	ROUGHNESS = roughness + 0.25 * (1.0 - fibre);
	SPECULAR = 0.45;
	NORMAL = bump(NORMAL, VERTEX, fibre * 0.0011 * near_fade(VERTEX, 5.0));
}
