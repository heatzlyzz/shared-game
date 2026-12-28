shader_type spatial;
render_mode cull_disabled;
#include "common.gdshaderinc"
// Woven cloth with a soft edge glow, like velvet or wool.
uniform float threads = 230.0;
uniform float softness = 0.55;

void fragment() {
	vec2 uv = UV + COLOR.a * 5.0;
	float fade = near_fade(VERTEX, 3.0);
	float weave = sin(uv.x * threads * 6.2832) * sin(uv.y * threads * 6.2832);
	float worn = cloud(uv * 0.8);
	float fuzz = cloud(uv * 7.0);
	vec3 col = to_linear(COLOR.rgb) * (0.72 + 0.4 * worn + 0.25 * (fuzz - 0.5) + 0.12 * weave * fade);
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = col * (1.0 + softness * edge * 1.6);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
	NORMAL = bump(NORMAL, VERTEX, fuzz * 0.0025 * near_fade(VERTEX, 6.0));
}
