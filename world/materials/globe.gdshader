shader_type spatial;
#include "common.gdshaderinc"
// Old school globe with land, grid lines and an equator.

void fragment() {
	vec2 g = vec2(UV.y / 0.21, UV.x);
	float land = smoothstep(0.5, 0.53, cloud(UV * vec2(1.6, 0.9)) + 0.08 * sin(UV.y * 30.0));
	vec3 col = mix(vec3(0.10, 0.24, 0.30), vec3(0.50, 0.38, 0.18), land);
	ALBEDO = col * (0.8 + 0.4 * cloud(UV * 3.0));
	ROUGHNESS = 0.3;
}
