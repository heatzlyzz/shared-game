shader_type spatial;
render_mode cull_disabled;
#include "common.gdshaderinc"
// Linen lampshade lit from inside. COLOR is the colour of the light coming through.
uniform float strength = 1.3;

void fragment() {
	float weave = 0.85 + 0.3 * cloud(UV * vec2(9.0, 9.0));
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 col = to_linear(COLOR.rgb);
	ALBEDO = col * 0.6;
	EMISSION = col * weave * strength * mix(0.45, 1.0, facing);
	ROUGHNESS = 0.9;
}
