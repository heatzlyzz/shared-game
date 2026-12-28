shader_type spatial;
#include "common.gdshaderinc"
// Charred wood with glowing, breathing cracks.

void fragment() {
	vec2 uv = UV + COLOR.a * 4.0;
	float n = cloud(uv * 1.6);
	float m = cloud(uv * 3.1 + TIME * 0.02);
	float crack = smoothstep(0.42, 0.75, n * 0.55 + m * 0.6);
	float breathe = 0.65 + 0.35 * sin(TIME * 1.7 + COLOR.a * 20.0 + n * 9.0);
	ALBEDO = mix(vec3(0.03, 0.02, 0.018), to_linear(COLOR.rgb) * 0.4, n);
	EMISSION = vec3(1.0, 0.22, 0.03) * crack * breathe * 5.0 * COLOR.r;
	ROUGHNESS = 0.95;
	NORMAL = bump(NORMAL, VERTEX, n * 0.012);
}
